"""A long outdoor lunch in Windbell. Centimetres, Z up, -Y towards the
square. Each reservation moves an actual bentwood chair. The hem and
runner have rest lengths in the UVs to keep their checks square on folds.
The flowers, umbrella streamers and napkins are separately wind weighted.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from veranda import dot_blossom

# Masks in COLOR.a. Geometry is packed into one surface per moving part.
woodgrain=.12
painted=.21
enamel=.30
gilt=.385
gingham=.464
stripe=.53
muslin=.60
filling=.67
fruit=.751
awning=.822
petal=.914
wild=1.
deep='193f46'
tide='216966'
mist='4c9794'
walnut='6f3522'
fiddle='b66636'
butter='fbe2a1'
gold='e8a14b'
wheat='f3bf5e'
buff='ffedcd'
ivory='fff5db'
tomato='c03926'
melon='ed6040'
yellow='ffca40'
linen='fdedc5'
sky='8dd7d4'
fern='519650'
celery='bad954'

def brass(m,p,r=1.06,c=gold):
    m.paint(gilt).orb(p,(r,r,r),c,8,5)

def seam(m,pts,r,c,axis=Z,n=6):
    m.paint(muslin).tube(pts,r,c,n,axis=axis,ratio=.662)

def rest(m,rows,func,color,mask):
    m.paint(mask)
    prev=None
    for y in rows[1]:
        row=[]
        for x in rows[0]:
            p=func(x,y)
            c=color(p) if callable(color) else color
            row.append(m.pt(p,c,(.01*x,.01*y)))
        if prev is not None:m.bridge(prev,row,False)
        prev=row

def segment(a,b,n):
    return [mix(a,b,i/n) for i in range(n+1)]

def plank(m,p,d,c):
    m.paint(woodgrain).box(p,d,c,edge=min(1.03,min(d)*.232))
    x,y,z=p
    w,l,h=d
    for j in range(3):
        y0=y+l*(j*.227-.347)
        span=min(w*.28,l*3.71)
        x0=x+(.1 if j==1 else -.4)*w
        m.paint(woodgrain).tube([(x0+t*span,y0+.19*sin(t*4.+j),z+h*.5+.02) for t in [.0,.31,.73,1.]],
            [.024,.162,.117,.013],shade(c,.871 if j%2 else 1.123),4,axis=Y,ratio=.36)

def table():
    o=Object('Refectory')
    m=o.Picnic
    for s in (-1,1):
        for d in (-1,1):
            a=V((85.7*s,d*41.47,-7.03))
            b=V((83.87*s,d*30.71,66.01))
            p=a.lerp(b,.16)
            q=a.lerp(b,.94)
            m.paint(painted).tube([a,p,p+Z*1.31,p+Z*3.41,q,b],
                [3.47,3.61,4.06,3.546,3.874,5.01],tide,10,axis=Y)
            m.paint(gilt).line(a+Z*3.11,p,3.772,fiddle,10)
            m.line(p+Z*.53,p+Z*2.71,4.051,wheat,10)
            m.paint(painted).line(p+Z*3.79,p+Z*6.19,3.716,'388686',10)
            m.paint(painted).line(p+Z*22.3,V((52.66*s,22.82*d,67.1)),2.154,deep,9)
            brass(m,(89.71*s,38.26*d,22.51),1.23)
            brass(m,(89.42*s,35.41*d,32.17),.883)
        m.paint(painted).box((85.2*s,.0,21.11),(6.64,79.64,6.45),tide,edge=.913)
        m.box((84.6*s,.0,64.01),(7.61,83.91,11.33),deep,edge=.867)
        m.box((0.,35.73*s,64.99),(166.01,5.66,10.04),tide,edge=.719)
        m.paint(gilt).box((0.,38.56*s,62.61),(161.,.45,.743),gold,edge=.11)
        for j in range(-2,3): brass(m,(j*38.14,s*38.6,65.24),1.04)
    m.paint(painted).box((0.,0.,21.11),(181.3,6.,5.84),deep,edge=.739)
    m.paint(woodgrain).box((0.,.0,70.61),(247.,99.11,4.11),walnut,edge=1.747)
    for i in range(6):plank(m,(0,(i-2.5)*17.31,73.25),(253.61,17.29,4.09),[fiddle,'d6813f','bf7233'][i%3])
    for s in (-1,1):
        m.paint(gilt).box((.0,51.977*s,72.98),(250.21,.722,.987),gold,edge=.311)
        m.paint(woodgrain).box((126.62*s,.0,73.63),(2.526,103.744,3.291),oak,edge=.764)
    o.done()

def hanging(x,y):
    # Cast the linen over a rounded edge, keep the mitre at the corner.
    ex,ey=abs(x)-126.72,abs(y)-51.31
    a=max(ex,.0)
    b=max(ey,.0)
    s=max(a,b)
    spill=sqrt(a*a+b*b)
    angle=step(.0,3.069,s)
    fx=step(.0,11.,a)
    fy=step(.0,11.,b)
    u=x if ex<=.0 else copysign(126.72+min(1.39,ex*.626)+angle*(.81+.63*sin(.291*y))*fx,x)
    v=y if ey<=.0 else copysign(51.31+min(1.177,ey*.582)+angle*(.79+.736*cos(.392*x+.8))*fy,y)
    wave=.144*sin(.078*x+.41*y)*(.183+.815*angle)
    flap=max(fx,fy)
    ridge=.45*sin(.341*x-.278*y)*flap+.267*cos(.16*x+.071*y)*flap
    z=75.782+wave-spill*mix(.41,.965,angle)+ridge
    if a*b>.01:
        d=(a-b)/max(.001,s)
        u+=copysign(.18+2.88*flap*step(1.11,.0,abs(d)),x)
        v+=copysign(.41+1.97*flap*step(1.11,.0,abs(d)),y)
    return V((u,v,z))
def cloth():
    o=Object('Napery')
    m=o.Picnic
    dx=segment(-144.17,-129.63,7)+[-127.91,-126.38]+segment(-125.,125.,88)+[126.38,127.91]+segment(129.63,144.17,7)
    dy=segment(-72.18,-54.,8)+[-52.48,-51.18]+segment(-50.,50.,31)+[51.18,52.48]+segment(54.,72.18,8)
    rest(m,(dx,dy),hanging,'eda570',gingham)
    for s in (-1.,1.):
        for space,hue,w in [(.0,ivory,.632),(1.373,tomato,.431),(2.673,ivory,.317),(5.336,ivory,.424)]:
            seam(m,[hanging(x,s*(71.9-space))+Y*.285*s for x in dx],w,hue,axis=Y,n=5)
            seam(m,[hanging(s*(143.86-space),y)+X*.214*s for y in dy],w,hue,axis=X,n=5)
        for j in range(-22,23):
            m.paint(muslin)
            x=5.48*j
            p=hanging(x,71.71*s)+Y*s*.378
            m.tube([p+V((u,0.,.065*u*u-1.01+.612*cos(u*1.38))) for u in [-2.742,-1.36,0.,1.36,2.742]],
                   [.53,.492,.671,.492,.53],ivory,5,axis=Y,ratio=1.04)
            m.orb(p-Z*2.611,(.691,.526,.812),butter,6,4)
    def crochet(x,y):
        return hanging(x,y)+V((copysign(.34*step(125.,129.,abs(x)),x),.0,.263-.324*step(125.,136.,abs(x))))
    rest(m,(dx,segment(-14.,14.,10)),crochet,'ffe4a9',stripe)
    for s in (-1.,1.):
        for y,r,c in [(13.83,.414,buff),(12.71,.363,walnut),(11.86,.23,tomato),(10.18,.257,fiddle)]:
            seam(m,[crochet(x,s*y) for x in dx],r,c,Y,5)
    o.done()

def chair():
    # Bentwood bow and turned stiles. Facing local +Z in the engine.
    o=Object("Bowback")
    m=o.Picnic
    for side in (-1,1):
        for d in (-1,1):
            x=side*18.93
            start=V((side*23.17,d*21.84,-6.84))
            stop=V((x,d*16.21,40.19))
            m.paint(painted).tube([start.lerp(stop,t) for t in (.0,.219,.481,.721,.892,.918,.941,1.)],
              [1.533,1.647,1.94,1.893,1.947,2.361,2.31,2.641],tide,9,axis=Y)
            m.paint(gilt).line(start,start.lerp(stop,.205),1.87,gold,9)
            for y in (.238,.319,.836):
                m.paint(gilt).line(start.lerp(stop,y),start.lerp(stop,y+.038),2.074,butter,10)
        m.paint(painted).line((side*21.08,-18.33,16.),(side*21.08,19.71,16.),1.526,deep,9)
        m.line((-21.67,side*19.48,11.32),(21.67,side*19.48,11.32),1.31,tide,10)
        m.tube([(side*18.93,16.21,36.72),(side*19.8,19.431,54.27),(side*20.,22.73,70.44),(side*19.26,23.716,78.72)],
            [2.216,1.761,2.073,2.461],deep,10,3,axis=X)
        brass(m,(21.44*side,19.14,47.21),1.171)
    m.paint(woodgrain).rings([(38.27,21.61,20.21),(38.831,23.47,22.12),(41.12,23.41,22.16),(41.666,22.87,21.61)],fiddle,33,power=.55)
    m.paint(painted).rings([(36.03,19.672,17.71),(36.949,22.34,21.01),(38.616,23.55,22.13),(39.682,23.66,22.4)],tide,32,power=.53)
    for i in range(-3,4):
        x=i*5.31
        m.tube([(x,18.61,41.03),(x,20.11,52.577),(x,22.91,67.61),(x,24.,77.48)],
            [1.251,.874,1.076,1.811],mist if i%2 else tide,8,3,axis=Y)
    pts=[(22.*cos(t),22.77+2.14*sin(t),68.44+19.22*sin(t)) for t in segment(.0,pi,18)]
    m.tube(pts,2.231,tide,11,2,axis=Y)
    # A broad rail catches a stripe of light across its top.
    prev=None
    for x in segment(-20.49,20.49,17):
        t=x/20.49
        z=74.121+6.417*(1.-t*t)
        row=[]
        for j in range(15):
            a=-TAU*j/15.
            y=23.8-.924*t*t+1.497*signpow(cos(a),.592)
            q=z+4.13*signpow(sin(a),.592)
            row.append(m.pt((x,y,q),pigment('154c4a','53a391',step(-.91,.915,sin(a)))))
        if prev is not None:m.bridge(prev,row,True,True)
        else:m.close(row)
        prev=row
    m.close(prev,True)
    for s in [-1,1]:
        brass(m,(18.947*s,21.638,74.69),.771)
        brass(m,(18.947*s,24.342,74.69),.771)
    for s in [-1,1]:
        with o.at((0,23.761+s*1.641,80.62),.0 if s<0 else pi):
            m.paint(muslin)
            dot_blossom(m,O,3.521,-Y,X,Z,(ivory,gold),7)
            for j in (-1,1):
                m.tube([(j*3.291,0.,0.),(j*5.448,.0,.571),(j*7.997,.0,1.17)],[.061,.921,.066],celery,6,axis=Z,ratio=.24)
    o.done()

def cushion():
    o=Object("Cushion")
    m=o.Picnic
    def puff(p,t,k):
        r=max(abs(p.x),abs(p.y))
        bulge=.592*cos(7.*t)+.19*sin(15.*t)
        p.z+=bulge*step(11.,21.,r)
        for x in (-9.,9.):
            for y in (-7.44,7.44):
                p.z-=1.41*exp(-((x-p.x)**2+(y-p.y)**2)*.084)*step(.0,3.,p.z)
        return p
    m.paint(filling).rings([(.178,16.42,15.12),(.78,20.71,19.86),(2.671,22.85,21.11),(4.04,21.51,20.27),
                (5.,17.56,16.1),(5.611,12.2,10.89),(5.873,5.,5.)],yellow,40,3,.52,warp=puff,
        paint=lambda p,t,k:pigment('e46c21','ffdb57',.471+.21*sin(t*8.19)+.328*k))
    pts=[]
    for i in range(73):
        t=i*TAU/72.
        pts.append(puff(V((22.91*signpow(sin(t),.52),-21.27*signpow(cos(t),.52),2.679)),t,.39))
    seam(m,pts,.48,ivory)
    for x in (-9.,9.):
        for y in (-7.44,7.44):
            m.paint(muslin).orb((x,y,4.416),(1.21,1.19,.463),ivory,9,4)
    for s in (-1.,1.):
        with o.at((s*20.,21.,1.),s*.5):
            m.paint(muslin)
            m.hoop((0.,0.,1.),2.17,.67,yellow,16,5)
            for d in [-1.,1.]:
                m.tube([(0.,2.24,1.),(d*3.72,4.7,1.41),(d*5.861,5.,3.96),(d*1.34,1.563,1.)],
                       [.69,1.36,1.54,.44],yellow,7,3,axis=X,ratio=.281)
                m.tube([(.0,2.331,.911),(d*2.992,4.117,-2.23),(d*3.94,4.826,-6.31),(d*2.24,6.76,-9.11+d*2.529)],
                       [.763,1.27,1.48,1.72],gold,7,3,axis=X,ratio=.173)
    o.done()

def posy():
    # The little spray on the chairback stays readable under an occupant.
    o=Object('Garland')
    m=o.Picnic
    m.paint(painted)
    m.hoop((.0,26.29,78.),14.291,.916,fern,41,7,X,Z)
    for i in range(16):
        a=i*TAU/16.
        h=V((cos(a),0.,sin(a)))
        n=V((-sin(a),0.,cos(a)))
        p=V((.0,26.411,78.))+h*14.176
        m.paint(petal).tube([p,p-h*2.64+n*3.884,p-h*3.516+n*6.072],[.088,1.659,.08],
            celery if i%3 else fern,6,axis=h,ratio=.349)
        if i%2==0:
            dot_blossom(m,p+Y*.821,3.752 if i%4==0 else 2.74,Y,n,h,(buff if i%4==0 else melon,yellow),6)
    o.done()

def parasol():
    o=Object("Ombrelle")
    m=o.Picnic
    m.paint(painted).rings([(-7.1,29.46,29.46),(2.32,30.86,30.86),(5.,29.2,29.2),
       (6.31,26.68,26.68),(7.,19.81,19.81),(9.71,13.63,13.63),(10.61,7.,7.)],deep,31)
    m.paint(gilt).hoop((0,0,4.62),29.548,.63,gold,33,6)
    m.paint(woodgrain).line((0.,0.,.0),(0.,0.,294.4),3.165,'ba6d32',14)
    for z,w,h in [(10.,6.16,8.),(23.,4.494,3.34),(128.417,3.886,6.7),(208.,4.219,5.716),
                  (224.,6.11,10.),(281.47,5.41,5.11),(288.,7.83,5.44)]:
        m.paint(gilt).line((0.,.0,z),(0.,.0,z+h),w,gold,14)
        m.paint(painted).hoop((0.,.0,z+.317),w,.819,tide,15,6)
    m.paint(painted).line((0.,.0,124.),(6.49,.0,124.),2.43,deep,9)
    m.line((6.49,.0,126.),(6.49,0.,110.),1.471,deep,9)
    m.paint(woodgrain).line((5.48,.0,110.),(18.6,.0,110.),2.153,walnut,9)
    m.paint(gilt).orb((.0,.0,294.77),(7.71,7.71,6.871),wheat,21,9)
    m.paint(painted).orb((.0,.0,301.1),(3.881,3.881,4.28),tide,17,7)
    ribs=12
    def frame(i,t,u,hang=.0):
        a=(i+t)*TAU/ribs
        side=sin(pi*t)
        bulge=step(.0,.76,u)
        r=(151.276-4.779*side)*u
        z=290.-48.44*(u**1.569)+2.832*side*bulge
        r+=min(1.88,hang*7.)+.74*sin(9.*t)*hang
        z-=(11.68+8.361*sin(t*pi)**.699)*hang
        return V((r*cos(a),r*sin(a),z))
    for i in range(ribs):
        primary=tomato if i%2==0 else buff
        ribbon=butter if i%2==0 else gold
        prev=None
        m.paint(awning)
        for u,h in [(t,.0) for t in segment(.032,.986,13)]+[(1.,.0),(1.,.081),(1.,.26),(1.,.68),(1.,1.)]:
            row=[]
            for j in range(13):
                t=j/12
                q=frame(i,t,u,h)
                c=shade(primary,.833+.173*sin(pi*t)+.04*cos(21.*u+.333)-.075*h)
                row.append(m.pt(q,c,(u,t)))
            if prev is not None:
                m.bridge(prev,row,False,True)
                # Inside has its own softer light, and its own normals.
                inside=[]
                for side in [prev,row]:
                    ids=[]
                    for j in side:
                        xyz=V(m.v[j])*100.
                        xyz.z-=.361
                        ids.append(m.pt(xyz,shade(primary,.818),m.uv[j]))
                    inside.append(ids)
                m.bridge(*inside,False)
            prev=row
        for u,h,c,r in [(.903,.0,ribbon,1.108),(.932,.0,ribbon,.374),(.981,.0,buff,.806),(1.,1.,buff,1.201)]:
            strip=[frame(i,t,u,h)+Z*(.516-.6*h) for t in segment(0.,1.,16)]
            seam(m,strip,r,c,Z)
        rib=[frame(i,.0,t)-Z*1.684 for t in segment(.0,1.,12)]
        m.paint(woodgrain).tube(rib,[1.53-.672*t for t in segment(.0,1.,12)],'96522a',7,axis=Z)
        m.line((0.,0.,229.71),rib[6],1.11,walnut,8)
        brass(m,rib[-1],1.81)
        brass(m,rib[6],1.842)
        tip=frame(i,.0,1.,1.)
        m.paint(muslin).line(tip,tip-Z*5.52,.546,butter,7)
        m.paint(gilt).orb(tip-Z*4.91,(1.746,1.746,2.19),gold,9,5)
        m.paint(wild).tube([tip-Z*z for z in (5.,7.91,10.98,11.41)],[.616,1.426,2.833,3.14],
            sky if i%3==0 else wheat,8,axis=X)
    o.done()

def porcelain(m,r,profile,c,n=28):
    m.paint(enamel).rings([(z,r*x,r*x) for z,x in profile],c,n)
def setting():
    # Little apple plates facing down the place mat; local +Y looks
    # across the table. Keep the centre clear for tomorrow's pastries.
    o=Object("Service")
    m=o.Picnic
    m.paint(stripe)
    m.box((0,0,.235),(42.,31.68,.513),buff,edge=.221)
    for s in [-1,1]:
        for n,x in enumerate((17.11,18.491,19.02,20.61)):
            m.paint(muslin).box((x*s,0.,.51),(.873 if n==0 else .283,31.576,.197),tide if n<3 else gold,edge=.074)
        for j in range(-12,13):
            m.tube([(j*1.61,15.783*s,.31),(j*1.61-.064,16.68*s,.19),(j*1.61+.162,17.77*s,.167)],
                   [.282,.361,.311],ivory,4,axis=X,ratio=.652)
    with o.at((.0,.0,.521)):
        porcelain(m,12.354,[(.0,.412),(.12,.56),(.41,.67),(.981,.763),(2.29,.894),
           (2.931,.973),(3.48,1.),(3.58,.97),(3.171,.915),(2.83,.882),(1.29,.712),
           (1.191,.61)],lambda p:pigment('cbe2cc',ivory,step(.1,1.14,p.z)),36)
        for z,w,r,c in [(3.48,12.285,.243,tide),(3.19,11.322,.136,mist),(1.287,8.363,.091,gold)]:
            m.paint(enamel).hoop((.0,.0,z),w,r,c,42,6)
        for i in range(12):
            a=i*TAU/12.
            m.orb((10.73*sin(a),-10.73*cos(a),2.871),(.393,.284,.163),gold if i%3 else melon,6,4,(.0,.0,a))
        dot_blossom(m,Z*1.226,3.5,Z,X,Y,(mist,melon),6)
    # Polished tablespoon with an enamel inlay, a folded napkin and pie fork.
    with o.at((14.77,1.,.774),.042):
        m.paint(gilt).tube([(.0,-10.,.14),(.0,-9.81,.214),(.0,-8.36,.294),(.0,-2.714,.181),(.0,3.,.419),(.0,5.76,.876)],
           [.37,.867,1.09,.471,.386,.616],butter,8,axis=X,ratio=.457)
        m.paint(painted).orb((.0,-7.22,.519),(.49,2.4,.26),deep,6,4)
        m.paint(gilt).rings([(.06,.83,1.3,0.,7.124),(.51,1.71,2.68,0.,7.124),
         (1.109,1.976,3.07,0.,7.083),(1.06,1.761,2.741,0.,7.034),(.381,1.,1.547,.0,7.183)],butter,16)
    with o.at((-15.488,-.497,.562),.092):
        m.paint(muslin).box((.0,.0,.537),(7.344,23.46,1.111),tide,edge=.392)
        m.box((.431,-.461,1.06),(5.84,22.754,.557),mist,edge=.267)
        for i in [6.213,7.136,7.778]:
            m.box((.431,i,1.376),(5.931,.376,.06),butter,edge=.02)
        m.paint(gilt).tube([(.0,-10.,1.527),(.0,-9.21,1.611),(.0,-6.17,1.723),(.0,1.4,1.874),(.0,3.3,1.543),(.0,5.2,1.647)],
           [.539,1.04,.918,.287,.692,1.486],butter,7,2,axis=X,ratio=.41)
        for k in (-1,0,1):
            m.tube([(k*.78,4.791,1.683),(k*.897,6.9,1.96),(k*.73,10.6,2.281)],[.437,.34,.13],butter,6,axis=X,ratio=.57)
        brass(m,(.0,-8.283,2.013),.316,tomato)
    # Amber tea and a curling twist of peel.
    with o.at((14.877,17.694,.0),.46):
        porcelain(m,6.99,[(.0,.57),(.23,.77),(.87,.921),(1.67,1.),(1.811,.96),(.914,.67)],buff)
        m.hoop((.0,.0,1.743),6.908,.219,deep,22,6)
        porcelain(m,5.31,[(.919,.551),(1.23,.58),(1.92,.673),(3.07,.865),(4.32,.92),
                 (7.91,1.),(8.14,.93),(6.81,.902)],ivory)
        for z,r,w,c in [(1.22,3.03,.178,tide),(4.683,4.893,.235,tide),(7.97,5.229,.227,deep)]:
            m.paint(enamel).hoop((0.,0.,z),r,w,c,26,6)
        m.hoop((6.21,0.,5.61),2.237,.713,ivory,16,7,X,Z)
        m.paint(fruit).line((.0,.0,6.917),(.0,.0,7.327),4.962,'c15212',27)
        m.tube([(3.87*cos(t),3.87*sin(t),7.341) for t in segment(.2,1.91,9)],
            [.061,.21,.27,.289,.323,.392,.406,.342,.223,.01],buff,5,axis=Z,ratio=1.3)
        m.orb((.941,-1.,7.468),(2.4,1.92,.458),yellow,12,6,rot=(.0,.0,-.6))
        m.orb((1.131,-.951,7.54),(1.93,1.52,.464),butter,12,6,rot=(.0,.0,-.6))
    o.done()

def daisies():
    o=Object("Marigolds")
    m=o.Picnic
    porcelain(m,5.875,[(.0,.76),(.77,.89),(3.17,1.),(7.18,.98),(9.34,.77),(10.68,.416),
        (13.,.431),(13.68,.632),(14.112,.62),(14.27,.49),(9.168,.312)],mist)
    m.paint(enamel).hoop((5.22,.0,8.3),3.34,.881,tide,16,7,X,Z)
    for z,r,w,c in [(1.23,5.201,.43,tide),(6.761,5.753,.33,buff),(7.451,5.67,.13,buff),(14.,3.51,.351,gold)]:
        m.hoop((0.,0.,z),r,w,c,25,6)
    for i in range(7):
        with o.at((0.,0.,4.1),i*TAU/7):
            dot_blossom(m,-Y*5.827,1.27,-Y,X,Z,(butter,melon),5)
    for i in range(13):
        a=i*2.4
        d=X*sin(a)-Y*cos(a)
        s=Y*sin(a)+X*cos(a)
        r=10.424*sqrt(i/12)
        tip=d*r+Z*(31.-i*.64+2.1*cos(i*1.619))
        base=Z*12+d*1.027
        m.paint(petal).tube([base,base.lerp(tip,.63)-d*1.011,tip],[.341,.27,.218],fern,6,2,axis=s)
        for j in (-1.,1.):
            p=base.lerp(tip,.316+.103*j)
            m.tube([p,p+s*j*2.457+d*2.3+Z*3.,p+s*3.971*j+d*3.3+Z*4.169],[.096,1.488,.153],
                [fern,celery,'98bb55'][i%3],6,2,axis=Z,ratio=.181)
        norm=(Z*(14.-i*.89)+r*d).normalized()
        dot_blossom(m,tip,3.81 if i%3 else 2.791,norm,s,norm.cross(s),
           (ivory if i%3 else melon,yellow if i%3 else butter),7)
    o.done()

def card():
    # A-frame. The blackboard bears yesterday's promise of tea outside.
    # The same chalk sketch is drawn on the back for the walk from the pier.
    o=Object("LunchSign")
    m=o.Picnic
    for s in (-1.,1.):
        with o.at((0.,-1.22*s,81.),(-.257,.0,.0 if s>0 else pi)):
            for i in (-1.,1.):
                m.paint(woodgrain).box((26.217*i,.0,-42.91),(4.161,3.104,93.241),soft,edge=.72)
                m.paint(painted)
                m.box((26.217*i,.0,-80.41),(4.394,3.72,14.154),tide,edge=.42)
                m.paint(gilt).box((26.217*i,.0,-74.847),(4.574,3.94,.919),gold,edge=.267)
            for z in (-4.,-62.):
                m.paint(woodgrain).box((.0,.0,z),(54.92,3.56,5.498),cedar,edge=.461)
                for i in (-1.,1.):brass(m,(25.713*i,-1.467,z),1.14)
            m.paint(painted).box((.0,.09,-33.),(49.63,2.996,54.06),'254743',edge=.39)
            m.paint(woodgrain).box((0.,-1.92,-61.91),(52.,6.,2.89),fiddle,edge=.67)
            m.paint(muslin).line((12.,-3.21,-59.993),(18.7,-4.16,-59.993),.61,buff,8)
            def chalk(pts,w=.593,c=ivory):
                m.paint(muslin).tube([(x,-1.681,z) for x,z in pts],w,c,7,axis=Y,ratio=.372)
            for i in (-1.,1.):
                chalk([(i*21.,-56.),(i*21.,-16.),(i*18.,-10.),(i*10.,-10.)],.42)
            chalk([(-14.,-27.),(-12.,-23.),(-8.,-19.),(-.2,-17.),(6.,-17.),(10.,-19.),(16.,-24.)],.91,butter)
            chalk([(-14.,-27.),(-10.,-28.),(-6.,-26.),(-2.,-28.),(2.,-25.),(6.,-27.),(10.,-24.),(13.,-25.),(16.,-24.)],.797)
            chalk([(1.,-15.),(2.6,-32.)],.61)
            chalk([(-8.,-32.),(11.,-32.),(11.,-34.),(-8.,-34.),(-8.,-32.)],.837,butter)
            for i in (-1.,1.):
                chalk([(1.6+i*6.,-34.),(1.6+i*6.,-41.)],.613,butter)
                chalk([(14.*i,-31.),(14.*i,-36.),(9.*i,-36.),(9.*i,-41.),(9.*i,-36.),(14.*i,-36.),(14.*i,-41.)])
            chalk([(-14.,-47.),(16.,-47.)],.5)
            for i in range(4):
                dot_blossom(m,V(((i-1.5)*8.4,-1.663,-53.67)),3.27,-Y,X,Z,(melon if i==3 else buff,gold),5)
    m.paint(gilt).line((-23.,.0,80.8),(23.,.0,80.8),2.7,wheat,11)
    m.paint(painted).hoop((.0,.0,82.71),8.279,1.292,deep,19,6,X,Z)
    for x in (-28.,28.):
        m.paint(gilt).line((x,-15.1,27.64),(x,15.16,27.64),.97,gold,8)
    o.done()

def badges():
    # Each holiday contributes one patch. They are physical embroidery,
    # not a set of checkmarks permanently overlaid on the screen.
    for k in range(5):
        o=Object("Sampler"+str(k))
        m=o.Picnic
        c=[tide,'ca4623','e4922f',deep,'63435e'][k]
        m.paint(muslin).line((0.,.18,0.),(0.,-.29,0.),8.11,c,31)
        m.hoop((0.,-.34,0.),8.09,.447,ivory,34,6,X,Z)
        m.hoop((0.,-.34,0.),7.61,.181,gold,34,5,X,Z)
        for j in range(22):
            a=j*TAU/22
            m.line((7.08*cos(a),-.36,7.08*sin(a)),(7.08*cos(a+.161),-.36,7.08*sin(a+.161)),.18,butter,5)
        def chain(coords,r=.391,color=ivory,depth=-.47):
            m.tube([(x,depth,z) for x,z in coords],r,color,7,axis=Y,ratio=.531)
        def knot(x,z,r,color):
            m.orb((x,-.491,z),(r,.317,r),color,10,5)
        if k==0:
            chain([(-4.,-.33),(-2.33,-2.1),(3.,-1.88),(4.66,-.33),(-4.,-.33)],.771,wheat)
            chain([(-.69,-.33),(-.69,5.17)],.481)
            chain([(0.,1.11),(3.31,1.11),(-.431,4.26),(-.431,1.29),(1.46,1.56)],.625)
            chain([(-4.,-3.03),(-2.,-3.91),(.0,-3.176),(2.,-3.839),(4.,-3.03)],.361,sky)
        if k==1:
            # An envelope hanging from the first pilot's flag.
            m.box((.0,-.467,-.181),(9.58,.436,6.891),ivory,edge=.213)
            for i in (-1.,1.):
                chain([(4.59*i,2.939),(.0,-.631),(4.59*-i,2.939)],.349,tide,-.811)
                chain([(i*4.59,-3.14),(i*1.529,-.0)],.28,tide,-.811)
            m.orb((0.,-1.,-.381),(1.343,.422,1.343),tomato,10,6)
        if k==2:
            dot_blossom(m,-Y*.644,5.682,-Y,X,Z,(ivory,'de3817'),5)
            knot(-3.,3.27,.912,celery)
            knot(3.47,2.79,.573,yellow)
        if k==3:
            # An apron full of fruit.
            m.hoop((.0,-.411,-.319),4.811,.621,wheat,21,6,X,Z)
            for x,z,r,c in [(-2.,.69,1.917,melon),(.0,2.416,1.779,celery),(2.12,.683,1.823,gold)]:knot(x,z,r,c)
            for i in range(5):
                w=5.226-.592*i
                chain([(-w,-.0-i),(w,-.0-i)],.731,butter if i%2 else wheat,-.797)
        if k==4:
            m.orb((0.,-.471,.41),(4.,.871,3.76),melon,13,6)
            for i in (-1.,.0,1.):
                chain([(i*1.31,4.),(i*2.18,.411),(i*1.31,-3.066)],.35,yellow,-1.339)
            chain([(-2.,4.19),(2.,4.19)],.74,butter,-1.226)
            chain([(-2.,-3.361),(2.,-3.361)],.581,butter,-1.226)
            chain([(.0,-3.894),(.0,-5.411)],.63,wheat)
        o.done()

if __name__=="__main__":
    begin()
    table()
    cloth()
    chair()
    cushion()
    posy()
    parasol()
    setting()
    daisies()
    card()
    badges()
    finish("props/terrace")
