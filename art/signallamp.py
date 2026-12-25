"""Gimballed paper whale for the hand-in-hand walk.
Local zero is the centre of the turned wood grip, Z up, nose at -Y.
Each transverse stay touches the loft. The flukes, shell and silk ribs
move continuously across stations; the cord ends above the flexible span.
"""
from pathlib import Path
import sys,bisect
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from skywhale import gem

indigo='12395c'
wave='206496'
silk='319bb4'
sea='6fe6d9'
wax='fff4c4'
glaze='ffaf44'
berry='e53c21'
red='a22321'
blush='ff8969'
warm='ffcb73'
shadow='311f37'
ink='132038'
band='984d27'
gold='f3942c'
cork='753c2e'

# Longitudinal stations, half breadth and asymmetric vertical radii.
RIB=curve([(-17.26,.09,.07,.09,-23.21),(-17.11,2.193,1.75,1.45,-23.12),
    (-16.36,4.49,3.715,3.003,-22.94),(-14.86,6.794,5.436,4.979,-22.72),
    (-11.821,9.075,7.58,6.311,-22.31),(-7.88,10.117,8.686,6.974,-22.19),
    (-4.44,10.287,8.99,7.411,-22.09),(-.418,9.62,8.411,7.234,-21.94),
    (3.73,7.631,6.806,6.513,-22.21),(7.892,5.276,4.805,4.831,-22.37),
    (11.218,3.291,3.123,3.16,-21.631),(14.751,2.407,2.228,1.787,-19.787),
    (17.895,2.438,1.671,1.368,-17.987),(19.496,1.973,1.024,.986,-17.438)],4)
LONG=[r[0] for r in RIB]
def loft(y,t,h=0):
    i=max(1,min(len(LONG)-1,bisect.bisect_right(LONG,y)))
    f=clamp((y-LONG[i-1])/(LONG[i]-LONG[i-1]))
    r,top,bottom,z=[mix(a,b,f) for a,b in zip(RIB[i-1][1:],RIB[i][1:])]
    n=cos(t)
    r=max(r,.057)
    return V(((r+h)*sin(t),y,z+(max(.075,top if n>=0 else bottom)+h)*n))
def lining(y):
    return 1.746+.112*step(-7.01,-16.6,y)-.208*step(5.,17.,y)+.046*sin(.77*y)
def paper(y,t):
    h=lining(y)
    a=abs(t)
    if a<h-.0001:
        roll=.24*sin(.393*y+.742*a)+.161*cos(.81*y-6.18*a)
        return pigment(pigment(indigo,wave,step(0.,.947,a)+roll),sea,step(.613,h,a)*.824+roll*.46)
    return pigment(warm,wax,.19+step(h,2.19,a)*.703+.162*cos(16.*t+.2*sin(y*.319)))

def ribs(o):
    skin=o.Paper
    p=o.Straw
    for j,y in enumerate(LONG):
        h=lining(y)
        half=[i*(h-.006)/16 for i in range(17)]+[h+.006]+[mix(h+.006,pi,i/10) for i in range(1,10)]
        angles=[-v for v in half[:0:-1]]+half+[pi]
        row=[skin.pt(loft(y,t),paper(y,t),((t+pi)/TAU,(y+17.26)/37.)) for t in angles]
        if j:skin.bridge(last,row)
        else:skin.close(row,True)
        last=row
    skin.close(last)
    for i,y in enumerate([-16.64,-15.782,-14.366,-12.127,-9.175,-5.94,-2.39,.82,3.746,6.419,8.83,11.18,13.49,15.48,17.221,18.461]):
        p.tube([loft(y,TAU*j/48,.006) for j in range(48)],.106 if i%2 else .079,
            band,5,axis=Y,loop=True,cap=False)
    for sign in [-1.,1.]:
        for dt,c,w in [(.0,glaze,.157),(-.038,wax,.093),(.041,gold,.094)]:
            p.tube([loft(y,sign*(lining(y)+dt),.092) for y in LONG],w,c,6,axis=X)
        for t in (2.196,2.604,2.973):
            p.tube([loft(y,sign*t,.008) for y in LONG],.073,'fc9643',4,axis=X)
        # Embroidered stars follow the paper even across the round part.
        for j,(y,t,r) in enumerate([(-13.61,.35,.689),(-12.18,.91,.48),(-7.44,.871,.92),
            (-4.83,1.211,.43),(-2.06,.671,.943),(.114,1.25,.64),(3.66,1.393,.418),
            (5.139,.826,.92),(8.11,1.28,.556),(11.768,.806,.481)]):
            t*=sign
            a=loft(y,t,.217)
            u=(loft(y,t+.017)-loft(y,t-.017)).normalized()
            q=(loft(y+.081,t)-loft(y-.081,t)).normalized()
            gem(o.Sparks,a,q,u,r,wax if j%3 else warm,y*.524,4 if j%2 else 5,.447)
        # Eye and blush, set low on the curved cheek.
        t=sign*1.372
        c=loft(-10.66,t,.143)
        q=(loft(-10.66,t+.02)-loft(-10.66,t-.02)).normalized()
        d=(loft(-10.56,t)-loft(-10.76,t)).normalized()
        normal=q.cross(d).normalized()
        side=normal.cross(q)
        rot=Matrix((q,side,normal)).transposed()
        m=o.Sparks
        m.orb(c,(1.493,1.289,.57),ink,18,9,rot=rot)
        m.orb(c+normal*.386,(1.28,1.107,.311),shadow,16,8,rot=rot)
        m.orb(c-q*sign*.431-side*.268+normal*.665,.393,'fffaf0',11,6)
        m.orb(c+q*sign*.443+side*.347+normal*.642,.177,'ffbe40',8,5)
        m.orb(loft(-8.472,1.648*sign,.145),(.382,1.28,.25),blush,13,7,rot=rot)
    def smile(u):
        return loft(-17.246+1.99*u*u,(pi-.914*abs(u))*(1 if u>=0 else -1),.153)
    # Slightly upturned mouth follows the tip of the snout.
    o.Sparks.tube([smile(i/11) for i in range(-11,12)],.17,red,6,axis=Z)

