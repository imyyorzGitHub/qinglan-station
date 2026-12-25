"""A sketcher's travelling box, a wet brush and a cedar window frame.
Model space uses centimetres. The paper sits in XY centred on the origin.
The bottom of the brush touches the page, the ferrule is 32 mm above it.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

sepia="5e3122"
chocolate="81402c"
biscuit="e39747"
butter="ffdfa5"
gold="e79932"
spec="ffeb9a"
glass="a7d7dd"
teal="155362"
french="317983"
ultra="2e3a74"
titanium="fffbec"
charcoal="433732"
pans=("eda43b","d14327","b9383c","8c4562","955025","81622b","91ad45","228660","006298","324293","453965","41372e")

def pin(m,x,y,z,w=.194):
    m.paint(.761)
    m.orb((x,y,z),(w,w,.371*w),gold,10,4)
    a=x*1.972+y
    u=V((x,y,z+.336*w))
    d=V((cos(a),sin(a),.0))*w*.517
    m.line(u-d,u+d,.087*w,sepia,4)

def hinge(m,x,y,z):
    m.paint(.762)
    m.box((x,y,z),(2.767,1.19,.089),gold,edge=.042)
    for i in [-1,0,1]:
        t=x+.881*i
        m.line((t-.411,y+.417,z+.247),(t+.411,y+.417,z+.247),.331,spec if i==0 else gold,11)
    for s in (-1,1):pin(m,x+.976*s,y-.272,z+.092,.182)

def clip(o,x,y,angle):
    with o.at((x,y,.059),angle):
        m=o.Travelbox
        m.paint(.743)
        m.box((.0,.516,.17),(2.41,1.086,.304),sepia,edge=.112)
        m.box((.0,.419,.327),(2.341,1.173,.449),brass,edge=.121)
        m.line((-1.127,.814,.574),(1.127,.814,.574),.331,gold,12)
        for s in [-1.,1.]:
            m.line((s*1.08,.814,.574),(s*1.29,.814,.574),.212,spec,9)
            m.tube([(1.09*s,.842,.574),(.944*s,.811,.729),(.717*s,.377,.86),(.676*s,-1.24,.442),(.44*s,-1.703,.306),(.0,-1.717,.281)],.104,gold,n=7,res=3)
        m.box((.0,.042,.194),(2.32,.373,.191),ultra,edge=.073)
        pin(m,.0,.227,.57,.197)
brass="bc7630"

def palet(o):
    m=o.Travelbox
    m.paint(.612)
    m.box((20.,.0,-.571),(7.16,18.91,1.481),dark,edge=.364)
    m.box((20.,.0,.037),(6.841,18.68,.429),titanium,edge=.091)
    m.box((20.,1.789,.216),(6.11,14.48,.327),teal,edge=.148)
    # Enamelled half pans. The dried cakes have a shallow trough where
    # the tip of the brush regularly catches water.
    for i,c in enumerate(pans):
        x=20.+(1.453 if i%2 else -1.453)
        y=7.704-(i//2)*2.339
        a=rnd(-.04,.04)
        with o.at((x,y,.384),a):
            m.paint(.599)
            m.box((0,0,.0),(2.811,2.189,.656),cream,edge=.129)
            m.box((0,0,.312),(2.661,2.042,.143),titanium,edge=.063)
            m.paint(.296)
            m.box((0,0,.377),(2.511,1.941,.227),shade(c,.57),edge=.096)
            m.orb((.0,.0,.533),(1.219,.914,.136),c,13,4,power=.342,
                  grad=lambda p,t,k:pigment(shade(c,.76),c,.435+.207*cos(t*3.)+.411*k))
            m.orb((.23,-.034,.606),(.739,.521,.071),shade(c,.699),11,4,(0.,0.,-.56))
            m.paint(.632)
            m.orb((-.284,.132,.658),(.189,.097,.041),pigment(c,titanium,.296),8,4,(.0,.0,.612))
            if i%3!=1:
                m.orb((.431,-.14,.666),(.236,.073,.049),pigment(c,titanium,.619),8,4,(.0,.0,.164))
    # Two stained mixing wells and a rolled lip. The dividers have flecks
    # of ultramarine and madder where the artist tested the brush.
    for s in [-1,1]:
        x,y=20.+s*1.555,-7.201
        m.paint(.619)
        m.hoop((x,y,.311),1.343,.157,'e2cb9b',19,6)
        tone=coral if s<0 else blue
        for j in range(17):
            a=rnd(0,TAU)
            w=rnd(.2,.76)
            h=min(1.22-w,rnd(.16,1.23))
            m.orb((x+h*sin(a),y+h*cos(a),.276+.0066*j),(w,.74*w,.028),pigment(tone,titanium,rnd(.23,.81)),8,4,(.0,.0,-a))
    for j in range(23):
        x,y=choice([16.92,20.,23.074]),rnd(-5.,8.7)
        if x>19. and x<21.:y-=.169
        m.orb((x,y,.46 if x!=20. else .731),(rnd(.027,.09),rnd(.049,.147),.028),choice(pans),6,3)

def wood(o):
    m=o.Travelbox
    m.paint(.041)
    mid=3.571
    m.box((mid,.0,-1.831),(41.711,21.249,2.907),chocolate,edge=.279)
    m.box((mid,.0,-.48),(41.643,21.123,.729),chestnut,edge=.253)
    m.box((mid,.0,-.59),(41.525,20.79,.842),cedar,edge=.254)
    for s in (-1.,1.):
        # Strap, corner caps and lines of rubbed gold.
        m.paint(.045)
        m.box((mid,10.17*s,-.319),(41.56,1.142,.993),honey,edge=.271)
        m.box((mid+s*20.36,0.,-.473),(1.113,19.713,1.183),honey,edge=.162)
        for j in range(4):
            m.line((-16.475,(9.846+.186*j)*s,.19),(23.821,(9.846+.186*j)*s,.19),.014,choice([biscuit,chestnut]),4)
        m.paint(.745)
        m.line((-16.714,10.151*s,.181),(23.838,10.151*s,.181),.054,gold,6)
        m.line((mid+s*20.45,-9.67,.122),(mid+s*20.45,9.67,.122),.061,gold,6)
        for k in [-1,1]:
            x=mid+s*19.819
            y=k*9.74
            m.box((x,y,.141),(2.01,1.78,.231),gold,edge=.066)
            m.box((x,k*10.572,-1.478),(2.11,.312,3.301),brass,edge=.123)
            m.box((mid+s*20.754,y,-1.499),(.246,1.833,3.246),gold,edge=.122)
            pin(m,x,y,.281,.241)
        hinge(m,mid+s*11.24,10.021,.247)
    m.paint(.067)
    m.box((15.911,0.,-.269),(.69,19.086,1.081),oak,edge=.13)
    # Stacked sheets. Top face of the game's live picture is at z=.122.
    m.paint(.486)
    m.box((.0,.0,-.166),(30.242,18.971,.234),straw)
    m.box((-.091,.078,-.069),(30.170,18.92,.12),cream,(0,0,-.014))
    m.box((.082,-.057,-.01),(30.06,18.874,.122),milk,(0,0,.017))
    m.box((0.,0.,.047),(30.1,18.831,.112),titanium,edge=.035)
    for s in (-1.,1.):
        clip(o,s*11.31,9.481,-s*.049)
        m.paint(.736)
        m.box((s*13.972,-8.605,.131),(3.87,.332,.056),gold,(.0,.0,s*.667))
    # Three corner wear pads and a stamped sun on the back.
    m.paint(.044)
    m.box((mid,0.,-3.228),(38.434,19.217,.39),teal,edge=.194)
    m.paint(.698)
    for x in (-10.496,14.611):
        m.box((x,0.,-3.491),(1.438,20.11,.411),sepia,edge=.163)
        m.box((x,-1.378,-3.76),(1.774,2.043,.345),gold,edge=.133)
    m.hoop((.094,.0,-3.478),4.32,.228,gold,31,6)
    m.hoop((.094,.0,-3.482),3.86,.094,butter,29,6)
    m.orb((.094,.0,-3.557),(1.879,1.879,.166),gold,19,6)
    for j in range(13):
        a=j/13*TAU
        d=V((cos(a),sin(a),0.))
        m.line(d*2.344-Z*3.52,d*3.38-Z*3.52,.159,spec,6)
    m.paint(.359)
    m.tube([(x,-10.6-y,-1.8) for x,y in [(-1.93,0.),(-1.621,1.37),(-.614,1.871),(7.821,1.871),(8.72,1.37),(8.92,0.)]],.486,sepia,8,3,axis=Z)
    for x in (-2.036,8.92):
        m.paint(.759)
        m.line((x,-10.54,-1.769),(x,-11.359,-1.769),.827,brass,10)
    palet(o)

def sable():
    o=Object("Martenbrush")
    m=o.Travelbox
    m.paint(.378)
    m.rings([(.0,.049,.049,.013,-.042),(.417,.193,.194,.04,-.087),(1.428,.47,.481,.019,.0),
             (2.223,.521,.533),(3.14,.387,.387),(3.319,.394,.394)],chestnut,14,2,
            paint=lambda p,t,k:pigment("2f2741","d8762b",.105+.83*k+.156*sin(t*5.)))
    m.paint(.761)
    m.rings([(3.04,.529,.529),(3.163,.491,.491),(4.715,.481,.481),(5.57,.629,.629),(6.37,.631,.631)],gold,13,1)
    for z in [3.219,5.521,5.781,6.187]:
        m.hoop((.0,.0,z),.524 if z<4. else .639,.063,spec if z<5.77 else brass,14,5)
    m.paint(.581)
    m.rings([(6.24,.613,.613),(6.79,.63,.63),(9.867,.611,.611),(15.221,.43,.431),
             (20.86,.317,.317),(21.118,.21,.21),(21.247,.036,.036)],french,13,2,
            paint=lambda p,t,k:pigment("153442","308795",.589+.27*sin(t*2.19+.46*k)))
    for z in [6.857,7.213,16.482]:
        m.paint(.762)
        m.hoop((0.,0.,z),.646 if z<8. else .426,.057,gold,15,5)
    for z in [10.243,10.879,11.516]:
        m.orb((.435,.238,z),(.176,.223,.215),spec,7,4)
    o.done()

def mount():
    # An oak frame with little sea-green legs under the sill.
    o=Object("Windowoak")
    m=o.Travelbox
    m.paint(.061)
    m.box((0.,0.,-.911),(96.13,61.7,2.096),chestnut,edge=.481)
    m.box((0.,0.,.134),(94.89,60.6,1.471),teal,edge=.496)
    m.box((0.,0.,.811),(91.79,57.5,.617),titanium,edge=.272)
    for s in (-1.,1.):
        m.paint(.08)
        m.box((0.,30.511*s,.732),(97.,3.42,3.04),honey,edge=.501)
        m.box((46.684*s,.0,.69),(3.306,58.05,3.07),honey,edge=.521)
        m.paint(.702)
        m.line((-46.8,29.37*s,2.296),(46.8,29.37*s,2.296),.24,gold,7)
        m.line((45.6*s,-29.5,2.291),(45.6*s,29.5,2.291),.211,gold,7)
        for d in (-1.,1.):
            pin(m,s*46.67,d*30.36,2.46,.791)
    for x in (-31.,31.):
        m.paint(.05)
        m.box((x,-33.143,.221),(4.731,6.442,2.83),teal,edge=.527)
        m.box((x,-36.083,-.41),(7.421,2.79,8.413),pine,edge=.449)
        m.paint(.73)
        pin(m,x,-33.419,1.687,.817)
    o.done()

if __name__=="__main__":
    begin()
    random.seed(11741)
    o=Object("Pochade")
    wood(o)
    o.done()
    sable()
    mount()
    finish("props/pochade")
