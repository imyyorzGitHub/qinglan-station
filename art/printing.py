"""The captain's box of stamps. All dimensions in centimetres.
A portable writing table straddles the upholstered window seat in the loft.
Every block can be picked up by its neck and registered on the centre sheet.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

# Rich pigments are repeated on the pad cushions and the print itself.
colors=['ca432e','eb9125','24856b','256693','a33e6b','463951']
linen='fcecc8'
fibre='ecc58d'
rim='864425'
brass='f5b13f'
cherrywood='ab4526'

def blossom(m,x,y,z,r,fill=linen):
    for j in range(5):
        t=TAU*j/5
        m.orb((x+r*.57*cos(t),y+r*.57*sin(t),z),(r*.44,r*.338,.064),fill,8,4,(0,0,t))
    m.orb((x,y,z+.032),(.261*r,.261*r,.072),'ffa01b',8,4)

def edge(m,x,y,z,w,h,d,c):
    for side in (-1,1):
        m.box((x,y+side*h/2,z),(w+d,d,.11),c)
        m.box((x+side*w/2,y,z),(d,h,.11),c)

def tray(o,x,y,w,h,high=4.77):
    m=o.Frame
    m.box((x,y,1.11),(w,h,2.16),oak,edge=.51)
    m.box((x,y,1.713),(w-1.46,h-1.46,1.1),'633927',edge=.31)
    for side in (-1,1):
        x0=x+side*(w*.5-.81)
        y0=y+side*(h*.5-.81)
        m.box((x0,y,high*.5),(1.62,h,high),cherrywood,edge=.23)
        m.box((x,y0,high*.5),(w-2.78,1.62,high),cherrywood,edge=.22)
        for p in (0,1):
            a=side*(w*.5-.81)
            b=(2*p-1)*(h*.5-.81)
            m.orb((x+a,y+b,high+.02),(.421,.421,.116),brass,8,4)
    edge(m,x,y,high,w-1.6,h-1.6,.283,brass)

def table():
    o=Object('InlayDesk')
    m=o.Frame
    for s in (-1,1):
        m.box((s*64.31,-.38,-9.3),(5.6,58.43,15.),oak,edge=1.)
        m.box((s*64.31,-.38,-10.),(6.21,59.1,4.51),cedar,edge=.67)
    m.box((0.,0.,-3.12),(143.,64.,5.38),'7f412b',edge=.97)
    for i in range(8):
        c=shade('c16938',rnd(.9,1.12))
        y=(i-3.5)*8.
        m.box((.0,y,-.731),(142.7,7.954,1.444),c,edge=.17)
        for j in range(8):
            x=rnd(-71.,57.)
            y0=y+rnd(-3.61,3.613)
            m.box((x+5.,y0,.021),(rnd(.31,12.),rnd(.071,.29),.044),shade(c,rnd(.73,1.26)))
    edge(m,0.,0.,.04,139.4,60.42,.32,brass)
    for s in (-1,1):
        for f in (-1,1):
            m.box((s*68.6,f*29.721,.13),(3.88,3.27,.493),'a66437',edge=.231)
            m.orb((s*68.6,f*29.74,.43),(.709,.709,.232),brass,11,5)
    # Top sheet spans [-26,26]^2. Cut corners of the dark blotter
    # contrast with the fibres of three loose, slightly rotated sheets.
    m.box((.0,.0,.296),(57.76,57.51,.451),'275a55',edge=.21)
    m.box((.0,.0,.564),(57.04,56.96,.259),'336e61',edge=.129)
    edge(m,0,0,.694,55.2,55.2,.217,'dcb468')
    for j,c in enumerate([fibre,'fff4dc','dfa974','fff0cc']):
        m.box((-.176*j,.131*j,.782+j*.151),(51.11,51.63,.191),c,
              rot=(.0,.0,[.063,-.069,.036,-.021][j]),edge=.071)
    m.box((0,0,1.372),(52.,52.,.18),linen,edge=.072)
    for sign in (-1,1):
        blossom(m,22.96*sign,22.94,1.49,1.23,'e9b567')
        blossom(m,22.96*sign,-22.94,1.49,1.23,'e9b567')
    # Left: twelve stamps in a fitted cedar tray.
    tray(o,-48.,.0,36.,47.)
    for i in range(4):
        for j in range(3):
            v=((j-1)*10.74-48.,(1.5-i)*10.74,2.31)
            m.line(v,(v[0],v[1],2.417),4.768,'3d2523',21)
            m.hoop((v[0],v[1],2.416),4.71,.179,'985532',24,5)
    for k in (-1,1):
        m.box((-48.+5.37*k,0,3.08),(.663,43.17,2.37),wood,edge=.12)
    for k in (-1,0,1):
        m.box((-48.,k*10.74,3.08),(32.89,.663,2.37),wood,edge=.12)
    # Right: six ink cakes and a separate well for the brush.
    tray(o,49.12,6.13,30.9,38.1,4.279)
    for j,color in enumerate(colors):
        x=49.12+(j%2-.5)*12.934
        y=6.13+(1.-j//2)*11.22
        m.box((x,y,2.945),(11.97,10.79,1.377),'69362e',edge=.418)
        m.box((x,y,3.622),(11.51,10.36,1.666),'f7d491',edge=.41)
        m.box((x,y,4.226),(11.016,9.81,.71),'fcf4dc',edge=.31)
        m.rings([(4.291,5.1,4.56,x,y),(4.724,5.1,4.56,x,y),(5.283,4.89,4.357,x,y),(5.362,4.28,3.871,x,y)],
                color,24,power=.249,paint=lambda p,a,k:shade(color,.61+.4*k))
        # Dry streaks on raised felt, the short edge always faces the hand.
        for n in range(19):
            p=V((x+rnd(-3.8,3.8),y+rnd(-3.396,3.396),5.384))
            m.line(p,p+X*rnd(.074,.79),rnd(.019,.063),shade(color,rnd(.79,1.211)),4)
    tray(o,49.12,-20.,30.71,11.861,3.27)
    for s in (-1,1):
        m.box((49.12+s*7.63,-20.,2.98),(2.39,7.14,1.404),'277f74',edge=.677)
        m.hoop((49.12+s*7.63,-20,4.56),1.32,.234,'e49744',14,5,Y,Z)
    # Red silk tie and the scalloped label of the shop.
    m.box((.0,-32.16,-3.04),(13.8,.89,4.83),pine,edge=.281)
    m.box((.0,-32.671,-3.04),(10.7,.56,2.76),brass,edge=.239)
    m.hoop((.0,-33.16,-3.72),1.87,.407,'f7b549',18,5,X,Z)
    for k in range(5):
        m.tube([(0,-33.26,-5.38),(.19*k,-33.33,-7.63),((k-2)*.486+.67,-33.96,-11.82)],
               [.263,.48,.22],['c02e1a','dc3726','f55f38','dc4722','b92f26'][k],6,res=2)
    m.orb((.25,-33.29,-7.87),(1.01,.88,1.337),'39a393',10,6)
    o.done()

def stamp():
    # A single shared turned handle. The local positive Y mark shows
    # which way up each print will land. A 76 mm paper disk fits on top.
    o=Object("PearBlock")
    m=o.Frame
    m.rings([(.02,4.242,4.242),(.32,4.445,4.445),(.873,4.445,4.445),(1.01,4.32,4.32)],'c85337',26)
    m.rings([(.904,4.253,4.253),(1.07,4.392,4.392),(1.42,4.389,4.389)],'592c29',26)
    rows=[(1.35,4.39),(1.69,4.662),(2.64,4.662),(2.99,4.25),(3.24,3.11),(3.96,2.146),
          (5.88,1.934),(7.18,2.339),(7.95,3.689),(8.293,4.236),(8.73,4.42),(9.728,4.372),(10.17,4.03)]
    m.rings([(z,r,r) for z,r in rows],soft,27,
        paint=lambda p,a,t:pigment('9d4e28','f4b362',clamp(.376+.163*sin(9*a+t)+.089*cos(15*a-t)+.29*t)))
    for z,r,c in [(1.723,4.66,'853923'),(2.57,4.65,brass),(3.98,2.19,coral),(4.62,2.116,'c5422d'),(6.63,2.192,brass),(9.56,4.334,cherrywood),(10.14,3.856,brass)]:
        m.hoop((0.,.0,z),r,.163,c,24,6)
    m.line((.0,.0,10.128),(.0,.0,10.227),3.763,linen,27)
    m.orb((0.,3.74,10.222),(.341,.62,.116),coral,7,4)
    o.done()

def brush():
    # Pivot at the tip. A reedy transition from stonewashed bamboo
    # through a jade ferrule and a soft wisp of black hair.
    o=Object("InkBrush")
    m=o.Frame
    m.tube([(.0,.0,.0),(-.06,.0,.33),(.0,.0,1.98),(.0,.0,3.15),(.0,.0,4.68)],
        [.06,.241,.861,1.121,.796],dark,14,res=3,
        paint=lambda p,a,t:pigment('292132','e4c18d',clamp(t*t*1.41+.14*sin(16.*a))))
    for a,b,r,t,c in [(4.231,5.14,.983,1.101,'1d5e58'),(5.14,6.82,1.,1.047,'32a082'),
                       (6.62,18.73,1.02,.809,'f7b655'),(18.74,21.741,.861,.847,'d95b31'),
                       (21.731,23.176,.82,.941,'22746b')]:
        m.rings([(a,r,r),(b,t,t)],c,14,paint=lambda p,x,t:shade(c,.94+.113*cos(9*x)+.128*cos(x)))
    for z,r in [(4.54,1.11),(6.62,1.11),(18.731,.92),(19.37,.9),(21.33,.886),(23.12,1.03)]:
        m.hoop((0.,0.,z),r,.135,'ffce68',16,6)
    m.hoop((0,0,24.592),1.473,.228,cherry,16,6,X,Z)
    o.done()

def fixture():
    o=Object("DyerRod")
    m=o.Frame
    for s in (-1,1):
        x=72.*s
        m.box((x,38.,.0),(8.,12.,13.6),oak,edge=1.)
        m.line((x,37.42,.0),(x,10.6,.0),1.747,straw,12)
        m.hoop((x,31.98,.0),2.91,.74,cherrywood,16,6,X,Z)
        m.tube([(x,11.,.0),(x,6.,.0),(x,1.,-.48),(x,-1.21,.614),(x,-1.46,2.47)],[1.6,1.7,1.21,.91,.79],brass,9,res=2,axis=X)
        m.orb((x,9.56,.0),1.65,straw,9,5)
        m.hoop((x,0,0),3.08,.69,cherrywood,17,6,Y,Z)
        m.orb((80.4*s,0.,0.),(5.05,3.746,3.746),brass,12,6)
        m.hoop((78.*s,0.,.0),3.163,.749,coral,16,5,Y,Z)
    m.line((-79.,.0,.0),(79.,.0,.0),2.608,'793926',15)
    m.line((-77.,-1.91,1.73),(77.,-1.91,1.73),.514,'d58342',6)
    for x in [-58.,-39.,-19.,19.,39.,58.]:
        m.hoop((x,.0,.0),3.091,1.034,'fcf2d3',20,6,Y,Z)
        m.box((x,-2.14,-3.196),(7.,1.128,7.231),linen,edge=.32)
        m.box((x,-2.77,-3.326),(5.,.33,.481),coral)
    o.done()

if __name__=='__main__':
    begin()
    table()
    stamp()
    brush()
    fixture()
    finish("props/printing")
