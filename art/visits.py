"""What people bring to the little garden. Centimetres, grip at the origin."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

def watering_can():
    o=Object('Sprinkler')
    m=o.Frame
    # Enamel, rolled rim, brass rose and a pair of handles
    m.rings([(-10,8,10),(-9,10.2,11.1),(-7.5,11,12.2),(4,11.3,12.1),(7,10,11),(8,9.2,10)],'31998f',20)
    m.rings([(7.7,9.24,10.2),(8.49,9.31,10.27),(8.77,8.68,9.53)],'fff5cd',20)
    m.rings([(8.78,8.67,9.51),(8.83,8.67,9.51)],pine,20)
    m.rings([(-9.32,10.4,11.5),(-8.57,10.72,11.94),(-7.61,11.29,12.43)],'ecab47',20)
    m.tube([(0,10,5),(0,16,7),(0,19,1),(0,18,-5),(0,10,-7)],1.41,jade,9,res=3)
    m.tube([(0,8,7),(0,7,14),(0,2,18),(0,-2,18),(0,-6,15),(0,-7,7)],1.21,mint,9,res=3)
    m.tube([(0,5,17.6),(0,1,18.6),(0,-3,18.43),(0,-5,16.81)],1.48,wood,9,res=3)
    m.tube([(0,-7,-5),(0,-16,-3),(0,-25,3),(0,-31,8)],[5,3.7,2.35,1.29],'338f85',12,res=3)
    m.line((0,-29,6.45),(0,-32.3,9.19),1.82,straw,12)
    m.orb((0,-33,10),(4.51,1.67,4.34),honey,14,7,(-.71,0,0))
    for j in range(8):
        a=TAU*j/8
        m.orb((2.81*cos(a),-34.08+1.81*sin(a),10.93+2.21*sin(a)),.46,dark,6,3)
    for s in (-1,1):
        with o.at((0,0,0),s*pi*.5):
            o.Brass.line((0,-10.6,0),(0,-11.48,0),4.23,milk,16)
            o.Brass.line((0,-11.41,0),(0,-11.61,0),3.49,coral,16)
            o.Brass.orb((0,-11.61,0),1.91,lemon,7,5)
    o.done()

def sketchbook():
    o=Object('Fieldbook')
    m=o.Frame
    m.box((0,0,-1.29),(38,26,1.18),jade,edge=.48)
    m.box((0,0,-.39),(36.4,24.61,1.23),soft,edge=.38)
    m.box((0,0,.35),(36.41,24.62,1.39),milk,edge=.22)
    m.box((-.81,0,.972),(.31,24.,.27),cream)
    for j in range(7):
        p=(0,3.5*j-10.5,.31)
        o.Brass.tube([V(p)+V((cos(i*pi/4)*1.51,0,sin(i*pi/4)*1.51)) for i in range(9)],.275,steel,n=6)
    # Left leaf: the shop and a tree. Right leaf: small colour swatches.
    def ink(a,b,c=chestnut,w=.184):
        o.Detail.line((*a,1.16),(*b,1.16),w,c,5)
    for a in [-15,-7]:
        ink((a,-.8),(a,6.7))
    ink((-16,4.3),(-6,4.3));ink((-15,-.8),(-7,-.8))
    for i in range(3):
        ink((-16,.1+i*.22),(-11,-4.55+i*.22),coral,.26)
        ink((-6,.1+i*.22),(-11,-4.55+i*.22),coral,.26)
    for x in [-14,-10]:
        for j in range(3):
            ink((x+.38*j,.3),(x+.38*j,2.4),jade)
    ink((-4,1),(-4,6.1),wood,.4)
    for i in range(24):
        x=rnd(-5.7,-2.94)
        y=rnd(-4.,1.4)
        ink((x,y),(x-.67,y+1.64),choice(leaves),rnd(.16,.36))
    for i,t in enumerate([coral,wood,cream,moss,pine,blue]):
        m.orb((3+i*2.41,9.7,1.07),(1.02,1.27,.08),t,8,3)
    for j in range(6):
        ink((2.4,-10+j*.67),(rnd(7.,15.),-10+j*.67),steel,.107)
    m.box((13,12.74,.0),(1.36,4.9,.23),'ed5d29')
    o.done()
    o=Object('Pencil')
    m=o.Frame
    m.line((0,0,2.06),(0,0,16.21),.584,'f49b2e',6)
    m.rings([(0.1,.04,.04),(2.16,.58,.58),(2.27,.59,.59)],cream,6)
    m.rings([(0,.028,.028),(.81,.248,.248)],dark,6)
    m.line((0,0,15.4),(0,0,16.51),.676,steel,7)
    m.line((0,0,16.51),(0,0,17.3),.595,coral,7)
    o.done()

def summer():
    for name,color in [('Pearl',milk),('Scarlet',coral),('Lupine','b5a5ed')]:
        o=Object('Sprout'+name)
        m=o.Leaves
        for j in range(5):
            x,y=rnd(-15,15),rnd(-10,11)
            p=V((x,y,-2.))
            q=p+V((rnd(-6,6),rnd(-6,6),rnd(17,33)))
            m.paint(.21).line(p,q,.619,'598443',5)
            for s in (-1,1):
                twig(m,p.lerp(q,.193),p.lerp(q,.48)+V((s*8.14,rnd(-4,4),1.41)),2.74,choice(leaves))
            m.paint(.25)
            sunflower(o,q,rnd(4.4,7.1),color if j else 'fff6cd',V((rnd(-.41,.41),-.617,1.)),6)
        o.done()
if __name__=='__main__':
    begin()
    watering_can()
    sketchbook()
    summer()
    finish("props/visits")
