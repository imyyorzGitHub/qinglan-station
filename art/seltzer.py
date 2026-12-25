"""The harbour's soda wagon. Brass sleeves, blown-glass measures, a
parasol-topped wooden trolley and the bottling head under its counter.
Work in centimetres, guests and handles towards -Y. The workshop keeps
sliding, spinning and fluid parts separate for the engine.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from citron import peel, wheel

night='143743'
blueblack='16343b'
lagoon='0c6265'
peacock='158684'
sky='44c2b6'
surf='a1ded2'
salt='fffae2'
sand='f9ca6c'
pith='ffe6a0'
brass='c17830'
glint='ffcb60'
rim='fff0a7'
red='d64238'
plate='fff1cc'
ruby='8a2e25'
russet='a84827'
ice='bce5df'
fig='532836'
seeds='305947'
donut='67391f'
oak2='aa532c'
ash='784730'
tints=['fab62e','61be86','f68a36','e85947']
deep=['974728','206750','8a431c','982820']
jade2='0e514e'
gold='fcb846'

def stud(m,p,r=.83,c=glint):
    m.orb(p,(r,.51*r,r),c,7,4)

def bead(m,x,y,z,r,c,n=26):
    m.line((x,y+.181,z),(x,y,z),r,c,n)

def enamel(m,x,y,z,w,h,c,edge,r=.56):
    m.box((x,y+1.34,z),(w+1.71,1.98,h+1.73),edge,edge=.929)
    m.box((x,y+.17,z),(w,1.32,h),c,edge=.598)
    for d in (-1,1):
        stud(m,(x+d*(w*.5-1.887),y-.47,z),r,edge)
def rail(m,p,q,d=2.,tone=brass):
    m.line(p,q,d,tone,9)
def hub(o,x,y,z,r,s):
    # Wheel planes parallel to the kerb. Rim stripe, enamel, copper ferrules.
    m=o.Frame
    m.hoop((x,y,z),r,2.663,night,40,8,X,Z)
    m.hoop((x,y,z),r-2.77,1.938,cedar,36,7,X,Z)
    m.hoop((x,y+s*1.641,z),r-2.408,.432,glint,36,5,X,Z)
    c=V((x,y,z))
    for i in range(12):
        a=i*TAU/12.
        u=X*cos(a)+Z*sin(a)
        timber(m,c+u*3.,c+u*(r-3.62),1.416,2.286,lagoon)
        rail(m,c+u*(r-6.82),c+u*(r-3.82),1.318,brass)
        m.line((c+u*3.)+Y*.821*s,c+u*(r-7.)+Y*.821*s,.296,sky,5)
    m.line(c+Y*(-8*s),c+Y*3.*s,6.,night,12)
    m.line(c+Y*(3.*s),c+Y*3.8*s,4.39,brass,16)
    m.line(c+Y*2.1*s,c+Y*4.2*s,2.571,glint,6)

def cabinet(o):
    m=o.Frame
    m.box((0,0,47),(218,86,61),night,edge=3.47)
    for s in [-1,1]:
        m.box((s*107.319,0,47),(7,89,63),peacock,edge=2.842)
        for j in range(6):
            m.box((s*111.,-34.38+13.786*j,46.7),(1.3,13.557,55.4),[peacock,'258983',peacock,lagoon,peacock,lagoon][j])
        for y in [-40.52,40.52]:
            m.box((s*111.643,y,46.8),(2.2,3.19,60.),brass,edge=.94)
            for z in [21,44,69]:m.orb((s*112.834,y,z),.92,glint,6,3)
        for z in [18.5,71.4,76.83]:
            m.box((s*111.52,.0,z),(2.89,83.64,2.841),glint if z<75 else brass,edge=.776)
        m.box((.0,s*44.,46.3),(217.637,3.011,58.7),peacock,edge=1.19)
        for j in range(17):
            x=-99.6+12.45*j
            m.box((x,s*45.11,46.),(12.19,2.714,54.31),choice([peacock,'208884','2b9289']),edge=.951)
        for z,h,c in [(18.9,5.,night),(22.17,2.3,glint),(73.84,5.3,lagoon),(77.,1.83,glint)]:
            m.box((0,s*46.,z),(224.,4.,h),c,edge=.882)
        for x in [-104,104,-25,25]:
            m.box((x,s*46.,47.91),(4.1,4.,52.),lagoon,edge=1.334)
            for z in [28.,47.,66.]:stud(m,(x,s*48.,z),1.036)
        hub(o,-58.2,50.84*s,32.,27.4,s)
        hub(o,66.1,50.84*s,32.,27.4,s)
        m.hoop((2,49.*s,46.),17.69,1.,gold,30,6,X,Z)
        with o.at((2.,s*50.1,46.),pi if s==1 else .0):
            wheel(o,(0,0,0),lemon,2.16,.43)
    # Cast aluminium sink under a thick honey-coloured counter.
    m.box((0.,-.73,80.16),(244.,111.72,6.57),ash,edge=2.228)
    m.box((0.,-.81,83.23),(245.22,112.34,3.84),soft,edge=1.818)
    m.box((0.,-56.586,81.873),(239.69,1.777,1.926),glint,edge=.791)
    for k in range(7):
        slat(m,(.0,-46.8+k*15.47,84.71),(241.,15.38,1.17),choice(['ce7f44','cd7b40','da884a','cc8043']),marks=2,h=.076)
    for x in [-113.4,113.4]:
        for y in [-35.94,38.46]:
            m.line((x,y,84.),(x,y,228.),2.086,lagoon,10)
            m.line((x,y,85.),(x,y,96.21),3.379,brass,11)
            for z in [88.41,96.03,181.,215.61,225.886]:
                m.hoop((x,y,z),2.777,.683,glint,12,5)
            m.tube([(x,y,197.),(x,y,211.),(x-x*.042,y,215.),(x-x*.189,y,224.)],1.152,brass,8,3)
        for s in [-1,1]:
            m.tube([(x*.967,s*29.,55.),(x*1.18,s*29.,61.),
                    (x*1.268,s*29.,80.),(x*1.325,s*29.,86.)],1.496,brass,8,2)
        m.line((x*1.322,-30.,85.),(x*1.322,30.,85.),2.45,donut,10)
        m.line((x*1.322,-22.,85.),(x*1.322,22.,85.),2.58,oak2,10)
    for i in range(4):
        x=-99+i*66
        for s in (-1,1):
            m.box((x,s*39.,12.42),(5.2,5.7,24.2),ash)
            # Adjustable wooden feet penetrate the sand on the sloping beach.
            m.box((x,s*39.,-6.37),(7.11,6.34,19.1),donut,edge=.47)
    # Three chocks, pins and a step at child height.
    for x in [-91.,97.]:
        o.Frame.box((x,-50.3,6.),(13.8,12.78,10.46),ash,(.0,.203*(1 if x>0 else -1),.0),edge=.467)
    o.Frame.box((3.45,-62.,10.14),(55.8,29.77,6.7),cedar,edge=1.443)
    for x in [-15.,20.]:
        o.Frame.box((x,-65.,5.),(7.12,6.47,14.6),umber,edge=.622)

def bonnet(o):
    # The striped top is assembled from strips of dyed cotton. A piping cord
    # seals the hems. Two ridges follow the hubs of the big parasol stays.
    m=o.Frame
    n=15
    for k in range(n):
        pitch=289./n
        x=-144.5+k*pitch
        top=choice(['ffeec5','fff2cc','fff1bf']) if k%2 else choice([red,'d94735','ee533b'])
        skirt=milk if k%2 else 'bc3126'
        path=[]
        for j in range(21):
            u=j/20.
            y=-82.+u*163.
            z=226.5+27.*(1.-abs(u-.5)**1.77*3.411)
            path.append([(x+pitch*t,y,z+.98*sin(t*pi)) for t in [0.,.5,1.]])
        m.cloth(path,top,reverse=True)
        for j in [0,-1]:
            edge=path[j]
            y=edge[0][1]
            alta=edge[0][2]
            hems=[]
            for t in [.0,.26,.88,1.]:
                row=[]
                for i in range(10):
                    f=i/9.
                    al=(13.5+6.1*pow(sin(f*pi),.551))*t
                    row.append((x+pitch*f,y*(1.-.048*t)+1.271*sin(2*pi*f)*t,alta-al))
                hems.append(row)
            m.cloth(hems,skirt,reverse=True)
            m.tube(hems[3],.568,'fff2c8' if not k%2 else glint,5)
        if k%7==0:
            m.tube([row[-1 if k==14 else 0] for row in path],1.19,plate,7)
    for side in [-1.,1.]:
        x=144.*side
        lines=[(x,p[0][1],p[0][2]) for p in path]
        m.cloth([[(x,p[1],225.) for p in lines],lines],sand,reverse=True)
        m.line((-144.,side*80.,226.),(144.,side*80.,226.),1.48,brass,9)
        m.box((side*105.,0.,224.),(6.31,158.,6.34),ash,edge=1.572)
        m.box((side*141.,0.,224.),(6.31,166.,6.34),lagoon,edge=1.572)
    for y in [-59.,56.]:
        m.box((.0,y,219.3),(271.,6.93,7.),cedar,edge=1.16)
    # The double-sided painted board hangs freely from old ship cable.
    for x in (-52.,52.):
        m.hoop((x,-78.3,218.),5.71,.972,brass,12,6,Y,Z)
        m.hoop((x,-80.3,209.),5.97,1.072,glint,12,6,X,Z)
        m.hoop((x,-80.3,200.),5.97,.73,brass,12,6,Y,Z)
    p=Object("FizzSign")
    m=p.Frame
    m.box((.0,0.,0.),(168.,4.124,31.91),brass,edge=1.83)
    m.box((.0,-.57,.0),(166.,4.81,29.81),night,edge=2.11)
    m.box((.0,-2.,.0),(163.816,2.74,26.881),lagoon,edge=1.231)
    for side in [-1.,1.]:
        for z in [-9.,9.]:stud(m,(side*78.,-3.53,z),.823)
        x=side*62.48
        if side<0.:
            wheel(p,(x,-4.06,-1.57),lemon,1.417,-.095)
            for j in range(3):
                twig(m,(x,-6.,6.7),(x+sin(j*2.)*8.,-6.11,16.31-j*1.3),2.16,moss)
        else:
            for j,q in enumerate([(-5.27,-6.87,5.924),(-4.121,5.11,3.37),(6.671,4.431,5.67),(4.81,-6.17,2.71)]):
                m.hoop((x+q[0],-4.88,q[1]),q[2],.893,'ffe58d',16,5,X,Z)
                stud(m,(x+q[0]-q[2]*.661,-5.76,q[1]+q[2]*.72),1.052,milk)
    p.done()

def rack(o):
    m=o.Frame
    # Fresh whole lemons on the street side. The aluminium returnable
    # bottles ride in a felt-lined crate by the water.
    for s in [-1.,1.]:
        with o.at((s*99.,-18.,85.28),.0,1.):
            m.box((.0,.0,1.1),(24.32,60.,2.),ash)
            for t in [-1.,1.]:
                m.box((0.,29.*t,7.),(25.,2.1,14.),wood,edge=.64)
                for k in [.0,1.]:
                    m.box((t*11.79,.0,4.36+k*6.75),(1.8,60.,5.94),cedar,edge=.511)
                for u in [-1.,1.]:
                    m.box((t*10.,u*27.,8.6),(2.8,3.1,16.),oak2)
            for i in [0,1,2,3,4,5,6,7]:
                x=(i%2-.5)*10.+rnd(-1.,1.)
                y=(i//2-1.5)*13.81
                if s<0.:
                    peel(o,(x,y,10.1),(1.11 if i%3==0 else .88),(rnd(-.4,.72),rnd(-1.67,1.16),rnd(-1.93,1.2)),False,True)
                    if i%2==0:peel(o,(x+5.,y+4.,17.31),1.03,(.631,rnd(-1.4,1.1),.18),False,True)
                else:
                    tone=[lagoon,sky,'246075'][i%3]
                    with o.at((x,y,2.09),.11,.878+rnd(-.08,.11)):
                        m.rings([(0,5.11,5.11),(1.,5.44,5.44),(18.,5.17,5.17),
                            (21.6,2.42,2.42),(29.8,2.,2.)],tone,11)
                        m.rings([(13.7,5.419,5.419),(17.68,5.371,5.371)],pith,11)
                        m.rings([(29.,2.621,2.621),(30.8,2.621,2.621)],red if i%2 else glint,10)
                        m.line((-2.1,-4.81,8.),(-2.1,-4.78,16.77),.27,milk,5)
    # A basket and coloured bottled syrups behind the apparatus.
    for x in [-61.,.0,61.]:
        with o.at((x,42.,85.4)):
            m.box((0,0,1.),(59.,21.,2.),honey,edge=.61)
            for j in range(5):
                with o.at((j*10.-20.,0,1.),.0,rnd(.88,1.17)):
                    c=choice(['af442c','e5862c','3a7981','216657','168a85'])
                    m.rings([(0,4.,4.),(19.,4.64,4.64),(23.,2.,2.),(29.,1.81,1.81)],c,10)
                    m.rings([(11.,4.64,4.64),(15.,4.64,4.64)],cream,10)
                    m.line((0,0,28.4),(0,0,31.1),2.29,glint,8)
            for s in [-1.,1.]:
                m.box((0,s*9.,6.),(59.,2.41,10.42),cedar,edge=1.)
                m.box((s*28.,0.,7.),(2.4,18.,13.),honey,edge=.76)

def cart():
    o=Object('Spritz')
    # The beach falls away under the rear axle. A level landing of old
    # jetty timbers supports the cart instead of four suspended wheels.
    m=o.Frame
    for i in range(10):
        p=-58.86+i*13.14
        slat(m,(.0,p,-1.98),(260.,13.09,7.867),choice([oak2,ash,cedar,wood]),marks=3,h=.15)
        for s in [-1.,1.]:
            m.orb((s*126.,p,1.93),(.83,.83,.27),donut,6,3)
    for x in [-123.,-87.,-43.,.0,43.,87.,123.]:
        m.box((x,.0,-9.92),(8.376,125.43,10.78),ash,edge=.41)
        for y in [-55.,51.]:
            m.box((x,y,-19.41),(8.,9.,27.61),donut,edge=.661)
    for x in [-129.,129.]:
        m.box((x,3.47,-9.3),(3.,121.28,12.),oak,edge=.725)
    m.box((0.,63.4,-13.8),(256.34,5.28,20.8),ash,edge=.761)
    cabinet(o)
    bonnet(o)
    rack(o)
    o.done()

def pipe(m,a,b,w=1.16,col=brass):
    m.line(a,b,w,col,9)
    u=(V(a)-V(b)).normalized()
    for p,s in [(a,-1.),(b,1.)]:
        q=V(p)+u*s*min(2.,(V(a)-V(b)).length*.29)
        m.line(q,q+u*s*1.04,w*1.389,glint,9)
def clock(m,x,y,z,r):
    # A small brass overflow gauge reads the pressure on the manifold.
    for i,(q,t) in enumerate([(1.132,jade2),(1.042,brass),(.983,night),(.918,plate)]):
        bead(m,x,y-i*.222,z,r*q,t,29)
    for i in range(19):
        a=-2.26+4.52*i/18.
        u=V((sin(a),0.,cos(a)))
        p=V((x,y-.789,z))
        m.line(p+u*(r*.827),p+u*r*(.61 if i%3==0 else .727),.133 if i%3 else .18,red if i>14 else night,5)
    stud(m,(x,y-.821,z),.813,brass)
def shoulder(m,p,r,h):
    x,y,z=p
    for i in range(12):
        a=TAU*i/12.
        m.line((x+sin(a)*r*.81,y+cos(a)*r*.81,z),
            (x+sin(a)*r*.64,y+cos(a)*r*.64,z+h),.426,glint,5)

def machine():
    o=Object("SpritzWorks")
    m=o.Frame
    p=o.Brass
    m.box((.0,1.,88.99),(180.,46.4,6.626),night,edge=2.95)
    m.box((.0,1.,91.221),(179.,46.7,2.626),lagoon,edge=1.241)
    p.box((.0,-21.689,90.),(173.4,1.841,.917),glint,edge=.339)
    m.box((.0,11.4,125.34),(116.6,8.69,74.98),jade2,edge=4.18)
    m.box((.0,7.69,126.17),(112.2,2.941,71.99),peacock,edge=1.379)
    m.box((.0,7.33,163.78),(103.81,7.49,7.921),lagoon,edge=3.51)
    p.box((.0,3.31,164.37),(101.08,1.42,1.37),glint,edge=.55)
    for s in [-1.,1.]:
        # Two broad reservoirs deliver 100 ml scoops.
        x=s*75.
        with o.at((x,-.461,92.53)):
            m.rings([(.0,16.,16.),(2.4,16.6,16.6),(3.7,15.061,15.061),
                (10.211,14.681,14.681),(11.473,12.96,12.96)],lagoon,34,paint=lambda a,t,k:pigment(night,peacock,.15+.77*k))
            for z,r,w,c in [(1.19,16.421,.434,glint),(3.6,15.26,.571,brass),(9.84,15.108,.622,glint),(11.43,14.78,.771,brass),
                (51.36,14.787,.96,brass),(53.84,14.151,.741,glint),(57.31,10.331,.714,brass)]:
                p.hoop((0.,0.,z),r,w,c,32,6)
            m.rings([(52.,14.8,14.8),(53.611,15.01,15.01),(54.218,13.79,13.79),
                (57.101,10.3,10.3),(58.62,8.99,8.99),(59.28,6.99,6.99)],lagoon,30)
            shoulder(p,(0.,0.,55.),15.987,2.77)
            p.rings([(58.6,5.,5.),(59.215,5.13,5.13),(62.9,3.11,3.11),(63.76,4.31,4.31)],brass,16)
            m.rings([(63.41,4.11,4.11),(64.71,4.982,4.982),(66.91,3.971,3.971),(67.82,1.8,1.8)],red,12)
            for d in [-1.,1.]:
                pipe(p,(d*13.97,-5.41,10.37),(d*13.97,-5.41,52.081),.786)
                for z in [4.54,53.02]:stud(p,(d*8.1,-12.53,z),.923)
            # Porcelain signs, the reservoir labels follow the cart.
            enamel(m,.0,-24.87,-.636,33.294,9.283,plate,brass)
            for k in range(9):
                z=12.011+4.833*k
                p.line((s*7.21,-12.631,z),(s*(11.56 if k%2==0 else 9.45),-9.521 if k%2==0 else -11.321,z),.231,rim,5)
        drain=[(x+s*12.,.0,101.),(x+s*20.,.0,104.),(x+s*20.,.0,122.),
                (x+s*22.,.0,130.),(x+s*26.,.0,131.),(x+s*26.,.0,122.3)]
        p.tube(drain,1.823,brass,9,3)
        for z in [107.,119.]:p.hoop((x+s*20.,0,z),2.,.423,glint,12,5)
        clock(m,x+s*20.,-5.,122.,5.486)
        p.tube([(x,.0,144.),(x,9.,151.),(x-s*7.,12.,154.),(x-s*13.1,12.,154.),
            (x-s*23.,7.,157.),(.0,7.,157.)],2.17,brass,8,2)
    for i in range(5):
        x=-56.+28.*i
        pipe(p,(x,2.69,94.7),(x,2.69,158.1),1.3)
        for z in [97.83,137.87]:
            p.line((x,-.81,z),(x,-1.831,z),1.55,glint,8)
    for i in range(4):
        x=-42.+28.*i
        with o.at((x,-6.7,97.)):
            # A set of eight marks on the flat gauge, zero at the table.
            m.box((0.,6.77,24.31),(23.92,5.742,54.29),night,edge=2.392)
            m.box((0.,3.21,24.86),(23.4,1.713,53.68),jade2,edge=.816)
            for t in [-1.,1.]:
                pipe(p,(t*10.54,-2.,1.09),(t*10.54,-2.,46.69),.598)
            for j in range(17):
                z=3.32+2.581*j
                if j%2==0:
                    p.line((-7.541,-4.67,z),(-4.764,-7.049,z),.169,rim,5)
                    p.line((7.541,-4.67,z),(4.764,-7.049,z),.169,rim,5)
                else:
                    p.line((-7.431,-4.583,z),(-6.38,-5.712,z),.153,pith,4)
                if j<16:
                    p.line((-7.328,-4.891,z+1.283),(-6.996,-5.39,z+1.283),.103,pith,4)
            for z in [.04,45.469]:
                p.hoop((0.,0.,z),8.576,1.077,brass,25,6)
                p.hoop((0.,0.,z+.901),8.461,.483,glint,24,5)
            m.rings([(-4.77,11.,11.),(-2.279,10.,10.),(-1.89,8.1,8.1),(2.541,8.52,8.52)],peacock,26)
            m.rings([(44.717,8.36,8.36),(47.,8.74,8.74),(48.616,5.82,5.82)],peacock,26)
            enamel(m,.0,-5.413,56.121,24.82,15.11,deep[i],brass,.571)
            m.box((.0,-6.11,47.972),(23.06,2.19,1.169),tints[i],edge=.51)
            for t in [-1.,1.]:
                m.line((t*9.721,-2.,-3.),(t*10.69,-9.12,-.71),.781,glint,7)
    # Inlet pipe feeding all four adjustable nozzles.
    for i in range(4):
        x=-42.+28.*i
        p.tube([(x,-6.,95.99),(x,-12.,92.33),(x,-14.487,91.),(x,-15.6,89.)],1.687,brass,8,2)
        p.hoop((x,-15.6,89.941),2.176,.47,glint,14,5)
    # A brass dripping tray and grooved front lip.
    m.box((0,-36.83,86.26),(169.3,29.28,1.671),night,edge=.699)
    p.box((0.,-52.,86.17),(171.,1.71,1.94),brass,edge=.711)
    for i in range(56):
        x=-81.4+2.961*i
        timber(m,(x,-23.61,87.14),(x,-50.5,87.14),1.09,.926,'805c40' if i%2 else '926c4a')
    o.done()

def sliders():
    o=Object("GaugeSleeve")
    m=o.Frame
    m.hoop((0.,.0,.0),8.94,.831,glint,32,7)
    for s in [-1.,1.]:
        m.box((s*9.524,-1.,.0),(3.286,3.03,4.62),brass,edge=.937)
        stud(m,(s*9.85,-2.413,.0),.736,sand)
    m.box((.0,-8.731,.0),(17.67,3.812,8.31),brass,edge=1.612)
    m.box((.0,-9.581,.0),(16.31,3.77,7.17),night,edge=1.419)
    for s in [-1.,1.]:
        m.line((s*5.8,-11.42,-1.963),(s*5.8,-11.42,2.051),.391,glint,6)
        m.line((s*6.64,-11.42,-1.963),(s*6.64,-11.42,2.051),.391,sand,6)
    o.done()
    o=Object("MeterClip")
    m=o.Frame
    for s in [-1.,1.]:
        m.box((s*9.46,-7.515,0.),(2.16,4.71,3.98),ruby,edge=.798)
        m.box((s*9.46,-10.,0.),(1.2,.7,2.91),rim,edge=.341)
    o.done()

def stops():
    o=Object("FizzValve")
    m=o.Frame
    m.line((0,0,0),(0,-6.91,0),1.83,brass,12)
    for r,c,depth in [(4.88,night,1.16),(4.66,glint,2.39),(3.18,'512524',6.83)]:
        m.line((0.,-depth+.72,0.),(0.,-depth,0.),r,c,23)
    m.hoop((0.,-4.81,0.),7.87,1.486,red,31,8,X,Z)
    m.hoop((0.,-5.61,0.),8.231,.387,'ff8866',31,5,X,Z)
    for k in range(4):
        a=TAU*k/4.
        u=V((cos(a),.0,sin(a)))
        m.line((0.,-4.661,0.),u*7.91-Y*4.871,1.12,ruby,7)
    stud(m,(0.,-6.9,0.),2.13,glint)
    o.done()
    o=Object("DraftCap")
    for x in [-42.,-14.,14.,42.]:
        enamel(o.Frame,x,-24.87,91.767,24.42,8.97,plate,brass,.397)
    o.done()
    o=Object("NewFlavour")
    m=o.Frame
    enamel(m,.0,.0,.0,25.3,69.26,lagoon,brass,.01)
    for s in [-1.,1.]:
        for t in [-1.,1.]:stud(m,(s*10.971,-.43,31.786*t),.748)
    wheel(o,(-3.441,-1.87,11.),lemon,.98,.021)
    wheel(o,(3.57,-3.456,7.22),gold,1.,.324)
    twig(m,(-5.,-2.4,16.2),(-8.,-1.93,23.45),1.94,moss)
    twig(m,(-4.,-2.4,16.3),(4.,-1.87,21.36),2.63,'8aac48')
    o.done()

if __name__=='__main__':
    begin()
    cart()
    machine()
    sliders()
    stops()
    finish('props/seltzer')
