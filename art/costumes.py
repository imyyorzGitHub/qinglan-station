"""Grandma's apron and the captain's summer uniform.
Two complete clothing rigs. The hem has its own pivots around the hips;
each foot is still free to reach the ground or a step.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from children import *
red='d84935'
deep='96332b'
teal='1d6d68'
marine='21486c'
navy='192e51'
citrus='ffba27'
lemon='ffe399'
brass='e99d37'
icing='fff4db'
chalk='f1cb94'
mint='518c57'
gold='ffcd5b'
sky='76bfce'
berry='b82e2e'

def apricot(m,p,size=1.,seed=0.):
    at=V(p)
    m.orb(at,V((1.21,.83,1.24))*size,citrus,13,7)
    m.tube([at+V(q)*size for q in [(0,-.12,1.06),(.0,-.13,1.39),(.47,-.16,2.06)]],size*.079,'6d3625',5)
    for s in [-1.,1.]:
        m.orb(at+V((.91*s,-.088,1.404))*size,V((.963,.276,.409))*size,mint,9,6,(.0,-.391*s,seed))
    m.orb(at+V((-.35,-.741,.312))*size,V((.226,.136,.234))*size,lemon,8,5)
    m.tube([at+V(coord)*size for coord in [(0,-.51,-.965),(.279,-.829,-.46),(.36,-.813,.31),(.29,-.56,.89)]],size*.06,'ec8430',6,2)

class Baker(Figure):
    coat='37766c'; band='305a56'; linen='ffebcf'
    clothes='c54230'; cuff='f77954'; seam='ffc998'; belt='803c25'
    shoe='8f3e2d'
    extra_bones=[('DrapeL','Pelvis',(7.08,0,72.)),('DrapeR','Pelvis',(-7.08,0,72.)),
                 ('TrailL','Pelvis',(7.08,0,72.)),('TrailR','Pelvis',(-7.08,0,72.)),
                 ('PleatSideL','Pelvis',(14.,0,72.)),('PleatSideR','Pelvis',(-14.,0,72.)),
                 ('Strings','Pelvis',(0,11,81.))]
    def straw(self):
        # A proofed, pleated cotton toque with an embroidered apricot.
        cap=self.weave.set('Hat')
        seam=self.strands.set('Hat')
        def tip(p,t,k):
            q=cos(13*t+.12*k)
            return V((p.x+3.21*k+.77*sin(t)*q,p.y+4.*k-.77*cos(t)*q,p.z-.12*p.y-.148*p.x+q*.521))
        def cream(v,t,k):
            return pigment('da925d',icing,.47+.35*k+.18*cos(t*13+.24*k))
        cap.rings([(151.,16.8,16.72),(153.18,19.49,18.76),(155.69,21.19,20.),(160.,22.61,20.89),
            (164.12,21.26,20.11),(167.64,16.84,16.59),(169.33,9.77,9.16),(169.61,1.1,1.)],
            icing,52,2,warp=tip,paint=cream)
        def slant(p,t,k=.0):
            p.z-=.21*p.y+.138*p.x
            return p
        cap.rings([(146.48,16.13,16.64),(147.05,17.14,17.64),(152.67,17.68,18.04),(153.89,17.,17.86)],
            red,34,warp=slant,paint=lambda p,t,k:pigment(deep,red,.63+.31*cos(7*t-3*k)))
        for i in range(2):
            seam.hoop((0,0,148.03+i*4.07),(17.61,17.94),.181,lemon,n=52,m=5,warp=slant)
        cap.orb((-7.01,-16.52,154.06),(3.614,1.883,3.56),icing,16,7,(0,0,-.431))
        apricot(seam,(-7.71,-18.14,153.79),1.66,-.417)
        cap.orb((3.512,4.16,169.21),(2.243,2.363,1.45),berry,11,6)
        # Two long ribbons are tied to the back of the headband.
        cap.set("Bows")
        for s in (-1,1):
            cap.orb((4.31*s,17.91,146.74),(5.13,1.89,2.96),red,13,7,(.0,-s*.244,0),power=.74)
            cap.strap([(0.,17.96,146.29),(2.08*s,20.38,141.29),(5.07*s,20.93,134.91),(7.43*s,19.89,130.61)],
                [1.,2.33,2.18,2.72],red,res=3,thick=.287)
        cap.orb((0,18.9,146.17),(2.61,2.31,2.19),deep,13,7)
    def accessory(self):
        # Cream bib and a piped, hand-embroidered pocket over the blouse.
        m=self.main.set(self.body_weight)
        line=self.strands.set(self.body_weight)
        met=self.metal.set(self.body_weight)
        def bib(x,z): return V((x,-11.963+.024*x*x+.16*max(0.,z-97),z))
        rows=[[bib(t*w/8,z-.641*cos(1.57*t/8)) for t in range(-8,9)] for w,z in [(13.,81.24),(12.2,86.),(11.3,94.),(11.02,101.073),(10.66,102.24)]]
        self.folds.set(self.body_weight).cloth(rows,lambda p,u,v:pigment('e4ba82',icing,.79+.148*sin(u*8.71)),reverse=True)
        line.tube(rows[-1],.178,chalk,5)
        line.tube(rows[-2],.114,berry,5)
        for s in (-1,1):
            self.stud(met,(s*8.71,-10.48,99.61),1.014,brass)
        apricot(line,(.0,-12.23,92.413),2.323)
        for s in (-1,1):
            for j in range(3):
                p=bib(s*(2.83+1.237*j),88.31+j*1.03)
                line.orb(p-Y*.24,(.36,.29,.369),teal,7,4)
        self.skirt()
    def skirt(self):
        def hem(p):
            # Ease the front onto the knees and the back onto the seat.
            # Each fan meets at a separate side pleat. Vary with angle
            # instead of an x/z box so embroidery follows the cloth.
            f=step(-.43,.43,p.x/max(.01,p.xy.length))
            if p.z>=77.:return self.body_weight(p)
            d=step(77.,62.741,p.z)
            angle=-p.y/max(.01,sqrt(.732*p.x*p.x+p.y*p.y))
            front=step(.043,.737,angle)
            back=step(-.071,-.843,angle)
            side=1.-front-back
            w={"DrapeL":f*d*front,"DrapeR":(1.-f)*d*front,"TrailL":f*d*back,
               "TrailR":(1.-f)*d*back,"Pelvis":1.-d,"PleatSideL":f*d*side,"PleatSideR":(1.-f)*d*side}
            w={k:a for k,a in w.items() if a>.00001}
            assert 1<=len(w)<=4
            return w
        m=self.main.set(hem)
        line=self.strands.set(hem)
        m.rings([(79.35,15.68,11.986),(79.89,16.491,12.73),(80.62,16.47,12.83),
                 (82.96,15.74,12.161),(84.06,15.03,11.69),(84.711,14.59,11.33),
                 (84.937,14.07,10.86),(84.72,12.84,8.586)],icing,42,power=.84,cap=False)
        for z,rx,ry in [(80.738,16.566,12.862),(84.014,15.174,11.832)]:
            pts=[V((rx*signpow(sin(i*TAU/42),.84),-ry*signpow(cos(i*TAU/42),.84),z)) for i in range(42)]
            line.tube(pts,.083,chalk,loop=True,n=4,axis=Z)
        rows=[(46.66,24.47,21.),(48.12,24.78,21.),(50.,24.,20.110),(57.5,22.93,18.66),(65.71,20.74,16.21),
              (73.,18.47,14.72),(77.,17.22,13.19),(81.39,15.47,11.71)]
        def fold(p,t,k=.0):
            power=.412+.621*step(82.,46.,p.z)
            return p+V((sin(t),-cos(t),.324))*power*(.731*cos(11*t+.21*k)+.302*sin(17*t+.081*k))
        def dye(p,t,k):
            # A facing of the same cotton is sewn to the skirt behind
            # the bib. It shows at the inside turn of a deep pleat.
            if cos(t)>.62 and p.z>=61.57:return pigment(chalk,icing,.728)
            k1=max(.0,sin(t*11+.137*k))
            base=pigment('9f2924',red,.51+.428*k1)
            return pigment(base,'ed8060',.24*step(75.,46.,p.z))
        m.rings(rows,red,80,smooth=2,warp=fold,paint=dye,cap=False)
        liner=self.folds.set(hem)
        liner.rings([(z+.07,rx-.434,ry-.427) for z,rx,ry in reversed(rows)],deep,80,smooth=2,
            warp=lambda p,t,k:fold(p,t,1-k),cap=False)
        for z,rx,ry,w in [(46.78,24.86,21.31,.76),(50.6,24.42,20.52,.36),(51.71,24.26,20.45,.24)]:
            line.hoop((0,0,z),(rx,ry),w,icing,n=80,m=6,warp=fold)
        # Embroidered dots around the lower hem.
        for s in range(42):
            t=(s+.5)*TAU/42
            if abs(cos(t))>.45 and cos(t)>.0: continue
            p=fold(V((sin(t)*23.89,-cos(t)*19.696,55.12)),t,.35)
            m.orb(p,(.61,.39,.66),icing,7,4,(.0,.0,t))
        base=[]
        # Match every vertex and pose of the underlying red skirt at
        # the knee. A coarse overlay otherwise cuts through the pleats.
        for j,(z,rx,ry) in enumerate(curve(rows,2)[4:]):
            edge=[]
            for i in range(-14,15):
                t=i*TAU/80.
                lift=(i/14.)**2*7.462*step(68.,50.,z)
                loft=1.278-.693*step(72.,81.,z)
                p=V((sin(t)*(rx+loft),-cos(t)*(ry+loft),z+lift))
                edge.append(fold(p,t,(j+4.)/14.))
            base.append(edge)
        self.folds.set(hem).cloth(base,lambda p,u,v:pigment('deb17c',icing,.779+.166*sin(u*26.+.79*v)),reverse=True)
        line.tube(base[0],.53,icing,7)
        line.tube([p+Z*1.4-Y*.23 for p in base[0]],.149,red,6)
        for s in [-1,1]:
            edge=[row[0 if s<0 else -1] for row in base]
            line.tube(edge,.411,icing,7)
            line.tube([p-Y*.39-X*(s*1.23) for p in edge],.166,'d49359',5)
        # A soft bow with moving free ends.
        m.set('Strings')
        line.set('Strings')
        for side in [-1.,1.]:
            def fabric(p,t,k):
                shade=.782+.217*cos(2.*t)+.182*cos(3.*t+3.644*k)-.14*cos(7.07*k-.446*t)
                return pigment('ca8a61',icing,shade)
            def edge(q):
                return [(side*(1.32+.28*q),14.617+q*.966,81.68),
                         (side*(4.511+.14*q),13.677+q*2.067,82.264),
                         (side*(8.443-.15*q),12.841+q*2.,83.173),
                         (side*(9.981-.12*q),12.218+q*1.473,83.421)]
            for u in (0.,1.):
                m.tube(edge(u),[(1.151,.66),(2.092,.966),(3.51,1.12),(3.876,.371)],
                       icing,12,res=3,axis=Z,paint=fabric)
            line.tube([(side*1.86,15.927,81.741),(side*3.117,16.667,82.293),
                       (side*5.94,16.578,83.169),(side*7.8,15.928,84.421)],
                      [.037,.112,.071,.021],chalk,axis=Z,n=4,res=2)
            m.strap([(.0,14.7,81.1),(side*3.41,16.1,75.),
                (side*7.31,17.9,66.72),(side*10.28,19.848,60.12)],
                [1.43,2.6,2.6,3.31],icing,res=3,thick=.271,paint=fabric)
        m.orb((0.,14.782,81.68),(2.793,2.426,2.979),chalk,15,8,power=.813)
        m.orb((.0,15.328,81.714),(1.722,2.191,2.927),icing,12,8,(.0,-.13,.0),power=.571)
        line.tube([(-1.574,16.337,80.777),(-1.038,17.458,81.73),(-1.226,16.791,83.616)],
                  [.031,.081,.017],chalk,axis=X,n=4,res=3)
    def shadow(self):
        self.hat=False
        Figure.shadow(self)
        self.hat=True
        m=self.meshes[-1]
        m.set('Hat')
        m.orb((0.,0.,154.),(19.82,20.92,11.87),icing,11,6)


class Sailor(Figure):
    """The captain's old cap, with an enamel boat pin instead of her anchor."""
    clothes='204567'; cuff='34648a'; seam='78a7b4'; linen='fff9dc'
    shoe='964a34'; coat='d9362b'; band='d84932'
    puffed=False
    def straw(self):
        m=self.weave.set('Hat')
        met=self.metal.set('Hat')
        acc=self.strands.set('Hat')
        def tilt(p,t,k=.0):
            p.z+=-.14*p.y+.067*p.x
            return p
        def shaper(p,t,k):
            p=tilt(p,t,k)
            p.z+=.251*sin(t*7+.36*k)
            return p
        def dye(p,t,k):
            return pigment('d6a275',icing,.418+.631*step(0.,.68,k)+.097*cos(t*7.+k))
        m.rings([(146.04,15.73,16.37),(146.91,16.53,16.92),(151.96,17.38,17.28),(152.26,16.72,16.69)],
            navy,34,warp=tilt)
        m.rings([(150.69,16.37,16.97),(151.77,18.,17.89),(153.67,19.63,19.26,0,-.71),(157.44,20.16,20.14,0,-.99),
            (159.66,19.1,19.51,0,-.72),(160.39,17.94,18.91),(161.38,12.88,13.47),(161.63,5.6,5.66),(161.83,.19,.16)],
            icing,33,2,warp=shaper,paint=dye)
        acc.hoop((.0,.0,147.39),(16.659,17.18),.149,sky,n=34,m=5,warp=tilt)
        acc.hoop((.0,-1.,157.89),(20.26,20.33),.198,chalk,n=36,m=5,warp=tilt)
        # Peak and double golden braid.
        m.orb((0,-13.16,148.25),(13.16,10.64,1.01),navy,28,6,(.136,-.077,0))
        acc.tube([(11.99*sin(t*.157),-13.27-10.1*cos(t*.157),148.227-1.364*cos(t*.157)+.847*sin(t*.157)) for t in range(-8,9)],.213,gold,n=6,res=2)
        for i in range(2):
            q=[V((16.91*sin(k*.113),-17.39*cos(k*.113),148.74+i*.541+.171*k+.52*cos(k*.113))) for k in range(-8,9)]
            met.tube(q,.307,gold,n=6,res=2)
        for s in (-1,1):
            self.stud(met,(13.233*s,-11.042,149.71+1.37*s),1.12,gold)
        # Enamel badge. Fine rigging and the same red sun as in the framed print.
        met.orb((0,-21.146,158.49),(3.926,.754,3.74),marine,19,9)
        met.hoop((0,-21.529,158.49),(3.88,3.63),.326,gold,24,6,X,Z)
        met.line((.14,-22.141,156.681),(.14,-22.141,161.255),.17,icing,n=7)
        self.folds.set('Hat').cloth([[(.0,-22.198,158.06),(2.224,-22.12,158.16)],
                  [(.0,-22.22,160.88),(.121,-22.18,160.876)]],icing,reverse=True)
        met.tube([(-2.441,-22.041,157.471),(-1.37,-22.084,156.727),(.0,-22.16,156.774),(2.24,-22.041,157.044)],
            [.04,.531,.401,.071],gold,n=6,res=3)
        met.orb((-1.243,-22.15,159.44),(.692,.28,.71),red,11,6)
        for s in (-1,1):
            m.set("Bows")
            m.strap([(s*.764,16.37,146.971),(s*1.893,18.46,144.09),(s*3.08,18.63,137.81),
                     (s*5.041,18.687,130.213),(s*8.64,19.379,123.279)],
                [1.02,2.,2.1,2.42,2.567],navy,res=3,thick=.374)
            acc.set("Bows").line((s*6.312,19.735,124.11),(s*9.38,19.91,125.64),.341,gold,6)
        m.orb((.0,16.48,146.26),(3.1,1.732,2.441),marine,12,6)
    def suit(self):
        m=self.main.set("Neck")
        m.rings([(105.,5.3,5.1),(114.,4.61,4.361),(120.,5.1,4.641),(124.,5.87,5.43)],self.skin,17)
        m.set(self.body_weight)
        levels=[(77.61,14.28,10.21),(79.53,14.49,10.16),(83.67,13.96,9.69),(85.5,14.61,10.2),
              (88.31,14.99,10.23),(92.51,14.371,9.97),(97.33,14.48,9.626),(103.21,15.71,9.25),(107.41,15.74,7.61),
              (109.68,11.96,6.77),(111.041,5.001,4.92)]
        def pleat(p,t,k):
            return p+V((sin(t),-cos(t),0))*.526*sin(t*8.+k*.96)*step(93.,82.,p.z)
        m.rings(levels,icing,26,2,warp=pleat,power=.936,
            paint=lambda p,t,k:pigment('d49a74','fffbde',.927+.196*cos(t*8.+k*.86)-.313*step(89.,80.,p.z)))
        m.rings([(78.21,14.86,10.744),(79.,15.41,10.97),(82.91,15.34,11.23),(83.063,15.02,11.02)],
             navy,26,power=.86,warp=pleat)
        self.metal.set(self.body_weight).box((0.,-11.374,80.46),(5.51,1.124,4.13),brass,edge=.47)
        m.box((.0,-11.978,80.56),(3.84,.334,2.3),navy)
        mend=self.strands.set("Chest")
        for j in range(3):
            mend.tube([(-5.+k*1.249,-9.951+abs(k-4)*.232,100.38+j*2.08) for k in range(9)],.574,marine,6,2)
        for s in (-1,1):
            # The previous sleeve has switched this layer to a moving arm.
            mend.set("Chest")
            # Front sailor collar wraps to a square flap at the back.
            inner=[(.46*s,-10.613,97.54),(3.621*s,-10.264,102.37),(6.44*s,-8.741,106.47),
                    (6.37*s,-5.23,110.83),(6.05*s,.0,111.688),(5.79*s,5.2,110.437),(5.33*s,8.24,107.16)]
            outer=[(3.41*s,-10.672,98.07),(8.29*s,-9.396,101.096),(13.16*s,-6.891,105.12),
                  (15.21*s,-4.161,108.091),(15.84*s,.08,109.97),(15.07*s,4.916,108.27),(14.84*s,7.92,104.31)]
            rows=[]
            for v,w in zip(inner,outer):
                rows.append([V(v).lerp(V(w),i*.2)+Z*(sin(pi*i*.2)*.308) for i in range(6)])
            self.folds.set("Chest").cloth(rows,marine,s<0,True)
            for j in [0,1]:
                mend.tube([a[-1-j]+V((.0,-.126,.208)) for a in rows],.242 if j==0 else .157,icing,6,3)
            under='Arm'+('L' if s>0 else 'R')
            self.arm(s)
            m.set(under)
            m.rings([(88.,4.361,4.81,s*17.931,.52),(90.241,5.31,5.621,s*17.718,.35),
                 (93.1,5.69,5.86,s*17.48,.31),(98.67,5.993,5.886,s*16.791,.213),(104.,5.88,5.75,s*15.01,.23),
                 (107.81,4.581,4.34,s*14.521,.31),(108.85,2.47,2.39,s*13.2,.131)],
                 'fff6d9',19,2,paint=lambda p,t,k:pigment('d29872',icing,.672+.12*sin(t*9.-k*.43)+.36*step(.04,.74,k)))
            m.rings([(88.14,5.1,5.143,s*17.926,.51),(89.13,5.74,5.842,s*17.795,.39),(92.304,5.922,6.013,s*17.532,.292)],marine,18)
            self.strands.set(under).hoop((s*17.66,.396,90.34),(5.843,5.928),.34,icing,18,5)
        m.set("Chest")
        m.rings([(107.182,7.141,9.93),(109.477,8.04,10.138),(111.331,7.607,9.66),
                  (112.551,6.791,7.86),(112.869,5.312,5.561)],red,28,
                warp=lambda p,t,k:p-Z*max(0,cos(t))**3*(4.661-3.*k),
                paint=lambda p,t,k:pigment(berry,red,.669+.327*sin(k*8.41+.35*sin(t*5.))))
        m.set("Scarf")
        m.orb((0.,-10.61,101.212),(2.5,1.93,2.769),berry,14,7,(.0,.4,.0))
        for s in [-1.,1.]:
            m.strap([(0.,-10.71,101.11),(s*1.861,-11.974,98.34),(s*2.74,-11.569,94.61),
                  (s*3.16,-11.744,91.654+s*1.351),(s*5.41,-11.77,87.789+s*1.476)],
                  [1.41,2.42,2.13,2.41,3.12],red,res=3,thick=.516)
        self.metal.set("Scarf").orb((0.,-12.417,101.34),(.895,.41,.901),gold,11,6)
        back=[[(14.76*i/9,10.72-1.97*(i/9)**2+.53*cos(j*.73),96.41+2.086*j+1.86*(i/9)**2) for i in range(-9,10)] for j in range(7)]
        self.folds.set("Chest").cloth(back,marine,True,True)
        for j in [0,1]: self.strands.set("Chest").tube(back[j],.246,icing,6,2)
    def accessory(self):
        # A leather telescope case hangs from an amber shoulder sling.
        m=self.main.set(self.body_weight)
        line=self.strands.set(self.body_weight)
        met=self.metal.set(self.body_weight)
        path=[(-14.54,5.61,79.316),(-14.92,-2.71,80.1),(-11.,-8.92,82.86),(-8.46,-11.522,85.352),(-4.27,-12.182,89.76),
              (.0,-12.661,94.29),(4.721,-12.31,99.21),(9.56,-9.23,104.441),(11.52,-4.936,109.068),(12.116,.136,110.717),
              (11.42,5.83,109.1),(9.13,9.814,105.41),(4.59,11.71,100.219),(-1.02,12.062,94.112),(-7.998,9.93,86.58),(-14.54,5.61,79.316)]
        m.strap(path,1.668,'a55730',res=3,thick=.552)
        line.tube([(x+.57,y+.654 if y>0 else y-.654,z) for x,y,z in path],.102,lemon,5,2)
        self.stud(met,(8.45,-10.76,103.18),.951,gold)
        for p in (m,line,met):
            p.set('Pouch').transform((-12.71,11.824,73.641),(.081,.49,.572))
        m.rings([(-11.,4.442,4.442),(-10.,5.17,5.17),(8.63,5.279,5.279),(10.041,4.865,4.865)],'90471f',17)
        m.rings([(8.41,5.371,5.371),(10.622,5.66,5.66),(11.61,5.291,5.291)],'d2843f',17)
        for z in [-9.31,-6.24,6.42,9.18]: met.hoop((0.,0.,z),5.39,.571,gold,16,6)
        met.rings([(11.61,3.242,3.242),(14.61,3.374,3.374),(15.,3.125,3.125)],gold,16)
        m.orb((.0,.0,14.92),(2.53,2.53,.744),teal,12,6)
        for p in (m,line,met): p.transform()
    def shadow(self): Baker.shadow(self)
if __name__=='__main__':
    Baker('Apron').build()
    Sailor('Sailor').build()
