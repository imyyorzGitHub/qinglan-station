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
    m=o.Marmalade
    # Spindle-shaped tabby body around the spine. Muzzle points down -Y.
    m.tube([(0,-17,-1.3),(0,-15,-.91),(0,-11,-.26),(0,-6,.0),(0,1.,-.87),(0,9.,-.32),(0,13.,-.6),(0,16.,-.91),(0,18.4,-1.27)],
          [(3.84,5.17),(7.14,8.71),(8.83,10.7),(9.53,10.9),(10.11,11.11),(10.31,11.71),(9.39,10.89),(7.91,9.53),(4.22,4.16)],
          fur,26,10,paint=lambda p,t,k:pigment(pigment(fur,brown,step(.66,.99,sin(p.y*1.063+.45*sin(t*3.)))*step(-3.,2.,p.z)),white,step(-3.,-6.,p.z-.91*sin(4.*t))))
    m.orb((0,-13.68,2.91),(9.17,8.26,11.05),white,21,11)
    for side in [-1,1]:
        for i in range(3):
            u=side*(3.76+1.53*i)
            m.tube([(u,-18.,5.06),(u,-20.+.82*i,2.86),(u*1.29,-20.41+1.47*i,.53-i*.61)],
                   [1.021,1.093,.123],white,7,2)
    m.paint(.701)
    m.orb((0,-15.,7.62),(9.39,8.47,4.32),jade,25,8)
    for top in [-1,1]:
        m.tube([(9.04*sin(TAU*i/24),-15.-8.151*cos(TAU*i/24),7.62+1.041*top-.304*cos(TAU*i/24)) for i in range(24)],
            .39,'177d78' if top==1 else '134e51',6,axis=Z,loop=True)
    o.done()
    # Tiny slot, chased lip and copper hasp. Hung on a separate pivot.
    o=Object("Buckwheat")
    m=o.Marmalade.paint(.113)
    m.tube([(.769*sin(TAU*i/16),0.,1.19*cos(TAU*i/16)) for i in range(16)],.274,'c48337',7,axis=Y,loop=True)
    m.orb((0,0,-2.812),(2.096,2.14,2.072),lemon,15,9,grad=lambda p,t,k:pigment("db8a22","ffdc65",step(-4.,-2.07,p.z)))
    m.tube([(2.137*sin(TAU*i/19),-2.127*cos(TAU*i/19),-2.919) for i in range(19)],.136,'ffd976',6,axis=Z,loop=True)
    m.orb((0,-2.073,-3.22),(.48,.243,.399),umber,9,5)
    m.tube([(0,-2.077,-3.21),(0,-1.941,-3.891),(0,-1.283,-4.546),(0,-.112,-4.92)],[.169,.143,.122,.149],umber,6,axis=X)
    m.orb((-.644,-1.909,-2.21),(.41,.131,.279),snow,8,5)
    o.done()
    o=Object('Kitten')
    m=o.Marmalade
    def cheeks(p,t,k):
        v=(abs(p.x)-2.+p.z*.82-.9*sin(t*3.))*step(5.,-1.,p.y)
        return pigment(fur,white,step(2.,-.4,v)*step(6.2,4.1,p.z))
    m.orb((0.,-.86,2.72),(12.64,11.01,10.77),fur,27,14,power=.91,grad=cheeks)
    m.orb((0,-3.36,-.51),(13.31,9.04,6.61),fur,28,12,grad=lambda p,t,k:pigment(white,fur,step(-3.41,.73,p.z)*step(3.43,7.25,abs(p.x))))
    for s in (-1,1):
        m.tube([(10*s,-3.71,.51),(12.74*s,-4.01,-.64),(15.71*s,-4.17,-1.53)],
             [3.,2.1,.019],white,7,2,axis=Z)
        m.orb((s*2.73,-11.71,-1.11),(3.71,1.73,2.87),white,17,9)
        m.tube([(s*10.61,-6.18,2.94),(s*13.661,-5.014,2.68),(s*14.967,-4.346,2.881)],
            [1.713,.941,.037],fur,8,3,axis=Z,ratio=.596)
        m.tube([(s*10.12,-6.319,-1.109),(s*12.22,-5.97,-2.211),(s*14.11,-4.38,-3.299)],
            [1.92,1.211,.064],white,8,2,axis=Z,ratio=.823)
        for j in range(2):
            m.tube([(s*9.8,-8.11,5.-j*2.66),(s*11.92,-5.96,5.1-j*2.73),(s*12.36,-2.41,5.71-j*2.11)],
                 [.07,.792,.187],brown,6,2,axis=Z,ratio=.59)
        m.paint(.301)
        for d,z in [(3.56,-.984),(4.18,-1.697),(4.62,-.66)]:
            m.orb((s*d,-13.381+.107*(d-3.56),z),(.142,.128,.122),"995434",6,4)
        for j in range(3):
            m.tube([(s*5.33,-12.47,-1.17-j*.85),(s*10.67,-12.87,-.66-1.53*j),(s*(18.12-j*.36),-11.87,.6-j*2.71)],
                      [.12,.15,.016],ink,4,2,axis=Z)
        m.tube([(0,-13.68,-1.11),(s*.73,-13.63,-2.15),(s*1.63,-13.61,-2.34),(s*2.64,-13.54,-1.76)],
              [.136,.21,.21,.043],ink,5,2,axis=Z)
        m.paint()
    m.paint(.273)
    m.orb((0,-13.27,-.41),(1.37,.914,.985),pink,14,8)
    m.orb((-.317,-14.082,-.236),(.421,.115,.16),'ffd0b3',9,6)
    m.paint()
    for j in range(3):
        x=(j-1)*4.21
        m.tube([(x,-6.31,11.67),(x*.96,-9.17,9.33),(x*.78,-11.26,6.19+abs(x)*.34)],
            [.44,1.06,.06],brown,6,2,ratio=.45)
    o.done()
    for s in [-1,1]:
        o=Object('Ear'+('L' if s==1 else 'R'))
        m=o.Marmalade
        m.rings([(-1.42,5.89,4.76),(1.,5.81,4.42), (4.21,4.04,3.28,s*2.,.44),(8.54,2.02,1.91,s*3.81,1.01),
            (10.43,.43,.48,s*4.67,1.12)],fur,11)
        m.tube([(-1.47*s,-3.81,.23),(.76*s,-3.17,2.89),(2.41*s,-2.,5.21),(4.06*s,-.48,8.18)],
            [3.5,3.14,1.91,.13],pink,11,3,ratio=.37)
        for j in range(3):
            m.tube([((-2.+j)*s,-3.9,-.14),((-.93+j*1.39)*s,-3.79,1.026),((-.49+j*1.78)*s,-3.37,2.47+1.31*(j%2))],
                [.844,.621,.037],'ffdfac',6,2,axis=X,ratio=.57)
        o.done()
    o=Object("Stare")
    m=o.Marmalade.paint(.324)
    for s in (-1,1):
        m.orb((s*5.71,-11.13,2.59),(2.42,1.11,2.86),ink,14,8)
        m.orb((s*5.71,-11.55,2.58),(2.11,1.099,2.55),'689075',18,11,
            grad=lambda p,t,k:pigment('ffca52','214837',step(-.67,3.03,p.z)))
        m.orb((s*5.71,-12.11,2.91),(1.419,.68,2.201),black,16,9)
        m.orb((s*5.71-.681,-12.72,3.88),.61,snow,8,5)
        m.orb((s*5.71+.66,-12.66,1.65),.29,white,7,4)
    o.done()
    o=Object("Doze")
    m=o.Marmalade.paint(.316)
    for s in (-1,1):
        m.tube([(s*3.1,-12.14,2.21),(s*4.88,-12.16,3.41),(s*6.89,-11.54,3.79),(s*8.62,-10.76,2.92)],
               [.09,.43,.48,.13],ink,6,3,axis=Z)
    o.done()
    # Limbs are built at centre of rotation. Paws roll independently.
    o=Object("Paw")
    m=o.Marmalade
    m.tube([(0,.11,2.97),(0,.12,1.72),(0,.16,.4),(0,1.,-4.12),(0,1.88,-9.81),(0,.3,-14.17),(0,-.43,-17.38)],
             [.231,2.712,3.53,3.59,3.01,2.31,2.47],fur,13,2,paint=lambda p,t,k:pigment(fur,white,step(.59,.743,k)))
    m.orb((0,-1.33,-18.11),(3.09,4.16,2.61),white,12,6)
    for i in [-1,0,1]:
        m.orb((i*1.866,-4.13+.26*abs(i),-18.67),(1.22,1.72,1.77),white,9,6)
        m.orb((i*1.66,-3.88+.18*abs(i),-20.114),(.488,.683,.331),pink,7,5)
    m.orb((0,-1.477,-20.53),(1.438,1.29,.494),pink,10,5)
    o.done()
    o=Object("Hind")
    m=o.Marmalade
    m.tube([(0,.41,5.26),(0,.398,4.36),(0,.181,3.19),(0,0,1.),(0,-1.61,-5.),(0,-2.63,-8.64),(0,2.76,-13.41),(0,1.21,-16.7),(0,-.33,-18.71)],
             [.27,2.98,4.04,5.11,5.56,4.41,3.26,2.61,2.76],fur,15,3,
             paint=lambda p,t,k:pigment(pigment(fur,'d87a31',step(.47,.91,sin(-.837*p.z+.73*sin(2.*t)+.167*p.y))*.697),white,step(.721,.853,k)))
    m.orb((0,-1.74,-18.4),(3.37,4.56,2.66),white,16,8)
    for i in [-1,0,1]:
        m.orb((i*1.78,-4.947+.31*abs(i),-18.84),(1.386,1.74,1.916),white,9,6)
        m.orb((i*1.66,-4.91+.26*abs(i),-20.39),(.546,.652,.398),pink,8,5)
    m.orb((0,-2.079,-20.85),(1.47,1.37,.44),pink,10,5)
    o.done()
    o=Object('Plume')
    pts=[(0.,.0,.0),(.0,5.,1.),(.0,10.,3.),(-1.,15.,7.),(-1.5,17.,13.),
        (-1.64,17.,19.),(.0,15.,24.5),(2.,12.1,29.),(3.,7.,30.),(3.87,5.,28.71)]
    o.Marmalade.tube(pts,[2.24,2.6,3.07,3.12,3.1,3.24,3.18,3.11,2.37,.091],fur,10,4,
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
