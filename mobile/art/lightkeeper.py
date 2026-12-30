"""Signal gear and the shoals of Qinglan. Run in Blender from mobile/.
A unit in the workshop is 1 cm, Z up. The waterline is z=0.
"""
from math import pi, sin, cos
from pathlib import Path
from random import Random
import sys
HERE = Path(__file__).absolute().parent
sys.path.insert(0,str(HERE.parent.parent/'art'))
import atelier
from atelier import begin, finish, V, pigment, shade
from props import Object

sea='195160'
ink='18394e'
ivory='fff1c0'
mint='51c4ad'
poppy='ed4825'
gold='f7b841'
bronze='a95322'
TAU=2*pi

def bulb(fused=False):
    # The screw is the hand pivot. An unfitted bulb has a cold silver sky
    # reflected on one side. The lit Fresnel core is a separate mesh.
    o=Object('BlownBulb' if fused else 'SignalBulb')
    b=o.Brass
    b.rings([(0,3,3),(1,5,5),(8.5,5,5),(10,7,7),(11,7,7)],bronze,18)
    b.tube([(5.14*cos(i*.39),5.14*sin(i*.39),1.63+i*.128) for i in range(51)],.722,gold,6,axis=(0,0,1))
    b.hoop((0,0,10.8),6.33,.81,gold,20,6)
    o.Glass.rings([(10.5,6,6),(14,6.3,6.3),(18,10,10),(22,11.7,11.7),(27,11.4,11.4),
                   (31,9.82,9.82),(34.7,6.8,6.8),(36,3,3),(36.4,.65,.65)],ivory,28,
                  paint=lambda p,a,k:pigment('795040','1a2634',.78+.21*sin(2*a)-.6*(1.-k)) if fused
                       else pigment('f79b34','fff8cc',min(1.,k*1.37+.08*sin(2*a))))
    for z,rad in [(18,10),(28,11.12)]:
        b.hoop((0,0,z),rad,.41,'d6772b',22,5)
    for j in range(4):
        with o.at((0,0,0),TAU*j/4+pi/4):
            b.tube([(0,-6.8,11.2),(0,-7.2,14.4),(0,-10.77,18.53),(0,-12.26,22.35),
                    (0,-12.01,26.24),(0,-10.57,30.91),(0,-6.66,34.92),(0,0,36.84)],
                   .365,'b25b24',6,2)
    o.Glow.orb((3.65,-10.98,24.13),(1.,.48,2.47),'fffedc',9,6,(0,-.11,.265))
    o.Glow.orb((6.2,-9.91,22.57),.628,'fffedc',7,5)
    b.orb((0,0,36.77),1.58,gold,9,5)
    o.done()
    if fused:return
    g=Object("FirstStar")
    g.Glow.orb((0,0,0),(1.,1.,1.),'fffeb4',14,8)
    g.done()

def buoy():
    o=Object("TideBell")
    b=o.Brass
    m=o.Frame
    m.rings([(-42,27,27),(-18,57,57),(7,61,61),(11,62,62),(17,61,61)],sea,22)
    m.rings([(16,62,62),(24,59,59),(35,42,42),(44,40,40)],poppy,22)
    m.hoop((0,0,11),61.7,3.4,ivory,24,6)
    m.hoop((0,0,24),57.5,2.96,ivory,24,6)
    b.rings([(35,46,46),(44,48,48),(48,45,45),(52,25,25)],gold,18)
    b.hoop((0,0,44),47,1.89,bronze,19,5)
    o.Glow.rings([(50,22,22),(62,29,29),(88,25,25),(98,23,23)],'ffcf52',18)
    for i in range(6):
        with o.at((0,0,0),TAU*i/6):
            m.line((0,-30,47),(0,-29,97),2.55,sea,6)
            b.orb((0,-38,47.5),3.75,bronze,8,5)
            m.box((0,-55,27),(14.3,3.42,18),ivory,(-.924,0,0))
    m.rings([(94,36,36),(98,39,39),(102,31,31),(116,18,18),(118,9,9)],sea,19)
    b.hoop((0,0,97),38.67,2.08,gold,20,5)
    b.orb((0,0,118),8.361,gold,10,6)
    b.hoop((0,0,135),13.238,3.4,gold,16,6,u=V((1,0,0)),v=V((0,0,1)))
    o.done()

