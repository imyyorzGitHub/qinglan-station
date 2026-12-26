"""Three travelling parasols for Xiaoman.

Centimetres. A 98.5 cm cane bows into a circular arc. Store the arc
coordinate on each patch, ferrule and appliqué. At runtime the umbrella
unfolds around the lower notch and its inextensible stretchers. The
canopy is a second skin over the ribs, also on the inside of the hem.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *

# See shaders/parasol.gdshader and actors/skyhook.gd.
HUB=110.5
LENGTH=98.5
ROOT=2.7
PITCH=1.48
CURVE=.646
STAY=46.3
JOINT=.422
RADIUS=LENGTH/CURVE
OC=V((ROOT-RADIUS*cos(PITCH),0.,HUB-RADIUS*sin(PITCH)))

def arc(u):
    a=PITCH-u*CURVE
    return OC+RADIUS*V((cos(a),0.,sin(a)))

END=arc(JOINT)
RUN=END.z-sqrt(STAY*STAY-(END.x-ROOT)**2)
BASE=V((ROOT,0,RUN))
STEM,RIM,SPINDLE,STRUT,RUNNER,CANE,BRONZE,COTTON,BRAID,FLOUNCE,FINIAL,PENNANT,HARDWARE,TUBE,EXTENSION,TETHER=range(16)
PAPER='fff6d7'
GILT='ffcb61'
HONEYSUCKLE='ee8738'
FIR='346553'
LEATHER='9f4929'
PLUM='9f322a'

class Sunshade(Model):
    def __init__(self,name,design):
        super().__init__(name+'Wing_Pleat','Lawn')
        self.design=design
        self.spoke=0
    def part(self,k):
        self.role=k
        self.paint(k/15.)
        return self
    def pt(self,p,c,uv=(0.,0.),bone=None):
        v=self.matrix@V(p)
        run=uv[0]
        t=uv[1]
        if self.role in [CANE,BRONZE,COTTON,BRAID,FLOUNCE]:
            r=sqrt(v.x*v.x+v.y*v.y)
            run=clamp((PITCH-atan2(v.z-OC.z,r-OC.x))/CURVE)
            t=atan2(v.y,v.x)/TAU%1.
        elif self.role==STRUT:
            t=self.spoke/12.
            radial=v.x*cos(t*TAU)+v.y*sin(t*TAU)
            run=clamp((V((radial,0,v.z))-BASE).dot(END-BASE)/(STAY*STAY))
        elif self.role==PENNANT:
            run=clamp((v.y-1.)/47.)
        elif self.role==TETHER:
            run=clamp((v.z+8.)/-21.)
        return super().pt(p,c,(run,1.-t),bone)

    def shaft(self):
        m=self
        # Turned leather grip. A thumb and the opposing index finger
        # close around a 26 mm cylinder. A little keeper below the hand
        # carries a bell, an enameled eye and a silk wrist loop.
        def wood(p,a,k):
            return pigment('a34222','faac46',.36+.18*sin(15*a+2*k)+.38*k)
        m.part(STEM).rings([(-13.,.97,.97),(-11.,1.25,1.25),(-8.,1.45,1.45),
              (-4.,1.27,1.27),(12.,1.295,1.295),(16.,1.47,1.47),(19.,1.59,1.59),
              (21.,1.21,1.21)],LEATHER,18,paint=wood)
        m.tube([(0,0,-10.),(0,.11,-12.2),(0,-1.64,-15.35),(0,-5.,-16.7),
                (.0,-8.194,-15.43),(.0,-10.14,-12.52),(.0,-10.15,-10.26)],
               [1.317,1.341,1.477,1.483,1.391,1.165,1.408],honey,10,3,paint=wood)
        m.part(RIM)
        for z,r in [(-8.,1.39),(-6.99,1.288),(15.6,1.5),(18.35,1.78),(20.73,1.438)]:
            m.hoop(Z*z,r,.274,GILT,18,5)
        stripe=['2b837e','28749b','177b7a'][m.design]
        m.line((0.,0.,15.78),(0.,0.,18.29),1.601,stripe,16)
        m.orb((0,-10.15,-9.97),(1.54,1.49,1.88),GILT,12,6)
        m.hoop((0.,.958,-8.),1.213,.292,straw,15,5,X,Y)
        m.part(TETHER)
        cord=[(0,1.93,-8.),(.2,2.63,-12.),(1.45,3.93,-18.3),(.43,4.56,-23.42),
              (-1.91,4.75,-25.33),(-4.07,4.11,-22.536),(-3.07,3.,-15.49),(-.43,1.9,-8.)]
        m.strap(cord,.442,stripe,axis=Y,res=4,n=6,thick=.45)
        m.orb((-1.663,4.77,-26.454),1.268,GILT,11,6)
        m.hoop((-1.663,4.77,-26.687),1.251,.149,'b55a24',15,4)
        m.part(TUBE).line(Z*20.,Z*48.,1.067,'ae6026',12)
        m.part(EXTENSION).line(Z*46.6,Z*80.,.887,'ce7433',11)
        m.hoop(Z*47.2,1.01,.165,lemon,12,5)
        m.part(SPINDLE).line(Z*78.61,Z*(HUB+2.1),.731,'a34f22',10)
        m.hoop(Z*79.59,.916,.193,'ffbf50',12,5)
        # Castellated sliding runner and the notch under the crown.
        for k,z in [(RUNNER,RUN),(HARDWARE,HUB)]:
            m.part(k)
            m.rings([(z+dz,r,r) for dz,r in [(-5.3,1.62),(-4.89,1.92),(-2.18,1.69),
                    (-1.43,2.85),(-.8,3.1),(.92,3.1),(1.4,2.861),(2.,2.166)]],honey,24,
                    paint=lambda p,a,u:pigment('ad511a','ffc245',.72*u+.14*sin(a*12)))
            for dz,r in [(-4.66,1.878),(-1.26,2.863),(1.46,2.76)]:
                m.hoop(Z*(z+dz),r,.291,GILT,18,4)
    def spoke_set(self,j):
        m=self
        m.spoke=j
        a=TAU*j/12.
        e=V((cos(a),sin(a),0))
        t=V((-sin(a),cos(a),0))
        def p(q):return e*q.x+Z*q.z
        def cast(k):return p(arc(k))
        m.part(STRUT)
        m.line(p(BASE),p(END),.688,'945328',6,ratio=.79,axis=t)
        m.line(p(BASE.lerp(END,.047)),p(BASE.lerp(END,.189)),.819,'e49732',7)
        m.line(p(BASE.lerp(END,.841)),p(END),.83,'e9a33a',7)
        m.part(CANE)
        pts=[cast(k) for k in [.0,.081,.16,.256,.336,JOINT,.505,.608,.697,.797,.909,1.]]
        m.tube(pts,[.852-.417*i/11. for i in range(12)],'965028',7,axis=t,
               paint=lambda p,d,k:pigment(oak,'dd8d3c',.16+.087*sin(19.*k)+.521*k+.127*cos(d)))
        m.part(BRONZE)
        m.line(cast(.389),cast(.451),1.,'cd6927',7)
        m.line(cast(JOINT)-t*.914,cast(JOINT)+t*.914,.761,GILT,6)
        m.line(cast(.972),cast(1.),.797,honey,7)
        m.orb(cast(1.),(1.421,1.421,1.83),GILT if m.design!=1 else PAPER,9,5)
        m.orb(cast(1.)-.91*Z,1.09,'e9a333',7,4)
    def top(self):
        m=self
        tint=['d33f23','187c9e','f15926'][m.design]
        m.part(HARDWARE)
        def rotor(k):return V((cos(k),sin(k),0.))
        m.rings([(HUB-.8,5.77,5.77),(HUB+.29,7.3,7.3),(HUB+1.76,6.72,6.72),
                  (HUB+2.84,5.31,5.31),(HUB+3.67,5.02,5.02)],tint,30)
        m.hoop(Z*(HUB+2.2),6.09,.48,GILT,30,5)
        m.part(FINIAL)
        for k in range(18):
            d=rotor(k*TAU/18.)
            m.line(Z*(HUB+2.03)+d*6.274,Z*(HUB+.22)+d*7.16,.642,'ffc354',5)
        m.orb(Z*(HUB+3.97),(4.92,4.92,2.32),GILT,16,7)
        if m.design==2:
            m.tube([(0.,0.,115.),(1.1,1.11,117.),(-.37,4.,122.)],1.218,'589438',8,3)
            for i in [-1,1]:
                m.part(PENNANT)
                def leaf(u,v):
                    w=(8.12-1.521*i)*sin(pi*u)**.761
                    t=V((i*23.19*u,2.62+u*(40.+7*i),119.682+7.2*sin(pi*u)+u*(2.-4.1*i)))
                    return t+w*(V((.626,-.334*i,.722*i))*v+Z*.342*(1.-v*v))
                m.cloth([[leaf(n/14.,v) for v in [-1.,0.,1.]] for n in range(15)],
                         lambda p,t,k:pigment('367538','accc32',.28+.41*t+.173*k),reverse=True)
                m.tube([leaf(k/14.,.0)+Z*.31 for k in range(15)],.391,'d9da52',5)
            return
        m.line(Z*115.,Z*134.,.856,'ba712e',9)
        m.orb(Z*134.,1.95,GILT,12,6)
        m.hoop((.0,.0,116.),1.04,.263,oak,11,4)
        # Two bias-cut streamers. The off-centre tips move separately.
        for j in [0,1]:
            m.part(PENNANT)
            def point(t,u):
                y=(58.42-j*8.96)*u-(1.-abs(t*2.-1.))*12.76*step(.77,1.,u)
                return V((sin(u*5.33)*6.12+3.63*j*u,1.+y,
                          131.-j*6.74+4.13*u+sin(4.96*u)*3.12-(6.67-.847*u)*t))
            fl=[['2a9583','216a77'],['e44e27','ffb436']][m.design]
            m.cloth([[point(t,k/15.) for t in [.0,.5,1.]] for k in range(16)],
                     lambda p,t,k:shade(fl[j],.967+.182*sin(k*7.+t*1.543)),reverse=True)
            m.tube([point(.05,k/15.) for k in range(16)],.38,PAPER if m.design==0 else GILT,5)

    def panel(self,j):
        m=self
        a=j*TAU/12.
        def point(t,u,v=.0):
            ang=a+t*TAU/12.
            along=arc(u)
            bank=sin(t*pi)
            sew=sin(u*pi*.955)
            r=along.x-.72*bank*u
            billow=.26*bank+3.07*bank*sew+.165*sin(u*31.+j)*sew*bank
            return V((r*cos(ang),r*sin(ang),along.z+.67+billow+v))
        def band(u0,u1,tone,n=1):
            m.cloth([[point(t/10.,mix(u0,u1,b/n)) for t in range(11)] for b in range(n+1)],
                    tone,reverse=True)
        def cord(u,v,c,r=.39,n=13):
            m.tube([point(t/n,u,v) for t in range(n+1)],r,c,5)
        def patch(t,k,r,g,kind):
            # Tiny raised stitches, or the teardrop wheat kernels the
            # baker's apron and everyday parasol have in common.
            dx=V((r*cos(g),r*sin(g)))
            dy=V((-r*sin(g)*1.89,r*cos(g)*1.89))
            def xy(u,v):
                center=V((t,k))+(.5-u)*dy
                xy=center+dx*(v*.452*max(.0,sin(u*pi))**.74)
                return point(xy.x,xy.y,.447+.29*(1.-v*v))
            m.cloth([[xy(n/6.,v) for v in [-1.,.0,1.]] for n in range(7)],kind,reverse=True)
        def scallop(t,k):
            ang=a+t*TAU/12.
            w=max(.0,sin(pi*t))**.786
            width=(1.841+(10.28 if self.design!=2 else 11.431)*w)*k
            return point(t,1.)+V((.921*cos(ang),.921*sin(ang),.0))*w*k-Z*width
        def flounce(tint,border):
            rows=[[scallop(t/14.,k) for t in range(15)] for k in [.0,.268,.737,.91,1.]]
            m.part(FLOUNCE)
            m.cloth(rows,lambda p,t,k:shade(tint,1.06-.207*k+.089*sin(t*21.+j*3.8)),reverse=True)
            m.tube([scallop(t/14.,1.) for t in range(15)],.537,border,6)
            # Small cream hemstitches seen against the sky.
            for i in range(8):
                m.line(scallop(.093+i/9.53,.709),scallop(.152+i/9.53,.709),.296,border,4)
        m.part(COTTON)
        if self.design==0:
            color=[PAPER,'e6482c','fff2d0','f26339'][j%4]
            edge=GILT if j%2 else 'e78436'
            inside='d34125' if j%2 else 'ffe9b3'
            def vermilion(p,t,k):
                seam=step(.163,.0,min(t,1.-t))
                return pigment(shade(color,.927+.093*sin(k*2.6)+.036*sin(t*13.21+j*.431)),
                    'bc632f' if j%2==0 else 'ab2d2b',.14*seam+.13*step(.62,.0,k))
            band(.0,.871,vermilion,11)
            band(.871,.897,inside)
            band(.897,.924,edge)
            band(.924,.967,inside)
            band(.967,1.,'fff0bd' if j%2 else 'f6cc78')
            m.part(BRAID)
            cord(.897,.337,PAPER if j%2 else GILT)
            # Candle-coloured ears on a red ground.
            if j%2:
                ink='ffce62'
                m.tube([point(.471+.063*i/6.,.577+i*.047,.521) for i in range(7)],.364,ink,5)
                for k in range(3):
                    for s in [-1,1]:
                        n=.483+.011*k+.099*s
                        u=.787-.064*k
                        def berry(t,v):
                            return point(n+s*(t-.5)*.173+v*.039*sin(pi*t),
                                         u+(t-.5)*.057-v*.018*sin(pi*t),.604)
                        m.cloth([[berry(i/5.,t) for t in [-1.,1.]] for i in range(6)],PAPER if k==1 else ink,reverse=True)
            else:
                patch(.5,.722,.053,.0,'f8b432')
                for x in [.335,.665]:patch(x,.763,.036,.0,'ef923a')
            flounce(inside,PAPER if j%2 else GILT)
        if self.design==1:
            sea=['297d91','1e6093','42bfc1','195e85'][j%4]
            band(.0,.819,lambda p,t,k:pigment(sea,'87e7db',.058+.16*k+.093*cos(t*8.6)),10)
            band(.819,.845,PAPER)
            band(.845,.901,'67d7ca')
            band(.901,.93,PAPER)
            band(.93,1.,sea)
            m.part(BRAID)
            cord(.842,.316,PAPER)
            cord(.917,.326,PAPER)
            k=.635 if j%2==0 else .477
            center=point(.5,k,1.32)
            ew=(point(.61,k)-point(.39,k)).normalized()
            ns=(point(.5,k+.106)-point(.5,k-.106)).normalized()
            normal=ns.cross(ew).normalized()
            for s in range(7):
                if j==2 and s==1:continue
                t=s*TAU/7.+j*.173
                u=ew*cos(t)+ns*sin(t)
                v=ew*sin(t)-ns*cos(t)
                leaf=[]
                for i in range(7):
                    w=i/6.
                    d=sin(w*pi)**.651
                    stem=center+u*(1.247+w*10.41)+normal*(.39+.837*d)
                    leaf.append([stem+v*(side*d*(2.09+.67*w))+normal*.491*(1.-side*side) for side in [-1.,.0,1.]])
                m.cloth(leaf,PAPER,reverse=True)
            m.orb(center+normal*.76,3.228,lemon,11,6)
            m.orb(point(.5,.76,.793),1.329,PAPER,7,4)
            flounce(sea,PAPER)
        if self.design==2:
            rind='ee9f15'
            cap='1c8488' if j%2 else '1d9593'
            tint=['ffad16','ffc927','ffb21a','ffd943'][j%4]
            wedge=['fff892','ffe577','fff398','ffe96c'][j%4]
            band(.0,.764,lambda p,t,k:pigment(tint,wedge,.423-.239*cos(k*9.43)+.284*step(.426,.0,t)),10)
            band(.764,.806,PAPER)
            band(.806,.871,rind)
            band(.871,.897,PAPER)
            band(.897,1.,cap,2)
            m.part(BRAID)
            for t in [.0,1.]:
                def edge(k):return t+(.019+.028*step(.24,.0,k)+.066*step(.653,.769,k))*(1.-2.*t)
                span=[.0,.061,.146,.277,.435,.596,.667,.706,.733,.75,.766]
                m.cloth([[point(t,k,.436),point(edge(k),k,.429)] for k in span],PAPER,reverse=True)
                m.tube([point(edge(k),k,.442) for k in span[1:]],.413,'ffe578',5)
            for u in [.798,.863,.946]:
                for i in range(7):
                    t=i/7.
                    m.line(point(t+.016,u,.367),point(t+.085,u,.367),.36,'ffd666' if u<.811 else PAPER,4)
            for s in range(1+j%3):
                t=.31+(.239*s+.14*sin(j*3.))%.48
                k=.348+.129*s+.107*(j%2)
                patch(t,k,.063,.434,PAPER)
            flounce(cap,PAPER)
            right=V((-sin(a+.26),cos(a+.26),0))
            forward=right.cross(Z)
            for s in range(2):
                center=scallop([.366,.606][s],[.334,.447][s])
                m.hoop(center+forward*.619,2.17 if not s else 1.76,.491,'fffde7',11,5,right,Z)
        # Piped ridge left loose below the metal tip.
        m.part(BRAID)
        m.tube([point(.0,i/13.,.155) for i in range(14)],.347,GILT if self.design==0 else PAPER,5)
    def build(self):
        self.shaft()
        for i in range(12):
            self.panel(i)
            self.spoke_set(i)
        self.top()
        print(self.name,len(self.v),'vertices',len(self.f),'faces',RUN)
        self.object()

if __name__=='__main__':
    begin()
    for i,name in enumerate(['Parasol','Seabloom','Zest']):
        Sunshade(name,i).build()
    finish("props/headroom")
