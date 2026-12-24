"""Animals that make the village home. All pivots lie on moving joints."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

ink='392526'
white='fff4d7'
fur='ee903b'
brown='b95425'
pink='f08b78'
snow='fffcf2'
smoke='b8c6c8'
pewter='415366'
black='302333'

def kitten():
    o=Object('Wheat')
    m=o.Frame
    # Spindle-shaped tabby body around the spine. Muzzle points down -Y.
    m.tube([(0,-17,-1.3),(0,-15,-.91),(0,-11,-.26),(0,-6,.0),(0,1.,-.87),(0,9.,-.32),(0,13.,-.6),(0,16.,-.91),(0,18.4,-1.27)],
          [(3.84,5.17),(7.14,8.71),(8.83,10.7),(9.53,10.9),(10.11,11.11),(10.31,11.71),(9.39,10.89),(7.91,9.53),(4.22,4.16)],
          fur,26,10,paint=lambda p,t,k:pigment(pigment(fur,brown,step(.66,.99,sin(p.y*1.063+.45*sin(t*3.)))*step(-3.,2.,p.z)),white,step(-3.,-6.,p.z-.91*sin(4.*t))))
    m.orb((0,-13.68,2.91),(8.76,8.26,11.05),white,15,7)
    m.orb((0,-15.,7.62),(8.92,8.16,4.32),jade,14,6)
    m.orb((0,-23.,5.12),2.01,lemon,11,6)
    m.line((0,-24.96,5.27),(0,-24.95,4.16),.18,umber,5)
    o.done()
    o=Object('Kitten')
    m=o.Frame
    def cheeks(p,t,k):
        v=(abs(p.x)-2.+p.z*.82-.9*sin(t*3.))*step(5.,-1.,p.y)
        return pigment(fur,white,step(2.,-.4,v)*step(6.2,4.1,p.z))
    m.orb((0.,-.86,2.72),(12.64,11.01,10.77),fur,27,14,power=.91,grad=cheeks)
    m.orb((0,-3.36,-.51),(13.31,9.04,6.61),fur,28,12,grad=lambda p,t,k:pigment(white,fur,step(-3.41,.73,p.z)*step(3.43,7.25,abs(p.x))))
    for s in (-1,1):
        m.tube([(10*s,-3.71,.51),(12.74*s,-4.01,-.64),(15.71*s,-4.17,-1.53)],
             [3.,2.1,.019],white,7,2,axis=Z)
        m.orb((s*2.73,-11.71,-1.11),(3.71,1.72,2.87),white,14,7)
        for j in range(2):
            m.tube([(s*9.8,-8.11,5.-j*2.66),(s*11.92,-5.96,5.1-j*2.73),(s*12.36,-2.41,5.71-j*2.11)],
                 [.07,.792,.187],brown,6,2,axis=Z,ratio=.59)
        for j in range(3):
            m.tube([(s*5.33,-12.47,-1.17-j*.85),(s*10.67,-12.87,-.66-1.53*j),(s*(18.12-j*.36),-11.87,.6-j*2.71)],
                      [.12,.15,.016],ink,4,2,axis=Z)
        m.tube([(0,-13.68,-1.11),(s*.73,-13.63,-2.15),(s*1.63,-13.61,-2.34),(s*2.64,-13.54,-1.76)],
              [.136,.21,.21,.043],ink,5,2,axis=Z)
    m.orb((0,-13.27,-.41),(1.36,.89,.94),pink,9,5)
    for j in range(3):
        x=(j-1)*4.21
        m.tube([(x,-6.31,11.67),(x*.96,-9.17,9.33),(x*.78,-11.26,6.19+abs(x)*.34)],
            [.44,1.06,.06],brown,6,2,ratio=.45)
    o.done()
    for s in [-1,1]:
        o=Object('Ear'+('L' if s==1 else 'R'))
        m=o.Frame
        m.rings([(-1.42,5.89,4.76),(1.,5.81,4.42), (4.21,4.04,3.28,s*2.,.44),(8.54,2.02,1.91,s*3.81,1.01),
            (10.43,.43,.48,s*4.67,1.12)],fur,11)
        m.tube([(-1.47*s,-3.81,.23),(.76*s,-3.17,2.89),(2.41*s,-2.,5.21),(4.06*s,-.48,8.18)],
            [3.5,3.14,1.91,.13],pink,7,2,ratio=.37)
        o.done()
    o=Object("Stare")
    m=o.Frame
    for s in (-1,1):
        m.orb((s*5.71,-11.13,2.59),(2.42,1.11,2.86),ink,14,8)
        m.orb((s*5.71,-11.55,2.58),(2.11,.86,2.51),'689075',13,7)
        m.orb((s*5.71,-12.11,2.71),(1.62,.67,2.44),black,12,7)
        m.orb((s*5.71-.681,-12.72,3.88),.61,snow,8,5)
        m.orb((s*5.71+.66,-12.66,1.65),.29,white,7,4)
    o.done()
    o=Object("Doze")
    m=o.Frame
    for s in (-1,1):
        m.tube([(s*3.1,-12.14,2.21),(s*4.88,-12.16,3.41),(s*6.89,-11.54,3.79),(s*8.62,-10.76,2.92)],
               [.09,.43,.48,.13],ink,6,3,axis=Z)
    o.done()
    # Limbs are built at centre of rotation. Paws roll independently.
    o=Object("Paw")
    m=o.Frame
    m.tube([(0,.16,.4),(0,1.,-4.12),(0,1.88,-9.81),(0,.3,-14.17),(0,-.43,-17.38)],
             [3.53,3.59,3.01,2.31,2.47],fur,11,2,paint=lambda p,t,k:pigment(fur,white,step(.54,.68,k)))
    m.orb((0,-1.33,-18.11),(3.09,4.16,2.61),white,12,6)
    for i in range(2):m.orb((i*2.06-1.03,-4.,-18.67),(1.49,1.72,1.77),white,8,5)
    o.done()
    o=Object("Hind")
    m=o.Frame
    m.tube([(0,0,1.),(0,-1.61,-5.),(0,-2.63,-8.64),(0,2.76,-13.41),(0,1.21,-16.7),(0,-.33,-18.71)],
             [5.11,5.56,4.41,3.26,2.61,2.76],fur,12,2,paint=lambda p,t,k:pigment(fur,white,step(.61,.76,k)))
    m.orb((0,-1.74,-18.4),(3.37,4.56,2.66),white,12,6)
    o.done()
    o=Object('Plume')
    pts=[(0.,.0,.0),(.0,5.,1.),(.0,10.,3.),(-1.,15.,7.),(-1.5,17.,13.),
        (-1.64,17.,19.),(.0,15.,24.5),(2.,12.1,29.),(3.,7.,30.),(3.87,5.,28.71)]
    o.Frame.tube(pts,[2.24,2.6,3.07,3.12,3.1,3.24,3.18,3.11,2.37,.091],fur,10,4,
      paint=lambda p,t,k: white if k>.78 else brown if (k*5.31+.31)%1.<.37 else fur)
    o.done()

def lake():
    from pond import waterfowl
    waterfowl()
    o=Object("Gull")
    m=o.Frame
    m.tube([(0,-19,4),(0,-15,4),(0,-12,3),(0,-6,0),(0,3,-.15),(0,13,.3),(0,21,1.7)],
      [2.66,5.31,5.41,6.62,6.14,3.78,2.19],white,10)
    m.tube([(0,-18.,4.),(0,-22.,4.),(0,-25.,3.39)],[1.91,1.74,.31],lemon,7)
    for s in [-1,1]:
        m.orb((s*4.19,-17.6,5.24),.96,ink,7,4)
        for j in range(3):
            m.orb((s*(1.+2.06*j),18.,1.),(2.31,8.,1.21),white,8,4,(.12,0,-s*.12*j))
    o.done()
    for s in [-1,1]:
        o=Object("Sail"+("L" if s==1 else "R"))
        m=o.Frame
        m.tube([(.0,-.2,1.),(s*12.,.0,3.1),(s*25.,.1,5.81),(s*41.,5.14,3.91),(s*54.,10.,1.1),(s*60.,13.1,-.41)],
           [(7.,2.2),(9.6,2.61),(8.67,2.27),(6.42,1.65),(3.31,1.08),(.076,.059)],
           white,8,2,Y,paint=lambda p,t,k:pigment(smoke,pewter,step(.59,.78,k)) if p.z>2.1 else pigment(snow,pewter,step(.7,.96,k)))
        for j in range(4):
            m.orb(((43.+3.83*j)*s,9.+1.8*j,2.57-.84*j),(7.91-j*.42,2.,.891),pewter,7,4,(.13,s*.27,s*.84))
        o.done()
        for j in range(2):
            b=Object(('Butter' if j==0 else 'Sulphur')+('L' if s==1 else 'R'))
            m=b.Frame
            for k in [-1,1]:
                x=(3.46-k*.82)*s
                y=1.77*k
                c=('ffc843' if k>0 else 'ff9138') if j else ('ffe7b1' if k>0 else 'fff9e2')
                m.orb((x,y,.29),(3.72-k*.57,2.3,.46),brown if j else steel,9,4,(0,0,.52*s*k))
                m.orb((x*.87,y,.32),(3.14-k*.52,2.11,.51),c,9,5,(0,0,.5*s*k))
            b.done()
    o=Object('Petal')
    o.Frame.orb((0,0,0),(1.66,3.12,.25),'ffd29e',7,4,(0.,.16,.21))
    o.done()
    o=Object('Breeze')
    o.Frame.tube([(0,-9,0),(-1.61,-4,1.),(-.7,2,1.4),(.44,7.,1.),(1.,11.,2.)],[.14,2.31,2.63,1.91,.26],milk,6,ratio=.11)
    o.Frame.line((-.71,-7,.73),(.0,11.,2.26),.19,'ffdc80',5)
    o.done()
    o=Object('Post')
    o.Frame.line((0,0,-27.),(0,0,96.),[4.79,3.36],oak,8)
    o.Frame.line((0,0,89.),(0,0,97.),4.1,steel,8)
    o.Frame.orb((0,0,98.2),5.43,soft,8,5)
    o.done()

begin()
kitten()
lake()
from pond import foliage
foliage()
finish('nature/companions')
