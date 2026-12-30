"""First evening at the harbour. Run from mobile/ with
blender -b --factory-startup --python-exit-code 1 -P art/dockside.py

The stage uses metres. Here we build in centimetres, Z up. Every bead, tie
and pennant has its own origin so the viewer can turn the pieces in 3D.
"""
from pathlib import Path
import sys
from math import pi
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / 'art'))
import atelier
from atelier import begin, finish, V, pigment, shade, step, sin, cos
from props import Object, timber

honey='cf8447'
cedar='8e442c'
butter='ffcc61'
cream='fff0c0'
gold='eb9c31'
sea='147878'
lagoon='48bdb0'
blue='25508b'
red='db412d'


def counter():
    rail=Object('Soroban')
    m=rail.Furnish
    m.box((0,0,1.4),(98,14,2.7),cedar,edge=1.12)
    m.box((0,0,2.8),(94.6,12,.78),'502e28',edge=.27)
    for side in (-1,1):
        m.box((0,side*6.3,3.6),(95,1.7,3.6),honey,edge=.45)
        m.box((0,side*6.4,5.38),(91,.46,.23),butter)
        x=48*side
        m.box((x,0,3.1),(4.21,15.2,6.2),honey,edge=.95)
        m.box((x,0,6.3),(3.9,14.2,1.32),sea,edge=.53)
        for flip in (-1,1):
            m.orb((x,flip*4.95,7.),.8,butter,8,5)
        m.box((x,0,6.9),(2.,2.,.42),butter,(0,0,pi/4))
        for j in range(6):
            m.box((side*(5+j*6.64),-6.23,5.62),(.48,1.4,.23),cream)
    m.tube([(-46,0,6.75),(46,0,6.75)],.67,'e89039',10,axis=(0,0,1))
    rail.done()
    bead=Object("CounterBead")
    bead.Furnish.orb((0,0,0),(3.15,4.71,4.68),'ffe9b6',16,10,power=.73,
                     grad=lambda v,t,a:pigment('fff2c6','deb476',step(1.6,3.68,abs(v.x))))
    bead.done()


def lunch():
    # Three spiral-topped buns sit in the folded indigo cotton. The bakery
    # stamp is a little red sun on a boat, matching the notice by the quay.
    o=Object('SailLunch')
    m=o.Furnish

    def ink(v,t,a):
        f=(int((v.x+36)*.448)+int((v.y+22)*.31))%2
        return pigment('205285','448897', .26*f+.32*step(0,14,v.z))
    m.rings([(0,14,7.7),(1,15,8.65),(4,16.6,9.26),(10.6,16,8.5),
             (11.9,15.4,8.2),(12.4,14.6,7.79)],blue,28,power=.47,paint=ink,
            warp=lambda v,t,k:v+V((.34*sin(7*t),.3*cos(8*t),.42*cos(9*t)*k)))
    for z,c,r in [(3,cream,.5),(4.1,lagoon,.32),(10.7,'91ddc9',.61)]:
        m.tube([(-15,-8.05,z),(-10,-8.72,z+.4),(0,-9.19,z-.05),(10,-8.71,z-.4),(15,-8.03,z)],
               r,c,6,3,axis=(0,0,1))
    for i in range(3):
        x=9.74*(i-1)
        z=12.31+(i%2)*1.7
        m.orb((x,-.32,z),(5.51,6.61,4.77),'ffcb64',16,9,
              grad=lambda p,t,a:pigment('bd511d','ffd684',step(z-1,z+4,p.z)))
        m.tube([(x+cos(a)*(.3+a*.46),-.32+sin(a)*(.32+a*.524),z+4.765-.028*a*a)
                for a in [j*.39 for j in range(20)]],.532,'a9461d',6,1,axis=(0,0,1))
        for sign in (-1,1):
            m.orb((x+1.1*sign,-2.5,z+4.6),(.33,.68,.2),cream,6,4,(0.,0.,sign*.43))
    for e in (-1,1):
        m.tube([(e*16,3,6),(e*17.25,2,11),(e*15.68,2.74,15),(e*9.2,4.41,16.19),(e*3.35,4.71,17.58),(e*.53,4.12,19.5)],
               [(1.1,5),(1.68,6),(1.42,4.76),(1.28,3.41),(1.32,1.82),(.91,1.47)],blue,9,2)
        m.orb((e*3.98,4.5,20.781),(4.82,1.47,2.1),lagoon,10,6,(0,-e*.52,0))
    m.orb((0,4.,19.83),2.31,cream,11,6)
    m.tube([(7,-8.69,10.97),(6.96,-9.6,8.913),(6.841,-10.31,5.27)],.35,butter,6)
    m.box((6.812,-9.51,6.48),(5.26,.87,7.1),'ffefa8',(.09,.16,0),.26)
    m.orb((6.81,-10.18,6.55),(1.87,.47,1.88),red,12,6)
    for d in (-1,1):
        m.orb((6.81+d*.49,-10.68,6.56),(.81,.21,.284),cream,6,4,(0,-.594*d,0))
    o.done()


