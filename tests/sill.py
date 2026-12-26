"""Play the roof interaction independently of the large main Web package."""
import argparse
from functools import partial
from http.server import ThreadingHTTPServer
from threading import Thread
from pathlib import Path
import shutil
import sys
import time
from playwright.sync_api import sync_playwright
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
from serve import Handler
from windowseat import bake
parser=argparse.ArgumentParser()
parser.add_argument('--gl',action='store_true')
parser.add_argument('--out',default='dawn')
parser.add_argument('--width',default=1360,type=int)
parser.add_argument('--still',action='store_true')
parser.add_argument('--fallback',action='store_true')
args=parser.parse_args()
site=ROOT/'build/sill/prologue'
out=site.parent/args.out
out.mkdir(parents=True,exist_ok=True)
bake(site,True)
errors=[]
def visit(browser,url):
    w=args.width
    page=browser.new_page(viewport=dict(width=w,height=round(w*9/16)),has_touch=True,locale='zh-CN',reduced_motion='reduce' if args.still else 'no-preference')
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('console',lambda msg:print('console',msg.type,msg.text[:612]))
    def state():return page.evaluate('()=> {const s=WindbellRoof;return [s.arrived,s.caught,s.pet]}')
    def snap(name):
        page.screenshot(path=str(out/(name+'.png')))
        print('shot',name,state())
    if args.fallback:page.add_init_script('window.Worker=undefined;')
    start=time.monotonic()
    page.goto(url)
    page.evaluate("document.getElementById('ink').style.width='63%'")
    if args.fallback:
        page.wait_for_timeout(330)
        snap('quiet')
        assert not state()[0]
        assert not page.locator('#invitation').is_visible()
        assert not errors,errors
        print('PASS sill without worker')
        return
    page.wait_for_function("WindbellRoof.arrived || document.getElementById('sill').hidden",timeout=25000)
    print('ready',round(time.monotonic()-start,3))
    page.wait_for_timeout(495)
    snap('hello')
    assert state()[0]
    if not args.still:
        page.touchscreen.tap(w*.725,w*9/16*.642)
        page.wait_for_function('WindbellRoof.pet===1')
        page.wait_for_timeout(249)
        snap('pat')
        assert state()[2]==1
        n=state()[1]
        page.touchscreen.tap(w*.207,w*9/16*.41)
        page.wait_for_timeout(438)
        snap('run')
        page.wait_for_function('n=>WindbellRoof.caught>n',arg=n,timeout=12000)
        snap('pounce')
        page.wait_for_timeout(790)
        snap('sit')
    page.set_viewport_size(dict(width=854,height=384))
    page.wait_for_timeout(648)
    snap('phone')
    page.set_viewport_size(dict(width=800,height=600))
    page.wait_for_timeout(733)
    snap('tablet')
    page.evaluate("document.body.classList.add('portrait')")
    page.set_viewport_size(dict(width=390,height=843))
    page.wait_for_timeout(588)
    snap('portrait')
    assert page.evaluate('WindbellRoof.hello()')==(0 if args.still else 1)
    assert page.evaluate('WindbellRoof.hello()')==0
    page.evaluate('WindbellRoof.close()')
    assert not errors,errors
    print('PASS sill',state())
with ThreadingHTTPServer(('127.0.0.1',0),partial(Handler,directory=str(site))) as server:
    Thread(target=server.serve_forever,daemon=True).start()
    try:
        with sync_playwright() as pw:
            graphics=['--ignore-gpu-blocklist','--use-gl=angle','--use-angle=gl'] if args.gl else ['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader']
            browser=pw.chromium.launch(headless=not args.gl,executable_path=shutil.which('chromium'),args=graphics+['--disable-dev-shm-usage'])
            try:visit(browser,'http://127.0.0.1:%d/'%server.server_port)
            finally:browser.close()
    finally:server.shutdown()
