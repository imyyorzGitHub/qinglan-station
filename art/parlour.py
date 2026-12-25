"""A waiting room on the ground floor of the Windbell bakery.

A real nook for each member of the cast. The three lamps, their handles,
the teacups and the pull cord have individual origins. Dimensions in cm.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from loft import paperbacks

plaster='ffda98'
ivory='fff0c8'
putty='d39050'
china='fff6df'
bisque='ffa956'
russet='933832'
berry='c9452e'
poppy='ef5137'
kid='ffc13c'
brass='ecad47'
earth='73392b'
aged='5a342b'
kettle='1c3641'
night='1c4951'
cerulean='265578'
malachite='197270'
lagoon='359b91'
spruce='33634b'
leaflet='779748'
glass=['588ea8','50bcc0','98e1ce','fff0ac','ffe391','ffb951','ff843e','de5a3a']
sash=['a55432','9d492d','a95a35','b5623f','964e33','82402e','a2552e']
glaze=['fff3da','a1d3be','4e9c8e','fde8b8','90abd0','e46443','e9b652','347580']
tile=['2b7978','48968b','317e78','286665','3d8885','4c8f87','347676']

def fan(o,x,y,z,r):
    # Individual panes, solder seams and an illustration cut in dark glass.
    g=o.Glass
    m=o.Came
    line='314e4c'
    def polygon(points,c,wire=.0,at=y):
        g.close([g.pt((x+u,at,z+v),c) for u,v in points])
        if wire:m.tube([(x+u,at-1.,z+v) for u,v in points],wire,line,5,axis=Y,loop=True)
    def arc(r1,r2,first,last,c,w,n=3):
        a,b=first*pi,last*pi
        inner=[(r1*cos(mix(a,b,i/n)),r1*sin(mix(a,b,i/n))) for i in range(n+1)]
        outer=[(r2*cos(mix(a,b,i/n)),r2*sin(mix(a,b,i/n))) for i in range(n+1)]
        polygon(outer+inner[::-1],c,w)
    def seam(rad,w,c,d):
        m.tube([(x+rad*cos(pi*i/32),y-d,z+rad*sin(pi*i/32)) for i in range(33)],w,c,6,axis=Y)
    c1=[1,2,1,0,1,0,2,1,0,2,1,2,0,1,2,1]
    for i,a in enumerate(c1):
        arc(.863*r,r,i/16,(i+1)/16,glass[a],.64)
        theta=pi*(i+.5)/16.
        circle(g,x+.934*r*cos(theta),y-1.3,z+.934*r*sin(theta),r*.037,glass[4 if i%4 else 6],10)
    seam(.864*r,1.12,line,2.)
    for i in range(12):
        arc(.355*r,.862*r,i/12,(i+1)/12,glass[3+(i%2)] if x==0 else glass[1+(i%3)],.87)
    half(g,x,y-.5,z,.357*r,'ff8939' if x==0 else 'f3ac57',24)
    seam(.358*r,1.27,line,2.1)
    if x==0:
        # Forked tail, broad shoulders, long pointed wings and a red throat.
        pts=[(-78,43),(-53,49),(-37,47),(-22,41),(-3,29),(4,30),
            (12,28),(46,65),(67,75),(80,74),(69,68),(57,50),
            (43,29),(29,18),(18,13),(32,8),(14,7),(-9,14),
            (-52,2),(-33,17),(-66,27),(-26,22),(-41,35),(-54,41)]
        polygon(pts,'173c50',.94,y-3.4)
        polygon([(7,18),(17,14),(14,10),(4,12)],poppy,0,y-4.1)
        polygon([(-21,21),(3,16),(9,10),(-7,15),(-28,13)],ivory,0,y-4.3)
        for i in range(4):
            m.line((35+6*i,y-4.2,30+7*i),(23+5*i,y-4.2,21+2*i),.47,malachite,4)
    else:
        for i in range(5):
            a=-.99+i*.495
            k=[(0,6),(-7.8,31),(0,48),(7.8,31)]
            polygon([(a1*cos(a)-b*sin(a),a1*sin(a)+b*cos(a)) for a1,b in k],glass[6] if i%2 else china,.76,y-3.6)
        half(g,x,y-5.,z,12.,'ffab31')
    seam(r,3.91,earth,2.)
    seam(r+3.94,2.48,oak,4.7)
    seam(r-3.34,1.33,straw,5.3)
    o.Frame.box((x,y-1.6,z),(r*2+17,14,7.88),aged,edge=1.1)
    o.Frame.box((x,y-9,z+1.6),(r*2+16,2,1.73),brass,edge=.51)

def curtains(o,x,y,r,top):
    # Sewn scallops. Weighted hems pull away from the open casement.
    m=o.Cloth
    for s in [-1,1]:
        xs=x+s*(r-7)
        m.line((xs-29,y,top+5),(xs+29,y,top+5),1.8,aged,8)
        for colour,lo,hi in [(ivory,.0,.872),('f1b84d',.872,.897),(ivory,.897,.921),(lagoon,.921,.96),(china,.96,.992),(brass,.992,1.)]:
            row=[]
            for j in range(max(2,int((hi-lo)*16))+1):
                t=mix(lo,hi,j/max(2,int((hi-lo)*16)))
                k=t*t*(3.-2.*t)
                width=r*(.41+.13*abs(cos(t*pi))-.323*exp(-((t-.641)/.164)**2))
                nxt=[]
                for i in range(24):
                    a=i/23.
                    u=TAU*a*3.97
                    xx=xs+s*(r*.161*sin(t*pi)-a*width+9.76*t)
                    zz=mix(top,102.,t)+3.8*k*sin(.5*u)+6.11*a*sin(t*pi)
                    yy=y+5.88*cos(u)*(.96-.507*exp(-((t-.641)/.199)**2))-.069*width
                    m.paint(1.-.319*t*(1.-step(.64,.237,t)))
                    nxt.append(m.pt((xx,yy,zz),shade(colour,.969+.093*sin(u-.61))))
                if row:m.bridge(row,nxt,False)
                row=nxt
        m.paint(1.)
        at=(xs+s*(.062*r+4.),y-4.,mix(top,102.,.64))
        o.Brass.hoop(at,(.151*r,9.67),1.53,brass,16,6)
        with o.at((at[0],y-13.,at[2]-2.)):
            for j in [-1,1]:
                o.Cloth.orb((7.1*j,0,3.),(8.8,3.,4.5),poppy,9,5,rot=(0,-j*.28,0))
                o.Cloth.tube([(1.3*j,0,-1.),(5.*j,-2.,-11.),(4.*j,1.,-21.)],2.56,berry,6,2,axis=Y,ratio=.42)
            o.Brass.orb((0,-2.8,0),3.61,brass,8,4)

def window(o,x,r,h):
    m=o.Frame
    y=326
    for j in [-1.,1.]:
        for i in range(12):
            a=i*pi/24
            b=(i+1)*pi/24.
            u=x+j*cos(a)*r
            v=x+j*cos(b)*r
            m.close([m.pt(p,plaster) for p in [(u,y,h+sin(a)*r),(u,y,394),(v,y,394),(v,y,h+sin(b)*r)]])
        m.box((x+j*r,y-6.,(h+74.)*.5),(14.,22,h-74.),earth,edge=1.6)
        m.box((x+j*(r-4.),y-16.8,(h+74.)*.5),(3.76,4.1,h-74.),putty,edge=.55)
        m.box((x+j*r,y-9.,h),(22.,23.,11.),oak,edge=1.31)
        m.box((x+j*r,y-13.,h-8.),(18.,19.,6.),honey,edge=.63)
        for where in (.671,.356):
            o.Brass.box((x+j*(r-4.1),y-19.,mix(74,h,where)),(3.1,3.4,14.),brass,edge=.816)
    # The centre opens to the moving street. No painted substitute.
    for u in ([-2/3.,-1/3.,0.,1/3.,2/3.] if x==0 else [-.5,0,.5]):
        scale=1. if u==0. else .49
        m.box((x+u*r,y-7.,(h+76.)*.5),(5.*scale,7.,h-76.),aged,edge=.89)
        m.box((x+u*r,y-10.61,(h+76.)*.5),(1.61*scale,.67,h-76.),putty)
    for k in [.146,.796]:
        m.box((x,y-6.6,mix(76.,h,k)),(r*2,4.1,2.6),earth,edge=.46)
    m.box((x,y-6,37.7),(2*r,20,78.3),plaster)
    for width,d,z,c in [(r*2+23,32.,71.,earth),(r*2+36,41.,76.,putty),(r*2+34,39.,79.,oak)]:
        m.box((x,y-3.7,z),(width,d,4.8),c,edge=1.389)
    fan(o,x,y-7.,h,r)
    curtains(o,x,y-27.1,r,h-6.)

def disc(m,x,y,z,rx,ry,c,n=9,angle=.0):
    p=V((x,y,z))
    u=X*cos(angle)+Y*sin(angle)
    v=Y*cos(angle)-X*sin(angle)
    m.close([m.pt(p+u*rx*cos(TAU*j/n)+v*ry*sin(TAU*j/n),c) for j in range(n)])
def flooring(o):
    m=o.Parquet
    m.box((0,-5,-8),(895,692,14),earth)
    for i in range(31):
        y=-341+i*22.
        x=-445.
        while x<444.:
            w=min(rnd(114,241),445.-x)
            if 445.-x-w<48.:w=445.-x
            c=choice(sash)
            m.box((x+.5*w,y,-1.816),(w-.41,21.66,3.632),c,edge=.41)
            for a in (2.636,w-2.636):
                for q in (-6.6,6.6):
                    disc(m,x+a,y+q,.036,.41,.41,aged,5)
            for j in range(4):
                disc(m,x+w*rnd(.19,.81),y+rnd(-8.6,8.6),.07,rnd(4.,.171*w),rnd(.046,.267),shade(c,rnd(.816,1.07)),5)
            x+=w
    m.box((0,-351,-14.),(895.,12.,31.),aged,edge=3.81)
    for i in [-1,1]:
        m.box((i*436.,-9,-15.),(18.,680.,30.),earth,edge=2.7)
        m.box((i*309.,-5,.296),(2.63,667.,.63),soft)
        m.box((i*313.,-5,.287),(1.71,667.,.62),oak)

def cladding(o,w):
    m=o.Frame
    m.box((0.,3.,37.613),(w,13.,75.),aged)
    n=round(w/17)
    d=w/n
    for i in range(n):
        x=(i+.5)*d-w*.5
        m.box((x,-3.838,34.),(d-.371,3.,67.),choice([pine,'316965','236460','2f6660','2c5c58']),edge=.92)
    for z,y,h,c in [(2.48,-8.32,6.,aged),(8.11,-6.613,5.37,wood),(65.,-6.82,3.51,brass),(69.,-7.52,7.47,earth),(74.,-7.07,4.23,wood)]:
        m.box((0,y,z),(w+1.,8.,h),c,edge=.97)

def frame(o):
    m=o.Frame
    flooring(o)
    for x,r,h in [(-257.,78.,205.),(.0,128.,215.),(257.,78.,205.)]:window(o,x,r,h)
    with o.at((0.,316.,.0)):cladding(o,887.)
    # Timber posts, apron panels, brackets and a line of inlaid glass.
    for s in [-1.,1.]:
        for x,w in [(153.5,51.),(389.,108.)]:
            m.box((x*s,335.,183.),(w+.39,19.,423.),plaster)
        with o.at((448.*s,16.,0.),-pi*s*.5):
            m.box((0,11.,173.),(632.,24.,383.),plaster)
            cladding(o,628.)
            for y in [-293.,-124.,121.,274.]:
                m.box((y,-5.,169.),(17.,22.,339.),earth,edge=2.24)
                m.box((y,-5.,289.),(24.,31.,16.),wood,edge=1.723)
                for z in (17.,73.,81.,283.,306.):
                    m.box((y,-6.,z),(19.21,28.,6.1),brass if z==81 else oak,edge=.67)
            for h in [256.,299.,327.]:
                m.box((1.,-.47,h),(624.,28.,10.),chestnut,edge=1.78)
            for x in range(-276,290,38):
                m.box((x,-3.,273.),(22.,10.,22.),oak,rot=(0.,.785,.0))
                m.box((x,-9.,273.),(16.,4.,16.),malachite,rot=(0.,.785,.0))
                m.orb((x,-11.,273.),(4.,2.,4.),brass,8,4)
        for x in [155.,414.]:
            m.box((x*s,314.,192.),(23.,35.,393.),chestnut,edge=2.3)
            m.box((x*s,297.,189.),(13.,6.,362.),wood,edge=1.64)
            for z in [12.,67.,78.,226.,284.,353.]:
                m.box((x*s,311.,z),(32.,41.,9.),earth,edge=1.53)
                m.box((x*s,311.,z+3.61),(34.,43.,2.07),brass,edge=.62)
            m.line((x*s,293.,17.),(x*s,293.,366.),2.86,honey,6)
        # Corbels on either side of the central fan.
        for i in [1.,-1.]:
            m.tube([(158.*s,320.,211.),((158.+8*i)*s,320.,252.),((158.+19*i)*s,320.,271.),((158.+34*i)*s,320.,300.),((158.+64*i)*s,320.,343.)],8.9,earth,7,2,axis=Y)
    for y,z,h,c in [(314.,351.,21.,aged),(312.,365.,6.,wood),(313.,376.,16.,chestnut)]:
        m.box((0,y,z),(888.,39.,h),c,edge=1.36)
    for x in range(-394,396,79):m.box((x,293.,350.),(23.,33.,23.),choice(sash),edge=2.)
    o.done()


def rug(o):
    m=o.Rug
    # Stepped medallion and wheat border woven in dyed wool.
    for k,(w,d,h,c) in enumerate([(322,287,.26,russet),(315,281,.39,kid),(309,276,.48,brass),
        (305,273,.53,lagoon),(294,261,.63,night),(289,256,.69,berry),(279,245,.76,'99322f')]):
        m.box((0,-79,h-.15),(w,d,.3),c)
    for s in [-1,1]:
        for i in range(59):
            x=-146+i*5
            m.box((x,-79+s*147,.23),(rnd(2.,4.61),rnd(7.,14.),.37),ivory,rot=(.0,.0,rnd(-.147,.147)))
    for i in range(2):
        with o.at((0,-79,.88),i*pi):
            for x in range(-128,132,16):
                m.box((x,133.,0.),(5.73,5.73,.24),kid,rot=(0.,0.,pi/4))
            for y in range(-116,121,16):
                m.box((149.,y,.0),(6.43,6.43,.24),ivory,rot=(0.,0.,pi/4))
            for x,y in [(-111.,93.),(111.,93.)]:
                for j in range(4):
                    a=TAU*j/4
                    m.box((x+10*cos(a),y+10*sin(a),.0),(10.,10.,.21),kid,rot=(0.,0.,.79))
                    m.box((x+10*cos(a),y+10*sin(a),.14),(6.,6.,.14),lagoon,rot=(0.,0.,.79))
                disc(m,x,y,.0,4.,4.,cream)
        with o.at((0,-79,1.),i*pi):
            for j in range(18):
                a=(j+.5)*pi/18
                x=100*cos(a);y=95*sin(a)
                m.box((x,y,.0),(6.,6.,.171),brass,rot=(0.,0.,a+.784))
            for j in range(9):
                a=(j+.5)*pi/9
                disc(m,76*cos(a),76*sin(a),.0,10.,4.,chestnut,8,a)
                disc(m,76*cos(a),76*sin(a),.1,9.,3.34,berry,8,a)
    for i in range(8):
        with o.at((0.,-79,1.09),i*pi/4):
            d=89 if i%2==0 else 63
            for s,c in [(-1,ivory),(1,brass)]:
                m.close([m.pt(p,c) for p in [(0,0,0),(14,17*s,0),(d,0,0)]])
    for i in range(8):
        with o.at((0,-79,1.26),i*pi/4.):
            d=83 if i%2==0 else 52
            for s,c in [(-1,lagoon),(1,glaze[1])]:
                m.close([m.pt(p,c) for p in [(d,0,0),(11,-13*s,0),(0,0,0)]])
    for i,(r,c) in enumerate([(20,cream),(16,berry),(13,night),(8,kid),(4,berry)]):
        disc(m,0,-79,1.43+i*.046,r,r,c,24)

def joinery(o):
    m=o.Walnut
    rug(o)
    # Four planks per run, joined at the corners. Drawer pulls and
    # turned legs leave room beneath the apron for the longest shins.
    for a,x,y,w,d in [(0.,0.,114.3,535.6,84.6),(1.571,-223.6,-54.6,252.6,88.4),(-1.571,223.6,-54.6,252.6,88.4)]:
        with o.at((x,y,.0),a):
            m.box((0,0,70.4),(w-.76,d-.49,6.9),earth,edge=1.176)
            for i in range(4):
                c=choice(['cd8045','b96232','bf6936','ba6030'])
                m.box((0,-d*.5+d*(i+.5)/4,74.2),(w-.11,d/4-.194,3.12),c,edge=.51)
                for j in range(9):
                    disc(m,rnd(-.43,.43)*w,-d*.5+d*(i+rnd(.123,.853))/4,75.819,
                        rnd(.026,.066)*w,rnd(.091,.318),shade(c,rnd(.84,1.14)),6,rnd(-.024,.024))
            for s in [-1.,1.]:
                m.box((0.,s*(d*.5-1.22),72.13),(w,1.9,1.28),brass,edge=.317)
                m.box((0.,s*(d*.5-4.716),65.934),(w-4.,4.6,6.711),oak,edge=.711)
                n=10 if w>280 else 5
                for j in range(n):
                    u=w*((j+.5)/n-.5)
                    o.Brass.orb((u,s*(d*.5-.17),71.3),(1.7,1.1,1.7),kid,8,4)
            for i in [-1.,1.]:
                m.box((i*(w*.5-1.61),0.,74.68),(2.6,d-.35,2.41),soft,edge=.349)
            for i in ([-1.,0.,1.] if w>280 else [-1.,1.]):
                for s in [-1.,1.]:
                    x0=i*(w*.5-13.)
                    y0=s*(d*.5-12.1)
                    with o.at((x0,y0,.0)):
                        c=choice(sash)
                        m.rings([(.0,6.,6.),(3.,7.,7.),(9.,6.,6.),(13,4.32,4.32),
                            (38,4.81,4.81),(41,6.7,6.7),(44,5.43,5.43),(52,7.63,7.63),
                            (57.,6.21,6.21),(59.,7.1,7.1),(62.,7.1,7.1),(65.,6.47,6.47),(69.,7.24,7.24)],c,9)
                        for z,r in [(5.,6.7),(43.,5.9),(60.,7.14)]:
                            o.Brass.rings([(z,r+.47,r+.47),(z+1.7,r+.47,r+.47)],brass,10)
            # Sprig-printed runner, linen edges & the strips of sun
            # where the underlying waxed wood shows through.
            span=w-8.7
            end=.0 if w>280 else 4.7
            for j,(width,col) in enumerate([(52.,cream),(48.,night),(44.,kid),(38.,'2a7672')]):
                o.Runner.box((end,-5.7,75.948+.08*j),(span,width,.153),col)
            for s in [-1.,1.]:
                for k in range(round(span/8.)-2):
                    x1=-span*.5+12.71+k*8.
                    disc(o.Runner,x1,-5.7+s*17.13,76.32,2.53,1.19,ivory,6,s*.081)
    o.done()

def settle():
    # Local front of the chair and occupant is Godot +Z (-Y).
    o=Object('Willow')
    m=o.Maple
    m.rings([(37.,23.4,20.7),(39.,24.8,21.4),(41.7,23.1,20.),(43.,22.8,19.8)],oak,16,power=.51)
    m.hoop((0.,.0,39.8),(24.04,21.21),.82,soft,18,5)
    for s in [-1.,1.]:
        m.tube([(26*s,23,0),(21*s,18,43),(23*s,22,69),(23.1*s,24,78),(21*s,26,85)],
            [2.45,3.37,2.61,3.26,3.03],oak,7,2,axis=Y)
        m.tube([(24.6*s,-22.3,0),(22.4*s,-19,17),(21*s,-17,40)],[2.57,1.97,3.81],oak,8,2)
        m.line((23.*s,-19.,19.),(23.*s,21.,19.),1.81,wood,6)
        m.orb((21*s,26,85),4.25,brass,8,4)
        m.line((-22*s,19*s,16.),(22*s,19*s,16.),1.4,wood,6)
    m.orb((0.,24.1,76.),(22.,3.4,8.7),wood,12,5,power=.54,tilt=.44)
    for i in [-2,-1,0,1,2]:
        m.line((i*7.76,20.,40.),(i*7.16,24.,79.),1.54,wood,6)
    m.orb((0,20.69,75.),(9.,1.04,5.94),malachite,10,4)
    m.orb((0,19.75,75.),(3.,.63,3.),brass,8,4)
    o.Cushion.orb((0,-.5,44.41),(22.,19.4,4.36),berry,14,6,power=.68,tilt=.631)
    o.Cushion.hoop((0.,-.5,43.6),(22.,19.4),.63,kid,20,4)
    o.done()

def trivet():
    o=Object('Trivet')
    m=o.Came
    m.rings([(.0,14.18,14.18),(.45,14.84,14.84),(1.,14.54,14.54)],aged,28)
    m.rings([(1.,13.62,13.62),(1.18,13.62,13.62)],malachite,28)
    m.hoop((0.,.0,1.21),14.27,1.11,brass,28,6)
    m.hoop((0.,.0,1.27),10.41,.389,straw,28,4)
    for i in range(16):
        with o.at((0.,.0,1.37),TAU*i/16.):
            m.box((11.86,.0,.0),(1.52,1.52,.24),ivory if i%4 else poppy,rot=(.0,.0,pi*.25))
    m.orb((.0,.0,1.32),(3.3,3.3,.99),soft,11,4)
    for i in range(5):
        a=TAU*i/5
        disc(m,6.1*cos(a),6.1*sin(a),1.49,3.16,2.18,straw,9,a)
    o.done()


def ceiling():
    o=Object("Beams")
    m=o.Frame
    m.box((0.,-28.,397.),(914.,793.,38.),aged)
    for j in range(26):
        m.box((-433.+34.5*j,-18.,374.9),(33.6,779.,7.1),choice(sash))
    for y in [312.,143.,-41.,-241.]:
        m.box((0.,y,362.),(919.,30.,28.),chestnut,edge=3.4)
        m.box((.0,y-14.,365.),(912.,4.,3.2),wood,edge=.911)
        for s in [-1.,1.]:
            m.box((413*s,y,337.),(73,39,27.),oak,edge=2.14)
            m.box((413*s,y-1.18,329.),(76,42,6.),honey,edge=.97)
    o.done()
    o=Object("Entryway")
    m=o.Frame
    for s in [-1.,1.]:
        m.box((446.*s,-379.,154.),(29.,179.,382.),plaster)
        m.box((446.*s,-338.,353.),(42.,1324.,33.),aged)
        m.box((418.*s,-338.,341.),(29.,1324.,8.),honey)
        with o.at((447.*s,-371.,0.),-pi*.5*s):cladding(o,163.)
        m.box((435.*s,-351.,156.),(44.,24.,389.),earth,edge=2.3)
    for i in range(4):m.box((.0,-357.-22.*i,-4.1),(891.,21.69,8.),choice(sash))
    o.done()

def pitcher(o,x,y,z,s,c,tea=False):
    with o.at((x,y,z),0.,s):
        m=o.China
        m.rings([(.0,5.,5.),(2.,6.7,6.7),(12.,7.86,7.86),(14.,8.,8.),(14.7,7.37,7.37),
            (12.6,6.67,6.67),(3.,6.1,6.1)],c,11)
        m.tube([(6.8,0.,4.),(10.,0.,4.4),(13.,0.,9.),(11.,.0,12.),(7.,.0,12.)],1.278,c,5,2,axis=Y)
        m.hoop((0,0,14.32),7.86,.44,brass,12,4)
        if tea:disc(o.China,0.,.0,12.,6.678,6.678,'be5226',12)

def caddy(o,x,y,z,w,c):
    with o.at((x,y,z)):
        m=o.China
        m.rings([(0,w*.81,w*.81),(w*.21,w,w),(w*1.92,w,w),(w*2.12,w*.84,w*.84)],c,12)
        m.rings([(w*1.94,w*1.07,w*1.07),(w*2.33,w*1.07,w*1.07)],brass,12)
        m.rings([(w*.47,w*1.031,w*1.031),(w*1.64,w*1.031,w*1.031)],ivory,12)
        m.box((0,-w*1.05,w*1.09),(w*.67,1.,w*.67),berry,rot=(0,pi*.25,0))

def plates(o,x,y,z,n,col):
    m=o.China
    for j in range(n):
        with o.at((x+rnd(-.71,.71),y,z+j*2.51)):
            m.rings([(0,8.33,8.33),(2.71,13.,13.),(4.,12.88,12.88),(2.83,9.34,9.34)],ivory,13)
            m.rings([(2.86,13.06,13.06),(3.71,13.06,13.06)],col,13)

def taper(o,at,height,c,body=.31):
    m=o.Glassware
    with o.at(at,0.,height):
        r=body
        m.rings([(.0,r*.81,r*.81),(.094,r,r),(.681,r,r),(.799,r*.39,r*.39),(.936,r*.34,r*.34),(.947,r*.44,r*.44),(1.,r*.44,r*.44)],c,10)
        m.rings([(.21,r*1.01,r*1.01),(.594,r*1.01,r*1.01)],cream,10)
        m.box((0,-r,.389),(.27,.04,.149),lagoon)

def galley(o,s):
    m=o.Frame
    m.box((0.,-8.,98.),(201,12,188),night,edge=2.7)
    m.box((0.,-13.,42.),(211.,31.,82.),malachite,edge=1.49)
    for i in range(5):
        x=(i-2)*40.
        m.box((x,-28.4,42.),(38.1,5.66,73.6),lagoon,edge=1.4)
        for z,d in [(33.,43.),(68.6,18.34)]:
            m.box((x,-32.,z),(31.9,4.,d),pine,edge=.81)
            m.box((x,-33.,z),(29.,4.,d-3.2),malachite,edge=.74)
            o.Brass.orb((x,-37.,z+3.),(3.,2.8,3.),brass,7,4)
    for x in [-97.,.0,97.]:
        m.box((x,-13.,148.),(5.46,24.,126.),chestnut,edge=.86)
    for z in (82.,121.,162.,204.):
        w=222. if z in (82.,204.) else 203.
        m.box((0.,-14.,z),(w,32. if z!=82. else 47.,6.),oak,edge=1.228)
        m.box((0.,-30. if z!=82. else -37.,z+1.8),(w,3.1,2.14),brass,edge=.61)
    for i in range(4):
        caddy(o,-84.+22*i,-19.,164.91,8.31,choice(glaze))
        pitcher(o,-79.+20.2*i,-21.,124.,1.01,choice(glaze))
        caddy(o,13.7+19.93*i,-19.,124.,7.32,poppy if i%2 else '548983')
    for i in range(3):
        plates(o,19.+28*i,-21.,165.,3+i,glaze[i+1])
    pot(o,(-79.,-21.,207.),15.71,21.3,honey)
    vine(o,(-73.,-28.,224.),(-92.,-39.,121.),17,['eb7150','fae394'])
    pot(o,(39.,-17.,207.),10.14,11.2,cerulean)
    taper(o,(74.,-17.,207.),28.4,berry)
    taper(o,(61.,-17.,207.),31.,lagoon,.221)
    # Waiting kettle, paper spill, wicker tray and clean saucers.
    o.Brass.rings([(85.,33.,19.,-38,-20),(88.,32.,18.,-38,-20)],aged,14,power=.61)
    teapot(o,(-42.,-19.,87.9),.936,berry)
    pitcher(o,-17.,-28.,87.9,.88,ivory)
    for i in range(2):
        plates(o,16.6+31.41*i,-19.,85.,6-2*i,malachite if i else honey)
    taper(o,(79.,-25.,85.),24.,'2b8778',.26)
    taper(o,(65.,-28.,85.),21.,brass,.24)

def teapot(o,at,s,c):
    m=o.China
    with o.at(at,.173,s):
        m.rings([(0.,9.88,9.88),(1.,13.,13.),(8.,16.,16.),(14.,15.49,15.49),(19.,13.,13.),(21.,10.,10.)],c,18)
        m.tube([(-11.,0.,6.),(-16.,0.,7.),(-21.,0.,13.),(-25.,0.,18.),(-30.,0.,19.)],[5.,5.,3.67,2.35,3.331],c,7,3,axis=Y)
        m.rings([(20.,11.13,11.13),(21.,11.,11.),(24.,4.,4.),(24.39,1.,1.)],brass,16)
        m.orb((0.,0.,26.),2.731,kettle,9,5)
        m.tube([(.0,-14.,14.),(.0,-19.,25.),(.0,-13.,34.),(.0,.0,37.),(.0,13.,34.),(.0,19.,25.),(.0,14.,14.)],1.88,kettle,7,3,axis=X)
        for i in [-1,1]:
            m.orb((0.,16.*i,13.),(3.21,2.,3.21),brass,8,4)
        m.hoop((.0,.0,8.82),16.3,.92,ivory,16,4)

def bookcase(o):
    m=o.Frame
    m.box((0.,-7.,112.),(196.,14.,213.),aged)
    for x in [-96.,0.,96.]:
        m.box((x,-17.,107.),(8.,33.,204.),wood,edge=1.2)
    for z in [4.,42.,82.,121.,162.,207.]:
        m.box((0,-21.,z),(209.,39.,7.21),chestnut,edge=1.81)
        m.box((0,-39.,z+2.04),(207.,4.,2.6),soft,edge=.61)
    m.box((0.,-15.,225.),(197.,28.,28.),oak,edge=1.3)
    m.box((0.,-23.,238.),(218.,41.,9.33),chestnut,edge=1.36)
    for i in [-1.,1.]:
        for k in range(4):
            x=i*48.+(k-1.5)*21.42
            m.box((x,-36.,62.),(20.178,5.3,27.4),honey,edge=1.46)
            m.box((x,-39.,63.),(12.,3.,9.),earth)
            m.box((x,-41.,63.),(8.,1.3,5.),ivory)
            m.line((x-5.,-40.,54.),(x+5.,-40.,54.),1.173,brass,6)
    for x,z,n in [(-89.,165.6,7),(-89.,85.6,7),(10.,124.66,7),(10.,7.66,6),(-88.,7.66,6)]:
        with o.at((x,-33.,z),0.,1.228):paperbacks(o,0.,.0,.0,n)
    pot(o,(71.,-19.,210.7),11.,13.67,ivory)
    vine(o,(75.,-23.,226.),(86.,-51.,146.),17)
    # Celestial globe on a brass cradle.
    with o.at((-46.,-18.,124.7)):
        o.Brass.rings([(.0,12.,12.),(1.,12.,12.),(4.,4.,4.),(5.,3.,3.)],brass,12)
        m.orb((0.,.0,18.),14.,cerulean,16,8)
        with o.at((0.,0.,18.),(.0,.44,0.)):
            o.Brass.hoop((.0,.0,.0),16.73,1.21,brass,24,5,X,Z)
            m.hoop((0,0,0),14.27,.57,lagoon,20,4)
            for i in range(18):
                a,b=rnd(-1.4,1.4),rnd(-1.1,1.1)
                m.orb((14*sin(a)*cos(b),-14*cos(a)*cos(b),14*sin(b)),(1.,1.,1.),ivory,5,2)
    for z in [86.,166.]:
        for i in range(3):
            w=28. if z==86 else 12.
            m.box((48.,-24.,z+5.+9.*i),(69.,20.,8.),choice(glaze),edge=.72)
            m.box((48.,-35.,z+5.+9.*i),(w,2.,4.),ivory)
    m.box((.0,-31.,225.),(137.,5.,21.),night,edge=2.)
    mini_boat(o,(.0,-37.,221.),.529)
    vine(o,(-91.,-21.,244.),(-29.,-36.,218.),11)

def mini_boat(o,at,size):
    m=o.Furnish
    with o.at(at,.0,size):
        m.rings([(.0,24.,7.),(8.,33.,10.),(11.,34.,9.)],berry,12,power=.77)
        m.rings([(11.,36.,10.),(15.,36.,10.)],ivory,12,power=.73)
        m.box((0.,.0,21.),(36.,16.,14.),lagoon,edge=1.174)
        m.box((0.,.0,28.),(40.,19.,3.1),oak,edge=.64)
        m.box((-9.,0.,33.),(8.,8.,11.),night)
        for i in range(4):m.box((i*8.-12.,-8.,21.7),(4.72,2.,7.),brass)

def fittings(o):
    for s in [-1.,1.]:
        with o.at((447.*s,0.,.0),-s*pi*.5):
            if s<0:galley(o,s)
            else:bookcase(o)
    o.done()


def tide_clock(o):
    m=o.Frame
    m.box((.0,-16.,166.),(68.,24.,132.),chestnut,edge=4.)
    m.box((.0,-27.,158.),(52.,8.,103.),oak,edge=2.1)
    m.box((.0,-32.,143.),(31.,7.,57.),night,edge=2.)
    for y,z,w,h,c in [(-17.,103.,77.,12.,aged),(-19.,111.,74.,6.,wood),(-21.,234.,79.,11.,chestnut),
                       (-21.,242.,64.,7.,oak),(-21.,249.,44.,6.,honey),(-17.,251.,38.,3.,brass)]:
        m.box((0.,y,z),(w,32.,h),c,edge=1.192)
    with o.at((0,-33.,192.),(pi/2,0.,0.)):
        m.rings([(-5.,37.,37.),(1.,38.,38.),(5.,34.,34.)],earth,24)
        o.Brass.hoop((.0,.0,5.),34.,2.43,brass,30,6)
        disc(m,.0,.0,5.13,31.9,31.9,ivory,32)
        for i in range(12):
            a=i*pi/6
            m.box((27.41*cos(a),27.41*sin(a),5.43),(5.316 if i%3==0 else 3.672,2.,1.),night,rot=(0,0,a))
        for a,d,w in ((2.793,16.,1.72),(5.674,23.,1.06)):
            m.tube([(cos(a)*-5.,sin(a)*-5.,6.2),(.0,.0,6.2),(cos(a)*d,sin(a)*d,6.2)],[1.42,w,1.046],kettle,6)
        o.Brass.orb((.0,.0,7.),3.1,berry,8,4)
    for s in [-1.,1.]:
        o.Brass.line((s*25.,-34.,119.),(s*25.,-34.,166.),1.32,brass,6)
    # The pendulum rotates around this bearing.
    a=Object("Ticktock")
    a.Brass.line((0,0,0),(0,0,-24),1.,brass,6)
    a.Brass.orb((.0,.0,-27.),(7.6,2.1,7.6),brass,12,6)
    a.Came.orb((.0,-2.,-27.),(5.,.87,5.),kid,10,5)
    a.done()

def pilotage(o):
    m=o.Furnish
    # A tide chart made of islands, a compass and a dotted crossing.
    m.box((0.,-11.,174.),(129.,9.,104.),earth,edge=1.23)
    m.box((0.,-15.,174.),(121.,6.,97.),cream,edge=.86)
    m.box((0.,-18.,174.),(115.,3.,92.),'8bc2bf',edge=.78)
    for i in range(9):m.box((i*12.-48.,-19.68,174.),(.32,.32,91.),'aed7c7')
    for i in range(7):m.box((0.,-19.74,138.+12.*i),(114.,.31,.33),'aed7c7')
    for x,z,r in [(-27.,198.,18.),(-12.,184.,7.),(38.,149.,12.),(-21.,149.,7.),(8.,189.,5.),(12.,199.,6.)]:
        f=[rnd(.51,1.04)*r for _ in range(16)]
        for i,c in enumerate([ivory,'76a05e',spruce]):
            m.close([m.pt((x+a*cos(TAU*j/16)*(1.-i*.198),-20.-i*.14,z+a*sin(TAU*j/16)*(1.-i*.163)),c) for j,a in enumerate(f)])
    for i in range(12):
        t=i/11
        x=mix(-21.,38.,t)+5.*sin(t*TAU)
        z=mix(185.,160.,t)-9.*sin(t*pi)
        m.orb((x,-20.84,z),(1.26,.33,1.24),berry,6,3)
    for a in range(8):
        v=a*pi/4
        m.close([m.pt((36.+r*cos(v+u),-20.9,201.+r*sin(v+u)),earth if a%2 else cream) for u,r in [(-.378,3.),(.0,14. if a%2==0 else 8.),(.377,3.)]])
    for s in [-1,1]:
        for z in [129.,219.]: o.Brass.orb((s*57.,-21.1,z),2.69,brass,8,4)
    # Last notes pinned underneath with thumbtacks.
    for i in range(5):
        x=-47.+22.*i
        z=112.+rnd(-4.,3.)
        with o.at((x,-24.,z),(.087,rnd(-.23,.31),0)):
            m.box((0,0,0),(22.,1.,26.),choice([cream,china,'ffcea6']),edge=.32)
            m.box((5.,-.73,5.44),(6.,.6,6.),choice(glaze))
            for d in [0.,-3.,-6.]:m.box((-2.,-1.,d),(13.,.32,.79),oak)
            o.Brass.orb((.0,-1.,11.),2.,berry,6,4)

def thank_you(o):
    m=o.Frame
    m.box((.0,-12.,167.),(132.,8.,104.),earth,edge=2.12)
    m.box((.0,-15.,167.),(125.,7.,97.),cherry,edge=1.456)
    m.box((.0,-18.,167.),(119.,6.,91.),brass,edge=.957)
    m.box((.0,-20.,167.),(112.,5.,84.),ivory,edge=.83)
    m.box((.0,-22.,167.),(101.,4.,68.),malachite,edge=.81)
    m.box((.0,-24.,147.),(99.,2.,21.),cerulean)
    # A second photograph takes the place of this boat relief.
    prop=Object("Keel")
    mini_boat(prop,(.0,.0,.0),.887)
    prop.done()
    for i in [-1.,1.]:
        o.Brass.orb((i*55.,-22.,167.),2.421,brass,8,4)
    m.box((.0,-16.,103.),(133.,31.,5.),oak,edge=1.1)
    for i in [-1.,1.]:
        timber(m,(i*51.,-21.,102.),(i*51.,-5.,72.),6.,6.,wood,1.02)
        pot(o,(i*44.,-19.,105.4),8.81,13.,ivory,True,['ffba26','ffeea4','faa62f'])
    taper(o,(-23.,-17.,105.4),20.,berry,.31)

def letters(o):
    m=o.Frame
    m.box((0.,-16.,169.),(139.,24.,122.),chestnut,edge=2.33)
    for i in range(4):
        for j in range(3):
            with o.at((i*33.-49.5,-31.,127.+39.*j)):
                m.box((.0,.0,.0),(29.6,6.,32.),pine,edge=.86)
                m.box((.0,-4.,2.),(25.,1.,24.),dark)
                m.box((.0,-6.,.0),(21.,1.,18.),choice([ivory,'eaa961','8cae9d']),rot=(.0,rnd(-.27,.237),.0))
                m.box((.0,-8.,-7.),(30.,4.,17.),lagoon,edge=1.1)
                m.box((.0,-11.,-5.),(14.3,3.,7.63),brass)
                m.box((.0,-12.,-5.),(10.3,2.,5.63),ivory)
    m.box((0.,-19.,231.),(148.,38.,6.),oak,edge=1.6)
    vine(o,(-73.,-32.,244.),(44.,-43.,221.),22)
    pot(o,(-47.,-24.,234.),13.,16.,berry)

def hanging(o,x,y,z):
    m=o.Frame
    m.line((x,y,z),(x,y,371.),1.1,earth,6)
    with o.at((x,y,z)):
        o.Brass.rings([(10.,9.,9.),(14.,10.,10.),(16.,6.,6.),(22.,4.,4.),(24.,2.,2.)],brass,10)
        o.Glow.rings([(-14.,17.,17.),(-4.,16.,16.),(6.,12.,12.),(13.,6.,6.)],'ffb150',16)
        m.hoop((.0,.0,-14.),17.,1.56,earth,16,5)
        for i in range(8):
            a=TAU*i/8
            m.line((17.*cos(a),17.*sin(a),-14.),(7.*cos(a),7.*sin(a),12.),.76,chestnut,5)
        o.Glow.orb((.0,.0,-12.),9.16,'fff0ba',10,5)
        m.line((8.,.0,-14.),(8.,.0,-32.),.55,earth,5)
        o.Brass.orb((8.,.0,-32.),2.533,brass,7,4)
    vine(o,(x+9.,y,317.),(x+9.,y-6.,z+11.),16)

def remnants(o):
    for s in [-1.,1.]:
        with o.at((446.*s,0.,.0),-s*pi/2.):
            with o.at((-191.*s,.0,.0)):
                if s<0:pilotage(o)
                else:tide_clock(o)
            with o.at((198.*s,.0,.0)):
                if s<0:thank_you(o)
                else:letters(o)
        hanging(o,s*331.,231.,244.)
        hanging(o,s*387.,-49.,267.)
        for d in range(3):
            with o.at(((327.+34.*d)*s,301.,83. if d==0 else .0)):
                pot(o,(0,0,0),[14.,21.,29.][d],[20.,36.,59.][d],choice(ceramic))
        vine(o,(403.*s,291.,329.),(343.*s,299.,151.),23,['e1753e','fdca55'])
        vine(o,(156.*s,295.,305.),(148.*s,286.,169.),19)
        vine(o,(51.*s,287.,352.),(154.*s,291.,268.),18)
        pot(o,(106.*s,302.,81.13),12.,14.6,choice(glaze),True,['f48833','f1bf28','f6e682'])
        pot(o,(188.*s,302.,81.31),10.7,14.1,malachite)
        vine(o,(112.*s,293.,98.),(108.*s,281.,47.),11)
        for i in range(2):
            taper(o,((55.+22*i)*s,311.,81.3),rnd(17.,27.),choice([berry,lagoon,cerulean]))
    mini_boat(o,(.0,304.,81.3),.961)
    o.done()

def lamplighters():
    # Three shaded ferry lights with the moulded lines of the old signal
    # lantern in the wheelhouse. Centre of the wooden grip at 42.6 cm.
    for k,(c,d) in enumerate([(poppy,russet),('f9ae23','ad5729'),('24918a','144854')]):
        o=Object('Harbour'+str(k))
        m=o.Brass
        b=o.Enamel
        g=o.Lens
        b.rings([(0,8.81,8.81),(.71,9.31,9.31),(1.77,9.31,9.31),
            (2.04,8.62,8.62),(4.46,8.88,8.88),(6.01,7.46,7.46),(6.87,6.21,6.21)],c,22)
        for h,r,w,col in [(.72,9.18,.7,d),(1.91,9.07,.27,ivory),(5.93,7.5,.5,d),(6.87,6.21,.44,brass)]:
            m.hoop((.0,.0,h),r,w,col,18,5)
        m.rings([(6.11,6.18,6.18),(8.6,7.14,7.14),(9.1,8.12,8.12),(9.44,8.24,8.24)],aged,16)
        m.hoop((.0,.0,8.77),7.63,.58,brass,18,6)
        g.rings([(8.96,6.8,6.8),(10.41,8.03,8.03),(13.86,8.48,8.48),(19.,7.61,7.61),
            (23.42,6.8,6.8),(24.3,5.62,5.62)],ivory,24,
            paint=lambda p,t,z: ['ff8125','ffb632','ffdf77','ffef9a','ffbc37','ed7d2a'][round(z*5)])
        # Hand-bent wire, bobèches, bead of brass underneath each petal.
        for j in range(8):
            a=TAU*(j+.5)/8.
            with o.at((.0,.0,.0),a):
                m.tube([(.0,-7.69,9.),(.0,-8.7,11.),(.0,-9.08,13.72),(.0,-8.1,19.34),
                    (.0,-7.2,24.)],.316,aged,5,1,axis=X)
                m.tube([(-3.43,-8.18,10.27),(.0,-9.12,15.74),(3.43,-8.18,10.27)],.211,brass,5,1,axis=Y)
                with o.at((.0,-6.91,10.1),(1.11,.0,.0)):
                    b.box((.0,.0,.0),(2.87,2.87,.41),d,rot=(0,.0,pi*.25))
                b.orb((.0,-6.56,26.44),(1.69,2.43,.63),ivory if j%2 else c,8,4,rot=(-.48,.0,.0))
                m.orb((.0,-11.1,23.76),.69,brass,7,4)
        b.rings([(23.46,11.82,11.82),(24.11,11.93,11.93),(24.61,11.,11.),
            (26.,7.38,7.38),(27.78,5.72,5.72),(28.64,5.,5.)],c,24)
        m.hoop((.0,.0,23.81),11.92,.49,brass,24,6)
        b.hoop((.0,.0,24.69),10.96,.32,ivory,24,4)
        m.rings([(28.,5.73,5.73),(29.,5.3,5.3),(29.33,4.51,4.51),(31.34,4.47,4.47)],d,18)
        b.rings([(31.,5.1,5.1),(31.9,5.13,5.13),(32.35,4.63,4.63),(33.48,1.88,1.88)],c,16)
        m.hoop((0,0,31.47),5.16,.42,brass,16,4)
        m.orb((0,0,33.68),1.464,brass,9,5)
        for j in range(12):
            with o.at((0,0,0),j*TAU/12):
                m.orb((.0,-4.492,30.35),(.47,.28,.74),kettle,7,4)
        m.orb((.0,-8.89,4.),(1.69,1.46,1.69),brass,11,5)
        m.orb((.0,-10.12,4.),(.96,.56,.96),ivory,8,4)
        for s in (-1.,1.):
            # Supports and the swivelling bail share an axle.
            m.tube([(8.11*s,.0,3.26),(10.06*s,.0,4.37),(11.48*s,.0,6.24),
                (11.98*s,.0,21.),(10.58*s,.0,24.38),(5.32*s,.0,28.16)],.981,d,7,2,axis=Y)
            m.tube([(11.73*s,.0,18.29),(13.33*s,.0,19.),(13.54*s,.0,25.),
                (11.31*s,.0,34.78),(8.09*s,.0,40.76),(5.18*s,.0,42.44),(.0,.0,42.6)],.57,brass,7,2,axis=Y)
            m.line((11.6*s,.0,18.36),(13.67*s,.0,18.36),1.29,brass,9)
            m.orb((13.71*s,.0,18.36),(.59,.91,.91),kettle,8,4)
            m.orb((4.91*s,.0,42.52),1.361,brass,9,5)
        m.line((-4.9,.0,42.6),(4.9,.0,42.6),1.122,oak,12)
        for j in range(9):
            m.hoop((j-.4*10,.0,42.61),1.071,.091,earth,9,4,Y,Z)
        # Repeated signals around the shoulder. Blossom, star and wave.
        for j in range(8):
            with o.at((0,0,0),TAU*j/8.):
                with o.at((0,-8.843,3.71)):
                    if j==0:continue
                    if k==0:
                        for i in range(5):
                            a=TAU*i/5
                            circle(b,.837*cos(a),0,.837*sin(a),.517,ivory,6)
                    if k==1:b.box((0,0,0),(1.816,.19,1.816),ivory,rot=(0.,.785,.0))
                    if k==2:
                        b.tube([(-1.76,.0,.0),(-.98,.0,.432),(.0,.0,.0),(.98,.0,-.432),(1.76,.0,.0)],.223,ivory,4,1,axis=Y)
        o.done()

def fluted():
    # All measurements are in cm. The liquid and the sleeve are separate
    # so the tea can stay level as the mug passes the drinker's lips.
    o=Object('Cup')
    n=20
    b=o.Enamel
    m=o.China
    m.rings([(0.,3.31,3.31),(.56,3.78,3.78),(.91,3.67,3.67)],ivory,16)
    b.rings([(.61,3.11,3.11),(1.21,4.08,4.08),(2.34,5.04,5.04),
        (3.46,5.38,5.38),(6.67,5.67,5.67),(7.74,5.91,5.91)],ivory,n,cap=False)
    m.rings([(7.59,5.97,5.97),(8.,5.84,5.84),(7.83,5.43,5.43),(6.51,5.31,5.31),
        (2.68,4.72,4.72),(1.5,3.48,3.48)],china,n,cap=False)
    m.hoop((0,0,7.79),5.88,.192,brass,n,5)
    m.hoop((0,0,6.84),5.718,.128,ivory,n,4)
    m.hoop((0,0,2.43),5.161,.169,brass,n,4)
    b.tube([(-5.,0,2.56),(-6.56,.0,2.41),(-8.81,0.,4.42),
        (-8.14,0.,6.46),(-5.,0.,6.14)],[.94,.764,.661,.724,.877],ivory,7,3,axis=Y)
    m.orb((-8.711,.0,5.42),(.854,.714,.711),brass,8,4)
    for i in range(10):
        with o.at((0,0,4.69),TAU*i/10):
            if i%2==0:
                for j in range(5):
                    a=TAU*j/5
                    circle(m,.897*cos(a),-5.547-.091*sin(a),.903*sin(a),.675,china,7)
                circle(m,0.,-5.589,.0,.451,'fdb332',8)
            elif i not in (3,7):
                m.box((.0,-5.54,.0),(1.09,.14,1.09),ivory,rot=(0.,.785,.0))
    o.done()

    o=Object('Steeped')
    m=o.Infusion
    disc(m,0,0,0.,5.338,5.338,'9c461c',24)
    m.hoop((0,0,0),4.97,.293,'c55718',22,4)
    m.tube([(4.516*cos(.72+i*.146),4.516*sin(.72+i*.146),.133) for i in range(5)],
        [.05,.178,.224,.149,.01],'ffb948',5)
    disc(m,-2.63,-2.468,.145,.77,.283,ivory,7,-.56)
    o.done()

    o=Object('Saucer')
    m=o.China
    m.rings([(.0,6.97,6.97),(.73,8.16,8.16),(1.4,10.01,10.01),(2.31,10.77,10.77),
        (2.64,10.59,10.59),(2.2,9.61,9.61),(1.39,7.,7.),(1.214,6.,6.)],china,20)
    b=o.Enamel
    b.hoop((0.,.0,2.34),10.66,.316,ivory,20,5)
    m.hoop((0.,.0,1.387),6.82,.152,brass,18,4)
    for i in range(12):
        a=TAU*i/12.
        disc(b,8.644*cos(a),8.644*sin(a),1.989,.552,.886,ivory,7,a)
    o.done()

    # Eight petals and four smaller sepals are one mesh. Raise and open
    # them around the ceramic rim in the shader as the light reaches it.
    o=Object('Primrose')
    m=o.Bloom
    for i in range(8):
        with o.at((.0,.0,.0),TAU*i/8.):
            m.orb((.0,-12.36,1.98),(3.84,4.75,1.29),ivory,10,5,rot=(-.274,.0,.0))
            m.orb((.0,-12.16,3.14),(1.14,2.61,.481),'ffc336',7,4,rot=(-.294,.0,.0))
            m.orb((.0,-10.7,2.76),1.246,'f3a821',8,4)
    o.done()

def always_warm():
    o=Object('LittleRoll')
    m=o.China
    m.rings([(0,5.,5.),(.86,8.791,8.79),(1.76,10.12,10.12),(1.71,9.72,9.72),
        (1.19,6.6,6.6)],ivory,15)
    m.hoop((0,0,1.76),10.19,.256,lagoon,16,4)
    for i in range(8):
        a=TAU*i/8.
        disc(m,8.2*cos(a),8.2*sin(a),1.57,.452,.691,berry,6,a)
    # Glazed apricot roll. The scored flour is a fillet in the crust.
    m.rings([(1.47,4.2,4.2),(2.19,5.68,5.67),(4.74,6.78,6.52),
        (6.68,6.81,6.42),(8.71,5.77,5.43),(10.07,4.37,4.16),(10.96,2.,1.96),
        (11.17,.2,.2)],bisque,20,paint=lambda v,t,a: pigment('b5461c','ffbb53',
        .28+.611*sin(2.841*a-.416)+.049*sin(t*6.+a*3.)))
    for i in [-1.,1.]:
        m.tube([(2.91*i,-3.74,9.53),(2.91*i,-1.94,10.48),(2.91*i,.0,10.78),
            (2.91*i,2.,10.487),(2.91*i,3.68,9.512)],[.11,.36,.54,.39,.14],milk,6,2,axis=X)

    for j in range(7):
        x=1.091*(j%3)-1.064
        y=1.725*(j//3)-1.841
        h=11.13-.061*x*x-.06*y*y
        m.orb((x,y,h),(.334,.427,.256),milk,6,3)
    o.done()

def serving_cart():
    o=Object("Porter")
    m=o.Frame
    b=o.Brass
    c=o.China
    m.box((.0,.0,14.),(124.,47.,5.31),oak,edge=1.22)
    m.box((.0,.0,65.47),(128.,49.,6.),wood,edge=1.36)
    m.box((.0,.0,68.3),(125.,46.,.98),jade,edge=.397)
    for s in [-1.,1.]:
        m.box((.0,24.1*s,53.4),(119.,1.91,22.),night,edge=.53)
        b.line((-58.,25.16*s,45.61),(58.,25.16*s,45.61),.769,brass,6)
        b.line((-58.,25.16*s,61.58),(58.,25.16*s,61.58),.691,brass,6)
        m.box((.0,22.7*s,19.),(117.,1.27,6.77),cedar)
        m.box((.0,24.6*s,67.),(129.,1.91,4.),aged,edge=.54)
        b.line((-63.,24.97*s,69.),(63.,24.97*s,69.),.817,brass,7)
        # A pair of enamel inlays on either side of the bakery mark.
        for d in [-1.,1.]:
            m.box((31.61*d,25.06*s,53.42),(8.89,1.07,8.89),brass,rot=(0,.785,0.))
            b.orb((31.611*d,25.82*s,53.417),(3.474,1.27,3.47),berry,9,4)
            for i in (0,1,2):
                x=(42.723+5.131*i)*d
                m.box((x,25.126*s,53.42),(3.93,1.07,3.93),ivory,rot=(0.,.785,.0))
            x,y=59.*s,21.61*d
            m.line((x,y,7.9),(x,y,70.43),3.24,oak,8)
            for h in [11.,24.,51.,65.]:
                b.hoop((x,y,h),3.41,.917,brass,10,4)
            b.orb((x,y,70.31),3.91,brass,8,4)
            b.hoop((x+3.46*s,y,7.41),5.36,1.98,kettle,12,5,Y,Z)
            b.line((x,y,7.41),(x+6.3*s,y,7.41),3.687,brass,9)
        m.box((60.4*s,.0,23.),(2.47,44.,12.07),cedar,edge=.794)
        c.line((60.*s,-17.,56.),(60.*s,17.,56.),1.46,brass,9)
    for x in [-39.6,.0,39.6]:
        for y in [-20.,20.]:
            m.box((x,y,68.8),(22.4,1.48,.25),ivory)
    # The bent high bar on the port side supports a linen napkin.
    b.tube([(-58.,-21.,65.),(-64.,-21.,74.),(-72.,-19.,81.4),(-74.,-15.,82.61),(-74.,15.,82.61),(-72.,19.,81.4),
        (-64.,21.,74.),(-58.,21.,65.)],1.694,brass,8,1,axis=Z)
    m.line((-74.,-13.,82.61),(-74.,13.,82.61),2.48,wood,9)
    fabric=o.Cloth
    for i in range(7):
        y=2.893+2.*i
        pts=[(-70.19,69.),(-70.97,82.84),(-73.84,85.26),(-77.,82.),(-79.,58.),(-79.48,45.866)]
        q=[[(u+.48*cos(y+k),y+k,h+.774*sin(y+k)) for k in (.0,1.,2.)] for u,h in pts]
        fabric.cloth(q,ivory if i!=1 and i!=5 else berry)
    for i in range(5):
        x=i*21.01-41.
        if i%2:
            for y in [-9.,9.]:pitcher(o,x,y,17.,1.031,choice(glaze))
        elif i==4:teapot(o,(x,-5.,17.),.71,ivory)
        else:plates(o,x,1.,17.,5,cerulean if i==0 else lagoon)
    o.done()

    # Handbell with a separate pivot at the middle of its maple handle.
    o=Object('LastBoat')
    b=o.Brass
    b.rings([(-13.4,6.4,6.4),(-12.476,6.09,6.09),(-11.,4.693,4.693),(-6.3,4.143,4.143),
        (-4.42,2.241,2.241),(-4.31,1.071,1.071)],brass,16)
    b.hoop((.0,.0,-13.),6.34,.513,earth,16,5)
    b.hoop((.0,.0,-8.94),4.643,.426,cherry,16,4)
    b.rings([(-4.9,1.366,1.366),(.0,1.139,1.139),(3.7,1.613,1.613),(4.74,.768,.768)],wood,10)
    b.orb((.0,.0,4.311),1.714,brass,8,4)
    b.orb((.0,.0,-12.13),1.784,aged,7,4)
    o.done()

def traces():
    # One thing left on the waiting table by each person. Deliberately
    # no names on the seats. The objects invite a closer look.
    o=Object('Treasure0')                    # Zhu: a striped whelk
    m=o.China
    with o.at((.0,.0,4.2),(.0,1.16,.364)):
        m.rings([(-4.,2.1,1.9),(-2.7,3.8,3.34),(-1.,4.,4.),(1.4,3.79,3.75),
            (3.7,3.27,3.36),(6.,2.,2.),(9.2,.19,.21)],ivory,14)
        pts=[]
        for j in range(54):
            a=j*TAU/14.
            k=j/53.
            r=4.67*(1-k*k*.931)
            pts.append((r*cos(a),r*sin(a),k*11.2-2.41))
        m.tube(pts,[.83-.61*j/53. for j in range(54)],'f48b46',6,1,axis=Z)
        m.orb((-.69,.0,-3.446),(2.68,2.63,1.116),poppy,9,5)
    m.orb((4.,1.2,1.216),1.22,ivory,8,4)
    m.orb((2.,3.,1.04),1.042,glaze[1],8,4)
    o.done()

    o=Object('Treasure1')                    # Tao: spare copper bell tongue
    m=o.Brass
    m.box((.0,.0,.77),(20.,12.,1.483),pine,edge=.63)
    m.box((.0,.0,1.64),(18.8,11.,.47),lagoon)
    b=o.Frame
    b.line((-7.,.0,3.1),(3.,.0,3.33),1.384,aged,9)
    m.orb((4.5,.0,4.32),(4.2,2.67,2.67),brass,12,6)
    m.line((-7.,.0,3.1),(-5.,.0,3.28),1.699,brass,9)
    m.hoop((-6.81,.0,3.15),2.83,.497,brass,10,5)
    o.done()

    o=Object('Treasure2')                    # Gu: sketches of the harbour
    m=o.Frame
    m.box((.0,.0,.353),(24.,17.,.71),malachite,edge=.333)
    for s in [-1.,1.]:
        m.box((6.*s,.0,1.44),(11.62,16.38,1.69),ivory,edge=.43)
        for k in range(5):
            m.box((5.6*s,-5.67+k*1.07,2.34),(rnd(4.6,8.),.263,.104),steel)
        for i in range(3):
            x=(4.+i*2.4)*s
            h=3.77-(i-1)**2*.91
            m.box((x,h*.4+1.,2.351),(1.86,h,.156),['6fb0a1',soft,'964732'][i])
            m.box((x,h+1.,2.364),(1.49,1.49,.21),cerulean,rot=(0.,.0,.785))
    o.Brass.line((-4.,-4.,3.2),(6.,5.,3.26),.67,brass,7)
    o.Brass.line((-4.,-4.,3.2),(-6.,-6.,3.26),.34,kettle,7)
    o.done()

    o=Object('Treasure3')                    # Lin: a gingham lid
    m=o.China
    m.rings([(.0,4.36,4.36),(.74,5.21,5.21),(7.9,5.37,5.37),(9.61,4.91,4.91)],cherry,14)
    m.rings([(2.48,5.32,5.32),(6.78,5.441,5.441)],ivory,14)
    m.rings([(8.23,6.31,6.31),(9.88,5.37,5.37),(10.42,5.1,5.1)],berry,16,
        warp=lambda p,t,u: V((p.x,p.y,p.z+sin(t*8)*.88*(1.-u))))
    for i in range(-2,3):
        a=1.911*i
        w=2*(25.-a*a)**.5
        m.box((a,0.,10.437),(.814,w,.112),ivory)
        m.box((.0,a,10.461),(w,.814,.107),'f59379')
    m.hoop((0,0,9.52),5.91,.44,brass,12,5)
    for i in range(6):
        with o.at((0,0,0),TAU*i/6.):circle(m,.0,-5.38,4.48,1.479,bisque,8)
    o.done()

    o=Object('Treasure4')                    # Lan: the little ship's compass
    m=o.Brass
    m.rings([(.0,6.81,6.81),(.66,7.27,7.27),(2.18,7.13,7.13)],brass,18)
    disc(m,0,0,2.181,6.693,6.693,ivory,20)
    m.hoop((.0,.0,2.38),6.79,.477,earth,18,4)
    for j in range(16):
        with o.at((.0,.0,2.31),j*TAU/16.):
            m.box((.0,5.6,.0),(.364,1.676 if not j%4 else 2.7,.161),night)
    for s in [-1.,1.]:
        m.close([m.pt((x,y,2.47),berry if s>0 else night) for x,y in [(-1.44,0.),(1.44,.0),(-2.67*s,4.83*s)]])
    m.orb((.0,.0,2.58),.826,aged,8,4)
    m.hoop((.0,8.7,1.),2.37,.49,brass,12,4)
    o.done()

    o=Object('Treasure5')                    # Su: radially tied flowers
    m=o.China
    for j in range(4):
        x,y=-6.711+j*1.233,j*2.285-3.421
        m.line((7.519,-1.,.91),(x,y,2.77),.473,spruce,6)
        for i in range(5):
            a=i*TAU/5.
            m.orb((x+2*cos(a),y+2*sin(a),3.01+j*.24),(2.,1.5,.81),[poppy,china,china,'ef896a'][j],6,4,rot=(.0,.0,a))
        m.orb((x,y,4.234+j*.218),1.178,kid,8,4)
    m.hoop((2.4,-.49,1.47),1.39,.64,berry,8,4,Y,Z)
    for s in [-1.,1.]:
        m.hoop((2.37,1.737*s,2.361),(1.56,2.513),.486,poppy,10,4)
    o.done()

    o=Object('Treasure6')                    # Pu: a stamped envelope
    m=o.Frame
    m.box((.0,.0,.441),(19.,13.68,.87),ivory,edge=.389)
    m.box((.0,.0,.92),(18.86,13.32,.128),milk)
    for s in [-1.,1.]:
        for i in range(9):m.box((-8.+i*2.,6.*s,1.),(.97,1.212,.14),berry if i%2 else blue,rot=(0,0,.446))
    m.line((-6.,-3.,1.14),(3.8,-3.,1.14),.192,earth,5)
    m.line((-6.,-1.,1.14),(1.1,-1.,1.14),.192,earth,5)
    m.box((6.,3.,1.071),(3.27,3.261,.151),lagoon)
    disc(m,6.,3.,1.211,1.13,1.13,ivory,10)
    o.done()

    o=Object('Treasure7')                    # Man: toy model of the home boat
    mini_boat(o,(.0,.0,.0),.257)
    o.done()

def raincoat(o,x,z,c,s=1.):
    # Cotton oilskin. The shoulders droop between a hanger and the cuffs.
    m=o.Cushion
    with o.at((x,-18.,z),(.0,.083*sin(x),.0),s):
        w=choice([.93,1.,1.04])
        o.Brass.tube([(-4.,1.,2.),(-2.,1.,7.),(2.,1.,7.),(4.,1.,3.),(0.,1.,.0),(0.,1.,-7.)],1.27,brass,6)
        for side in [-1.,1.]:
            o.Frame.line((0.,1.,-6.),(side*16.,1.,-16.),1.73,wood,6)
        with o.at((.0,.0,-74.)):
            m.rings([(0.,22.*w,8.6),(4.,21.*w,8.7),(39.,16.*w,8.),(54.,19.,7.),(65.,5.,5.)],c,14)
            m.line((-.7,-8.4,3.),(-.7,-7.49,59.),1.09,cream,6)
            for h in [12.,24.,36.,48.]:
                o.Brass.orb((.0,-9.4,h),1.56,brass,7,4)
        for s1 in (-1.,1.):
            m.tube([(9.*s1,.0,-13.),(18.*s1,.0,-16.),(22.*s1,-2.,-27.),(24.*s1,-5.,-46.),(22.*s1,-4.5,-57.)],6.81,c,8,2,axis=Y)
            m.line((22.2*s1,-4.41,-52.),(21.9*s1,-4.54,-57.3),6.94,honey,9)
            m.orb((7.*s1,-7.6,-14.),(7.4,3.7,5.7),ivory,9,4)

def sunhat(o,x,z,ribbon,band):
    with o.at((x,-17.,z),(.89,.21,.06)):
        m=o.Frame
        m.rings([(-1.47,21.3,22.),(.3,22.6,21.7),(1.24,20.,20.),(2.,13.,13.),(11.,11.,12.),(13.,7.6,8.)],straw,18)
        m.hoop((.0,.0,1.07),21.67,1.13,band,24,6)
        m.rings([(2.07,13.43,13.42),(5.12,13.,13.)],ribbon,16)
        for side in [-1.,1.]:
            m.orb((-7.+side*2.,-10.5+side*1.4,5.),(2.93,2.,3.6),ribbon,7,4)
            m.tube([(-7.,-10.57,4.86),(-8.+side*3.,-14.,3.),(-11.+side*6.,-19.,3.)],1.71,ribbon,5,1,axis=Y)

def vestibule():
    # A fourth wall swings out of sight for the overhead and group views.
    # The two sliding doors open independently into shallow side aisles.
    o=Object("Vestibule")
    with o.at((0.,-349.,0.),pi):
        m=o.Frame
        m.box((.0,3.,179.),(597.,13.,392.),plaster)
        for s in [-1.,1.]:
            m.box((427.*s,3.,173.),(37.,16.,394.),plaster)
            m.box((352.*s,3.,296.),(118.,17.,162.),plaster)
            m.box((352.*s,96.,137.),(192.,13.,292.),earth)
            for dx in [-1.,1.]:
                m.box((352.*s+60.*dx,34.,107.),(8.,101.,229.),earth)
                m.box((352.*s+59.*dx,-4.,112.),(13.,24.,237.),chestnut,edge=1.7)
                m.box((352.*s+57.*dx,-14.,112.),(5.4,5.,218.),soft,edge=1.17)
            m.box((352.*s,1.,224.),(152.,31.,16.),earth,edge=1.23)
            m.box((352.*s,-15.,218.),(149.,3.,5.7),oak,edge=.7)
            mat=o.Parquet
            mat.box((352.*s,17.,.39),(112.,93.,.56),pine)
            for i in range(7):
                mat.box((352.*s-42.+14.*i,-7.,.739),(1.1,28.,.43),brass)
            with o.at((352.*s,-14.,247.),.0,.59):
                fan(o,0,0.,.0,68.)
        cladding(o,586.)
        for z,w in [(278.,18.),(312.,12.),(341.,24.)]:
            m.box((0.,-1.,z),(884.,23.,w),chestnut,edge=1.91)
            m.box((0.,-12.,z+3.),(884.,2.7,4.),honey)
        # A line of visitor hooks, low enough for Zhu's rain cape.
        for side in (-1.,1.):
            m.box((side*191.,-7.,184.),(184.,13.,14.),earth,edge=2.147)
            m.box((side*191.,-19.,233.),(194.,39.,6.),oak,edge=1.83)
            for i in range(5):
                x=side*(118.+37.*i)
                o.Brass.line((x,-7.,183.),(x,-22.,193.),2.16,brass,7)
                o.Brass.orb((x,-22.,193.),3.96,honey,8,5)
            for j in [0,2,3]:
                x=(119.+42.*j)*side
                pot(o,(x,-22.,236.),13.,17.,choice(glaze),True,['ffcd61','ff7143','ffedbc'])
            m.box((side*199.,-21.,48.),(162.,43.,9.),chestnut,edge=1.6)
            for x in [128.,261.]:m.box((side*x,-19.,22.),(12.,33.,47.),oak,edge=1.4)
            vine(o,(side*109.,-29.,246.),(side*92.,-36.,178.),17)
        raincoat(o,-150.,186.,kid)
        raincoat(o,-242.,186.,lagoon,.81)
        raincoat(o,170.,186.,cerulean)
        sunhat(o,117.,177.,pine,cream)
        sunhat(o,234.,181.,cherry,oak)
        sunhat(o,-197.,176.,cerulean,soft)
        # A brass wheel with a little mirror and a tied rope.
        m.box((.0,-7.,174.),(149.,8.,167.),night,edge=6.)
        for r,col,w in [(55.,chestnut,5.76),(47.,honey,1.94),(44.,brass,1.73)]:
            with o.at((0,-16.,174.),(pi*.5,.0,.0)):
                m.hoop((.0,.0,.0),r,w,col,34,6)
        circle(m,.0,-14.,174.,42.,lagoon,32)
        for j in range(8):
            a=j*pi*.25
            m.line((6.*cos(a),-17.,174.+6.*sin(a)),(69.*cos(a),-17.,174.+69.*sin(a)),2.92,oak,8)
            m.orb((69.*cos(a),-17.,174.+69.*sin(a)),5.56,soft,8,4)
        circle(m,0,-23.,174.,14.,brass,16)
        circle(m,0,-24.,174.,9.,chestnut,14)
        hanging(o,0,-42.,291.)
        rope(o,(-297.,-21.,268.),(297.,-21.,268.),31.,1.29,earth,16)
    o.done()
    o=Object("Raildoor")
    m=o.Frame
    m.box((.0,.0,106.),(116.,7.,211.),pine,edge=1.682)
    m.box((.0,3.,44.),(95.,5.,69.),malachite,edge=1.17)
    m.box((.0,5.,146.),(96.,4.,97.),oak,edge=1.31)
    for x in (-1.,1.):
        m.box((x*46.,3.8,49.),(4.,6.,61.),brass)
        for j in range(3):
            o.Glass.box((x*22.,7.193,118.+j*27.),(39.,.96,22.72),glass[1+(j+int(x+1))%4])
        o.Brass.line((37.*x,11.,78.),(37.*x,11.,99.),1.96,brass,7)
        for h in (79.,98.):o.Brass.line((37.*x,.0,h),(37.*x,11.,h),2.124,brass)
    for k in range(5):m.box((.0,6.,21.+11.31*k),(75.,1.7,7.),pine,edge=.64)
    o.done()

def parlour():
    frame(Object('Bayroom'))
    remnants(Object("Remnants"))
    ceiling()
    fittings(Object('Canteen'))
    joinery(Object('Harvest'))
    settle()
    trivet()
    traces()
    serving_cart()
    fluted()
    always_warm()
    lamplighters()
    vestibule()

if __name__=='__main__':
    begin()
    parlour()
    finish('town/parlour')
