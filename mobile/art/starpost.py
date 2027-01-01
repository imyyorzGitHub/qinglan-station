"""Harbour auction, a letter in a paper boat, and the flying post.
blender -b --factory-startup --python-exit-code 1 -P art/starpost.py
Centimetres, Z up, looking from -Y. Each working joint has its own origin.
"""
from math import sin, cos, pi
from pathlib import Path
from random import Random
import sys
HERE=Path(__file__).absolute().parent
sys.path.insert(0,str(HERE.parent.parent/'art'))
import atelier
from atelier import begin, finish, V, X, Y, Z, pigment
from props import Object, circle, timber

dark='203e4e'
ink='125354'
lagoon='267f7f'
mint='5ac7ac'
pea='82ad53'
rope='aa6231'
oak='d48b47'
sun='ffbf37'
saffron='ee8a17'
milk='fff6d8'
buff='ffe4a7'
coral='ef4931'
red='ab3231'
black='562e26'
violet='73335b'
sky='578ec0'
dew='7fe9f5'
tau=2*pi
rng=Random(217)

def wheel(o,p,r,c,n=8):
    with o.at(p):
        o.Frame.hoop((0,0,0),r,r*.16,c,24,6,u=X,v=Z)
        o.Brass.line((0,-r*.28,0),(0,r*.28,0),r*.341,saffron,14)
        o.Brass.orb((0,-r*.282,0),r*.216,sun,9,5)
        for i in range(n):
            a=i*tau/n
            o.Frame.line((0,0,0),(r*cos(a),0,r*sin(a)),.083*r,c,5,axis=Y)

def gantry():
    o=Object('FreightPier')
    m=o.Frame;g=o.Brass
    for i in range(17):
        x=(i-8)*28
        col=rng.choice(['d88a46','e69b58','d98e52','d99245'])
        m.box((x,0,5),(27.72,129,10),col,edge=.81)
        for j in (-1,1):
            m.orb((x,58*j,10),(1.53,1.53,.62),black,6,3)
        for _ in range(2):
            m.box((x+rng.uniform(-10,10),rng.uniform(-21,21),10.14),(.72,rng.uniform(9,62),.2),rope)
    for j in (-1,1):
        m.box((0,60*j,-7),(465,10,16),black,edge=1.2)
        m.box((0,64*j,1),(474,5,7),ink,edge=1.25)
        for x in (-201,-102,0,102,201):
            g.orb((x,66*j,1),2.4,sun,7,4)
        with o.at((220*j,12,10)):
            m.box((0,0,16),(28,58,32),ink,edge=2)
            m.box((0,0,112),(16,31,184),lagoon,edge=3)
            m.box((0,-15.43,111),(9,1,144),mint)
            for z in (26,159,192):
                g.box((0,0,z),(19,34,8),saffron,edge=1.2)
                for x in (-5,5):
                    g.orb((x,-17.4,z),1.72,buff,6,4)
            timber(m,(0,0,139),(-55*j,0,194),9,10,ink,1.1)
            m.orb((0,0,211),(13,16,8),coral,12,5)
            g.line((0,0,211),(0,0,227),2,saffron,8)
            o.Glow.orb((0,0,228),(5.4,5.4,7.6),sun,9,5)
    m.box((0,12,207),(486,22,20),ink,edge=1.6)
    m.box((0,12,214),(491,25,5.3),mint,edge=1)
    g.box((0,-.82,202),(481,3,6),saffron,edge=.58)
    for i in range(4):
        x=(i-1.5)*100
        m.box((x,0,11.5),(94,95,3),black,edge=1.1)
        m.box((x,0,13.34),(90,92,3),rope,edge=.9)
        for j in (-1,1):
            m.box((x+41*j,0,15),(4.6,92,3.6),buff,edge=.71)
            m.box((x+21*j,35,15),(2.5,12,2),milk)
        m.hoop((x,0,15.14),23,1.64,buff,20,4)
        m.box((x,-57,11),(69,13,3),lagoon,edge=.78)
        for j in range(i+1):
            m.box((x+9*(j-i*.5),-57,12.7),(5.3,8,1.35),buff)
        m.box((x,0,15),(23,4,1.5),buff)
        m.box((x,0,15),(4,23,1.5),buff)
    for side in (-1,1):
        with o.at((side*219,-17,57)):
            if side<0:
                wheel(o,(0,0,0),21,coral)
                o.Brass.line((0,0,0),(0,-17,0),3.6,saffron,10)
                m.box((0,-18,9),(6,6,22),ink,edge=1.24)
                m.line((0,-17,20),(0,-29,20),4.24,black,9)
            else:
                m.hoop((0,0,0),18,6,coral,20,6,u=X,v=Z)
                for k in range(4):
                    a=(k+.5)*pi/2
                    m.box((18*cos(a),0,18*sin(a)),(12.94,12.8,9.7),milk,(0,-a,0),edge=1)
    # a little row of signal bulbs above the travelling carriage
    for i in range(15):
        x=30*(i-7)
        m.orb((x,-.4,210),2.4,milk if i%2 else sun,7,4)
    o.done()

