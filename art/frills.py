"""Little sweet dough cut-outs from the offcuts at Lin's bakery.
The brass cutters, lightly puffed bases and fruit inlays share the
same centimetre scale. The middle of a raw base sits at z=0.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from boulangerie import BAKE,FRUIT,CREAM,TRAY,CARAMEL

cream='fff0bf'
white='fff9cf'
pink='f55258'
pale='ffad94'
wine='a82646'
blue='174074'
night='182444'
pool='23a8b4'
foam='69e3d4'
shell='fa932c'
gold='ffce4e'
copper='c16330'
brass='ffb94f'
dusk='7e402d'
oven='d77b2e'
leaf='3b9b45'

def loop(points,n=3):
    return curve([points[-1]]+points+points[:2],n)[n:-n-1]

def relief(m,path,depths):
    # Identical outline at each slice. Bake a shadow into the underside
    # of the rolled rim. All paths run anticlockwise in the XY plane.
    if sum(x*b-y*a for (x,y),(a,b) in zip(path,path[1:]+path[:1]))<0:
        path=path[::-1]
    low=[]
    for z,r,c in depths:
        high=[m.pt((x*r,y*r,z),c) for x,y in path]
        if not low:m.close(high,True)
        else:m.bridge(low,high)
        low=high
    m.close(low)

def edge(i,t):
    ripple=.014*sin(t*6.+i)+.015*sin(17.*t-.2)
    if i==1:
        r=2.589+.057*sin(t*5.)+.19*cos(t*4.)+ripple
        return r*cos(t),r*sin(t)*.94
    if i==2:
        r=2.476+.296*sin(t*5.)-.044*cos(10.*t)+ripple
        return r*cos(t),r*sin(t)
    if i==3:
        r=2.57+.203*cos(2.*t)+.171*sin(3.*t)+.174*cos(4.*t)+ripple
        return r*cos(t),r*sin(t)*1.03
    r=2.493+.243*cos(2.*t-.312)+ripple
    return r*cos(t)*1.147,r*sin(t)*1.016

def bean(m,p,r,c,angle=.0,n=11):
    m.orb(p,r,c,n,6,(.0,.0,angle),.92,
        grad=lambda v,t,a:shade(c,.81+.232*step(-.68,.699,a)))

def icing(m,outline,bottom,thick,c,n=3):
    path=loop(outline,n)
    relief(m,path,[(bottom,.947,shade(c,.57)),
        (bottom+thick*.369,1.,shade(c,.82)),(bottom+thick*.766,1.,c),
        (bottom+thick*.962,.95,pigment(c,white,.11)),(bottom+thick,.831,c)])

def paw(o):
    m=o.Furnish.paint(FRUIT)
    for s in [-1.,1.]:
        for x,y,angle in [(.616,1.249,.151),(1.641,.466,.456)]:
            p=(s*x,y,.781)
            bean(m,p,(.523,.716,.406),wine,-angle*s)
            bean(m,(s*x,y,.862),(.481,.67,.419),pink,-angle*s)
            bean(m,(s*x-.103,y+.284,1.252),(.116,.183,.047),'ffceb0',-.53*s,7)
    outline=[(0,-1.437),(-.927,-1.793),(-1.51,-1.552),(-1.539,-.894),
             (-.89,-.338),(-.499,.271),(0,.442),(.499,.271),(.89,-.338),
             (1.539,-.894),(1.51,-1.552),(.927,-1.793)]
    icing(m,outline,.584,.536,wine)
    icing(m,[(x*.936,y*.939) for x,y in outline],.787,.463,pink)
    bean(m,(-.361,-.191,1.251),(.132,.326,.039),pale,-.712)
    bean(m,(-.667,-.505,1.252),.079,cream)

def bloom(o):
    m=o.Furnish.paint(FRUIT)
    for s in [-1.,1.]:
        with o.at((1.296*s,-1.32,.75),s*.583):
            bean(m,(0,0,0),(.468,1.119,.246),leaf)
            m.tube([(0,-.846,.111),(0,.0,.246),(0,.997,.077)],
                   [.038,.077,.016],'c1cc45',5,2)
    for i in range(5):
        with o.at(angle=TAU*i/5.):
            m.tube([(0,.097,.873),(.111,.878,.904),(.03,1.77,.977),(.0,2.313,.994)],
                [.14,.87,.973,.113],pink,9,2,axis=X,ratio=.317,
                paint=lambda p,a,t:pigment(wine,'ff9791',.109+.901*t))
            for s in [-1.,1.]:
                with o.at((s*.357,1.479,1.114),-.164*s):
                    bean(m,(0,0,0),(.561,.934,.221),'ffb7a0',.0,10)
                    m.tube([(-s*.29,-.739,.146),(-s*.16,-.281,.251),(.0,.344,.163)],
                           [.087,.084,.019],'f57d7b',5,2)
            p=V((0,.93,1.437))
            m.tube([(0,.23,1.28),p],.043,gold,5)
            bean(m,p,.151,gold,n=6)
    bean(m,(0,0,1.293),(.751,.751,.347),'eb611e')
    for j in range(6):
        ang=TAU*j/6.
        bean(m,(.411*cos(ang),.411*sin(ang),1.573),.196,gold,n=7)
    bean(m,(0,0,1.614),(.269,.269,.217),'fff095',n=7)

def swallow(o):
    m=o.Furnish.paint(FRUIT)
    # Raised sickle wings and long, forked tail. The forehead, white
    # breast and russet throat are separate little strips of fruit.
    for s in [-1.,1.]:
        with o.at((0,.06,.0)):
            outline=[(.19,.481),(.723,1.077),(1.57,1.273),(2.287,1.112),
                (2.682,.843),(1.69,.537),(1.16,.158),(.722,-.433),(.286,-.641)]
            icing(m,[(s*x,y) for x,y in outline],.632,.431,blue)
            for j in range(3):
                m.tube([(.711*s,-.376+j*.365,1.022),(1.336*s,.448+j*.2,1.067),(s*(1.822+j*.27),.886+j*.051,1.058)],
                    [.038,.091,.017],'33749b',5,3)
    tail=[(0,-.66),(.332,-.61),(.731,-1.132),(1.381,-1.823),
        (1.239,-2.),(.562,-1.722),(.0,-1.432),(-.562,-1.722),(-1.239,-2.),
        (-1.381,-1.823),(-.731,-1.132),(-.332,-.61)]
    icing(m,tail,.573,.436,night)
    bean(m,(0,.0,1.01),(.737,1.176,.432),night)
    m.paint(CREAM)
    bean(m,(0,-.354,1.247),(.553,.665,.237),white)
    m.paint(FRUIT)
    bean(m,(-.092,.817,1.211),(.783,.731,.406),night)
    bean(m,(-.163,.496,1.542),(.577,.328,.184),'c83a20')
    bean(m,(-.453,1.248,1.451),(.388,.207,.117),'ef6330',.261)
    m.tube([(-.49,1.184,1.432),(-.85,1.206,1.539),(-1.317,1.369,1.489)],
        [.219,.221,.037],gold,6,2,axis=Y)
    for s in [-1.,1.]:
        bean(m,(s*.366-.117,.974,1.557),.134,'0f1524',n=7)
        bean(m,(s*.366-.149,1.021,1.654),.071,white,n=6)

def whale(o):
    m=o.Furnish.paint(FRUIT)
    tail=[(1.016,-.751),(1.541,-.447),(1.851,.243),(1.327,.497),(1.187,.997),
        (1.789,.963),(2.072,.647),(2.431,.816),(2.844,.719),
        (2.77,.342),(2.282,.043),(2.177,-.634),(1.656,-.989),(.562,-1.269)]
    icing(m,tail,.529,.588,pool)
    bean(m,(-.427,-.483,.918),(2.066,1.343,.619),'106187',.082)
    bean(m,(-.487,-.341,1.135),(2.004,1.23,.557),pool,.128,16)
    bean(m,(-.549,-1.031,1.221),(1.577,.598,.32),white,.0,14)
    m.tube([(-1.97,-.914,1.435),(-1.643,-1.04,1.496),(-1.228,-1.03,1.563),(-.993,-.858,1.587)],
        [.067,.053,.063,.019],night,5,3,axis=Y)
    bean(m,(-1.341,-.229,1.613),(.208,.224,.134),night)
    bean(m,(-1.416,-.167,1.708),.087,white,n=7)
    bean(m,(-.971,-.5,1.666),(.217,.131,.044),'ff877f',.067)
    bean(m,(.66,-.667,1.551),(.672,.29,.201),'125585',-.521)
    bean(m,(.646,-.626,1.627),(.559,.23,.161),'3eb6c8',-.521)
    for s in [-1.,1.]:
        m.tube([(-.491,.732,1.102),(-.503+.111*s,1.101,1.1),(-.516+.413*s,1.524,1.091),(-.452+.752*s,1.537,.912)],
             [.073,.107,.123,.115],foam,6,2,axis=Z)
        bean(m,(-.457+.776*s,1.55,.989),(.204,.279,.133),foam,.631*s)
    bean(m,(-.443,1.921,.906),(.222,.35,.274),'3bc7d1')
    bean(m,(-.511,2.066,1.111),.082,white,n=6)

def sweet(i,fn):
    path=[edge(i,TAU*j/52) for j in range(52)]
    o=Object("Floret"+str(i))
    m=o.Furnish.paint(BAKE)
    relief(m,path,[(-.844,.662,'862e13'),(-.611,.896,'aa411b'),(-.189,1.,'ea8337'),
        (.167,1.,'ffba5d'),(.46,.941,'ffd292'),(.621,.797,'ffe7a3')])
    m.paint(CREAM)
    relief(m,path,[(.331,.903,'dc7834'),(.53,.937,'ffe395'),(.742,.906,cream),(.786,.846,cream)])
    fn(o)
    o.done()
    o=Object("Die"+str(i))
    m=o.Frame
    for index,(z,r,t,c) in enumerate([(-.75,1.208,.183,dusk),(-.64,1.127,.109,copper),(.33,1.16,.139,brass)]):
        m.tube([(x*r,y*r,z) for x,y in path],t,c,6,axis=Z,loop=True)
    base=[]
    for z,r,c in [(-.88,1.21,dusk),(.13,1.18,copper),(.33,1.16,'ffdb92'),(.29,1.129,brass),(-.789,1.11,'bc4b21')]:
        high=[m.pt((x*r,y*r,z),shade(c,.873+.18*cos(x*6.+y*.7)+.111*sin(y*1.8))) for x,y in path]
        if base:m.bridge(base,high)
        base=high
    o.done()

def share():
    # A motif laid in the middle really breaks in two with the pastry.
    # The x plane is the same as the halves in veranda.py.
    import bmesh
    for i in range(1,5):
        key="Floret"+str(i)
        src=bpy.data.objects[key+"_Furnish"]
        for sign in [-1.,1.]:
            mesh=src.data.copy()
            name=key+("A" if sign<0. else "B")+"_Furnish"
            dst=bpy.data.objects.new(name,mesh)
            bpy.context.collection.objects.link(dst)
            b=bmesh.new()
            b.from_mesh(mesh)
            plane=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],
                dist=.000002,plane_co=(.00042,0,0),plane_no=(sign,0,0),clear_inner=True)
            edges=[e for e in plane['geom_cut'] if isinstance(e,bmesh.types.BMEdge) and e.is_boundary]
            for f in bmesh.ops.holes_fill(b,edges=edges,sides=0)['faces']:f.smooth=False
            b.to_mesh(mesh)
            b.free()
            mesh.update()

def rack():
    o=Object("Sweetcase")
    m=o.Frame
    # A length of blue and white enamel. Six rivets hold bent-wire handles.
    m.box((0,0,.31),(37.11,9.39,1.27),'105165',edge=.391)
    m.box((0,0,.716),(36.97,9.23,.521),'d3edc4',edge=.23)
    for side in [-1,1]:
        m.box((.0,4.12*side,.979),(36.68,.394,.11),'216f76',edge=.045)
        m.box((.0,3.732*side,.981),(36.64,.108,.076),shell,edge=.028)
        m.tube([(18.42*side,-2.63,.412),(19.7*side,-2.73,1.),
                (19.85*side,.0,1.119),(19.7*side,2.73,1.),(18.42*side,2.63,.412)],
            .207,copper,7,4,axis=Z)
        for y in [-2.63,2.63]:
            m.orb((18.47*side,y,.497),.402,brass,8,4)
    for j in range(4):
        x=(j-1.5)*8.83
        m.orb((x,0,1.036),(3.61,3.61,.133),'196d75',24,4,tilt=.38)
        m.orb((x,0,1.117),(3.42,3.42,.123),'154457',24,4,tilt=.48)
        for s in [-1.,1.]:
            for y in [-2.92,2.92]:
                m.orb((x+s*3.14,y,1.),(.294,.294,.087),'39968e',8,4,power=.614)
    o.done()

if __name__=='__main__':
    begin()
    for i,fn in enumerate([paw,bloom,swallow,whale],1):sweet(i,fn)
    rack()
    share()
    finish('props/frills')
