"""The gardener's night launch, a hand-cranked bumblebee.

A shallow punt with six spring trays, four checked pots, a basket of
finished drinks and two articulated lamps. All origins are working
pivots. The centre of buoyancy lies on z=0. The planked floor is at
19 cm. The boat floats bow left so the little brass till faces the quay.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from confluence import turn
from seltzer import *

SEA='3c9890'
INK='112f3b'
COVE='16525a'
WAKE='beeada'
LEAF='29644d'
ROSE='e94c40'
PEACH='ee7b47'
MAHOGANY='80311c'
POLLEN='ffcb29'
CREAM='fff5ce'
BARK='4d2821'
TAR='361e25'
ROD='a55723'
MEAD='f28517'
REED='7f9e44'
JUGS=[-66.7,-24.9,8.3,30.4,52.5,74.6]
HOLD=[-42.45,-14.15,14.15,42.45]

def daisy(o,p,s,c=CREAM,angle=(.44,0.,0.),n=8,centre=POLLEN):
    # Petals are dished leaves, in two offset tiers.
    m=o.Frame
    with o.at(p,angle,s):
        for i in range(n):
            a=TAU*i/n
            t=V((sin(a),-cos(a),0))
            m.orb(t*.602+Z*(.057*(i%2)),(.264,.473,.114),
                  c,7,5,(-.224+.084*(i%2),0,a),grad=None)
        m.orb((0,0,.156),(.384,.384,.218),centre,11,6)
        for i in range(3):
            m.orb((.17*cos(TAU*i/3),.17*sin(TAU*i/3),.353),.043,'ffeb9a',5,3)

def posy(o,p,r=1.,tilt=.0,full=False):
    m=o.Frame
    with o.at(p,tilt,r):
        for i in range(7):
            a=TAU*(i+.234)/7
            u=X*sin(a)-Y*cos(a)
            top=(i%3)*2.216+.782
            m.orb(u*4.671+Z*top,(2.96,6.243,2.013),choice(leaves),7,4,(-.524,.147,a))
        for j in range(4 if full else 3):
            u=V([(1.731,2.328,9.876),(-4.671,-.532,6.79),(3.492,-4.358,5.362),
                 (6.421,3.54,5.692)][j])
            m.line((0.,0.,.0),u,.323,LEAF,6)
            daisy(o,u,[5.243,3.828,3.944,3.448][j],
                  choice([POLLEN,ROSE,CREAM,'ffaaa1','fc6a49']),
                  (rnd(.391,.991),rnd(-.782,.778),rnd(-1.,1.)),7,choice([MEAD,POLLEN,MAHOGANY]))

def snip(m,p,w,axis=0):
    # Lighter along the grain where the varnish has been rubbed off.
    for i in range(4):
        x,y,z=p
        s=rnd(.071,.367)*w
        q=(x+rnd(-.295,.294)*w,y+rnd(-2.391,2.391),z+.073)
        m.orb(q,(s,.093 if i%2 else .157,.059),choice(['a05534','fece80','dd935c']),6,3)

def shape(m,z0,z1,x0,x1,y0,y1,c):
    m.rings([(z0,x0,y0),(z1,x1,y1)],c,72,power=.577,cap=False)

def rail_ring(m,x,y,z,w,c,sag=.0):
    m.tube([(x*signpow(sin(t),.577),-y*signpow(cos(t),.577),z+sag*pow(sin(t),4)) for t in
            (TAU*i/80 for i in range(80))],w,c,7,loop=True,axis=Z)

def hull():
    o=Object("HoneyPunt")
    m=o.Frame
    b=o.Brass
    keel=[(-19.,103.,33.,INK),(-12.,122.,47.,INK),(-4.,132.,52.,'a33d30'),
          (2.6,136.,54.,ROSE),(4.,137.,54.6,'ffa94f'),(6.25,138.,55.5,CREAM),
          (13.46,141.3,58.338,lagoon),(15.4,142.,58.56,COVE),(16.6,142.5,59.21,SEA),
          (18.56,143.,59.56,'dc9853'),(20.21,143.69,59.724,MAHOGANY)]
    for j in range(1,len(keel)):
        z0,x0,y0,_=keel[j-1]
        z1,x1,y1,c=keel[j]
        shape(m,z0,z1,x0,x1,y0,y1,c)
    m.rings([(-19.,103.,33.),(17.98,140.98,57.74)],chestnut,56,power=.577)
    rail_ring(m,142.43,59.45,20.453,2.06,'a34d29')
    rail_ring(b,144.01,61.038,20.763,.635,glint)
    rail_ring(m,140.84,57.41,20.11,.936,cream)
    rail_ring(b,139.146,56.267,7.146,.587,brass)
    # Individual boards cut to the superellipse of the inner hull.
    for i in range(-6,7):
        y=i*8.684
        tint=choice(['bf693b','d58049','d99151','c97840','e8a461'])
        n=11
        prev=None
        for j in range(n):
            row=[]
            v=y+8.478*(j/(n-1)-.5)
            r=142.*(max(.0001,1.-abs(v/58.341)**(2/.577)))**(.577/2)
            for k in range(5):
                x=r*(k*.5-1.)
                row.append(m.pt((x,v,19.-(.342 if j in (0,n-1) else 0.)),
                                shade(tint,(.871 if j in [0,n-1] else 1.)*rnd(.949,1.064))))
            if prev:m.bridge(prev,row,False)
            prev=row
        for v in [-1,1]:
            snip(m,(v*54.,y,19.),114.)
    # The mahogany bow rolls up to carry the bumblebee. Its head and wings
    # move on top of a fixed brass bearing and the forward chain locker.
    for s in (-1.,1.):
        for i in range(3):
            a=s*(48.-i*4.35)
            x=(92.67+8.1*i)
            with o.at((s*x,a*.5,20.1),0.,1.):
                m.orb((0,0,1.827),(6.68,14.877,4.46),choice(leaves),8,4,(0.,0.,s*1.022))
        with o.at((s*111.,0.,19.)):
            turn(m,[(0.,25.),(3.,25.),(4.,22.)],chestnut,32)
            b.hoop((0.,0.,3.559),23.987,.831,glint,32,6)
            turn(m,[(3.97,22.),(5.349,21.)],COVE,32)
        for i in range(2):
            p=(s*(113.-6.*i),-27.-8.*i,21.)
            posy(o,p,.844+.2*i,rnd(-.721,.684))
        # Crosstrees and a row of brass rivets.
        for v in (-1.,1.):
            with o.at((s*78.,v*50.079,20.3),0.):
                m.box((0.,0.,.239),(14.,9.31,5.86),chestnut,edge=1.638)
                for t in (-1.,1.):
                    b.line((t*3.53,0.,2.31),(t*3.53,0.,7.763),1.521,brass,9)
                b.line((-6.38,0.,7.642),(6.38,0.,7.642),1.674,glint,8)
            with o.at((s*91.,v*42.64,19.2),0.):posy(o,(0,0,.0),1.102,-s*.731,True)
        for x in (4.,19.,35.,51.,67.,83.):
            y=-58.4*(1.-(x/141.)**(2/.577))**(.577/2)
            b.orb((s*x,y-.46,11.739),(.732,.528,.744),glint,7,4)
        for j in range(6):
            u=(s*(48.5+5.8*j),-55.4+2.167*(j/4.)**2,13.2)
            m.orb(u,(1.075,1.516,1.10),salt,7,4)
        # Braided cord along the gunwale. Sparse spiral glints break up
        # the silhouette of the mooring line.
        path=[(s*8.,-61.,18.),(s*32.,-62.,10.),(s*57.,-60.8,11.5),(s*74.,-59.,19.5),(s*78.,-49.,25.6)]
        m.tube(path,.691,'cf9a65',7,4)
        path=[(s*78.,-49.,25.6),(s*96.,-56.7,13.117),(s*116.,-51.83,11.23),(s*135.,-35.,18.7)]
        m.tube(path,1.26,'dfaf68',8,6)
        with o.at((s*99.,-56.781,11.76),(.027,s*.107,s*.103)):
            m.hoop((0.,0.,0.),7.689,2.74,CREAM,22,8,X,Z)
            for j in range(4):
                t=TAU*(j+.298)/4
                p=[V((7.689*sin(a),0.,7.689*cos(a))) for a in
                   (t+d for d in [-.324,-.143,.0,.143,.324])]
                m.tube(p,2.843,ROSE,9)
    with o.at((.0,-60.85,12.591)):
        m.box((.0,.0,.0),(43.65,2.12,11.79),MAHOGANY,edge=.667)
        m.box((.0,-1.156,.481),(42.841,1.546,11.071),gold,edge=.712)
        m.box((.0,-2.128,.507),(41.471,1.11,9.81),COVE,edge=.468)
        for s in [-1.,1.]:daisy(o,(s*17.95,-2.765,.5),2.151,salt,(pi/2,0,0))
    o.done()

def counter():
    o=Object("FlowerStand")
    m=o.Frame
    b=o.Brass
    # Slots on top hold 2 double lemons and 4 empty glasses.
    # Their foot planes share one level so condensation can collect.
    for j,x in enumerate(JUGS):
        r=18.806 if j<2 else 9.96
        with o.at((x,20.,19.)):
            turn(m,[(.0,r*.72),(2.54,r*.73),(6.837,r*.886),(8.76,r*.912)],COVE,24)
            b.hoop((.0,.0,1.233),r*.742,.751,glint,24,6)
            turn(b,[(6.343,r*.902),(8.837,r),(9.846,r-.172)],brass,32)
            turn(m,[(9.847,r-.154),(10.26,r-.523)],'137978' if j<2 else '488883',32)
            turn(m,[(10.24,r-.526),(10.327,r-1.234)],'a1372a' if j<2 else COVE,32)
            b.hoop((.0,.0,10.298),r-.914,.371,rim,32,5)
            if j>=2:b.hoop((0.,0.,10.39),6.625,.233,'ca9439',22,5)
    # Painted price boards encased in metal edging. Labels face the baker.
    for i,x in enumerate([-45.817,41.326]):
        with o.at((x,-.874,29.73),(-.697,.0,.0)):
            m.box((0.,.0,0.),(78.41,2.,10.842),MAHOGANY,edge=.899)
            b.box((0.,-1.151,.0),(77.04,1.154,10.11),glint,edge=.541)
            m.box((0.,-1.797,.0),(75.838,.828,9.136),ruby if not i else COVE,edge=.327)
            for s in (-1.,1.):
                stud(m,(s*35.88,-2.194,0.),.581,cream)
            for x0 in (-22.,22.):
                timber(m,(x0,1.13,-.25),(x0,6.611,-7.661),1.387,2.161,ash)
    # The honey stall is grafted to the other side of the float.
    with o.at((0.,-29.78,19.)):
        m.box((0.,0.,1.117),(119.05,30.143,2.221),chestnut,edge=.817)
        b.box((0.,0.,2.381),(118.72,29.946,1.044),glint,edge=.497)
        m.box((0.,0.,3.172),(117.842,29.21,1.432),SEA,edge=.656)
        m.box((0.,0.,3.741),(116.42,27.742,.786),COVE,edge=.363)
        for x in HOLD:
            with o.at((x,.0,4.176)):
                turn(m,[(0.,12.742),(.569,12.11),(.831,11.648)],MAHOGANY,28)
                turn(m,[(.813,10.921),(.915,10.422)],'df9754',26)
                turn(m,[(.931,10.27),(.987,9.343)],'9a532f',26)
                b.hoop((0.,.0,1.),11.393,.641,glint,32,6)
                for i in range(6):
                    t=TAU*i/6.
                    m.orb((12.805*sin(t),-12.805*cos(t),.731),.418,'ffd989',6,4)
        for s in (-1.,1.):
            m.box((s*58.763,.0,4.026),(3.765,29.137,6.624),ash,edge=1.29)
            b.box((s*58.819,.0,7.132),(3.581,28.1,1.257),glint,edge=.572)
            for j in [-1,1]:
                b.orb((s*58.819,j*9.154,7.7),.826,brass,8,4)
                posy(o,(s*68.1,3.+j*6.,2.),.852 if s==1 else 1.047,.617*j,True)
    # The finished drinks in the stern stay on board. This batch cannot
    # be used as spare syrup by any of the moves in the game.
    with o.at((110.,.0,24.3),.218):
        m.box((0.,0.,1.256),(38.16,37.318,2.47),oak2,edge=1.067)
        for s in (-1.,1.):
            for j in (-1.,1.):
                m.box((s*17.53,j*16.234,10.67),(4.414,4.076,21.142),chestnut,edge=.481)
            for j in range(2):
                z=4.219+6.11*j
                m.box((s*19.357,0.,z),(2.652,36.44,5.489),wood,edge=.671)
                m.box((0.,s*19.822,z),(42.342,2.502,5.494),honey,edge=.692)
                for v in (-1.,1.):
                    stud(m,(v*17.5,s*21.172,z),.71,brass)
            m.box((s*19.357,0.,17.81),(2.781,36.47,4.331),straw,edge=.683)
            m.box((0.,s*19.822,17.81),(42.03,2.81,4.37),straw,edge=.649)
        m.box((0.,-21.92,11.387),(30.13,1.21,10.218),COVE,edge=.479)
        m.box((0.,-22.662,11.387),(28.932,.627,9.171),milk,edge=.285)
        daisy(o,(15.394,-22.326,13.271),4.774,POLLEN,(1.017,.31,-.532))
    o.done()

def pitcher():
    # A large scarlet two-lemon jug with a flared spout. The handle and
    # spout are left clear of each neighbouring station on the deck.
    o=Object("TwoLemons")
    m=o.Frame
    b=o.Brass
    turn(m,[(.0,9.386),(.65,10.5),(1.467,11.084),(2.981,11.18),
            (5.01,11.901),(10.233,12.221),(14.316,11.624),(17.87,10.161),
            (19.4,8.341),(21.322,7.291),(25.612,7.83)],ROSE,32,
         paint=lambda v,t,k:pigment('90211f','ff4c36',.39+.765*k+.206*sin(t+.751)))
    m.tube([(9.,0.,4.567),(14.348,.0,7.384),(17.,.0,12.),
            (17.497,.0,18.348),(14.121,.0,21.748),(6.83,.0,21.358)],1.622,'9e2717',9,4)
    m.tube([(13.541,-1.,6.871),(16.412,-1.,10.65),(17.117,-1.,16.172),
            (16.677,-.976,19.064),(14.15,-1.,21.61)],.618,'ffbb62',7,3)
    m.tube([(-7.,0.,7.721),(-10.24,.0,11.638),(-12.372,.0,17.883),
            (-15.796,.0,21.032)],4.612,red,12,3)
    b.line((-14.176,.0,19.282),(-16.154,.0,21.576),4.833,glint,18)
    m.line((-16.147,.0,21.486),(-16.389,.0,21.716),3.913,TAR,18)
    for z,r,col,w in [(1.974,11.23,brass,.762),(4.46,11.871,gold,.333),
                       (18.552,9.67,rim,.501),(22.383,7.541,glint,.392),(25.266,7.827,brass,.739)]:
        b.hoop((0.,0.,z),r,w,col,32,6)
    turn(m,[(25.613,7.334),(25.792,6.687)],MAHOGANY,22)
    turn(m,[(25.795,6.619),(25.816,6.542)],'af4514',22)
    m.hoop((.0,.0,25.835),5.796,.146,'db7216',20,5)
    with o.at((0.,-11.543,12.341),(.223,.0,.0)):
        m.orb((0.,.0,.0),(8.417,1.604,7.148),ruby,24,9)
        m.orb((0.,-.617,.0),(7.795,1.601,6.742),milk,24,9)
        for j in (-1.,1.):peel(o,(j*2.688,-1.948,.0),.456,(.12,j*.661,.0),True,True)
    m.tube([(6.721,-9.436,15.311),(7.321,-8.326,16.397),(8.92,-6.741,16.997)],.637,'ff966d',8,3)
    m.orb((8.522,-7.55,14.796),.719,'ffe3b7',7,4)
    o.done()
    o=Object("PitcherTop")
    m=o.Frame
    b=o.Brass
    with o.at((.0,-7.833,-25.498)):
        turn(m,[(25.614,8.701),(26.726,8.809),(27.427,8.261),(29.072,5.578),(29.191,1.)],ruby,28)
        b.hoop((0,0,26.8),8.749,.537,glint,28,6)
        turn(b,[(29.,1.729),(29.378,1.517),(30.727,2.832),(31.866,2.714),(32.,2.293)],glint,20)
        daisy(o,(.0,0.,32.149),4.112,salt,(.147,.0,.23))
        b.line((-1.936,7.833,25.498),(1.936,7.833,25.498),.874,glint,10)
    o.done()

def one_lemon():
    o=Object("OneLemon")
    m=o.Frame
    b=o.Brass
    turn(m,[(0.,4.813),(.528,5.713),(1.759,6.94),(13.975,7.083),(17.366,6.244),
            (19.047,4.528),(20.351,2.879),(25.5,3.023)],gold,23,
         paint=lambda p,t,k:pigment('e98211','ffe738',.08+.792*k+.176*cos(t-.717)))
    for y,r,w in [(2.,6.821,.421),(14.283,6.989,.48),(24.825,3.071,.472)]:
        m.hoop((.0,.0,y),r,w,'ffeac1',23,5)
    turn(m,[(4.293,7.14),(12.683,7.18)],COVE,24)
    turn(m,[(4.927,7.173),(12.011,7.221)],SEA,24)
    with o.at((0.,-7.114,8.686)):
        m.orb((0.,.0,.0),(4.338,.76,4.473),COVE,16,7)
        peel(o,(0.,-.713,-.453),.561,(.142,.751,-.136),True,True)
    turn(b,[(25.,3.736),(26.316,3.779),(26.866,3.174),(27.172,2.521)],brass,22)
    turn(m,[(26.83,3.318),(27.247,3.119)],COVE,16)
    m.orb((4.371,-4.797,16.157),(.606,.712,1.427),'fffebb',7,5,(.171,.36,.314))
    for s in (-1.,1.):
        m.orb((s*2.192,.747,21.111),(1.893,1.34,5.67),choice(leaves),8,5,(.241,s*.937,-.113))
    o.done()

def coupe():
    o=Object("Honeystem")
    m=o.Frame
    turn(m,[(.0,5.73),(.641,6.688),(1.356,6.365),(1.759,4.497),
            (2.549,2.217),(5.762,1.412),(7.61,1.883),(8.788,4.157)],WAKE,21)
    m.hoop((.0,.0,1.046),6.68,.367,glint,24,6)
    turn(m,[(5.138,2.211),(5.767,2.783),(6.661,2.124)],brass,18)
    turn(o.Glass,[(8.228,3.771),(9.762,5.622),(12.177,6.638),
                  (20.945,7.323),(23.651,7.938)],'ffe1a4',27,cap=False)
    m.hoop((0.,0.,23.664),7.942,.491,'fff4c3',28,6)
    m.hoop((0.,0.,23.23),7.922,.202,brass,29,5)
    m.hoop((0.,0.,9.054),5.054,.325,WAKE,24,5)
    m.tube([(4.726,-5.095,14.876),(5.843,-4.,20.362),(6.146,-3.884,22.631)],.329,'fff2c9',7,3)
    o.done()

    o=Object("CombFloat")
    m=o.Frame
    turn(m,[(-1.242,6.859),(-.478,7.107),(.0,7.168),(.456,6.447)],'ffb514',24)
    m.hoop((0.,0.,.0),6.656,.482,'ffd54b',24,5)
    for i in range(5):
        a=TAU*i/5.
        m.box((3.783*sin(a),-3.781*cos(a),.237),(3.114,3.36,2.671),
              choice(['ffd767','fef2af','fffad1']),(.24*cos(a),.386*sin(a),a),edge=.411)
    daisy(o,(-3.142,-1.,2.241),4.478,salt,(.212,-.31,.241))
    m.tube([(2.129,1.,-2.),(3.5,2.144,6.063),(3.577,2.619,8.461),(6.,3.014,9.369)],.612,ROSE,9,3)
    m.line((5.837,2.87,9.312),(6.73,3.231,9.587),.714,milk,8)
    o.done()

def jar():
    o=Object("Spoonful")
    m=o.Frame
    b=o.Brass
    turn(m,[(0.,7.02),(.438,8.282),(1.89,9.308),(3.941,9.661),
            (11.739,9.713),(14.163,8.84),(15.968,6.674),(18.112,6.934)],MEAD,28,
            paint=lambda v,t,k:pigment('943510','ffbf19',.263+.765*k+.253*cos(t*2.364+.612)))
    b.hoop((0.,0.,1.411),8.994,.474,'ffb524',27,6)
    # Faceted highlights blown into the glass. A paper flower is the seal.
    m.orb((-5.974,-7.107,12.361),(.881,.548,2.436),'fff3ab',9,5,(-.246,.281,-.891))
    m.orb((-4.362,-7.92,13.622),.62,'fff4bd',8,5)
    m.orb((8.747,-3.217,3.246),(.764,.486,1.636),'ffa51c',8,5,(.41,.787,.431))
    with o.at((0.,-9.083,7.619),(.061,0.,0.)):
        m.orb((.0,.0,.0),(5.642,1.46,5.527),MAHOGANY,16,7)
        m.orb((.0,-.217,.0),(5.126,1.595,5.114),milk,16,7)
        m.orb((.0,-.52,.0),(4.49,1.596,4.49),COVE,16,7)
        daisy(o,(0.,-2.15,0.),3.518,CREAM,(pi*.5,.0,.371),7,POLLEN)
    turn(m,[(17.438,6.827),(18.04,6.873),(18.721,6.229)],'db7512',22)
    b.hoop((.0,.0,18.558),6.527,.416,'ffd56c',25,6)
    turn(m,[(18.698,6.23),(18.733,6.117)],'a9420d',20)
    o.done()
    o=Object("HiveCloth")
    m=o.Frame
    m.matrix=Matrix.Translation(V((0.,-7.,-18.617)))
    o.matrix=m.matrix
    turn(m,[(17.398,7.627),(18.261,7.921),(19.141,7.539),(19.592,6.811)],chestnut,19)
    # Colour the flounces in two-colour gingham squares. The check on
    # the top is cut on the bias from one actual square of fabric.
    rows=[(10.795,14.766,1.461),(9.817,16.395,1.21),(7.391,18.167,.21),
          (7.318,19.747,.267),(7.249,20.338,.172),(6.893,20.793,.117)]
    def pt(i,j):
        t=TAU*i/40
        r,z,w=rows[j]
        r+=w*cos(t*8.)
        z+=w*(.432+.513*cos(t*8.))
        return V((r*sin(t),-r*cos(t),z))
    palette=[milk,'fc9890','e43832']
    for j in range(len(rows)-1):
        for i in range(40):
            shade1=palette[(i//2)%2+(j//2)%2]
            m.face(*[m.pt(pt(x,y),shade1) for x,y in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]])
    m.tube([pt(i,0) for i in range(40)],.234,CREAM,5,loop=True)
    turn(m,[(20.34,6.932),(20.797,6.968),(20.922,6.711)],salt,24)
    def check(x,y):
        return V((x,y,20.923+.414*(1.-clamp((x*x+y*y)/48.))))
    for j in range(-4,4):
        for i in range(-4,4):
            polygon=[]
            for x,y in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]:
                p=V((x*1.978,y*1.978,.0))
                if p.length>6.827:p=p.normalized()*6.827
                polygon.append(m.pt(check(p.x,p.y),palette[(i%2)+(j%2)]))
            m.face(*polygon)
    m.hoop((0.,0.,18.072),7.818,.443,CREAM,28,6)
    m.hoop((0.,0.,17.594),7.946,.365,glint,28,6)
    for d in (-1.,1.):
        m.tube([(4.274,-6.873,17.896),(4.682+d*3.678,-7.491+d*1.161,19.417),
                (4.961+d*4.713,-7.73+d*1.773,19.819),(5.027+d*4.973,-8.114+d*1.84,18.136),
                (4.399,-7.271,17.772)],.436,CREAM,6,3)
        m.tube([(4.399,-7.271,17.854),(5.367+d*1.141,-8.294,16.427),
                (6.764+d*1.496,-9.742+d*.957,13.074)],.328,CREAM,6,4)
    o.done()

def bee():
    o=Object("Saffron")
    m=o.Frame
    b=o.Brass
    body=[(-2.,11.2,12.),(.81,16.97,14.416),(5.,18.352,16.637),(8.,18.72,16.823),
          (10.,18.247,16.061),(15.06,15.939,15.479),(19.,12.,12.)]
    for j in range(len(body)-1):m.rings(body[j:j+2],BARK if j in [0,1,4] else POLLEN,24,cap=False)
    turn(b,[(-2.,12.728),(-1.41,13.273),(.457,13.682)],brass,24)
    # Indigo neckerchief. Threads turn around the collar and end in a
    # little sailor's knot. Eyes and antennae pivot from a separate part.
    m.hoop((.0,.0,16.167),(16.,15.),2.219,'196567',32,9)
    m.hoop((.0,.0,14.976),(16.567,15.917),.631,WAKE,32,7)
    for s in (-1.,1.):
        m.orb((s*3.972,-17.112,11.628),(2.61,1.412,6.12),'207378',12,6,
              (-.257,-s*.842,.0))
        m.orb((s*14.197,-13.463,8.972),(3.47,3.317,5.838),TAR,13,7,
              (s*.473,s*.578,s*.228))
        b.hoop((s*15.48,2.217,11.388),3.029,.817,brass,18,6,Y,Z)
    m.orb((0.,-16.847,14.853),3.547,sky,12,7)
    o.done()
    o=Object("PoppyFace")
    m=o.Frame
    b=o.Brass
    m.rings([(-14.,6.434,5.871),(-13.,10.776,10.013),(-10.,15.61,14.321),
        (-6.,18.132,16.757),(-1.,19.318,17.751),(4.,19.573,17.893),
        (10.,18.07,16.217),(15.,14.967,13.441),(18.43,10.372,9.331),
        (19.867,4.718,4.108),(20.241,1.236,1.123)],POLLEN,36,smooth=2,
        paint=lambda p,t,k:pigment('ed721d','ffe764',.34+.661*k+.19*cos(t+.734)))
    for j in range(18):
        a=TAU*j/18.
        m.orb((13.818*sin(a),-12.854*cos(a),-10.174),
              (3.91,2.316,2.458),'fff2b9' if j%2 else CREAM,9,5,(.117,.225,a))
    m.orb((.0,-15.327,-4.241),(6.864,2.913,4.171),'ffe69b',19,10)
    m.orb((.0,-18.462,-2.815),(1.658,.773,1.159),TAR,12,7)
    m.orb((-.647,-19.172,-2.438),(.422,.217,.196),CREAM,7,4)
    for s in (-1.,1.):
        with o.at((s*12.09,-13.223,-2.639),(-.181,.0,s*.796)):
            m.orb((0.,.0,.0),(3.018,.577,1.834),'f77e57',15,7)
            m.orb((0.,-.444,.0),(2.041,.227,1.243),'f66557',13,6)
            for j in range(3):
                x=(j-1)*1.268
                m.line((x-.219,-.663,-.48),(x+.23,-.657,.415),.124,'ffbc81',6)
        m.tube([(0.,-18.321,-4.233),(s*.831,-18.292,-4.934),
                (s*1.679,-18.222,-5.122),(s*2.779,-17.849,-4.542)],.194,BARK,6,4)
        m.tube([(s*4.441,-14.651,11.863),(s*6.842,-13.798,12.673),
                (s*9.147,-12.451,12.053)],.41,'a94f22',7,4)
        m.tube([(s*8.726,-1.,16.),(s*10.112,-1.,22.436),
                (s*14.773,-1.,29.898),(s*20.188,-1.,31.45)],1.107,TAR,9,4)
        b.orb((s*11.06,-1.,24.431),1.776,glint,9,5)
        b.orb((s*20.183,-1.,31.46),2.331,brass,12,6)
    for j in range(3):
        m.orb(((j-1)*2.627,-9.774,17.332),(2.722,4.912,2.842),POLLEN,
              12,6,(.643,.257,1.01))
    # A folded felt flower by the ear and a tiny ear screw for balance.
    daisy(o,(15.52,-8.01,12.283),6.996,CREAM,(.733,.519,.322),9,'f39112')
    m.orb((18.423,-2.883,10.468),(2.393,4.461,1.403),'738e36',10,6,(.412,.351,.479))
    m.orb((12.028,-7.935,16.348),(2.2,5.818,1.219),'418450',9,5,(-.337,.12,.361))
    o.done()

    o=Object("BeePearl")
    m=o.Frame
    m.orb((0.,0.,0.),(3.187,1.493,4.336),TAR,18,9)
    m.orb((0.,-.512,-.385),(2.851,1.216,3.624),BARK,16,8)
    m.orb((0.,-.873,.294),(2.341,1.281,3.069),'2b1d27',16,8)
    m.orb((-.994,-2.178,1.386),.932,'fff9e8',11,6)
    m.orb((.746,-2.035,-1.196),.372,'ffe490',8,5)
    m.orb((.031,-1.579,-2.932),(1.281,.378,.531),'ae5d32',10,6)
    o.done()

def flower_light():
    o=Object("PollenLamp")
    m=o.Brass
    # Brass clover backing, a lantern made from six folded paper petals.
    turn(m,[(-1.316,1.962),(1.328,2.612),(2.,4.932)],glint,20)
    for i in range(6):
        a=TAU*i/6.
        with o.at((0.,0.,1.44),(.0,.0,a)):
            m.tube([(0.,0.,.0),(.0,-5.275,1.61),(.0,-7.61,3.74),
                    (.0,-8.34,7.19),(.0,-7.144,8.372)],.439,glint,6,3)
            o.Lamp.orb((0.,-4.476,3.997),(3.273,4.453,2.381),
                       'fff4af',12,7,(-.698,.0,.0))
    turn(o.Lamp,[(.227,1.381),(1.86,4.758),(6.442,5.012),(8.627,3.564),
                (9.668,1.615)],POLLEN,21)
    o.done()

def wings():
    for s,t in [(-1.,'Port'),(1.,'Starboard')]:
        o=Object('Dew'+t)
        m=o.Frame
        p=o.Mica
        for i in range(2):
            with o.at((0.,0.,0.),(.0,s*(-.321 if i else .228),s*(.821 if i else .333)),1. if i==0 else .717):
                # Thin mica skin with raised enamel veins in a brass hoop.
                def point(d,c):
                    width=8.241*(d**.72)*max(.0001,1.-abs(2.*d-1.)**3)**.43
                    return V((s*27.92*d,4.271*d**2+.651*c*c,1.748*d+width*c))
                a=[]
                for j in range(20):
                    row=[p.pt(point(j/19.,i1*.25-1.),pigment('58baad','fffacc',j/19.)) for i1 in range(9)]
                    if a:p.bridge(a,row,False,s>0)
                    a=row
                ring=[point(i/19.,-1.) for i in range(20)]+[point(i/19.,1.) for i in reversed(range(1,19))]
                m.tube(ring,.46,glint,7,loop=True,axis=Y)
                for i1 in (-1.,1.):
                    m.tube([point(i/20.,(.0 if i<8 else i1*(i/20.-.4)*1.739)) for i in range(3 if i1==1. else 8,20)],.281,'fff4cb',6,axis=Y)
                m.orb(point(.697,.384),.841,salt,8,4)
        o.done()


def waterlight():
    # A star of folded paper. The petals sit on a veneer float. The
    # wick is a second part, so one can light it on contact with the sea.
    for k,c in enumerate(['f8705d','fff4c6','ef9c16']):
        o=Object("FlowerBoat"+str(k))
        m=o.Frame
        turn(m,[(-1.946,6.349),(-.273,9.311),(.96,9.698),(1.621,8.812)],LEAF,16)
        for j in range(12):
            a=TAU*j/12
            with o.at((0.,0.,.524),a,1. if j%2 else .827):
                # Join two creased halves. Inner petals are steeper.
                old=[]
                for q in range(6):
                    t=q/5.
                    y=-1.24-10.162*t
                    z=.11+2.08*t+(3.622 if j%2 else 6.328)*t**2.66
                    span=.34+2.681*sin(t*pi*.956)
                    line1=[]
                    for i in (-1,0,1):
                        v=V((i*span,y-.61*abs(i),z+.927*abs(i)))
                        col=pigment('ffa72c',c,.38+.631*t)
                        col=pigment(col,CREAM,.449*t**7)
                        line1.append(m.pt(v,shade(col,[.77,1.,.931][i+1])))
                    if old:
                        m.bridge(line1,old,False)
                        m.reverse_strip(line1,old)
                    old=line1
        turn(o.Glow,[(.844,2.825),(2.671,3.274),(4.177,3.095)],POLLEN,12)
        o.done()
    o=Object("Candle")
    turn(o.Glow,[(0.,.734),(.671,1.216),(1.97,1.417),(3.47,.96),
            (4.717,.472),(5.516,.027)],CREAM,9,
         paint=lambda v,t,k:pigment('ff9216','ffffcb',k*1.79))
    o.done()

def distance_boat():
    # A cut-down model for the walk home. The full table, panels,
    # shadows and glasses are only needed when visiting the float.
    o=Object("FarPunt")
    m=o.Frame
    m.rings([(-11.,122.,47.),(12.,142.,59.)],SEA,27,power=.591)
    m.rings([(12.,142.,59.),(19.,143.,59.4)],honey,27,power=.591)
    m.hoop((0.,.0,18.747),(143.,59.4),2.341,straw,32,5,
        warp=lambda p,t:V((143.*signpow(sin(t),.591),-59.4*signpow(cos(t),.591),p.z)))
    m.box((.0,.0,23.),(162.,75.,9.),COVE,edge=2.54)
    for j,x in enumerate(JUGS):
        for s in ([-1.,1.] if j<2 else [0.]):
            with o.at((x+8.21*s,19.,27.75)):
                turn(m,[(0.,6.3),(13.778,6.832),(22.176,3.052),(25.671,2.81)],
                    gold if j<2 else WAKE,8)
                turn(m,[(6.18,6.981),(12.51,6.991)],SEA if j<2 else salt,8)
    for s in (-1.,1.):
        for k in range(5):
            m.orb((s*(88.+7.*k),-24.-6.*(k%2),25.32),8.631,choice(leaves),7,4)
            m.orb((s*(88.+7.*k),-24.-6.*(k%2),31.71),5.136,choice(blossom),7,4)
    m.box((110.,1.,32.),(43.,42.,18.),cedar)
    for i in range(4):
        m.orb((110.+(2*(i%2)-1)*8.31,(2*(i//2)-1)*8.31,41.98),(7.37,7.34,10.263),POLLEN,8,4)
    with o.at((-111.,.0,26.),.146):
        m.orb((0.,0.,8.),(18.,16.,12.),TAR,11,6)
        m.hoop((.0,.0,7.944),(18.,16.),2.67,POLLEN,16,6)
        m.orb((0.,-4.,31.),(19.72,17.8,17.734),POLLEN,15,8)
        for s in (-1.,1.):
            m.orb((s*8.13,-19.,33.),(3.238,2.17,4.316),TAR,9,5)
            m.orb((s*15.3,-16.,32.),1.521,ROSE,6,4)
            m.line((s*7.321,-4.,43.),(s*19.723,-4.,61.),1.231,TAR,6)
            o.Glow.orb((s*19.723,-4.,62.),8.162,'ffe854',10,5)
            m.orb((s*18.337,11.,19.),(8.,5.,15.),WAKE,8,6,(-.38,s*.742,.16))
        m.orb((0.,-21.,29.),1.639,TAR,7,4)
    o.done()

if __name__=='__main__':
    begin()
    hull()
    counter()
    pitcher()
    one_lemon()
    coupe()
    jar()
    bee()
    flower_light()
    wings()
    waterlight()
    distance_boat()
    finish("props/flowerboat")
