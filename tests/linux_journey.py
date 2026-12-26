"""Play the first chapter in the Linux export by sending X11 mouse and keyboard events.
Runs in a fresh Xvfb and a disposable HOME. Does not write any game save itself.
Requires Linux/x86-64, Xvfb, libXtst, ImageMagick import/convert, Mesa and xkbcomp.
"""
import argparse, ctypes as C, json, os, shutil, subprocess as sp, tempfile, time
from pathlib import Path
from journey import play,collect,voyage,luncheon
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--binary',type=Path,default=root/'build/linux/Windbell.x86_64')
parser.add_argument('--out',type=Path,default=root/'build/qa/linux')
parser.add_argument('--delay',type=float,default=1.,help='increase for slower machines')
parser.add_argument('--camera',action='store_true',help='Only test the camera, including backing out during exposure')
parser.add_argument('--courier',action='store_true',help='Unlock the clockwork duck, send off a round and make another pie')
parser.add_argument('--picnic',action='store_true',help='Play through two days with an open-air lunch')
parser.add_argument('--voyage',action='store_true',help='Sail with Mum and bake the ferry order after the first day')
opts=parser.parse_args()
if opts.voyage and (opts.courier or opts.picnic):parser.error('Choose a second-day route')
exe=opts.binary.resolve()
out=opts.out.resolve()
out.mkdir(parents=True,exist_ok=True)
needed=['Xvfb','xkbcomp','import','identify','convert']
assert all(shutil.which(k) for k in needed),needed
x11=C.CDLL('libX11.so.6')
xt=C.CDLL('libXtst.so.6')
x11.XOpenDisplay.restype=C.c_void_p
x11.XStringToKeysym.restype=C.c_ulong
x11.XKeysymToKeycode.restype=C.c_uint

began=time.monotonic()
def wait(dt):time.sleep(opts.delay*dt)
def press(k,dt=.22):
    key=x11.XKeysymToKeycode(display,x11.XStringToKeysym(k.encode('ascii')))
    assert key,k
    xt.XTestFakeKeyEvent(display,key,1,0)
    xt.XTestFakeKeyEvent(display,key,0,0)
    x11.XFlush(display)
    wait(dt)
def hold(k,description,finished):
    key=x11.XKeysymToKeycode(display,x11.XStringToKeysym(k.encode('ascii')))
    assert key,k
    xt.XTestFakeKeyEvent(display,key,1,0)
    x11.XFlush(display)
    try:
        until(description,finished,12)
    finally:
        xt.XTestFakeKeyEvent(display,key,0,0)
        x11.XFlush(display)
    wait(.34)
def click(x,y,dt=.17):
    xt.XTestFakeMotionEvent(display,0,int(x*2/3),int(y*2/3),0)
    xt.XTestFakeButtonEvent(display,1,1,0)
    xt.XTestFakeButtonEvent(display,1,0,0)
    x11.XFlush(display)
    wait(dt)
def shot(name):
    print("%6.1fs"%(time.monotonic()-began),name,flush=True)
    sp.run(['import','-window','root',str(out/(name+'.png'))],env=env,check=True)
def state():
    try: return json.loads(save.read_text(encoding='utf8'))
    except (FileNotFoundError, json.JSONDecodeError): return {}
def until(description,test,timeout=5):
    end=time.monotonic()+timeout*opts.delay
    while time.monotonic()<end:
        assert game.poll() is None,'Game exited'
        if test(state()):return
        time.sleep(.08)
    shot('failure')
    raise AssertionError((description,state()))
def press_until(k,description,test,timeout=12):
    deadline=time.monotonic()+timeout*opts.delay
    while not test(state()):
        if time.monotonic()>=deadline:
            shot('failed_'+description)
            raise AssertionError((description,state()))
        press(k,.83)