def station():
    mast=Object("FirstLight")
    m=mast.Furnish
    m.rings([(0,5,5),(40,5,5),(41,3.46,3.46),(236,2.2,2.2),(247,3.1,3.1)],honey,12)
    for z in (29,40,62,214,231,238):
        m.rings([(z,4.9,4.9),(z+2.,4.9,4.9)],cream if z%2 else sea,10)
    m.orb((0,0,248),5.42,butter,10,6)
    m.tube([(-3,0,43),(-5,0,214),(1.,0,240),(6.,0,197),(3.5,0,41)],.73,cream,6)
    mast.done()
    # Bifurcated blue-and-white ship signal with warm ochre piping.
    flag=Object("BluePennant")
    m=flag.Furnish
    def pt(i,k):
        q=i/12
        return V(((78.-22*(1-abs(k*2-1))**3)*q,
                 q*8.61*sin(7*q+2*k),-45*k-.88*q+sin(8.6*q+k)*q*6.86))
    for i in range(12):
        for lo,hi,color in [(0,.061,butter),(.061,.183,'2681b3'),(.183,.242,cream),(.242,.753,'22689b'),(.753,.812,cream),(.812,.939,'2c80ae'),(.939,1.,gold)]:
            points=[pt(i,lo),pt(i+1,lo),pt(i+1,hi),pt(i,hi)]
            tint=shade(color,.98+.117*sin(i*.59+lo))
            m.face(*(m.pt(q,tint) for q in points))
            m.face(*(m.pt(q,tint) for q in reversed(points)))
    flag.done()

    slate=Object("Mooring")
    m=slate.Furnish
    for sign in [-1,1]:
        timber(m,(38*sign,20,0),(33*sign,0,123),5,7,cedar,.44)
        timber(m,(37*sign,-4,0),(33*sign,-4,119),7,7,honey,.74)
    m.box((0,-7,79),(77,6,63),cedar,edge=1.3)
    m.box((0,-10.6,79),(68,2,54),'185352',edge=.58)
    for z in [49.,109.]:
        m.box((0,-10.9,z),(78,3.75,5.4),honey,edge=.63)
        for sign in (-1,1):
            m.orb((sign*33,-12.97,z),1.41,butter,7,4)
    m.box((0,-13,48),(79,8.8,4.),'e3a951',edge=.7)
    m.box((18,-14.,51),(9.5,2,1.76),cream,(0,0,.109))
    m.orb((0.,-7,118.),(14,5,9),sea,12,7)
    for e in (-1,1):
        m.orb((e*4.5,-11.68,118.),(6.12,1,1.91),cream,10,5,(.09,e*-.52,0))
    slate.done()


def spools():
    item=Object('SilkSample')
    m=item.Furnish
    for z in [1.,13.]:
        m.rings([(z-1,6.91,6.91),(z-.4,7.51,7.51),(z+.35,7.5,7.5),(z+1,7.,7.)],'eda756',20)
    m.rings([(2,6.71,6.71),(11.96,6.708,6.708)],red,26,
            paint=lambda v,t,k:pigment('c6201e','f24931',.54+.32*cos(t*7)))
    for z in [3.23,10.792]:
        m.rings([(z-.27,6.79,6.79),(z+.27,6.79,6.79)],butter,22)
    m.orb((0,0,14.),(2.12,2.12,.42),cedar,12,6)
    m.tube([(6.2,-2,7),(7.73,-7.1,6.44),(11.11,-10.17,4.03),(15.86,-10.2,1.34),(21.87,-9.35,.427),(27,-11.61,.45)],
           [(.33,4.39),(.367,4.91),(.35,4.8),(.336,4.9),(.231,4.9),(.4,4.79)],red,
           7,3,axis=(1,0,0))
    item.done()

    stamp=Object("Letterpress")
    m=stamp.Furnish
    m.box((0,0,.5),(9.3,8.7,1.),'a63827',edge=.34)
    m.box((0,0,1.86),(9.6,8.98,2.18),cedar,edge=.578)
    m.box((0,0,2.86),(9.8,9.1,.48),butter)
    m.rings([(3,4.12,4.12),(3.4,4.44,4.44),(5,2.37,2.37),(7,1.8,1.8),
             (10,2.67,2.67),(13.3,4.247,4.247),(15.1,3.91,3.91),(16.3,3.4,3.4)],sea,18)
    for z,r in [(5.6,2.49),(11.,3.52),(16.4,3.39)]:
        m.rings([(z-.26,r,r),(z+.26,r,r)],butter,16)
    for j in range(5):
        m.orb((1.4*cos(j*1.257),1.4*sin(j*1.257),16.8),(.684,1.123,.15),cream,7,4,(0,0,j*1.257-pi/2))
    m.orb((0,0,16.93),.67,'fc862b',8,5)
    stamp.done()


def fluted_paper():
    sheet=Object("FlutedPaper")
    m=sheet.Furnish
    # Low profile scalloped pastry papers. Keep warm cut edges, a dotted
    # inner circle and the stamp visible even at a 48 pixel diameter.
    m.rings([(-.23,17.9,17.9),(.08,18.26,18.26),(.16,17.87,17.87)],'cd8b41',48)
    m.rings([(.19,17.67,17.67),(.27,17.5,17.5)],'fff8d9',48)
    for j in range(16):
        a=2*pi*j/16
        p,q=cos(a),sin(a)
        m.orb((p*17.43,q*17.43,.16),(1.89,3.52,.13),'fff7d3',8,3,(0,0,a))
        m.box((p*15.57,q*15.57,.322),(.51,3.37,.09),'dea155',(0,0,a))
        m.box((p*17.43,q*17.43,.33),(.61,.61,.11),'ecb965',(0,0,a+.785))
    for j in range(5):
        a=2*pi*j/5
        m.orb((2.36*cos(a),2.36*sin(a),.41),(2.43,1.44,.113),'f4cc8f',8,3,(0,0,a))
    m.orb((0,0,.52),(.95,.95,.117),'e19b60',8,3)
    sheet.done()
    ring=Object("PaperRim")
    m=ring.Furnish
    m.tube([(cos(j*pi/24)*19.41,sin(j*pi/24)*19.41,.3) for j in range(49)],1.27,'fff5d1',6,axis=(0,0,1))
    ring.done()


begin()
fluted_paper()
counter()
lunch()
station()
spools()
atelier.ASSETS=HERE
finish('dockside',save=False)