def crane():
    o=Object('CraneHead')
    m=o.Frame
    m.box((0,0,-6),(52,38,24),red,edge=3.3)
    m.box((0,-2,-10),(49,40,15),coral,edge=3)
    m.box((0,0,-21),(34,21,8),dark,edge=2)
    for j in (-1,1):
        wheel(o,(j*15,-23,1),9.8,ink,6)
    o.Brass.orb((0,-21,-12),6,sun,8,4)
    o.done()
    o=Object('HoistLine')
    # Runtime scales Y along the two fall ropes.
    for j in (-1,1):
        o.Frame.line((j*7,0,0),(j*7,0,100),1.45,black,6)
    o.done()
    o=Object('CraneClaw')
    m=o.Frame;g=o.Brass
    m.box((0,0,22),(23,12,22),ink,edge=2.32)
    g.line((0,-7,22),(0,7,22),8,saffron,14)
    g.orb((0,-7,22),4.7,sun,10,5)
    m.tube([(0,0,19),(0,0,10),(-6,0,8),(-7,0,3),(-3,0,0),(4,0,0),(7,0,4),(7,0,7)],2.76,black,8,axis=Y)
    o.done()

def case(pie):
    o=Object('TartCrate' if pie else 'RollCrate')
    m=o.Frame;g=o.Brass
    top=67 if pie else 46
    a,b,c=(coral,red,sun) if pie else (lagoon,ink,mint)
    m.box((0,0,top*.5),(78,72,top),b,edge=3.86)
    for side in (-1,1):
        m.box((0,35*side,top*.5),(70,4,top-10),a,edge=.94)
        for j in range(2 if pie else 1):
            m.box((39*side,0,top/(3 if pie else 2)*(1+j)),(2,62,12),a,edge=.91)
    for z in (4,top-1):
        m.box((0,0,z),(81,75,6),oak,edge=1.07)
        m.box((0,0,z+1.31),(81.4,75.4,1.48),buff)
        for side in (-1,1):
            g.box((side*33.5,-35,z),(14,8,7.4),saffron,edge=.82)
            g.orb((side*33.5,-39,z),1.93,buff,6,4)
    # Split lid and hemp sling.
    for i in range(-2,3):
        m.box((15.78*i,0,top+1.93),(15,73,3),a if i%2 else b)
    for j in (-1,1):
        m.box((j*25,0,top/2+1),(5,78,top+6.6),buff,edge=.97)
        g.box((j*25,-39,top*.45),(8,3,7),saffron,edge=.7)
        m.line((j*25,0,top+4),(0,0,top+20),1.67,milk,7)
        g.hoop((0,0,top+21),4.8,1.54,sun,12,5,u=X,v=Z)
    mid=top*.5
    m.line((0,-37,mid),(0,-40,mid),min(20,top*.335),milk,24)
    if pie:
        m.line((0,-40.8,mid),(0,-42,mid),15.76,rope,21)
        m.line((0,-42,mid),(0,-43,mid),12.2,sun,18)
        for v in (-1,1):
            for i in (-1,0,1):
                m.box((i*6,-43.5,mid),(2.4,1.8,22),milk,(0,.63*v,0))
    else:
        m.orb((0,-41,mid),(13,3.1,7.65),saffron,12,6,(0,-.38,0))
        for i in (-1,0,1):
            m.box((4.63*i,-44,mid+1.85*i),(2.25,1.6,9),milk,(0,.28,0),edge=.46)
    for i in range(2 if pie else 1):
        m.orb(((i-.5)*16 if pie else 0,-24,top+4),(6,6,1.38),milk,9,4)
    o.done()

