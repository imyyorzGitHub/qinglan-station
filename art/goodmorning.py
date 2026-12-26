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

def ticket_desk():
    # The clip from the bicycle also fits the raised handle of the little
    # station letterbox. Coordinates relative to its lid (negative Y front).
    o=Object('WindPost')
    m=o.Wicker
    teal='136355'
    dark='134046'
    pine='2a8774'
    wood='9c4522'
    for x in (-12.4,12.4):
        m.box((x,5.,-51.),(5.7,7.1,102.),wood,edge=.72)
        m.box((x,5.,-31.),(6.1,7.45,11.),teal,edge=.54)
        m.box((x,5.,-27.),(6.24,7.58,1.),bamboo,edge=.26)
    m.box((0,1.34,-15.),(35.,22.,27.),dark,edge=1.43)
    m.box((0,-8.7,-14.),(32.,3.1,25.),teal,edge=1.26)
    m.box((0,1.,-2.16),(38.,24.,3.76),pine,edge=1.137)
    m.box((0,1.,-4.5),(36.,23.,1.24),bamboo,edge=.38)
    m.box((0,1.,-27.77),(36.,23.24,3.4),pine,edge=.79)
    m.box((0,-10.,-9.14),(21.,1.1,3.41),dark,edge=.46)
    m.box((0,-10.86,-7.66),(22.61,1.7,1.31),goldleaf,edge=.51)
    for x in (-13.,13.):
        for z in (-8.6,-23.):o.Turned.orb((x,-10.327,z),.61,sun,9,5)
    m=o.Turned
    for k in range(7):
        a=k*2.*pi/7.
        m.orb((2.83*sin(a),-10.32,-18.85+2.83*cos(a)),(1.5,.474,1.484),paper,8,5)
    m.orb((0.,-10.99,-18.85),(2.147,.678,2.15),sun,13,6)
    m.box((.0,.0,.0),(10.,8.,1.94),wood,edge=.46)
    o.done()

def wings(i):
    # Bright forewing and smaller tail fold pivot independently. Make both
    # sides of each valley fold, leaving unprinted ivory inside the crease.
    # At rest the wings lie in XZ. The tiny concertina travels along Z.
    base,light,deep=swatches[i]
    for lead in (True,False):
        o=Object(('ForeFold' if lead else 'HindFold')+str(i))
        m=o.Held
        def pleat(points,colours):
            f=[m.pt(p,c) for p,c in zip(points,colours)]
            m.face(*f)
            m.face(*[m.pt(p,pigment(c,paper,.37)) for p,c in reversed(list(zip(points,colours)))])
        root=(.0,-.19,.31)
        if lead:
            outer=(9.17,-.96,6.29)
            upper=(4.63,.697,4.063)
            nick=(7.97,-2.11,1.27)
            lower=(4.06,-1.58,-.87)
            shoulder=(.0,.0,1.535)
            pleat([root,lower,nick],[deep,base,light])
            pleat([root,nick,outer],[base,light,base])
            pleat([root,outer,upper],[deep,base,light])
            pleat([root,upper,shoulder],[paper,base,deep])
            # Chalk-white and gold holes from the old ticket punch.
            for u,r in ((.68,.669),(.49,.283)):
                p=V(root)*(1.-u)+(V(outer)*.548+V(nick)*.452)*u
                m.orb(p,(r,.269,r),paper,7,4)
            m.line(upper,outer,.227,paper,5)
        else:
            tip=(5.13,-.61,-4.972)
            bend=(7.33,.37,-1.224)
            low=(1.523,-.87,-3.8)
            corner=(.0,.24,-.962)
            pleat([root,corner,low],[deep,base,light])
            pleat([root,low,tip],[light,base,deep])
            pleat([root,tip,bend],[deep,light,base])
            pleat([root,bend,(5.717,.22,.58)],[deep,base,light])
            m.line(bend,tip,.16,light,5)
        o.done()

def feelers():
    o=Object('PaperFold')
    m=o.Turned
    for h in [-1.,1.]:
        m.line((h*.153,-.4,1.499),(h*1.606,-1.316,4.81),.184,'ad6038',5)
        m.orb((h*1.606,-1.316,4.81),.423,sun,6,4)
    m.orb((0.,.0,-.31),(.634,.471,2.49),'983525',8,6)
    m.orb((0.,-.4,1.619),.846,goldleaf,9,5)
    m.orb((-.19,-.97,1.927),.419,paper,7,4)
    m.line((0.,-.33,-.5),(.0,-.43,.8),.34,reed,7)
    o.done()

begin()
support()
button()
for j in range(7):vane(j)
ticket_desk()
feelers()
for j in range(6):wings(j)
finish("props/goodmorning")
