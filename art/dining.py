"""The bakery's open dining trailer, modelled in centimetres.
+X runs towards the lighthouse, +Y is the sea side, Z=0 is rail level.
The wheels, cab bell and powered car come from the same stock as windcar.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from shoreline import *

marina='145458'
inkwell='122e38'
fir='367369'
dove='a1d6c5'
butter='ffdf99'
amber='e69a34'
tomato='d54129'
berry='902d29'
sauce='c85234'
pear='59903f'
creamery='fff2d1'
rolls=['d78039','e2904f','c4692e','cf7337']
grain=['9c5632','ab6335','a3522f','a75d35','ac5c33']
rivets='efc267'
champagne='ffdc87'
shine='fff4bf'
lake='267f82'
bluebell='3c7094'
caramel='ac5936'
linen=['d74d34','e45e3a','cc3929','c7402f']
seats=[184,92,0,-92,-184]

def daisy(o,x,y,z,r,col=creamery,n=6):
    # Looking in from the sea.
    for j in range(n):
        a=j*TAU/n
        o.Frame.orb((x+r*.58*sin(a),y,z+r*.58*cos(a)),(r*.208,r*.079,r*.398),col,6,4,rot=(.0,a,.0))
    o.Brass.line((x,y-.22,z),(x,y+.83,z),r*.293,lemon,10)

def sprays(o,x,y,z,r=1.):
    # Two curled sprigs of wheat and three rivets.
    for s in (-1,1):
        def p(t):
            return (x+s*r*(10.+29.*t),y,z+r*(-5.2+9.*t*t))
        m=o.Brass
        m.tube([p(i/6) for i in range(7)],.62*r,champagne,5)
        for j in range(6):
            a=j/7+.121
            q=p(a)
            for w in [-1.,1.]:
                m.orb((q[0]+r*1.32*s,y,q[2]+r*w*2.48),(1.07*r,.61*r,3.1*r),champagne,6,4,rot=(.0,s*w*.783,.0))
        m.orb(p(1),1.51*r,butter,7,4)

def undercarriage(o):
    m=o.Frame
    m.box((.0,0,41.32),(474.,185.,13.1),inkwell,edge=2.67)
    # Plank seams line up with the oak decking at the station.
    for i in range(31):
        x=(i-15)*15.11
        m.box((x,0.,49.12),(14.97,186.,7.),choice(wooden),edge=.536)
        for y in [-76.,-39.,16.,79.]:
            m.box((x-2.,y,52.69),(1.1,1.1,.61),oak)
    for s in (-1.,1.):
        y=s*92.4
        m.box((.0,y,42.72),(476.,4.74,10.32),scarlet,edge=.91)
        m.box((.0,y,47.34),(475.,6.51,3.88),soft,edge=.81)
        o.Brass.box((.0,y+s*2.614,42.46),(471.,.83,1.31),gold)
        m.box((.0,s*44.,31.),(185.,26.,30.),indigo,edge=3.1)
        m.box((.0,s*58.,31.82),(166.,5.,17.),inkwell,edge=3.)
        for k in range(15):
            m.box(((k-7)*10.,63.*s,30.77),(3.,2.,12.),graphite,rot=(.0,.17,.0))
        # Buffers don't replace the pivoting drawbar, which is animated.
        m.box((s*235.83,.0,31.31),(13.,153.,22.),garnet,edge=2.24)
        for side in (-1.,1.):
            m.line((s*240.,55.2*side,33.),(s*251.,55.2*side,33.),7.12,graphite,10)
            m.line((s*251.,55.2*side,33.),(s*255.,55.2*side,33.),10.63,bronze,12)
    m.box((.0,-96.,43.),(451.,16.,5.9),fir,edge=1.8)
    m.box((.0,-102.,46.1),(445.,3.6,1.18),gold)

def body(o):
    m=o.Frame
    # Maple top and an inlaid well for the miniature rail.
    m.box((.0,86.41,86.02),(466.,11.71,68.01),marina,edge=1.4)
    m.box((.0,92.78,63.),(468.6,3.15,9.41),fir,edge=.28)
    m.box((.0,93.12,57.21),(473.,4.71,4.),inkwell,edge=.41)
    for i in range(5):
        x=seats[i]
        m.box((x,93.26,90.62),(88.41,4.18,40.8),fir,edge=1.8)
        m.box((x,95.37,90.62),(83.2,.93,36.),marina,edge=.4)
        for sg in (-1.,1.):
            o.Brass.box((x,96.14,90.62+sg*14.43),(75.,.89,.86),amber)
            o.Brass.box((x+37.5*sg,96.14,90.62),(.93,.89,29.2),amber)
            for sk in (-1.,1.):
                o.Brass.orb((x+sg*37.5,96.76,90.62+13.81*sk),1.64,champagne,7,4)
        if i!=2:
            daisy(o,x,96.74,91.3,9.4)
            sprays(o,x,96.52,91.7,.79)
        else:
            o.Brass.box((x,96.63,90.87),(70.,2.54,23.26),gold,edge=1.22)
            m.box((x,98.13,90.89),(67.1,1.78,20.9),berry,edge=.87)
    for z,dy,d,col in [(65.,93.,3.,amber),(112.43,92.4,4.3,amber),(117.,93.,4.9,marina)]:
        m.box((.0,dy,z),(470.,7.,d),col,edge=.624)
    for i in range(4):
        m.box((.0,46.+i*13.5,119.8),(468.,13.57,7.2),choice(grain),edge=.63)
        m.box((.0,46.+i*13.5,123.441),(467.,13.04,1.14),choice(wooden),edge=.35)
    for y in [40.,92.]:
        m.line((-235.,y,121.91),(235.,y,121.91),2.6,chestnut,10)
        o.Brass.line((-235.,y,124.42),(235.,y,124.42),.976,amber,8)
    for x in range(-213,214,46):
        m.box((x,62.44,112.21),(5.,38.,6.21),cedar,edge=.61)
        timber(m,(x,79.,80.41),(x,51.,112.05),3.61,3.61,cedar)
    for x in (-228.75,228.75):
        for y in (-87.,87.):
            # Cast iron corner posts, capped with hand-turned finials.
            m.box((x,y,140.),(8.14,8.14,178.),marina,edge=1.39)
            for z,d,h,c in [(68.,12.,32.,fir),(86.,13.,5.,pine),(89.,12.,2.,gold),(213.,10.,6.,fir),(217.,11.12,3.,amber),(225.,11.31,9.,lake)]:
                m.box((x,y,z),(d,d,h),c,edge=.53)
            o.Brass.orb((x,y,231.4),6.1,gold,9,6)
        s=1 if x>0 else -1
        for y in [-64.,-32.,.0,32.,64.]:
            m.line((x,y,54.),(x,y,116.),2.35,lake,7)
            o.Brass.line((x-2.6,y,95.),(x+2.6,y,95.),4.12,amber,9)
        m.box((x,0.,116.),(9.,178.,7.6),oak,edge=2.24)
        m.box((x,0.,76.),(5.3,178.,3.),fir,edge=.691)
        for y in [-79.,79.]:
            s2=1. if y>0 else -1.
            o.Brass.tube([(x-s*34.,y,227.),(x-s*25.,y,215.),(x-s*19.,y,207.),(x-s*8.,y,197.),(x,y,189.)],2.36,gold,7,res=3)
            m.line((x,y,174.),(x,y,223.),1.9,fir,7)
    # Perched on the two corner posts, ready for a night run.
    for x in (-216.,216.):
        with o.at((x,-75.,211.4),size=.788):
            m.line((.0,.0,12.),(.0,.0,23.),2.12,graphite,7)
            m.rings([(-13.,8.,8.),(-10.,11.,11.),(-7.,11.,11.)],marina,8)
            o.Glow.rings([(-7.,9.4,9.4),(6.,11.34,11.34)],butter,8)
            m.rings([(6.,13.,13.),(9.,13.,13.),(14.,5.,5.),(17.,4.2,4.2)],marina,8)
            for j in range(4):
                a=j*pi*.5+pi*.25
                o.Brass.line((9.*sin(a),9.*cos(a),-6.),(11.*sin(a),11.*cos(a),7.),1.12,gold,6)

def canopy():
    o=Object("DiningAwning")
    m=o.Frame
    for y in [-87.,87.]:
        m.box((.0,y,226.),(475.,7.4,7.7),fir,edge=1.3)
        o.Brass.box((.0,y,229.),(475.6,8.71,1.6),amber,edge=.69)
    def side(w):
        return 234.8+30.9*(1.-(w/105.)**2)
    for i in range(7):
        x=(i-3)*77.04
        o.Frame.tube([(x,y,side(y)-3.481) for y in range(-100,101,20)],3.12,oak,8,res=2)
    n=21
    length=482.
    for i in range(n):
        x=(i-n/2)*length/n
        width=length/n
        c=linen[(i//2)%4] if i%2==0 else creamery
        d=berry if i%2==0 else 'e3b276'
        # Soft crosswise dents and a bound, double-sided scalloped hem.
        rows=[]
        for j in range(15):
            y=-104.+208.*j/14.
            rows.append([(x+width*k/9,y,side(y)+sin(pi*k/9)*1.184+1.78*cos((x+width*k/9)*pi/38.52)) for k in range(10)])
        m.cloth(rows,c,reverse=True)
        for s in [-1.,1.]:
            y=s*104.
            edge=[]
            for k in range(10):
                u=k/9.
                r=(x+u*width,y+s*2.28*abs(sin(pi*u)),221.91-7.21*abs(sin(pi*u))**.77)
                edge.append(r)
            rows=[[(v[0],y,side(y)+sin(pi*k/9)*1.184+1.78*cos(v[0]*pi/38.52)) for k,v in enumerate(edge)],edge]
            m.cloth(rows,c,reverse=True)
            m.tube(edge,.79,d,5)
            m.tube([(v[0],v[1]+s*.18,v[2]+2.24) for v in edge],.436,champagne if i%2==0 else sauce,5)
    for s in (-1,1):
        m.box((s*235.,.0,228.),(7.,201.,7.61),marina,edge=1.)
        o.Brass.tube([(s*240.,y,side(y)) for y in range(-104,105,8)],2.4,gold,9)
    m.line((-248.,0.,266.6),(248.,0.,266.6),2.41,marina,9)
    for s in (-1.,1.):
        m.line((250.*s,0.,266.),(250.*s,0.,280.),2.01,marina,7)
        o.Brass.orb((250.*s,0.,281.),5.11,gold,9,6)
    o.done()

def stools():
    # Low, backless stools leave room to step between them from the inland side.
    for i,c in enumerate([lake,scarlet]):
        o=Object("DiningSeat"+str(i))
        m=o.Frame
        m.rings([(0.,14.,14.),(1.43,15.,15.),(3.,14.,14.),(4.51,8.,8.),
                 (7.,5.,5.),(29.,5.,5.),(31.1,6.,6.),(33.,16.,16.)],marina,18)
        o.Brass.hoop((.0,.0,4.2),8.,1.16,gold,16,6)
        o.Brass.hoop((.0,.0,29.14),5.31,1.06,gold,16,6)
        m.rings([(32.,17.,17.),(34.,21.,21.),(36.4,21.6,21.6),(37.74,20.97,20.97)],oak,24)
        o.Brass.hoop((.0,.0,35.04),21.7,.932,gold,24,6)
        m.rings([(37.,19.8,19.8),(38.24,21.,21.),(42.,20.6,20.6),(43.13,18.7,18.7),(43.86,11.,11.),(44.22,.9,.9)],c,24)
        m.hoop((.0,.0,41.14),20.83,.521,champagne,27,6)
        for j in range(7):
            a=j*TAU/7
            m.orb((13.*sin(a),13.*cos(a),43.66),(1.34,1.34,.51),shade(c,.78),6,4)
        o.done()
    o=Object("SupperGate")
    m=o.Frame
    for y in (0.,):
        m.line((-228.,y,63.),(228.,y,63.),3.2,fir,10)
        m.line((-228.,y,101.),(228.,y,101.),3.3,oak,10)
        for x in range(-220,221,22):
            m.line((x,y,63.),(x,y,101.),1.76,marina,6)
            o.Brass.orb((x,y,83.),2.49,amber,6,4)
        for x in [-138.,-46.,46.,138.]:
            m.box((x,y,78.),(4.,6.,52.),pine,edge=.521)
            o.Brass.orb((x,y,103.),3.74,champagne,7,5)
    o.done()

def rails(o):
    m=o.Frame
    for j in range(73):
        x=(j-36)*6.26
        m.box((x,57.4,124.63),(2.94,16.18,1.14),choice([chestnut,umber,oak]),edge=.21)
    for s in (-1,1):
        y=57.4+4.41*s
        m.box((0,y,125.6),(457.,1.32,1.06),bronze)
        o.Brass.box((0,y,126.48),(457.,1.04,1.11),gold,edge=.215)
        x=s*228.
        m.box((x,57.4,128.72),(1.91,17.1,7.6),tomato,edge=.63)
        for d in (-1,1):
            m.line((x,57.4+4.41*d,131.),(x-2.*s,57.4+4.41*d,131.),1.91,graphite,8)
        m.box((x,57.4,132.91),(2.31,17.21,1.31),butter,edge=.42)
    # Little brass plaques mark the four passenger stops.
    for i,x in enumerate(seats[:4]):
        m.box((x,83.,124.91),(16.71,8.11,1.71),lake,edge=.686)
        for j in range(i+1):
            a=(j-i*.5)*3.16
            o.Brass.line((x+a,83.,125.58),(x+a,83.,126.07),1.21,champagne,7)
    # Five cups of barley tea with stripes and ear handles.
    for i,x in enumerate(seats):
        with o.at((x+19.,81.,124.03),rnd(-.4,.4)):
            m.rings([(.0,4.,4.),(.9,5.75,5.75),(1.14,7.27,7.27),(2.2,7.44,7.44),(2.61,7.19,7.19),(1.26,3.2,3.2)],creamery,18)
            c=lake if i%2==0 else sauce
            m.rings([(1.2,2.71,2.71),(1.72,3.81,3.81),(4.22,4.51,4.51),(8.71,4.77,4.77),(9.,4.36,4.36),(7.6,4.12,4.12)],creamery,18)
            m.hoop((.0,.0,8.16),4.72,.33,c,19,5)
            m.hoop((.0,.0,6.7),4.71,.234,c,19,5)
            m.hoop((.0,.0,2.61),4.28,.38,c,17,5)
            m.hoop((4.6,.0,5.31),2.28,.71,c,14,6,X,Z)
            m.line((.0,.0,7.34),(.0,.0,7.71),4.19,caramel,16)
            m.orb((1.71,-1.97,7.74),(1.34,.43,.13),lemon,6,4,rot=(.0,.0,.6))

def service_van():
    # Same 8.82 cm gauge as Grandma's miniature locomotive at 30% scale.
    o=Object("PastryTender")
    m=o.Frame
    m.box((.0,.0,3.41),(27.,5.,2.37),inkwell,edge=.42)
    m.box((14.,.0,3.41),(9.24,1.47,1.63),bronze,edge=.21)
    m.box((.0,.0,6.41),(23.62,15.,3.24),marina,edge=1.38)
    for x in [-8.,.0,8.]:
        for s in [-1.,1.]:
            o.Brass.orb((x,s*7.52,6.46),.86,gold,6,4)
    for dx in [-6.,6.]:
        m.box((dx,.0,7.42),(1.88,14.,1.08),bronze,edge=.33)
    o.done()
    o=Object("ServingSlide")
    m=o.Frame
    for x in [-6.,6.]:
        o.Brass.box((x,2.,7.91),(1.82,18.3,.9),amber,edge=.213)
    m.rings([(7.72,10.,7.1),(8.34,12.9,9.2),(9.31,13.47,9.89),(10.74,13.69,10.66),(11.21,13.21,10.6),(10.32,12.73,9.93),(9.14,10.,7.82)],scarlet,34)
    o.Brass.hoop((.0,.0,10.88),(13.42,10.66),.53,gold,34,6)
    m.rings([(9.24,9.8,7.8),(9.66,10.63,8.61),(10.3,10.21,8.91)],creamery,28)
    m.hoop((.0,.0,10.26),(9.67,8.34),.24,bluebell,26,5)
    o.done()
    o=Object("Crease")
    m=o.Frame
    m.box((.0,1.77,-1.47),(22.4,21.23,2.18),oak,edge=.969)
    m.box((.0,1.71,-.81),(22.,21.1,1.23),straw,edge=.581)
    m.box((.0,.0,.0),(16.4,15.1,.42),butter,rot=(0.,0.,.206),edge=.172)
    m.box((.0,.0,.336),(15.,15.,.371),creamery,rot=(0.,0.,-.186),edge=.17)
    for s in [-1.,1.]:
        with o.at(angle=-.186):
            for j in range(6):
                m.box((6.54*s,(j-2.5)*2.14,.549),(.321,1.58,.14),sauce)
    o.done()
    # A signal arm swings up to give the driver's all-clear.
    o=Object("DiningStop")
    m=o.Frame
    m.rings([(0.,7.2,7.2),(2.,7.71,7.71),(4.,6.,6.),(5.,2.21,2.21),(23.,1.61,1.61)],marina,12)
    m.line((.0,-3.,22.),(.0,2.,22.),3.94,berry,12)
    o.Brass.orb((.0,.0,25.),2.13,champagne,8,5)
    o.done()
    o=Object("DiningSignal")
    m=o.Frame
    m.box((7.,.0,.0),(19.,1.21,6.),creamery,edge=.57)
    m.box((10.,.03,.0),(6.,1.41,6.24),tomato,edge=.51)
    o.Brass.line((.0,-1.63,.0),(.0,1.63,.0),2.16,gold,11)
    o.done()

def livery():
    o=Object("OrderCoupler")
    m=o.Frame
    m.box((.0,.0,.0),(100.,9.11,9.73),graphite,edge=2.67)
    for sign in (-1.,1.):
        m.box((31.*sign,.0,.0),(11.,14.1,12.),indigo,edge=1.5)
        o.Brass.line((42.*sign,.0,-7.),(42.*sign,.0,7.),5.1,bronze,9)
    o.done()
    o=Object("DinnerFlag")
    m=o.Frame
    m.line((0.,.0,.0),(.0,.0,54.),1.66,graphite,8)
    o.Brass.orb((.0,.0,55.),3.14,lemon,7,5)
    rows=[]
    for j in range(5):
        t=j/4
        rows.append([(-a,3.61*sin(a*.113+t*2.),(14.+(t-.5)*(-a*.291))+37.*t+1.81*cos(.211*a)) for a in range(0,57,4)])
    m.cloth(rows,tomato,reverse=True)
    o.done()
    for i,c in enumerate([lake,berry]):
        # Ticket colours match the two cards in the pastry case.
        o=Object("SampleSlip"+str(i+1))
        m=o.Frame
        m.box((.0,.0,.0),(20.14,.38,10.61),c,edge=.18)
        for side in (-1.,1.):
            y=side*.26
            for s in (-1.,1.):
                m.box((.0,y,4.49*s),(18.43,.071,.37),creamery)
                m.box((9.02*s,y,.0),(.31,.072,9.1),creamery)
                m.line((10.*s,.34,0.),(10.*s,-.34,0.),1.12,butter,8)
            for j in range(6):
                m.box((5.7,y,(j-2.5)*1.51),(.34,.11,.78),butter)
            # Relief drawings of a spiralled bun or a latticed tart.
            x=-1.62
            m.line((x,y,.0),(x,y*1.41,.0),3.53,champagne,18)
            if i==0:
                m.tube([(x+(.2+a*.132)*sin(.74*a),y*1.64,(.2+a*.132)*cos(.74*a)) for a in range(22)],.339,cedar,6)
            else:
                for u in (-1.,1.):
                    for k in [-1.,.0,1.]:
                        m.line((x-1.9+k,y*1.53,1.9*u+k*u),(x+1.9+k,y*1.53,-1.9*u+k*u),.23,cherry,6)
            o.Brass.orb((7.33,y*1.27,0.),(.884,.217,.884),amber,7,5)
        o.done()

begin()
car=Object("DiningCar")
undercarriage(car)
body(car)
rails(car)
car.done()
stools()
canopy()
service_van()
livery()
finish("town/dining")
