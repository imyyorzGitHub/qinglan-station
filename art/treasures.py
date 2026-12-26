"""Pocket and counter items. Each has an independent pivot for direct handling."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
import boulangerie as kitchen

def umbrella(ocean=False,name=None,palette=None):
    o=Object(name or ("Seabloom" if ocean else "Parasol"))
    # The ribs hinge over the grip. Pretty from the top in a glide.
    m=o.Frame
    m.line((0,0,-3),(0,0,106),1.87,'ba7036',9)
    m.line((0,0,-6),(0,0,21),2.69,honey,9)
    m.tube([(0,0,-3),(0,0,-12),(0,-1,-17),(0,-5,-19),(0,-10,-17),(0,-11,-13)],2.53,honey,n=8,res=2)
    m.hoop((0,0,18),2.81,.74,straw,12,4)
    for j in range(12):
        colors=['298f9f','216c90','46acc6','216c90'] if ocean else [milk,'db462a',milk,'ee5c39']
        tint=(palette or colors)[j%4]
        a=TAU*j/12
        def panel(t,k):
            b=a+t*TAU/12
            r=k*91
            return V((r*cos(b),r*sin(b),105.-k*9.-k*k*29.+3.21*sin(t*pi)*sin(k*pi)))
        o.Cloth.paint(.95)
        rows=[[panel(b/5.,k/7.) for b in range(6)] for k in range(8)]
        o.Cloth.cloth(rows,lambda p,u,v:pigment(tint,soft,.17*step(.26,0,u)+.19*step(.76,1,u)),reverse=True)
        o.Cloth.paint(.78)
        hem=[[panel(b/8,1)-Z*(i*(1.61+sin(pi*b/8)*8.03)) for b in range(9)] for i in (0,1)]
        o.Cloth.cloth(hem,tint,reverse=True)
        o.Cloth.paint()
        o.Brass.tube([panel(k/8.,.914)+Z*.41 for k in range(9)],.64 if ocean else .49,milk if ocean else straw,5)
        if ocean:
            # Appliqué daisies, each one laid on the local canopy slope.
            k=.628 if j%2==0 else .488
            root=panel(.5,k)+Z*1.77
            u=(panel(.63,k)-panel(.37,k)).normalized()
            v=(panel(.5,k+.04)-panel(.5,k-.04)).normalized()
            n=v.cross(u).normalized()
            if n.z<0:n=-n
            for i in range(6):
                if j==2 and i==1: continue  # Leave a little room for the sun.
                angle=TAU*i/6
                offset=u*sin(angle)+v*cos(angle)
                tang=u*cos(angle)-v*sin(angle)
                A=root+offset*2
                B=root+offset*7.41-tang*3.25
                C=root+offset*11.9
                D=root+offset*7.41+tang*3.25
                o.Brass.cloth([[A,B],[D,C]],milk,reverse=True)
            o.Brass.orb(root+n*.45,3.26,straw,7,4)
            o.Brass.orb(panel(.5,.805)+Z*1.23,1.71,milk,6,4)
        m.tube([panel(.0,k/7.)-Z*.7 for k in range(8)],.71,oak,5)
        m.line((0,0,53),panel(.0,.64),.81,wood,6)
        o.Brass.orb(panel(0.,1.)-Z*2.,1.76,straw,6,4)
    o.Brass.rings([(103,9,9),(107,9,9),(109,4,4),(116,2,2)],straw,14)
    # A little flag makes the heading readable from behind.
    if name is None: o.Cloth.paint(.17).cloth([[(0,0,114),(7,24,112),(2,54,116)],[(-.1,0,101),(7,24,102),(2,54,115)]],jade,reverse=True)
    o.done()

def petal_disk(o,p=(0,0,0),on_side=False):
    with o.at(p,(0.,pi*.5 if on_side else 0.,0.)):
        m=o.Brass
        m.line((0,-2.8,0),(0,2.8,0),8.73,'bc601d',22)
        for s in [-1,1]:
            m.line((0,s*2.51,0),(0,s*3.12,0),7.73,'ed9e30',24)
            m.hoop((0,s*2.63,0),8.31,.84,'ffd065',25,6,X,Z)
            for j in range(5):
                a=j*TAU/5.
                radial=V((sin(a),0.,cos(a)))
                m.orb(radial*3.72+Y*(s*3.13),(1.74,.46,2.49),'ad4831',9,4,(.0,a,.0))
                m.orb(radial*4.13+Y*(s*3.48),(1.54,.46,2.26),'ffedd4',9,4,(.0,a,.0))
            m.orb((0,s*3.47,0),(1.73,.68,1.73),'ffbb33',11,4)
def bell():
    o=Object('Bell')
    m=o.Brass
    gold='f2b03f'
    # The eaves can be seen from underneath. Turn the bronze in one
    # continuous section from the inside of the crown out to the lip.
    m.hoop((0,0,-6),7.2,1.3,'976036',26,7,Y,Z)
    brass='ffcf62'
    inner=[(-13,.035),(-13.35,5.6),(-18.2,10.2),(-27.,13.4),(-36.,17.22),
           (-41.,19.86),(-45.,21.1),(-46.5,22.36),(-47.1,23.64)]
    outer=[(-47.2,24.7),(-46.65,26.),(-45.,26.26),(-42.41,25.9),(-41.33,25.24),
        (-39.65,22.804),(-37.,21.01),(-33.68,19.6),(-31.,19.18),(-21.,16.82),
        (-18.69,16.11),(-13.81,13.34),(-11.,9.68),(-9.,5.1),(-9.,.03)]
    def patina(q,a,k):
        if k<.368:
            return pigment('59263a','bb5c2c',(.49+.176*sin(7.*a+q.z*.071)+.257*k)*step(-16.,-43.,q.z))
        streak=sin(a*6.04+.41*sin(q.z*.591))
        spot=sin(a*19.+q.z*.87)*cos(q.z*1.237)
        gold=pigment('ac4a17','ffd463',.658+.129*streak+.141*sin(q.z*.628)+.072*spot)
        return pigment(gold,'863b1b',.4*step(-15.,-9.,q.z)+.226*step(-23.,-35.,q.z))
    m.rings([(z,r,r) for z,r in inner+outer],gold,48,cap=False,paint=patina)
    # Open hook. Its bearing at -30.4 cm is also the pivot in Godot.
    # A closed loop would trap the removable clapper inside the bell.
    m.line((0,0,-10.),(0,0,-20.71),1.49,'8a5332',12)
    m.orb((0,0,-20.27),(2.2,2.2,2.6),'cd8e47',14,7)
    hook=[(0,0,-20.7),(0,1.91,-22.11),(0,3.41,-23.63),(0,3.86,-25.17)]
    for i in range(-14,10):
        a=i*pi/28.
        hook.append((0,-3.86*sin(a),-26.54-3.86*cos(a)))
    m.tube(hook,.88,'ffbd59',14,axis=X)
    m.orb(hook[-1],.884,'ffcf68',15,8)
    # Enamel follows the flare. Swallows on the hem and apricot blossoms above.
    m.rings([(-39.24,22.99,22.99),(-37.13,21.53,21.53),(-34.42,20.14,20.14),
             (-33.23,19.84,19.84)],jade,48,cap=False,
             paint=lambda q,t,k:pigment('155257','3ba791',.51+.26*cos(t*6.)+.13*sin(k*6.2)))
    for z,r,w in [(-46.06,26.,.84),(-43.63,26.01,.43),(-39.37,22.88,.58),
                  (-33.,19.56,.64),(-31.36,19.26,.38),(-20.09,16.59,.49),
                  (-18.89,16.36,.77),(-14.,13.51,.46),(-11.89,11.34,.38)]:
        m.hoop((0,0,z),r,w,brass,48,6)
    for j in range(9):
        t=TAU*j/9.
        with o.at((0,0,0),t):
            with o.at((0,-18.14,-25.6),(-.243,0.,0.)):
                for i in range(5):
                    a=TAU*i/5.
                    q=V((sin(a),0,cos(a)))
                    m.orb(q*1.77-Y*.168,(1.27,.498,1.803),'af5722',9,4,(0.,a,0.))
                    m.orb(q*1.872-Y*.497,(1.07,.61,1.59),'fff0d1',9,5,(0.,a,0.))
                m.orb((0,-.974,0),1.11,lemon,8,5)
                m.orb((5.94,.717,.0),.47,cream,7,4)
            with o.at((0,-21.23,-36.11),(-.397,0.,0.)):
                for s in (-1,1):
                    m.tube([(0,-.385,-.71),(s*1.04,-.337,.37),(s*2.12,-.286,1.06),(s*3.87,-.11,.49)],
                           [.377,.442,.372,.06],milk,5,2)
                m.orb((6.68,.67,0.),.505,'ffd75b',7,4)
    m.orb((0,0,-7),4.4,gold,12,7)
    o.done()
    o=Object("Clapper")
    # The tip of the shaft is crimped to the bottom of the eye.
    o.Frame.line((0,0,-4.71),(0,0,-29),1.38,chestnut,12)
    petal_disk(o,(0,0,-23.26))
    o.Brass.hoop((0,0,-1.537),3.2,.775,gold,40,12,X,Z)
    o.Brass.line((0,0,-4.58),(0,0,-5.81),1.65,brass,14)
    o.Brass.hoop((0,0,-5.84),1.54,.19,gold,18,6,X,Y)
    o.Brass.hoop((0,0,-33),2.13,.71,gold,14,6,X,Z)
    o.Cloth.paint(.66)
    rows=[]
    for j in range(7):
        rows.append([(-5.,sin(j*.72)*3,-34.-j*5.8),(5.,sin(j*.72)*3+.96,-34.-j*5.8)])
    o.Cloth.cloth(rows,lambda q,u,v:cream if v>.91 else coral,reverse=True)
    o.Cloth.paint()
    o.done()
    # The blossom that was salvaged at sea. Only the repaired version
    # has a shaft, a woven loop and a paper streamer draping off the hand.
    o=Object("Blossom")
    petal_disk(o,(0.,0.,3.))
    o.done()
    o=Object("Copper")
    o.Frame.line((-21,0,3.),(9,0,3.),1.38,chestnut,7)
    o.Brass.hoop((-21,0,3.),3.18,1.,gold,13,6,X,Z)
    petal_disk(o,(0.,0.,3.))
    o.Brass.hoop((10.1,0.,3.),2.,.7,gold,13,5,X,Z)
    trail=[]
    for j in range(12):
        u=j/11.
        x=11.5+9.*sin(u*1.74)+1.8*sin(u*8.32)
        z=3.76-32.*u*u
        trail.append([(x,-5.+sin(u*5.8)*3.1,z+.19),(x,5.+sin(u*5.8)*3.1,z-.26)])
    o.Cloth.paint(.77).cloth(trail,lambda q,u,v:milk if v>.86 else coral,reverse=True)
    o.done()
    o=Object("Hook")
    m=o.Frame
    m.box((0,0,0),(16.3,15,65),oak,edge=1.14)
    # Keep the upright bolted to the jamb. Carry the bell around
    # the corner, past both the open awning and the brass pulleys.
    reach=sqrt(71.**2+54.4**2)
    extension=reach-71.
    with o.at(angle=atan2(54.4,71.)):
        m.box((0,-39.-extension*.5,16),(13,88.+extension,13),wood,edge=1)
        timber(m,(0,0,-28),(0,-57-extension,16),9,9,cedar,1)
        o.Brass.hoop((0,-reach,9),8.01,1.38,steel,20,7,X,Z)
        # Carved bracket with a turned end and the old carpenter's pins.
        for s in (-1,1):
            o.Brass.line((6.22*s,-68-extension,15),(6.74*s,-68-extension,15),2.91,steel,12)
            o.Brass.line((6.76*s,-68-extension,15),(7.01*s,-68-extension,15),1.48,straw,9)
        o.Brass.box((0,-81-extension,16),(13.88,2.49,13.72),pine,edge=.8)
        o.Brass.orb((0,-83.19-extension,16),(3.2,1.2,3.2),straw,14,5)
        for i in range(8):
            x=-5.+i*1.5
            m.box((x,-36-extension*.5,9.45),(.323,24.+11.*sin(i*8.1),.138),shade(wood,1.27 if i%3==0 else .712))
    # A small spray of climbing roses below the bracket.
    def stem(t):
        return V((12.1+4.3*step(0.,.38,t)+4.76*sin(t*7.51),-16.2-13.7*step(0.,.28,t)-4.77*sin(t*9.82+t*t),-7.-86.*t))
    o.Frame.tube([stem(.05*j) for j in range(21)],.703,'406342',6)
    for i in range(11):
        t=.083*i+.09
        q=stem(t)
        d=.38+.325*sin(t*5.6)
        s=1 if i%2 else -1
        with o.at(q,(d,s*-.62,-.33*s)):
            o.Leaves.orb((4.64*s,0,0),(5.41,1.17,2.77),'688c3e',9,4,
                         grad=lambda q,t,a:pigment('305b3b','a7c439',.48-.39*cos(t*.95)))
            o.Leaves.line((0,-.23,.0),(s*7.51,-1.156,.0),.247,'aac14d',5)
        if i in (1,4,8,9):
            with o.at(q-Y*2.77,(.41*sin(i*1.87),.91*s,.416*cos(i)),.88 if i==9 else 1.):
                for j in range(11):
                    a=j*2.394
                    radius=3.36-.207*j
                    o.Furnish.orb((radius*sin(a),-.226*j,radius*cos(a)),(2.41,.754,1.96),
                         pigment('fbbba8','d84445',j/11.),9,4,(.51-.094*j,a,.211))
                o.Furnish.orb((0,-2.312,0),1.29,lemon,8,4)
    o.done()

def fruit():
    """A seam down one cheek, broken stipple on the sun-facing shoulder
    and a short stalk. The same fruit rolls downhill and ends up in a pie."""
    o=Object("Apricotgold")
    m=o.Furnish
    shell=random.Random(4382)
    def surface(t,a):
        x=sin(t)
        fat=max(.004,cos(a))**.844
        g=sin(a)
        seam=x+.068*cos(4.*a+.941)
        fold=step(.171,.003,abs(seam))*step(.87,-.77,-cos(t))
        cheek=.317*sin(2.021*t+.42)*sin(a*3.4)+.17*g
        r=(7.157+.144*cos(3*t+.49)+.596*g-.638*fold+cheek)*fat
        z=7.216*g-1.237*step(1.127,1.584,a)-.433*fold*step(.763,1.324,a)
        z+=.664*step(-1.103,-1.569,a)
        return V((x*r*1.046-.23*g,-cos(t)*r,z)),fold
    prev=None
    for j in range(23):
        a=pi*(j/22.-.5)
        row=[]
        for i in range(44):
            t=TAU*i/44.
            v,fold=surface(t,a)
            b=.48+.28*sin(a*1.367)+.081*cos(8.*t-2.*a)+.052*sin(15*a+t)
            blush=.677*sin(t+.353)+.528*sin(2.08*a-.27)+.073*sin(9.*t+12.*a)+.074*cos(21*a-t)
            color=pigment('f37725','ffce48',b)
            color=pigment(color,'e74723',step(.134,1.01,blush))
            color=pigment(color,'932211',.48*fold)
            color=pigment(color,'b24414',.71*step(1.194,1.571,a))
            row.append(m.pt(v,color))
        if prev is None:m.close(row,True)
        else: m.bridge(prev,row)
        prev=row
    m.close(prev)
    # Amber freckles follow the local tangent plane of the fruit.
    for i in range(38):
        a=shell.uniform(-.54,1.073)
        t=shell.uniform(.138,2.691) if i%4 else shell.uniform(-1.96,-.231)
        p=surface(t,a)[0]
        along=(surface(t+.024,a)[0]-p).normalized()
        up=(surface(t,a+.023)[0]-p).normalized()
        normal=along.cross(up).normalized()
        side=normal.cross(along)
        r=shell.uniform(.029,.115)
        c=shell.choice(['cb3514','f79522','ffbf41','ffcf6a'])
        face=[]
        for j in range(6):
            w=TAU*j/6.
            f=p+normal*.039+(along*cos(w)+side*sin(w)*.733)*r
            face.append(m.pt(f,c))
        m.close(face)
    m.paint(.42)
    m.tube([(-.127,.11,5.63),(-.016,.192,7.16),(.52,.19,8.19),(1.251,.118,8.826)],
           [.647,.482,.361,.326],'754124',8,2,paint=lambda p,t,k:pigment('66372a','ac7634',.516+.441*cos(t)))
    m.orb((1.273,.133,8.817),(.336,.312,.178),'d69e57',8,4,(0,.87,.0))
    # An irregular, slightly folded leaf with a bright midrib.
    m.paint(.24)
    def blade(t,s):
        w=.071+2.634*max(.0,sin(t*pi))**.772*(1.17-.381*t)
        tilt=sin(pi*t)
        return V((.641+9.473*t,.094+1.371*t+1.439*tilt+s*w*.74,
                  8.132+2.253*tilt-2.073*t+s*w*.654+abs(s)*.664*tilt+.24*sin(t*7.)*s))
    prev=None
    for i in range(17):
        t=i/16.
        row=[]
        for j in range(7):
            s=j/3.-1.
            u=blade(t,s)
            col=pigment('347438','aad739',.465+.284*s+.33*t+.07*cos(26*t))
            row.append(m.pt(u,col))
        if prev is not None:
            m.bridge(prev,row,False)
            m.reverse_strip(prev,row)
        prev=row
    m.tube([blade(t/12.,0.)+V((0.,-.032,.061)) for t in range(13)],
           [.165-.011*i for i in range(13)],'d4dd60',6,axis=Y)
    for i in range(4):
        t=.117+i*.143
        for s in [-1,1]:
            m.tube([blade(t+.178*q,s*q*.891)+V((.0,-.052,.045)) for q in [.0,.41,1.]],
                   [.044,.054,.009],'a3c342',4,axis=Z)
    o.done()
    kitchen.kneaded()
    kitchen.saltbread()

def pastries():
    kitchen.roll()
    kitchen.apricot_pie()
    o=Object("Pan")
    m=o.Frame
    m.box((0,0,1.),(97,55,2.7),steel,edge=.71)
    for s in (-1,1):
        m.box((0,27*s,2.87),(97.7,2.8,4.8),dark,edge=.72)
        m.box((47.7*s,0,2.87),(2.8,54.61,4.8),dark,edge=.63)
        m.box((0,27*s,5.3),(97.7,2.8,1.21),'97a398',edge=.31)
        m.box((47.7*s,0,5.3),(2.8,54.61,1.21),'97a398',edge=.31)
        m.tube([(47*s,-9,3.1),(51*s,-8.7,4.2),(51.54*s,8.2,4.2),(47*s,9,3.1)],1.31,honey,7)
    m.box((0,0,2.6),(91,49,.44),'ffdda3')
    o.done()
    o=Object("Board")
    o.Frame.orb((0,0,1.7),(27.9,28.5,2.6),honey,18,4,power=.41,tilt=.51)
    o.Frame.orb((0,0,2.),(26.45,27.23,2.62),cream,18,4,power=.44,tilt=.51)
    o.done()
    o=Object("Plate")
    kitchen.ceramic(o,(0,0,0),14.8,14.8,3.36)
    o.done()
    kitchen.pin()
    o=Object("Basket")
    o.Frame.rings([(0,19,17),(5,21,18),(14.,25.,22.),(19.,27.,23.),(18.5,25.,21.),(3.,17.,15.)],wood,20)
    for i in range(6): o.Frame.hoop((0.,0.,3+i*2.94),(20+1.18*i,17+i*1.08),1.33,soft if i%2 else honey,20,4)
    for j in range(14):
        a=j*TAU/14
        o.Frame.line((19*sin(a),-17*cos(a),1),(27*sin(a),-23*cos(a),19),.99,straw,4)
    o.Frame.hoop((0,0,19),(27.,23.),1.62,soft,20,5)
    o.done()
def shells():
    # Fired clay traded at the harbour. The brass eye and blue enamel
    # distinguish it from living shells which never leave the foreshore.
    o=Object("Shell")
    m=o.Frame
    ribs=11
    across=ribs*4
    def fan(a,t,top=True):
        flute=.5+.5*cos(2*pi*(a*ribs-.5))
        yaw=(a-.5)*2.49
        r=(2.94+10.12*t)+(.72*flute-.48)*t*t
        x=r*sin(yaw)
        y=r*cos(yaw)*1.14-6.12
        bowl=sin((t*.84+.081)*pi)**.81
        z=.18+2.96*bowl*(.44+.56*cos(yaw))+.091*t
        if top:z+=.87+flute*(.16+.608*bowl)
        return V((x,y,z))
    rows=[]
    for r in (0.,.13,.31,.49,.58,.619,.652,.724,.84,.891,.954,.993,1.):
        line=[]
        for i in range(across+1):
            a=i/across
            highlight=.5+.5*cos(2.*pi*(a*ribs-.5))
            white=pigment('e89970','ffe6b2',highlight)
            coral=pigment('d43021','ff8157',highlight)
            blue=pigment('09757c','30c4b2',highlight)
            c=pigment(coral,white,step(.13,.62,r+.014*highlight))
            c=pigment(c,blue,step(.59,.65,r))
            c=pigment(c,white,step(.86,.885,r))
            c=pigment(c,coral,step(.933,.974,r))
            line.append(m.pt(fan(a,r),c))
        if rows:m.bridge(rows[-1],line,False)
        rows.append(line)
    outline=rows[0]+[row[-1] for row in rows[1:-1]]+rows[-1][::-1]+[row[0] for row in rows[-2:0:-1]]
    lip=[m.pt(V(m.v[i])*100-Z*.69,'dd6841') for i in outline]
    m.bridge(lip,outline)
    # Hand-trimmed foot. Leave a small patch of bare terracotta under the glaze.
    inside=[m.pt((V(m.v[i])*100).lerp(Y*1.27,.48)*V((1.,1.,0.))-Z*1.47,'ffd999') for i in outline]
    m.bridge(inside,lip)
    center=m.pt((0.,2.1,-1.24),'ba5731')
    for a,b in zip(inside,inside[1:]+inside[:1]):m.face(center,b,a)
    for j in range(ribs):
        p=fan((j+.5)/ribs,.754)
        m.orb(p+Z*.016,(.361,.48,.216),'fff2b4',7,4)
    m.orb((0,-4.72,1.03),(3.16,2.32,1.11),'cc4529',14,6)
    m.hoop((0,-6.86,1.42),1.833,.539,'f69c37',16,5)
    # The printed motif of the shop is an apricot blossom.
    p=V((0.,-5.16,2.036))
    for i in range(5):
        a=TAU*i/5
        m.orb(p+V((sin(a),cos(a),0))*.811,(.53,.574,.31),'fff1c3',7,4)
    m.orb(p+Z*.16,.481,'ef9a22',7,4)
    o.done()
    o=Object("Coin")
    m=o.Brass
    m.line((0,-1.8,0),(0,1.8,0),10.1,'ffb535',21)
    for s in [-1,1]:
        m.hoop((0,s*1.86,0),9.27,.74,'ffe882',21,6,X,Z)
        for j in range(5):
            v=V((sin(j*TAU/5),0,cos(j*TAU/5)))
            m.tube([Y*2*s,v*4+Y*2*s,v*6.48+Y*2*s],[1.21,2.24,.51],'fff1a4',n=6,axis=v.cross(Y),ratio=.54)
    o.done()
    o=Object("Heart")
    m=o.Glow
    for s in (-1,1):
        m.tube([(0,0,-7),(s*3,0,-1),(s*4,0,3.61),(s*4,0,7.)],[.6,4.9,4.61,1.91],'fa6855',n=9,res=2,ratio=.57)
    m.orb((-5.1,-2.31,4.91),(1.1,.44,.91),milk,7,4)
    o.done()
def furniture():
    o=Object("Seat")
    for j in range(6):
        o.Frame.box((0,-21.4+j*8.5,43),(163,8.16,6.2),shade('d88248',rnd(.93,1.07)))
    for s in (-1,1):
        o.Frame.box((66*s,24,44),(11,11,93),oak)
        o.Frame.box((66*s,-18,27),(11,11,54),oak)
        o.Frame.box((66*s,0,39),(12,54,8),cedar)
        o.Frame.box((66*s,0,56),(12,54,6),soft)
    for j in (0,1):
        o.Frame.box((0,19,67+j*19),(163,9,17),jade if j==0 else mint,edge=1)
        for s in (-1,1):
            o.Brass.orb((66*s,14,67+j*19),2.1,straw,6,4)
    o.done()
    for j,(name,colour) in enumerate([('Daisies',milk),('Poppies',coral),('Lavender','af95e4')]):
        o=Object(name)
        pot(o,(0,0,0),28,51,[jade,wood,blue][j],True,[colour,colour,lemon if j==0 else milk])
        for k in range(5):
            pos=V((rnd(-24,24),rnd(-15,15),rnd(86,113)))
            o.Leaves.line(V((pos.x*.61,pos.y*.46,49)),pos,1.12,'668736',5)
            sunflower(o,pos,11.3,colour)
        o.done()
    o=Object('Postbox')
    m=o.Frame
    m.box((0,0,44),(18,19,99),oak,edge=2)
    m.box((0,0,92),(59,69,39),coral,edge=3)
    m.line((0,-35,107),(0,35,107),29,coral,16)
    m.box((0,-36,104),(41,3,7),dark)
    m.box((0,-39,111),(46,9,2.6),milk)
    m.box((0,-36.8,88),(22,1,11),milk)
    o.Brass.line((31,0,89),(31,0,149),2.41,steel)
    o.Frame.box((31,-12,145),(3,29,17),lemon)
    o.done()
    o=Object("Camp")
    m=o.Frame
    m.rings([(0,38,38),(3,42,42),(8,37,37),(11,19,19)],dark,14)
    m.line((0,0,6),(0,0,247),4.65,honey,9)
    for j in range(14):
        a=j*TAU/14
        def panel(v,k):
            t=a+v*TAU/14
            return V((146*k*cos(t),146*k*sin(t),258-51*k**1.26-3*sin(v*pi)*k))
        tint=milk if j%2 else 'df4d29'
        o.Cloth.paint(.92).cloth([[panel(i*.25,k/5) for i in range(5)] for k in range(6)],tint,reverse=True)
        o.Cloth.paint(.53).cloth([[panel(i*.25,1.)-Z*(k*(7+sin(i*.25*pi)*14)) for i in range(5)] for k in (0,1)],tint,reverse=True)
        o.Cloth.paint()
        m.line(V((0,0,249)),panel(0,1.),2.1,wood,6)
    o.done()
def ladder():
    """A child's two-step ladder. The highest tread is 83 cm off the ground."""
    o=Object('Stepladder')
    m=o.Frame
    brass=o.Brass
    paint='378c80'
    rim='66b8a2'
    # A tangerine-coloured seat with narrow grain and inset nails.
    for i in (-1,0,1):
        y=i*16
        c=pigment('cf8646','f9b962',.45+.21*i)
        m.box((0,y,80.55),(63.4,15.83,4.9),c,edge=.88)
        for s in (-1,1):
            brass.orb((26*s,y,83.),(.86,.86,.31),umber,9,4)
        for j in range(7):
            m.box((rnd(-23,23),y+rnd(-6.2,6.2),83.02),
                  (rnd(3.28,11.44),rnd(.22,.48),.06),shade(c,rnd(.77,1.21)))
    for s in (-1,1):
        x=25*s
        # The splayed legs leave room for a curious pair of paws.
        for t in (-1,1):
            a=V((x,.0,77.))
            b=V((s*28.9,t*31.5,1.))
            timber(m,a,b,6.8,6.71,paint if t<0 else pine,edge=.71)
            timber(m,a.lerp(b,.906),b,7.56,7.02,oak,edge=.66)
            timber(m,a.lerp(b,.143)+X*1.38,a.lerp(b,.515)+X*1.38,4.51,6.95,shade(paint,1.186 if t<0 else .798),edge=.37)
        m.box((x,0,74.33),(7.7,41.96,9.13),jade,edge=.8)
        for r,col,w in [(4.388,steel,4.),(3.52,'dc9137',4.63),(2.04,cream,4.92)]:
            brass.line((x,0,72.7),(x+w*s,0,72.7),r,col,14)
        brass.line((x+s*2.42,-22.,35.8),(x+s*3.3,22.,35.8),1.52,chestnut,10)
        for k in (-1,1):
            brass.orb((x+s*5.92,k*17.5,35.8),(1.15,2.04,2.04),straw,12,6)
    m.box((0,0,75.33),(53.6,6.36,8.6),pine,edge=.38)
    for z,y,d,extra in ((56.,-15.,14.1,0.),(27.,-27.,18.94,1.)):
        m.box((0,y,z),(62.+extra,d,4.3),'cb813f',edge=.57)
        m.box((0,y,z+1.73),(61.35+extra,d+.37,1.86),'f6b969',edge=.63)
        m.box((0,y+1.,z-5.),(53.2,d-3.1,8.2),paint,edge=.47)
        m.box((0,-y*.783,z-5.),(53.2,4.1,7.4),jade,edge=.74)
        fy=y-d*.5+2.08
        for s in (-1,1):
            for k in (0,1):
                dx=(14.+k*5.1)*s
                m.tube([(dx-1.7*s,fy,z-5.38),(dx,fy,z-4.61),(dx+3.*s,fy,z-4.23)],[.25,1.03,.08],rim,5)
            brass.orb((20.*s,fy,z-5.),(1.,.83,1.),lemon,7,4)
        for j in range(6):
            a=j*pi/3.
            m.orb((2.02*cos(a),fy,z-5.+2.02*sin(a)),(1.,.84,.99),milk,8,4)
        brass.orb((0,fy,z-5.),1.46,'ffbe39',9,6)
    o.done()

if __name__=='__main__':
    begin()
    umbrella();bell();fruit();pastries();shells();furniture();ladder()
    finish("props/things")
