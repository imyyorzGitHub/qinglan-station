"""Gu's portable clockwork theatre. All cogs have the same pitch, including
the four behind the paper windmills. The buttonholes, axles and clamps are
part of the model and remain visible from the rear in the town square."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from fairs import linen,red,navy,geranium,tea,teal,yellow,white,water,foils,trim,foil,starlet

canal='1b4b4d'
forest='184438'
black='40271e'
gold='f3ae43'
shine='ffe799'
copper='bb5d30'
tan='c87940'
colors=['e85539','249d8b','4374bb','f9b622']
lights=['ffc69e','b2ffc5','bfe5ff','fff2b4']
inlay=['a42d24','12545c','294463','bf6322']
PITCH=24.4
TEETH=16

def cast(o,name,band,tone,light):
    """Spur wheel with many-sided teeth, two bevels, hollow spokes and hub."""
    m=getattr(o,name)
    inner=8.644
    profile=[(-.50,10.34),(-.365,10.34),(-.29,10.71),(-.225,12.331),
             (-.149,13.544),(.149,13.544),(.225,12.331),(.29,10.71),(.365,10.34)]
    points=[((j+a)*TAU/TEETH,r) for j in range(TEETH) for a,r in profile]
    layers=[]
    for d,amount,c in [(-1.943,-.269,light),(-1.526,.0,tone),(1.42,.0,band),(1.88,-.31,band)]:
        row=[]
        for a,r in points:
            base=tone if r<11.356 else c
            row.append(m.pt((sin(a)*(r+amount),d,cos(a)*(r+amount)),base))
        layers.append(row)
    for d,c in [(1.88,band),(-1.688,shade(band,.86)),(-1.943,light)]:
        layers.append([m.pt((sin(a)*inner,d,cos(a)*inner),c) for a,_ in points])
    for i,row in enumerate(layers): m.bridge(layers[i-1],row,True,True)
    m.hoop((.0,-2.068,.0),8.828,.357,light,42,6,X,Z)
    m.hoop((.0,-2.049,.0),9.582,.147,band,48,5,X,Z)
    m.line((.0,-2.29,.0),(.0,1.728,.0),4.051,tone,28)
    m.hoop((.0,-2.324,.0),3.925,.312,light,28,6,X,Z)
    for i in range(8):
        with o.at((.0,.0,.0),(.0,i*TAU/8.,.0)):
            m.box((.0,.0,6.524),(1.66,2.67,6.54),tone,edge=.391)
            m.box((.0,-1.431,6.476),(.46,.213,3.87),light,edge=.071)
            m.orb((.0,-2.316,9.41),(.337,.2,.337),light,8,4)
    m.line((.0,-2.32,.0),(.0,-2.621,.0),2.641,band,18)
    m.orb((.0,-2.679,.0),(1.927,.829,1.927),shine,14,7)
    m.box((.0,-3.551,.0),(.291,.18,2.551),band,rot=(0,.61,0))

def clockwork():
    for key,palette in [('Brassgear',(copper,gold,shine)),('Irongear',(navy,water,'c3fff3')),
                        ('Carmine',(cherry,coral,cream))]:
        o=Object(key)
        cast(o,'Feather',*palette)
        if key=='Carmine':
            m=o.Feather
            m.line((0,-3.,0),(0,-6.,0),4.42,lemon,16)
            starlet(m,(.0,-7.491,0.),3.5,linen)
        o.done()
    o=Object('Spindle')
    m=o.Feather
    # Four small enamel pits trace the directions that will mesh.
    m.line((0.,-.1,0.),(0.,-1.21,0.),6.079,'133d3f',28)
    for j in range(4):
        with o.at((0.,0.,0.),(.0,j*pi*.5,.0)):
            m.orb((.0,-1.328,5.091),(.387,.27,.387),shine,7,4)
    m.hoop((0.,-1.238,0.),6.07,.412,'b3934e',31,6,X,Z)
    m.line((0.,-1.17,0.),(0.,-2.69,0.),3.52,navy,16)
    m.hoop((0.,-2.71,0.),3.586,.436,honey,22,6,X,Z)
    m.line((0.,-2.46,0.),(0.,-6.,0.),1.98,lightsteel,14)
    m.orb((.0,-6.,.0),(1.98,.571,1.98),cream,10,6)
    m.box((.0,-6.607,.0),(.277,.14,2.39),honey)
    o.done()
    o=Object("Powered")
    m=o.Glow
    m.hoop((.0,.0,0.),3.347,.345,'ffdf62',24,5,X,Z)
    m.orb((.0,.0,0.),(1.22,1.,1.22),'fffcd7',9,4)
    o.done()
    o=Object("Selectring")
    m=o.Glow
    for i in range(4):
        a=TAU*i/4.
        m.tube([(11.836*sin(a+t*.11),.0,11.836*cos(a+t*.11)) for t in range(-4,5)],.487,'ffd956',5,1,axis=Y)
        starlet(m,(12.32*sin(a+pi*.25),.0,12.32*cos(a+pi*.25)),1.322,'fffeb6')
    o.done()
    o=Object("Cover")
    m=o.Frame
    m.line((.0,.0,.0),(.0,-.62,.0),10.41,'714233',28)
    m.hoop((.0,-.69,.0),9.962,.361,honey,29,5,X,Z)
    for s in (-1.,1.):
        m.box((.0,-.994,.0),(17.3,.74,2.91),wood,edge=.224,rot=(.0,s*pi*.25,.0))
        for q in (-1.,1.):
            m.orb((s*q*4.371,-1.417,q*4.371),.507,steel,8,4)
    o.done()

lightsteel='7a9c99'
def fan(j):
    o=Object('Whirl'+str(j))
    m=o.Feather
    tone=colors[j]
    paper=lights[j]
    dark=inlay[j]
    # A twisted pocket folds up toward the attachment pin. The two
    # paper faces have contrasting print, a stripe and a tiny gilt dot.
    for i in range(4):
        with o.at((.0,.0,.0),(.0,i*pi*.5,.0)):
            def contour(a,t):
                root=V((-.11,-2.52,.1))
                edge=V((-.53,-.17,12.12))
                back=V((6.863,.427,8.341))
                turn=V((.43,-2.729,.74))
                low=root.lerp(edge,t)
                high=turn.lerp(back,t)
                return low.lerp(high,a)+V((2.571*sin(pi*a)*t,-3.119*sin(pi*a)*t-.96*sin(pi*t)*a,.0))
            rows=[[contour(a/6.,t/7.) for a in range(7)] for t in range(8)]
            m.cloth(rows,lambda p,u,v:paper if u>.71 else pigment(dark,tone,.427+.78*v+.182*u),flip=False)
            m.cloth(rows,lambda p,u,v:pigment(linen,paper,.672*v),flip=True)
            foil(m,[(.0,-.321,.12),(.0,-.171,12.08),(-4.572,.213,4.333),(-1.12,-.42,.437)],paper,tone)
            m.cloth([[contour(t,a)-Y*.084 for t in (.35,.421)] for a in (.51,.73,1.)],linen,reverse=True)
            m.orb((2.733,-3.048,8.422),(.441,.242,.441),linen,8,4)
    m.orb((0.,-1.951,.0),(2.821,1.246,2.821),dark,14,6)
    m.orb((0.,-2.84,.0),(2.234,1.461,2.234),lemon,14,7)
    m.hoop((.0,-3.828,.0),1.846,.343,shine,17,5,X,Z)
    starlet(m,(.0,-4.41,0.),1.293,linen)
    m.line((0.,.0,0.),(0.,4.11,0.),1.466,oak,7)
    o.done()

def kiosk():
    o=Object("Workbench")
    m=o.Frame
    for s in (-1.,1.):
        x=65.*s
        for t in (-1.,1.):
            timber(m,(x,26.*t,-8.),(x,6.*t,84.),7.6,7.8,wood,1.23)
            m.box((x,t*21.,7.),(8.37,11.7,13.8),teal,edge=.72)
        m.box((x,0.,18.),(8.,48.,6.7),honey,edge=.791)
        m.box((x,.0,53.),(9.,35.,8.),oak,edge=.991)
    m.box((.0,.0,45.),(137.,9.34,9.34),cedar,edge=.862)
    m.box((.0,.0,63.),(162.,29.1,8.31),black,edge=1.)
    z=114.
    m.box((.0,6.64,z),(158.,14.,97.71),cedar,edge=2.59)
    for j in range(6):
        m.box((.0,-.69,z-32.5+13.*j),(133.,1.87,12.99),
            ['225253','205555','215457','215455','245858','225456'][j],edge=.19)
    for s in (-1.,1.):
        m.box((.0,-.29,z+s*43.493),(156.,9.6,8.346),wood,edge=1.61)
        for offset,color in [(-3.56,gold),(-2.08,cream),(2.46,copper)]:
            m.box((.0,-4.71,z+s*(43.49+offset)),(142.,1.1,.61),color,edge=.26)
        m.box((s*72.282,-.273,z),(12.52,9.66,95.22),wood,edge=1.169)
        m.box((s*66.228,-3.337,z),(1.841,4.63,83.62),gold,edge=.569)
        m.box((s*68.712,-4.891,z),(.59,.591,81.71),milk,edge=.239)
        for side in (-1.,1.):
            x=s*72.432
            h=z+side*42.6
            m.box((x,-5.36,h),(10.43,2.183,11.3),teal,edge=.634)
            m.orb((x,-6.728,h),(2.698,1.713,2.698),gold,12,6)
            m.hoop((x,-6.614,h),3.57,.58,lemon,18,6,X,Z)
        for j in range(9):
            m.orb((s*74.079,-5.219,z+(j-4)*7.61),.577,cream,7,4)
        with o.at((s*72.58,-5.487,z)):
            starlet(o.Feather,(0.,.0,0.),4.196,shine)
    for j in range(5):
        for k in range(3):
            x=(j-2)*PITCH
            height=z+(1-k)*PITCH
            m.hoop((x,-1.941,height),10.912,.221,'397775',29,4,X,Z)
            if j<4: m.box((x+PITCH*.5,-1.94,height),(13.22,.278,.469),'9c9955')
            if k<2: m.box((x,-1.94,height-PITCH*.5),(.47,.277,13.22),'9c9955')
    m.box((.0,1.96,163.),(165.,19.,5.841),oak,edge=1.4)
    m.box((.0,.0,166.4),(159.,13.,2.623),teal,edge=.953)
    for side in (-1.,1.):
        m.orb((side*71.,.0,168.72),(3.12,3.12,4.39),gold,10,6)
    for j in range(7):
        r=1.794 if j!=3 else 2.597
        starlet(o.Feather,((j-3)*3.43,-5.621,157.31),r,linen)
    # Brass plate on the back reads like an old transport case.
    m.box((.0,14.,115.),(146.,3.,83.),oak,edge=1.747)
    m.box((.0,16.11,115.),(58.,5.,33.),teal,edge=1.123)
    for j in range(4):
        starlet(m,((j-1.5)*11.21,19.43,114.),4.62,cream)
    o.done()


def daylight(j):
    o=Object("Peddler"+str(j))
    m=o.Frame
    tone=colors[j]
    pale=lights[j]
    shade_=inlay[j]
    for s in (-1.,1.):
        for t in (-1.,1.):
            x=73.*s
            m.box((x,31.*t,33.),(6.48,6.48,78.),wood,edge=1.24)
            m.box((x,31.*t,6.),(7.19,7.19,9.),teal,edge=.67)
        m.box((s*74.,.0,126.),(5.7,6.,135.),oak,edge=.82)
        m.box((s*74.,.0,153.),(6.84,8.41,4.26),lemon,edge=.58)
        timber(m,(s*74.,.0,187.),(s*74.,-52.,164.),4.71,6.28,teal,.62)
        timber(m,(s*74.,.0,187.),(s*74.,44.,162.),4.71,5.67,teal,.49)
        m.line((s*74.,.0,193.),(s*74.,.0,211.),1.84,oak,9)
        m.orb((s*74.,.0,212.),4.59,lemon,10,6)
        m.box((.0,-35.,57.+s*10.),(151.,7.2,3.61),honey,edge=.83)
    m.box((0.,0.,72.),(165.,87.,7.),soft,edge=1.521)
    m.box((.0,-31.4,39.),(148.,8.,54.),shade_,edge=1.476)
    m.box((.0,.0,192.),(172.,6.,5.),oak,edge=1.34)
    for i in range(9):
        x=(i-4)*19.
        cloth=o.Furnish
        color=tone if i%2==0 else linen
        cloth.cloth([[(x+u,y,h+cos(u/9.5*pi*.5)*1.067) for u in (-9.5,0.,9.5)]
                       for y,h in ((-55.,169.),(-29.,180.),(-9.,193.),(.0,197.),(19.,188.),(46.,166.))],
                       color,reverse=True)
        cloth.box((x,-54.,166.),(19.,2.,6.),color)
        cloth.orb((x,-54.,162.6),(9.47,1.772,9.41),color,12,6)
        if i%2==0: starlet(cloth,(x,-56.1,162.),3.239,cream)
    # Hinged hand-painted boards with a brush-lettered shop name in Godot.
    for s in [-1.,1.]:
        m.line((s*30.,-47.,73.),(s*30.,-49.,58.),1.675,cream,7)
        m.orb((s*30.,-51.,56.),1.849,gold,8,5)
    m.box((.0,-45.91,49.),(91.,8.,31.4),oak,edge=2.133)
    m.box((.0,-50.21,49.),(85.,2.79,26.),shade_,edge=.922)
    for s in [-1.,1.]: starlet(o.Feather,(s*36.,-52.42,49.),3.416,lemon)
    # Pole on the ridge carries the moving pinwheel.
    m.line((.0,.0,183.),(.0,.0,222.),2.38,honey,8)
    m.line((.0,.0,222.),(.0,-21.,222.),2.47,teal,8)
    m.orb((.0,.0,222.),3.8,cream,8,5)
    m=o.Furnish
    if j==0:
        for k in range(10):
            x=(k%5-2)*29.
            y=-21.+42.*(k//5)
            with o.at((x,y,75.51),.224*sin(k)):
                flavour=['dd542b','8f3933','cd7426'][k%3]
                m.rings([(.0,9.,9.),(2.,11.,11.),(17.,11.,11.),(19.,9.,9.),(24.,9.,9.)],
                        flavour,14,paint=lambda p,t,a:pigment(flavour,white,.17*abs(cos(t*3.62))**8))
                m.line((.0,.0,21.),(.0,.0,26.),10.27,linen if k%2==1 else coral,12)
                m.box((0.,-10.,9.26),(12.,3.,8.631),milk,edge=.849)
                m.orb((.0,-11.55,9.37),(2.87,1.,3.),flavour,9,5)
                m.hoop((0.,.0,23.6),10.267,.482,gold,13,5)
    elif j==1:
        for k in range(5):
            x=(k-2)*29.58
            y=17. if k%2 else -18.
            pot(o,(x,y,75.52),17.,29. if k%2==0 else 37.,[teal,cream,red,cream,teal][k])
        for k in range(5):
            x=(k-2)*29.11
            m.line((x,18.,137.),(x,18.,181.),.61,honey,6)
            m.rings([(128.,8.,8.,x,18.),(143.,13.,13.,x,18.)],cream,12)
            bouquet(o,(x,18.,141.),18.,14.,4,16)
    elif j==2:
        for k in range(5):
            x=(k-2)*29.83
            with o.at((x,-6.-13.*sin(k*2.),75.42),rnd(-.327,.327)):
                m.rings([(.0,11.,11.),(24.,13.,13.),(24.,11.,11.),(22.,11.,11.)],colors[k%4],14)
                for i in range(7):
                    with o.at((rnd(-6.,6.),rnd(-6.,6.),19.),(rnd(-.14,.14),rnd(-.27,.27),.0)):
                        m.line((.0,.0,.0),(.0,.0,39.),1.66,choice([coral,teal,navy,milk,gold]),6)
                        m.rings([(38.,1.71,1.71),(42.,.18,.18)],straw,6)
        for i in range(3):
            with o.at(((i-1)*47.,34.,109.),(-.23,.0,.0)):
                m.box((.0,.0,.0),(41.8,2.47,48.),wood,edge=.955)
                m.box((.0,-1.57,.0),(38.2,.55,43.26),[water,'7a99be','619595'][i])
                m.orb((-9.,-2.,9.),(5.41,.47,5.41),lemon,12,5)
                foil(m,[(-19.,-2.,-15.),(-8.,-2.,6.),(3.,-2.,-16.)],pine)
                foil(m,[(-7.,-2.7,-17.),(6.,-2.7,13.),(18.,-2.7,-17.)],mint)
                m.box((0.,-2.29,-15.),(38.,1.62,10.97),teal)
    else:
        for k in range(3):
            x=(k-1)*47.
            m.box((x,1.,81.),(45.,68.,12.),oak,edge=2.)
            m.box((x,1.,87.32),(41.6,63.,2.11),milk)
            for i in range(5):
                bread(o,(x+rnd(-4.5,4.5),-21.+11.8*i,91.+4.*i),rnd(.851,1.12),
                      rnd(-.137,.135),'long' if k==0 else 'round',False)
    # A front stand holds the actual pastry the neighbour bought. The
    # green cloth roof sits high enough that the stallholder can see out.
    for mesh in o.layers.values():
        for n,(x,y,z) in enumerate(mesh.v):
            if z>1.515: mesh.v[n]=(x,y,z+.472)
    m=o.Frame
    m.box((-69.,-49.,76.64),(23.,21.,5.),oak,edge=1.36)
    m.box((-68.,-40.,76.91),(14.,19.,4.),honey,edge=.61)
    m.line((-69.,-53.,78.),(-69.,-53.,111.3),2.281,gold,10)
    with o.at((-69.,-53.,108.4)):
        m.rings([(.0,4.,4.),(1.34,4.,4.),(2.57,11.,11.),(4.33,15.62,15.62),
            (6.89,16.,16.),(7.47,15.,15.),(5.37,12.11,12.11)],linen,23)
        m.hoop((.0,.0,6.83),15.98,.76,gold,27,5)
    o.done()

def staff():
    o=Object("Swizzle")
    m=o.Feather
    m.orb((.0,.0,2.),(7.46,7.08,3.96),teal,12,5)
    m.hoop((.0,.0,1.69),7.1,.787,gold,13,6)
    m.line((.0,.0,3.),(.0,.0,38.),1.13,straw,8)
    m.orb((.0,.0,36.),2.32,coral,8,5)
    m.line((.0,.0,36.),(.0,-2.87,36.),1.27,teal,7)
    o.done()
if __name__=='__main__':
    begin()
    clockwork()
    kiosk()
    for j in range(4):
        fan(j)
        daylight(j)
    staff()
    finish('props/workshop')

