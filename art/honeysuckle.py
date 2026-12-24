"""Three lodgers in an old travelling trunk. Distances in centimetres.
The guesthouse has a working tap with a pivot and a real cup shelf.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from veranda import dot_blossom

wax='f9a533'; butter='ffcf56'; brown='623433'; pollen='fba12b'
gold='ffc652'; bronze='b55424'; marmalade='e57919'; shine='ffe98b'
willow='3c8476'; slate='275566'; noir='382837'; powder='d6f3ff'
petal='ffffe4'; white='fff4da'
def house():
    o=Object("Apiary")
    m=o.Frame
    # Short outward-raked feet, two straps and raised skirting.
    for s in [-1,1]:
        for t in [-1,1]:
            timber(m,(26*s,21*t,-9),(20.5*s,15.4*t,32),6,7,oak,.77)
            m.box((24.6*s,19.59*t,1.54),(8.4,8.4,5.11),slate,edge=.94)
        m.box((.0,s*17.8,11.1),(49.,5.,4.7),wood,edge=.59)
    for z,w,d,h,c in [(19.4,57,49,4.2,steel),(21.6,61,51.6,2.8,mint),(27,55,46,9,willow),(32.8,57,47,3.38,cream)]:
        m.box((0,0,z),(w,d,h),c,edge=.87)
    m.box((0.,0.,55.4),(52.,44.,43.),brown)
    for i in range(6):
        z=37.78+i*7.51
        m.box((0.,0.,z),(55,46,7.41),['f6b04b','fbbc58','ffcd72'][i%3],edge=.89)
        for side in [-1,1]:
            for t in [-1,1]:
                for j in range(2):
                    m.box((25.1*side,21.6*t,z+1.72*(1-2*j)),(5.59,3.36,3.28),wax if i%2==j else 'e39336')
    for x in [-19.,19.]:
        m.box((x,0.,55.),(2.69,47.2,47.1),willow,edge=.16)
        for z in [35.,49.,62.,75.]:
            o.Brass.orb((x,-23.7,z),(1.01,.713,1.01),shine,7,4)
    for side in [-1,1]:
        with o.at((side*27.5,.0,51.19),side*pi*.5):
            m.box((.0,-.61,0.),(16.1,1.4,7.7),slate,edge=.43)
            m.box((.0,-2.49,1.9),(16.7,3.5,4.11),cedar,edge=.46)
            for v in [-1,1]: o.Brass.orb((v*6.,-4.27,1.93),.91,shine,7,4)
            dot_blossom(o.Furnish,V((1.,-.14,15.)),6.1,Y*-1,Z,X)
    # Queen's front door, with a blue shutter and a landing board.
    m.box((-8.7,-23.,40.2),(16.3,1.26,4.87),brown,edge=1.09)
    m.box((-8.7,-23.54,40.45),(14.8,.92,3.96),noir,edge=.73)
    m.box((-8.7,-27.5,37.5),(18.7,10.,1.7),willow,edge=.53)
    m.box((-8.7,-32.3,37.47),(18.7,.71,1.35),mint)
    for j in range(3):
        m.box((-14.+5*j,-24.4,42.77),(3.1,1.51,1.47),bronze)
    # Gable and overlapping cedar shingles in sea-glass greens.
    m.box((0,0,78.61),(60,52.,3.1),milk,edge=.71)
    for s in [-1,1]:
        ring=[m.pt(p,'fff2c7') for p in [(-27.,22.78*s,79.),(27.,22.78*s,79.),(.0,22.78*s,98.5)]]
        m.close(ring,s>0)
        slope=atan2(18.87,27.)
        with o.at((0,0,98.3),(0.,s*slope,.0)):
            m.box((20.4*s,0.,-.61),(45.5,59.4,3.81),oak,edge=.77)
            for j in range(4):
                a=s*(37.91-10.43*j)
                tile=['2b766b','307e70','319382','4ca585']
                for i in range(8):
                    c=shade(tile[j],.96+.076*cos(i*13.41+s*j))
                    m.box((a,(i-3.5)*7.53,1.92+j*.23),(14.6,7.57,3.14),c,(0.,s*-.076,.0),edge=.62)
            m.box((20.36*s,-29.55,.43),(49.,1.74,4.81),willow,edge=.686)
            m.box((20.36*s,-30.53,1.31),(49.8,.813,.94),butter)
    m.line((0,-31.7,101.),(0,31.7,101.),3.76,pine,10)
    for side in [-1,1]:
        o.Brass.orb((0,31.77*side,101.),3.26,butter,10,5)
    m.rings([(100.,3.26,3.26),(104.4,2.976,2.976),(112.3,1.03,1.03)],'ce7037',12)
    o.Brass.orb((0,0,112.9),2.23,shine,10,6)
    # An oval biscuit-coloured sign with inlaid wings.
    for side in [-1,1]:
        with o.at((0,23.*side,62.),pi if side>0 else 0.):
            m=o.Frame
            m.line((0,.27,0),(0,-1.21,0),13.14,pine,22)
            m.line((0,-1.,0),(0,-1.61,0),11.6,willow,22)
            m.hoop((0,-1.43,0),12.8,.831,butter,22,5,X,Z)
            for t in [-1,1]:
                m.orb((3.7*t,-2.49,2.41),(2.49,.976,4.41),petal,9,5,(0.,.641*t,0.))
            m.orb((0,-2.27,-2.16),(3.67,1.6,5.1),lemon,11,7)
            for h in [-.7,-3.1]:
                m.line((-3.33,-3.61,h),(3.33,-3.61,h),.712,brown,7)
            m.orb((0,-3.3,2.771),(3.,1.53,2.69),brown,10,5)
            for t in [-1,1]: o.Brass.orb((1.*t,-4.77,3.22),.49,milk,6,4)
    # Copper draught tap. Grip rotates around (9,-31.7,48.8).
    m=o.Frame
    m.line((9,-22,42.3),(9,-26.4,42.3),5.24,bronze,15)
    o.Brass.hoop((9,-26.5,42.3),4.28,.73,gold,13,5,X,Z)
    m.tube([(9,-24,42.3),(9,-30,42.3),(9,-34.,42.3),(9,-35.7,40.91),(9,-35.7,38.)],2.21,'d57b32',10,2)
    m.line((9,-31.71,42.3),(9,-31.71,48.81),1.84,bronze,9)
    m.line((9,-35.7,37.29),(9,-35.7,38.67),2.46,wax,11)
    m.box((9,-34.7,14.8),(18.41,31.,3.07),cedar,edge=.69)
    m.box((9,-37.6,16.181),(17.91,24.1,.861),wood,edge=.29)
    for t in [-1,1]:
        timber(m,(9+t*6.,-18.8,5.),(9+t*6.,-42.,13.65),2.52,3.,oak)
    # Three slits on the gable reveal glowing comb. The comb is animated.
    for x in [-7.31,0,7.31]:
        z=85. if x else 88.79
        m.line((x,-22.48,z),(x,-23.78,z),3.16,bronze,6)
        m.line((x,-23.71,z),(x,-24.,z),2.61,umber,6)
    o.done()
    o=Object("Honeykey")
    o.Frame.line((-4.6,0,0),(4.6,0,0),1.11,bronze,10)
    for s in (-1,1):
        o.Brass.orb((s*4.31,0.,0.),1.74,gold,11,5)
    o.Frame.line((-3.04,0,0),(3.04,0,0),1.481,cherry,10)
    o.done()
    o=Object("Comblight")
    o.Glow.line((0,0,0),(0,-.46,0),2.71,gold,6)
    o.Glow.orb((-.76,-.5,1.02),(.93,.23,.517),shine,8,4)
    o.done()


def scout():
    o=Object("Bumble")
    m=o.Worktop
    # Round striped bee facing -Y. The thorax, head and pollen baskets
    # animate as a single body. Two pairs of wings pivot independently.
    m.orb((0,.63,0),(1.626,2.53,1.721),pollen,14,11,
          grad=lambda p,t,k:brown if -.47<p.y<.29 or 1.029<p.y<1.8 or p.y>2.634 else wax)
    # Separate cuffs preserve the bands in the smallest LOD.
    for y,r in [(-.13,1.641),(1.36,1.622)]:
        m.line((0,y-.302,0),(0,y+.302,0),r,brown,11)
    m.orb((0,-1.388,.321),(1.55,1.611,1.511),butter,13,8)
    for s in [-1,1]:
        m.orb((.836*s,-2.634,.461),(.478,.377,.631),noir,8,6)
        m.orb((.819*s,-2.947,.721),.159,white,7,4)
        m.orb((1.119*s,-2.477,-.177),(.324,.216,.183),'f47a23',7,4)
        m.tube([(.53*s,-1.41,1.621),(.818*s,-1.649,2.479),(1.269*s,-1.76,2.423)],.104,brown,5)
        m.orb((s*1.27,-1.76,2.446),.241,noir,7,4)
        m.orb((s*1.476,.797,-.972),.51,'ec8a17',7,5)
        for h in (-.786,.112,1.22):
            m.line((1.16*s,h,-.702),(1.59*s,h+.286,-1.77),.126,brown,5)
    m.tube([(-.386,-2.86,-.048),(.0,-2.88,-.226),(.387,-2.86,-.053)],.062,noir,5,2)
    o.done()
    o=Object("Beefoil")
    m=o.Worktop
    for y,l,theta,c in [(-.126,3.171,.18,petal),(1.37,2.117,.54,powder)]:
        with o.at((.0,y,.013),theta):
            m.orb((l*.552,0,0),(l*.621,l*.283,.101),c,11,5)
            m.line((.0,.0,.062),(l*.976,.0,.093),.043,'86b6bd',5)
    o.done()
    o=Object("Slipper")
    o.Glow.orb((0,0,0),(1.01,.956,.886),gold,10,5)
    o.Glow.orb((0,-.816,.291),.38,shine,7,3)
    o.done()

def caddy():
    # A bee-shaped serving trolley on four swivelling wooden casters.
    # Base ring just fits the two-centimetre gap beside a full saucer.
    o=Object("Honeybus")
    m=o.Held
    m.rings([(2.62,7.09,8.22),(3.17,7.99,9.31),(4.1,8.11,9.35),
             (4.57,7.91,8.96),(4.73,7.48,8.36)],willow,25,
            paint=lambda p,t,k:gold if .22<k<.49 else willow)
    m.hoop((0.,0.,4.77),7.49,.318,bronze,22,6)
    for s in [-1.,1.]:
        m.line((1.34*s,6.51,3.74),(2.38*s,8.84,7.43),.417,wood,7)
        for t in [-1.,1.]:
            m.line((5.66*s,5.73*t,1.67),(5.66*s,5.73*t,3.56),.57,bronze,7)
    m.orb((0.,-8.37,4.15),(1.385,1.871,1.18),butter,10,6)
    m.line((0.,-8.84,4.64),(0.,-9.43,8.43),.457,bronze,10)
    m.orb((0.,-9.68,8.75),(1.49,1.48,1.622),butter,11,7)
    m.hoop((0.,-9.68,8.75),1.48,.18,bronze,11,5)
    o.done()
    o=Object("Tinywheel")
    m=o.Held
    m.line((-.596,0,0),(.596,0,0),1.383,brown,13)
    for s in [-1,1]:
        m.line((s*.56,.0,.0),(s*.721,.0,.0),1.06,wax,12)
        m.orb((s*.812,.0,.0),(.239,.464,.467),gold,8,5)
        for j in range(4):
            m.line((.724*s,0.,0.),(.724*s,cos(j*pi*.5)*.882,sin(j*pi*.5)*.882),.111,butter,6)
    o.done()

def bottle():
    # Half-dipped stoneware, foot at zero. The fill reaches the
    # adhesive neck at 11.4 cm. A lid is only put on after turning off.
    o=Object("Honeyjar")
    m=o.Worktop
    m.rings([(0.,4.7,4.7),(.421,5.6,5.6),(1.41,5.97,5.97),(8.21,6.23,6.23),
             (9.81,5.759,5.759),(10.99,4.21,4.21),(11.74,4.196,4.196),
             (11.98,4.576,4.576),(12.579,4.428,4.428),(12.787,3.931,3.931),
             (12.539,3.646,3.646),(11.233,3.63,3.63),(9.84,4.89,4.89),
             (7.47,5.241,5.241),(1.48,4.729,4.729),(.79,.316,.316)],white,32,cap=False,
             paint=lambda p,t,k:shade(willow if k<.102 or .431<k<.68 else (white if k<.61 else honey),.926+.064*sin(t*3.+.721)))
    m.hoop((0.,0.,9.),6.168,.33,wax,26,6)
    m.hoop((0.,0.,1.57),6.04,.326,wax,26,6)
    for i in range(6):
        with o.at((.0,.0,5.51),TAU*i/6.):
            if i%2:
                dot_blossom(m,V((0.,-6.126,.0)),2.07,-Y,Z,X,(coral,shine))
            else:
                m.line((0.,-6.19,0.),(0.,-6.48,.0),2.486,pollen,6)
                m.line((0.,-6.479,0.),(0.,-6.56,.0),2.164,marmalade,6)
                for s in [-1,1]:
                    m.orb((.947*s,-6.61,.631),(.52,.193,.925),white,9,5,(0.,.728*s,0.))
                m.orb((0.,-6.63,-.27),(.711,.267,1.193),noir,9,6)
                m.line((-.718,-6.86,-.215),(.716,-6.86,-.215),.221,butter,7)
    o.done()
    o=Object("Honeyclip")
    m=o.Frame
    m.box((0.,7.2,-1.94),(7.69,18.,1.61),cedar,edge=.353)
    for t in [-1,1]:
        m.line((2.73*t,14.,-6.74),(2.73*t,2.41,-1.1),.51,bronze,7)
    m.line((0,0,-1.89),(0,0,-1.04),4.57,wood,15)
    m.hoop((0,0,-.79),4.24,.37,gold,15,5)
    o.done()
    o=Object("Cork")
    m=o.Worktop
    m.rings([(-1.,3.34,3.34),(.21,3.678,3.678),(.23,4.286,4.286),
             (1.4,4.307,4.307),(1.731,3.469,3.469)],wood,18)
    m.hoop((0,0,.51),4.314,.183,honey,19,5)
    m.orb((0,0,1.92),(1.38,1.38,1.21),gold,12,7)
    o.done()
    o=Object("RawHoney")
    o.Held.orb((0.,0.,.0),(4.68,4.68,.464),marmalade,22,7)
    o.Held.hoop((.0,.0,.27),3.37,.123,gold,22,5)
    o.Held.orb((-.91,-2.522,.428),(1.248,.417,.137),shine,11,5)
    o.done()
    o=Object("Dipper")
    m=o.Worktop
    # The pin axis is local Y. The grip is at the pivot and the head
    # projects along local -Y. The glaze is a separate world-space strip.
    m.line((0,4.08,.0),(0,-15.,0),.761,'c87537',13)
    m.orb((0,3.4,0),1.324,straw,12,7)
    for j in range(5):
        y=-11.231-j*.911
        d=2.7-.418*abs(j-2)
        m.orb((.0,y,.0),(d,.347,d),straw,22,6,(pi*.5,0.,.0))
        m.orb((.0,y-.355,.0),(d-.207,.357,d-.207),marmalade,19,6,(pi*.5,0.,.0))
    m.orb((.83,-13.29,-.17),(.88,1.98,1.71),wax,13,6)
    m.orb((0,-14.741,-1.52),(.673,1.17,1.61),gold,10,6)
    o.done()
    o=Object("Glazedrop")
    m=o.Held
    m.tube([(0.,0.,-1.36),(.0,.0,-.78),(.0,.0,-.2),(0,0,.43),(0,0,1.73)],
            [.51,1.,.96,.596,.146],gold,10,2)
    m.orb((.28,-.88,-.518),(.27,.173,.41),shine,8,5)
    o.done()
    o=Object("Gilded")
    m=o.Held
    for i in range(3):
        with o.at((4.7*cos(i*2.01),4.7*sin(i*2.01),0),i*2.01,.51+.23*(i%2)):
            dot_blossom(m,V((0.,0.,.0)),1.99,Z,X,Y,(white,pollen))
            for j in [1.,-1.]:
                m.orb((1.42*j,-2.65,.03),(.813,1.59,.22),'6ab441',10,5,(0.,.06,.743*j))
    o.done()

if __name__=='__main__':
    begin()
    house()
    scout()
    caddy()
    bottle()
    finish('props/honeysuckle')
