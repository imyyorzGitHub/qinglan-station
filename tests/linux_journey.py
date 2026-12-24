"""Play the first chapter in the Linux export by sending X11 mouse and keyboard events.
Runs in a fresh Xvfb and a disposable HOME. Does not write any game save itself.
Requires Linux/x86-64, Xvfb, libXtst, ImageMagick import, Mesa and xkbcomp.
"""
import argparse, ctypes as C, json, os, shutil, subprocess as sp, tempfile, time
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--binary',type=Path,default=root/'build/linux/Windbell.x86_64')
parser.add_argument('--out',type=Path,default=root/'build/qa/linux')
parser.add_argument('--delay',type=float,default=1.,help='increase for slower machines')
opts=parser.parse_args()
exe=opts.binary.resolve()
out=opts.out.resolve()
out.mkdir(parents=True,exist_ok=True)
needed=['Xvfb','xkbcomp','import','identify']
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

def journey():
    end=time.monotonic()+90
    while True:
        assert game.poll() is None and time.monotonic()<end,'start'
        check=out/'loading.png'
        sp.run(['import','-window','root',str(check)],env=env,check=True)
        if float(sp.check_output(['identify','-format','%[fx:standard_deviation]',str(check)]))>.16:break
        wait(.55)
    wait(1.67)
    shot('title')
    click(385,577,1.22)
    shot('opening')
    press('Escape',.76)
    until('chapter start',lambda d:d.get('introduced'))
    press('m',.64)
    shot('map')
    press('Return',12.7)
    shot('first-delivery')
    press('Escape',.43)
    until('parcel arrived',lambda d:d.get('delivered'))
    press('t',13.7)
    shot('source')
    press_until('1','inlet',lambda d:d.get('gates',[3])[0]==0,30)
    for piece,level in [(2,1),(2,2),(3,2)]:
        press(str(piece),.5)
        until('turn '+str(piece),lambda d:d['gates'][piece-1]==level)
    until('water on',lambda d:d.get('water'))
    wait(1.54)
    shot('waterwheel')
    press('Escape',.85)
    press('t')
    until('flour',lambda d:d.get('milled'),15)
    wait(.84)
    shot('mill')
    for i in range(3):
        mask=1<<i
        press('t')
        until('shaking '+str(i),lambda d:d['shaken']&mask,14)
        wait(1.52)
        shot('fruit'+str(i))
        for _ in range(2):
            old=state()['fruit_bits']
            if (old&(3<<(2*i)))==(3<<(2*i)): break
            press('t')
            until('fruit '+str(i),lambda d:d['fruit_bits']!=old,6)
            wait(.64)
        assert state()['picked'][i]
    press('t',4.38)
    press_until('1','first_pie',lambda d:len(d['tray'])==1,12)
    shot('prep')
    press('BackSpace',.58)
    until('ingredients refunded',lambda d:not d['tray'])
    press('b',.5)
    shot('ledger')
    press('b',.37)
    for i,k in enumerate('1212'):
        press(k,.57)
        until('recipe '+str(i),lambda d:len(d['tray'])==i+1)
    shot('tray')
    press('Return',.74)
    until('tray taken',lambda d:d['phase']==1)
    assert state()['tray']==[0,1,0,1]
    press('t',1.89)
    shot('bake')
    until('baked gently',lambda d:d['phase']==2,35)
    wait(1.1)
    press('t')
    until('counter open',lambda d:d['phase']==3,13)
    wait(1.69)
    for j in range(4):
        d=state()
        available=[i for i in range(4) if i not in d['sold']]
        intended=available[(1+2*j)%len(available)]
        key=str(4-intended)
        shot('customer'+str(j))
        press_until(key,'serve'+str(j),lambda d:len(d['sold'])==j+1,22)
        wait(1.84)
    until('sold out',lambda d:d['phase']==4 and d['tender']==10)
    wait(2.26)
    shot('till')
    press('t',12.95)
    shot('repair')
    press('Escape',.51)
    until('paid',lambda d:d.get('repaired') and d.get('tender')==0)
    press('t',13.61)
    shot('bell')
    press('space',1.67)
    shot('copper')
    for i in range(3):
        press('space',1.54)
    until('rang',lambda d:d.get('rang'))
    wait(1.73)
    press('Escape',1.85)
    shot('ship')
    press('Return',1.21)
    press('t',12.86)
    shot('mother')
    press('Escape',1.55)
    until('home',lambda d:d.get('home'))
    shot('home')
    wait(5.68)
    shot('last')
    press('Escape',.82)
    press('t',12.9)
    shot('loft')
    press('t',3.46)
    shot('sleep')
    press('Return',2.)
    until('morning',lambda d:d.get('day')==2)
    d=state()
    assert d['archive'][0][3]==10 and d['trades']==0
    assert d['phase']==0 and d['water'] and d['home'] and d['tray']==[]
    shot('morning')
    press('p',.65)
    press('space',.94)
    press('Escape',.67)
    shot('end')
    assert list(Path(tmp).rglob("Windbell-*.png")),"photo"
    (out/'playthrough.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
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

