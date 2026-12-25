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

def gem():
    # Topological disk for the corneas. The ellipse can close to a soft
    # curved line. The lashes stay attached to its perimeter as it folds.
    o=Object("Stare")
    m=o.Marmalade.paint(.324)
    def skin(x,h):
        top=11.0135+h*(-.7359+h*(.3426+h*(-.0877-.2581*h)))
        first=-1.0361+h*(.1523+h*(-.1532-.0056*h))
        second=-.252+h*(-.087+.0233*h)
        third=-.0057-.0692*h
        return top+x*(first+x*(second+x*(third-.0243*x)))
    for s in (-1,1):
        for j,r in enumerate((.0095,.151,.304,.451,.594,.713,.823,.901,.948,.971,.985,1.)):
            row=[]
            for i in range(48):
                a=TAU*i/48.
                q=r*cos(a)
                v=r*sin(a)
                x=s*5.74+2.482*q
                z=2.863+v*2.876
                y=skin(s*q,v)+.114+.79*(1.-r*r)-.261*(1.-step(.0,.065,1.-r*r))
                amber=pigment('ffcb58','155544',step(-1.,.4,v))
                pigment_here=ink if r>.871 or (q/.566)**2+((v-.108)/.767)**2<1. else amber
                if (q+.236)**2+(v-.43)**2<.044:pigment_here=snow
                row.append(m.pt((x,-y,z),pigment_here,(.5+.5*q,.5+.5*v)))
            if not j:m.close(row)
            else:m.bridge(before,row,flip=True)
            before=row
    o.done()

