"""Play every exercise in the exported Linux game via mouse and keyboard.
Runs in a fresh Xvfb and a disposable HOME. Does not write any game save itself.
Requires Linux/x86-64, Xvfb, libXtst, ImageMagick import, Mesa and xkbcomp.
"""
import argparse, ctypes as C, json, os, shutil, subprocess as sp, tempfile, time
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--binary',type=Path,default=root/'build/linux/Qinglan.x86_64')
parser.add_argument('--out',type=Path,default=root/'build/qa/linux')
parser.add_argument('--delay',type=float,default=1.,help='increase for slower machines')
opts=parser.parse_args()
exe=opts.binary.resolve()
out=opts.out.resolve()
out.mkdir(parents=True,exist_ok=True)
needed=['Xvfb','xkbcomp','import']
assert all(shutil.which(k) for k in needed),needed
x11=C.CDLL('libX11.so.6')
xt=C.CDLL('libXtst.so.6')
x11.XOpenDisplay.restype=C.c_void_p
x11.XStringToKeysym.restype=C.c_ulong
x11.XKeysymToKeycode.restype=C.c_uint

def wait(dt):time.sleep(opts.delay*dt)
def press(k,dt=.22):
    key=x11.XKeysymToKeycode(display,x11.XStringToKeysym(k.encode('ascii')))
    assert key,k
    xt.XTestFakeKeyEvent(display,key,1,0)
    xt.XTestFakeKeyEvent(display,key,0,0)
    x11.XFlush(display)
    wait(dt)
def click(x,y,dt=.17):
    xt.XTestFakeMotionEvent(display,0,int(x),int(y),0)
    xt.XTestFakeButtonEvent(display,1,1,0)
    xt.XTestFakeButtonEvent(display,1,0,0)
    x11.XFlush(display)
    wait(dt)
def shot(name):
    sp.run(['import','-window','root',str(out/(name+'.png'))],env=env,check=True)
def state():
    if not save.is_file():return {}
    return json.loads(save.read_text(encoding='utf8'))
def until(description,test,timeout=5):
    end=time.monotonic()+timeout*opts.delay
    while time.monotonic()<end:
        assert game.poll() is None,'Game exited'
        if test(state()):return
        time.sleep(.08)
    shot('failure')
    raise AssertionError((description,state()))
def number(x,y,v):
    click(x,y,.19)
    for char in str(v):press('period' if char=='.' else char,.068)
    press('Return',.16)
def rows(*selections):
    for i,j in enumerate(selections):
        click([656,938,1220][j],(253+101*i if len(selections)==4 else 257+128*i))
def choice(i):click(900,253+117*i)
def plot(x,y):click(573+72*x,544-72*y)
def tickets():
    for x in (323,891,1318):click(x,567,.43)
def edge():
    plot(0,4)
    click(1037,550)
    plot(1.5,2.5)
def transpose():
    for i,n in enumerate([1,2,6,2,1,5,3,1,4,12,10]):
        number([737,955,1183][i%3],356+(i//3)*55 if i<9 else 526,n)
def ledger(x=None,p=None,record=False):
    press('v',.5)
    if record:
        click(1036,345)
        click(1242,456)
    if x:
        for i,n in enumerate(x):
            if n is not None:number(957,249+i*48,n)
    if p:
        for i,n in enumerate(p):number(722+i*306,455,n)
def interval():
    # True on-screen slider, then both "remember" buttons.
    click(765,258)
    click(721,519)
    click(1111,258)
    click(1147,519)
steps=[
    [lambda:rows(0,1,2,1),lambda:rows(0,1,2),lambda:choice(1)],
    [lambda:rows(0,1,2,0),lambda:rows(1,0,2,1),lambda:choice(2)],
    [tickets],
    [lambda:plot(1,3),lambda:plot(2,2)],
    [edge],
    [lambda:rows(0,1,2)],
    [lambda:rows(1,2,0,1),lambda:rows(0,2,1)],
    [transpose,lambda:rows(1,0,2),lambda:ledger(p=(2,3))],
    [lambda:ledger((5,1,None,1)),lambda:ledger((4,0,None,2),(2.5,2.5))],
    [lambda:ledger((6,None,0,1),record=True),lambda:rows(1,0,2,1)],
    [lambda:rows(1,0,2,1),lambda:ledger((6,0,0,None)),lambda:rows(0,2,0,2)],
    [lambda:ledger((0,None,3,4),(2.25,3)),lambda:ledger(p=(2.15,3.2)),interval],
    [lambda:click(939,494),lambda:ledger((None,8,7,0),(2.1,3.4)),lambda:rows(2,1,0,2)],
    [lambda:choice(1),lambda:click(935,560)]
]

def journey():
    wait(5)
    shot('title')
    starts=[0,3,6,10]
    for m,tasks in enumerate(steps):
        if m in starts:
            if m!=0:press('Escape',1.38)
            press('m',.56)
            press(str(starts.index(m)+1),1.43)
            press('1',.9)
        for s,perform in enumerate(tasks):
            if s or m not in starts:press('Return',.9)
            ident=f'{m}.{s}'
            until('entered '+ident,lambda d:d.get('last')==m and d['part'].get(str(m))==s)
            print(f'Playing {m+1:02d} / {s+1}',flush=True)
            perform()
            click(1216,721,.45)
            until('successful submission '+ident,lambda d:ident in d.get('solved',{}),3.)
        assert str(m) in state()['done'],m
        if m in [2,4,7,9,11,13]:shot('solved_%02d'%(m+1))
    press('Return',.84)
    shot('receipt')
    d=state()
    assert len(d['done'])==14 and len(d['solved'])==31
    assert d.get('milestone') is True
    assert d['errors']=={} and d['hints']=={} and d['draft']=={}
    (out/'playthrough.json').write_text(json.dumps(d,indent=2,ensure_ascii=False),encoding='utf8')
    print('LINUX PASS. Played all 31 steps. 14 stamps. Receipt opened.',flush=True)

with tempfile.TemporaryDirectory(prefix='qinglan-test-') as tmp:
    save=Path(tmp)/'data/QinglanStation/summer-v1.json'
    with (out/'xvfb.log').open('wb') as xlog, (out/'game.log').open('wb') as glog:
        xvfb=sp.Popen(['Xvfb','-displayfd','1','-screen','0','1440x810x24','-nolisten','tcp',
                      '-noreset','-extension','MIT-SHM'],stdout=sp.PIPE,stderr=xlog)
        try:
            code=xvfb.stdout.readline().strip().decode('ascii')
            assert code.isdecimal(),xlog.name
            name=':'+code
            display=C.c_void_p(x11.XOpenDisplay(name.encode('ascii')))
            assert display
            env=dict(os.environ,HOME=tmp,XDG_DATA_HOME=tmp+'/data',XDG_CACHE_HOME=tmp+'/cache',
                     XDG_CONFIG_HOME=tmp+'/config',DISPLAY=name,LIBGL_ALWAYS_SOFTWARE='1')
            game=sp.Popen([str(exe),'--display-driver','x11','--audio-driver','Dummy','--disable-vsync',
                           '--resolution','1440x810','--position','0,0'],cwd=tmp,env=env,stdout=glog,stderr=sp.STDOUT)
            try:journey()
            finally:
                game.terminate()
                game.wait(15)
                x11.XCloseDisplay(display)
        finally:
            xvfb.terminate()
            xvfb.wait(12)