def reef():
    o=Object('NightReef')
    m=o.Frame
    # Salt-weathered basalt with amber quartz, sparse tufts and sea foam.
    r=Random(1331)
    for i in range(13):
        a=i*2.399
        rad=0 if not i else 54 if i<5 else 75
        size=54 if not i else 33 if i<5 else 18
        x,y=rad*cos(a),rad*sin(a)
        h=size*r.uniform(1.13,1.72)
        c=['414455','544962','6a5463','675568','7b656b'][i%5]
        with o.at((x,y,-14),a):
            m.rings([(-18,size,size),(11,size*.988,size*.95),(h*.78,size*.754,size*.612),
                     (h,size*.406,size*.546)],c,7,smooth=0,
                    warp=lambda p,u,k:p+V((size*(.4*k+.11*sin(3*u)),size*.11*sin(4*u),size*.134*cos(3*u))),
                    paint=lambda p,u,k:pigment('27364c',c,.15+.81*k+.06*sin(3*u)))
            if i<5:
                m.orb((size*.36,0,h-3.),(.47*size,.56*size,.19*size),
                      shade('8b9949',.72+r.random()*.32),8,4)
                for j in range(3):
                    o.Furnish.orb((size*.345,r.uniform(-.24,.24)*size,h+3),
                                  (3,4,r.uniform(5,11)),'aad562',5,3,(.1*j,.61*(j-1),0.))
    for i in range(16):
        a=i*TAU/16
        with o.at((95*cos(a),95*sin(a),2),a):
            m.orb((0,0,0),(r.uniform(3.2,9.81),r.uniform(6,14),1.64),'a6e9da',7,4)
    o.done()

def isle():
    o=Object("LightIsle")
    m=o.Frame
    m.rings([(-120,464,412),(0,435,378),(38,390,345),(84,328,311),(108,314,298)],'826369',20,
            smooth=0,warp=lambda p,u,k:p+V((32*sin(6*u),25*sin(7*u),14*sin(4*u))),
            paint=lambda p,u,k:pigment('4b4559','b9876b',k))
    m.rings([(80,339,322),(110,330,316),(130,303,297),(133,260,261)],'809844',23,
            warp=lambda p,u,k:p+V((18*sin(6*u),12*sin(7*u),4*sin(5*u))))
    for i in range(13):
        a=i*2.399
        with o.at((315*cos(a),290*sin(a),133),a):
            m.orb((0,0,0),(44,69,28),['42856c','94ab4c','55875a'][i%3],10,5)
            for j in range(3):
                m.orb((27,j*24-24,22+j*5),7,'ffd056' if i%2 else 'fff0ce',6,4)
    for side in (-1,1):
        for j in range(4):
            m.line((94*side,234+j*75,-56),(94*side,234+j*75,123),9,ink,8)
            o.Glow.orb((94*side,234+j*75,125),13.1,'ffc757',7,5)
    for j in range(11):
        m.box((0,222+26*j,134-8.12*j),(218,29,11),('cc7c3d' if j%2 else 'a7552e'),edge=1.4)
    o.done()

def fresnel():
    # Lamp housing, inside the gallery of art/landmarks.py::lighthouse.
    # A turned lens lights up without growing through the existing rails.
    o = Object('Fresnel')
    rows = [(0,91,91)]
    for i in range(7):
        z = 19*i
        rows.extend([(z+1,97,97),(z+9,99,99),(z+17,97,97)])
    rows.append((134,94,94))
    o.Glow.rings(rows, ivory, 30,
        paint=lambda p,u,k:pigment('ff8c1b','fff7a5',.32+.62*sin(k*pi)**.5+.035*cos(10*u)))
    o.done()

begin()
bulb()
bulb(True)
buoy()
reef()
isle()
fresnel()
atelier.ASSETS=HERE
finish('lightkeeper',save=False)
