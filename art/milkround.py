"""A small step-through delivery cycle. Centimetres, saddle facing -Y.
Two different sized wheels, baked hubs and tyres, freely turning pedals,
raked steering pivot, telescoping stand. The laden wicker box is secured
to the frame and stays still as the fork steers underneath it.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

patina='19534e'
pond='16867d'
seaglass='4fc2ac'
night='162f39'
metal='718787'
chrome='bfd2bd'
sand='ffdf92'
brass='d69640'
glint='fff2bd'
wicker=['a76130','c8803b','db9848','de9743','e1a657','e8b664']
leather='8f482a'
sienna='b75c32'
velvet='e3492c'
carmine='b02f25'
wheelbase=96.
rear=V((0,41,29.5))
front=V((0,-55.,25.5))
steer=V((0,-43.78,67.37))
bracket=V((0,-2.,25.9))
seat=V((0,8.3,65.7))
gear=12.6
def radial(r,t,x=0.):
    return V((x,sin(t)*r,cos(t)*r))
def washer(m,p,r,w,c,n=12):
    m.line(V(p)-X*w*.5,V(p)+X*w*.5,r,c,n)
def badge(o,p,vec,r=1.):
    p=V(p);vec=V(vec).normalized()
    u=vec.cross(Z)
    if u.length<.01:u=X
    u.normalize()
    v=vec.cross(u)
    for j in range(6):
        a=TAU*j/6
        q=p+r*.54*(sin(a)*u+cos(a)*v)
        w=p+r*.24*(sin(a)*u+cos(a)*v)
        o.Detail.line(w,q+(q-w)*.73,.212*r,milk,6)
    o.Brass.line(p,p+vec*(.267*r),r*.326,lemon,10)
def rim(key,r,n):
    o=Object(key)
    m=o.Frame
    # Ivory sidewalls, deep cocoa tread and two fine coach lines.
    m.hoop(O,r-1.876,1.876,'30302f',44,10,Y,Z)
    m.hoop(O,r-2.846,1.527,'f7e0ac',44,9,Y,Z)
    m.hoop(O,r-4.143,.994,pond,40,8,Y,Z)
    for s in (-1.,1.):
        m.hoop(X*(s*.83),r-4.121,.321,glint,42,5,Y,Z)
        m.hoop(X*(s*1.594),r-2.793,.247,tan_col,42,5,Y,Z)
        for j in range(n//2):
            a=(j+(s+1.)*.25)*TAU/(n//2)
            start=radial(1.88,a+(.709 if j%2==0 else -.709),s*2.33)
            end=radial(r-4.3,a)
            m.line(start,end,.141,'ccc8ac',4)
            m.line(start.lerp(end,.917),end,.211,metal,4)
            if j==0:
                m.orb((start+end)*.47,(.684,1.16,3.68),lemon,7,4,rot=(.26,.0,.0),power=.51)
        washer(o.Brass,(s*2.43,.0,.0),2.17,.535,brass)
    washer(m,O,1.412,4.73,patina)
    washer(o.Brass,O,.91,9.63,chrome)
    m.tube([radial(r-4.03,.137),radial(r-6.816,.137)],.276,night,5)
    o.done()
def mud(o,wheel,r,a,b):
    d=o.Frame
    shell=[wheel+radial(r+1.836,a+(b-a)*k/29.) for k in range(30)]
    d.tube(shell,2.741,pond,10,1,X,ratio=.293)
    for side in (-1.,1.):
        d.tube([q+X*side*2.594 for q in shell],.27,glint,5)
        near=wheel+V((side*4.42,.0,.0))
        for j in [1,26]:
            d.line(near,shell[j]+X*side*2.165,.34,metal,6)
        washer(o.Brass,near,.874,1.36,sand,8)
def springs(m,p,r,h):
    path=[p+V((r*cos(t*.621),r*sin(t*.621),h*t/36.)) for t in range(37)]
    m.tube(path,.271,metal,5)
def anchor(o):
    p=steer
    def arc(z):
        return p+V((.0,z*.268,z))
    m=o.Frame
    # Double low step and lugged head tube.
    m.line(arc(-12.),arc(9.15),2.28,patina,12)
    for z in (9.,6.82,-8.86,-11.69):
        o.Brass.line(arc(z-.468),arc(z+.324),2.54,sand,12)
    m.line(arc(8.77),arc(11.16),1.83,night,11)
    down=[bracket,(0,-14,28.51),(0,-25,32.7),(0,-33,40.63),arc(-8.)]
    m.tube(down,1.913,pond,12,3)
    down2=[(0,.69,37.14),(0,-12,38.67),(0,-23.,42.7),(0,-33.16,51.61),arc(1.46)]
    m.tube(down2,1.382,pond,10,3)
    for j in range(2):
        for s in (-1.,1.):
            spine=down if j==0 else down2
            m.tube([V(q)+X*s*(1.914 if j==0 else 1.37) for q in spine],.145,sand,5,3)
    m.line((0,-14.,28.),(0,-12.,38.89),.73,chrome)
    m.line((0,-31.,38.1),(0,-30.,48.72),.73,chrome)
    # Seat stays, chainstays and the adjustable seat post.
    body=seat-Z*2.46
    m.line(bracket,body,1.828,pond,11)
    m.line(body-Z*2.99,body+Z*1.37,1.272,chrome)
    for k in [.412,.765,.931]:
        o.Brass.line(bracket.lerp(body,k-.0136),bracket.lerp(body,k+.012),2.12,sand,10)
    for s in (-1.,1.):
        here=rear+X*s*4.39
        m.tube([bracket+X*s*2.1,(s*4.476,14.,26.58),here],.967,pond,8,2)
        m.line(here,bracket.lerp(body,.811)+X*s*1.17,.93,patina,8)
        m.line(here,here+Z*2.081,.973,chrome)
        washer(o.Brass,here+X*s,.893,1.652,sand,7)
    mud(o,rear,29.5,-1.317,2.224)
    # Rear lamp and a badge facing the following player.
    q=rear+radial(31.21,1.677)
    o.Brass.orb(q,(3.08,2.27,3.),brass,12,6)
    m.orb(q+Y*1.25,(2.441,1.77,2.338),'ec3824',12,6)
    m.orb(q+V((.29,2.89,.793)),(.84,.15,.613),'ffbd9d',8,4)
    # Saddle, contrasting sewn piping, two polished springs.
    with o.at(seat):
        for s in (-1.,1.):springs(m,V((s*4.,3.,-4.4)),1.05,4.)
        m.line((-4.6,3.,-4.355),(4.6,3.,-4.355),.761,night)
        m.tube([(0,6.,-4.21),(0,2.11,-3.84),(0,-4.,-1.18),(0,-9.,.34)],1.59,metal,6)
        m.rings([(-1.19,5.,4.537,0.,2.),(.21,7.42,10.23,0.,-1.78),(1.26,7.69,10.71,0.,-1.73),(2.11,6.52,9.17,0.,-1.44)],leather,24,2,power=.88,warp=lambda q,t,k:V((q.x*(1.-.64*(1.+cos(t))*.5),q.y,q.z)))
        m.hoop((.0,-1.7,1.24),(7.661,10.7),.237,sand,28,5,warp=lambda q,t:V((q.x*(1.-.64*(1.+cos(t))*.5),q.y,q.z)))
        for x in [-3.,.0,3.]:o.Brass.orb((x,7.87 if x else 8.63,.393),.481,sand,7,4)
    washer(m,bracket,3.09,9.83,patina)
    # Slim enamel chainguard with a gold barley motif.
    m.line((-5.61,-2.,25.9),(-7.2,-2.,25.9),9.115,pond,22)
    m.tube([(-6.31,-2.,30.1),(-6.31,26.,30.35),(-6.31,43.,29.48)],[4.816,4.143,3.12],pond,10,2,axis=Z,ratio=.277)
    o.Brass.hoop((-7.154,-2.,25.9),8.33,.39,sand,21,5,Y,Z)
    badge(o,(-7.13,-2.,25.9),-X,4.66)
    for y in (11,18,25,32,39):
        m.orb((-7.32,y,30.),(.216,1.956,.596),glint,7,5,rot=(.51,.0,.0))
    m.tube([(-6.01,6.31,20.),(-6.01,31.,23.124),(-6.01,43.,27.23)],.531,night,6)
tan_col='a35b2f'

def steering():
    o=Object("RoadFork")
    m=o.Frame
    # Fork and stem are built about the actual steering column.
    with o.at(-steer):
        mud(o,front,25.5,-.925,1.507)
        for side in (-1.,1.):
            m.tube([front+X*(4.534*side),(side*4.49,-51.29,32.),(side*4.16,-48.97,48.39),(side*3.01,-47.35,53.),(0,-47.,54.35)],[.79,1.061,1.31,1.596,1.681],pond,9,3)
            m.line((4.36*side,-49.26,46.83),(4.27*side,-48.88,49.17),1.431,sand,9)
        m.line((0,-47.35,53.82),(0,-38.35,87.56),1.496,chrome,10)
        m.tube([(0,-38.46,86.),(0,-38.16,88.6),(0,-41.64,89.6)],[1.516,1.628,1.736],metal,9,2)
        washer(o.Brass,(0,-41.71,89.6),1.931,3.14,brass)
        for s in (-1.,1.):
            m.tube([(s,-41.71,89.6),(s*9.8,-41.69,89.6),(s*13.43,-40.,90.57),(s*16.39,-35.72,91.369),(s*19.,-34.68,91.4),(s*25.73,-34.68,91.4)],.985,chrome,9,3)
            for j in range(9):
                washer(m,(s*(17.8+j*.96),-34.68,91.4),1.57 if j%2==0 else 1.49,1.011,leather if j<8 else night)
            for x in [17.061,25.44]:
                washer(o.Brass,(x*s,-34.68,91.4),1.637,.461,sand)
            m.tube([(s*17.08,-34.44,91.4),(s*17.69,-37.16,90.68),(s*18.37,-37.86,90.46),(s*24.71,-38.15,89.63)],.417,metal,6,2)
            m.tube([(s*17.16,-37.127,90.46),(s*11.8,-46.,84.),(s*3.27,-47.11,78.86),(-s*6.73,-44.66,69.),(-s*3.15,-48.57,50.3)],.226,night,5,3)
        # Bell, hammer, thumb lever.
        with o.at((-13.33,-40.36,91.28)):
            m.line((0,0,-1.6),(0,0,1.93),.956,night)
            o.Brass.rings([(.36,2.86,2.86),(.843,2.942,2.942),(1.716,2.731,2.731),(2.33,2.353,2.353),(3.025,1.527,1.527),(3.377,.553,.553)],sand,15)
            m.line((0,0,3.35),(0,0,3.86),.53,night)
            m.line((0,0,.0),(-2.3,4.116,.233),.677,steel)
            m.orb((-2.42,4.33,.251),(.795,1.052,.563),velvet,8,4)
    o.done()

def pedals():
    o=Object("RoadCrank")
    washer(o.Brass,O,1.411,16.97,metal)
    for side in (-1.,1.):
        p=X*8.693*side
        here=p+Z*gear*side
        o.Frame.tube([p,p.lerp(here,.23),here],[1.386,.981,.743],chrome,8)
        washer(o.Brass,p,1.671,1.427,brass)
        washer(o.Frame,here+X*side*4.66,.719,10.,steel)
    o.done()
    o=Object("RoadPedal")
    o.Frame.box((.0,.0,.0),(8.89,7.8,1.437),night,edge=.459)
    for s in (-1.,1.):
        o.Brass.box((s*4.33,.0,.0),(.64,7.43,1.31),chrome)
        o.Frame.box((.0,s*3.92,.0),(6.66,.33,1.1),lemon)
        for i in range(3):o.Frame.box((2.786*(i-1),s*2.331,.81),(2.,1.61,.431),metal)
    o.done()
    o=Object("RoadStand")
    for s in (-1.,1.):
        o.Frame.tube([(s*3.41,0,0),(s*5.36,1.43,-5.91),(s*11.21,2.61,-25.21)],.787,metal,7,2)
        o.Frame.line((s*10.93,2.58,-25.17),(s*14.6,3.51,-25.79),.964,night,8)
    o.Frame.line((-6.831,1.55,-12.17),(6.831,1.55,-12.17),.735,metal,6)
    o.done()

def wickerwork(o,w,d,h):
    # A square willow carrier with alternating light and dark stakes.
    m=o.Frame
    m.box((0,0,1.),(w*1.96,d*1.96,1.42),wicker[2],edge=.623)
    def skirt(z,c=.0,n=36):
        k=.937+.11*z/h
        return [V((w*k*signpow(sin(TAU*i/n),.427),-d*k*signpow(cos(TAU*i/n),.427),z))+V((sin(TAU*i/n),-cos(TAU*i/n),0))*c*((i%2)*2-1) for i in range(n)]
    for v,target in zip(skirt(1.),skirt(h-.5)):
        m.line(v,target,.633,wicker[0],5)
    bands=int(h/1.682)
    for j in range(bands):
        k=(j+.65)/bands
        z=k*(h-1.)+.62
        tone=wicker[2+j%4]
        if j in (bands-2,bands-3):tone=velvet
        m.tube(skirt(z,.657*(1.-2.*(j%2))),.882,tone,5,axis=Z,loop=True,ratio=.663)
    for z in (1.,h-1.,h):m.tube(skirt(z),1.011,wicker[1 if z>2. and z<h else 5],7,axis=Z,loop=True)
def rack(o):
    m=o.Frame
    # Narrow carrier peeking from under both panniers.
    for s in (-1.,1.):
        m.tube([rear+X*s*5.,(s*7.,32.,63.612),(s*7.,58.,63.612),rear+X*s*5.],.716,metal,7)
        m.line((s*7.,28.,63.612),(s*1.662,7.72,60.21),.54,chrome,7)
        m.tube([(s*8.,-85.44,56.68),(s*8.,-58.47,56.68),(s*2.491,-46.91,58.63)],.93,patina,7)
        m.line((s*8.,-74.92,56.68),(s*1.453,-44.89,65.33),.867,metal)
    for y in range(24,60,5):m.box((0,y,63.96),(16.8,4.789,1.242),wicker[2+y%4])
    m.box((.0,-73.416,57.289),(35.,28.,1.176),leather,edge=.643)
    with o.at((0,-73.4,57.56)):
        wickerwork(o,21.71,15.63,20.21)
        # A tin flour label, wheat-stamped corner rivets and headlamp.
        m.box((0,-16.71,10.91),(17.73,1.37,10.523),brass,edge=.551)
        m.box((0,-17.016,10.91),(16.487,1.217,9.237),patina,edge=.392)
        badge(o,(.0,-17.653,10.91),-Y,4.512)
        for s in (-1.,1.):
            for z in (8.07,13.86):o.Brass.orb((s*6.62,-17.691,z),.544,glint,7,4)
        m.orb((0,-16.47,-.37),(3.29,4.87,3.29),night,12,7)
        o.Brass.line((0,-18.18,-.37),(0,-19.8,-.37),3.34,brass,14)
        m.orb((0,-19.86,-.37),(2.84,1.31,2.84),glint,12,6)
    for s in (-1.,1.):
        with o.at((s*13.39,43.,35.821),(-.0,-.06*s,.0)):
            m.rings([(.0,4.,10.),(1.,6.,12.),(4.14,6.82,14.134),(21.,6.82,14.134),(23.,6.71,12.924),(24.,4.,11.)],sienna,16,1,power=.374)
            m.rings([(14.63,7.04,14.19),(15.137,7.78,14.76),(24.,7.51,14.566),(26.85,7.12,13.921),(28.64,5.54,11.)],leather,16,1,power=.386)
            for y in (-7.416,7.416):
                m.tube([(-6.62*s,y,13.63),(-6.43*s,y,27.),(.0,y,28.969),(6.77*s,y,27.),(8.136*s,y,17.),(7.261*s,y,4.)],1.364,tan_col,6,2,axis=Y,ratio=.344)
                o.Brass.box((7.986*s,y,14.34),(.99,3.48,3.616),brass,edge=.441)
                o.Brass.box((8.231*s,y,14.34),(.797,2.624,2.51),leather)
                m.orb((7.652*s,y,7.844),.531,glint,6,3)
            badge(o,(s*7.74,.0,21.06),X*s,4.1)
            m.tube([(-s*6.32,-8.91,27.),(-s*10.,-8.91,29.64),(-s*10.,-7.33,29.47)],1.61,leather,6)

def bags():
    # One sealed carrier per address. There are several portions inside.
    for k in (1,2):
        o=Object("LoafBag"+str(k))
        m=o.Frame
        ribbon=pond if k==1 else velvet
        rows=[(.0,6.16,5.23),(.8,7.36,5.64),(14.,7.48,5.83),(18.31,7.46,5.76),(21.,7.131,5.74),(25.,7.731,5.681)]
        tint='ffdfa2'
        m.rings(rows,tint,14,power=.372,cap=True,paint=lambda p,t,a:pigment('d8954a',tint,.29+.583*a+.151*cos(5.104*t+1.81)))
        m.rings([(7.,7.527,5.88),(9.66,7.61,5.927)],ribbon,14,power=.372)
        m.rings([(23.839,7.83,5.857),(25.239,7.97,6.012),(26.098,7.914,5.996)],milk,14,power=.381)
        for j in range(2):
            s=j*2.-1.
            p=(s*2.86,-.0,25.61+.671*s)
            if k==1:
                with o.at(p,(.0,1.256+.197*j,.129)):
                    bread(o,(.0,.0,-2.281),.483+.068*j,kind='long')
            else:
                with o.at(p,(.33*j,.216*s,.331)):
                    m.orb((0,0,-.37),(3.783,4.571,5.17),'e58339',10,6)
                    m.orb((1.,-1.,1.09),(2.571,3.391,3.67),'ffcf62',9,5)
                    for i in (-1,1):m.line((i*1.9,-2.94,4.17),(-i*1.9,2.91,4.17),.491,'ffebac',6)
        for y in [-4.16,4.16]:
            m.tube([(-5.21,y,24.),(-4.82,y,31.07),(-3.93,y,34.87),(.0,y,36.59),(3.93,y,34.87),(4.82,y,31.07),(5.21,y,24.)],.56,straw,7,2)
        # The player-made print sits on the square on the front.
        m.box((0.,-5.841,17.43),(10.601,.453,10.601),milk,edge=.222)
        o.Brass.orb((0.,-6.146,22.624),.534,brass,7,4)
        for side in [-1.,1.]:
            m.box((side*7.496,-.337,13.866),(.311,1.104,20.898),ribbon)
        o.done()
    o=Object("BushelSeal")
    badge(o,(0.,0.,0.),-Y,4.9)
    o.done()

def mailstands():
    o=Object("BasketCarrier")
    wickerwork(o,16.41,20.84,17.61)
    m=o.Frame
    m.box((0.,0.,4.31),(27.,36.84,6.1),carol,edge=2.69)
    for x in (-13.37,13.37):
        m.tube([(x,-18.,15.),(x,-19.42,18.08),(x,-20.319,18.71),(x,-21.671,15.17),(x,-21.68,4.143)],1.381,leather,7,2,axis=X,ratio=.372)
        m.orb((x,-22.14,6.413),.729,sand,8,4)
    o.done()
    o=Object("MorningDrop")
    m=o.Frame
    # A waterproof cedar post. The satin flag weathervane is operated
    # separately by the bell and drops when the bread is in the basket.
    m.box((0,0,29.),(10.8,10.8,85.04),pond,edge=.746)
    for z in (2.,57.,63.61):m.box((0.,0.,z),(13.,13.,3.16),patina,edge=.732)
    for z in (5.44,56.11,60.183):m.box((0.,0.,z),(12.18,12.12,1.838),sand,edge=.453)
    m.box((.0,.0,69.),(54.147,43.344,4.237),cedar,edge=1.217)
    for s in (-1.,1.):
        m.line((s*3.34,0,48.01),(s*22.71,0,67.81),2.683,wood,7)
        m.box((s*18.,0.,70.92),(15.3,40.91,2.66),honey,edge=.68)
    with o.at((.0,.0,71.32)):
        wickerwork(o,23.74,17.94,17.36)
        o.Frame.box((0.,0.,1.92),(41.18,29.,2.69),glint,edge=.81)
    m.line((23.,4.,68.),(23.,4.,124.),1.261,patina,8)
    o.Brass.orb((23.,4.,123.98),2.91,sand)
    m.box((0.,-19.706,79.),(37.271,3.122,13.143),patina,edge=1.131)
    for s in (-1.,1.):o.Brass.orb((s*16.187,-21.173,79.),.814,sand,8,4)
    o.done()
    o=Object("MilkFlag")
    m=o.Frame
    m.line((0.,0.,-3.),(0.,.0,19.),1.643,brass,9)
    m.box((12.12,.0,7.497),(23.171,1.662,19.784),velvet,edge=.684)
    for s in (-1.,1.):
        badge(o,(12.12,s*.894,7.682),Y*s,7.623)
        for z in [-.6,15.9]:
            m.box((12.12,s*.83,z),(23.,.212,1.37),sand)
    o.done()
carol='ea7952'
begin()
random.seed(22167)
o=Object("RoadFrame")
anchor(o)
rack(o)
o.done()
rim("RoadFront",25.5,22)
rim("RoadRear",29.5,26)
steering()
pedals()
bags()
mailstands()
from bellcat import paper_cat
paper_cat()
finish("props/milkround")
