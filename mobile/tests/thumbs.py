"""Touch controls with real independent touch IDs and no gamepad.

The board and transaction tests use one pointer. This suite exercises the
only place a second pointer is allowed, the town itself.
"""
import argparse
from pathlib import Path

from chapter import Touch
from mobile_page import browser


def test(b,url,size,legacy,shots):
    g=Touch(b,url,size,not shots,shots)
    p=g.page
    w,h=size
    if legacy:
        p.add_init_script("Object.defineProperty(window,'PointerEvent',{value:undefined})")
        g.reload()
    p.evaluate("P.change({story:2})")
    def restart():
        p.evaluate("P.inputCancel();P.landHere(-2.761,2.297,.171);P.toVillage(true)")
        p.evaluate("P.village.zoom=1")
        g.step(.07)
    def at(name):
        r=p.locator('[data-id="'+name+'"]').first.bounding_box()
        return r["x"]+r["width"]*.5,r["y"]+r["height"]*.5
    def send(phase,*points):
        g.driver.send("Input.dispatchTouchEvent",dict(type="touch"+phase,touchPoints=[
            dict(x=x,y=y,id=k,radiusX=5,radiusY=5,force=.7) for k,x,y in points]))
        if phase=="Move":p.wait_for_timeout(66)
    def advance(n):
        p.evaluate("n=>P.advance(n)",n)
        g.step(.022)
    def clear():
        g.check("!P.input&&!P.partner&&!P.village.held")
    def capture(key):
        if shots:g.capture(f"two-{w}-{key}")
    restart()
    x,y=round(.275*w),round(.63*h)
    a=(11,x,y)
    r=(11,x+55,y-18)
    fly=(35,*at("fly"))
    # Hold a run, tap the jump button, release only the jump.
    send("Start",a)
    send("Move",r)
    advance(5)
    g.check("P.village.held&&P.village.speed>1")
    send("Start",r,fly)
    g.check("P.village.air>0&&P.village.held&&P.partner")
    send("End",fly)
    advance(6)
    g.check("P.input&&!P.partner&&P.village.air&&!P.village.fly&&P.village.held")
    capture("jump")
    send("End")
    clear()
    advance(48)
    g.check("!P.village.air&&P.village.speed<.1")

    # A sustained jump glides. Lift the first thumb this time and steer with
    # the remaining one, keeping its original hold time.
    restart()
    send("Start",a)
    send("Move",r)
    send("Start",r,fly)
    advance(12)
    g.check("P.village.fly&&P.village.held")
    send("End",r)
    g.check("P.input.button==='fly'&&!P.partner&&!P.village.held")
    send("Move",(35,fly[1]-64,fly[2]-65))
    advance(10)
    g.check("P.village.fly&&P.village.held&&P.village.y>P.heightAt(P.village.x,P.village.z)+.4")
    capture("sail")
    send("End")
    clear()
    g.tap("fly",.064)
    g.check("!P.village.fly")
    advance(72)

    # Takeoff first, then add a different finger for steering.
    restart()
    send("Start",fly)
    send("Start",fly,a)
    send("Move",fly,r)
    advance(16)
    g.check("P.village.fly&&P.village.held&&P.partner.steer")
    send("End",fly)
    g.check("P.input.steer&&!P.partner&&P.village.held")
    send("End")
    clear()
    # A single thumb can fly and steer without lifting or hopping controls.
    restart()
    send("Start",fly)
    send("Move",(35,fly[1]-73,fly[2]-61))
    advance(18)
    g.check("P.village.fly&&P.village.held&&P.input.steer")
    send("End")
    clear()

    # A camera thumb changes the heading of the existing run in real time.
    # The other thumb is never forced to re-centre after a full swipe.
    restart()
    look=(24,round(w*.81),round(h*.47))
    left=(24,look[1]-98,look[2]+14)
    send("Start",a)
    send("Move",r)
    send("Start",r,look)
    send("Move",r,left)
    advance(8)
    g.check("P.village.turn>.5 && P.village.held.relative && !P.input.pinch && P.village.zoom===1")
    send("End",left)
    g.check("P.village.held&&P.input.steer")
    send("Move",(11,w-22,y))
    send("Move",(11,w-123,y))
    g.check("P.village.held.dx<-.8")
    send("Cancel")
    clear()
    # When both thumbs start at rest the gesture is a pinch.
    restart()
    q=(24,round(w*.7),y)
    send("Start",a,q)
    send("Move",(11,x-54,y),(24,q[1]+54,y))
    advance(1)
    g.check("P.village.zoom<.88&&!P.village.held&&!P.village.trail.length")
    capture("pinch")
    send("End",(11,x-54,y))
    send("Move",(24,q[1]+35,y+21))
    send("End")
    clear()
    g.check("!P.village.trail.length&&P.village.speed===0")
    g.tap("focus")
    g.check("P.village.zoom===1")

    # Host interruption while jumping. Additional up events cannot reopen
    # controls, accidentally re-enter the page or leave behind a ghost stick.
    restart()
    send("Start",a)
    send("Move",r)
    send("Start",r,fly)
    p.evaluate("P.pauseGame(true)")
    clear()
    send("End")
    p.evaluate("P.pauseGame(false)")
    g.step(.08)
    clear()
    restart()
    send("Start",a)
    send("Move",r)
    send("Start",r,fly)
    p.set_viewport_size(dict(width=h,height=w))
    p.evaluate("P.resize()")
    clear()
    send("End")
    p.set_viewport_size(dict(width=w,height=h))
    p.evaluate("P.resize()")
    advance(35)
    clear()
    g.expect("town")
    # A second finger on the map or menu while dragging must not navigate.
    restart()
    send("Start",a)
    send("Move",r)
    send("Start",r,(35,*at("diary")))
    send("End")
    g.step(.06)
    g.expect("town")
    clear()
    # The local phone emulator dispatches an extra detail=0 click with
    # the same coordinates after a tap. It can arrive after a slow frame,
    # even on controls whose release handler already ran the whole action.
    def echo(name, x, y):
        p.evaluate("""([id,x,y])=>{
            const e=document.querySelector('[data-id="'+id+'"]');
            e.dispatchEvent(new MouseEvent("click",{bubbles:true,detail:0,clientX:x,clientY:y}));
        }""",[name,round(x),round(y)])

    restart()
    xy=at("goal")
    p.touchscreen.tap(*xy)
    p.wait_for_timeout(112)
    g.check("P.village.walking")
    echo('goal',*xy)
    g.check("P.village.walking")
    # A real independent second tap is still allowed to stop the walk.
    p.touchscreen.tap(*xy)
    g.check("!P.village.walking")
    p.evaluate("P.change({story:3});P.setStage('sluice')")
    g.step(.13)
    for i in (0,1,1,2):
        name="gate"+str(i)
        xy=at(name)
        before=p.evaluate("P.stage.moved")
        p.touchscreen.tap(*xy)
        echo(name,*xy)
        assert p.evaluate("P.stage.moved")==before+1,(size,legacy,name)
        g.step(.12)
    g.check("P.stage.connected===3")
    restart()
    # Zero-coordinate activations via Enter must continue to work.
    p.locator('[data-id=goal]').first.focus()
    p.keyboard.press("Enter")
    g.check("P.village.walking")
    assert not g.errors,g.errors
    print("PASS",size,"touch fallback" if legacy else "pointer events","two thumbs, one thumb, orbit, pinch, blur and rotation")
    p.close()


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("directory")
    parser.add_argument("--shots",type=Path)
    parser.add_argument("--case",choices=("all","portrait","landscape","legacy"),default="all")
    args=parser.parse_args()
    if args.shots:args.shots.mkdir(parents=True,exist_ok=True)
    with browser(args.directory) as (b,url):
        for k,size in [("portrait",(390,844)),("landscape",(844,390)),("legacy",(340,646))]:
            if args.case in ("all",k):test(b,url,size,k=="legacy",args.shots)
