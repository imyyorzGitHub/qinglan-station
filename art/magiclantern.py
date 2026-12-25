"""The Hundredth Window — a hand-cranked travelling theatre.

The proscenium, road cart and rollers are in centimetres. The separate
performers live in the space between the lower lip and a painted sky.
The gear module, distance between axes, clock, winding key and the touch
target in the game all refer to the same wheel centres.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

brass='e6a349'
metal='9f5126'
copper='b86026'
polish='ffd987'
ivory='fff4cf'
candle='ffc373'
rose='b73b39'
curtain='d13830'
garnet='6f2330'
bordeau='491929'
cedar='954931'
chestnut='653428'
umber='4c2c29'
deep='102741'
teal='17616b'
inks='243752'
pea='3aa9a1'
jewels='64caba'
pane='253b62'
ruby='f05536'
cloud='8ad7dd'
water='1b6682'
indigo='163158'
rope='f5b355'
FRAME=-25.
KEY=(80.48,104.3)
CLOCK=(79.6,148.5)

def disc(m,p,r,d,c,n=32):
    x,y,z=p
    m.line((x,y+d*.5,z),(x,y-d*.5,z),r,c,n,axis=X)

def ring(m,p,r,d,c,n=40,mn=7):
    m.hoop(p,r,d,c,n,mn,X,Z)

def burst(m,p,r,c,points=5,slant=0.,ratio=.394,thick=.216):
    p=V(p); a=m.pt(p-Y*(thick*r),c)
    b=m.pt(p+Y*(thick*r),c)
    ray=[]
    for j in range(points*2):
        t=pi*j/points+slant
        ray.append(m.pt(p+V((sin(t),0.,cos(t)))*r*(ratio if j%2 else 1.),
                        shade(c,.861 if j%2 else 1.)))
    for j,q in enumerate(ray):
        m.face(a,q,ray[j-1])
        m.face(b,ray[j-1],q)

def flower(m,p,r,c,seed,n=7):
    for j in range(n):
        t=j*TAU/n
        q=V((sin(t),0.,cos(t)))
        m.orb(V(p)+r*.632*q,(r*.212,r*.123,r*.41),c,7,4,rot=Z.rotation_difference(q))
    m.orb(V(p)-Y*r*.154,(r*.32,r*.221,r*.32),seed,8,4)

def crescent(m,p,r,colour):
    x,y,z=p
    # Two arcs meet in a pair of sharp points. The clear centre remains
    # open even against the printing on the painted night sky.
    line=None
    for i in range(33):
        t=i/32.
        a=1.011+t*(TAU-2.022)
        b=1.482+t*(TAU-2.964)
        f=(1.-step(0.,.37,t))+(step(.63,1.,t))
        v=V((cos(a),0,sin(a)))
        w=V((.455+.858*cos(b),-.022,.858*sin(b)))
        row=[m.pt(V(p)+r*v,colour),m.pt(V(p)+r*w.lerp(v,.52*f),colour)]
        if line:m.bridge(line,row,False)
        line=row

def ell(m,p,u,v,r,d,c):
    # Rounded corners in a plane parallel to the proscenium.
    x,y,z=p
    nodes=[]
    for j in range(4):
        a=TAU*j/4
        centre=V((x+(u*.5-r)*(1 if j in [0,3] else -1),y,z+(v*.5-r)*(1 if j<2 else -1)))
        for i in range(6):
            t=a+pi*i/10.
            nodes.append(centre+V((r*cos(t),0.,r*sin(t))))
    m.tube(nodes,d,c,6,loop=True,axis=Y)

def scroll(m,p,s,up,scale,c):
    # The feather-like fillet is repeated on each post, never mirrored
    # by a negative scale. This keeps the enamel's edge on the outside.
    line=[]
    for i in range(27):
        f=i/26.
        a=f*TAU*1.112-1.91
        r=(1.-f)**1.14
        line.append(V(p)+V((s*cos(a),0.,up*sin(a)))*scale*r)
    m.tube(line,[.094*scale*(1.184-.753*i/26.) for i in range(27)],c,6,axis=Y)
    m.orb(line[-1],scale*.109,c,8,5)

def cart():
    o=Object("PepperCart")
    w=o.Cedar; c=o.Brass; l=o.Pearl
    # Two sixteen-spoke cart wheels and two hinged feet.
    w.box((-4.,10.,49.),(202.,45.,76.),chestnut,edge=2.3)
    for y in (-16.,34.):
        w.box((-4.,y,48.),(199.,3.4,62.4),teal,edge=1.156)
        for x in (-52.16,44.16):
            w.box((x,y-1.13,48.),(93.,6.,53.4),deep,edge=1.51)
            w.box((x,y-2.9,48.),(88.,4.,48.),teal,edge=1.43)
            ell(c,(x,y-5.,48.),84.9,44.9,6.7,.461,brass)
            for sx in (-1,1):
                for sz in (-1,1):
                    burst(c,(x+sx*37.,y-5.4,48.+sz*16.8),2.84,polish,4)
            w.box((x,y-6.,64.),(12.6,3.,6.4),metal,edge=1.)
            ring(c,(x,y-9.,59.),4.157,.85,brass,18)
            c.orb((x,y-9.,63.),2.07,polish,8,4)
            for n in range(3):
                pts=[]
                for j in range(42):
                    t=j/41.
                    pts.append((x-30.+60.*t,y-5.11,35.47+n*3.2+1.51*sin(t*14.54-.411*n)))
                c.tube(pts,.41,pea if n!=1 else brass,5,axis=Y)
        for z in (17.,78.3):
            w.box((-4.,y, z),(205.,9.,6.),metal,edge=.73)
            w.box((-4.,y-4.515,z),(189.,.71,.81),brass)
    for side in [-1.,1.]:
        for y in [-15.,31.]:
            w.box((-4.+98.*side,y,47.),(8.1,9.1,65.),cedar,edge=.86)
        x=-4.+106.*side
        for r,d,tone in [(30.,3.08,deep),(27.56,1.46,honey),(25.57,1.12,metal)]:
            w.hoop((x,11.,33.1),r,d,tone,40,6,Y,Z)
        for i in range(16):
            angle=TAU*i/16.
            w.line((x,11.,33.1),(x,11.+26.*cos(angle),33.1+26.*sin(angle)),1.226,cedar,6)
        c.line((x-side*11.,11.,33.1),(x+side*6.,11.,33.1),4.944,brass,16)
        c.orb((x+side*6.,11.,33.1),3.,polish)
        # Handles, not visible through the rear scene.
        w.line((x-side*11.,21.,52.),(x-side*11.,73.,65.),2.314,wood,8)
        c.line((x-side*11.,61.,62.),(x-side*11.,73.,65.),3.07,lemon,9)
        w.box((x-side*24.,-19.,11.21),(6.,5.7,21.),chestnut,edge=1.)
        w.box((x-side*24.,-19.,2.),(15.,12.,4.),umber,edge=1.)
    for z,u,d,h,col in [(80,221.,62.,6.,chestnut),(83.1,222.,64.,2.1,brass),(85.4,218.,61.,4.,rose),
                        (87.9,224.,67.,2.8,brass),(90.12,222.,66.,3.2,teal),(92.,220.,64.,2.6,deep)]:
        w.box((-4.,7.,z),(u,d,h),col,edge=.839)
    for i in range(41):
        x=-113.+5.45*i
        c.orb((x,-25.911,85.77),.616,polish,7,4)
    # A theatre has its own row of footlights, below the gold lip.
    for i in range(21):
        x=FRAME-77.1+7.71*i
        c.orb((x,-26.14,90.21),1.361,copper,9,4)
        l.orb((x,-26.84,90.21),1.099,ivory,8,5)
    o.done()

def balcony(o):
    m=o.Cedar; c=o.Brass; l=o.Pearl
    # The carved header is a double ogee with a star and an open crescent.
    arch=[]
    for i in range(89):
        x=170.*i/88.-85.
        h=9.93*(.5+.5*cos(pi*x/85.))**3+4.92*(.5+.5*cos(2.*pi*x/85.))**2
        h+=3.7*cos(x*.187)*exp(-x*x*.0011)
        arch.append(V((FRAME+x,-20.71,181.81+h)))
    for j,(dy,col) in enumerate([(3.5,chestnut),(-1.,teal)]):
        bottom=[m.pt((p.x,-20.71+dy,173.82),col) for p in arch]
        top=[m.pt(p+Y*dy,col) for p in arch]
        m.bridge(bottom,top,False)
        if j==0:prev=top
        else:m.bridge(top,prev,False)
    for dz,s,tone in [(0.,1.411,brass),(-2.16,.457,polish)]:
        c.tube([p-Y*1.31+Z*dz for p in arch],s,tone,8,axis=Y)
    c.tube([(p.x,-23.149,178.186+.4*(p.z-181.81)) for p in arch],.612,pea,6,axis=Y)
    c.tube([(p.x,-23.149,177.142+.4*(p.z-181.81)) for p in arch],.267,polish,5,axis=Y)
    mid=V((FRAME,-24.,190.71))
    disc(m,mid,12.1,3.77,deep,40)
    ring(c,mid-Y*1.7,12.057,1.32,brass,40)
    ring(c,mid-Y*2.4,10.97,.36,polish,40)
    crescent(l,(FRAME-1.3,-26.615,191.11),8.18,candle)
    burst(l,(FRAME+2.6,-26.72,190.96),4.68,ivory)
    for side in (-1.,1.):
        for j in range(3):
            start=mid+V((side*12.23,1.11,1.24-j*2.17))
            line=[]
            for i in range(18):
                f=i/17.
                line.append(start+V((side*(12.-j*2.171)*f,-f*.421,(2.3-j*.441)*f-3.141*f*f)))
            c.tube(line,[.71*(1.-.736*i/17.) for i in range(18)],polish,6,axis=Y)
        for j in range(3):
            x=FRAME+side*(33.88+14.36*j)
            h=arch[round((x-FRAME+85.)/170.*88)].z
            burst(c,(x,-22.929,h-4.412),2.11,polish,4)
    for i in range(9):
        x=FRAME-72.+18.*i
        h=188.+.667*(arch[round((x-FRAME+85.)/170.*88)].z-181.81)
        p=V((x,-18.,h))
        if i==4:continue
        c.line((x,-18.,179.),p,1.61,metal,9)
        c.orb(p+Z*1.36,2.84,brass,8,5)
        l.orb(p+Z*3.381,2.31,candle,9,5)
        c.orb(p+Z*5.65,1.734,brass,9,5)

def drape(o):
    # Free pleats are modelled both ways: a curtain on a cord at its
    # waist, and smooth hanging velvet at the two lower hems. Blend
    # coordinates are kept in UV for the opening and closing of the stage.
    m=o.Velvet
    c=o.Brass
    for side in (-1.,1.):
        edge=[]
        last=None
        for i in range(37):
            v=i/36.
            waist=exp(-((v-.349)/.137)**2)
            row=[]
            for j in range(41):
                u=j/40.
                f=TAU*(3.67*u-.183*sin(3.51*v-.27*u)-.08*v)
                w=.71+.29*cos(f)
                width=11.2+5.27*cos(5.117*v+.465)+12.187*v**3-3.56*waist
                width=max(4.11,width)
                x=FRAME+side*(79.-u*width)
                y=-16.34-2.043*sin(f)*(1.-.48*waist)-.772*cos(2.*f)-1.71*sin(u*3.141)
                z=94.7+78.*v+1.09*cos(f*1.17)*exp(-v*14.)
                z+=6.41*u*waist+1.017*sin(v*8.17)*u
                col=pigment(garnet,curtain,.604*w+.237*v)
                if i in (0,35) or j in (38,40):col=rope
                if j==39:col=metal
                row.append(m.pt((x,y,z),col,(u,v)))
            if last:m.bridge(last,row,False)
            last=row
        x=FRAME+side*76.
        # Twisted silk holdback, on the post. Real pendant strands.
        for j in range(3):
            points=[]
            for i in range(13):
                u=i/12.
                bend=sin(u*pi)
                points.append((x+side*(6.-9.6*u),-20.493-2.17*bend,121.93+4.16*u+j*.726-.37*bend))
            c.tube(points,.571,polish if j!=1 else brass,7)
        c.orb((x-side*2.9,-22.24,126.31),1.716,brass,8,4)
        c.tube([(x-side*2.9,-22.24,126.31),(x-side*5.112,-21.62,121.),(x-side*4.14,-22.,117.38)],.526,brass,6,4)
        x-=side*4.14
        for j in range(9):
            a=TAU*j/9
            c.line((x+.381*cos(a),-22.+.381*sin(a),117.49),(x+1.127*cos(a),-22.+1.11*sin(a),110.17+.41*sin(3*a)),.419,brass if j%2 else lemon,5)
        c.orb((x,-22.,117.69),1.381,polish,10,6)
        c.line((x,-22.,115.44),(x,-22.,116.56),1.166,metal,10)
    # Three layered swags, gathered up the sides instead of repeated
    # identical semicircles. The scalloped gold edging follows the folds.
    for k in (-1,1,0):
        a=FRAME+52.34*k
        y=-19.11 if k!=0 else -21.226
        w=28.717 if k else 31.77
        hem=[]
        layer=o.Swag
        for j in range(15):
            v=j/14.
            row=[]
            for i in range(41):
                u=i/40.
                f=sin(pi*u)**.788
                pleat=TAU*(2.613*v+.327*f+.131*cos(pi*u))
                x=a+(u-.5)*w*2.
                h=(8.412 if k else 10.41)*f
                z=176.34-3.*v-v*h
                depth=y-1.872*cos(pleat)-2.178*f*v
                tone=pigment(garnet,curtain,.69+.214*cos(pleat))
                if j in [13,14]:tone=polish if j==14 else brass
                row.append(layer.pt((x,depth,z),tone))
                if j==14:
                    hem.append((x,depth,z))
                    if i%4==2:burst(o.Pearl,(x,depth-.03,z-.713),.741,polish,4)
            if j:layer.bridge(old,row,False)
            old=row
        c.tube(hem,.427,brass,6,axis=Y)
    for x in [FRAME-27.311,FRAME+27.311]:
        flower(c,(x,-25.72,173.11),4.147,polish,rose)
        burst(o.Pearl,(x,-26.61,173.11),1.67,ivory,4)

def theatre():
    o=Object("WonderShow")
    m=o.Cedar; c=o.Brass; l=o.Pearl
    m.box((-4.,36.78,131.88),(218.,5.54,85.71),teal,edge=.7)
    m.box((FRAME,33.471,131.98),(158.,2.13,79.71),indigo)
    # The sky is a painting at the back. It doesn't move when the two
    # near layers turn in front of it, or rotate with the observer.
    sky=o.PaperSky
    p=[sky.pt((x,31.933,z),ivory,(u,v)) for (x,z,u,v) in
       [(-104.,92.,.0,.0),(54.,92.,1.,.0),(54.,172.,1.,1.),(-104.,172.,.0,1.)]]
    sky.close(p)
    m.box((FRAME,7.,173.),(168.,53.,4.42),umber,edge=.7)
    m.box((FRAME,6.,174.21),(176.,60.,5.13),teal,edge=.74)
    m.box((FRAME,6.,176.91),(178.71,62.14,2.07),brass,edge=.812)
    # Corbels and spiral-painted head-box posts. Brass ferrules, pressed
    # stars and the ivory rosette carved onto the crank side.
    for s in (-1.,1.):
        x=FRAME+s*83.427
        m.box((x,6.,132.),(9.714,58.36,81.714),deep,edge=.842)
        m.box((x,6.,131.),(11.047,57.32,73.),teal,edge=1.1)
        for y in (-19.,31.2):
            m.line((x,y,97.),(x,y,169.),5.147,cedar,16)
            for z,r,w,tone in [(94.3,6.,3.8,metal),(97.4,5.58,2.75,brass),(99.143,5.43,1.36,polish),
                                (103.,5.244,1.48,brass),(163.,5.317,2.14,brass),(167.13,5.776,1.741,polish),
                                (170.134,6.26,4.561,brass),(172.62,6.477,1.811,teal)]:
                c.line((x,y,z-w*.5),(x,y,z+w*.5),r,tone,14)
            for j in range(6):
                a=TAU*j/6.
                u=V((cos(a),sin(a),0.))*5.12
                c.line(V((x,y,99.241))+u,V((x,y,165.769))+u,.359,brass,6)
        for k in (106.,158.):
            scroll(c,(x,-24.962,k),s,1.,2.114,polish)
        for j in range(3):
            z=116.217+j*15.1
            ring(c,(x,-24.113,z),2.574,.522,metal,14,5)
            burst(l,(x,-24.641,z),2.214,candle,4)
    m.box((82.4,9.,127.),(39.64,50.66,84.),teal,edge=1.713)
    m.box((82.4,9.,170.),(40.51,52.21,3.324),brass,edge=.912)
    m.box((82.4,9.,172.64),(42.11,53.47,3.316),chestnut,edge=.906)
    m.box((82.4,-17.,128.),(39.99,4.136,78.66),deep,edge=1.977)
    ell(c,(82.4,-19.126,128.),37.37,75.,5.471,.472,brass)
    for s in (-1.,1.):
        for j in (0.,1.):
            c.orb((82.4+s*15.87,-19.67,93.37+69.41*j),.843,brass,10,6)
    # A little hinged rear hatch for the oil reservoir.
    m.box((81.6,37.44,130.),(31.51,5.814,60.361),cedar,edge=1.087)
    for z in (104.,151.):
        c.box((81.73,40.621,z),(31.6,1.91,4.38),metal,edge=.389)
        for i in range(5):c.orb((67.12+7.3*i,41.684,z),1.09,brass,8,5)
    c.orb((89.2,42.877,127.83),3.247,brass,14,7)
    balcony(o)
    drape(o)
    clock(o)
    o.done()

DIGITS=[
    [(0.,1.),(.72,1.),(1.,.47),(.93,-.4),(.66,-1.),(-.26,-1.),(-.7,-.41),(-.7,.47),(-.4,1.),(0.,1.)],
    [(-.45,.517),(.094,1.),(.094,-1.),(-.47,-1.),(.59,-1.)],
    [(-.716,.668),(-.324,1.),(.483,1.),(.721,.496),(.522,.159),(-.63,-1.),(.71,-1.)],
    [(-.74,.874),(.294,1.),(.69,.623),(.664,.28),(.13,.0),(-.27,.0),(.487,-.103),(.767,-.53),(.47,-.91),(-.443,-1.),(-.62,-.714)],
    [(.387,-1.),(.387,1.),(-.774,-.303),(.813,-.303)],
    [(.698,1.),(-.453,1.),(-.67,.142),(.41,.193),(.687,-.331),(.481,-.914),(-.38,-1.),(-.742,-.72)]]
def clock(o):
    x,z=CLOCK
    y=-20.931
    m=o.Cedar; c=o.Brass
    for dz,r,d,col in [(0.,16.812,2.58,metal),(-1.42,15.924,1.74,brass),
                       (-2.682,14.122,1.524,deep),(-3.48,13.587,.572,'f7d590')]:
        disc(c if dz> -2. else m,(x,y+dz,z),r,d,col,54)
    for dz,r,d,col in [(-2.533,15.6,.63,polish),(-3.56,14.48,.577,metal),
                       (-3.757,13.61,.326,brass),(-3.811,7.847,.126,cedar)]:
        ring(c,(x,y+dz,z),r,d,col,58)
    # 270 degrees. One major division per minute.
    for i in range(26):
        t=radians(-135.+270.*i/25)
        n=V((sin(t),0.,cos(t)))
        a=V((x,y-3.844,z))
        m.line(a+n*12.991,a+n*(11.347 if i%5==0 else 12.171),.22 if i%5==0 else .136,deep,7)
        if i%5==0:
            k=i//5
            u=a+n*9.74
            m.tube([u+V((p*.999,-.041,q*1.213)) for p,q in DIGITS[k]],.197,deep,7)
            c.orb(a+n*15.017,.523,polish,7,4)
    m.box((x,-24.81,z-9.68),(8.372,.573,3.741),deep,edge=.296)
    for j in range(3):
        burst(o.Pearl,(x-2.48+2.48*j,-25.318,z-9.68),1.117 if j==1 else .83,candle,5)
    for j in range(2):flower(c,(68.1+23.*j,-19.77,z+15.064),2.522,brass,ruby)
    # The wind key rides on an open clockwork train. The toothed wheels
    # have the same pitch module and mate on their pitch circles.
    for x,z,r in [(*KEY,13.981),(89.413,122.2,9.657),(71.522,122.74,9.161)]:
        disc(m,(x,-19.313,z),r,1.07,umber)
        ring(c,(x,-19.852,z),r,.283,metal)
        c.line((x,-20.,z),(x,-28.121,z),1.59,metal,10)
        c.orb((x,-28.29,z),1.791,polish,10,6)

def gear(n):
    o=Object("TideCog"+str(n))
    c=o.Brass
    r=n*.5
    a=TAU/n
    ring(c,(0.,0.,0.),r-1.216,.931,metal,3*n,8)
    ring(c,(0.,-.38,0.),r-1.714,.69,brass,3*n,6)
    ring(c,(0.,-.801,0.),r-1.883,.216,polish,3*n,6)
    disc(c,(0,0,0),r*.273,2.121,metal,21)
    ring(c,(0,-1.,0.),r*.262,.433,brass,18)
    for i in range(6):
        with o.at((.0,.0,.0),(0.,TAU*i/6,0.)):
            c.box((.0,.0,r*.529),(1.36,.913,r*.632),brass,edge=.21)
            c.line((.0,-.496,r*.219),(.0,-.496,r*.841),.227,polish,6)
            c.orb((.0,-.942,r-1.47),.488,metal,8,4)
    for i in range(n):
        with o.at((0.,0.,0.),(0.,i*a,0.)):
            # Crescent gap and clipped corners on a tooth, not a
            # textured disc. Backlash leaves the neighbouring tips free.
            c.box((.0,.0,r+.051),(1.263,1.548,1.491),brass if n!=16 else honey,edge=.235)
    o.done()

def key():
    for i in [24,16,17]:gear(i)
    o=Object("Turnkey")
    c=o.Brass
    disc(c,(.0,.0,.0),3.583,2.137,metal)
    ring(c,(.0,-1.327,.0),3.18,.386,polish)
    c.line((.0,.0,.0),(.0,.0,10.82),1.611,metal,10)
    c.box((.0,-1.526,5.01),(2.742,1.14,11.334),brass,edge=.427)
    c.line((.0,-2.053,.0),(.0,-2.053,10.811),.329,polish,8)
    disc(c,(.0,-1.711,.0),2.511,1.15,teal)
    burst(o.Pearl,(0.,-2.319,0.),1.941,candle,5)
    p=V((0.,-.13,10.8))
    c.line(p,p-Y*12.78,1.248,brass,11)
    for d,r,tone in [(1.671,2.297,honey),(3.143,2.086,brass),(12.33,2.017,metal)]:
        disc(c,p-Y*d,r,.88,tone,16)
    # A handle spins on its axis in a stationary grip.
    for j in range(9):
        d=4.478+.827*j
        r=2.061-.345*sin(j*pi/8)
        disc(o.Cedar,p-Y*d,r,.916,ruby if j%2==0 else rose,14)
    c.orb(p-Y*12.997,(1.71,.861,1.71),polish,14,6)
    o.done()
    o=Object("Minute")
    c=o.Brass
    c.line((0.,0.,-3.31),(0.,0.,10.89),.36,garnet,8)
    c.orb((0.,0.,-2.938),(1.11,.477,1.882),ruby,12,7)
    c.box((0.,0.,5.22),(.813,.472,8.74),rose,edge=.18)
    c.tube([(0.,0.,8.576),(0.,0.,11.671)],[.942,.071],rose,6)
    disc(c,(0.,-.499,0.),1.573,1.121,metal,22)
    disc(c,(0.,-1.041,0.),1.,.336,polish,18)
    o.done()
    o=Object("ClockPeg")
    c=o.Brass
    c.box((0.,0.,13.773),(2.444,2.417,4.42),brass,edge=.622)
    c.orb((0.,-1.526,14.62),(1.81,1.213,1.823),rose,12,7)
    burst(o.Pearl,(0.,-2.84,14.62),1.18,candle,4)
    o.done()

if __name__=='__main__':
    begin()
    cart()
    theatre()
    key()
    finish('props/magiclantern')