def shutter(leave_at_once=False):
    # Photograph a real scene above the window resolution. On llvmpipe
    # the one full resolution frame can take many times longer than a
    # normal frame. Wait for the PNG end chunk, not for a timer.
    press('p',1.38)
    shot('finder' if not leave_at_once else 'finder-quick')
    photos=set(Path(tmp).rglob("Windbell-*.png"))
    start=time.monotonic()
    def developed(_d):
        for file in set(Path(tmp).rglob("Windbell-*.png"))-photos:
            if file.stat().st_size<128:continue
            with file.open('rb') as f:
                f.seek(-8,os.SEEK_END)
                if f.read(4)==b'IEND':return True
        return False
    press('space',0.)
    if leave_at_once:press('Escape',.05)
    until('finished photograph',developed,20)
    picture,=set(Path(tmp).rglob("Windbell-*.png"))-photos
    elapsed=time.monotonic()-start
    dimensions=sp.check_output(['identify','-format','%wx%h',str(picture)])
    assert dimensions==b'1920x1080',dimensions
    shutil.copyfile(picture,out/('snap-fast.png' if leave_at_once else 'snap.png'))
    print('Full 1920 x 1080 photo in %.2fs, quick exit=%s'%(elapsed,leave_at_once),flush=True)
    if not leave_at_once:press('Escape',.82)
    else:wait(.82)

def journey():
    end=time.monotonic()+90*max(1.,opts.delay)
    illustrated=False
    while True:
        assert game.poll() is None and time.monotonic()<end,'start'
        check=out/'loading.png'
        sp.run(['import','-window','root',str(check)],env=env,check=True)
        # The launch print is colourful too. Look specifically for the
        # cream button on the left of the real 960 x 540 title screen.
        light=sp.check_output(['convert',str(check),'-crop','160x32+175+365','-format','%[fx:mean]','info:'])
        if float(light)>.704:break
        if not illustrated and float(sp.check_output(['identify','-format','%[fx:standard_deviation]',str(check)]))>.132:
            shutil.copyfile(check,out/'first_light.png')
            print("%6.1fs"%(time.monotonic()-began),'first light',flush=True)
            illustrated=True
        wait(.55)
    wait(1.67)
    shot('title')
    click(385,577,1.22)
    if opts.camera:
        press('Escape',.8)
        until('chapter start',lambda d:d.get('introduced'))
        shutter()
        shot('in-town')
        shutter(True)
        shot('after-quick')
        print('CAMERA PASS. Full-size photos on both normal and immediate return.',flush=True)
        return
    d=play(press, shot, wait, until, press_until, state)
    shutter()
    shot('end')
    (out/'playthrough.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
    if opts.voyage:
        d=voyage(press,shot,wait,until,press_until,state,hold)
        (out/'freight.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        print('VOYAGE PASS. Two drinks and a plate of biscuits delivered for 14.',flush=True)
    if opts.courier or opts.picnic:
        d=collect(press, shot, wait, until, press_until, state)
        (out/'errand.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        print('COURIER PASS. Train stamped, duck returned with all supplies, ready to bake.',flush=True)
    if opts.picnic:
        d=luncheon(press,shot,wait,until,press_until,state)
        (out/'luncheon.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
        print('PICNIC PASS. Served all four guests and earned the first patch.',flush=True)
    print('LINUX PASS. Played the first day, sold four pastries, mended the bell, met Mum, opened tomorrow, saved a picture.',flush=True)

with tempfile.TemporaryDirectory(prefix='windbell-test-') as tmp:
    save=Path(tmp)/'data/QinglanWindbell/windbell-1.json'
    with (out/'xvfb.log').open('wb') as xlog,(out/'game.log').open('wb') as glog:
        xvfb=sp.Popen(['Xvfb','-displayfd','1','-screen','0','960x540x24','-nolisten','tcp',
                      '-noreset','-extension','MIT-SHM'],stdout=sp.PIPE,stderr=xlog)
        try:
            code=xvfb.stdout.readline().strip().decode('ascii')
            assert code.isdecimal(),xlog.name
            name=':'+code
            display=C.c_void_p(x11.XOpenDisplay(name.encode('ascii')))
            assert display
            env=dict(os.environ,HOME=tmp,XDG_DATA_HOME=tmp+'/data',XDG_CACHE_HOME=tmp+'/cache',
                     XDG_CONFIG_HOME=tmp+'/config',DISPLAY=name,LIBGL_ALWAYS_SOFTWARE='1')
            game=sp.Popen(["stdbuf","-oL",str(exe),'--display-driver','x11','--audio-driver','Dummy','--disable-vsync',
                           '--resolution','960x540','--position','0,0','--','--software'],cwd=tmp,
                           env=env,stdout=glog,stderr=sp.STDOUT)
            try:journey()
            finally:
                game.terminate()
                game.wait(15)
                x11.XCloseDisplay(display)
        finally:
            xvfb.terminate()
            xvfb.wait(12)