def fins(o):
    m=o.Paper
    for sign in [-1.,1.]:
        # Padded silk flukes with a rolled edge. Sections narrowing at
        # the tip rise above the central spine when the handle is lifted.
        aft=[(0,18.881,-17.412,1.467,2.31),(1.826,19.117,-17.369,1.431,3.671),
            (4.31,20.22,-16.865,.993,3.937),(7.382,20.729,-16.52,.726,3.085),
            (9.654,19.468,-15.781,.438,1.967),(11.743,17.909,-14.314,.183,.783),
            (12.27,17.536,-13.791,.049,.049)]
        front=[(8.334,-2.174,-22.18,1.073,2.31),(10.679,-2.12,-22.784,1.422,3.734),
            (13.12,-.415,-24.,1.035,3.641),(14.12,1.884,-25.126,.71,2.21),
            (14.887,4.256,-25.981,.219,.649),(14.991,4.44,-26.16,.046,.067)]
        for q,profiles in enumerate([front,aft]):
            rows=curve(profiles,4)
            def p(r,t):
                x,y,z,h,d=r
                c=cos(t)
                a=sin(t)
                return V((sign*x,y-a*max(.04,d),z+c*max(.038,h)-(.416 if q else .877)*a))
            for j,row in enumerate(rows):
                line=[]
                for i in range(24):
                    t=i*TAU/24
                    hue=sea if abs(cos(t))<.16 else pigment(wave,silk,abs(sin(t))) if cos(t)>0 else wax
                    line.append(m.pt(p(row,t),hue))
                if j:m.bridge(last,line,flip=sign<0)
                else:m.close(line,sign>0)
                last=line
            m.close(last,sign<0)
            for t,c in [(.5*pi,warm),(-.5*pi,warm),(-.82,sea),(-.191,sea)]:
                o.Straw.tube([p(r,t) for r in rows],.1 if c==warm else .064,c,6,axis=Z)
    # A little red pilot cap.
    h=o.Sparks
    with o.at((0.,-7.918,-13.542),(-.224,.0,-.087)):
        h.rings([(0.,3.92,3.92),(.49,4.09,4.),(.994,3.41,3.41),(1.421,3.57,3.57),
            (2.09,3.628,3.628),(2.91,3.182,3.182),(3.416,1.411,1.411)],berry,21)
        h.orb((.0,-2.746,.299),(3.916,2.991,.492),red,14,6,rot=(.173,.0,.0))
        h.hoop((.0,.0,.796),3.736,.246,wax,24,6)
        h.orb((.0,-3.626,1.997),.917,gold,12,7)
        gem(h,(0.,-4.368,2.08),X,Z,.781,wax,.0,5,.526)
        h.orb((0.,.0,3.152),.822,'fcab21',10,6)

def handle(o):
    m=o.Bail
    # The metal cap rocks on a separate pin. Grip centre (0,0,0).
    m.line((-5.34,.0,.0),(5.34,.0,.0),1.01,oak,14)
    for i in range(11):
        m.hoop((-.823*(5-i),.0,.0),.983,.087,'df9a51',10,5,Y,Z)
    for s in [-1.,1.]:
        m.orb((5.326*s,0,0),(1.011,1.261,1.261),gold,11,7)
        m.orb((6.349*s,0,.0),.573,band,8,5)
        m.tube([(5.316*s,.0,-.514),(5.033*s,.0,-1.886),(3.603*s,.0,-3.017),(.0,.0,-3.52)],.344,band,8,3,axis=Y)
    m.hoop((.0,.0,-4.308),1.118,.354,glaze,14,6,X,Z)
    m=o.Straw
    m.hoop((.0,.0,-5.976),1.211,.304,gold,14,6,Y,Z)
    m.orb((.0,.0,-7.464),.756,red,9,6)
    # Two different lengths keep the nose a little above level.
    for s in (-1.,1.):
        p=loft(-3.714,s*.316,.276)
        a=(.0,.0,-7.193)
        m.tube([a,(s*1.442,-1.683,-9.82),p],.149,berry,6,3,axis=Y)
        m.orb(p,.479,gold,8,5)
    a=loft(5.869,0.,.347)
    m.line((.0,.0,-7.192),a,.157,berry,6)
    m.orb(a,.621,gold,9,5)
    # Falling silk ribbons at the little brass bell.
    m=o.Paper
    m.line((0.,-3.234,-29.181),(0.,-3.234,-31.71),.122,red,6)
    o.Straw.orb((0.,-3.234,-32.39),1.383,gold,14,8)
    o.Straw.hoop((0.,-3.234,-32.28),1.257,.214,band,13,6)
    o.Sparks.orb((.0,-3.234,-33.616),.431,shadow,8,6)
    for s in (-1.,1.):
        for j,c in enumerate([berry,wax]):
            m.tube([(s*.274,-3.237,-33.),(s*.834,-2.936,-34.324),(s*(1.791-.31*j),-.591,-37.786),
                (s*1.587,1.433,-39.-1.882*j)],[.394,.833,.653,.413],c,7,2,axis=X,ratio=.17)

