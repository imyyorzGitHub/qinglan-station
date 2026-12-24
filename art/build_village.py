"""Build the editable coastal set and articulated courier.
Run in Blender 4.3+ with: blender --background --factory-startup -P art/build_village.py
Blender coordinates: X along coast, +Y toward water. glTF converts +Y into Godot -Z.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from gouache import *

post=collection('01 · Hillside Post')
mill=collection('02 · Flour Mill')
light=collection('03 · Sail Light')
station=collection('04 · Coastal Railway')
land=collection('05 · Summer Meadows')
growth=collection('06 · Blossom and Leaves')
props=collection('07 · Roadside')
actor=collection('08 · Courier')
people=collection('09 · Neighbours')
gull=collection('10 · Gulls')

# A common ground equation is also used by the walking controller in Godot.
def pathy(x):
    return -1.95+0.66*sin(.28*x+.4)+.23*sin(.69*x)
def level(x,y):
    return .27*sin(x*.34+.2)+.11*cos(.48*y+.4*x)+.1*cos(x*.7)+.042*(y+2)+.11*sin(.55*y-.23*x)
sites=[(-14,3.15),(-1,4.2),(11,4.8),(24,3.45)]
def ground(x,y):
    z=level(x,y)
    for i,(u,v) in enumerate(sites):
        a=max(0,min(1,(abs(x-u)-(2.82 if i in [0,3] else 2.08))/1.8))
        b=max(0,min(1,(abs(y-v)-2.25)/2.5))
        t=max(a,b); t=t*t*(3-2*t)
        z=z*t+level(u,v)*(1-t)
    if y>6.2:
        k=max(0,min(1,(y-6.2)/2.3))
        z=z*(1-k)+.42*k
    return z
def road_dist(x,y):
    dst=abs(y-pathy(x))-1.12-.12*sin(x*1.8)
    for j,(a,b) in enumerate(sites):
        dx=abs(x-a)-1.02-.21*sin(y*1.9+x)
        if y>pathy(x) and y<b:dst=min(dst,dx)
        dst=min(dst,sqrt((x-a)**2+((y-.32)*1.35)**2)-2.12)
    return dst

# Architectural vocabulary: painted timber, roof courses, arched doors and box gardens.
def roof(w,d,h,z,palette=None,metal=False):
    palette=palette or ['c94a2d','ce4528','df532c','e56030','e76d38','d45332']
    base=palette[0];light=palette[-1]
    e=w/2; l=sqrt(e**2+h**2)
    a=math.atan(h/e)
    wedge(0,0,z,w-.22,d-.5,h-.12,CHALK)
    for s in [-1,1]:
        with local((0,0,z+h),s*a,'Y'):
            block((s*l/2,0,0),(l,d,.15),base)
            block((s*l,0,-.05),(.16,d+.05,.28),DARK if not metal else base)
            for v in [-1,1]:
                block((s*l/2,v*(d/2+.03),-.02),(l+.12,.14,.26),DARK)
                block((s*l/2,v*(d/2+.075),.045),(l+.12,.09,.14),light)
            if metal:
                for i in range(int(d/.37)+1):
                    block((s*l/2,d*(i/int(d/.37)-.5),.09),(l+.02,.045,.065),light)
                for i in range(1,4):block((s*i*l/4,0,.085),(.022,d,.02),shade(base,.8))
            else:
                nx=round(l/.34);ny=round(d/.31)
                for i in range(nx):
                    for j in range(ny):
                        t=R(-.018,.018);xx=s*(i+.52)*l/nx; yy=(j+.5)*d/ny-d/2
                        block((xx,yy,.11+t),(l/nx+.045,d/ny-.007,.079),pick(palette),(0,-s*.091,0))
                        tube((xx-s*l/nx*.5,yy-d/ny*.48,.103+t),(xx+s*l/nx*.55,yy-d/ny*.48,.16+t),.052,pick(palette),6)
        for k in range(int(d/.5)+1):
            block((s*(w/2-.22),k*d/int(d/.5)-d/2,z-.11),(.41,.11,.16),WOOD,(0,a*s,0))
    for j in range(round(d/.38)):
        tube((0,j*d/round(d/.38)-d/2,z+h+.11),(0,(j+1)*d/round(d/.38)-d/2,z+h+.11),.151,light if metal else pick(palette),9,.136)
def window(x,y,z,w=.85,h=1.07,col=TEAL,shutters=True,box=False):
    with local((x,y,z)):
        block((0,0,0),(w+.17,.088,h+.18),DARK)
        block((0,-.051,0),(w,.05,h),GLASS)
        for i in [-1,1]:
            for j in [-1,1]:
                a=i*w*.25;b=j*h*.25
                block((a,-.081,b),(.46*w,.025,.46*h),"355166" if j==1 else "58899a")
                if j<0:quad((a-.19*w,-.097,b-h*.17),(a+.19*w,-.097,b+.10*h),(a+.19*w,-.097,b+.18*h),(a-.19*w,-.097,b-h*.09),"8fbbc3")
            block((i*(w*.5+.04),-.08,0),(.095,.125,h+.18),col)
            block((0,-.085,i*(h*.5+.04)),(w+.1,.13,.086),col)
            if shutters:
                xx=i*(w*.696+.11)
                block((xx,-.033,0),(w*.35,.076,h+.09),col)
                for k in range(4):block((xx+w*(k-1.5)*.087,-.08,0),(w*.078,.038,h+.07),shade(col,R(.85,1.12)))
                for t in [-1,1]:block((xx,-.11,t*h*.34),(w*.35,.05,.07),shade(col,.82))
        block((0,-.1,0),(.054,.06,h),WHITE)
        block((0,-.1,.025),(w,.055,.058),WHITE)
        block((0,-.07,-h/2-.115),(w+.36,.31,.112),STONE)
        if box:
            block((0,-.23,-h*.5-.2),(w+.26,.29,.255),WOOD)
            for i in [-1,1]:block((0,-.23,-h*.5-.21+i*.116),(w+.33,.36,.057),PLANK)
            for k in range(10):
                xx=R(-.5,.5)*w
                oval((xx,-R(.22,.34),-h*.5+R(-.12,.04)),(.143,.12,.13),pick(["608343","639633","437531"]),7,4)
                oval((xx,-.34,-h*.5+R(.01,.17)),.081,pick(["ed5c34","ffd245","fff199"]),6,4)
def door(x,y,z,w=1.05,h=1.86,col=TEAL):
    with local((x,y,z)):
        block((0,0,h*.5),(w+.24,.17,h+.1),DARK)
        disc((0,.071,h),w*.5+.12,.15,DARK,20)
        disc((0,-.077,h),w*.49,.05,col,22)
        block((0,-.11,h*.5),(w,.06,h),col)
        for i in range(7):block(((i-3)*w/7,-.14,.5),(w/7-.01,.05,.98),shade(col,R(.86,1.1)))
        for i in range(11):
            a=(i+.5)*pi/11
            block(((w*.5+.165)*cos(a),-.069,h+(w*.5+.165)*sin(a)),(.208,.25,.188),shade(STONE,R(.96,1.11)),(0,-a,0))
        for s in [-1,1]:
            for i in range(6):block((s*(w*.5+.16),-.05,(i+.5)*h/6),(.203,.25,h/6-.014),shade(STONE,R(.9,1.14)))
            block((s*w*.44,-.16,h*.5),(.097,.127,h),shade(col,.77))
        for i in range(3):block((0,-.166,.13+.91*i),(w*.97,.08,.09),shade(col,.8))
        block((0,-.153,1.5),(.75*w,.05,.75),DEEP)
        disc((0,-.128,h),w*.37,.05,DEEP,20)
        for s in [-1,1]:block((s*w*.171,-.18,1.33),(.287*w,.02,.26),GLASS)
        block((0,-.18,1.64),(.044,.05,1.02),WHITE)
        block((0,-.18,1.54),(w*.73,.05,.045),WHITE)
        oval((w*.3,-.24,.93),.069,GOLD)
        block((0,-.29,.008),(w+.53,.61,.15),STONE)
        block((0,-.62,-.08),(w+.76,.35,.1),shade(STONE,.91))
def lamp(x,y,z,s=1):
    with local((x,y,z),scale=(s,s,s)):
        beam((0,0,.32),(0,-.48,.32),.053,DEEP)
        beam((0,0,.05),(0,-.32,.29),.04,DEEP)
        tube((0,-.42,.32),(0,-.42,.20),.026,DEEP)
        cyl((0,-.42,.055),.232,.175,DEEP,6,.03)
        cyl((0,-.42,-.273),.112,.34,"ffd76c",6,.18)
        cyl((0,-.42,-.31),.15,.05,DEEP,6)
        for a,b in ring(6):tube((a*.115,b*.115-.42,-.28),(a*.176,b*.176-.42,.063),.017,DEEP,5)
def mailbox(x,y,z):
    with local((x,y,z)):
        cyl((0,0,-.09),.32,.19,DEEP,16,.321)
        cyl((0,0,.09),.24,.22,INK,16)
        cyl((0,0,.29),.29,1.05,RED,20,.29,True)
        for h,d in [(.31,.06),(.74,.028),(1.27,.071),(1.38,.06)]:cyl((0,0,h),.319,d,"ac2920",20)
        lathe((0,0,1.315),[(0,.374),(.076,.38),(.17,.269),(.22,.104),(.229,.021)],"e74524")
        block((0,-.293,1.115),(.354,.056,.113),DEEP)
        block((0,-.315,1.206),(.384,.138,.055),RED)
        block((0,-.29,.92),(.24,.055,.142),WHITE)
        for s in [-1,1]:beam((0,-.326,.898),(s*.109,-.326,.978),.016,RED)
        block((0,-.29,.56),(.27,.032,.18),"963324")
        oval((.072,-.327,.56),.035,GOLD)
def flagpole(x,y,z,h=3):
    tube((x,y,z),(x,y,z+h),.028,DARK,8)
    oval((x,y,z+h),.087,GOLD)
    quad((x,y,z+h-.08),(x,y,z+h-.59),(x+.82,y+.057,z+h-.51),(x+.91,y+.05,z+h+.065),RED)

def base(i):
    x,y=sites[i]
    return (x,y,level(x,y))
start('Hillside_Post',post,base(0))
block((0,0,2.13),(5.1,3.74,4.54),CHALK)
block((0,0,.08),(5.23,3.87,.47),STONE)
roof(5.93,4.65,1.96,4.35)
for i in [-1,1]:
    block((i*2.52,-1.911,2.2),(.151,.14,4.21),WOOD)
    with local((2.55*i,0,0),i*pi/2):
        for a in [-.88,.88]:
            window(a,0,3.4,.81,.95,TEAL,True,False)
            window(a,0,1.38,.76,1.05,TEAL,False,True)
    window(i*1.04,-1.9,3.575,.88,.86,TEAL,True,i<0)
block((0,-1.89,2.64),(5.12,.12,.119),WOOD)
block((0,-1.89,4.39),(5.12,.12,.143),WOOD)
disc((0,-2,5.13),.429,.11,WOOD,24)
disc((0,-2.107,5.13),.339,.025,GLASS,20)
for i in [1,-1]:
    block((0,-2.143,5.13),(.068,.074,.665),WHITE,(0,0 if i>0 else pi/2,0))
    beam((0,-2.012,6.24),(i*2.48,-2.012,4.41),.1,WOOD)
block((-1.17,-1.933,1.25),(2.16,.142,1.73),STONE)
window(-1.66,-2.019,1.3,.77,1.17,TEAL,False)
window(-.696,-2.019,1.3,.77,1.17,TEAL,False)
block((-1.18,-2.183,.604),(2.26,.59,.119),WOOD)
for i in range(9):
    c=WHITE if i%2 else "e04927"
    x=-1.175+(i-4)*.29
    block((x,-2.356,2.29),(.293,.993,.068),c,(.39,0,0))
    block((x,-2.81,2.029),(.294,.068,.156),c)
    disc((x,-2.78,1.984),.145,.075,c,10)
door(.975,-1.9,.067,1.036,1.7,TEAL)
lamp(2.02,-1.947,2.15,.91)
block((1,-2.043,2.72),(1.073,.12,.469),WOOD)
block((1,-2.112,2.72),(.99,.066,.39),WHITE)
for s in [-1,1]:
    block((1+s*.271,-2.165,2.72),(.033,.04,.299),RED)
    block((1,-2.165,2.72+s*.143),(.56,.04,.03),RED)
    beam((1+s*.264,-2.165,2.86),(1,-2.165,2.669),.032,RED)
for i in range(9):
    block((-1.83,.85,4.84+i*.192),(.66,.67,.195),pick(["cd986e","d9a176","c08760"]))
block((-1.83,.85,6.509),(.83,.84,.183),TILT)
block((-1.83,.85,6.63),(.614,.62,.086),DARK)
for j in range(72):
    x=R(-2.39,2.4);z=R(.24,4.3)
    if abs(x)>2.18 or z<.41 or (x<.37 and x>-.35 and z>2.9):
        block((x,-1.885,z),(R(.105,.296),.03,.107),shade(STONE,R(.95,1.14)))
for j in range(3):
    x=-2.17+j*.33
    for i in range(27-j*3):
        dx=x+.155*math.sin(i*.51+j)
        z=4.39-i*.148
        if z<2.72:dx=-2.43-.12*cos(i)
        if z<2.52 and j==1:break
        oval((dx,-2.035,z),(R(.093,.236),.094,R(.105,.19)),pick(["4a7b39","65a22d","8db931","539330"]),6,4)
mailbox(2.33,-2.99,-.02)
B.finish()

# Mill sails, lamp and train are separate objects with their pivot baked into the GLB.
start('Mill',mill,base(1))
lathe((0,0,0),[(-.39,2.095),(.25,2.038),(1.1,1.87),(3.9,1.51),(5.75,1.232),(6.13,1.21)],
      ["cca574","e0ba85","ffe7b1","ffefc5","ffe8af","e8bc84"],32)
for i in range(3):
    n=27-i
    for j in range(n):
        a=tau*(j+.49*(i%2))/n
        with local((0,0,0),a):
            block((0,-2.044+i*.051,.059+i*.242),(.469,.121,.224),pick(['d2a776','c79969','c19568','deb386','e2bd8a']),(-.145,0,0))
for i in range(82):
    z=R(.86,5.61);t=R(0,tau)
    rad=2.009-.133*z
    with local((0,0,0),t):block((0,-rad,z),(R(.149,.383),.064,R(.083,.158)),pick(['f5d7a1','f7d39c','f4cd98','edcb9b']),(-.128,0,0))
for h,r,c in [(4.43,1.56,DARK),(4.55,1.64,WOOD),(5.82,1.346,WOOD),(5.94,1.59,DARK)]:
    cyl((0,0,h),r,.146,c,32)
for i in range(16):
    with local((0,0,0),tau*i/16):
        beam((0,-1.455,4),(0,-1.83,4.54),.11,WOOD)
        tube((0,-1.794,4.59),(0,-1.794,5.15),.039,DARK)
hoop((0,0,5.165),1.79,.049,WOOD,32)
cyl((0,0,4.56),1.9,.082,PLANK,32)
for i in range(4):
    with local((0,0,0),i*pi/2):
        with local((0,-1.579,3.278),-.14,'X'):
            window(0,0,0,.58,.806,TEAL,True,False)
        if i:window(0,-1.87,1.462,.784,1.039,TEAL,False)
door(0,-1.97,.04,1,1.64)
lamp(.953,-1.846,1.98)
for i in range(7):
    r=1.652*((1-i/7)**.68)
    cyl((0,0,6.05+i*.226),r,.235,pick(["bf4124","da542b","c34823","d54c24"]),32,1.60*((1-(i+1)/7)**.68))
cyl((0,0,7.51),.108,.49,DARK,10)
oval((0,0,7.781),.163,GOLD)
flagpole(0,0,7.9,.669)
tube((0,0,5.802),(0,-2.21,5.802),.193,DARK,14)
B.finish()
mx,my,mz=base(1)
start('CanvasSails',mill,(mx,my-2.366,mz+5.802))
for k in range(4):
    with local(a=pi*k/2,axis='Y'):
        block((0,0,2.1),(.15,.177,4.23),DARK)
        block((.02,-.054,2.485),(.133,.173,3.674),PLANK)
        for i in range(5):
            x=.036+.811*i/4
            beam((x*.59,.02,1.147),(x,.072,4.28),.032,WOOD)
        for j in range(10):
            t=j/9
            w=.543+t*.374
            block((w*.5-.079,-.037,1.107+t*3.128),(w+.192,.108,.055),DARK)
            if j%2==0 and j<9:
                block((.382,-.08,1.124+t*3.108),(.102,.084,.052),GOLD)
            if j<9:
                w2=.543+(j+1)/9*.374
                z=1.121+t*3.128
                quad((.13,-.062,z),(w-.105,-.059,z),(w2-.105,-.068,z+.32),(.13,-.089,z+.32),pick(["fff5ce","ffefbb","fff2cd","fff6d9"]))
        beam((.13,-.078,1.112),(.13,-.078,4.25),.038,DARK)
        beam((.426,-.075,1.112),(.826,-.075,4.26),.037,DARK)
        beam((.18,-.088,1.105),(.768,-.088,4.284),.019,PLANK)
        block((.364,-.107,4.226),(1.135,.148,.132),TILT)
disc((0,.13,0),.489,.46,DARK)
disc((0,-.331,0),.345,.105,PLANK)
disc((0,-.444,0),.181,.08,GOLD)
for a,b in ring(8):disc((a*.399,-.337,b*.399),.039,.048,GOLD,7)
B.finish()

start('SailLight',light,base(2))
cyl((0,0,-.27),1.929,.628,"bc9572",24,1.771)
for k,(z,h,c) in enumerate([(.31,2.604,'fff4d1'),(2.914,1.496,'e2412b'),(4.41,2.328,'fff6dc')]):
    cyl((0,0,z),1.642-z*.069,h,c,36,1.642-(z+h)*.069,True)
for j in range(22):
    with local(a=tau*j/22):
        block((0,-1.671,.419),(.451,.23,.297),shade(STONE,R(.79,1.07)))
        beam((0,-1.183,6.138),(0,-1.681,6.86),.153,STONE)
        tube((0,-1.712,6.95),(0,-1.712,7.78),.033,DEEP,6)
door(0,-1.573,.151,.874,1.625,BLUE)
lamp(.984,-1.334,2.17)
for i in range(4):
    with local(a=i*pi/2):
        with local((0,-1.278,5.421),-.069,'X'):
            window(0,0,0,.49,.855,WOOD,False)
for z,r,d,c in [(6.665,1.46,.176,STONE),(6.755,1.78,.239,"b69576"),(6.986,1.857,.111,WHITE),(7.045,1.147,.227,DEEP),(7.268,1.056,1.235,"ffdf78"),(8.495,1.179,.119,DEEP),(8.608,1.264,.119,TILT)]:
    cyl((0,0,z),r,d,c,24)
for j in range(12):
    with local(a=tau*j/12):
        block((0,-1.043,7.908),(.098,.083,1.33),DEEP)
        block((0,-1.01,7.54),(.457,.036,.365),"eda945")
for h in [7.414,7.771]:
    hoop((0,0,h),1.708,.035,DEEP,33)
lathe((0,0,8.712),[(0,1.31),(.28,1.111),(.559,.86),(.75,.522),(.879,.2),(.896,.01)],RED,24,False)
cyl((0,0,9.481),.087,.84,DEEP)
oval((0,0,9.687),.186,GOLD)
B.finish()

def bench(x,y,z,a):
    with local((x,y,z),a):
        for s in [-1,1]:
            for t in [-1,1]:block((s*.819,t*.214,.233),(.094,.094,.504),DEEP)
            beam((s*.819,.214,.438),(s*.819,.34,1.022),.086,DEEP)
        for j in range(4):block((0,j*.157-.237,.469),(2.019,.14,.072),PLANK if j%2 else "c18b52")
        for j in range(2):block((0,.217+j*.046,.714+j*.18),(2.019,.062,.157),PLANK,(-.196,0,0))
start('RailwayStation',station,base(3))
metal=['216461','2c8275','287565','4b927d','5ca591']
block((0,0,1.606),(6.74,3.963,3.386),CHALK)
block((0,0,.176),(6.941,4.064,.481),STONE)
with local(a=pi/2):roof(4.885,7.647,1.276,3.358,metal,True)
for x in [-3.33,-1.229,1.229,3.33]:
    block((x,-2,1.702),(.124,.128,3.411),TEAL)
for s in [-1,1]:
    window(s*2.259,-2,1.482,1.267,1.548,TEAL,False,False)
    with local((3.38*s,0,0),pi*s/2):
        for q in [-1,1]:window(q*.966,0,1.642,1.179,1.527,TEAL,False,False)
door(0,-2,.063,1.339,1.951,TEAL)
for x in [-3.091,-1.469,1.469,3.091]:
    block((x,-3.418,1.512),(.128,.131,3.233),TEAL)
    for q in [-1,1]:beam((x,-3.418,2.341),(x+q*.566,-3.418,2.927),.097,TEAL)
    block((x,-3.419,.257),(.226,.224,.514),STONE)
    block((x,-3.419,2.877),(.214,.214,.171),GOLD)
block((0,-3.438,3.015),(7.839,.229,.191),TEAL)
for i in range(26):
    x=(i-12.5)*.302
    block((x,-2.822,3.3),(.299,2.078,.119),pick(metal[1:]),(.271,0,0))
    block((x,-3.852,2.995),(.301,.102,.137),WHITE)
    disc((x,-3.79,2.926),.149,.112,WHITE,8)
with local((0,-2.047,0)):roof(3.438,2.412,1.34,3.606,metal,True)
wedge(0,-2.963,3.263,3.064,.241,1.549,WHITE)
disc((0,-3.155,3.943),.568,.129,WOOD,32)
disc((0,-3.289,3.943),.468,.047,WHITE,32)
for a,b in ring(12):disc((a*.368,-3.344,3.943+b*.368),.031,.028,INK,6)
for x,z in [(.238,.207),(-.241,.084)]:beam((0,-3.384,3.943),(x,-3.384,3.943+z),.057,INK)
disc((0,-3.392,3.943),.052,.041,GOLD)
for x in [-1.052,1.052]:lamp(x,-2.125,2.352)
bench(2.324,-2.443,.016,0)
flagpole(0,-1.112,4.79,1.267)
B.finish()

# Single vintage railcar. X is the driving axis.
start("Railcar",station,(0,8.407,.611))
cutstone((0,0,.77),(8.864,2.486,1.076),RED,.122)
cutstone((0,0,1.897),(8.863,2.455,1.397),"ffdb94",.119)
cutstone((0,0,2.676),(9.038,2.622,.253),"604844",.133)
cutstone((0,0,2.822),(8.951,2.512,.174),"886754",.147)
for z,w in [(1.193,.107),(.427,.138)]:cutstone((0,0,z),(8.902,2.501,w),WHITE if z>1 else TILT,.12)
block((0,0,.219),(8.461,2.141,.318),DEEP)
for s in [-1,1]:
    with local(a=pi if s==1 else 0):
        for j in range(10):
            x=(j-4.5)*.798
            block((x,-1.244,1.967),(.68,.054,.984),DARK)
            block((x,-1.279,1.968),(.6,.019,.854),pick(["4a7781","36586e","40667a","537f89"]))
            block((x,-1.286,2.207),(.61,.028,.048),WHITE)
        for x in [-3,-2.154,2.154,3.0]:
            disc((x,-.764,.31),.396,.409,DEEP,12)
            disc((x,-1.178,.31),.236,.036,"736254",12)
        with local((-4.449,0,0),-pi/2):
            for i in range(3):
                block(((i-1)*.66,0,1.97),(.566,.081,1.059),DARK)
                block(((i-1)*.66,-.051,1.97),(.506,.06,.988),GLASS)
            disc((0,-.046,.96),.262,.081,DARK)
            disc((0,-.139,.96),.183,.041,"ffe78a")
            block((0,-.17,.38),(2.118,.224,.146),INK)
            for t in [-1,1]:
                disc((t*.76,-.06,.925),.093,.058,GOLD)
                disc((t*.76,-.209,.461),.143,.129,INK)
for i in range(-3,4):cutstone((i*.939,0,3.027),(.466,.883,.294),"544846")
B.finish()

# Coast. Small irregular triangles let the ochre lane merge into meadow edges.
def field(x,y):
    return sin(x*.63+y*.48)*.22 + .25*cos(x*1.41-y*.934)+.19*sin(x*2.6+y*1.48)+.33*cos(x*.211+y*.44)+.16*cos(.6*x-2*y)
def grasscolor(x,y):
    f=.5+.57*field(x,y)
    a=mix("528c49","a7c941",f)
    if f>.78:a=mix(a,"cbd44c",(f-.78)*1.2)
    if f<.25:a=mix(a,"297b56",(.25-f)*2.0)
    return a

start('RollingMeadow',land)
pts=[];cols=[];faces=[]
nx=318;ny=111
for j in range(ny+1):
    for i in range(nx+1):
        x=-25+60*i/nx+R(-.066,.066)
        y=-11.9+22*j/ny+R(-.066,.066)
        z=ground(x,y)
        d=road_dist(x,y)+R(-.094,.094)
        c=grasscolor(x,y)
        if d<.42:
            dirt=mix("eabb78","f5de9f",.456+.45*field(x*.81,y*.79)+R(-.105,.105))
            c=mix(dirt,c,(d+.061)*3.3)
        if y>7.21 and y<9.6 and (x>16 or x<-17):c=mix(c,"98835c",min((y-7.21)*3,(9.6-y)*3,1))
        for u,v in sites:
            dist=math.sqrt((u-x)**2+(v-y)**2)
            c=shade(c,1-.16*max(0,min(1,(3.7-dist)/1.46)))
        pts.append((x,y,z+max(0,min(1,d))*.021*field(x*2,y*2)))
        cols.append(shade(c,R(.975,1.021)))
        if i*j:
            a=j*(nx+1)+i
            faces.extend([(a-nx-2,a-nx-1,a),(a-nx-2,a,a-1)])
# Keep the near slope continuous when the walking camera looks across the lane.
last=0
for y in [-12.4,-13.4,-15,-17,-20,-24,-30]:
    baseidx=len(pts)
    for i in range(nx+1):
        x=pts[i][0]; k=max(0,-y-14.)/16.
        x+=(i/nx-.5)*k*35
        pts.append((x,y,ground(x,y)-.13*k))
        cols.append(grasscolor(x,y))
        if i:faces.append((baseidx+i-1,baseidx+i,last+i,last+i-1))
    last=baseidx
B.add(pts,faces,cols,True)
for i in range(1602):
    x=R(-23,34);y=R(-5,3)
    if road_dist(x,y)<.09:
        s=R(.024,.133)
        with local((x,y,ground(x,y)+.012),R(0,pi)):
            oval((0,0,0),(s,s*R(.26,.86),.015),pick(["f8df99","edb877","ddab65","ffebac","cf9952"]),6,3)
for i in range(97):
    x=-24+i*.645;y=9.92
    cutstone((x,y,-1.048),(R(.69,1.55),R(.8,3.1),R(2.63,3.1)),pick(["337d66","47785b","688763","8d9c53"]))
B.finish()

start('TinyRailway',land)
for x0,x1 in [(-52,60)]:
    for s in [-1,1]:
        block(((x1+x0)/2,8.416+s*.815,.563),(x1-x0,.123,.119),DARK)
        block(((x1+x0)/2,8.416+s*.815,.635),(x1-x0,.142,.052),"a6a496")
    for i in range(int((x1-x0)/.627)):
        x=x0+.627*i
        block((x,8.42,.476),(.216,2.455,.087),pick(["835238","956642","7f6046"]))
        if x>34 or x<-24:
            block((x,8.41,-.11),(.668,2.623,1.041),"a48053")
for x0,x1 in [(-23,-17.31),(-10.63,-3.32),(1.53,8.74),(13.25,19.81),(28.15,32.2)]:
    count=round((x1-x0)/1.641)
    y=2.74
    for j in range(count+1):
        x=x0+(x1-x0)*j/count; yy=y+.32*sin(x*.648)
        z=ground(x,yy)
        block((x,yy,z+.429),(.128,.162,1.011),WOOD)
        block((x,yy,z+.929),(.158,.197,.068),"efcf87")
        if j==0:old=(x,yy,z)
        else:
            for h in [.338,.728]:
                beam((x,yy,z+h),(old[0],old[1],old[2]+h),.101,PLANK,.138)
            old=(x,yy,z)
for x in [-20,-8.5,5.94,17.1,30.8]:
    y=4.69
    z=ground(x,y)
    tube((x,y,z),(x,y,z+5.928),.11,WOOD,9,.075)
    for h in [5.465,5.757]:
        block((x,y,z+h),(1.664,.11,.082),DARK)
        for s in [-1,1]:
            cyl((x+s*.723,y,z+h+.034),.078,.126,DEEP,7)
            cyl((x+s*.723,y,z+h+.151),.071,.073,WHITE,7)
    if x>-20:
        for i in range(2):
            pts=[]
            for j in range(21):
                t=j/20
                pts.append((px+(x-px)*t+(.72 if i else -.72),y,pz+(z-pz)*t+5.646+i*.293-(.51+.15*i)*4*t*(1-t)))
            cord(pts,.013,INK,4)
    px=x;pz=z
B.finish()
# Flowers are modeled petals around central discs. Individual leaf tips sway in the game.
def flower(x,y,z,size,colour):
    v=V((x,y,z));top=v+V((R(-.15,.15)*size,R(-.105,.105)*size,1.09*size))
    l=V((size*.027,0,0))
    quad(v-l,v+l,top+l*.63,top-l*.63,"54812e")
    a=R(0,1.37)
    ex=X;ey=V((0,sin(a),cos(a)))
    np=pick([5,6])
    pts=[];faces=[];cols=[]
    for dx,dy in ring(np):
        d=(ex*dx+ey*dy)*size*.246
        f=(ey*dx-ex*dy)*size*.116
        n=len(pts)
        pts.extend([top,top+d*.63-f,top+d-f*.55,top+d+f*.55,top+d*.63+f])
        faces.append((n,n+1,n+2,n+3,n+4))
        cols.extend([shade(colour,.93)]+[colour]*4)
    n=len(pts)
    for dx,dy in ring(6):
        pts.append(top+(ex*dx+ey*dy)*size*.091+V((0,-.006,.005)))
    faces.append(tuple(range(n,n+6)));cols.extend(['f89921']*6)
    B.add(pts,faces,cols)
def occupied(x,y):
    if y>7.03:return True
    for j,(a,b) in enumerate(sites):
        if abs(x-a)<[2.76,2.19,1.964,3.541][j] and abs(y-b)<2.21:return True
    return False
for sector in range(5):
    start("Grass_%02d"%sector,growth)
    x0=-21.25+sector*10.68
    for i in range(3655):
        x=R(x0,x0+10.68);y=R(-7.34,6.09)
        d=road_dist(x,y)
        if occupied(x,y) or d<.07:continue
        z=ground(x,y)-.025
        density=.67+.34*sin(x*2+y*1.82)+.14*cos(2.06*x-1.78*y)
        scale=R(.45,1.19)*min(1,.46+d*1.3)*(.67+density*.626)
        col=grasscolor(x,y)
        bottom=mix(col,"34703b",R(.035,.489))
        c=mix(col,pick(["d6dc50","fbec81","80bc38","a0ce4b"]),R(.3,.99))
        for k in range(rng.randrange(2,5)):
            xx=x+R(-.12,.12);yy=y+R(-.1,.1)
            h=R(.115,.344)*scale
            a=R(-.7,.7);w=R(.015,.045)*scale
            dx=R(-.72,.954)*h;dy=R(-.44,.51)*h
            B.add([(xx-w,yy-a*w,z),(xx+w,yy+a*w,z),(xx+dx,yy+dy,z+h)],[(0,1,2)],[bottom,bottom,shade(c,R(.955,1.1))])
        if rng.random()<.076 and scale>.71:
            h=R(.24,.51)*scale
            tube((x,y,z),(x+.079,y,z+h),.008,"bdb843",3,.003)
            oval((x+.093,y,z+h),(.016,.017,.067),"fff09c",4,3,(0,.35,0))
    B.finish()
    start("Wildflowers_%02d"%sector,growth)
    for j in range(80):
        x=R(x0,x0+10.68);y=R(-5.4,3.73)
        c=pick(["fffdf1","fffcee","fffdec","ffed49","ffd229","ff7641","fc8777","bcb9f9"])
        for i in range(rng.randint(3,11)):
            xx=x+R(-.59,.59);yy=y+R(-.41,.41)
            if road_dist(xx,yy)<.13 or occupied(xx,yy):continue
            flower(xx,yy,ground(xx,yy),R(.158,.413),c)
    B.finish()

def leafy_cluster(p,r,tone,high=False,detail=22):
    """Dark volume and irregular groups of painted leaf tips."""
    x,y,z=p
    w,l,h=r
    bot,mid,top=tone
    oval(p,r,[bot,top],9,6,(R(-.22,.22),R(-.15,.15),R(-.22,.22)),True)
    for i in range(detail):
        a=R(0,tau);b=R(-.99,.99);xy=sqrt(1-b*b)
        d=V((cos(a)*xy,sin(a)*xy,b))
        q=V((x+w*d.x*.945,y+l*d.y*.945,z+h*d.z*.93))
        col=mix(bot,top,min(1,.47+d.z*.54-.245*d.x+R(-.11,.22)))
        ss=R(.145,.326)*min(w,l,h)
        if high:
            oval(q,(ss*1.6,ss*1.18,ss*1.1),[shade(col,.825),col],6,4,(0,R(-.63,.63),0),True)
        for j in range(3):
            v=q+V((R(-.97,.97),R(-.88,.88),R(-.84,.84)))*ss
            dx=V((R(-.85,.89),R(-.45,.45),R(-.21,.779))).normalized()*ss*.51
            dy=V((0,R(-.18,.18),.41))*ss
            c=shade(col,R(.91,1.183))
            B.add([v,v+dx-dy*.61,v+dx*1.85,v+dx+dy*.7],[(0,1,2,3)],[col,c,c,c])

tones=[("175649","438440","a9c73c"),("195943","388239","84bc39"),("265e4c","609c32","cedb48"),("164f4d","497732","92b83f"),("1d624e","67a138","c4d54d")]
def tree(x,y,h,n):
    z=ground(x,y)-.09
    start("Trunk%02d"%n,growth,(x,y,z))
    tilt=R(-.132,.132)
    with local(a=tilt,axis='Y',scale=(h,h,h)):
        tube((0,0,-.088),(0,0,.34),.053,"654435",9,.037)
        tube((0,0,.30),(.057,-.006,.696),.039,"77513c",8,.021)
        for j in range(7):
            a=j*tau/7
            tube((cos(a)*.105,sin(a)*.1,-.015),(0,0,.213),.023,"614031",6,.026)
        top=[]
        for j in range(8):
            a=j*2.37;t=.12+.022*(7-j)
            root=V((0,0,.248+.043*j));end=V((cos(a)*t,sin(a)*t,.551+j*.046))
            c=root.lerp(end,.45)+V((.005,.018,-.044))
            tube(root,c,.026,"704536",7,.02)
            tube(c,end,.02,"68412d",7,.0075)
            top.append(end)
        top.append(V((.062,-.02,.934)))
    B.finish()
    start("TreeLeaves%02d"%n,growth,(x,y,z))
    palette=pick(tones)
    with local(a=tilt,axis='Y',scale=(h,h,h)):
        for i,v in enumerate(top):
            sz=.21 if i<7 else .225
            leafy_cluster(v,(sz*R(1.06,1.24),sz,sz*R(.74,1.05)),palette,True,19)
    B.finish()
for k,(x,y,h) in enumerate([(-21.73,2,6.08),(-19.32,4.18,7.58),(-17.87,.97,4.25),(-10.05,5.153,5.34),(-8.37,6.71,4.14),(3.25,5.992,4.94),(4.688,5.75,3.83),(14.97,5.751,4.456),(18.665,2.527,6.6),(20.24,6.223,4.176),(28.972,3.787,6.614),(32.769,.045,7.66)]):tree(x,y,h,k)
start("Hedges",growth)
for a,b in [(-21.994,-16.948),(-11.303,-9.153),(-5.42,-3.015),(.97,4.859),(8.138,9.445),(12.939,17.73),(19.695,20.683),(27.389,31.415)]:
    for k in range(1+int((b-a)/.55)):
        x=a+k*.55;y=R(1.21,2.7)
        s=R(.324,1.035)
        leafy_cluster((x,y,ground(x,y)+s*.33),(s,s*.822,s*.785),pick(tones),False,21)
for i in range(53):
    x=R(-20.76,32.6);y=R(3.951,7.034)
    if not occupied(x,y):
        s=R(.26,.842)
        leafy_cluster((x,y,ground(x,y)+s*.29),(s,s*.79,s*.711),pick(tones),False,15)
for x in [-18.76,-5.91,1.34,7.26,14.31,21.77,28.9]:
    for i in range(4):
        xx=x+R(-1.184,1.314);y=R(-7.425,-6.472)
        s=R(.29,.701)
        leafy_cluster((xx,y,ground(xx,y)+s*.23),(s,s*.719,s*.692),pick(tones),False,12)
B.finish()
start("MarketProps",props)
def crate(pos,s=.77,a=0):
    with local(pos,a,scale=(s,s,s)):
        block((0,0,.397),(.871,.88,.788),WOOD)
        for j in range(4):
            with local(a=pi*.5*j):
                for k in range(5):block((0,-.452,.082+k*.154),(.86,.059,.136),shade(PLANK,R(.89,1.21)))
                for i in [-1,1]:block((i*.402,-.489,.415),(.117,.072,.83),PLANK)
                beam((-.364,-.482,.084),(.358,-.482,.761),.089,"d29d5a")
                for k in range(2):block((0,-.465,.103+k*.637),(.972,.072,.109),PLANK)
        for j in range(7):block(((j-3)*.122,0,.8),(.113,.874,.051),"e0ab67")
def barrel(pos,s):
    with local(pos,scale=(s,s,s)):
        lathe((0,0,0),[(.01,.32),(.13,.373),(.5,.412),(.85,.373),(.97,.32)],PLANK,13,False)
        for j,r in [(0,.352),(.242,.412),(.696,.41),(.908,.356)]:cyl((0,0,j),r,.068,DEEP,13)
        cyl((0,0,.947),.29,.04,WOOD,13)
def pot(pos,s):
    with local(pos,scale=(s,s,s)):
        lathe((0,0,0),[(0,.244),(.073,.261),(.5,.359),(.512,.394),(.609,.395),(.619,.31)],"ca6030",12,False)
        cyl((0,0,.603),.324,.026,DARK,14)
        for j in range(11):
            a,b=R(-.19,.19),R(-.182,.182)
            oval((a,b,.677),(.146,.139,.167),pick(["4d8a35","8eb638","2d7f44"]),6,4)
            flower(a,b,.673,R(.22,.54),pick(["ff704d","fff99f","ffbe42","fff6d8"]))
for x,y,a in [(-16.613,.329,.32),(-16.023,.478,-.1),(-3.033,.973,-.325),(-2.22,1.084,.174),(9.279,1.12,.14),(20.063,-.199,.051),(20.941,-.047,-.094),(27.712,-.528,.22)]:
    z=ground(x,y)
    crate((x,y,z),.782,a)
    if x in [-16.613,-3.033,20.941]:crate((x,y,z+.65),.64,a+.133)
for x,y in [(-3.771,1.37),(1.149,1.074),(12.781,1.24),(27.564,.39)]:barrel((x,y,ground(x,y)),R(.77,1.087))
for x,y in [(-15.99,.078),(-14.04,.86),(-2.121,.46),(.115,1.35),(9.822,1.681),(11.931,1.76),(22.223,-.598),(26.332,-.558),(20.277,-.772)]:
    pot((x,y,ground(x,y)),R(.71,1.06))
for x,y,a in [(-7.4,1.082,-.151),(6.68,.881,.19),(16.34,1.101,-.247)]:bench(x,y,ground(x,y),a)
def waypost(x,y,flip):
    with local((x,y,ground(x,y)),R(-.127,.166)):
        tube((0,0,-.11),(0,0,1.945),.072,WOOD,8,.054)
        for i in range(2):
            s=flip*(1 if i==0 else -1)
            z=1.673-.362*i
            block((s*.104,-.092,z),(1.079,.109,.28),PLANK)
            B.add([(s*.641,-.148,z-.138),(s*.868,-.148,z),(s*.641,-.148,z+.138)],[(0,1,2)],PLANK)
            beam((s*.07,-.151,z),(s*.54,-.15,z),.038,WHITE)
            for j in [-1,1]:beam((s*.538,-.159,z),(s*.411,-.159,z+.085*j),.034,WHITE)
            disc((0,-.153,z),.022,.018,INK,6)
for x,y,s in [(-10.472,.088,1),(-4.503,.115,-1),(8.299,.024,-1),(19.328,-.389,1)]:waypost(x,y,s)
# Summer fair bunting.
for a,b,y in [(-19.13,-16.53,.20),(-9.903,-4.572,2.741),(2.324,5.912,3.549),(14.243,19.101,3.062),(27.88,31.218,1.323)]:
    for x in (a,b):
        tube((x,y,ground(x,y)),(x,y,3.822),.056,WOOD,8,.034)
        oval((x,y,3.83),.078,GOLD)
    def polepoint(t):
        return V((a+(b-a)*t,y,3.738-2.102*t*(1-t)))
    cord([polepoint(i/12) for i in range(13)],.012,DARK,4)
    count=round((b-a)/.447)
    for j in range(count):
        p=polepoint((j+.49)/count)
        B.add([polepoint((j+.099)/count),p+V((.122,.094,-.461)),polepoint((j+.876)/count)],[(0,1,2)],["e64e2d","fff0cb","2f9992","ffbe39"][j%4])
B.finish()

# Articulated miniature figure. Geometry at each node is local to its real hinge.
skin='ffc28b';skinshadow="eb9464";hair="482929";light_hair="743a25";navy="235576";linen="fff1cf"
leather="9e4c26";denim="20657d";scarf="ec4923"
start('Courier',actor,(0,0,0))
lathe((0,0,0),[(.617,.149,.118),(.694,.198,.146),(.795,.205,.147),(.88,.169,.118),(.936,.166,.12)],navy,26)
lathe((0,0,0),[(.873,.158,.119),(.92,.179,.124),(1.029,.205,.146),(1.124,.219,.128),(1.169,.159,.115),(1.203,.083,.079)],linen,24)
cyl((0,0,1.153),.083,.151,skin,18,.087,True)
lathe((0,-.013,0),[(.853,.189,.142),(.974,.184,.144),(1.053,.149,.141)],denim,24)
for i in [-1,1]:
    cord([(i*.13,-.14,1.022),(i*.148,-.111,1.132),(i*.152,-.043,1.168),(i*.138,.065,1.162),(i*.103,.128,1.027),(i*.056,.138,.904)],.026,navy)
    disc((i*.122,-.142,1.037),.026,.019,GOLD,10)
    disc((i*.121,-.163,1.037),.009,.003,WOOD,8)
    cord([(i*.16,.094,.839),(i*.111,.142,.731),(i*.042,.149,.72)],.005,"6c9ba2")
block((0,-.158,.965),(.151,.018,.091),navy)
block((0,-.17,1.007),(.151,.011,.009),"74a9a2")
lathe((0,0,0),[(1.127,.135,.131),(1.152,.154,.146),(1.19,.145,.134),(1.23,.106,.102)],scarf,22)
oval((.018,-.131,1.151),(.054,.054,.055),RED)
for i in [-1,1]:
    B.add([(.014,-.137,1.154),(.033+i*.079,-.169,1.113),(.045+i*.098,-.171,1.018),(.014,-.182,1.075)],[(0,1,2,3)],scarf)
# Satchel and shoulder strap.
cord([(-.134,-.064,1.154),(-.097,-.159,1.064),(.176,-.139,.809),(.222,.036,.776),(.191,.146,.836),(-.108,.159,1.02),(-.18,.093,1.12),(-.155,-.043,1.154)],.019,leather)
with local((.135,.164,.762),-.293,'Z'):
    cutstone((0,0,0),(.317,.136,.241),DARK,.19)
    cutstone((0,.013,.011),(.296,.142,.219),leather,.23)
    cutstone((0,.079,.058),(.314,.047,.138),"c26a2b",.18)
    block((0,.103,-.014),(.047,.024,.119),DARK)
    block((0,.119,.001),(.041,.015,.041),GOLD)
    block((.073,.108,.079),(.104,.01,.062),WHITE)
    for t in [-1,1]:beam((.073,.118,.068),(.073+t*.051,.118,.11),.007,RED)
B.finish()
start('SunHat',actor,(0,0,1.242),'Courier')
oval((0,0,.178),(.237,.209,.253),hair,22,16)
oval((0,-.058,.154),(.209,.193,.224),skin,32,19)
# Bob, separated locks and bangs.
for i in range(17):
    a=(i-8)*.182
    x=.197*sin(a);y=.164*cos(a)
    q=R(.024,.065)
    oval((x,y,.091+q),(.083,.081,.219),pick([hair,"4f2d2b","432729","57302a"]),12,9,(R(-.173,.24),.148*sin(a),-a))
    tube((x,y,.057),(x*1.21,y*1.27+.016,-.008+q*.52),.059,hair,10,.003,True)
for i in [-1,1]:
    oval((i*.2,-.067,.108),(.044,.039,.069),skin,10,7)
    oval((i*.204,-.105,.113),(.023,.011,.036),skinshadow,9,6)
    oval((i*.193,-.118,.185),(.049,.048,.125),hair,11,8,(.036,i*.048,-i*.13))
    for t in range(2):
        x=i*(.225+.019*t)
        oval((x,-.041+t*.111,.116),(.042,.069,.147),hair,9,6,(.187,-i*.34,0))
        tube((x,-.042+t*.107,.073),(i*(.31-.008*t),.097+t*.063,.022+t*.045),.046,hair,9,0.002)
for j in range(-4,5):
    x=j*.041
    yy=-.214+.079*(j/4)**2
    hh=.284+.019*abs(sin(j*1.92))
    c=pick([hair,"583126","593029"])
    oval((x,yy,hh),(.047,.034,.084),c,11,8,(.077,.26,-.054))
    tube((x,yy,.269),(x-.044,yy-.016,.204+.037*cos(j*1.138)),.039,c,9,.003,True)
for i in [-1,1]:
    x=i*.082;y=-.235
    oval((x,y,.137),(.026,.016,.042),"432621",14,9,(0,0,i*.282))
    oval((x,y-.009,.131),(.019,.013,.029),"30232a",14,8)
    oval((x-.006,y-.021,.154),.0089,"fff6dc",9,6)
    cord([(i*.053,-.237,.201),(i*.093,-.222,.21),(i*.122,-.214,.203)],.0067,hair)
    oval((i*.136,-.206,.088),(.028,.006,.013),"f89264",9,6,(0,0,i*.676))
oval((.001,-.251,.095),(.012,.011,.011),skinshadow,8,5)
cord([(-.032,-.227,.045),(0,-.232,.037),(.034,-.227,.047)],.004,DARK)
# Curved straw brim and red band.
def bendhat(v,j,i):
    v.z+=.054*sin(i*tau/40+.36)*(sqrt(v.x**2+v.y**2)/.432)**2+.026*cos(i*tau*3/40+.16)*(sqrt(v.x**2+v.y**2)/.432)**2
    return v
lathe((0,.006,.306),[(0,.222),(-.007,.309),(-.04,.432),(-.017,.432),(.013,.338),(.034,.273),(.087,.268),(.144,.231),(.182,.165),(.19,.068)],["d69e48","da9941","e1a645","ffd16b","ffcc62","ffd474","ffd476","ffcd68","f8c466","ffd777"],40,True,bendhat)
for k in range(3):
    a=.412-k*.033;b=-.011+k*.012
    lathe((0,.006,.306),[(b,a),(b+.004,a-.006)],"d79339",40,True,bendhat,False)
lathe((0,.005,.302),[(.022,.278),(.061,.275),(.105,.269)],scarf,40,True,bendhat)
for s in [-1,1]:oval((s*.063,.255,.33),(.098,.033,.057),scarf,10,7,(-.24,s*.39,0))
oval((0,.268,.336),(.047,.051,.044),RED)
with local((-.177,-.185,.365),-.67):
    for a,b in ring(9):oval((a*.047,-.009,b*.047),(.015,.014,.034),WHITE,6,4,(0,math.atan2(a,b),0))
    oval((0,-.021,0),.028,GOLD,9,5)
B.finish()
for s,tag in [(-1,"L"),(1,"R")]:
    start("Ribbon"+tag,actor,(.02*s,.253,.338),"SunHat")
    pts=[(0,0,0),(.036*s,.118,-.071),(.073*s,.199,-.132),(.153*s,.269,-.121+s*.026)]
    for j in range(3):
        a=V(pts[j]);b=V(pts[j+1])
        d=V((.035,0,.009*s))
        quad(a-d,a+d,b+d,b-d,scarf)
        quad(a-d+Z*.004,a+d+Z*.004,b+d+Z*.004,b-d+Z*.004,"f05223")
    B.finish()
    start("Sleeve"+tag,actor,(s*.209,0,1.083),"Courier")
    oval((s*.033,0,-.049),(.095,.107,.139),linen,14,9,(0,-s*.343,0))
    tube((s*.075,0,-.123),(s*.082,0,-.163),.083,"f5ce9e",14,.072,True)
    tube((s*.078,0,-.141),(s*.085,-.017,-.267),.062,skin,14,.047,True)
    B.finish()
    start("Wrist"+tag,actor,(s*.085,-.017,-.257),"Sleeve"+tag)
    lathe((0,0,0),[(-.222,.039,.043,-.045),(-.094,.055,.056,-.02),(-.041,.056,.057),(.029,.049,.052)],skin,11)
    oval((0,-.056,-.252),(.049,.054,.075),skin,11,6)
    oval((-s*.026,-.098,-.236),(.026,.029,.043),skin,8,5)
    B.finish()
    start("Thigh"+tag,actor,(s*.104,0,.693),"Courier")
    lathe((0,0,0),[(-.349,.097,.097),(-.247,.104,.11),(-.105,.108,.119),(-.028,.102,.122),(.029,.086,.117)],denim,15)
    B.finish()
    start('Boot'+tag,actor,(0,0,-.319),'Thigh'+tag)
    lathe((0,0,0),[(-.174,.079,.089),(-.139,.088,.092),(-.062,.097,.097),(.029,.096,.103)],navy,15)
    cyl((0,0,-.17),.094,.051,"62949a",15,.102,True)
    tube((0,0,-.275),(0,0,-.148),.056,skin,14,.066,True)
    cyl((0,0,-.258),.066,.054,linen,14)
    lathe((0,0,0),[(-.343,.078,.139,-.047),(-.267,.076,.088,-.008),(-.225,.081,.079)],leather,14)
    oval((0,-.064,-.316),(.085,.148,.058),leather,13,7)
    oval((0,-.059,-.352),(.086,.152,.026),DARK,12,6)
    for j in range(2):block((0,-.099-j*.021,-.255-j*.026),(.082,.019,.013),STONE)
    B.finish()

# Station cat and a gull for the skyline.
def cat(x,y,a,col,n):
    start("Cat"+n,people,(x,y,ground(x,y)+.013))
    with local(a=a):
        oval((0,.042,.219),(.158,.199,.242),col)
        oval((0,-.107,.223),(.119,.069,.176),WHITE)
        for s in [-1,1]:
            oval((s*.077,-.114,.047),(.067,.089,.047),WHITE)
            tube((s*.114,-.093,.543),(s*.122,-.084,.704),.076,col,6,.009)
        oval((0,-.087,.477),(.191,.166,.167),col,15,9)
        oval((0,-.224,.439),(.103,.049,.067),WHITE)
        for s in [-1,1]:oval((s*.079,-.237,.509),(.016,.012,.028),INK)
        oval((0,-.271,.468),.017,"bd5844")
        cord([(.091,.122,.116),(.224,.147,.121),(.32,.077,.128),(.371,-.015,.193),(.393,-.045,.33)],.038,col)
        oval((.394,-.044,.342),(.042,.038,.071),WHITE)
    B.finish()
cat(-12.619,.016,-.66,"e09037","Marmalade")
cat(6.142,.036,.81,"555264","Ink")
cat(25.36,-.886,.691,"cc7836","Toffee")
start("Gull",gull)
oval((0,0,0),(.19,.079,.087),WHITE,8,5)
oval((.147,0,.054),(.068,.071,.068),WHITE,8,5)
tube((.173,0,.043),(.284,0,.034),.031,GOLD,5,.003)
B.add([(-.1,0,0),(-.322,.119,.044),(-.311,-.119,.044)],[(0,1,2)],WHITE)
for s in [-1,1]:
    quad((.113,0,.03),(.034,s*.329,.158),(-.088,s*.304,.129),(-.123,0,.034),WHITE)
    B.add([(.034,s*.329,.158),(-.166,s*.645,-.015),(-.088,s*.304,.129)],[(0,1,2)],"fcfcff")
B.finish()

# Fold the foreground out beyond the two footpaths. These slopes also mask
# the ends of the miniature railway at wide camera angles.
for s,x0 in [(-1,-24.43),(1,34.47)]:
    start('HeadlandWest' if s<0 else 'HeadlandEast',land)
    pts=[];faces=[];cols=[]
    for j in range(63):
        y=-26.704+j*.616
        for i in range(51):
            x=x0+i*s*.635
            d=ground(x,y)
            lift=.88*max(0,min(1,(i-2)/5))*max(0,min(1,(7.17-y)/3))
            z=d+lift*(1+.35*sin(y))-.225*max(0,1-i/1.3)
            pts.append((x,y,z))
            cols.append(shade(grasscolor(x,y),R(.88,1.07)))
            if i and j:
                k=i+j*51
                f=(k-52,k-51,k,k-1)
                faces.append(f if s>0 else tuple(reversed(f)))
    B.add(pts,faces,cols,True)
    for i in range(28):
        x=x0+s*(.42*i+.11);y=R(-2.76,3.28)
        r=R(.73,1.77)
        leafy_cluster((x,y,ground(x,y)+r*.44),(r*1.23,r,r*.9),pick(tones),False,7)
    B.finish()
for k,(x,y,h) in enumerate([(-23.2,-.53,4.07),(-25.1,2.26,6.74),(-26.95,5.29,6.01),(31.31,2.01,5.1),(34.33,4.,6.86),(36.5,-1.5,6.)]):
    tree(x,y,h,k+12)

start("Clifftop",growth)
for i in range(102):
    x=R(-25.,35.);y=R(-14.4,-9.8)
    r=R(.41,1.4)
    leafy_cluster((x,y,ground(x,y)+r*.24),(r*1.32,r*.91,r*.67),pick(tones),False,5)
B.finish()
# Retain native scene organization. Only meshes are exported.
objects['Courier'].location=(-6,-2.67,ground(-6,-2.67))
objects['Courier'].rotation_euler.z=2.6
objects["CanvasSails"].rotation_euler.y=.746
objects["Gull"].location=(2,3,7)
objects['Railcar'].location.x=18
def camera():
    data=bpy.data.cameras.new("Summer 35")
    ob=bpy.data.objects.new("Summer 35",data)
    scene.collection.objects.link(ob);scene.camera=ob
    ob.location=(-7.21,-11.46,2.307)
    data.lens=27
    ob.rotation_euler=(V((-6.4,2,2.268))-ob.location).to_track_quat('-Z','Y').to_euler()
    sun=bpy.data.lights.new("Morning sun","SUN")
    sun.energy=2.42;sun.angle=.08;sun.color=(1,.91,.79)
    s=bpy.data.objects.new('Morning sun',sun)
    scene.collection.objects.link(s);s.rotation_euler=(.38,-.54,-.51)
    for screen in bpy.data.screens:
        for a in screen.areas:
            if a.type=='VIEW_3D':
                sp=a.spaces.active
                sp.region_3d.view_perspective="CAMERA"
                sp.overlay.show_overlays=False
                sp.shading.color_type='VERTEX'
                sp.shading.light='STUDIO'
                sp.shading.show_cavity=True
                sp.shading.show_shadows=True
camera()
bpy.context.view_layer.update()
print("Meshes",len(objects),"Vertices",sum(len(o.data.vertices) for o in objects.values()),flush=True)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art/Qinglan.blend'),compress=True)
for name,cols in [('village',[post,mill,light,station,land,growth,props,people,gull]),('courier',[actor])]:
    bpy.ops.object.select_all(action='DESELECT')
    for coll in cols:
        for o in coll.objects:o.select_set(True)
    if name=='courier':
        objects['Courier'].location=(0,0,0)
        objects['Courier'].rotation_euler.z=0.0
    bpy.context.view_layer.update()
    export_glb(name)