def banner():
    o=Object('EarBanner')
    m=o.Frame
    m.line((0,0,0),(0,0,146),2.18,rope,8)
    o.Brass.orb((0,0,147),5,sun,8,5)
    m.box((47,0,103),(94,2,76),coral,edge=.48)
    for s in (-1,1):
        m.box((47,-1,103+34*s),(93,2.1,4),sun)
        m.line((42,-2.4,80),(52,-2.4,119),1.41,milk,5)
        for j in range(4):
            m.orb((46+s*6+2*j,-2.27,94+j*8),(3.5,1.8,6.77),buff,8,4,(0,s*.73,0))
    m.orb((54,-2.26,127),(3.42,1.7,6.47),milk,8,4)
    o.done()
    o=Object('FoldMail')
    o.Frame.box((0,0,.4),(27,18.5,.82),milk,edge=.26)
    for i in range(-3,4):
        for s in (-1,1):
            o.Frame.box((3.64*i,8.53*s,.88),(1.77,1.53,.16),coral if i%2 else sky,(0,0,.3))
    for s in (-1,1):
        o.Frame.line((13*s,7.72,1),(0,-2,1),.35,oak,5)
    o.Frame.orb((0,-1.5,1.2),(2.4,2.4,.57),red,12,5)
    o.Brass.orb((0,-1.5,1.61),(1.56,1.56,.53),sun,8,4)
    o.done()

def proof_gifts():
    # A compass one can still recognise on the breakfast table. Its hand
    # lives in local XY on the dial, so the ship's roll need not move it.
    o=Object('QuayCompass')
    m=o.Frame; b=o.Brass
    m.box((0,0,1.5),(21,8,3),dark,edge=.9)
    b.box((0,0,3.1),(18,7,.7),sun)
    m.line((0,2.7,14),(0,-1.56,14),10.5,rope,28)
    m.line((0,-1.55,14),(0,-1.81,14),9.77,ink,28)
    b.hoop((0,-1.57,14),10,.826,sun,28,5,u=X,v=Z)
    b.hoop((0,.47,26.1),2.4,.63,saffron,12,6,u=X,v=Z)
    for j in range(12):
        a=j*tau/12
        m.line((9*cos(a),-2.,14+9*sin(a)),((7 if j%3 else 6)*cos(a),-2.,14+(7 if j%3 else 6)*sin(a)),.38,buff,4)
    o.done()
    o=Object('PolePointer')
    for j in (1,-1):
        o.Frame.orb((0,0,j*3.92),(1.53,.69,4.11),coral if j==1 else milk,6,4)
    o.Brass.orb((0,-.46,.0),1.61,sun,10,4)
    o.done()
    o=Object('TwoSuns')
    # The two glass stars hang from one arch on the edge of the boat.
    m=o.Frame
    m.box((0,0,1.3),(22,8,2.6),ink,edge=.66)
    o.Brass.line((0,0,1.9),(0,0,24),1.037,rope,7)
    m.tube([(-11,0,22.4),(-12,0,25),(-9,0,26.5),(0,0,23),(9,0,26.5),(12,0,25),(11,0,22.4)],.69,sun,7)
    o.Brass.orb((0,0,24),2.17,sun,9,5)
    for i in (-1,1):
        x=10*i
        c=dew if i>0 else sun
        o.Brass.line((x,0,22.4),(x,0,19),.39,rope,6)
        m.hoop((x,0,12),7.4,.67,rope,19,5,u=X,v=Z)
        for j in range(5):
            a=j*tau/5
            o.Glow.orb((x+3.38*sin(a),0,12+3.38*cos(a)),(1.78,2.25,3.31),c,7,4,(0,a,0))
        o.Glow.orb((x,-.42,12),3.33,milk,8,5)
    o.done()

def siding():
    # Abandoned breakfast car on a short level siding. Two rails, 112 cm
    # apart, share z=0 with the wheel treads. Posts go into the hillside.
    o=Object('MillSiding')
    m=o.Frame
    for s in (-1,1):
        for x in (-232,-115,0,115,232):
            m.box((x,s*74,-86),(14,14,148),black)
            m.box((x,s*74,-41),(16,16,9),ink)
            for k in (-1,1):
                if abs(x+k*47)<243:
                    m.line((x,s*74,-62),(x+k*48,s*74,-21),6.2,rope,5,axis=Y)
        m.box((0,s*74,-25),(534,14,17),rope,edge=1.2)
        m.box((0,s*83,-22),(534,6,8),dark)
        for x in range(-230,231,46):
            o.Brass.orb((x,s*86,-22),2.4,sun,6,3)
    for i in range(21):
        x=(i-10)*25.6
        m.box((x,0,-12.5),(25,185,10),[oak,rope,'bd702f','cd7b3e'][i%4],edge=.6)
        for s in (-1,1):
            m.box((x,s*56,-6.5),(11,21,2.6),black)
    for s in (-1,1):
        m.box((0,56*s,-4.5),(544,8,7),dark)
        m.box((0,56*s,-1),(545,9,2),buff)
        for x in (-256,256):
            m.box((x,s*56,1.6),(12,16,18),ink,edge=1.5)
            m.box((x,s*56,12),(12,18,4),saffron)
    # The little fold-out steps, for the original car's windmill stop.
    for j in range(3):
        y,z=-102-18*j,-16-16*j
        m.box((158,y,z-51),(76,18,98),rope)
        m.box((158,y,z),(81,19,6),oak,edge=.8)
        m.box((158,y-10,z-1),(72,2,4),sun)
    o.done()

