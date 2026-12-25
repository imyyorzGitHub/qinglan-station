"""Quiet Cove. A real hollow spiral, four sizes, two pairs of walking
legs, chelae, eye stalks and antennae. For the exchange sequence each
shell has a separate pivot and can remain on the beach after a move.
Shared units are centimetres with local forward pointing down Y.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

# Ground, broad spiral band, sutures, speckles, throat.
PAINT=[
  ('85d3bd','267e86','23506b','defff1','226667'),
  ('ffc68d','e35d36','983632','fff3a4','ac4831'),
  ('afbdf5','5366b6','474482','f8edff','443664'),
  ('ffe477','e3832b','954229','fff7da','994536')]

def band(x,c,w):
    return step(w,0.,abs(x-c))

def house(number):
    o=Object("Conch"+str(number))
    m=o.Frame
    base,belt,umber,foam,heart=PAINT[number]
    rib=19
    turns=3.286
    count=92
    sides=27
    def spine(t):
        s=exp(-.163*t)
        high=(1.-s)*14.77
        a=V(((s*cos(t)-1.)*4.794+high*.168, s*4.63*sin(t)+high*.614-2.734,6.687+high))
        radial=V((cos(t),sin(t),.0))
        up=V((sin(t)*.414,-cos(t)*.414,.911)).normalized()
        return a,s,radial,up
    def shell(t,a,scale=1.):
        point,k,v,w=spine(t)
        flare=1.+.084*step(.37,.0,t)
        # The shell lip swells into the first whorl to the left, folds
        # back under the chin, and curls outward above the eye stalks.
        l=step(.72,.0,t)
        flute=.097*cos(3.*a+.317)+.056*cos(5.*a)
        point.y+=l*(.097+1.41*sin(a)+.729*cos(2.2*a))+l*.63
        point.x+=l*(-1.357+.773*sin(a))
        flare*=1.+l*(flute-.097*sin(a))
        bump=.063*pow(.5+.5*cos(t*rib),2.8)*step(.0,.471,t)
        edge=.043*band(a,.912,.34)
        growth=1.+edge+bump+.009*cos(a*7.17+t*.723)
        return point+(v*6.842*cos(a)+w*6.448*sin(a))*scale*k*growth*flare
    old=None
    inside=[]
    for j in range(count+1):
        # More sections on the broad, first whorl than near the point.
        t=TAU*turns*((j/count)*.213+(j/count)**2*.787)
        row=[]
        for i in range(sides):
            a=TAU*i/sides
            point=shell(t,a)
            waves=sin(t*6.931+.9*sin(a*6.2+t*.3)+1.13*number)
            shade1=band(a,.26+.1*waves,.44)+band(a,5.47+.057*waves,.341)
            shade2=.528*band(a,1.26,.336)+.76*band(a,4.924,.317)
            c=pigment(base,belt,.185+.63*max(0.,waves)+.893*shade1+shade2)
            c=pigment(c,umber,.76*band(a,1.675,.473)+.32*step(.1,-.86,waves))
            c=pigment(c,foam,.56*band(a,.83,.284)+.695*band(a,5.87,.197))
            c=pigment(c,foam,.91*step(.286,.0,t))
            row.append(m.pt(point,c))
        if j==0:outer=row
        if old is not None:m.bridge(row,old)
        old=row
    m.close(old,True)
    c,k,v,w=spine(turns*TAU)
    m.orb(c,(.47,.535,.64),base,10,5)
    edge=[shell(0,i*TAU/sides) for i in range(sides)]
    m.tube(edge,[.69+.177*cos(i*TAU/sides) for i in range(sides)],'fff4ce',7,loop=True,axis=Y)
    m.tube([shell(.11,(3.01+j*.167),1.) for j in range(17)],.37,'f5c980',7,axis=X)
    # Turn the lip inward into the aperture. The unoccupied shell
    # reads as a little dark doorway, even from the high camera.
    old=outer
    for depth,q,col in [(0.,.913,'ffd589'),(.034,.884,'f99d6f'),(.18,.843,heart),(.426,.741,'612838'),(.713,.586,'351d35'),(.931,.34,'201730')]:
        row=[m.pt(shell(depth,i*TAU/sides,q),pigment(col,'f2a25a',.19+.15*cos(TAU*i/sides*8.))) for i in range(sides)]
        m.bridge(old,row)
        old=row
    m.close(old)
    m.tube([shell(.113+j*.002,3.1+j*.087,.859) for j in range(14)],.167,'ffeabf',6,axis=X)
    for row,a in enumerate([.613,5.784]):
        for j in range(19):
            t=.173+TAU*(j+.5*row)/19
            p=shell(t,a,1.001)
            k=exp(-t*.163)
            e=.42*k*(1. if row==0 else .718)
            m.orb(p,(e,e,e*.896),foam,7,4)
    for j in range(15):
        t=.374+TAU*j/13.
        p=shell(t,1.047,.983)
        k=exp(-t*.163)
        m.orb(p,(.729*k,.758*k,.699*k),pigment(base,foam,.526),8,4)
    if number==3:
        # A distinct white whorl on the first and largest vacancy.
        m.tube([shell(.371+j*.086,.416,1.012) for j in range(18)],.217,'fff7d2',5,axis=Z)
    o.done()

CARMINE='c53431'
PEACH='ff9967'
SATSUMA='f36037'
LEMON='ffdb80'
RUST='a73330'
FLECK='ffc780'
CHOCOLATE='592431'

def crab():
    # Origin at the centre of the shell footprint. The body can bridge
    # the two openings while the last pair of legs release their grip.
    o=Object("Hermit")
    m=o.Frame
    m.tube([(0,2.12,7.2),(0,-2.11,6.54),(0,-5.96,5.962),(0,-8.72,6.29)],
           [(2.49,2.03),(3.433,3.04),(4.24,3.32),(3.43,2.74)],CARMINE,n=16,res=2,axis=X,
           paint=lambda p,a,t:pigment('edb596',CARMINE,step(.13,.577,t)))
    m.orb((0,-8.136,6.471),(5.057,3.827,3.977),SATSUMA,21,12,power=.824,
           grad=lambda p,a,t:pigment(pigment('fce284','ff884e',step(4.4,7.26,p.z)),CARMINE,step(6.988,10.274,p.z)))
    # Lower mouth shield. A faint line under the rostrum.
    m.orb((0,-11.36,5.431),(2.297,.648,1.467),'ffdb88',14,6)
    m.tube([(-1.35,-11.941,6.005),(-.707,-12.117,5.614),(.19,-12.149,5.514),(1.07,-11.958,5.923)],
            [.141,.179,.156,.064],CHOCOLATE,6,res=2,axis=Z)
    for s in [-1,1]:
        for j in range(3):
            a=s*(.386+j*.347)
            m.orb((3.801*sin(a),-8.57-3.444*cos(a),7.434+j*.024),(.231,.234,.15),FLECK,7,4)
        m.orb((3.061*s,-11.136,6.41),(.831,.291,.354),'f5583c',9,5,rot=(0.,s*.063,s*.61))
        m.orb((2.03*s,-8.97,9.82),(1.323,1.31,1.034),CARMINE,10,5)
        m.tube([(1.189*s,-11.401,7.806),(1.461*s,-12.663,8.644),(1.904*s,-13.504,8.878)],
               [.214,.159,.037],'d34429',6,res=2,axis=Z)
        m.tube([(1.473*s,-12.676,8.608),(1.33*s,-13.436,9.191)],[.087,.023],PEACH,5)
    o.done()
    # Eye stalks and spiralling, salted tips.
    o=Object("Eyestalk")
    m=o.Frame
    m.tube([(0.,0.,-.216),(.0,-.28,1.56),(.0,-.46,2.934),(.0,-.612,4.17)],
           [.894,.722,.711,1.132],PEACH,10,axis=X,
           paint=lambda p,a,t:pigment(CARMINE,LEMON,step(.0,.86,t)))
    m.orb((0.,-.59,4.317),(1.04,1.148,1.536),'fff5ce',15,9)
    m.orb((0.,-.902,4.618),(1.095,1.201,1.433),'311e29',15,9,
          grad=lambda p,a,t:pigment('9e4f30','251927',step(3.3,4.68,p.z)))
    m.orb((-.31,-2.014,5.061),(.39,.196,.487),'fffdf4',10,6)
    m.orb((.444,-1.91,4.117),(.137,.124,.172),'ffc398',8,5)
    o.done()
    o=Object("Whisker")
    m=o.Frame
    m.tube([(.0,.0,.0),(.0,-1.84,1.78),(.0,-4.51,2.71),(.0,-8.567,2.74),(.0,-11.41,1.311)],
          [.244,.191,.117,.087,.044],PEACH,6,res=3,axis=X,
          paint=lambda p,a,t:pigment('ffbc5b','b63724',step(.1,-.1,sin(t*28.12))))
    o.done()

def chela():
    for s in (1,-1):
        key='L' if s==1 else 'R'
        shell='da463c' if s==1 else 'f56437'
        shaded='8f2a48' if s==1 else 'a72938'
        o=Object("Chela"+key)
        m=o.Frame
        m.tube([(0.,0.,.0),(2.147*s,-.689,-1.18),(3.372*s,-2.37,.033),(2.619*s,-5.274,1.)],
               [1.27,1.636,1.38,1.456],shell,n=9,res=2,axis=X)
        m.orb((2.163*s,-6.274,1.07),(2.426,3.191,2.387),shell,14,9,power=.717,
            grad=lambda p,a,t:pigment(shaded,shell,step(-1.3,2.902,p.z)))
        m.tube([(2.91*s,-7.96,1.28),(2.704*s,-9.63,1.529),(1.727*s,-10.876,1.68),(.243*s,-11.491,1.914)],
               [1.143,.92,.614,.173],shell,n=9,res=2,axis=Z,
               paint=lambda p,a,t:pigment(shaded,'ffdfa3',step(.179,.93,t)))
        for j in range(3):
            m.orb((s*(2.41+.728*j),-6.841+.659*j,3.351-.324*j),(.287,.396,.213),FLECK,7,4)
        o.done()
        o=Object("Dactyl"+key)
        m=o.Frame
        m.tube([(0,0,.0),(-.513*s,-1.481,.424),(-.762*s,-2.833,.815),(-.319*s,-3.966,1.29),(.19*s,-4.17,1.444)],
                [1.276,1.113,.684,.449,.114],shell,n=9,res=2,axis=X,
                paint=lambda p,a,t:pigment(shaded,'ffebbb',step(.203,.85,t)))
        o.done()

def legs():
    o=Object("CrabArm")
    m=o.Frame
    m.tube([(0,.0,.0),(0,-1.51,.0),(.0,-2.46,.347),(.0,-4.731,.289),(0.,-6.82,.0)],
           [1.334,1.2,1.334,1.153,.737],CARMINE,n=8,axis=X,
           paint=lambda p,a,t:pigment(RUST,PEACH,step(.0,.89,t)))
    m.orb((0,-6.793,0),1.168,LEMON,9,5)
    o.done()
    o=Object("CrabToe")
    m=o.Frame
    m.tube([(.0,.0,.0),(.0,-1.02,.0),(.0,-2.963,.019),(.0,-5.87,.068),(.0,-6.64,.011),(.0,-8.81,-.311),(.0,-9.97,-.213)],
          [.89,1.118,1.046,.774,.664,.369,.093],CARMINE,n=8,axis=X,
          paint=lambda p,a,t:pigment(pigment('e6442a',RUST,step(.0,.88,t)),LEMON,1. if t>.786 or abs(t-.53)<.068 else 0.))
    o.done()

def coast():
    # Pebbles, sun-dried eelgrass and seedpods. Clusters share a
    # pivot, and the game fits each one to the slope of the sand.
    random.seed(3328)
    tones=['789793','465763','4a6563','808482','b48b6d','dac19c','ab936e']
    for i in range(3):
        o=Object("Shingle"+str(i))
        m=o.Frame
        for j in range(8):
            h=rnd(1.121,2.84)*(2.2 if j==0 else 1.)
            x,y=rnd(-13.4,13.4),rnd(-8.13,8.13)
            co=choice(tones)
            c=V((x,y,-.271))
            m.orb(c,(h*1.811,h*1.072,h),co,9,5,(.113,-.21,rnd(0,6)),.699,
                  grad=lambda p,a,t:pigment(shade(co,.71),shade(co,1.39),step(-.51,1.48,t)))
            if j%3==0:
                for q in range(3):
                    m.orb(c+Z*(h*.898)+X*h*(q-1)*.49,(.332,.285,.281),shade(co,1.66),6,3)
        for j in range(28):
            p=(rnd(-20.16,19.131),rnd(-11.3,12.1),.089)
            m.orb(p,(rnd(.314,1.094),rnd(.233,.821),rnd(.185,.46)),choice(tones+['ffd6a1','fff484','f27e5a']),6,3)
        if i!=1:
            for n in range(5):
                r=rnd(6.,16.)
                d=(-1 if n%2 else 1)*r
                path=[(2,0.,-.3),(1.-n*.37,2.,1.31),(-1+n*2.,4,.681),(d*.691,7.5,.171),(d,n*3.,.639),(d+n,9.+n*1.295,.184)]
                m.tube(path,[.12,.629,1.41,.88,.85,.191],choice(['638154','49794b','88863f','778541']),6,res=2,axis=X,ratio=.176)
        o.done()
    o=Object("Kelp")
    m=o.Frame
    p=[(-23.31,1.34,.61),(-5.3,1.33,2.611),(7.2,-1.66,1.97),(17.8,1.5,1.5),(27.4,.96,1.17)]
    m.tube(p,[1.23,2.51,3.,1.397,.418],honey,9,res=2,
           paint=lambda p,a,t:pigment('88694a','ebce97',step(-.3,.87,cos(a*4.376+sin(t*3.14)))))
    m.tube([(-8.,.62,.798),(-5.414,3.869,3.71),(-6.128,7.892,4.121),(-4.23,12.661,5.27)],[2.12,1.29,.75,.43],'ac8461',7,res=2,axis=Z)
    for j in range(8):
        s=j%2*2-1
        t=rnd(-21.,11.)
        m.tube([(t,.23,.15),(t+3.,.74*s,1.09),(t+6.,4.3*s,1.384),(t+11.,6.87*s,.732),(t+15.71,4.*s,.817)],
               [.053,.89,1.23,1.873,.799],choice(['6a842d','749840','538050','508867']),7,res=3,axis=Y,ratio=.257)
        m.orb((t+13.1,s*4.22,.67),(1.421,1.1,.814),'969436',8,4)
    o.done()

def valance():
    # Two bent brass brackets fit over the wooden bars on the arched
    # bakery window, 142 cm from stile to stile. The little swinging
    # ornaments are joined to these parent pivots by the game.
    o=Object("CradleRail")
    m=o.Frame
    for s in (-1.,1.):
        x=s*57.
        m.tube([(x,20.,.0),(x,7.,3.6),(x,2.,3.),(x,-.3,.51),(x,-.41,-1.2)],[1.15,1.28,1.31,1.15,.87],oak,8,res=3)
        m.line((x,14.61,.8),(x,22.21,.8),3.2,straw,12,ratio=.71)
        m.hoop((x,.0,.0),2.44,.86,'ffb044',16,6,Y,Z)
        m.orb((s*62.,.0,.0),3.12,'d88c39',12,6)
        m.orb((s*63.6,-.91,.92),1.411,'fff5ac',8,5)
    m.line((-62.,0.,0.),(62.,0.,0.),1.92,cedar,11)
    m.line((-60.5,-1.36,1.23),(60.51,-1.36,1.23),.41,'f9ba6e',5)
    for j in range(3):
        for k in (-1,0,1):
            m.hoop(((j-1)*37.+k*1.36,.0,.0),2.1,.69,'a03829',16,6,Y,Z)
    o.done()
    # Visible lengths include the cord but stop at the eyelet. The back
    # loop passes through the existing hole in the clay trade token.
    for j,(length,color) in enumerate(zip((20.1,29.6,15.6),('1bb2a7','ff7949','8887dd'))):
        o=Object("Garnet"+str(j))
        m=o.Frame
        m.line((0,0,-2.),(0,0,-length+.8),.636,cherry,8)
        m.hoop((.0,.0,-length+1.51),1.97,.51,'ffb737',16,6,Y,Z)
        for d,r,c in [(3.7,1.63,'ffbd37'),(6.9,2.347,color),(9.81,1.338,'ffe6b6'),(length-3.3,1.32,straw)]:
            m.orb((0.,0.,-d),(r,r,r*.827),c,10,6)
            m.orb((-r*.376,-r*.811,-d+r*.338),r*.224,'fffed8',6,4)
        o.done()

if __name__=='__main__':
    begin()
    for i in range(4):house(i)
    crab()
    chela()
    legs()
    coast()
    valance()
    finish("props/rockpool")
