"""A three-place breakfast veranda, with a pair of candles for every wish.
Run in Blender from mobile/. Centimetres, Z up, -Y toward the camera.
"""
from math import pi, sin, cos
from pathlib import Path
from random import Random
import sys
HERE = Path(__file__).absolute().parent
sys.path.insert(0, str(HERE.parent.parent / 'art'))
import atelier
from atelier import V, begin, finish, pigment
from props import Object

cream='fff2c8'
milk='fffae5'
biscuit='dc8847'
honey='ffc44c'
ochre='bc612a'
toast='763c27'
plum='9b2f32'
rose='f1503d'
sprig='759846'
jade='2c8885'
ink='1c4c54'
light='91d5b4'
brass='e29833'
TAU=2*pi

def cake():
    o=Object('SunCake')
    m=o.Frame
    # Scalloped foot, brushed sea-glaze, three layers of apricot sponge.
    m.rings([(0,22,22),(.9,23,23),(1.8,21,21),(2.1,17,17),
             (4,16,16),(5,32,32),(5.6,37,37),(6.15,37,37),(6.8,34.5,34.5)],
            jade,48,paint=lambda p,t,k:pigment(ink,'65bac0',.27+.55*k+.18*sin(12*t)))
    o.Brass.hoop((0,0,6.2),36.8,.46,honey,52,5)
    for h in (7,12,17):
        m.rings([(h-1,31.3,31.3),(h,32,32),(h+2.4,32.25,32.25),(h+3.5,31,31)],
                biscuit,48,paint=lambda p,t,k:pigment('bd682f','ffd686',.49+.14*sin(28*t+k)+.16*sin(13*t-2*k)))
        m.rings([(h+3.1,31.7,31.7),(h+4,32.23,32.23),(h+5,31.63,31.63)],cream,40)
    def drip(p,t,k):
        if k<.4:
            p.z-=4*(1-k*2.5)*(.5+.5*sin(13*t+.41*cos(5*t)))**2
        return p
    m.rings([(20.5,31.88,31.88),(20.7,32.79,32.79),(22.3,32.9,32.9),
             (23.2,32.12,32.12),(23.5,30.9,30.9),(23.5,10,10)],milk,84,warp=drip,
             paint=lambda p,t,k:pigment('ffdaab',milk,min(1,k*2.2)))
    # Piped cream, jewel-bright cherries and mint leaves outside the wicks.
    for i in range(18):
        with o.at(angle=i*TAU/18):
            if i%2:
                with o.at((0,-28.3,23.26)):
                    m.rings([(0,3.6,3.6),(1.1,4.,4.),(3,3.5,3.5),
                             (4.4,2.5,2.5,.3,0),(5.7,1.1,1.1,.66,-.54),(6,.23,.23,1.56,-1.15)],
                            milk,12,warp=lambda p,t,k:V((p.x*(1+.174*sin(5*t+k*4.5)),
                                                        p.y*(1+.174*sin(5*t+k*4.5)),p.z)))
            else:
                m.orb((0,-28.6,25.94),(3.83,3.72,3.84),rose,12,7,grad=lambda p,t,k:pigment(plum,'ff7542',k))
                m.orb((1.94,-30.53,28.38),(.65,.47,.88),milk,6,4)
                m.orb((-3.66,-27.44,24.22),(3.82,1.97,.8),sprig,8,5,(.15,.41,-.46))
            with o.at((0,-34.32,7.19)):
                m.orb((0,0,0),(3.,1.37,.93),'ffb79b' if i%2 else milk,7,5)
    o.done()

def candle():
    o=Object('WishStick')
    m=o.Frame
    m.rings([(0,1.24,1.24),(11,1.32,1.32),(11.84,1.18,1.18),(12,.54,.54)],'ffecd4',12)
    m.tube([(1.28*cos(k*.393),1.28*sin(k*.393),.21+k*.221) for k in range(52)],.28,rose,5,axis=(0,0,1))
    m.line((0,0,11.9),(.16,0,13.35),.225,toast,6)
    o.done()
    o=Object('WishFire')
    o.Glow.rings([(0,.42,.42),(.39,1.34,1.34),(1.3,1.78,1.78),(2.58,1.52,1.52),
                  (4.1,.94,.94,.25,0),(6.45,.051,.051,.71,0)],honey,10,
                 paint=lambda p,t,k:pigment('fffbaf','ff792f',k))
    o.done()

