"""Four changes of clothes for the Windbell storefront.

The face of each sign is built at the centre of the name board.
The original brush lettering, sash and opening ropes stay in place.
The valances are sewn around the same pair of roller bars as the red
awning. Each travelling charm hangs by its own hook at local zero.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from veranda import dot_blossom

GOLD='f7bd56'
HONEY='e58b2e'
BRONZE='aa5328'
BONE='fff0b4'
WHITE='fffbd9'
INK='273140'
DARK='332427'
MOSS='557342'
PINE='126157'
LIME='a3ba46'
JADE='458760'
PEACH='f46d7d'
BERRY='a33243'
BLOSSOM='ffb0bf'
ICE='b9f5d8'
MARINE='204366'
SEAGLASS='49bfc4'
MANGO='ffcc34'
SKY='4472ab'
NIGHT='293264'
LILAC='7979cd'

# alternating roll, canvas binding, painted sign, trim and bright thread
PALETTES=[
    None,
    ('ff928f','ffe9c4','c54855','923d49','fdd385','fffad8'),
    ('2786ac','ffefd0','173d6c','1c5570','52c9c2','fff5b9'),
    ('ffb12e','ffdf6b','538556','365e4c','ffb833','ffe285'),
    ('314482','6a70b1','263262','29334f','ed9d33','ffdf87')
]

def leaf(m,p,q,width,col=JADE):
    a,b=V(p),V(q)
    bend=(b-a).length*.115
    m.tube([a,mix(a,b,.23)-Y*bend*.74,mix(a,b,.56)-Y*bend,mix(a,b,.83)-Y*bend*.68,b],
           [.12*width,width*.81,width,width*.71,.014],col,5,axis=(b-a).cross(Y).normalized(),ratio=.284)
    m.line(a,mix(a,b,.487)-Y*bend*1.49,width*.077,shade(col,1.34),5)

def star(m,v,r,col,turn=0.,points=5):
    p=V(v)
    ring=[]
    a=m.pt(p-Y*(r*.284),shade(col,1.14))
    b=m.pt(p+Y*(r*.143),shade(col,.79))
    for i in range(points*2):
        theta=turn+pi*i/points
        d=sin(theta)*X+cos(theta)*Z
        ring.append(m.pt(p+d*(r if not i%2 else r*.492),shade(col,1. if i%2 else .953)))
    for i,k in enumerate(ring):
        m.close([ring[i-1],a,k])
        m.close([ring[i-1],k,b])

def crescent(m,v,r,c,tilt=.277):
    p=V(v)
    def arc(t):
        a=tilt+pi*.5+t*pi
        q=V((cos(a),.0,sin(a)))
        return p+r*q
    m.tube([arc(i/18.) for i in range(19)],[r*(.014+.413*sin(pi*i/18.)**.84) for i in range(19)],c,
           n=9,axis=Y,ratio=1.33)

def bloom(m,v,r,col=WHITE,heart=HONEY):
    p=V(v)
    for j in range(5):
        a=j*TAU/5.+.069
        radial=X*sin(a)+Z*cos(a)
        trans=X*cos(a)-Z*sin(a)
        # Two lobes, a small valley and a pale leading rim.
        for t in (-1,1):
            m.tube([p-Y*.058*r,p+(radial*.585+trans*.091*t)*r-Y*.026*r,
                    p+(radial*.827+trans*.158*t)*r-Y*.086*r,
                    p+(radial*.994+trans*.136*t)*r-Y*.153*r],
                   [r*.078,r*.262,r*.219,r*.079],col,5,axis=trans,ratio=.388)
        m.line(p-Y*(r*.124),p+(radial*.566-Y*.149)*r,r*.033,shade(col,.756),5)
        m.orb(p+radial*.373*r-Y*.235*r,r*.067,WHITE,6,4)
    m.orb(p-Y*.196*r,(r*.226,r*.124,r*.226),heart,11,5)
    m.orb(p+Z*.057*r-Y*.311*r,r*.083,BONE,7,4)

def sunflower(m,v,r,turn=.146):
    p=V(v)
    for layer in range(2):
        for i in range(13):
            a=i*TAU/13.+layer*.235+turn
            ray=X*sin(a)+Z*cos(a)
            side=X*cos(a)-Z*sin(a)
            d=r*(1.021-.104*layer+.073*sin(4*i+layer*.68))
            m.tube([p+ray*.27*d,p+ray*.562*d-Y*.023*r,p+ray*.782*d-Y*.118*r,p+ray*d-Y*.131*r],
                [r*.03,r*.121,r*.15,r*.012],('ef8e1b' if layer==0 else ('ffca19' if i%2 else 'ffd944')),
                6,axis=side,ratio=.438)
        p-=Y*r*.071
    m.orb(p,(r*.429,r*.154,r*.435),'8c3b26',14,7)
    for j in range(21):
        a=j*2.4
        d=sqrt((j+.74)/21)*r*.378
        m.orb(p-Y*(r*.173-.082*d)-Z*cos(a)*d+X*sin(a)*d,r*.052,('5a2922' if j%3 else 'd0651d'),6,4)

def shell(m,v,r,c=WHITE):
    p=V(v)
    rim=[]
    for j in range(7):
        a=(j-3)*.366
        ray=X*sin(a)+Z*cos(a)
        q=p+ray*r
        tip=p-Z*(r*.618)
        m.tube([tip,p.lerp(q,.244)-Y*(r*.104),p.lerp(q,.736)-Y*(r*.071),q],
               [r*.09,r*.172,r*.202,r*.131],shade(c,1. if j%2 else .891),6,
               axis=X*cos(a)-Z*sin(a),ratio=.68)
        rim.append(q)
    m.orb(p-Z*(r*.481)-Y*(r*.08),(r*.358,r*.117,r*.198),GOLD,10,5)
    m.orb(p-Z*(r*.291)-Y*(r*.312),r*.14,WHITE,9,6)

def gull(m,p,r,c):
    q=V(p)
    for s in (-1,1):
        m.tube([q-X*(s*.053*r),q+V((s*.237,0.,.214))*r,q+V((s*.562,0.,.31))*r,q+X*s*r+Z*.209*r],
              [r*.076,r*.126,r*.083,r*.014],c,5,2,axis=Y,ratio=1.18)

def seam(m,k,p,sz,alt=False):
    if k==1:dot_blossom(m,V(p),sz,-Y,Z,X,(PEACH if alt else WHITE,GOLD))
    if k==2:gull(m,p,sz*1.42,MARINE if alt else WHITE)
    if k==3:dot_blossom(m,V(p),sz,-Y,Z,X,(PINE if alt else WHITE,'9b4233'),8)
    if k==4:star(m,p,sz,GOLD if alt else WHITE,.28)

def cloth(k):
    a,b,cord,board,frame,thread=PALETTES[k]
    o=Object('Blind'+str(k))
    m=o.Cloth
    n=13
    for j in range(n):
        c=a if j%2==0 else b
        x=(j-n/2)*29.
        # Round, overlapping panels with the cords held taut.
        def ridge(u):
            return 2.7*sin(pi*u)
        m.paint(.891)
        path=[(0.,.0),(-29.,-1.),(-65.,-7.),(-92.,-16.),(-118.,-27.),(-142.,-43.)]
        rows=[[(x+29.*i/12.,y,z+ridge(i/12.)) for i in range(13)] for y,z in path]
        m.cloth(rows,c,reverse=True)
        if k==4:
            # Little embroidered constellations on the rolled roof.
            for row in (2,4):
                u=.326+.393*((row//2+j)%2)
                y,z=path[row]
                with o.at((x+29*u,y,z+ridge(u)+.541),(-pi*.5+.31,0.,.097)):
                    star(m,(0.,0.,0.),(3.1 if row==2 else 4.31),thread,.22,4)
        if k in [1,2,3]:
            for t in (.071,.919):
                for i in range(5):
                    p,q=path[i:i+2]
                    m.line((x+29.*t,p[0],p[1]+ridge(t)+.29),(x+29.*t,q[0],q[1]+ridge(t)+.29),
                           .229,shade(c,.824),5)
        def skirt(u,f):
            if k==4:h=12.+11.88*(1.-abs(2.*u-1.))
            elif k==3:h=13.73+9.38*sin(pi*u)**.69
            else:h=14.+9.66*sin(pi*u)
            return V((x+29.*u,-142.-f*6.41,-43.-f*h+ridge(u)*(1.-f)))
        m.paint(.891)
        for v,w,colour in [(0.,.682,c),(.682,.735,shade(c,.69)),(.735,.815,c),(.815,1.,cord)]:
            m.cloth([[skirt(i/12.,t) for i in range(13)] for t in (v,w)],colour,reverse=True)
        seam(m,k,(x+14.5,-146.49,-51.37),5.627,j%2)
        for d in range(5):
            u=(d+.231)/5.
            m.line(skirt(u,.913)-Y*.431,skirt(u+.087,.913)-Y*.431,.265,thread,5)
    m.paint()
    o.done()

def plaque(o,k):
    a,b,cord,c,trim,thread=PALETTES[k]
    m=o.Frame
    # Leave the central 220 cm clear for the sign painter.
    m.box((0.,1.23,-1.),(324.,2.13,58.),c,edge=.841)
    for s in [-1,1]:
        m.line((s*157.,-.12,22.54),(s*157.,-.12,-23.56),1.24,trim,7)
        m.line((-157.,-.12,s*24.82-1.),(157.,-.12,s*24.82-1.),1.53,trim,7)
        for j in range(25):
            x=-144.+j*11.84
            m.line((x,-1.72,s*24.79-1.),(x+4.09,-1.72,s*24.79-1.),.474,thread,6)
        for sign in [-1.,1.]:
            m.orb((s*153.,-1.,sign*21.37-1.),2.16,thread,7,4)
        # A cord strung from each corner up to the porthole surround.
        p=V((169.*s,5.,49.))
        q=V((29.*s,46.,103.))
        m.line(p+Y*63.,p,1.41,oak)
        m.line(q+Y*19.,q,1.34,oak)
        m.orb(p,3.29,GOLD,8,5)
        def cordline(t):
            return p.lerp(q,t)-Z*22.8*sin(t*pi)
        m.tube([cordline(j/24.) for j in range(25)],.984,cedar,6)
        for j in range(6):
            t=.107+.1491*j
            v=cordline(t)
            if k==4:
                length=5.7+10.42*(j%2)
                m.line(v,v-Z*length,.451,GOLD,6)
                star(o.Glow,v-Z*(length+4.6),8.41 if j%2 else 5.47,thread,s*j*.22)
                o.Glow.orb(v,2.43,'ffdf86',7,4)
            elif k==2 or j%2==0:
                p1=cordline(t-.0419)
                p2=cordline(t+.0419)
                flag=o.Cloth
                colour=[a,cord,b,'e45137' if k==2 else thread][j%4]
                rows=[]
                for r in (0.,.43,.807,.999):
                    mid=v-Z*(r*17.9)+Y*(1.31*sin(pi*r))
                    u=(p2-p1)*.5*(1.-r)
                    rows.append([mid-u,mid+Y*sin(r*2.99),mid+u])
                flag.paint(.831).cloth(rows,colour,reverse=True)
                flag.paint()
            else:
                m.line(v,v-Z*8.,.51,wood)
                seam(m,k,v-Z*11.,6.6)
    # A stepped wooden badge sits at the foot of the service window.
    # The lower deck is almost flush with the till's vertical panels.
    with o.at((.0,11.7,-267.)):
        m.box((.0,.0,.0),(305.,6.,55.),c,edge=2.1)
        for s in (-1,1):
            m.line((-144.,-3.9,s*21.54),(144.,-3.9,s*21.54),1.43,trim,7)
            for j in range(2):
                x=(63.31+j*59.32)*s
                with o.at((x,-4.,0.)):
                    seam(m,k,(.0,-1.,.0),10.,j%2)
            for h in [-1.,1.]:
                m.orb((s*141.,-4.,h*17.),2.17,thread,8,5)
        m.hoop((.0,-4.,.0),22.41,2.1,thread,30,6,X,Z)
        m.line((.0,-4.,.0),(.0,-6.,.0),20.85,cord,30)
        m.line((.0,-6.,.0),(.0,-7.,.0),19.37,c,30)
        if k==1:bloom(m,V((.0,-8.,.0)),16.4,BLOSSOM)
        elif k==2:shell(m,(.0,-7.,-1.),16.61,WHITE)
        elif k==3:sunflower(m,(.0,-8.,.0),16.)
        else:
            crescent(m,(.0,-13.,0.),10.33,GOLD,.18)
            star(o.Glow,(6.,-8.,0.),8.26,thread,.371)

def bough(o,s):
    m=o.Frame
    # A bent branch reaches out over the edge of the chalkboard.
    def v(a,b,z):return V((s*a,b,z))
    m.tube([v(169.,-4.,-29.),v(173.,-7.,6.),v(155.,-6.,31.),v(136.,-4.,39.),v(96.,-2.,39.5)],
           [3.46,3.32,2.66,1.98,.526],oak,8,2)
    m.tube([v(157.,-5.,28.),v(174.,-5.,45.),v(181.,-4.,63.)],[2.48,1.67,.327],wood,7,2)
    clusters=[(174,49,12),(155,32,17.44),(128,37,11.9),(103,40,7.74),
              (173,9,14.24),(166,-18,9.6)]
    for j,(x,h,r) in enumerate(clusters):
        p=v(x,-8.-j%2,h)
        for a in [-.78,1.012]:
            leaf(m,p,p+v(sin(a),-.105,cos(a))*r*1.723,r*.446,LIME if j%2 else JADE)
        bloom(m,p-Y*3.,r,[WHITE,BLOSSOM,PEACH][j%3])
    m.hoop(v(126,-4.,.0),12.2,.846,GOLD,18,5,X,Z)
    dot_blossom(m,v(126,-6.,.0),9.7,-Y,Z,X,(WHITE,GOLD))

def life_ring(o,s):
    m=o.Frame
    v=V((157.*s,-8.,24.6))
    # Old aerial rope, eight bands on the life buoy, small brass anchor.
    m.tube([(177.*s,-5.,-23.),(176.*s,-7.,21.),(146.*s,-6.,40.),(97.*s,-3.,39.)],
           2.08,GOLD,8,3)
    m.hoop(v,22.,1.26,BONE,24,5,X,Z)
    m.hoop(v,15.65,4.99,WHITE,26,9,X,Z)
    for i in range(4):
        def off(a):return v+(X*sin(a)+Z*cos(a))*15.65
        t=pi*(.233+.5*i)
        m.tube([off(t+a*.129) for a in range(-2,3)],5.36,'ed593e',9,axis=Y)
        m.line(off(t),v+(off(t)-v)*1.416,1.49,BERRY,6)
    m.line(v+Z*6.-Y*2.,v-Z*6.-Y*2.,1.32,GOLD,7)
    m.line(v+X*3.9+Z*2.-Y*2.,v-X*3.9+Z*2.-Y*2.,1.17,GOLD,6)
    m.tube([v+X*6.-Z*2.-Y*2.,v-X*.01-Z*6.-Y*2.,v-X*6.-Z*2.-Y*2.],1.315,GOLD,6,4)
    shell(m,(161.*s,-5.,-13.),11.67,'ffd7a6')
    star(m,(132.*s,-8.,-12.),10.449,'ff6c47',-.417*s)
    gull(m,(111.*s,-4.,37.),15.72,WHITE)
    gull(m,(125.*s,-4.,49.),9.36,WHITE)

def field(o,s):
    m=o.Frame
    point=V((155*s,-6.,29.))
    for j in range(9):
        a=TAU*j/9.
        p=point+V((29.*sin(a),-4.,29.*cos(a)))
        leaf(m,point,p,6.7,LIME if j%2==0 else JADE)
    m.tube([(175.*s,-6.,-22.),(176.*s,-6.,7.),(155.*s,-6.,29.),(127.*s,-5.,38.),(88.*s,-5.,39.)],
           [3.,2.94,2.88,2.13,.23],MOSS,7,3)
    sunflower(m,point-Y*7.,23.7,.36*s)
    for x,h,r in [(177.,-6.,14.),(112.,40.,12.96)]:
        p=V((x*s,-9.,h))
        for sx in [-1,1]:
            leaf(m,p,p+V((sx*r*1.34,-1.,r*1.461)),r*.491,MOSS)
        sunflower(m,p-Y*5.,r,.22*s)
    for x,z in [(134.,-16.),(148.,-9.),(148.,-23.)]:
        p=V((s*x,-3.,z))
        m.line(p+Y*4.,p,9.36,GOLD,6)
        m.line(p,p-Y*2.,7.4,HONEY,6)

def stars(o,s):
    m=o.Frame
    p=V((158.*s,-7.,28.))
    # A crescent of gilt wood flanks a miniature constellation.
    if s<0.:
        crescent(o.Glow,p-Y*4.,17.71,'ffe982',.48)
        star(o.Glow,p+X*6.-Z*.621,11.62,'ffe095',.35)
    else:
        star(o.Glow,p,25.91,'ffdb62',-.236)
        star(m,p-11.*Y,14.37,'ff9d26',-.236)
        star(o.Glow,p-18.*Y,8.12,'fff6ad',-.236)
    m.tube([(174.*s,-4.,-26.),(179.*s,-8.,7.),(164.*s,-7.,27.),(139.*s,-7.,39.),(89.*s,-4.,41.)],
           1.233,GOLD,7,3)
    for j,(x,h,r) in enumerate([(128,38,9.27),(176,-11,12.9),(143,-16,5.81),(97,40,6.31)]):
        star(o.Glow,(x*s,-7.,h),r,WHITE if j%2 else 'ffd951',.61*s*j,5 if j%2 else 4)
    for j in range(8):
        m.orb((s*(123.+23.*sin(6.38*j)), -6.,37.+6.*cos(j*1.26)),1.83,thread_color(j),7,4)
def thread_color(j):
    return GOLD if j%3 else WHITE

def charm(k):
    o=Object('Chime'+str(k))
    m=o.Held
    m.hoop((.0,.0,-2.),2.43,.518,BRONZE,12,5,X,Z)
    m.line((.0,.0,-3.),(.0,.0,-14.),.588,wood,7)
    m.orb((.0,.0,-9.78),1.9,PALETTES[k][0],8,5)
    p=V((.0,.0,-21.))
    if k==1:
        bloom(m,p,9.239,BLOSSOM)
    elif k==2:
        shell(m,p,9.543,'f7e5c0')
    elif k==3:
        sunflower(m,p,10.61)
    else:
        star(o.Glow,p,11.38,GOLD,.0)
        star(m,p-Y*3.27,6.87,BONE,.0)
    m.line((.0,1.,-20.),(.0,.0,-34.),.477,BRONZE,6)
    m.orb((0,0,-33.21),1.159,GOLD,6,4)
    o.done()

if __name__=='__main__':
    begin()
    for k in range(1,5):
        cloth(k)
        charm(k)
        prop=Object('Fascia'+str(k))
        plaque(prop,k)
        for sign in [-1.,1.]:
            [None,bough,life_ring,field,stars][k](prop,sign)
        prop.done()
    finish('props/festoons')
