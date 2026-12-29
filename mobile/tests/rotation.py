"""Hold the WebView in portrait while exercising the manual screen switch.

The host bounds and pixel mapping below are independent of the game's
transform. Test with synthetic XHS menu/gesture edges and real touch IDs.
"""
import argparse
from pathlib import Path

from chapter import Touch
from layout import CHECK
from mobile_page import browser

# Width, height, top obstruction, right cutout, bottom inset, back swipe.
PHONES = [
    (320,568,68,0,8,0), (360,640,84,0,23,18), (375,667,76,0,18,0),
    (390,844,100,3,34,0), (414,896,90,0,34,0), (430,932,105,0,34,0),
    (393,852,94,0,26,18), (412,760,93,6,24,0), (768,1024,82,0,21,0)
]
INSETS="""async v=>{
    P.resize();
    P.port.api.getWindowInfo=async()=>({
        windowWidth:v.w,windowHeight:v.h,
        safeArea:{top:v.top-40,left:0,right:v.w-v.right,bottom:v.h-v.bottom},
        gestureArea:{right:v.left},
        menuButtons:{capsule:{width:96,height:34,bottom:v.top}}
    });
    await P.measurePort();
}"""


def sweep(b,url):
    guest=Touch(b,url,(390,844),True)
    p=guest.page
    failures=[]
    total=0
    for w,h,top,right,bottom,left in PHONES:
        p.set_viewport_size(dict(width=w,height=h))
        bounds=dict(w=w,h=h,top=top,right=right,bottom=bottom,left=left)
        p.evaluate(INSETS,bounds)
        for side,edges in [('left',[right,bottom,left,top]),('right',[left,top,right,bottom])]:
            p.evaluate("side=>P.runAction('screen-'+side)",side)
            guest.step(.28)
            assert p.evaluate('[P.view.w,P.view.h,P.view.top,P.view.right,P.view.bottom,P.view.left]')==[h,w,*edges]
            assert p.evaluate('[innerWidth,innerHeight]')==[w,h]
            record=p.evaluate(CHECK,bounds)
            for issue in ['problems','shorts','cut','crosses']:
                if record[issue]:
                    failures.append((w,h,side,issue,record[issue][:6]))
            print(w,h,side,edges,len(record['counts']),'scenes')
            total+=len(record['counts'])
    assert not guest.errors,guest.errors
    for failure in failures:print(failure)
    assert not failures,len(failures)
    print('PASS',total,'layouts in both orientations of',len(PHONES),'portrait WebViews')
    p.context.close()