def crockery():
    o=Object('PlaceSetting')
    m=o.Frame
    m.rings([(0,9.5,9.5),(.5,10.5,10.5),(2.57,14.16,14.16),(3.,14,14),
             (2.43,12.8,12.8),(1.41,10.41,10.41)],milk,28)
    m.hoop((0,0,2.92),13.46,.343,jade,28,5)
    m.hoop((0,0,1.61),10.39,.254,'f3bd5b',24,5)
    m.box((.44,-.89,2.48),(9.44,17.8,1.07),rose,(0,0,.26),edge=.32)
    m.box((.46,-.84,3.04),(9.72,1.71,.21),cream,(0,0,.26))
    m.orb((3.66,5.51,3.18),(1.8,2.8,.98),honey,9,5)
    o.Brass.orb((-15.18,-2.56,1.4),(.8,7.48,.4),honey,8,5)
    o.Brass.orb((-15.18,6.39,1.06),(2.14,3.22,.71),brass,12,5)
    o.Brass.orb((-15.18,6.42,1.27),(1.85,2.98,.68),cream,10,5)
    with o.at((16,18,.03)):
        m.rings([(0,5,5),(.89,5.6,5.6),(11,6.4,6.4),(11.22,5.68,5.68),(8.,5.57,5.57)],jade,20)
        m.rings([(9.4,5.49,5.49),(9.6,5.53,5.53)],toast,18)
        m.hoop((0,0,11.18),6.05,.57,cream,23,5)
        m.hoop((6.86,0,6.11),3.27,.87,jade,15,5,u=V((1,0,0)),v=V((0,0,1)))
        m.hoop((0,0,3.),5.85,.43,light,18,5)
    o.done()

def chair(captain=False):
    o=Object('CaptainChair' if captain else 'SideChair')
    m=o.Frame
    m.box((0,0,45),(51,44,5),jade,edge=1.3)
    for side in (-1,1):
        m.line((22*side,19,0),(23*side,25,109),2.64,ink,10)
        m.line((24*side,-20,0),(21*side,-17,45),2.52,ink,10)
        o.Brass.orb((23*side,25,109),3.5,honey,9,5)
    for i in range(-2,3):
        m.box((8*i,22,71),(4,3.12,43),jade,(-.052,0,0),edge=.51)
    m.box((0,24,97),(47,5.6,16),jade,edge=1.72)
    m.orb((0,24.2,102),(20.35,2.97,9.9),jade,20,8)
    m.box((0,20,58),(47,4.96,8),ink,edge=.73)
    if captain:
        # A brass anchor inlaid in the back rail.
        g=o.Brass
        g.line((0,20.5,94),(0,20.5,105),.81,honey,6)
        g.hoop((0,20,105),2.2,.84,honey,12,5,u=V((1,0,0)),v=V((0,0,1)))
        g.line((-4,20,101),(4,20,101),.72,honey,6)
        g.tube([(-7,20,98),(-5,20,94),(0,20,92),(5,20,94),(7,20,98)],1,honey,6,axis=(0,1,0))
    m.orb((0,-2,48.3),(23.93,20.91,4.2),rose,20,6,power=.72)
    o.done()

def postcard():
    # Airmail on marine paper. Its front is visible in the hands and on
    # the table. A wax seal and a little sailboat repeat the promise.
    o=Object("ShipMail")
    m=o.Card
    m.box((0,0,0),(34.7,1.34,20.2),biscuit,edge=.43)
    for side in (-1,1):
        m.box((0,side*.72,0),(34.1,.48,19.7),milk,edge=.16)
        for s in (-1,1):
            for i in range(-6,7):
                m.box((2.54*i,side*1.02,s*8.86),(1.7,.2,1.37),rose if i%2 else jade,(0,.43,0))
    m.line((-16.3,-1.1,7.4),(0,-1.1,-2.24),.34,biscuit,5)
    m.line((16.3,-1.1,7.4),(0,-1.1,-2.24),.34,biscuit,5)
    m.orb((0,-1.52,-1.61),(3.2,.58,3.06),plum,19,8)
    m.orb((0,-1.94,-1.66),(2.62,.47,2.63),rose,16,7)
    m.line((0,-2.47,-3.14),(0,-2.47,-.09),.26,honey,6)
    m.line((-1.26,-2.47,-1.15),(1.26,-2.47,-1.15),.26,honey,6)
    m.tube([(-1.6,-2.47,-2.33),(0,-2.47,-3.23),(1.6,-2.47,-2.33)],.26,honey,6,axis=(0,1,0))
    m.box((10.24,1.13,.29),(.36,.21,13.67),brass)
    for i in range(4):
        m.box((1,1.12,4.73-2.81*i),(12+2*sin(i*4.72),.4,.72),ink)
    # Postage stamp.
    m.box((-11.21,1.11,3.29),(7.47,.47,7.53),jade)
    m.rings([(2,2.3,.6,-11.5,1.46),(5.98,.53,.5,-10.76,1.46)],cream,8)
    m.box((-11.72,1.47,1.27),(5.09,.66,1),rose)
    o.done()

