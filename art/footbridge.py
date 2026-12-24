"""The orchard and mill have different grades. Place the origin on the
level deck, then descend over three approach planks on either bank. See
the matching tread height function in world/land.gd."""
from props import *

def crossing(tall):
    o=Object("Millcross" if tall else "Applecross")
    m=o.Frame
    f=o.Furnish
    trim=o.Detail
    if tall:
        wide,deep,steps,fall,reach,rail=403.,238.,17,10.,75.,101.26
        dye,cap='167468','295250'
    else:
        wide,deep,steps,fall,reach,rail=364.,212.,16,19.,78.,91.3
        dye,cap='a83d2a','883b24'
    tones=['ae6340','c17c48','ab643e','ce8750','b86f47']
    width=wide/steps
    def plank(w):
        col=choice(tones)
        m.box((0.,rnd(-1.3,1.3),-6.51),(w-.43,deep+rnd(-1.,2.),13.02),col,edge=.713)
        for s in (-1,1):
            trim.orb((0.,s*rail*.832,.041),(1.17,1.17,.46),steel,7,3)
        for j in range(3):
            x,y=rnd(-w*.32,w*.32),rnd(-.31,.31)*deep
            d=rnd(5,26)
            trim.tube([(x,y-d,.035),(x+rnd(-1.4,1.6),y,.041),(x+.9,y+d,.036)],
               [.09,rnd(.27,.54),.061],shade(col,rnd(.78,1.16)),4,1,axis=X,ratio=.27)
    for i in range(steps):
        with o.at(((i-steps*.5+.5)*width,0.,0.)): plank(width)
    for side in (-1,1):
        length=sqrt(reach*reach+fall*fall)
        for j in range(3):
            phase=(j+.5)/3.
            with o.at((side*(wide*.5+phase*reach),0,-phase*fall),(0,atan2(fall,reach)*side,0)):
                plank(length/3.)
        m.box((side*(wide*.5-9.),.0,-15.94),(24.,deep+5.,12.9),oak,edge=1.3)
    for side in (-1,1):
        y=side*rail
        m.box((0.,y,-16.5),(wide+5.,18.,16.6),umber)
        f.box((0.,y+side*8.21,-15.45),(wide,2.16,7.81),dye)
        for end in (-1,1):
            x=end*(wide*.5-16.6)
            m.line((x,y,-84.),(x,y,82.),9.61,wood,10)
            m.line((x,y,-67.),(x-end*64.,y,-18.),7.23,oak,8)
            for z,sz,t,c in [(3.,10.,4.,steel),(13.,10.,6.,cedar),(77.,10.,5.,dye),(82.6,11.7,3.,cap),(84.6,11.8,1.5,straw)]:
                f.line((x,y,z-t*.5),(x,y,z+t*.5),sz,c,10)
            f.orb((x,y,85.21),(10.17,10.17,6.43),cap,12,5)
            trim.orb((x,y,91.31),(3.73,3.73,2.67),lemon,9,5)
            for band in [34.8,38.2,41.6,45.]:
                f.hoop((x,y,band),9.971,1.78,'e4b565',12,4)
            f.orb((x,y+side*9.93,66.),(3.81,1.81,3.81),straw,9,5)
            f.orb((x,y+side*11.3,66.),(1.85,.99,1.85),steel,9,5)
        y2=y+side*7.
        m.box((0.,y,65.9),(wide-35.,12.,12.2),dye,edge=1.45)
        f.box((0.,y,71.91),(wide-37.,13.79,2.11),shade(dye,1.35),edge=.52)
        rope(o,(-wide*.5+19.,y,42.),(wide*.5-19.,y,42.),12.41,2.61,'e2bd7a')
        # An ivory flower and two wheat ears, inlaid into a painted handrail.
        with o.at((0.,y2,65.54),(0.,0.,.0 if side<0 else pi)):
            f.line((0.,.0,0.),(0.,-3.16,.0),12.96,cap,16)
            f.line((0.,-3.16,.0),(0.,-3.84,.0),11.14,dye,16)
            for j in range(5):
                a=TAU*j/5.
                f.orb((sin(a)*5.49,-4.,cos(a)*5.49),(2.66,.72,4.15),milk,8,4,rot=(0.,a,0.))
            f.orb((0.,-5.16,.0),(2.81,1.49,2.81),lemon,9,5)
            for k in [-1,1]:
                trim.line((14.47*k,-.33,.01),(43.49*k,-.33,.01),.44,cream,4)
                for j in range(5):
                    for d in [-1,1]:
                        trim.orb(((16.11+j*5.46)*k,-.519,d*2.21),(2.51,.32,.91),cream,7,4,rot=(0.,-k*d*.68,0.))
    o.done()

def bridges():
    state=random.getstate()
    random.seed(722)
    crossing(False)
    crossing(True)
    random.setstate(state)