def playbill():
    # A noon play and a moon play. The handbills which lose the flag are
    # printed on the back of the breakfast invitations. The centre is the
    # pivot of the top rod so the whole thing can sway under the silk.
    o=Object('Playbill')
    m=o.Frame
    m.box((0,0,-17),(26,1.1,33),violet,edge=.29)
    for z in (-33,0):
        o.Brass.line((-15,0,z),(15,0,z),1.28,saffron,9)
        for side in (-1,1):
            o.Brass.orb((15*side,0,z),1.7,sun,8,4)
    for side in (-1,1):
        m.line((10.4*side,0,0),(0,0,11.9),.56,rope,6)
        m.box((12.3*side,0,-16.5),(2.3,1.48,31.6),coral)
        m.line((10.8*side,0,-33),(10.8*side,0,-39),.48,sun,5)
        m.orb((10.8*side,0,-39.4),(1.6,1.6,3.7),coral,7,4)
    o.Glow.orb((-3,-.68,-12),(6.8,.72,6.8),sun,12,5)
    o.Glow.orb((3,-1,-19),(7.1,1.2,7.1),milk,12,5)
    m.orb((.5,-1.78,-17.4),(5.7,.88,5.8),red,12,5)
    for x in (-6,0,6):
        m.box((x,-.81,-28),(4.1,.39,1.75),saffron)
    # The back is an envelope, its fold and seal visible in flight.
    m.box((0,.63,-17),(20,.49,16),milk)
    for s in (-1,1):
        m.line((10*s,1.06,-9),(0,1.06,-18),.51,oak,5)
    m.orb((0,1.42,-18),(2.65,.61,2.65),red,9,4)
    o.Brass.orb((0,1.72,-18),(1.53,.94,1.53),sun,8,4)
    o.done()

def hotair():
    # Lamps hang at the end of a chosen ribbon and over recipients' roofs.
    for i in range(2):
        o=Object('PortLight' if not i else 'MillLight')
        m=o.Frame
        c=dew if not i else sun
        o.Glow.rings([(0,7,7),(3,13,13),(10,19,19),(22,21,21),(32,17,17),(41,8,8)],
                     c,14,paint=lambda p,t,k:pigment(sky if not i else coral,milk,sin(k*pi)**2))
        for j in range(6):
            a=tau*j/6
            with o.at(angle=a):
                m.tube([(0,-8,0),(0,-17,8),(0,-21,21),(0,-17,32),(0,-9,41)],.7,buff,4)
        for z in (0,41):o.Brass.line((0,0,z-2),(0,0,z+2),9,saffron,10)
        m.line((0,0,43),(0,0,55),.85,black,6)
        m.line((0,0,-3),(0,0,-20),2.31,coral if i else mint,6)
        o.done()
    o=Object('PinFlower')
    for i in range(10):
        with o.at(angle=i*tau/10):
            o.Glow.orb((0,42,0),(13,30,5),buff if i%2 else sun,9,4,
                       grad=lambda p,t,k:pigment(saffron,milk,k*.75))
            o.Frame.orb((0,28,4),(8,21,4),coral,7,4)
    o.Glow.orb((0,0,4),(19,19,10),sun,14,7)
    o.done()
    o=Object('KiteTail')
    m=o.Glow
    m.orb((0,0,0),(34,14,13),dew,10,5)
    m.orb((19,-11,3),3.4,dark,8,4)
    for j in (-1,1):
        m.orb((-35,0,j*8),(12,3,6),sun,7,4,(0,j*.68,0))
        m.orb((6,-11,j*9),(8,3,6),milk,7,4,(0,j*.68,0))
    o.done()

begin()
gantry()
crane()
case(True)
case(False)
banner()
playbill()
hotair()
siding()
proof_gifts()
atelier.ASSETS=HERE
finish('starpost',save=False)