def table():
    o=Object('ThreePlaces')
    m=o.Frame
    for i in range(10):
        m.box((0,10.4*i-46.8,75.9),(267,10.3,5.6),[ochre,'aa5629','bb6331'][i%3],edge=.53)
    for x in [-119,119]:
        for y in [-39,39]:
            m.box((x,y,37.6),(9,9,75.2),toast,edge=.66)
    # A woven runner with folded ends, falling over both edges.
    m.box((0,0,79.1),(222,107,.96),cream,edge=.39)
    for side in [-1,1]:
        m.box((0,53*side,65),(222,1.4,29),'f8c384')
        for k in range(-10,11):
            c=rose if k%2 else 'ffbea0'
            m.box((k*10.5,53.94*side,65),(4,.77,29),c)
            m.box((k*10.5,0,79.61),(4,107,.13),'ffd794')
        for z in [53,55.61]:
            m.box((0,54.29*side,z),(222,.43,1.3),plum)
        for y in [45.4,48.5]:
            m.box((0,y*side,79.8),(222,1.14,.24),rose)
    o.done()

def rail():
    o=Object("BirthdayDeck")
    m=o.Frame
    for i in range(23):
        m.box((0,i*28-360,-4.04),(1320,27.8,8),['b46742','aa5d38','b76537'][i%3])
    for step in range(-7,8):
        x=step*63
        m.box((x,239,43),(7.24,9.73,86),'398883',edge=.72)
        m.box((x,238,85),(10.2,10.15,7),cream)
        m.box((x+28,239,38),(3.7,6,76),light)
    for z in (12,78):
        m.box((0,239,z),(1080,9.2,12.27),'38887e')
    m.box((0,239,91),(1080,15.6,6),ochre,edge=1.2)
    for side in [-1,1]:
        m.box((245*side,159,173),(20,24,353),toast,edge=1.41)
        m.box((245*side,159,70),(28,30,135),jade,edge=1.42)
        m.box((245*side,159,132),(34,38,9),cream,edge=1.41)
    def high(t):return 274+58*(t/240)**2
    m.tube([(x,156,high(x)) for x in range(-250,251,10)],1.03,'ab6041',6,axis=(0,1,0))
    for j in range(-8,9):
        x=j*28
        with o.at((x,156,high(x)),(0,-x/600,0)):
            c=[honey,'38b5b4',rose,milk][j%4]
            m.rings([(-28,.2,.52),(0,11.95,.52)],c,6)
            m.box((0,0,-2.3),(21.71,2,3),cream)
    o.done()

def favour():
    o=Object('GoldenSail')
    m=o.Brass
    m.rings([(0,6,3),(1,8,4),(3,11.4,4.3),(5.5,12.4,5.5)],brass,16)
    m.hoop((0,0,4.9),1.04,.19,cream,9,5)
    m.line((0,0,5),(0,0,22),.66,'a35024',6)
    m.rings([(6.8,5.8,1.3,-6.59,0),(19.81,.36,.4,-1.67,0)],honey,8)
    m.rings([(6.8,3.91,1,4.79,0),(16.9,.29,.41,1.3,0)],cream,8)
    m.rings([(19.7,3.33,.55,3.32,0),(22.25,3.5,.35,3.53,0)],rose,6)
    o.done()

begin()
cake()
candle()
table()
chair()
chair(True)
postcard()
crockery()
rail()
favour()
atelier.ASSETS=HERE
finish('birthday',save=False)
