"""Local integration test. Run after 'bash tools/build.sh Web'.

The isolated browser only visits a loopback server for this build. No user
storage is touched. It uses normal keyboard, clicks and exported save files.
"""
from pathlib import Path
import argparse, json, shutil, sys
import functools
from http.server import ThreadingHTTPServer
from threading import Thread
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'tools'))
from serve import Handler

parser = argparse.ArgumentParser()
parser.add_argument('--root',type=Path,default=root/'build/site')
parser.add_argument('--out',type=Path,default=root/'build/qa/web')
parser.add_argument('--chromium',default=shutil.which('chromium') or None)
parser.add_argument('--touch',action='store_true')
args = parser.parse_args()
site = args.root.resolve()
out = args.out.resolve()
out.mkdir(exist_ok=True, parents=True)
assert (site/'index.html').is_file(), f'export the Web preset to {site}'
errors=[]

def test(browser,url):
    page=browser.new_page(viewport={'width':1152,'height':648},has_touch=args.touch,locale='zh-CN')
    page.set_default_timeout(55000)
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.on('filechooser',lambda event:print('file chooser opened',flush=True))
    page.on('requestfailed',lambda req:errors.append(str(req.url)+' '+str(req.failure)))
    def console(msg):
        if msg.type in ['error','warning']:print(msg.text[:700],flush=True)
        if 'SCRIPT ERROR' in msg.text or 'FATAL' in msg.text:errors.append(msg.text)
    page.on('console',console)
    wait=page.wait_for_timeout
    def click(x,y,delay=500):
        if args.touch:page.touchscreen.tap(x*.8,y*.8)
        else:page.mouse.click(x*.8,y*.8)
        wait(delay)
    def key(k,delay=680):
        page.keyboard.press(k)
        wait(delay)
    def capture(name):
        wait(400)
        page.screenshot(path=str(out/(name+'.png')))
        print(name,flush=True)
    def ready():
        page.wait_for_selector('#gate',state='detached')
        wait(550)
    def save(name,suffix,button_y):
        with page.expect_download(timeout=18000) as response:click(430,button_y)
        download=response.value
        assert download.suggested_filename.endswith(suffix)
        path=out/(name+suffix)
        download.save_as(str(path))
        return path
    page.goto(url,wait_until='domcontentloaded')
    ready()
    capture('title')
    click(499,672,720)
    click(630,682)
    capture('outline')
    click(436,585,850)
    capture('start_dual')
    key('Escape',1000)
    key('m')
    key('1',1050)
    key('3',1100)
    capture('market')
    for x in [323,891,1318]:click(x,567)
    click(1240,721,700)
    capture('receipt_03')
    key('Escape',950)
    key('j')
    click(745,505,650)
    capture('my_solution')
    key('Escape')
    click(440,699)
    capture('backup')
    progress=save('first','.json',362)
    obj=json.loads(progress.read_text(encoding='utf8'))
    assert obj['done']=={'2':'1.3'},obj['done']
    report=save('first','.md',521)
    notes=report.read_text(encoding='utf8')
    assert '21 MOP' in notes and '40.6' not in notes
    for filename,tag in [(report,'invalid'),(progress,'valid')]:
        wait(1100)
        with page.expect_file_chooser(timeout=22000) as chooser:
            click(420,444)
            capture('picker_'+tag)
        chooser.value.set_files(str(filename))
        wait(1150)
        capture(tag)
    click(914,539,1180)
    capture('restored')
    wait(2000)
    page.reload()
    ready()
    key('m')
    key('4',1200)
    key('4',1020)
    click(941,256)
    click(1225,721)
    capture('gap_feedback')
    click(957,367)
    click(1225,721)
    key('Enter',930)
    capture('report')
    click(935,558)
    click(1227,718)
    capture('receipt_14')
    key('Escape',960)
    key('j')
    capture('journal')
    click(440,697)
    progress=save('second','.json',362)
    second=json.loads(progress.read_text(encoding='utf8'))
    assert second['done']=={'2':'1.3','13':'3.S3'},second['done']
    assert second['errors'].get('13.0')==1,second['errors']
    assert len(second['solved'])==3,second['solved']
    assert not errors,errors
    print('WEB PASS. Stamps, diagnostics, report, backup, restore and reload.',flush=True)

with ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Handler,directory=str(site))) as server:
    Thread(target=server.serve_forever,daemon=True).start()
    try:
        with sync_playwright() as pw:
            browser=pw.chromium.launch(headless=True,executable_path=args.chromium,
                args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader','--disable-dev-shm-usage','--disable-background-timer-throttling'])
            try:test(browser,'http://127.0.0.1:%d/'%server.server_port)
            finally:browser.close()
    finally:server.shutdown()