def kitten():
    o=Object('Wheat')
    m=o.Marmalade
    # Spindle-shaped tabby body around the spine. Muzzle points down -Y.
    def saddle(p,t,k):
        # Fur changes direction where the legs join the back. Five russet
        # stripes with pointed pen tips wrap down from the spine.
        x,y,z=p
        belly=step(-2.1,-6.9,z-.971*sin(4*t)-.36*sin(y*3.6+z))
        honey=pigment('f2a249','ea812f',step(-2.,9.,z))
        tone=pigment(honey,'fff0cc',belly)
        rib=sin(y*1.047+.437*sin(t*3.)+.055*x+.033*max(0.,10.-z))
        strength=step(-3.+2.*sin(.676*y),3.8,z)
        return pigment(tone,'ad451f',strength*step(.82-.49*strength,.997,rib))
    m.tube([(0,-17,-1.3),(0,-15,-.91),(0,-11,.21),(0,-6,.48),(0,1.,-.78),(0,7.,-.42),
            (0,11.,.42),(0,15.,.32),(0,17.6,-.11),(0,19.,-.72),(0,20.08,-1.24)],
          [(3.84,5.17),(7.83,9.31),(9.03,11.32),(9.19,10.71),(10.07,10.59),(10.646,11.34),
           (10.723,11.94),(9.,10.67),(6.87,8.56),(4.733,6.48),(.221,.408)],
          fur,38,8,paint=saddle)
    m.orb((0,-13.68,2.91),(9.17,8.26,11.05),white,30,15)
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
    m.orb((0,0,-2.812),(2.096,2.14,2.072),lemon,28,14,grad=lambda p,t,k:pigment("db8a22","ffdc65",step(-4.,-2.07,p.z)))
    m.tube([(2.137*sin(TAU*i/19),-2.127*cos(TAU*i/19),-2.919) for i in range(19)],.136,'ffd976',6,axis=Z,loop=True)
    m.orb((0,-2.073,-3.22),(.48,.243,.399),umber,9,5)
    m.tube([(0,-2.077,-3.21),(0,-1.941,-3.891),(0,-1.283,-4.546),(0,-.112,-4.92)],[.169,.143,.122,.149],umber,6,axis=X)
    m.orb((-.644,-1.909,-2.21),(.41,.131,.279),snow,14,8)
    o.done()
    o=Object('Kitten')
    m=o.Marmalade
    def cheeks(p,t,k):
        # A single surface from chin to crown. A tapering blaze between
        # the eyes, russet wash over the ears and paler wool at the jaw.
        x,y,z=p
        v=abs(x)-1.28+.682*z-.27*sin(x*1.48+.481*z)
        bridge=step(.48,-1.01,v)*step(-6.,-10.,y)
        cream=step(.29,-1.52,z+.416*sin(2*t+.46)-.062*y)
        muzzle=exp(-((abs(x)-2.21)/4.531)**2-((z+1.691)/2.388)**2)*step(-7.99,-11.1,y)
        cream=max(cream,step(.151,.551,muzzle))
        honey=pigment('f7aa52','df772d',step(-2.72,13.97,z))
        pale=pigment('fff8e6','ffebd4',step(1.,-6.64,z))
        tone=pigment(honey,pale,max(cream,bridge))
        # Low frequency stripe colour is visible in the .blend file as
        # well as in the exported mesh. Fine tips are outlined in Godot.
        bar=step(1.01,.58,abs(abs(x)-(4.2+.317*(z-10.))))*step(7.,9.,z)
        bar=max(bar,step(1.17,.41,abs(x+.11*sin(z)))*step(6.21,7.881,z))
        tick=step(10.23,11.63,abs(x))*step(-.71,-4.31,y)
        tick*=step(.651,.298,min(abs(z-4.16-.2*(y+5.)),abs(z-1.36-.234*(y+6.))))
        return pigment(tone,'aa4623',max(.81*bar,.86*tick))
    ovoid=[(-7.689,.49,.69,0,-1.639),(-7.28,4.34,3.927,0,-2.11),
        (-6.42,7.61,7.01,0,-2.52),(-4.6,10.84,9.774,0,-2.05),
        (-2.29,12.94,10.953,0,-1.47),(.06,13.46,11.377,0,-1.08),
        (2.31,12.924,11.147,0,-.86),(4.91,12.319,10.863,0,-.71),
        (7.01,11.474,10.13,0,-.63),(9.69,9.577,8.422,0,-.53),
        (11.81,6.991,6.41,0,-.399),(13.07,3.78,3.533,0,-.26),
        (13.51,.277,.283,0,-.216)]
    def soft_jaw(p,t,k):
        x,y,z=p
        # The muzzle pushes forward underneath the wet nose. Round the
        # paired pads out of the same cheek instead of intersecting spheres.
        pad=exp(-((abs(x)-2.45)/3.31)**2-((z+1.13)/2.881)**2)
        # Draw the locks from the silhouette so their bases have a
        # continuous normal field even when the head turns edge-on.
        flank=step(8.91,12.071,abs(x))*exp(-((y+3.396)/3.41)**2)
        tuft=exp(-((z-2.729)/.847)**2)*flank
        flare=exp(-((z+.92)/.98)**2)*flank
        edge=exp(-((z+2.78)/.751)**2)*flank
        x+=copysign(2.317*tuft+2.727*flare+1.93*edge,x)
        return V((x,y-1.037*pad*step(-9.,-11.56,y),z-.106*pad+.631*tuft-.764*flare-.617*edge))
    m.rings(ovoid,fur,68,6,power=.923,paint=cheeks,warp=soft_jaw)
    for s in (-1,1):
        # Sound points set into the whisker pads.
        m.paint(.301)
        for d,z in [(3.61,-1.091),(4.31,-1.791),(4.76,-.795)]:
            m.orb((s*d,-13.211+.461*(d-3.58),z),(.143,.156,.154),'995434',9,7)
        m.paint(.242)
        for j in range(3):
            m.tube([(s*4.75,-12.466,-1.274-j*.693),(s*8.564,-12.993,-.949-j*1.243),
                    (s*13.09,-12.972,-.38-j*1.786),(s*(18.446-j*.569),-11.816,.827-j*2.41)],
                      [.104,.139,.088,.008],ink,6,4,axis=Z)
        m.paint(.301)
        m.tube([(0,-13.61,-.826),(s*.532,-13.449,-1.847),(s*1.413,-13.411,-2.282),(s*2.257,-13.387,-2.246),(s*2.923,-13.39,-1.849)],
              [.143,.187,.178,.136,.026],ink,7,3,axis=Z)
        m.paint()
    m.paint(.273)
    m.rings([(-1.374,.338,.292,0,-13.517),(-1.07,.93,.661,0,-13.451),(-.231,1.416,1.04,0,-13.238),
        (.217,1.281,.884,0,-13.117),(.421,.599,.616,0,-13.072)],pink,24,3,
        paint=lambda p,t,k:pigment('aa5456','ff9c82',step(-1.34,-.043,p.z)))
    m.orb((-.377,-14.104,-.182),(.414,.131,.177),'ffdcc0',13,7,(0,.18,.0))
    m.paint()
    o.done()
    for s in [-1,1]:
        o=Object('Ear'+('L' if s==1 else 'R'))
        m=o.Marmalade
        m.rings([(-1.42,5.89,4.76),(1.,5.81,4.42), (4.21,4.04,3.28,s*2.,.44),(8.54,2.02,1.91,s*3.81,1.01),
            (10.33,.934,.928,s*4.583,1.153),(10.851,.183,.207,s*4.691,1.248)],fur,24,3,
            paint=lambda p,t,k:pigment('f7a54d','cf632b',step(1.,10.,p.z)))
        m.tube([(-1.47*s,-3.81,.23),(.76*s,-3.262,2.89),(2.41*s,-2.15,5.21),(4.06*s,-.48,8.36)],
            [3.5,3.04,1.98,.127],pink,19,5,ratio=.39,
            paint=lambda p,t,k:pigment('b55040','fbad93',step(1.431,6.41,p.z)))
        for j in range(4):
            m.tube([((-2.+j)*s,-4.011,-.174),((-.93+j*1.095)*s,-4.411,.985),((-.438+j*1.312)*s,-3.337,2.781+1.316*(j%2))],
                [.843,.735,.013],'ffdfac',7,3,axis=X,ratio=.49)
        o.done()
    gem()
    # Limbs are built at centre of rotation. Paws roll independently.
    o=Object("Paw")
    m=o.Marmalade
    m.tube([(0,.11,4.662),(0,.12,2.641),(0,.16,.4),(0,1.,-4.12),(0,1.88,-9.81),(0,.3,-14.17),(0,-.43,-17.38)],
             [.312,3.246,4.162,3.89,3.051,2.326,2.47],fur,19,5,
             paint=lambda p,t,k:pigment(pigment(fur,'d46634',step(.461,.997,cos(-p.z*1.142-.573*sin(t*2)))*.58),
                          white,max(step(.633,.776,k+.021*sin(t*3.)),step(-2.,3.3,p.z-1.691*sin(1.*t)))))
    wrist=len(m.v)
    m.orb((0,-1.33,-18.11),(3.09,4.16,2.61),white,12,6)
    for i in [-1,0,1]:
        m.orb((i*1.866,-4.13+.26*abs(i),-18.67),(1.22,1.72,1.77),white,9,6)
        m.orb((i*1.66,-3.88+.18*abs(i),-20.114),(.488,.683,.331),pink,7,5)
    m.orb((0,-1.477,-20.53),(1.438,1.29,.494),pink,10,5)
    # A longitudinal coordinate follows the sweep through each joint.
    # Give toes, pads and claws the last station together. They should
    # stay solid while the wrist bends, even on the lowest mesh LOD.
    for i in range(wrist,len(m.v)):m.uv[i]=(m.uv[i][0],1.)
    o.done()
    o=Object("Hind")
    m=o.Marmalade
    m.tube([(0,.41,6.46),(0,.398,5.36),(0,.181,3.19),(0,0,1.),(0,-1.61,-5.),(0,-2.63,-8.64),(0,2.76,-13.41),(0,1.21,-16.7),(0,-.33,-18.71)],
             [.491,3.28,4.793,5.653,5.671,4.48,3.13,2.633,2.76],fur,20,5,
             paint=lambda p,t,k:pigment(pigment(fur,'b84d28',step(.514,.931,sin(-.997*p.z+.476*sin(2.*t)+.179*p.y))*.778),
                                        white,step(.719,.836,k+.012*sin(t*3.))))
    wrist=len(m.v)
    m.orb((0,-1.74,-18.4),(3.37,4.56,2.66),white,16,8)
    for i in [-1,0,1]:
        m.orb((i*1.78,-4.947+.31*abs(i),-18.84),(1.386,1.74,1.916),white,9,6)
        m.orb((i*1.66,-4.91+.26*abs(i),-20.39),(.546,.652,.398),pink,8,5)
    m.orb((0,-2.079,-20.85),(1.47,1.37,.44),pink,10,5)
    for i in range(wrist,len(m.v)):m.uv[i]=(m.uv[i][0],1.)
    o.done()
    o=Object('Plume')
    pts=[(0.,.0,.0),(.0,5.,1.),(.0,10.,3.),(-1.,15.,7.),(-1.5,17.,13.),
        (-1.64,17.,19.),(.0,15.,24.5),(2.,12.1,29.),(3.,7.,30.),(3.87,5.,28.71)]
    o.Marmalade.tube(pts,[2.24,2.6,3.07,3.12,3.1,3.24,3.18,3.11,2.37,.091],fur,18,7,
      paint=lambda p,t,k:pigment(pigment(fur,brown,step(.122,.463,cos(TAU*(k*5.37+.17)+.421*sin(t*2.)))),white,step(.749,.789,k+.012*sin(3*t))))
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