def gestures(b,url,legacy=False):
    w,h=390,844
    g=Touch(b,url,(w,h),True)
    p=g.page
    if legacy:
        p.add_init_script("Object.defineProperty(window,'PointerEvent',{value:undefined})")
        g.reload()
    def center(sel):
        r=p.locator(sel).first.bounding_box()
        return r['x']+r['width']/2,r['y']+r['height']/2
    def send(phase,*points):
        g.driver.send("Input.dispatchTouchEvent",dict(type="touch"+phase,touchPoints=[
            dict(x=x,y=y,id=i,radiusX=5,radiusY=5,force=.7) for i,x,y in points]))
        if phase=='Move':p.wait_for_timeout(50)
    def point(x,y):
        return (w-y,x) if side==1 else (y,h-x)
    def shown():
        return p.evaluate("!!document.getElementById('walk-pad')")
    def turn():
        return p.evaluate("P.village.turn")
    def settings():
        g.tap("diary");g.tap("leaf-3")
    def ready():
        g.check("!P.input&&!P.partner&&!P.village.held&&!P.port.writing")
        assert p.evaluate('[innerWidth,innerHeight]')==[w,h]
    g.tap('rotate')
    g.check("P.view.land && P.view.left===84 && P.view.right===28")
    g.tap('tickets');g.tap('pick-3');g.tap('depart')
    g.check("P.onWheels()&&P.breakfastJob()")
    for side in (1,-1):
        if side==-1:
            settings()
            g.tap("screen-right");g.tap("leave")
            g.check("P.view.right===84&&P.view.left===28")
        assert shown()
        ready()
        # Left swipe in the visible game: the fingers move along physical Y.
        before=turn()
        g.drag(point(574,178),point(474,178))
        assert .60<abs(turn()-before)<.64,(turn(),before)
        g.check("!P.village.trail.length&&!P.village.held")
        g.tap("focus")
        # Two moving fingers, joystick upward and independent camera.
        x,y=center("#walk-pad")
        stick=(9,x,y)
        ahead=(9,x+side*37,y)
        look=(18,*point(520,144))
        before=turn()
        send("Start",stick)
        send("Start",stick,look)
        send("Move",ahead,(18,*point(463,155)))
        g.check("P.village.held.dz<-.97&&Math.abs(P.village.held.dx)<.01")
        assert abs(turn()-before)>.28
        send("End")
        ready()
        # Spread two free fingers to zoom rather than moving the bicycle.
        one=(3,*point(334,176))
        send("Start",one)
        send("Start",one,(4,*point(446,176)))
        send("Move",one,(4,*point(520,176)))
        g.check("P.village.zoom<.8&&!P.village.held")
        send("End")
        g.tap("focus")
        g.tap("goal")
        g.check("P.village.walking")
        g.drag(point(535,179),point(437,208))
        g.check("P.village.walking&&P.village.look")
        g.tap("rotate")
        g.check("P.village.walking&&!P.view.land&&P.onWheels()")
        assert not shown()
        g.tap("rotate")
        g.check("P.village.walking&&P.view.land&&P.onWheels()")
        g.tap("goal")
        ready()
        # A settings swipe starting over a button must scroll, not toggle it.
        settings()
        g.drag(point(450,309),point(450,146))
        g.check("document.getElementById('spread').scrollTop>140&&P.view.land")
        g.tap("leave")
        # Drag between projected models on the three-pie ticket.
        g.tap('tickets-back');g.tap('pick-0');g.tap('depart')
        g.check('P.balance().amount===9')
        def projected(expr):
            return point(*p.evaluate("()=>{const v="+expr+";return [v.x,v.y]}"))
        g.drag(projected('P.stage.dots[0]'),projected('P.stage.hits[0]'))
        g.check('P.balance().amount===10')
        g.tap('tickets-back');g.tap('pick-3');g.tap('depart')
        g.check("P.onWheels()&&P.breakfastJob()")
        print('PASS', 'Touch' if legacy else 'Pointer',side,'camera, stick, pinch, route, scroll, pastry drag')
    # Switching to a real landscape window must not apply a second rotation.
    send("Start",(5,*center("#walk-pad")))
    p.set_viewport_size(dict(width=h,height=w))
    p.evaluate("P.resize()")
    g.step()
    g.check("!P.input&&!P.partner&&!P.village.held&&P.view.land&&!document.getElementById('play').style.transform")
    send("End")
    p.set_viewport_size(dict(width=w,height=h))
    p.evaluate("P.resize()")
    g.step()
    g.check("P.view.land&&!!document.getElementById('play').style.transform")
    g.tap('rotate')
    g.check("!P.view.land&&P.onWheels()")
    for _ in range(4):
        g.tap('rotate');g.tap('rotate')
    g.check("!P.view.land&&P.onWheels()&&P.sampling.peakDraws>=0")
    assert not g.versions and not g.errors
    g.tap('rotate')
    g.reload()
    g.check("!P.view.land&&!P.book.story")
    print('PASS handover, cancellation, repeated toggle and fresh session')
    p.context.close()


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('directory',type=Path)
    parser.add_argument('--gestures-only',action='store_true')
    args=parser.parse_args()
    with browser(args.directory) as (b,url):
        if not args.gestures_only:sweep(b,url)
        gestures(b,url)
        gestures(b,url,True)
