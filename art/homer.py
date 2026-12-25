"""Sugar, the post office's pied homing pigeon. Centimetres.
Broad shoulders, barred primaries, a jewel-coloured neck and a white blaze.
The two sides of the pleated tail, toes and main flight feathers can be
moved independently. Every point shares the town's z-up coordinates.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

chalk='fff9ec'
white='fffef5'
cold='d2d4db'
rain='9ba5b8'
sky='7a8fa9'
slate='616783'
black='272a41'
soot='373d56'
coal='1e2034'
ginger='f39141'
shoe='d45248'
toe='ff917b'
peak='524456'
cream='ffd461'
flame='f3421c'
green='317881'
iris='875282'
teal='3b9591'
bones=[('Crop','',(0,0,11.91)),('Throat','Crop',(0,-4.62,15.3)),
       ('Nod','Throat',(0,-6.696,21.041)),('Chin','Nod',(0,-9.69,20.24)),
       ('Eyes','Nod',(0,-8.94,21.78)),('Lower','Nod',(0,-8.94,21.78)),
       ('Rump','Crop',(0,7.12,12.68))]
m=Model('Sugar','Pennon','Crop')
def coat(p,t,k):
    underside=step(-1.2,4.5,p.y)*step(8.32,14.226,p.z)
    bib=step(12.16,16.17,p.z+.666*sin(p.x*1.82)+.52*cos(p.y))*(1.-step(-5.13,-.32,p.y))
    tint=pigment(cold,chalk,step(4.54,10.42,p.z))
    tint=pigment(tint,sky,.68*underside)
    return pigment(tint,slate,bib*.871)
def body():
    m.tube([(0,-11.24,13.42),(0,-10.32,13.16),(0,-8.3,12.56),(0,-5.27,11.773),
            (0,-1,11.43),(0,3.64,11.52),(0,7.79,12.12),(0,10.2,12.01),(0,12.41,11.43)],
           [(.08,.08),(2.75,3.2),(4.35,4.99),(5.567,6.08),(6.23,6.46),
            (5.537,5.461),(4.2,3.104),(3.19,1.751),(.18,.012)],chalk,36,3,paint=coat)
    def neck(p,t,k):
        low=step(11.81,14.648,p.z+sin(t*7.))
        high=step(16.971,19.953,p.z+.347*sin(t*4.14))
        return pigment(pigment(chalk,pigment(green,teal,.36+.226*cos(13*t)+.141*cos(p.z*6.1)),low),slate,high)
    def bend(p):
        k=step(13.07,17.36,p.z)
        return {'Crop':1.-k,'Throat':k}
    m.set(bend).paint(.28)
    m.tube([(0,-5.07,11.29),(0,-5.148,12.84),(0,-5.36,14.93),(0,-5.947,17.18),
            (0,-6.29,19.464),(0,-6.6,21.933)],
           [(5.031,5.12),(5.188,5.319),(4.81,5.162),(4.431,4.157),
            (3.52,3.468),(3.12,3.241)],slate,36,4,paint=neck)
    # Overlap the neck hackles like the scales of an artichoke.
    for k in range(2):
        for j in range(17):
            a=(j-8+.437*k)*.249
            p=V((sin(a)*(4.581-.412*k),-5.42-cos(a)*(4.971-.651*k),14.347+1.472*k+.221*cos(a*3.25)))
            r=Matrix.Rotation(a,3,'Z')@Matrix.Rotation(-.292,3,'X')
            tint=pigment(teal if not k else green,iris,.413+.343*cos(a*2.17+.651*k))
            m.orb(p,(.862,.521,1.176),tint,13,8,r,
                grad=lambda q,t,b:pigment(tint,sky,.209+.216*sin(2.*t)))
    m.paint().set("Crop")
    m.orb((0,3.16,16.1),(4.876,6.94,1.878),sky,22,11,(-.368,.0,.0),
        grad=lambda p,t,k:pigment(rain,slate,.788-.54*step(4.,9.,p.y)))
    for s in (-1.,1.):
        for i in range(3):
            m.orb((s*(3.432-.236*i),5.02+i*1.286,15.96-.546*i),(1.336,3.71,.576),sky,11,6,(-.408,-s*.214,s*.21))
def head():
    m.set('Nod')
    def plumage(p,t,k):
        splash=step(23.3,23.78,p.z+1.811*step(-7.1,-10.361,p.y)+.33*sin(p.x*3.41))
        cheek=step(2.84,3.414,abs(p.x))*step(22.,20.82,p.z)*step(-6.3,-8.89,p.y)
        tone=pigment(slate,sky,.476*step(17.4,20.1,p.z))
        return pigment(tone,chalk,max(splash,.766*cheek))
    m.orb((0,-6.787,21.315),(4.45,4.69,4.337),slate,38,24,(-.098,0,0),tilt=.945,grad=plumage)
    for j in range(4):
        h=(j-1.5)*.707
        m.orb((h,-4.237,24.566-.172*h*h),(.861,2.442,.462),pigment(white,chalk,.46+j*.128),
              13,6,(-.252+.127*j,0.,.05*h))
    for s in (-1.,1.):
        # Slightly front-facing, with a fine bare orbital rim.
        r=Euler((0.,-s*.173,-s*.601)).to_matrix()
        p=V((s*3.707,-8.969,21.821))
        m.set('Nod')
        m.orb(p+r@V((-.16*s,0,0)),(.312,1.212,1.276),soot,20,10,r)
        m.set('Eyes')
        for d,f,c in [(-.064,1.187,'ce682f'),(.003,1.131,ginger),(.057,1.069,cream),(.108,.974,coal)]:
            m.orb(p+r@V((s*d,0,.024)),(.347,.958*f,f),c,20,10,r)
        m.orb(p+r@V((s*.431,-.261,.348)),(.091,.247,.255),white,11,6,r)
        m.orb(p+r@V((s*.412,.248,-.477)),(.089,.121,.112),'91e0f4',9,5,r)
        m.set('Lower')
        m.orb(p+r@V((.014*s,0,0)),(.362,1.241,1.309),sky,19,10,r)
        m.tube([p+r@V((s*(.364-.21*k*k),k*.936,.209-.279*k*k)) for k in (-1.,-.61,0.,.61,1.)],
               [.04,.1,.109,.095,.019],coal,7,2)
        m.set('Nod')
        for i in range(3):
            x,y,z=3.681+.172*i,-8.226+.466*i,20.219-.032*i
            m.orb((s*x,y,z),(.289,.238,.106),pigment(cold,chalk,.18+.327*i),10,6,r)
    m.tube([(0,-9.65,20.99),(0,-11.201,20.731),(0,-12.38,20.414),
            (0,-13.185,20.203),(0,-13.561,19.82),(0,-13.685,19.56)],
           [(1.181,.81),(1.146,.82),(.842,.554),(.446,.379),(.194,.139),(.026,.017)],peak,19,3,
           paint=lambda p,t,k:pigment('967383',coal,step(-11.,-13.6,p.y)))
    # White cere and nostrils.
    for s in (-1.,1.):
        m.orb((s*.461,-11.307,21.171),(.608,1.004,.58),chalk,19,9,(.278,.0,s*.063))
        m.orb((s*.978,-11.562,20.968),(.092,.361,.102),'79575a',9,5,(.274,.0,-s*.303))
    m.set("Chin")
    m.tube([(0,-9.98,19.98),(0,-11.332,19.942),(0,-12.885,19.765),(0,-13.426,19.72)],
           [(1.127,.598),(1.117,.348),(.525,.214),(.109,.024)],peak,14,3,
           paint=lambda p,t,k:pigment('d08a84',soot,step(-10.,-13.8,p.y)))
    m.orb((.0,-11.646,20.154),(.839,1.489,.089),'9d4247',11,6)
def leg(s,t):
    hip='Hip'+t
    a='Ankle'+t
    f='Foot'+t
    x=s*2.03
    bones.extend([(hip,'Crop',(x,-.59,9.04)),(a,hip,(x,1.18,4.365)),(f,a,(x,-.461,.519))])
    m.set(hip)
    m.tube([(x,-1.794,10.187),(x,-1.098,7.531),(x,.326,5.71),(x,.934,5.031),(x,1.18,4.365)],
           [1.339,2.,1.43,.963,.364],cold,16,2,paint=lambda p,t,k:pigment(chalk,cold,k**1.6))
    m.orb((x,1.12,4.409),(.492,.549,.667),shoe,12,6)
    m.set(a)
    m.line((x,1.183,4.365),(x,-.46,.519),[.347,.319],shoe,12)
    # A brass capsule catches the rolled message below the red life band.
    for i in range(8):
        k=.12+i*.097
        y=1.18-k*1.641
        z=4.365-k*3.846
        m.orb((x,y-.186,z+.087),(.276,.201,.162),pigment(shoe,toe,.546),8,5,(-.377,0,0))
    if s<0:
        for u,v,q,c in [(2.105,3.799,.519,flame),(2.154,2.347,.532,cream),(3.44,3.622,.532,cream)]:
            m.line((x,1.18+(u-4.365)*.426,u),(x,1.18+(v-4.365)*.426,v),q,c,13)
        m.orb((x-.389,.38,3.02),(.21,.229,.241),chalk,10,6)
    else:
        for u,v,q,c in [(1.926,3.595,.457,green),(2.007,2.183,.476,cream),(3.289,3.536,.47,cream)]:
            m.line((x,1.18+(u-4.365)*.426,u),(x,1.18+(v-4.365)*.426,v),q,c,13)
    m.set(f)
    m.orb((x,-.461,.519),(.572,.74,.44),shoe,11,6)
    for i in [-1,0,1,2]:
        b=f+"Toe"+str(i+1)
        back=i==2
        length=1.842 if back else 3.178-.617*abs(i)
        ux=-.186*s if back else .494*i
        d=V((ux,1. if back else -1.,0.)).normalized()
        start=V((x,-.461,.519))
        rest=start+d*length*.371-Z*.187
        m.tube([start,start+d*.512-Z*.122,rest],[.302,.236,.198],shoe,8,2)
        bones.append((b,f,rest))
        m.set(b)
        joint=start+length*.655*d-Z*.204
        at=start+length*d-Z*.337
        m.tube([rest,joint,joint+d*.211-Z*.044,at],[.191,.201,.175,.142],toe,8,2)
        m.orb(joint,(.217,.216,.213),shoe,8,5)
        m.tube([at,at+d*.216-Z*.046,at+d*.347-Z*.167],[.154,.104,.018],peak,7,2)
        m.set(f)
def train():
    for j in range(12):
        a=j/5.5-1.
        p=V((a*2.021,7.14,12.51-.381*abs(a)))
        b="Stern"+str(j)
        bones.append((b,"Rump",p))
        m.set(b)
        R=Matrix.Rotation(-a*.613,3,'Z')
        d=12.653-.709*a*a
        pos=[V((0,d*y,z)) for y,z in [(0,.0),(.162,.095),(.368,.144),(.551,.078),
                                         (.644,.066),(.816,.003),(.907,-.044),(.969,.022),(1.,.208)]]
        def tone(x,t,k):
            edge=step(.423,.541,k)*(1.-step(.834,.902,k))
            tint=pigment(sky,black,edge)
            return pigment(tint,white,step(.919,.962,k) if j not in [0,11] else .704+.272*step(.823,.901,k))
        m.tube([p+R@q for q in pos],[(q,.133) for q in [.476,1.00,1.263,1.329,1.29,1.212,1.131,.889,.127]],rain,
               9,2,axis=R@X,paint=tone)
        m.tube([p+R@q+Z*.142 for q in pos[2:-2]],[.082,.066,.058,.047,.012],rain,5)
def plume(base,s,u,k,i):
    # Two dark bars and a milk-white leading edge distinguish the wings in
    # a long shot. Forearm feathers are broad, hand feathers taper sooner.
    a=-s*(.036+.435*u*u+.944*k)
    d=9.164+2.369*u+1.12*sin(u*pi)+3.62*sin(k*1.771)-1.204*k*k+.407*k
    w=1.51+.144*cos(2.3*u)+k*.118+.213*sin(k*pi)
    frame=Matrix.Rotation(a,3,'Z')
    def pt(x,y,z):
        return V(base)+frame@V((x*s,y,z))
    slots=[(.19*w,-.041*d,0.),(.161*w,.051*d,.361),(.041*w,.257*d,.538),
           (.0,.496*d,.376),(.02*w,.747*d,.051),(.027*w,.881*d,-.021),
           (.086*w,.946*d,-.074),(.172*w,d,.059)]
    widths=[(.29*w,.11),(.85*w,.23),(1.037*w,.249),(1.*w,.236),(.966*w,.173),(.852*w,.139),(.666*w,.121),(.061*w,.051)]
    def band(p,t,f):
        primary=step(11,15,i)
        white_tip=step(15,17,i)*step(.399,.586,f)
        tint=pigment(sky,soot,.212+primary*.76)
        edge=step(.754,.842,f)
        shade=pigment(tint,black,.637*edge)
        shade=pigment(shade,cold,step(.903,.966,f)*(.79-.56*primary))
        shade=pigment(shade,white,white_tip)
        return pigment(shade,rain,.061+.122*max(0,sin(t)))
    m.tube([pt(*p) for p in slots],widths,sky,8,2,axis=frame@X,paint=band)
    m.tube([pt(x,y,z+w*.917) for (x,y,z),(_,w) in zip(slots[1:-1],widths[1:-1])],
           [.073,.072,.053,.039,.025,.011],pigment(shade_for(i),cold,.419),5)
    for row in range(2):
        z=.62+.293*row
        length=(.68-.23*row)*d
        part=[(.0,-.197*length,z-.618),(.056*w,.074*length,z+.141),
              (.071*w,.537*length,z+.211),(.024*w,.87*length,z-.166),(.0,length,z-.48)]
        def hue(p,t,f):
            ash=pigment(cold,sky,.147+.304*max(0,cos(t)))
            q=(i-9.4+row*1.84)/(3.27 if row else 4.121)
            rail=step(-.18,.18,1.-q*q)*step(.371,.52,f)
            if i>=15:rail=0.
            return pigment(ash,black,rail)
        m.tube([pt(*p) for p in part],[(.23*w,.112),(.91*w,.373),(1.03*w,.341),(.739*w,.281),(.141*w,.178)],
               cold,8,2,axis=frame@X,paint=hue)
def shade_for(i):
    return sky if i<11 else soot if i<17 else chalk
def wing(s,t):
    for i in range(19):
        u=min(i/9.,1.)
        k=max(.0,(i-9)/9.)
        x=3.623+11.571*u+4.161*k
        y=-3.283-.453*u+.843*sin(pi*u)+1.08*k+2.501*k*k
        z=14.013+1.136*sin(pi*u)+.547*u-.571*k-.084*(i%2)
        p=(s*x,y,z)
        key="Wing"+t+str(i)
        bones.append((key,"Crop",p))
        m.set(key)
        plume(p,s,u,k,i)
    key='Cover'+t
    bones.append((key,'Crop',(s*3.477,-1.132,14.981)))
    m.set(key)
    m.orb((s*4.479,-.126,15.021),(2.788,5.062,2.072),rain,21,11,
          (-.19,-s*.216,-s*.061),grad=lambda p,t,k:pigment(cold,sky,.73*step(16.871,13.82,p.z)))
    for i in range(3):
        m.orb((s*(4.04+.183*i),1.462+i*.934,16.662-i*.341),(1.083,2.591,.568),
              pigment(cold,rain,.25+.15*i),12,6,(-.24,.286*s,-.13*s))
if __name__=='__main__':
    begin()
    body()
    head()
    train()
    for s,t in [(1,'L'),(-1,'R')]:
        leg(s,t)
        wing(s,t)
    m.object(rig("Homer",bones))
    print("Sugar",sum(len(f)-2 for f in m.f),len(bones),"joints")
    finish('actors/homer')
