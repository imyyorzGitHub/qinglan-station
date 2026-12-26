"""First light on the tiled roof, the two urns and a windborne seed.
Use the same centimetres, handedness and pigments as Windbell. This small
set is only needed by the Web curtain. Do not pack a second GLB in Godot."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import atelier
from props import *

def ridge():
    # Six lapped pan tiles and the old plank between the two pitches.
    # The centre seam repeats every 96 cm, long enough to walk a cat on.
    model=Object('Ridge')
    m=model.Bisque
    m.box((0,4,-5),(96,44,8),'894833')
    for k in range(2):
        y=-7.25+21.12*k
        c=['d68953','cc774b'][k]
        m.box((0,y,-1.65),(95.81,20.88,3.3),c,edge=.38)
        for j in range(16):
            a=rnd(-46.,42.)
            length=rnd(2.,min(31.,47.-a))
            h=y+rnd(-9.4,9.4)
            m.tube([(a,h,.032),(a+length*.36,h+rnd(-.27,.27),.039),(a+length,h,.032)],
                   [.042,rnd(.13,.36),.03],shade(c,rnd(.79,1.24)),4,axis=Y,ratio=.19)
        for x in (-44.,44.):
            m.orb((x,y-.3,.0),(.86,.86,.134),'98442f',8,4)
            m.orb((x-.16,y-.08,.12),(.42,.4,.08),'ffc775',7,3)
    pitch=.482
    a=V((0,-18.27,-1.39))
    down=V((0,-cos(pitch),-sin(pitch)))
    up=V((0,-sin(pitch),cos(pitch)))
    for n in range(6):
        x=-40+16*n
        red=choice(['db5737','cf5c38','cc5331','e4733e','bd4934','cb4d2e'])
        for k in range(2):
            p=a+X*x+down*(12.6+24*k)-up*.799*k
            m.box(p,(16.03,26.3,2.79),shade(red,1.-.084*k),rot=(pitch,0,0),edge=.54)
            q=p+down*12.23+up*1.44
            m.line(q-X*7.41,q+X*7.41,.29,shade(red,1.32),5)
            for j in range(3):
                v=p+X*rnd(-6,6)+down*rnd(-9.,5.)+up*1.423
                m.line(v,v+down*rnd(1.93,7.12),rnd(.03,.19),shade(red,rnd(.71,1.21)),4)
        # An extruded, rounded roll. The terra cotta is thick and visible
        # at the end of each course, with a deeper shadow inside the lip.
        x+=8.
        for k in range(2):
            rows=[]
            for t,w,val in [(0,2.964,.72),(2,3.15,1.),(23.63,3.74,.939),(24.42,3.97,1.14),(25.4,3.924,1.17),(25.81,3.81,1.05),(25.83,2.81,.64),(23.75,2.57,.46)]:
                o=a+down*(t+23.8*k)+X*x+up*(.737-1.24*k)
                ring=[]
                for j in range(9):
                    theta=j*pi/8.
                    pos=o+X*(w*cos(theta))+up*(w*sin(theta)*.914)
                    ring.append(m.pt(pos,shade(red,val*(.753+.261*sin(theta)))))
                if rows:m.bridge(rows[-1],ring,False,flip=True)
                rows.append(ring)
        for j in range(2):
            v=V((x+rnd(-4.,4.),rnd(-16.,-11.),.26))
            m.orb(v,(rnd(.38,.92),rnd(.19,.41),.082),choice(['e9ae51','863b2c','ede197']),6,3,rot=(.02,.1,rnd(-1.,1.)))
    model.done()

def pots():
    for i,side in enumerate([1,-1]):
        o=Object(['Primrose','Holly'][i])
        p=V((0,9,.0))
        r=[12.26,10.32][i]
        h=[16.4,12.31][i]
        pot(o,p,r,h,['33847e','d47d45'][i],False)
        o.Furnish.hoop(p+Z*h*.759,r*.941,.474,'ffdf99',24,4)
        o.Furnish.hoop(p+Z*h*.944,r*.998,.693,'f6c46f',24,5)
        p+=Z*(h*.897)
        frond=o.Leaves
        for j in range(23):
            theta=TAU*j/23.
            d=X*cos(theta)+Y*sin(theta)
            stem=p+d*r*.541
            end=stem+d*rnd(9.,15.)+Z*rnd(-6.,19.)
            twig(frond,stem,end,rnd(1.9,4.9),choice(['2c6645','6ba03e','538a38','99bf57','71993c','93bc45']))
        for j in range(10):
            end=p+V((rnd(-r*1.7,r*1.52),rnd(-17.,6.),rnd(6.,24.21)))
            stem=(p+end)*.5+Z*4.
            start=p.lerp(stem,.27)-Z*2.1
            frond.tube([start,stem,end],[.37,.273,.162],'7e9b43',5,2)
            twig(frond,stem,stem+V((side*rnd(2.,6.),0,rnd(3.,7.))),rnd(1.,2.6),'adbd44')
            col=choice(['fff9db','ffecbe','ffe891'] if side==1 else ['ff8348','f14d43','fff29a'])
            sunflower(o,end,rnd(2.1,4.09),col,face=V((rnd(-.61,.61),-1.,rnd(-.16,.81))),petals=8 if side==1 else 6)
        # A handful of strolling tendrils that come over the front edge.
        m=o.Leaves
        for n in range(3):
            start=p+V((rnd(-5.,4.),-4.,1.33))
            q=start+V((side*rnd(9.,25.),-6.,8.))
            tip=V((q.x+side*rnd(3.,16.),-31.,-4.))
            line=curve([start,q,tip.lerp(q,.22)+Z*1.2,tip],4)
            m.tube(line,.294,'82953a',5)
            for k,at in enumerate(line[1:-1]):
                d=V((3.96*(-1 if k%2 else 1),-4,rnd(-1.,4.1)))
                twig(m,at,V(at)+d,rnd(1.2,2.4),choice(['728a33','9cbd46','8eb837']))
        o.done()

def tuft():
    o=Object("Tuft")
    m=o.Glint
    m.tube([(-1.96,0,-7.32),(-.71,0,-3.18),(0,0,0)],[.146,.098,.072],'ffe6aa',5,3)
    m.orb((-2.08,0,-7.58),(.28,.273,.989),'ba6332',7,4,rot=(.0,.21,.0))
    for j in range(42):
        a=j*2.39996
        k=j/42.
        d=V((cos(a),sin(a),.12+k*.716))
        mid=d*rnd(1.61,2.416)-Z*.214
        outer=d*rnd(3.4,4.216)+Z*rnd(.0,.57)
        m.tube([(0,0,0),mid,outer],[.039,.055,.079],choice(['fff8e5','ffffde','fffbf3']),3)
        m.line(outer,outer-d*rnd(.52,1.112)+Z*.411,[.092,.014],'fffce6',3)
    m.orb((0,0,0),.37,'ffdfa4',6,4)
    o.done()

begin()
ridge()
pots()
tuft()
atelier.ASSETS=atelier.ART.parent
finish('web/roof')
