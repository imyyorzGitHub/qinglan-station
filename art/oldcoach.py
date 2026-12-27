"""First ride. Five jointed dolls on a wind-up seaside railway.
The seat sockets and head pivots are shared with the in-game railway.
All measurements are in cm. The warm stain, brass, chalk, upholstery
and varnish masks use vertex alpha, the glTF geometry stays opaque.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from bellcat import die
BROWN='583327'
COCOA='341e25'
WOOD='ae5d34'
OAK='7c402c'
SAND='efb85e'
MILK='fae6ac'
CREAM='ffefce'
DUST='d79860'
TEAL='08645f'
MINT='48bea4'
PATINA='143d42'
DEEP='0b2834'
RUBY='bf3522'
TOMATO='ea5433'
WINE='792426'
BRONZE='a05b22'
GOLD='edab42'
GILT='ffd775'
PEARL='fff8e1'
SKY='5899ae'
CITY='2f757f'
AZURE='305681'
NAVY='1b385d'
PLUM='933950'
WHISKERS='482a21'
ROSE='e27c59'
LEAF='548257'
FOREST='2a5742'
# Surface variants on one mesh.
TIMBER=.13
GLASS=.31
METAL=.48
FABRIC=.64
MATTE=.821
LACQUER=1.
FLESH=['f4bb8b','f1ab7a','f5bd8d','cd895e','f7bc84']
HAIR=['b9a497','183036','572521','492920','632c20']
HIGHLIGHT=['e5d1b1','385352','883e2d','70412d','923d22']
CLOTH=[PLUM,'50735b',NAVY,'e8dec6',TEAL]
HEIGHT=[.973,1.,1.,1.,.868]
NAMES=['Lin','Gu','Lan','Tao','Man']

def point(x,z,d):
    return (x,-d,z)
def oval(m,x,z,d,w,h,c,t=.055,n=15):
    m.orb(point(x,z,d),(w,t,h),c,n,max(5,int(n*.5)))
def edge(m,pts,d,c,r,n=6,res=3):
    m.tube([point(x,z,d) for x,z in pts],r,c,n,res,axis=Y)
def disc(m,x,z,d,r,c,t=.092,n=18):
    m.line(point(x,z,d-t*.5),point(x,z,d+t*.5),r,c,n)
def brass(m,x,z,d,r=.134):
    old=m.flag
    m.paint(METAL)
    oval(m,x,z,d,r,r,BRONZE,r*.52,11)
    oval(m,x,z+.016,d+r*.27,r*.834,r*.816,GILT,r*.399,12)
    m.paint(old)
def petal(m,x,h,d,rad,c=CREAM,pips=6):
    old=m.flag
    m.paint(FABRIC)
    for i in range(pips):
        a=i*TAU/pips
        m.orb((x+.592*rad*sin(a),-d,h+.592*rad*cos(a)),(.253*rad,.147*rad,.452*rad),c,10,6,rot=(.0,a,.0))
    m.paint(METAL)
    oval(m,x,h,d+.127*rad,.337*rad,.342*rad,GOLD,.247*rad,11)
    m.paint(old)
def freckles(m,s,x,z,d,c):
    for i in range(3):
        oval(m,(x+(i-1)*.153)*s,z+.047*(i%2),d,.028,.031,c,.021,7)

def face(o,j):
    m=o.Doll.paint(MATTE)
    man=j==4
    old=j==0
    tao=j==3
    lady=j in (0,2,4)
    skin=FLESH[j]
    crown=HAIR[j]
    gleam=HIGHLIGHT[j]
    w=2.465 if tao else 2.27
    z=2.116
    # Tilted, hand-painted cheeks and a biscuit complexion. Give the
    # nose and cheek paint a little thickness for the edge-on view.
    m.orb((.0,.0,z),(w,2.059,2.094),skin,28,16,tilt=.893,
          grad=lambda p,t,a:pigment(shade(skin,.794),skin,.371+.61*step(-1.33,-.551,a)))
    for s in (-1.,1.):
        m.orb((s*w*.967,.0,1.741),(.344,.391,.46),skin,13,8)
        m.orb((s*w*.989,-.21,1.747),(.212,.169,.25),pigment(skin,ROSE,.718),10,6)
        if j==2:
            m.paint(METAL)
            m.orb((s*w*.989,-.25,1.44),(.17,.138,.162),GOLD,12,7)
            m.paint(MATTE)
    # Face coordinates on the rounded, turned stock.
    def depth(x,h):
        d=abs(h-z)/2.094
        return 2.059*sqrt(max(.012,pow(max(.0,1.-pow(d,2./.893)),.893)-(x/w)**2))
    for s in (-1.,1.):
        ex=s*.901
        eh=1.842 if not tao else 1.982
        d=depth(ex,eh)
        h=.414 if man else .323 if lady else .299
        # On a curved face the pigment follows the tangent rather
        # than projecting like a pair of glass beads.
        turn=s*.362
        with o.at((ex,-d,eh),turn):
            m.paint(MATTE)
            m.orb((s*.332,.009,-.451),(.337,.067,.163),pigment(ROSE,skin,.27),18,9,(.219,-.102*s,.166*s))
            if lady:
                for k in range(3):
                    dot_x=s*(.241+.112*k)
                    dot_z=-.491+.043*k
                    m.line((dot_x,-.06,dot_z),(dot_x+.046*s,-.061,dot_z+.111),.021,'da7146',6)
            m.paint(GLASS)
            oval(m,.0,.006,-.009,.251,h+.007,COCOA,.076,17)
            oval(m,.0,-h*.197,.027,.201,h*.813,'4b2923',.063,15)
            oval(m,.0,-h*.632,.086,.126,h*.218,'994b29',.027,10)
            oval(m,-.067,h*.382,.091,.084,.096,PEARL,.029,10)
            if lady:
                oval(m,.081,-h*.29,.098,.037,.043,MILK,.019,7)
                edge(m,[(-s*.177,h*.752),(-s*.061,h*.933),(s*.112,h*.911),(s*.227,h*.613),(s*.361,h*.763)],.043,COCOA,[.024,.043,.044,.039,.009])
        m.paint(TIMBER)
        # Expressive tapered brows.
        p=[(s*x,-depth(x,h)-.043,h) for x,h in [(.623,eh+.647),(.859,eh+.773),(1.142,eh+.769),(1.374,eh+.648)]]
        m.tube(p,[.028,.058 if lady else .091,.056 if lady else .089,.018],crown,7,3,axis=Y)
    m.paint(MATTE)
    oval(m,.0,1.469,2.022,.297 if tao else .134,.244 if tao else .108,pigment(skin,ROSE,.37),.239 if tao else .117)
    if not tao:
        smile=[(-.424,1.042),(-.276,.949),(-.06,.893),(.132,.918),(.349,1.051)]
        m.tube([(x,-depth(x,h)-.027,h) for x,h in smile],[.017,.048,.059,.045,.013],WINE,6,3,axis=Y)
    if j in (0,1):
        m.paint(METAL if old else LACQUER)
        frame=BRONZE if old else DEEP
        for s in (-1,1):
            # Slightly oval old reading spectacles, round dark ones for Gu.
            centre=1.726 if old else 1.817
            m.hoop((s*.895,-2.003,centre),(.763,.557 if old else .742),.044 if old else .078,frame,27,7,u=X,v=Z)
            m.tube([(s*1.654,-2.,centre),(s*1.912,-1.866,centre+.041),(s*w,-.477,centre+.127),(s*2.351,-.246,centre-.084)],.049,frame,6,3)
            brass(m,1.668*s,centre,2.035,.077)
        edge(m,[(-.157,1.789),(.0,1.923),(.157,1.789)],2.123,frame,.057)
    if tao:
        m.paint(TIMBER)
        m.orb((0.,-.387,.718),(2.234,1.556,.993),crown,26,13,tilt=.813)
        for s in (-1,1):
            m.tube([(1.22*s,-1.278,.631),(1.643*s,-1.136,1.),(2.181*s,-.621,1.59),(2.233*s,-.483,2.342)], [.36,.412,.27,.191],crown,12,4)
            m.orb((s*.554,-1.968,1.204),(.728,.311,.337),crown,16,10,(.0,s*.119,.0))
            edge(m,[(.27*s,1.185),(.806*s,1.235),(1.172*s,1.102)],2.221,gleam,[.021,.055,.014])
        edge(m,[(-.492,.856),(-.218,.701),(.081,.673),(.519,.848)],1.982,CREAM,[.021,.089,.079,.018])
    hair(o,j,w)

def hair(o,j,w):
    m=o.Doll.paint(TIMBER)
    first=len(m.v)
    c=HAIR[j]
    hl=HIGHLIGHT[j]
    # A turned crown with the hairline dipped at the nape.
    def cap(p,t,k):
        p.z-=(1.-k)**2*(1.-cos(t))*(1.146 if j!=3 else .983)
        return p
    m.rings([(2.973,w*.991,1.941,.0,.129),(3.464,w*.961,1.873,.0,.16),
        (3.982,w*.763,1.635,.0,.163),(4.342,w*.471,1.132,.0,.119),
        (4.469,.176,.233)],c,30,2,warp=cap,paint=lambda p,t,k:pigment(c,hl,.068+.54*k+.109*sin(8.*t)))
    if j==3:
        under_hat(m,first,3.176,(-.051,-.061,.0))
        officer(o,j)
        return
    # A tapered curl from parting to ear.
    for s in (-1.,1.):
        h=.311 if j==1 else .0
        start=(-.38 if j==0 else .629)*s
        locks=[(start,-1.207,3.859+h),(.842*s,-1.488,3.561+h),(1.554*s,-1.391,3.272+h),(2.036*s,-1.013,2.772+h),(2.224*s,-.562,1.922)]
        m.tube(locks,[.518,.673,.568,.423,.097],c,13,3,axis=Y,ratio=.867)
        m.tube([(.217*s,-1.861,3.911+h),(1.131*s,-1.984,3.785+h),(1.809*s,-1.579,3.277+h),(2.142*s,-1.242,2.948+h)], [.019,.086,.078,.018],hl,7,3,axis=Y)
        if j in (0,2,4):
            low=.314 if j!=4 else .0
            m.orb((s*1.483,.638,1.318+low),(1.076,1.464,1.433),c,16,9)
    if j==0:
        m.orb((.134,.901,4.406),(.991,.94,.823),hl,18,10)
        m.hoop((.095,.894,4.133),(.939,.857),.126,c)
        m.line((-.671,.863,4.602),(1.796,.621,4.181),.094,OAK)
        m.orb((1.717,.62,4.181),.221,WINE)
        petal(m,-1.687,3.798,1.861,.452,GILT)
    elif j==1:
        for x,y,z,tilt in [(-1.344,-.61,3.826,-.456),(-.114,-.24,4.276,.327),(.921,-.137,4.184,-.19),(1.627,-.401,3.879,.16)]:
            m.orb((x,y,z),(1.065,1.211,.959),c,15,9,(.0,tilt,.0))
        m.tube([(.96,-1.609,4.184),(-.419,-1.843,4.121),(-1.23,-1.962,3.417),(-1.508,-1.744,2.732)], [.396,.628,.384,.026],c,12,4,axis=Y)
        m.tube([(.66,-2.12,4.373),(-.65,-2.306,4.276),(-1.496,-1.993,3.532)],[.024,.093,.011],hl,8,3,axis=Y)
        m.tube([(1.196,-.903,4.624),(1.64,-.61,5.041),(1.781,-.425,5.466)],[.274,.168,.019],c,9,3,axis=X)
    else:
        for x,s in [(-.871,-1),(.031,1),(.836,1)]:
            h=.094+.131*cos(2.*x)
            m.tube([(x+.239,-1.461,3.854),(x,-1.785,3.372),(x-.382,-1.932,2.997-h)], [.491,.396,.029],c,11,3,axis=Y,ratio=.697)
        if j==2:
            m.orb((0,1.546,1.376),(1.973,1.14,1.438),c,15,9)
            under_hat(m,first,3.176,(-.051,.063,.0))
            officer(o,j)
        else:
            for s in [-1,1]:
                with o.at((s*2.294,.504,1.598)):
                    m.orb((.091*s,.15,-.625),(.683,.714,.917),c,15,7,(.0,-.22*s,.0))
                    m.orb((.392*s,.212,-1.387),(.522,.612,.633),c,13,9)
                    m.orb((.58*s,.253,-1.951),(.356,.464,.493),c,12,7)
                    m.hoop((.0,.031,.0),.558,.159,TOMATO,13,6)
                    m.hoop((.556*s,.18,-1.86),.387,.114,RUBY,12,5)
            under_hat(m,first,3.396,(.043,-.121,-.035))
            hat(o)

def under_hat(m,first,height,angles):
    # Seat the carved curls inside the band in that tilted hat's frame.
    tilt=Euler(angles).to_matrix()
    shift=Z*height
    for i in range(first,len(m.v)):
        p=tilt.transposed()@(V(m.v[i])*100.-shift)
        width=sqrt((p.x/2.069)**2+(p.y/1.856)**2)
        if p.z<-.362 or width<=1.:continue
        k=mix(1.,1./width,step(-.362,-.073,p.z))
        p.x*=k
        p.y*=k
        m.v[i]=tuple(.01*(tilt@p+shift))

def officer(o,j):
    m=o.Doll.paint(FABRIC)
    c=NAVY if j==2 else '416683'
    band=DEEP if j==2 else '214264'
    with o.at((0,.0,3.176),(-.051,-.061 if j==3 else .063,.0)):
        m.rings([(.0,2.251,1.948),(.1,2.261,2.02),(.613,2.436,2.233),
            (.928,2.878,2.539),(1.307,2.893,2.539),(1.461,2.653,2.396),
            (1.539,2.36,2.166),(1.65,.812,.81),(1.63,.065,.062)],c,26,2,
            paint=lambda p,t,k:pigment(shade(c,.823),shade(c,1.24),k+.11*cos(6*t)))
        m.rings([(.027,2.278,2.071),(.582,2.463,2.243)],band,28)
        m.paint(LACQUER)
        m.orb((0,-1.911,.031),(1.983,1.127,.142),band,23,8,(-.063,.0,.0))
        m.paint(METAL)
        m.hoop((0.,.0,.237),(2.369,2.167),.069,GOLD)
        for s in [-1,1]:
            m.orb((s*1.984,-1.322,.252),.15,GILT,11,6)
        disc(m,.0,.771,2.561,.468,GOLD,.189)
        disc(m,.0,.771,2.68,.387,band,.174)
        m.hoop((.0,-2.801,.943),.101,.039,GILT,10,5,u=X,v=Z)
        edge(m,[(.0,.882),(.0,.48)],2.797,GILT,.038,res=1)
        edge(m,[(-.271,.722),(-.152,.588),(.0,.508),(.164,.59),(.271,.722)],2.797,GILT,.039)
        for s in (-1,1):
            edge(m,[(.424*s,.741),(.714*s,.798),(.97*s,.932)],2.514,GILT,[.035,.072,.017])

def hat(o):
    m=o.Doll.paint(FABRIC)
    with o.at((0.,.0,3.396),(.043,-.121,-.035)):
        def warp(p,t,k):
            p.z+=.131*cos(2.71*t+.339)*(1-k)
            return p
        m.rings([(.0,3.23,3.179),(.1,3.461,3.314),(.213,3.447,3.328),
            (.303,3.021,3.06),(.354,2.314,2.016),(.767,2.166,2.079),
            (1.461,1.971,1.851),(1.651,1.762,1.622),(1.7,.381,.382)],SAND,29,2,warp=warp,
            paint=lambda p,t,k:pigment('cb7e32','ffd87a',.556+.38*k+.118*cos(t*14.)))
        m.rings([(.417,2.286,2.164),(1.073,2.169,2.041)],RUBY,25)
        m.hoop((.0,.0,1.037),(2.179,2.043),.061,TOMATO,25,6)
        petal(m,1.033,.814,2.035,.697,PEARL,9)
        for j in range(2):
            m.orb((1.476+.369*j,-1.859+.193*j,1.04+.264*j),(.232,.138,.493),LEAF,11,6,(.0,.84,.0))

def frock(o,j):
    m=o.Doll.paint(TIMBER)
    col=CLOTH[j]
    skin=FLESH[j]
    # Spun, pin-striped foot for the slot and the weighted rocking body.
    m.rings([(.0,1.974,1.913),(.116,2.27,2.237),(.287,2.312,2.261),
        (.521,2.096,2.042),(.602,1.714,1.656)],OAK,24)
    m.paint(METAL)
    m.hoop((.0,.0,.274),(2.281,2.234),.122,SAND)
    m.paint(FABRIC)
    width=2.012 if j==3 else 1.781
    m.rings([(.413,1.581,1.421),(.712,width,1.581),(1.756,width,1.541),
        (3.557,1.64,1.398),(4.114,1.482,1.247),(4.369,1.011,.969),
        (4.473,.617,.649)],col,20,2,paint=lambda p,t,k:pigment(shade(col,.721),col,.19+min(.79,k*3.)-.084*cos(t*8.)))
    m.rings([(4.217,.619,.603),(4.828,.531,.496)],skin)
    if j==3:
        for i in range(4):
            z=1.09+.728*i
            r=mix(2.05,1.688,(z-1.1)/2.63)
            m.rings([(z,r+.061,1.613-.041*i),(z+.352,r,1.577-.048*i)],NAVY,22)
        m.box((0.,-1.509,1.64),(3.062,.223,1.966),DUST,edge=.127)
        m.box((.0,-1.676,1.577),(2.987,.137,1.831),GOLD,edge=.073)
        for s in [-1,1]:
            m.tube([(s*1.18,-1.669,2.463),(s*1.164,-1.265,3.358),
                (s*1.081,-.767,4.094),(s*1.01,.338,4.183)],.263,GOLD,8,3,axis=X,ratio=.281)
            brass(m,s*1.157,2.281,1.817)
    elif j in (0,4):
        apron=CREAM if j==0 else TEAL
        m.rings([(.749,1.837,1.619),(1.316,1.84,1.63),(2.1,1.791,1.588)],apron,22)
        # Separate rounded bib and the two straps that go over the shoulders.
        m.box((.0,-1.341,2.786),(2.149,.364,2.27),apron,edge=.148)
        for s in [-1.,1.]:
            m.tube([(s*.806,-1.308,3.489),(s*.867,-1.113,3.951),(s*.828,-.681,4.34),(s*.749,.289,4.47)],.238,apron,8,3,axis=X,ratio=.353)
            brass(m,s*.848,3.697,1.521,.122)
        if j==4:
            m.hoop((0,0,4.237),(1.239,1.27),.311,RUBY)
            m.orb((.0,-1.41,4.044),(.501,.298,.458),TOMATO,14,8)
            for s in (-1,1):
                m.orb((s*.472,-1.628,3.613),(.349,.213,.644),RUBY,13,7,(0.,-s*.544,.0))
        else:
            m.hoop((0,0,4.182),(1.231,1.139),.179,MILK)
        petal(m,.0,2.394,1.59,.481,GOLD if j==0 else CREAM)
    else:
        m.box((0.,-1.486,1.349),(3.243,.191,.466),OAK if j==1 else NAVY,edge=.097)
        m.paint(METAL)
        m.box((0.,-1.591,1.337),(.711,.103,.521),SAND,edge=.055)
        m.box((.0,-1.649,1.336),(.51,.08,.303),OAK,edge=.035)
        for s in [-1.,1.]:
            m.paint(FABRIC)
            m.tube([(s*.147,-1.518,3.141),(s*1.248,-.927,4.141),(s*1.026,-.113,4.293)],[.117,.412,.156],CREAM if j==2 else '779675',9,2,axis=X,ratio=.497)
            if j==1:
                m.orb((s*.406,-1.498,3.691),(.479,.254,.312),WINE,13,7,(0.,-.273*s,.0))
            for h in [2.,2.641]:
                brass(m,s*.759,h,1.466)
        if j==2:
            m.orb((0.,-1.514,3.744),(.314,.163,.463),WINE)
            m.paint(METAL)
            m.hoop((.0,-1.585,3.472),.381,.092,GOLD,19,7,u=X,v=Z)
            oval(m,.0,3.477,1.634,.306,.306,MINT,.171)
        else:
            oval(m,.0,3.697,1.681,.244,.26,TOMATO,.136)

def arm(o,j,s):
    m=o.Doll.paint(FABRIC)
    p=[(.0,.0,.0),(.352*s,-.376,-.688),(.427*s,-1.178,-1.136),(.289*s,-1.537,-1.202)]
    c=CLOTH[j] if j!=4 else CREAM
    m.orb((0.,.0,.0),(.617,.639,.65),c,14,8)
    m.tube(p,[.582,.631,.522,.414],c,12,2,axis=X)
    if j==3:
        m.tube(p[:2],[.626,.687],NAVY,12,axis=X)
    m.tube(p[2:],[.562,.537],[MILK,FOREST,SAND,SKY,PEARL][j],14,axis=X)
    m.paint(MATTE)
    m.orb((.164*s,-1.824,-1.255),(.531,.456,.576),FLESH[j],15,9)
    m.orb((-.119*s,-2.079,-1.074),(.237,.246,.27),FLESH[j],12,7)

def accessory(o,j):
    m=o.Doll
    if j==0:
        # A loaf tucked in the crook of her left arm.
        m.paint(FABRIC)
        with o.at((.391,-1.983,.0),(.0,.298,-.11)):
            m.orb((.0,.0,.056),(.729,.696,1.641),WOOD,20,10,grad=lambda p,t,k:pigment(WOOD,GOLD,.72+.291*sin(2.*k)))
            for i in range(3):
                m.orb((.0,-.648,.093+.442*i),(.526,.085,.109),MILK,13,6,(0.,-.32,.0))
            m.rings([(-1.617,.491,.458),(-1.396,.769,.607),(-.107,.844,.836)],MILK,15)
            m.rings([(-.714,.861,.839),(-.422,.861,.849)],RUBY,15)
    elif j==1:
        m.paint(TIMBER)
        with o.at((.303,-2.037,.312),(.0,.251,.0)):
            m.line((.0,.0,-1.884),(.0,.0,1.527),.114,WOOD,9)
            m.paint(METAL)
            m.line((.0,.0,1.211),(.0,.0,1.869),.15,GILT,10)
            m.paint(FABRIC)
            m.rings([(1.796,.119,.137),(2.036,.276,.268),(2.468,.174,.172),(2.71,.014,.021,.14,.0)],'633126',13,2,
                paint=lambda p,t,k:pigment('134764','3796b2',k))
    elif j==2:
        m.paint(METAL)
        with o.at((.233,-1.822,-.631),(-.211,.316,.0)):
            m.line((.0,.0,-1.061),(.0,.0,1.281),.281,BRONZE,13)
            for z in [-.954,.622,.995]:
                m.line((.0,.0,z),(.0,.0,z+.214),.391,GILT,14)
            m.line((.0,.0,.55),(.0,.0,1.46),.33,GOLD,15)
            m.paint(GLASS)
            m.line((.0,.0,1.433),(.0,.0,1.5),.289,TEAL,15)
    elif j==3:
        m.paint(METAL)
        with o.at((.347,-1.918,.152),(.0,.144,.0)):
            m.box((.0,.0,-.441),(.392,.257,3.531),'adb9ab',edge=.094)
            m.box((.0,-.124,-.328),(.171,.111,2.822),'718688',edge=.021)
            m.hoop((.0,.0,-2.336),.384,.191,'96a29b',16,7,u=X,v=Z)
            m.tube([(-.526,0.,1.969),(-.537,0.,1.296),(.0,.0,.995),(.562,.0,1.31),(.557,.0,1.947)],[.139,.266,.278,.243,.167],'adbcad',10,3,axis=Y)
    else:
        m.paint(FABRIC)
        m.orb((.18,-2.18,-.581),(.721,.537,.777),GOLD,18,10)
        for a in range(3):
            m.orb((.178+.204*a,-2.717,-.346-.233*a),(.369,.066,.075),CREAM,11,6,(.0,-.38,.0))

def puppets():
    for j,name in enumerate(NAMES):
        o=Object("Charm"+name)
        frock(o,j)
        o.done()
        o=Object("Visage"+name)
        face(o,j)
        o.done()
        for s in [-1.,1.]:
            o=Object("Palm"+name+("L" if s<0 else "R"))
            arm(o,j,s)
            if j==1 and s<0:
                m=o.Doll.paint(TIMBER)
                m.orb((-.313,-2.067,-1.418),(1.092,.333,.839),SAND,19,9,(.0,.35,.0))
                for i,c in enumerate([TEAL,AZURE,RUBY,CREAM]):
                    a=3.*i/4.+.673
                    oval(m,-.341+.791*cos(a),-1.418+.497*sin(a),2.374,.204,.161,c,.146,11)
            if s>0:
                with o.at((.0,.0,-.513)):accessory(o,j)
            o.done()


def frame(m,x,z,w,h,d,t,c):
    for s in (-1.,1.):
        m.box((x+s*(w-t)*.5,-d,z),(t,t,h),c,edge=t*.324)
        m.box((x,-d,z+s*(h-t)*.5),(w,t,t),c,edge=t*.324)


def counter():
    # Station window, keeping the model at the child's eye level. The selvage
    # of the runner is stitched around all four sides, with a penny pattern.
    o=Object("CoachCounter")
    m=o.Doll.paint(TIMBER)
    m.box((.0,.0,-4.781),(103.,49.,4.829),'763b2a',edge=.86)
    for i in range(6):
        y=(i-2.5)*8.31
        m.box((.0,y,-2.816),(106.,8.25,3.471),['96512f','873d25','9b4a28'][i%3],edge=.249)
    for s in [-1,1]:
        m.box((.0,24.229*s,-4.939),(104.,2.981,2.041),'cf8741',edge=.722)
        for q in [-1.,1.]:
            m.box((44.*s,18.*q,-61.37),(8.82,8.47,111.91),OAK,edge=.397)
    m.paint(FABRIC)
    m.box((.0,.0,-.995),(68.667,36.379,.257),'296862',edge=.128)
    for s in [-1.,1.]:
        for y,w,c in [(16.11,.376,'c18446'),(16.71,.124,'f3c171'),(14.715,.187,'efac5a'),(15.523,.151,'f2b667')]:
            m.box((.0,y*s,-.868),(67.,w,.054),c)
            m.box(((16.+y)*s,.0,-.861),(w,34.574,.044),c)
        for i in range(22):
            m.box(((i-10.5)*2.611,13.761*s,-.871),(.461,.521,.043),'daa057',rot=(.0,.0,.784))
        for i in range(9):
            a=(i-4)*3.478
            if i%2==0:
                m.box((29.324*s,a,-.861),(1.558,1.563,.049),'ba8149',rot=(.0,.0,.785))
                m.box((29.324*s,a,-.835),(.919,.922,.042),'29504b',rot=(.0,.0,.785))
            else:
                m.orb((29.324*s,a,-.862),(.467,.463,.061),'a57545',11,5)
        for i in range(42):
            m.box((33.849*s,(i-20.5)*.866,-.862),(.31,.44,.034),'68a094',rot=(.0,.0,-.39*s))
    o.done()

def chest():
    o=Object("CoachCase")
    m=o.Doll.paint(TIMBER)
    m.box((0.,.0,1.111),(52.7,14.956,2.222),OAK,edge=.857)
    m.box((0.,.0,1.62),(52.473,14.794,1.147),WOOD,edge=.436)
    m.box((0.,.0,2.011),(52.489,14.774,.639),SAND,edge=.263)
    # Maple battens, two grooves and the copper rails.
    m.box((0.,.0,2.276),(51.58,14.053,.44),TEAL,edge=.167)
    for t in range(33):
        x=(t-16)*1.529
        m.box((x,-.38,2.493),(.986,6.123,.253),OAK if t%3 else WOOD,edge=.082)
    m.paint(METAL)
    for s in (-1.,1.):
        m.box((.0,-.38+s*2.28,2.729),(50.676,.299,.373),GOLD,edge=.124)
        m.box((.0,-.38+s*2.28,2.938),(49.794,.474,.137),MILK,edge=.071)
        m.box((s*25.644,.0,1.873),(.682,14.84,.657),GOLD,edge=.211)
        m.box((s*24.01,-.38,2.923),(.759,6.231,.829),BRONZE,edge=.167)
        m.box((s*24.019,-.38,3.361),(.719,5.873,.298),GILT,edge=.111)
        for x in (19.93,23.27):
            brass(m,s*x,1.037,7.453,.196)
        m.box((s*21.693,-7.389,1.166),(4.39,.295,.947),BRONZE,edge=.139)
    m.paint(LACQUER)
    # Front apron with long inlays and little raised shell escutcheons.
    m.box((.0,-7.49,1.21),(35.61,.227,1.011),PATINA,edge=.107)
    for x in (-16.418,16.418):
        petal(m,x,1.173,7.71,.398,GOLD,6)
    m.paint(METAL)
    for h in (.834,1.554):
        m.box((.0,-7.629,h),(31.,.121,.077),GOLD)
    for j in (-2,-1,0,1,2):
        x=j*4.84
        brass(m,x,1.201,7.692,.162)
        for s in (-1,1):
            m.tube([(x+s*.351,-7.692,1.208),(x+s*1.131,-7.691,1.164),(x+s*2.257,-7.69,1.237)],[.022,.071,.019],SAND,6,2)
    for s in [-1,1]:
        m.box((23.986*s,-.0,1.138),(1.196,15.096,1.714),GOLD,edge=.182)
        for q in [-1,1]:
            m.orb((24.49*s,q*6.021,-.067),(.854,.981,.789),OAK)
    o.done()

def housing():
    # The lid is an independent hinge, all the layers are fitted to the
    # inside. Its local zero is level with the upper face of the tray.
    o=Object("CoachLid")
    m=o.Doll.paint(TIMBER)
    m.box((.0,.0,9.841),(52.32,1.388,20.427),OAK,edge=.659)
    m.box((.0,-.43,9.862),(51.79,1.093,19.939),WOOD,edge=.512)
    m.paint(METAL)
    frame(m,.0,9.954,51.491,19.672,.902,.364,GOLD)
    frame(m,.0,9.954,50.734,18.979,1.178,.323,BRONZE)
    m.paint(TIMBER)
    frame(m,.0,9.945,50.191,18.363,1.441,.758,PATINA)
    m.paint(METAL)
    frame(m,.0,9.981,49.043,17.283,1.973,.127,GILT)
    for s in (-1,1):
        for h in (1.14,18.621):
            brass(m,s*24.861,h,1.824,.293)
        m.line((s*16.952,-.91,.48),(s*21.629,-.91,.48),.526,BRONZE,13)
        for x in [17.26,19.35,21.437]:
            m.line((s*(x-.163),-.91,.48),(s*(x+.163),-.91,.48),.552,GILT,12)
    o.done()

def views():
    o=Object("CoachHill")
    m=o.Doll.paint(FABRIC)
    # Raised scalloped horizon layers. Use the actual gap between two
    # pieces of wood for the warm teal border seen at a glancing angle.
    m.box((.0,-1.141,10.),(49.09,.359,17.163),'75bdbc',edge=.131,
        paint=lambda p,n:pigment('f3d692','57a9b9',step(7.649,19.042,p.z)))
    disc(m,-20.108,12.882,1.42,3.337,'f5b550',.143,42)
    disc(m,-20.108,12.882,1.55,2.933,'ffdd88',.127,42)
    disc(m,-20.108,12.882,1.68,2.719,'ffe8af',.117,42)
    o.done()
    o=Object("CoachCloud")
    m=o.Doll.paint(FABRIC)
    for x,z,u in [(-12.466,16.324,2.641),(-5.11,14.336,1.891),(3.462,15.926,2.861),(13.044,14.776,1.425),(21.446,15.925,2.127)]:
        m.orb(point(x,z,1.688),(u,.232,.231*u),'ffedc6',16,7)
        for j in (-1,0,1):
            m.orb(point(x+.53*j*u,z+.21*u,1.626),(.371*u,.316,(.489-.189*abs(j))*u),'fff2cf',12,6)
    o.done()
    o=Object("CoachTown")
    m=o.Doll.paint(FABRIC)
    for j,(h,c) in enumerate([(10.14,'6eaaa7'),(8.167,'448989'),(5.914,'276d72')]):
        p=[]
        for i in range(54):
            x=(i-26.5)*.922
            p.append((x,h+1.318*sin(.348*x+.764*j)+1.025*cos(.477*x+1.71*j)+.246*cos(2.13*x+.871*j)))
        die(m,p+[(p[-1][0],1.74),(p[0][0],1.739)],1.961+.438*j,c,.246,pigment(TEAL,MINT,.279))
    for j in range(38):
        x=-22.36+j*1.209
        z=7.399+1.316*sin(x*.348+.764)+1.01*cos(.477*x+1.71)
        tall=rnd(.667,2.04)
        m.orb(point(x,z+.213*tall,2.554),(rnd(.364,.852),.201,tall),choice(['749854','7c9f66','4f855e','a9b768','597d44']),9,7)
    for j in range(15):
        x=-22.+j*3.133
        z=5.272+.826*sin(x*.311+2.1)
        w=rnd(.781,1.671)
        h=rnd(1.113,3.41)
        m.box(point(x,z+.5*h-.728,2.816),(w*1.886,.322,h+1.456),choice(['fbd290','fae4ba','ffd9ac','f5b37a']),edge=.072)
        roof_col=choice([RUBY,TOMATO,'8f5640','308786','4a6675'])
        die(m,[(x-w*1.161,z+h-.027),(x,z+h+1.09*w),(x+w*1.161,z+h-.027)],3.073,roof_col,.226,'834637')
        for q in (-1,1):m.box(point(x+q*.473*w,z+.671*h,3.004),(.332,.138,.536),DEEP,edge=.081)
    # A little paper sunbeam across the strait.
    m.box((0.,-3.067,3.231),(48.618,.37,3.813),'328c94',edge=.161)
    for j in range(63):
        x=rnd(-23.3,23.3)
        m.box(point(x,rnd(1.96,4.832),3.34),(rnd(.362,2.041),.137,.082),choice(['96d6cd','75c1b2','31959d','268189']),edge=.041)
    for x,h in [(-16.211,15.746),(-15.007,16.12),(7.91,15.411),(9.741,15.913)]:
        for s in (-1,1):
            edge(m,[(x,h),(x+.361*s,h+.311),(x+.826*s,h+.362)],2.782,PEARL,[.043,.118,.022],n=6)
    # A narrow steam channel in front of the mill. Spare paper cuts
    # curve above the roofs to catch the light as the wheel turns.
    with o.at((-20.507,-3.101,8.983)):
        die(m,[(-1.641,-2.927),(-.961,2.119),(.94,2.121),(1.677,-2.943)],.126,CREAM,.311,'ba7753')
        die(m,[(-1.649,1.871),(.0,3.316),(1.587,1.871)],.267,TOMATO,.324,'8d3b27')
        for x in (-.477,.477):
            m.box((x,-.251,.081),(.441,.173,.842),TEAL,edge=.061)
    o.done()
    o=Object("CoachMill")
    m=o.Doll.paint(TIMBER)
    for j in range(4):
        with o.at((0.,.0,.0),(.0,j*TAU/4.,.0)):
            m.line((.0,.0,.0),(.0,.0,3.77),.092,WOOD,8)
            die(m,[(-.074,1.044),(.704,1.396),(.891,3.362),(-.083,3.917)],.036,CREAM,.154,GOLD)
            edge(m,[(.0,1.116),(.0,3.863)],.153,WOOD,.059,res=1)
            for k in range(3):
                m.box((.339,-.111,1.447+.631*k),(.706,.073,.076),SAND)
    brass(m,.0,.0,.19,.377)
    o.done()
    o=Object("CoachSteam")
    m=o.Doll.paint(MATTE)
    m.orb((.0,.0,.0),(.856,.893,.786),PEARL,12,7)
    m.orb((-.569,.0,-.176),(.733,.749,.667),CREAM,12,7)
    m.orb((.579,-.061,-.146),(.756,.681,.567),PEARL,12,7)
    o.done()
    o=Object("CoachPetal")
    m=o.Doll.paint(FABRIC)
    m.orb((.0,.0,.0),(.322,.101,.641),'ffe9ba',12,7,(.0,.427,.0),
        grad=lambda p,t,a:pigment('f08e63',PEARL,.517+a*.733))
    o.done()

def bodywork():
    o=Object("CoachBed")
    m=o.Doll.paint(TIMBER)
    m.box((-1.106,.0,4.913),(40.588,5.621,.758),DEEP,edge=.148)
    m.box((1.192,.0,6.039),(36.258,5.676,2.487),PATINA,edge=.249)
    m.box((1.24,.0,6.496),(36.021,5.762,1.917),TEAL,edge=.237)
    m.box((1.2,.0,7.383),(36.48,5.996,.484),WOOD,edge=.171)
    m.box((1.2,.0,7.547),(36.71,6.082,.326),SAND,edge=.149)
    m.paint(METAL)
    m.box((1.25,-2.911,5.083),(36.419,.216,.25),GOLD,edge=.077)
    for x in (-16.8,-9.6,-2.4,4.8,12.,19.2):
        m.box((x,-2.886,6.051),(.239,.236,2.211),BRONZE,edge=.068)
        brass(m,x,6.846,3.026,.113)
        brass(m,x,5.327,3.022,.114)
    for x in (-15.919,-10.692,-8.788,-3.21,-1.662,3.922,5.626,11.162,12.96,18.341):
        m.orb((x,-2.763,4.653),(.26,.257,.224),BRONZE,9,6)
    for j in range(5):
        x=-13.2+j*7.2
        m.paint(TIMBER)
        m.orb((x,.0,7.721),(2.651,2.564,.152),OAK,22,7)
        m.paint(METAL)
        m.hoop((x,0.,7.731),(2.629,2.591),.124,GILT,24,6)
        for s in [-1,1]:
            m.tube([point(x+s*1.088,6.013,2.924),point(x+s*1.901,6.163,2.946),point(x+s*2.818,6.541,2.952)],[.048,.073,.041],GOLD,7,3,axis=Y)
            m.orb(point(x+s*2.289,6.021,2.955),(.533,.106,.168),GILT,12,5,(.0,-s*.426,.0))
            m.orb(point(x+s*1.97,6.437,2.963),(.361,.101,.11),SAND,11,5,(.0,-s*.771,.0))
            m.orb(point(x+s*2.634,6.706,2.965),(.33,.101,.113),GILT,11,5,(.0,-s*.182,.0))
            m.orb(point(x+s*2.946,6.676,2.962),.113,TOMATO,10,6)
        disc(m,x,6.211,2.976,1.189,DEEP,.266,26)
        m.hoop(point(x,6.211,3.193),1.083,.147,GOLD,22,6,u=X,v=Z)
        # A perforated brass rim around the lamp socket.
        for i in range(8):
            a=i*pi/4
            brass(m,x+1.041*cos(a),6.211+1.041*sin(a),3.341,.081)
        m.paint(GLASS)
        oval(m,x,6.211,3.211,.919,.919,PATINA,.28,20)
        petal(m,x,6.211,3.47,.68,'508679')
    m.paint(METAL)
    # Horizontal wind-up shaft between the end panel and the bow.
    m.line((18.854,.0,6.169),(22.629,.0,6.169),.297,BRONZE,13)
    for x in (19.569,20.461,21.737):
        m.line((x,.0,6.169),(x+.315,.0,6.169),.579,GILT,13)
    o.done()
    o=Object("CoachLamp")
    m=o.Doll.paint(LACQUER)
    oval(m,.0,.0,.0,.964,.964,TOMATO,.238,23)
    m.paint(METAL)
    m.hoop((.0,-.131,0.),.866,.104,'ffa43c',22,6,u=X,v=Z)
    petal(m,.0,.0,.211,.867,PEARL,7)
    o.done()
    o=Object("CoachStar")
    m=o.Doll.paint(GLASS)
    m.hoop((.0,.0,.0),(2.772,2.733),.171,'ffe37c',24,8)
    o.done()
    o=Object("CoachWheel")
    m=o.Doll.paint(LACQUER)
    m.line((.0,-.174,.0),(.0,.194,.0),1.231,WINE,24)
    m.hoop((.0,.0,.0),1.29,.172,DEEP,24,7,u=X,v=Z)
    m.hoop((.0,-.211,.0),1.091,.123,TOMATO,24,7,u=X,v=Z)
    for j in range(9):
        u=V((cos(TAU*j/9),-.19,sin(TAU*j/9)))
        m.line((.0,-.19,.0),u,.113,RUBY,8)
    m.paint(METAL)
    disc(m,.0,.0,.329,.461,GOLD,.236)
    disc(m,.0,.0,.484,.216,SAND,.161)
    m.box((.0,-.626,.628),(.267,.176,.769),BRONZE,edge=.061)
    brass(m,.0,.819,.781,.216)
    o.done()
    o=Object("CoachKey")
    m=o.Doll.paint(METAL)
    m.orb((0.,.0,.0),(.849,.378,1.116),GOLD,16,7)
    for s in (-1,1):
        m.hoop((.0,.0,s*1.628),(1.147,1.19),.29,GOLD,24,7,u=X,v=Z)
        m.hoop((.0,-.127,s*1.628),(1.141,1.182),.114,GILT,24,6,u=X,v=Z)
        m.line((.0,.0,-.923),(.0,.0,.922),.293,BRONZE)
    brass(m,.0,.0,.361,.391)
    o.done()

def locomotive():
    o=Object("CoachEngine")
    m=o.Doll.paint(METAL)
    m.line((-22.712,0.,7.882),(-16.816,.0,7.882),2.216,BRONZE,23)
    m.paint(LACQUER)
    m.line((-22.874,0.,7.882),(-17.,0.,7.882),2.18,RUBY,23)
    m.box((-19.826,0.,5.664),(6.826,5.221,1.484),WINE,edge=.412)
    m.box((-19.963,.0,5.753),(6.918,5.426,.671),TOMATO,edge=.18)
    m.paint(METAL)
    for x in (-22.784,-21.636,-17.911,-17.344):
        m.line((x,.0,7.882),(x+.217,.0,7.882),2.269,GOLD,22)
    m.line((-23.067,0.,7.882),(-22.714,.0,7.882),1.729,DEEP,19)
    m.orb((-22.981,.0,7.882),(.419,1.242,1.245),BRONZE,18,9)
    m.orb((-23.393,.0,7.882),(.271,.856,.854),GILT)
    m.hoop((-23.367,0.,7.882),.877,.233,BRONZE,19,6,u=Z,v=Y)
    with o.at((-20.916,.0,9.837)):
        m.paint(TIMBER)
        m.rings([(-.367,1.253,1.253),(.316,1.274,1.274),(.918,.812,.812),
            (2.733,.966,.966),(3.311,1.521,1.521),(3.853,1.526,1.526)],PATINA,19)
        m.paint(METAL)
        for z,r in [(.143,1.207),(.831,.897),(2.716,1.042),(3.891,1.522)]:
            m.hoop((.0,.0,z),r,.151,GOLD,22,7)
        m.orb((0,0,3.938),(1.474,1.474,.139),DEEP,16,7)
    m.orb((-18.322,.0,10.139),(.716,.716,.774),GOLD,18,9)
    for j in range(5):
        x=-21.51+.841*j
        m.box((x,-2.166,8.319),(.254,.24,1.311),BRONZE,edge=.114)
        m.box((x,-2.276,8.372),(.081,.096,1.131),GILT,edge=.04)
    m.line((-21.751,-2.71,5.832),(-17.914,-2.71,5.832),.174,GOLD,9)
    petal(m,-19.731,7.786,2.471,1.031,CREAM,8)
    # Cowcatcher and embroidered fairing.
    for s in [-1,1]:
        m.tube([(-23.01,1.73*s,5.711),(-23.26,1.94*s,5.131),(-24.218,2.086*s,3.816)],.143,BRONZE,7,3)
    for y in [-2.,-1.,.0,1.,2.]:
        m.line((-22.984,y,5.467),(-24.156,y,3.822),.144,RUBY,8)
    m.line((-24.166,-2.306,3.818),(-24.166,2.306,3.818),.177,BRONZE,7)
    o.done()

def cab():
    o=Object("CoachHut")
    m=o.Doll.paint(TIMBER)
    m.box((.0,2.746,4.672),(7.03,.449,9.802),PATINA,edge=.192)
    m.box((.0,2.407,4.772),(6.485,.421,8.652),WINE,edge=.161)
    for s in (-1,1):
        m.box((s*3.493,.0,4.684),(.327,5.67,9.516),TEAL,edge=.146)
        m.box((s*3.391,-2.743,4.691),(.571,.536,9.469),PATINA,edge=.14)
        m.paint(METAL)
        m.line((s*3.366,-3.019,.0),(s*3.366,-3.019,9.411),.104,GOLD)
        for z in (.157,1.131,8.329,9.237):
            m.line((s*3.381,-2.768,z),(s*3.381,-2.768,z+.197),.414,BRONZE,13)
        m.paint(TIMBER)
    m.box((.0,.0,9.749),(7.954,6.464,.729),WINE,edge=.231)
    m.box((.0,.0,10.032),(8.276,6.828,.354),GOLD,edge=.136)
    m.rings([(10.17,4.076,3.293),(10.743,3.721,3.013),(11.187,2.521,2.389),(11.32,.462,.467)],TEAL,17,2,power=.391)
    m.box((.0,.0,11.432),(2.786,2.416,.39),PATINA,edge=.118)
    m.paint(METAL)
    m.box((0.,0.,11.656),(2.572,2.15,.217),GOLD,edge=.072)
    m.orb((.0,.0,11.764),(.986,.813,.621),GILT,14,8)
    o.done()
    # Ten short slats are wound into the roof one by one.
    o=Object("CoachBlind")
    m=o.Doll.paint(TIMBER)
    m.box((.0,.0,.0),(6.147,.291,.983),WOOD,edge=.133)
    m.box((.0,-.145,.0),(5.966,.172,.796),RUBY,edge=.067)
    for x in (-2.786,2.786):
        m.box((x,-.218,.0),(.169,.143,.93),SAND,edge=.061)
    o.done()
    o=Object("CoachFlour")
    m=o.Doll.paint(METAL)
    disc(m,.0,.0,.0,1.788,BRONZE,.322,32)
    disc(m,.0,.0,.198,1.627,PATINA,.199,32)
    m.hoop((.0,-.246,.0),1.759,.158,GOLD,27,7,u=X,v=Z)
    petal(m,0.,.0,.398,1.384,PEARL,8)
    o.done()


if __name__=="__main__":
    begin()
    puppets()
    counter()
    chest()
    housing()
    views()
    bodywork()
    locomotive()
    cab()
    finish("props/oldcoach")
