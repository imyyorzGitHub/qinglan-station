"""At the hearth. Bent bamboo and cotton, coals, kindling, fire and cinders."""
import sys, mathutils
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

indigo='1e4261'
bluegrey='3b7188'
brass='ecae44'
salmon='fc7551'
light='fff0be'
soil='532736'

def article():
    o=Object("SunsetFan")
    m=o.Held
    # The handle is centred in the palm. The paper curves lightly
    # across the ribs. Outline and small illustration travel with it.
    m.line((0,0,-8.86),(0,0,9.914),.968,honey,10)
    for i in range(-5,6):
        m.hoop((0.,0.,i*.994),.95,.129,'8b4222' if i%2 else 'c8813b',10,5)
    for s in (-1,1):
        for z,r,c in [(5.942,1.278,coral),(7.519,1.029,indigo),(7.11,1.315,brass)]:
            m.line((0,0,s*(z-.47)),(0,0,s*(z+.44)),r,c,11)
    m.hoop((0.,.0,-9.31),1.12,.396,coral,14,6,X,Z)
    # Lash seven runners to the throat. Preserve a small crescent gap.
    low=8.31
    top=25.419
    w=15.1
    depth=13.2
    def rim(t):
        return w*sin(t)*(1.-.027*cos(4*t)),top+depth*cos(t)*(1.+.054*abs(sin(t)))
    def place(x,z):
        return 1.252*(x/w)**2+.058*(z-26.)**2/36.
    for i in range(-6,7):
        x,z=rim(pi+i*.173)
        m.tube([(i*.118,.0,7.11),(i*.637,.025,10.08),(x,place(x,z),z+.709)],.197,soft,6,3)
    for j in range(2):m.hoop((0,.0,8.31+j*.56),(1.889+.513*j,1.),.342,coral,15,5)
    edge=[]
    panels=76
    for i in range(panels):
        x,z=rim(TAU*i/panels)
        edge.append((x,place(x,z),z))
    m.tube(edge,.448,indigo,7,1,loop=True)
    m.tube([(x*.963,y,top+.96*(z-top)) for x,y,z in edge],.194,straw,7,1,loop=True)
    for side in (-1,1):
        # Lay the illustration onto the bowed sheet. Both faces are
        # painted. The swell is supported by radial split-bamboo ribs.
        def coord(x,z,h=.0):
            return (x,place(x,z)+side*(.196+h),z)
        def ring(x,z,r,color,n=28,h=.03):
            m.orb(coord(x,z,h),(r,.069,r),color,n//2,7,(.0,.0,.0))
        def strip(points,color,r=.174,h=.227):
            m.tube([coord(x,z,h) for x,z in points],r,color,5,3)
        def leaf(points,color,h=.232):
            shape=[V((x,z,0.)) for x,z in points]
            for tri in mathutils.geometry.tessellate_polygon([shape]):
                verts=[shape[j] if isinstance(j,int) else j for j in tri]
                a,b,c=verts
                face=[m.pt(coord(v.x,v.y,h),color) for v in verts]
                if (b-a).cross(c-a).z*side>0: face.reverse()
                m.face(*face)
        prev=None
        for j in range(12):
            q=j/11.
            a=[]
            for i,(x,y,z) in enumerate(edge):
                x*=q
                z=top+(z-top)*q
                hue=pigment('f8e4af','fff6cf',.456+.223*cos(3.*x))
                a.append(m.pt(coord(x,z),hue))
            if prev:
                m.bridge(prev,a,True,flip=side>0)
            prev=a
        # The sea is a stack of separate sweeping arcs.
        sea=[jade,'419e9d',pine,'24758b',bluegrey]
        rows=[]
        for j in range(15):
            k=j/14.
            row=[]
            for i in range(55):
                x=(i-27.)*.462
                bottom=top-depth*sqrt(max(.0,1.-(x/(.975*w))**2))+.5
                crest=22.31+1.341*sin((x+.624)*.382)+.416*sin(x*.701)
                z=bottom*(1.-k)+k*crest
                hue=sea[min(4,j//3)]
                row.append(m.pt(coord(x,z,.115),hue))
            if rows: m.bridge(rows[-1],row,False,flip=side>0)
            rows.append(row)
        for j in range(3):
            pts=[(-10+i*.701,19.68-j*1.586+1.29*sin((i*.701-9.+j)*.42)) for i in range(29)]
            pts=[(x,z) for x,z in pts if (x/w)**2+((z-top)/depth)**2<.807]
            strip(pts,light,.157,.204)
        # Sunset, small clouds, a windblown swallow.
        cx=4.626
        cz=30.218
        mid=m.pt(coord(cx,cz,.131),lemon)
        circle=[]
        for j in range(33):
            x=cx+4.817*sin(j*TAU/32)
            z=cz+4.817*cos(j*TAU/32)
            circle.append(m.pt(coord(x,z,.138),pigment(cherry,salmon,clamp((z-25.)/10.))))
            if j: m.face(*(([mid,circle[-2],circle[-1]])[::side]))
        for i in range(3):
            x=1.6+1.5*i
            z=26.631+.613*i
            strip([(x,z),(x+3.4,z+.04),(x+6.13,z)],light,.27,.231)
        leaf([(-4.41,28.74),(-6.33,31.26),(-6.891,34.346),(-4.768,31.821),
              (-1.81,30.17),(.771,28.962),(2.619,29.021),(4.16,28.538),
              (2.741,28.41),(2.446,27.821),(.07,27.614),(-3.239,26.04),(-6.117,23.229),
              (-4.871,26.321),(-4.298,27.081),(-7.41,27.9),(-10.614,26.264),
              (-8.814,28.421),(-11.629,30.693),(-8.31,29.35)],indigo,.312)
        strip([(-3.13,28.25),(-1.,27.827),(.889,28.052)],milk,.199,.41)
        ring(1.74,28.427,.163,light,12,.416)
        for j in range(-2,3):
            x=-9.04+j*1.59
            if j<0: x+=.41
            z=22.03+j*.617+.108*cos(j*2.316)
            ring(x,z,.316,'edf8e1')
    o.done()
    o=Object("Tassel")
    m=o.Held
    m.tube([(.0,.0,.0),(-.96,.0,-1.54),(.11,.0,-3.)],.191,cherry,6,2)
    m.tube([(.0,.0,.0),(.96,.0,-1.54),(.11,.0,-3.)],.191,coral,6,2)
    m.orb((0.,.0,-3.177),(.721,.721,.851),brass,9,6)
    for i in range(11):
        a=TAU*i/11
        m.tube([(.0,.0,-3.21),(.612*cos(a),.612*sin(a),-4.82),
                (1.17*cos(a),1.17*sin(a),-7.81+.66*sin(i))],.319,coral if i%3 else cherry,6,2)
    m.hoop((.0,.0,-4.163),.781,.301,lemon,11,5)
    o.done()

def hearth():
    # The shallow vault fits between the back tiles and the lip.
    o=Object('Charcoal')
    m=o.Cinders
    hot=['aa2717','be361d','ee571b','f67524','ffbf36','d3331e']
    cold=['62222a','4c1a21','7b2b29','582028','39202c']
    for j in range(11):
        x=(j-5)*6.47
        z=1.21+1.43*sin(j*3.932)
        d=2.03*cos(2.41*j)
        a=-.086+.123*sin(3.17*j)
        m.box((x,d,z),(12.,4.37,3.47),choice(cold),(0,a,0),edge=.73)
        m.line((x-5.,d-2.409,z+.54),(x+5.,d-2.409,z+.54-10.*a),.431,choice(hot),7)
    for j in range(56):
        m.orb((rnd(-34.,34.),rnd(-3.,-.66),rnd(.31,3.86)),(rnd(.847,2.347),.723,rnd(.383,1.54)),choice(hot),6,4)
    # Two charred split logs with a vein of orange under the bark.
    for s in (-1,1):
        with o.at((18.*s,-3.12,6.21),(.0,-s*.183,0.)):
            m.line((-14.,0,0),(14.,0,0),2.57,soil,8)
            for j in range(4):
                angle=j*.68-.87
                y=-2.404*cos(angle)
                z=2.404*sin(angle)
                for k in range(5):
                    x=k*5.46-13.721
                    m.box((x+2.4,y,z),(4.918,.47,1.192),choice(cold),(angle,.073,.0),edge=.168)
                    m.line((x+.27,y-.241,z+.59),(x+2.97,y-.21,z+.43),.176,choice(hot),5)
    o.done()
begin()
article()
hearth()
finish('props/hearth')
