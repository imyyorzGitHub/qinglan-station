"""Lin's hand-me-down pastry mould, in centimetres.

The brackets take the same maple roller Xiaoman uses for individual
pieces. Each inlaid roundel rides on its own spindle. The enamel swallow
is made of three hinged parts on the front clasp.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

deep='122f36'
teal='13756c'
pool='328d80'
blue='185969'
sky='6bc4af'
cream='ffe4a0'
pearl='fff5d6'
ruby='ba401d'
berry='ed6e27'
wood='b7582b'
heart='773625'
honey='d68437'
rose='ff9e68'
gold='e7a03c'
sun='ffdb6b'
lit='ffec9a'
brass='94562d'
leaf='7cb069'
dies=(-33.9,-11.3,11.3,33.9)

def rivet(m,p,r):
    p=V(p)
    m.orb(p,(r,r,r*.48),gold,8,4)
    m.line(p+V((-.42*r,-.24*r,.44*r)),p+V((.42*r,.24*r,.44*r)),r*.072,heart,4)

def blossom(m,p,s):
    p=V(p)
    for i in range(5):
        a=i*TAU/5
        m.orb(p+V((cos(a)*s*.578,sin(a)*s*.578,0)),(s*.511,s*.359,s*.137),pearl,7,4,(0,0,a))
    m.orb(p+Z*.174*s,s*.296,berry,7,4)

def frame():
    o=Object('MouldShoes')
    m=o.Held
    for s in (-1,1):
        with o.at((50.73*s,0,0)):
            m.box((0,0,1.25),(8.22,32.46,2.97),heart,edge=.91)
            m.box((0,0,2.5),(7.85,31.74,1.37),wood,edge=.45)
            for pos in (-11.15,11.15):
                with o.at((0,pos,3.1)):
                    m.line(-Z*.23,Z,3.29,teal,14)
                    m.hoop(Z*.94,3.11,.221,sun,14,5)
                    m.line(Z*.7,Z*6.21,1.313,brass,12)
                    m.line(Z*6.08,Z*7.9,.86,cream,10)
            m.box((s*3.7,0,4.11),(1.11,9.2,6.22),brass,edge=.33)
            m.box((s*4.11,0,4.41),(.6,7.4,4.74),pool,edge=.19)
    o.done()
    # Helix has unit height 10 cm. Both ends stay seated throughout.
    o=Object('LoafSpring')
    m=o.Held
    coil=[(2.211*cos(i*TAU/12),2.211*sin(i*TAU/12),10.*i/54.) for i in range(55)]
    m.tube(coil,.304,cream,6)
    m.tube([(0,0,0),(0,0,10)],.881,gold,10)
    o.done()

def trim(o,s):
    m=o.Held
    # Hexagonal feet of the worn brass roller bearings.
    x=s*14.8
    m.box((x,15.712,.4),(5.6,4.45,5.76),heart,edge=.46)
    m.box((x,27.12,.4),(4.451,24.15,3.863),teal,edge=.64)
    m.box((x,27.29,2.352),(3.157,22.388,.672),pool,edge=.254)
    m.line((x,17.31,2.79),(x,36.07,2.79),.281,sky,5)
    for sign in (-1,1):
        m.line((x+1.67*sign,16.22,2.27),(x+1.67*sign,37.6,2.27),.262,sun,5)
    for k in range(4):
        rivet(m,(x,18+5.871*k,2.857),.587)
    # An open cradle for a roller of radius 3.49 cm.
    with o.at((x,41.3,4.6)):
        for i in (-1,1):
            half=[(1.783*i,4.274*sin(a),-4.274*cos(a)) for a in [j*.157 for j in range(-11,12)]]
            m.tube(half,.718,gold,7)
            for end in [half[0],half[-1]]:m.orb(end,.812,lit,8,4)
        for d in (-1,1):
            m.line((-1.62,d*4.19,.33),(1.62,d*4.19,.33),.61,brass,7)

def side(o,s):
    m=o.Held
    x=50.73*s
    m.box((x,0,.36),(8.56,31.61,7.18),teal,edge=1.713)
    m.box((x,0,3.74),(6.82,28.715,1.12),blue,edge=.496)
    for d in [-1,1]:
        with o.at((x,d*11.15,4.283)):
            m.rings([(-.23,2.854,2.854),(.457,2.766,2.766),(.541,2.41,2.41)],gold,18)
            m.hoop(Z*.541,2.313,.211,lit,18,5)
            m.orb(Z*.458,(1.79,1.79,.594),brass,13,5)
            m.line((-.78,-.63,1.021),(.78,.63,1.021),.18,heart,5)
    # The two side handles also turn the wooden alphabet of recipes.
    with o.at((x,0,4.3)):
        m.line(Z*-.3,Z*2.531,1.78,gold,14)
        m.rings([(1.715,2.,2.),(2.91,3.559,3.559),(4.77,3.87,3.87),(5.11,3.718,3.718),(5.98,3.173,3.173)],ruby,18)
        m.hoop(Z*5.377,3.49,.217,gold,18,5)
        m.orb(Z*5.71,(3.038,3.038,.552),berry,16,5)
        m.tube([(-.85*s,-1.779,6.272),(1.04*s,0,6.482),(-.85*s,1.779,6.272)],.465,pearl,7)
    for i in (-1,1):m.orb((x,i*6.451,4.391),(.533,.892,.251),gold,8,4)

def trim_face(o):
    m=o.Held
    m.box((0.,0.,-.02),(99.7,30.41,6.092),heart,edge=1.473)
    m.box((0.,0.,.22),(99.4,30.707,4.02),wood,edge=.765)
    m.box((0.,0.,1.237),(98.6,30.071,2.914),honey,edge=.961)
    m.box((0.,0.,2.53),(96.32,28.562,1.163),deep,edge=.463)
    m.box((0.,0.,3.01),(95.05,27.46,.894),teal,edge=.404)
    m.box((0.,0.,3.252),(93.54,25.6,.56),pool,edge=.217)
    # Star points in the spaces where the four round medallions meet.
    for x in (-45.2,-22.6,0,22.6,45.2):
        for sign in (-1,1):
            m.line((x,sign*11.63,3.629),(x,sign*2.86,3.629),.148,sky,5)
            for i in (-1,1):
                for j in (0,1,2):
                    m.orb((x+i*(.73+j*.575),sign*(4.228+j*1.854),3.613),
                          (.424,1.179+j*.281,.19),cream if j%2==0 else sun,7,4,(0,0,-.694*i*sign))
            if abs(x)<43.:
                blossom(m,(x,10.94*sign,3.79),1.87)
            else:rivet(m,(x,10.81*sign,3.707),.774)
        m.box((x,0.,3.611),(1.41,1.41,.338),lit,(0,0,.786),edge=.122)
    for s in (-1,1):
        m.line((-45.48,s*12.985,3.451),(45.48,s*12.985,3.451),.216,sun,6)
        for j in range(27):
            t=rnd(-42.,41.)
            a=rnd(-.91,.91)
            m.line((t,s*15.376,a),(t+rnd(.7,5.12),s*15.376,a+.157),rnd(.049,.118),honey if j%2 else heart,4)
    for x in dies:
        with o.at((x,0.,3.59)):
            m.rings([(-.51,10.57,10.57),(.087,10.808,10.808),(.635,10.276,10.276)],deep,32)
            m.hoop(Z*.615,10.427,.391,gold,32,6)
            m.hoop(Z*.825,10.288,.182,lit,32,5)
            m.hoop(Z*.62,9.704,.214,brass,32,5)
            for i in range(12):
                a=TAU*i/12+.131
                m.orb((9.749*cos(a),9.749*sin(a),.883),.272,lit,6,4)

def beak(o):
    m=o.Held
    # When the pin leaves, the waves and their dotted reflection appear.
    with o.at((0,-15.491,-.246),(pi/2,0,0)):
        m.box((0,0,0),(26.84,6.157,.929),gold,edge=.3)
        m.box((0,0,.442),(25.994,5.547,.961),blue,edge=.39)
        for s in [-1,1]:
            rivet(m,(s*11.157,0,.977),.657)
            for j in range(4):
                x=(1.42+2.351*j)*s
                curve=[(x+s*1.168*u,sin(u*pi*.5)*.314-.454,.936) for u in [-1.,-.5,0.,.5,1.]]
                m.tube(curve,.132,sky,6)
                m.line((x-.921,-1.742,.944),(x+.648,-1.742,.944),.089,teal,5)
        m.hoop(Z*.989,1.144,.219,gold,16,5)
        m.orb(Z*1.031,(.721,.721,.354),deep,11,5)

def catkin(m):
    # The dark blue cap, vermilion throat and fork of a barn swallow.
    for s in (-1,1):
        spine=[(.0,.16,-.03),(s*.457,-1.201,-.13),(s*1.289,-2.063,-.057),(s*2.66,-2.899,.173)]
        m.tube(spine,[.631,.667,.493,.081],brass,8,3,axis=X,ratio=.461)
        m.tube([V(p)+Z*.144 for p in spine],[.584,.597,.348,.047],cream,8,3,axis=X,ratio=.44)
        m.line((s*.432,.27,.0),(s*1.361,.294,.0),.298,gold,8)
    m.orb((0,-.093,.063),(1.196,1.689,.736),gold,15,8)
    m.orb((0,-.339,.211),(1.061,1.571,.728),pearl,15,8)
    m.orb((0,1.145,.27),(1.14,1.117,.798),deep,16,8)
    m.orb((0,1.473,.766),(.863,.667,.417),blue,14,7)
    m.orb((0,.731,.894),(.814,.628,.341),ruby,15,7)
    m.orb((-.266,.796,1.153),(.233,.124,.096),rose,11,4)
    m.line((0,1.952,.423),(0,2.792,.377),[.485,.035],sun,7,ratio=.566)
    for s in [-1,1]:
        m.orb((s*.77,1.221,.883),.235,deep,10,5)
        m.orb((s*.811,1.319,1.033),.113,pearl,9,5)
        m.orb((s*.89,.203,.631),(.183,.4,.167),lit,10,6,(0.,0.,-.29*s))

def feather(m,s):
    # At eight Lan cut the left one. The next year she could span
    # another two centimetres between her fingers.
    length=s*(.762 if s<0 else 1.)
    libs=[
        ([(.0,.0),(1.441,.316),(4.788,1.387),(7.193,1.717),(8.826,1.806)],[.601,1.083,.923,.544,.037]),
        ([(.3,.0),(1.847,.022),(3.67,.044),(5.873,.436),(7.901,.671)],[.591,.987,.756,.466,.035]),
        ([(.372,.0),(1.93,-.137),(3.854,-.537),(6.481,-.512)],[.468,.961,.632,.032]),
        ([(.63,.0),(1.811,-.568),(2.92,-.971),(4.503,-1.6)],[.411,.726,.564,.028])]
    for j,(row,rs) in enumerate(libs[::-1]):
        p=[(a*length,b,-.211+.094*j+.13*cos(a*.431)) for a,b in row]
        m.tube(p,[(r+.066,.23+.133*r) for r in rs],brass,8,3,axis=Y)
        m.tube([V(pt)+Z*.122 for pt in p],[(r+.043,.219+.149*r) for r in rs],sun,8,3,axis=Y)
        m.tube([V(pt)+Z*.288 for pt in p],[(max(.016,r-.071),.136+.112*r) for r in rs],
               pearl if j in (1,3) else cream,9,3,axis=Y)
    m.orb((1.603*length,.054,.604),(1.261,.742,.197),teal,13,6,(0.,0.,s*.221))
    m.orb((1.814*length,.191,.745),(.731,.312,.12),sky,11,6,(0.,0.,s*.221))
    m.orb((s*.418,.013,.693),.273,lit,9,4)

def swallow():
    o=Object('SwallowPin')
    with o.at((0.,0.,0.),(pi/2,0,0)):catkin(o.Held)
    o.done()
    for s,name in [(-1,'SealWingShort'),(1,'SealWingLong')]:
        o=Object(name)
        with o.at((0.,0.,0.),(pi/2,0,0)):feather(o.Held,s)
        o.done()
    # Enamel spot marking the chosen pastry, set on the corner of a die.
    o=Object('SwallowSeal')
    m=o.Held
    m.rings([(-.647,2.692,2.692),(-.275,3.442,3.442),(.293,3.417,3.417),(.514,3.079,3.079)],brass,24)
    m.line(Z*.449,Z*.674,3.121,blue,24)
    m.hoop(Z*.517,3.22,.234,sun,24,6)
    m.hoop(Z*.619,3.117,.092,lit,24,5)
    # A six centimetre token calls for a cut silhouette, not a reduction
    # of all three joints. Leave sky between the primaries and the fork.
    def enamel(outline,z,c):
        area=sum(x*y1-y*x1 for (x,y),(x1,y1) in zip(outline,outline[1:]+outline[:1]))
        if area<0:outline=outline[::-1]
        base=[m.pt((x,y,.637),gold) for x,y in outline]
        top=[m.pt((x*.984,y*.984,z),c) for x,y in outline]
        m.bridge(base,top)
        m.close(top)
    with o.at((-.134,.181,.0)):
        for s in [-1,1]:
            k=s*(.861 if s<0 else 1.)
            enamel([(x*k,y) for x,y in [(.25,.397),(1.13,1.071),(2.161,1.328),
                (2.724,1.335),(2.097,.581),(1.683,.394),(2.121,.327),(1.322,-.122),
                (1.48,-.2),(.691,-.53),(.173,-.41)]],1.053,pearl)
            enamel([(.16*s,-.15),(.674*s,-.741),(1.613*s,-1.951),
                    (.84*s,-1.731),(-.114*s,-1.037)],1.082,cream)
        enamel([(-.396,1.141),(.0,1.957),(.396,1.141)],1.164,sun)
        m.orb((.0,.037,1.142),(.666,1.414,.296),pearl,12,6)
        m.orb((.0,.789,1.362),(.568,.57,.342),ruby,10,5)
        m.orb((-.191,.931,1.641),.124,rose,7,4)
    o.done()
    o=Object('PinSpark')
    m=o.Held
    for a in [0.,pi/2]:
        with o.at((0.,0.,0.),(pi/2,-a,0.)):
            m.tube([(-1.,0,0),(.0,.0,.0),(1.,0,0)],[.011,.235,.011],lit,5,axis=Y)
    o.done()

def iron():
    o=Object('SwallowMould')
    trim_face(o)
    for s in (-1,1):
        side(o,s)
        trim(o,s)
    beak(o)
    o.done()

def seal(kind):
    o=Object(['PieRelief','TwirlRelief','WheatRelief'][kind])
    m=o.Held
    plate=[ruby,blue,deep][kind]
    base=[berry,teal,blue][kind]
    m.rings([(-.77,8.371,8.371),(-.14,9.27,9.27),(.587,9.031,9.031),(.829,8.386,8.386)],plate,30)
    m.line(Z*.819,Z*.928,8.352,base,32)
    m.hoop(Z*.879,8.87,.193,cream if kind<2 else pool,32,4)
    m.hoop(Z*.981,8.263,.141,gold if kind<2 else teal,28,4)
    with o.at((0,0,.99)):
        if kind==0:
            # A crimped pastry with woven strips of pale dough.
            m.rings([(-.216,6.445,6.445),(.37,7.061,7.061),(.833,6.12,6.12)],
                    '953221',24)
            m.orb((0,0,.498),(5.792,5.792,.791),'cf3d13',22,5)
            for j in range(20):
                a=TAU*j/20
                m.orb((6.232*cos(a),6.232*sin(a),.917),(.923,1.34,.558),
                      gold if j%2 else sun,7,4,(0,0,a+.26))
            for n in range(2):
                with o.at((0,0,0),.759+n*pi*.5):
                    for j in range(-2,3):
                        d=2.415*j
                        r=sqrt(5.846**2-d**2)
                        pts=[]
                        for i in range(11):
                            v=r*(i*.2-1.)
                            z=1.826-.012*(v*v+d*d)+.309*cos((v/2.415+j+n)*pi)
                            pts.append((d,v,z))
                        m.tube(pts,.539,pearl if n else cream,6,axis=X,ratio=.628)
            for j in range(4):
                a=pi*.5*j+.21
                m.orb((3.388*cos(a),3.388*sin(a),1.233),(.326,.492,.168),rose,6,4,(0,0,a))
        elif kind==1:
            # An uninterrupted sugar spiral and a pair of candied leaves.
            m.orb((0,-.816,.427),(6.095,5.628,.922),brass,22,5)
            m.orb((0,-.883,.742),(5.692,5.368,.824),honey,22,5)
            points=[]
            for j in range(54):
                t=j/53.
                a=t*TAU*2.273-.449
                r=.519+t*5.41
                points.append((r*cos(a)-.164,r*.895*sin(a)-1.,1.827-.71*t*t))
            m.tube(points,[.705+.223*sin(pi*j/53.) for j in range(54)],cream,7)
            m.orb((-1.601,3.081,2.136),(1.973,1.869,1.24),ruby,12,6)
            m.orb((-2.023,3.562,3.231),(.624,.429,.167),rose,7,4)
            m.tube([(-1.12,4.401,2.739),(-1.14,5.759,2.281),(-.485,6.78,1.372)],.231,cream,6)
            m.orb((1.593,4.392,2.112),(2.636,1.163,.693),'9ec85e',11,5,(0,-.181,.513))
            m.line((-.24,3.527,2.64),(3.55,5.377,2.963),.129,lit,5)
        else:
            # The fourth place is sometimes left free.
            with o.at((0,0,0),-.389):
                m.line((0,-5.927,.232),(0,4.023,.231),.273,sky,6)
                for i in range(3):
                    for s in [-1,1]:
                        m.orb((1.514*s,-1.71+1.974*i,.315),(.717,1.742,.323),sky,8,4,(0,0,-s*.816))
                m.orb((0,4.491,.316),(.887,1.91,.472),sky,8,4)
    o.done()

begin()
frame()
iron()
swallow()
for i in range(3):seal(i)
finish('props/biscuit')
