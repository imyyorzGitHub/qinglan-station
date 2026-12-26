"""A six-colour paper pinwheel made from last night's tasting tickets.
Centimetres, the axle points out of the paper (-Y). No image decals.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

paper='fff3c9'
reed='e1a448'
bamboo='f9ce74'
redink='c34432'
punch='773727'
pool='187676'
sun='ffd54e'
goldleaf='ffa831'
steel='415b5a'
# Lin, Su, Gu, Lan, Tao and Pu. The reply remembers the person, even
# when two neighbours both had a roll or shared a tray of pies.
swatches=[
    ('ffb217','ffeb4d','d26913'),
    ('f7507a','ffb49c','ba264e'),
    ('3ab962','cae447','197b58'),
    ('126be6','56dfe3','224da5'),
    ('f84c24','ff9835','ac2828'),
    ('a35cdb','e695fb','743091'),
    ('ffedbb','fffce5','bc7752')]

def support():
    o=Object('PaperReed')
    m=o.Wicker
    clip=(6.,53.8,65.72)
    post=(26.6,67.1,116.7)
    with o.at(clip):
        m.box((.0,.0,.0),(4.4,7.46,2.24),steel,edge=.63)
        m.box((.0,.0,1.39),(4.03,6.46,1.091),goldleaf,edge=.43)
        for i in (-1.,1.):o.Turned.orb((.0,i*2.34,1.93),.566,sun,8,5)
    start=V((24.63,65.15,70.05))
    link=[(6.,53.8,67.61),(9.46,56.3,68.41),(18.41,62.2,70.14),start]
    m.tube(link,1.24,pool,8,2)
    m.orb(start,2.46,redink,10,6)
    end=V(post)
    axis=(end-start).normalized()
    m.line(start,end,1.024,reed,10)
    m.line(start+.751*X+.32*Y,end+.751*X+.32*Y,.284,bamboo,6)
    for j in (.015,.135,.542,.892):
        at=start.lerp(end,j)
        m.line(at,at+axis*1.96,1.317,pool if j<.134 or j>.8 else 'bd6f36')
        m.line(at+axis*1.63,at+axis*2.29,1.39,bamboo)
    for j in range(4):
        at=start.lerp(end,.213+.025*j)
        m.line(at,at+axis*1.045,1.313,redink if j!=2 else paper,8)
    # A brass eye and a glass spacer keep the paper clear of the reed.
    m.orb(end,1.82,pool,10,6)
    with o.at(post,2.761):
        m=o.Turned
        m.line((0,.0,.0),(0,-11.64,.0),.568,steel,9)
        m.line((0,-.82,.0),(0,-4.46,.0),1.18,goldleaf,10)
        m.orb((0,-6.12,.0),(1.464,2.23,1.464),'73d1bf',11,8)
        m.line((0,-8.1,.0),(0,-10.76,.0),1.964,punch,10)
    o.done()

def button():
    o=Object('PaperSun')
    m=o.Turned
    m.line((.0,-1.32,.0),(.0,1.31,.0),3.167,punch,18)
    m.line((.0,1.31,.0),(.0,1.78,.0),2.887,sun,18)
    m.line((.0,-1.32,.0),(.0,-2.086,.0),3.296,sun,18)
    m.hoop((.0,.0,.0),2.12,.364,goldleaf,12,5)
    m.orb((.0,-2.146,.0),(2.844,.836,2.844),redink,17,6)
    m.orb((.0,-2.936,.0),(1.206,.34,1.206),paper,14,6)
    for k in range(6):
        a=k*pi/3.
        m.orb((1.94*sin(a),-2.85,1.94*cos(a)),.322,sun,6,4)
    o.done()
    o=Object('PaperPosy')
    for k in range(6):
        a=k*pi/3.
        with o.at((2.16*sin(a),-3.143,2.16*cos(a)),(0,a,0)):
            o.Turned.orb((.0,.0,.0),(1.17,.617,2.226),paper if k%2==0 else 'ffe476',10,6)
    o.Turned.orb((.0,-3.957,.0),(1.791,.782,1.791),goldleaf,12,6)
    o.Turned.orb((-.4,-4.66,.48),.49,paper,8,5)
    o.done()

def vane(no):
    base,bright,shade_=swatches[no]
    blank=no==6
    o=Object('Reply'+('Plain' if blank else str(no)))
    m=o.Held
    # Each of the six points goes back to the centre rivet. The folded
    # edge rolls toward us. Its inside is the unprinted face of the slip.
    def surface(x,q):
        r=1.39+20.47*q
        w=(.443+.065*sin(pi*q))*min(1.,(1.003-q)*1.647)
        theta=.331-.796*q+.088*sin(q*pi)+(x*2.-1.)*w
        depth=(.921-x*1.721)*sin(q*pi)*3.42+.367*q
        return V((r*sin(theta),depth,r*cos(theta)))
    steps=(.0,.059,.14,.222,.345,.429,.51,.60,.676,.749,.816,.865,.915,.967,1.)
    across=(.0,.045,.097,.193,.332,.481,.653,.796,.898,.938,1.)
    for rear in (False,True):
        prev=None
        for q in steps:
            row=[]
            for x in across:
                c=pigment(shade_,base,.234+.7*step(.0,.28,q))
                c=pigment(c,bright,.157+.71*(1.-x)+.217*q)
                if rear:c=pigment(c,paper,.221)
                if x in (.045,.938):c=pigment(c,paper,.36)
                if .849<q<.9:c=bright
                row.append(m.pt(surface(x,q),c))
            if prev:m.bridge(prev,row,False,rear)
            prev=row
    # A round paper curl, wider at its shoulder than at its pinned end.
    def loop(q,t):
        hem=surface(1.,q)
        u=q*(1.-t)
        root=surface(.192,u)
        p=hem.lerp(root,t)
        p.y-=sin(t*pi)*(3.976*step(.0,.43,q)+.571)
        p.x+=.083*q*sin(pi*t)
        return p
    for rear in (False,True):
        prev=None
        for q in (.0,.094,.188,.297,.428,.537,.641,.736,.837,.944,1.):
            row=[]
            for t in (.0,.066,.197,.372,.57,.715,.862,.975,1.):
                c=pigment(shade_,bright,.091+.658*t+.151*q)
                if t>.56:c=pigment(c,paper,.541 if blank else .692)
                if rear:c=pigment(c,shade_,.187)
                row.append(m.pt(loop(q,t),c))
            if prev:m.bridge(prev,row,False,rear)
            prev=row
    # Punched crescents and a narrow gold seam, painted on both faces.
    for side in (-1.,1.):
        for tang in (.186,.252):
            m.line(surface(tang,.568)+Y*.106*side,surface(tang,.676)+Y*.106*side,
                   .169 if tang<.209 else .107,paper if not blank else 'f1c988',5)
        p=surface(.293,.736)+Y*.119*side
        m.orb(p,(.621,.248,.617),paper if not blank else 'ecc18b',8,5)
    o.done()

begin()
support()
button()
for j in range(7):vane(j)
finish("props/goodmorning")
