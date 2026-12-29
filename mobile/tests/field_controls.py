"""Follow visible markers on the release ZIP, with no game automation bridge.

Use a synthetic touch stream via CDP in Chromium. In WebKit, Playwright
accepts touchscreen taps, and a mouse pointer supplies continuous drags.
No game state is read, forged, saved or uploaded. The three-frame wait
allows a tap to repaint the status even on software WebGL.
"""
import argparse
from pathlib import Path
from zipfile import ZipFile
from tempfile import TemporaryDirectory
from mobile_page import browser, mobile
from archive import inspect_bundle

def check(client,url,engine,out):
    errors,requests=[],[]
    p=mobile(client,(390,844),errors=errors)
    p.set_default_timeout(120000)
    def btn(name):return p.locator('[data-id="'+name+'"]').first
    def tap(name):btn(name).tap()
    def wait(name):btn(name).wait_for(state='visible')
    def shot(name):
        if out:p.screenshot(path=out/(name+'.png'))
    def next_frames(count=2):
        p.evaluate("""n=>new Promise(done=>{
          const next=()=>requestAnimationFrame(()=>--n?next():done(true))
          next()
        })""",count)
    def stick(option):
        tap('diary');tap('leaf-3');tap('stick-'+str(option));tap('leave');wait('goal')
        next_frames()
    pad=p.locator('#walk-pad')
    tag=p.locator('#waypoint')

    if engine=='chromium':
        driver=p.context.new_cdp_session(p)
        def finger(key,x,y):
            pts=[] if key=='End' else [dict(x=x,y=y,id=3,radiusX=5,radiusY=5,force=.71)]
            driver.send("Input.dispatchTouchEvent",dict(type="touch"+key,touchPoints=pts))
    else:
        def finger(key,x,y):
            if key=='Start':
                p.mouse.move(x,y);p.mouse.down()
            elif key=='End':p.mouse.up()
            else:p.mouse.move(x,y)
    def drag(x,y,dx,dy,stick=False):
        finger('Start',x,y)
        for i in range(1,5):finger('Move',x+dx*i/4,y+dy*i/4)
        next_frames()
        assert not p.locator('#cursor').is_visible()
        assert p.locator('#walk-pad.pushed').count()==int(stick)
        finger('End',x+dx,y+dy)
        next_frames()
        assert not p.locator('#walk-pad.pushed').count()
    try:
        p.goto(url);wait('begin');p.wait_for_load_state('networkidle')
        assert p.evaluate("typeof window.Pocket==='undefined' && typeof window.xhs==='undefined'")
        p.on('request',lambda r:requests.append(r.url) if r.url.startswith(('http:','https:')) else None)
        p.context.set_offline(True)
        tap('begin');tap('skip')
        for _ in range(3):tap('next')
        wait('goal');tag.wait_for()
        next_frames()
        assert not pad.count()
        before=tag.bounding_box()
        shot('01-start')
        drag(261,506,-100,0)
        after=tag.bounding_box()
        print(engine,'portrait waypoint',before,after,flush=True)
        assert abs(before['x']-after['x'])+abs(before['y']-after['y'])>8
        assert '停一停' not in btn('goal').inner_text()
        shot('02-panned')
        tap('focus')
        p.set_viewport_size(dict(width=844,height=390))
        pad.wait_for()
        box=pad.bounding_box()
        assert box['x']+box['width']<200
        drag(box['x']+box['width']/2,box['y']+box['height']/2,32,-18,stick=True)
        drag(565,234,-100,0)
        shot('03-stick')
        print(engine,'landscape stick',box,flush=True)
        stick(1);assert not pad.count()
        p.set_viewport_size(dict(width=390,height=844))
        next_frames()
        stick(2);pad.wait_for()
        shot('04-optional')
        stick(0);assert not pad.count()
        tap('goal');p.get_by_text('停一停',exact=True).wait_for()
        drag(262,480,-65,-12)
        assert '停一停' in btn('goal').inner_text()
        tap('goal');next_frames(3);wait('goal')
        assert '停一停' not in btn('goal').inner_text()
        assert '给陶叔送海盐包' in btn('goal').inner_text()
        shot('05-stopped')
        # No viewport resize or native orientation support during these taps.
        tap('rotate');pad.wait_for();next_frames()
        assert '竖屏' in btn('rotate').inner_text()
        assert p.evaluate('[innerWidth,innerHeight]')==[390,844]
        box=pad.bounding_box()
        assert box['x']<120 and box['y']<120,box
        drag(box['x']+47,box['y']+47,29,15,stick=True)
        shot('06-locked')
        tap('diary');tap('leaf-3');wait('screen-right')
        drag(68,456,160,0)
        assert p.locator('#spread').evaluate('s=>s.scrollTop')>80
        tap('screen-right')
        tap('leave');pad.wait_for();next_frames()
        box=pad.bounding_box()
        assert box['x']>200 and box['y']>600,box
        drag(box['x']+47,box['y']+47,-31,-17,stick=True)
        shot('07-reversed')
        tap('rotate');next_frames()
        assert not pad.count() and '横屏' in btn('rotate').inner_text()
        assert '给陶叔送海盐包' in btn('goal').inner_text()
        shot('08-restored')
        assert not errors and not requests,(errors,requests)
        print('PASS',engine,client.version,'pan, walking, stick, locked window, left/right and restore',flush=True)
    except Exception:
        print(p.locator('#hud').inner_text()[:230],flush=True)
        shot('failure')
        raise
    finally:p.context.close()

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('archive',type=Path)
    ap.add_argument('--out',type=Path)
    ap.add_argument('--engine',choices=['chromium','webkit'],default='chromium')
    args=ap.parse_args()
    if not __debug__:ap.error('Enable Python assertions')
    print('ZIP',inspect_bundle(args.archive)['sha256'],flush=True)
    if args.out:args.out.mkdir(parents=True,exist_ok=True)
    with TemporaryDirectory() as folder:
        with ZipFile(args.archive) as z:z.extractall(folder)
        with browser(folder,engine=args.engine) as (client,url):
            check(client,url,args.engine,args.out)