def lantern():
    o=Object("Fin")
    ribs(o)
    fins(o)
    handle(o)
    o.done()

def signal():
    # The eaves carry the same brass flower as the jetty beacons.
    o=Object("Pilot")
    b=o.Brass
    c=o.Case
    g=o.Glass
    b.rings([(-31.,4.,4.),(-29.,6.,6.),(-23.,7.,7.),(-22.,11.,11.),(-14.,14.,14.),
        (-13.,15.,15.),(-12.,15.,15.)],band,16)
    for r,z in [(5.,-29.),(7.,-25.),(11.,-22.),(13.71,-16.264),(14.91,-13.114),(15.,12.669),(22.6,14.411)]:
        b.hoop((0.,.0,z),r,.879,gold,16,6)
    g.rings([(-12.,11.,11.),(-10.,13.,13.),(-3.,14.,14.),(3.,14.,14.),(11.,13.,13.),(13.,11.,11.)],
        wax,24,paint=lambda p,t,u:pigment('ff9721',wax,.332+.623*sin(pi*u)))
    c.rings([(12.,14.,14.),(13.821,22.6,22.6),(15.247,22.61,22.61),(16.,19.,19.),
        (19.101,14.703,14.703),(24.51,7.418,7.418),(26.,6.419,6.419),
        (27.,7.81,7.81),(28.,7.412,7.412),(29.,2.73,2.73)],indigo,16)
    c.orb((.0,.0,31.166),3.567,glaze,12,6)
    for i in range(8):
        with o.at((.0,.0,.0),TAU*i/8):
            b.tube([(.0,-13.,-13.),(.0,-14.,-7.4),(.0,-14.766,-2.),
                (.0,-14.462,9.4),(.0,-15.35,14.984)],.749,'833723',6,2,axis=X)
            c.tube([(.0,-22.63,14.419),(.0,-13.013,21.),(.0,-6.182,25.863)],.59,silk,6,2)
            b.orb((.0,-22.914,14.449),1.778,gold,8,4)
            b.orb((.0,-9.711,-18.922),(3.74,4.766,.844),gold,8,5,rot=(-.663,.0,.0))
    for side in [-1.,1.]:
        a=(.0,-15.653*side,-.16)
        b.orb(a,(5.744,1.271,5.744),berry,12,6)
        for j in range(5):
            t=j*TAU/5
            g.orb((a[0]+2.86*sin(t),a[1]-1.311*side,a[2]+2.86*cos(t)),
                (1.41,.631,2.18),wax,10,5,rot=(0.,t,.0))
        b.orb((a[0],a[1]-1.466*side,a[2]),1.39,gold,9,5)
    o.done()
    o=Object("Beacon")
    b=o.Brass
    c=o.Case
    c.rings([(-219.,16.,16.),(-213.991,16.,16.),(-211.,13.,13.),
        (-201.,12.,12.),(-194.,10.,10.),(-164.,8.,8.),(-159.,6.4,6.4),(-53.,4.51,4.51),
        (-46.,7.116,7.116),(-35.,4.,4.),(-26.,3.7,3.71)],'23555a',12)
    for z,r in [(-210.,13.),(-198.,11.),(-166.,8.),(-159.,7.8),(-148.,6.74),(-59.,5.166),(-44.07,6.88),(-38.,5.244)]:
        b.hoop((.0,.0,z),r,1.81,band if z< -170 else gold,12,6)
    for s in [-1.,1.]:
        c.tube([(3.321*s,.0,-49.),(12.143*s,.0,-45.),(24.143*s,.0,-35.922),
            (27.471*s,.0,-26.781),(23.12*s,.0,-20.081),(18.014*s,.0,-25.)],
            [2.247,2.109,1.962,1.568,1.337,1.207],pine,7,3,axis=Y)
        b.orb((18.211*s,.0,-25.),2.112,gold,8,4)
    o.done()

if __name__=='__main__':
    begin()
    lantern()
    signal()
    finish('props/signallamp')
