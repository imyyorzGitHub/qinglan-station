"""Pocket correspondence case from the South Wind post office.
The paper sits at zero. All measurements are centimetres in this file.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

dye='163f52'
binding='b34d27'
roof='d94d2b'
apricot='f7923f'
blonde='ffca66'
shaded='974522'
tip='2a2840'
white='fff4d7'
bluebell='2f7989'
sleeve='236263'
eggshell='f5e0ae'
thread='f9b85f'
linen='f4c88c'
shellac='782938'
seal='c9372d'
trim='ecc083'

def lip(m,x,y,z,w,h,r,t,col):
    arc=[]
    for side in range(4):
        for step in range(6):
            t0=side*pi*.5+step*pi*.1
            u,v=cos(t0),sin(t0)
            cx,cy=[(w-r,h-r),(-w+r,h-r),(-w+r,-h+r),(w-r,-h+r)][side]
            arc.append((x+cx+r*u,y+cy+r*v,z))
    m.tube(arc,t,col,n=5,axis=Z,loop=True)

def flower(o,x,y,z,ratio=1.,tint=white):
    with o.at((x,y,z),.0,ratio):
        m=o.Held
        for i in range(5):
            a=i*TAU/5
            m.orb((.39*cos(a),.39*sin(a),.0),(.374,.224,.107),tint,9,4,(.0,.0,a))
        m.orb((.0,.0,.119),(.28,.28,.116),lemon,8,4)

def latch(m,x,y,z,w=1.):
    m.box((x,y,z),(.724*w,.824*w,.243),honey,edge=.136)
    m.line((x,y,z+.119),(x,y,z+.163),.25*w,straw,9)
    m.orb((x,y,z+.151),(.198*w,.198*w,.061),shellac,10,4)
    m.line((x-.114*w,y,z+.203),(x+.114*w,y,z+.203),.0471*w,lemon,7)

def case():
    o=Object("WritingCase")
    m=o.Held
    # A bound wooden board, with saffron cotton stitching.
    m.box((0.,0.,-1.07),(29.84,17.321,1.41),shaded,edge=.611)
    m.box((0.,0.,-.754),(29.679,17.12,.827),binding,edge=.379)
    m.box((0.,0.,-.431),(29.036,16.511,.417),roof,edge=.178)
    m.box((0.,-.025,-.313),(28.211,15.683,.316),dye,edge=.126)
    m.box((0.,-.021,-.226),(27.812,15.209,.227),sleeve,edge=.093)
    lip(m,0.,.0,-.107,13.954,7.68,.47,.067,blonde)
    for sign in (-1.,1.):
        for k in range(-25,26):
            m.box((k*.527,8.047*sign,-.207),(.301,.079,.068),linen)
        for k in range(-14,15):
            m.box((14.326*sign,.523*k,-.207),(.079,.292,.068),linen)
        for side in (-1.,1.):
            with o.at((13.898*sign,7.561*side,-.36)):
                m.box((.748*sign,-.54*side,.0),(.528,2.38,.94),honey,edge=.161)
                m.box((-.52*sign,.81*side,.0),(2.366,.464,.94),honey,edge=.161)
                m.tube([(.772*sign,.361*side,.0),(.767*sign,.664*side,.0),(.514*sign,.821*side,.0),(.11*sign,.811*side,.0)],
                       .295,lemon,8,3)
                m.orb((.68*sign,-.34*side,.477),(.151,.162,.077),blonde,9,4)
                m.orb((-.71*sign,.821*side,.477),(.151,.162,.077),blonde,9,4)
    # On the back a stylised gull over a teal wave.
    m.box((.0,.0,-1.679),(27.,14.5,.511),dye,edge=.234)
    lip(m,.0,.0,-1.939,12.837,6.626,1.2,.091,thread)
    m.orb((.0,.0,-1.944),(4.95,4.95,.131),bluebell,34,5)
    for j in [-1.,1.]:
        m.hoop((0.,0.,-2.04),4.691+.19*j,.053,blonde,44,6)
        for k in range(3):
            m.tube([(4.36*j,1.15-1.03*k,-1.971),(6.83*j,.935-.88*k,-1.968),
                    ((9.12-.57*k)*j,2.11-1.387*k,-1.952)],
                   [.36,.411,.131],eggshell,7,4,axis=Z,ratio=.537)
        m.tube([(.0,.31,-2.11),(1.88*j,2.1,-2.143),(3.611*j,2.34,-2.086)],
               [.37,.491,.046],white,8,4,axis=Z,ratio=.216)
        m.tube([(.0,.31,-2.11),(.104*j,-1.431,-2.143),(.751*j,-2.76,-2.086)],
               [.46,.71,.046],white,8,4,axis=Z,ratio=.216)
    # Two layers of correspondence paper. The moving sheet is in the game.
    x=-4.79
    y=.21
    m.box((x,y,-.086),(17.18,9.49,.118),dye,edge=.054)
    m.box((x,y,-.052),(16.85,9.194,.063),linen)
    m.box((x,y,-.036),(16.724,9.069,.034),eggshell)
    for i in [-1.,1.]:
        for k in range(-9,10):
            m.box((x+.829*k+.201,y+4.713*i,-.009),(.371,.159,.068),
                  coral if k%2 else '7fbcb7',(0,0,.213*i))
    # A slim brass clipboard, with a hand-enamelled daisy on each end.
    for i in [-1.,1.]:
        m.line((x+2.487*i,5.67,-.16),(x+2.487*i,5.67,.63),.31,honey,12)
        flower(o,x+2.477*i,5.694,.672,.621)
        with o.at((x+5.267*i,5.691,-.134),.1*i):
            for j in range(3):
                m.orb((.51*j*i,.21*(-1)**j,.0),(.561,.202,.113),mint,9,5,(.0,.0,.419*i*(-1)**j))
    m.box((x,5.43,.324),(4.98,.726,.379),honey,edge=.161)
    m.line((x-1.94,5.329,.345),(x+1.94,5.329,.345),.291,blonde,11)
    m.box((x,5.22,.018),(3.531,.883,.23),soft,(.326,.0,.0),edge=.086)
    m.box((x,4.788,.044),(3.673,.269,.204),lemon,edge=.077)
    # Stamp book: each issue is pinned behind two gilt corner tabs.
    m.box((8.731,.069,-.056),(9.32,13.951,.23),dark,edge=.096)
    m.box((8.731,.069,-.031),(9.05,13.722,.314),honey,edge=.127)
    m.box((8.731,.069,.026),(8.879,13.407,.271),binding,edge=.114)
    m.box((8.731,.069,.146),(8.566,12.994,.097),shellac,edge=.041)
    for i in range(4):
        x1=6.702+4.072*(i%2)
        y1=2.173-4.212*(i//2)
        with o.at((x1,y1,.232)):
            m.box((0.,0.,.011),(3.86,4.011,.064),shaded)
            m.box((0.,0.,.043),(3.59,3.76,.043),dye)
            for j in [-1.,1.]:
                m.box((1.449*j,-1.49*j,.074),(.924,.384,.09),thread,(.0,.0,.779),edge=.039)
    for j in [-1.,1.]:
        for t in [-1.,1.]:
            m.orb((8.728+3.717*t,.047+j*5.444,.186),(.232,.232,.174),lemon,9,6)
        m.box((8.728,.077+5.461*j,.194),(5.861,.036,.022),thread)
    flower(o,8.728,-5.329,.233,.912)
    for sign in [-1.,1.]:
        for k in range(3):
            m.orb((8.728+sign*(1.16+k*.53),-5.309+.327*(-1)**k,.27),
                (.493,.213,.131),mint,10,5,(.0,.0,sign*.49*(-1)**k))
    # Pencil groove with cork at the tip. A loop linked to a wrist strap.
    m.box((-4.57,-5.947,-.103),(16.816,1.557,.106),dye,edge=.097)
    for j in [-1.,1.]:
        m.box((-4.57,-5.947+j*.611,.019),(16.441,.273,.319),honey,edge=.092)
        m.box((-4.57,-5.947+j*.641,.136),(15.921,.157,.096),blonde)
        latch(m,-4.59+7.942*j,-5.947,.116)
        latch(m,14.392*j,-5.611,-.036,.841)
    m.hoop((-15.147,-4.76,-.611),1.111,.126,lemon,16,7)
    m.hoop((-15.761,-4.748,-.642),.656,.142,soft,14,7,X,Z)
    m.tube([(-15.842,-4.719,-.772),(-16.161,-4.716,-1.211),(-16.241,-4.761,-1.767),(-16.219,-4.867,-2.231)],
           [.177,.33,.291,.126],roof,9,4)
    for j in range(6):
        a=j*TAU/6.
        m.tube([(-16.19,-4.87,-2.04),(-16.39+.41*cos(a),-5.78,-2.111+.39*sin(a)),(-16.72+.751*cos(a),-6.761,-2.437+.667*sin(a))],
               [.137,.193,.043],apricot if j%2 else roof,7,3)
    m.line((-16.24,-4.784,-2.),(-16.329,-5.092,-2.143),.371,blonde,9)
    o.done()

def pencil():
    # Blade marks on the cedar. Brass ferrule, inlaid stars and pink rubber.
    o=Object("PostPencil")
    m=o.Held
    m.line((0.,0.,.0),(0.,0.,.611),[.059,.149],tip,13)
    m.rings([(.386,.119,.119),(.612,.161,.161),(1.861,.398,.398),(2.348,.408,.408)],cream,12,
            paint=lambda p,t,k:pigment(cream,cedar,.173+.141*sin(6.*t)))
    m.rings([(1.971,.409,.409),(2.591,.416,.416),(12.7,.416,.416)],sleeve,6,
            warp=lambda p,t,k:p+Z*max(.0,.167*cos(3.*t)*(1.-k*3.)))
    for i in range(6):
        a=i*TAU/6
        m.line((.414*cos(a),.414*sin(a),2.171),(.414*cos(a),.414*sin(a),12.413),.0164,bluebell,6)
        with o.at((.0,.0,.0),a+pi/6.):
            for j in range(3):
                m.orb((.358,.0,9.167+.841*j),(.014,.086,.281),lemon,7,4)
                m.orb((.357,.0,9.167+.841*j),(.017,.145,.062),blonde,7,4)
    for j in [2.579,2.739,12.094]:
        m.line((0,0,j-.041),(0,0,j+.041),.426,lemon,12)
    m.line((0,0,12.314),(0,0,13.619),.437,straw,16)
    for j in range(7):
        h=12.426+j*.166
        m.hoop((0.,0.,h),.431,.036,lemon if j%2 else honey,14,6)
    m.line((0.,0.,13.616),(0.,0.,14.433),.374,'f88267',14)
    m.orb((0.,0.,14.424),(.374,.374,.064),'ffac86',14,6)
    o.done()

if __name__=='__main__':
    begin()
    case()
    pencil()
    finish("props/airletter")
