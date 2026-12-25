"""Zhu, the boat carpenter's granddaughter, and the shingle in her satchel.

The two little buns are independent of the skull. Each is tied to the end
of a short tuft; the loops and cut ends of the ribbons can fall behind.
Baked posture faces -Y; the Godot character looks up the local Z axis.
"""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from children import *
from neighbours import xpin

chalk='fff5d7'
shell='fff2be'
salmon='e8462e'
thread='ff955b'
red='a63420'
turquoise='237b84'
pool='46aaad'
deep='18465c'
seal='123244'
gold='ed9424'
sun='ffcb43'
ochre='a35027'
twine='cc6c38'
wood='744026'
maroon='562329'
basil='70a13d'
ink='2a202b'
light='fff6de'
BONE={-1:'R',1:'L'}

def fan(m,a,r,main,edge,brass):
    x,y,z=a
    # Scallop with seven fluted grooves, a pair of ears and a drilled eye.
    m.orb((x,y,z+.12*r),(r,r*.22,.859*r),main,15,8)
    for j in range(7):
        angle=(j-3)*.347
        u=sin(angle)*r
        v=cos(angle)*r*.669
        hump=z+.322*r+v
        p=V((x+u,y-r*.13,hump))
        f=V((x,y-.12*r,z-r*.67))
        axis=f-p
        m.orb(f.lerp(p,.51),(.217*r,.164*r,.523*axis.length),
              pigment(edge,main,.32+.369*(1-j%2)),9,5,Z.rotation_difference(axis))
        m.tube([f,f.lerp(p,.42)-Y*r*.214,p-Y*r*.067],[.01*r,.049*r,.016*r],brass,5,2)
    m.box((x,y,z-.702*r),(1.207*r,.331*r,.276*r),edge,edge=.081*r)
    m.orb((x,y-r*.224,z-.717*r),.137*r,brass,8,5)

class Zhu(Figure):
    hat=False
    hair='3b2929'
    hair_dark='211a23'
    hair_lit='885441'
    skin='f7ba85'
    shade='c8794e'
    cheek='ef815b'
    eye='753f28'
    lashes=2
    freckles=True
    linen=chalk
    clothes=salmon
    shoe=sun
    puffed=False
    cuff_end=97.76
    face_scale=V((1.184,1.129,1.131))
    def __init__(self):
        super().__init__('Zhu')
    def cranial(self,p):
        x,y,z=p
        chubby=1.+.043*exp(-((z-128.)/4.)**2)
        return (x*self.face_scale.x*chubby,y*self.face_scale.y-.58,(z-120.)*self.face_scale.z+115.87)
    def build(self):
        begin()
        bones=[b for b in skeleton(True) if not b[0].startswith(('Curl','Temple'))]
        bones=[(b,parent,self.cranial(pt) if b in ('Head','Bob','Locks','Hat','Bows','Mouth',
            'Lip','Blink','Look','Happy','Brow') else pt) for b,parent,pt in bones]
        for s,key in BONE.items():
            bones += [('Bun'+key,'Head',self.cranial((s*12.47,7.161,148.311))),
                      ('Sail'+key,'Bun'+key,self.cranial((s*15.82,7.03,148.376)))]
        rigging=rig(self.name,bones)
        self.portrait()
        self.locks()
        self.suit()
        self.trousers()
        self.accessory()
        self.shadow()
        for s in (-1,1):
            self.meshes[-1].set('Head').orb((17*s,8,151),(7.2,6.8,7.2),ink,8,5)
        items=[]
        for m in self.meshes:
            for i,(pt,joint) in enumerate(zip(m.v,m.w)):
                p=[a*100 for a in pt]
                if joint in ['Head','Bob','Locks','Hat','Bows','Mouth','Lip','Blink','Look',
                             'Happy','Brow','BunL','BunR','SailL','SailR']:
                    if joint in ['Blink','Look','Happy']:
                        p[1]-=.117
                        p[2]=134.86+(p[2]-134.86)*1.04
                    p=self.cranial(p)
                m.v[i]=tuple(.01*v for v in p)
            if len(m.v):items.append(m.object(rigging))
        from portrait_light import shade as light_pose
        light_pose(items)
        self.projection(items)
        from strand import chart
        chart(self,items)
        print("Zhu",sum(sum(len(f)-2 for f in m.f) for m in self.meshes),"triangles")
        finish('actors/zhu')
    def locks(self):
        m=self.hairmesh.set('Head')
        def streak(p,t,k):
            band=.064*sin(8.*t+.51*k)+.136*step(.17,.9,k)
            return pigment(self.hair_dark,self.hair,.62+band)
        def hem(v,t,k):
            return v+V((.083*sin(t*9.)*k,-.16*cos(t*9.)*k,.13*sin(t*9.12+1.4)*k))
        m.rings([(136.,5.1,5.11,.0,6.34),(140.,14.81,15.4,.0,1.511),
            (145.,15.84,15.94,.0,.17),(150.,14.81,14.62,.0,.064),
            (153.74,12.29,12.35,.0,-.02),(156.21,6.02,6.41,.0,.09),
            (156.8,1.341,1.041,.0,.09)],self.hair,38,smooth=2,warp=hem,paint=streak)
        m.rings([(120.85,3.7,1.33,.0,10.14),(122.76,9.327,4.36,.0,10.84),
            (127.66,12.631,7.811,.0,9.53),(136.2,15.224,11.176,.0,6.42),
            (142.427,15.7,14.126,.0,2.14),(147.414,14.983,14.52,.0,1.181)],
            self.hair,31,smooth=2,paint=streak)
        self.brush={}
        def curl(points,width,ratio=.622,axis=X,res=3):
            def feather(v,t,k):
                glow=.338*step(.0,.94,cos(t-.182))+.178*sin(5.7*k+.32)
                return pigment(pigment(self.hair,self.hair_lit,glow),self.hair_dark,.334*k*k)
            start=len(m.v)
            m.tube(points,width,self.hair,n=7,axis=axis,ratio=ratio,res=res,paint=feather)
            for idx in range(start,len(m.v)):self.brush[idx]=m.uv[idx]
        # A fringe cut rather badly with a pair of sailmaker's shears.
        m.set('Locks')
        for j in range(-5,6):
            a=j*.215-.036
            s=sin(a)
            c=cos(a)
            level=140.+.731*sin(1.813*j)+.633*cos(.72*j)+.52*c+2.275*step(3.,5.,abs(j))
            d=sin(j*.837+1.346)*.647
            sweep=.923+.322*cos(j*.71)+d
            def lock_point(r,z,x=.0):
                return (s*r+c*x,.14-c*r+s*x,z)
            path=[lock_point(8.61,154.37,-1.66),lock_point(13.62,151.529,-1.32),
                  lock_point(15.456,146.26,-.73),lock_point(15.42,level+2.681,.03),
                  lock_point(15.07,level+.401,.691*sweep),lock_point(14.916,level,sweep)]
            curl(path,[1.76,2.681,2.491,2.414,1.295,.082],.577,V((c,s,0)))
            hi=[V(p)+V((s,-c,.0))*r for p,r in zip(path[1:4],[1.342,1.37,1.212])]
            if j%3!=0:
                self.strands.set('Locks').tube(hi,[.026,.137,.04],self.hair_lit,5,2,axis=Z)
        # Wisps at the temples, tucked behind the ear.
        for side,k in BONE.items():
            m.set('Bob')
            for j in range(4):
                y=-8.28+1.69*j
                curl([(side*11.,-7.9,148.65),(side*(12.87+.417*j),y-.08,141.27),
                      (side*(13.24+.567*j),y-.081,136.084),(side*(12.984+.476*j),y-.383,130.),
                      (side*(12.36+.625*j),y-.72+1.26*sin(2.46*j),126.722+2.8*cos(2.374*j))],
                      [1.855,1.943,1.669,.942,.04],.672,Y)
            for i in range(6):
                w=(i+1)*1.787
                curl([(side*13.,5.57,144.19),(side*(15.03-.004*w*w),.81+w,141.127),
                      (side*(14.8-.0337*w*w),1.96+w,135.877),(side*(13.14-.057*w*w),4.29+w,126.741),
                      (side*(11.84-.057*w*w),4.21+w,123.411+2.96*sin(i))],
                      [2.,2.448,2.163,1.432,.117],.632,Y,2)
            m.set('Head')
            # A dark parting and small comb marks on the back of the head.
            for j in range(9):
                rise=126.7+3.351*j
                a=step(152.,158.,rise)
                p=V((.061,15.921-.022*(rise-136)**2,rise))
                q=V((side*(6.21-2.67*a),15.233-.019*(rise-137.)**2,rise+(150.-rise)*.09))
                r=V((side*(12.815-2.041*a),9.631,147.325+(j-4)*1.046))
                hi=V((side*14.61,7.71,149.01))
                m.tube([p,q,r,hi],[.84,1.187,1.384,.31],self.hair,6,3,axis=Z,ratio=.68,paint=streak)
            hairband=V((side*14.39,7.29,148.55))
            m.line(V((side*11.3,6.863,146.245)),hairband,4.47,self.hair,12)
            m.set('Bun'+k)
            p=V((side*18.024,7.231,152.31))
            m.orb(p,(6.84,6.973,7.414),self.hair,17,11)
            for i in range(10):
                t=TAU*i/10
                axis=V((sin(t),cos(t),.0))
                strip=[]
                for h in range(7):
                    z=h/6*pi
                    strip.append(p+V((sin(t+.61*cos(z)),cos(t+.61*cos(z)),.0))*(sin(z)*6.454)+Z*(cos(z)*6.15))
                curl(strip,[1.1,2.09,2.273,2.347,2.131,1.552,.379],.624,V((cos(t),-sin(t),0)),2)
            a=self.folds.set('Bun'+k)
            axis=V((side,.35,.432)).normalized()
            u=axis.cross(Y).normalized()
            v=u.cross(axis)
            a.hoop(hairband,(5.271,5.427),1.011,salmon,20,6,u,v)
            charm=hairband+V((side*.643,-6.944,-.61))
            a.line(charm,hairband,.831,salmon,8)
            xpin(a,charm,3.206,chalk)
            a.orb(charm+V((side*.31,-.493,.0)),(.883,.747,.882),gold,8,5)
            a.set('Sail'+k)
            for sign in (-1,1):
                a.tube([charm,charm+V((1.676*side,-.088,-2.68)),
                    charm+V(((2.69+.74*sign)*side,1.804-.92*sign,-5.46)),
                    charm+V(((3.116+1.61*sign)*side,2.663-2.634*sign,-7.46+1.88*sign)),
                    charm+V(((2.346+2.49*sign)*side,3.41-2.939*sign,-8.039+2.15*sign))],
                    [.58,.932,1.04,1.1,.38],salmon if sign<0 else gold,6,3,axis=Y,ratio=.266)
        m.set('Head')
        curl([(-3.7,-1.81,154.3),(-2.44,-1.14,157.09),(.4,-.44,158.71),(3.86,-.42,158.17),
              (5.311,.04,156.57)],[.39,.61,.513,.371,.012],.546,Y)
    def suit(self):
        m=self.main.set(self.body_weight)
        a=self.folds.set(self.body_weight)
        e=self.metal.set(self.body_weight)
        def stripes(profile,n,power):
            # Sample the actual borders of the stripes. If two colours
            # share a row the tesselation of the shoulder bleeds through.
            samples=curve([tuple(q)+(0.,)*(5-len(q)) for q in profile],4)
            levels={round(p[0],4) for p in samples}
            for i in range(-3,7):
                for j in (.0,2.48):
                    boundary=83.+5.46*i+j
                    if samples[0][0]<boundary<samples[-1][0]:
                        levels={x for x in levels if abs(x-boundary)>.264}
                        levels.update((boundary-.055,boundary+.055))
            rows=[]
            for z in sorted(levels):
                lo,hi=next(((a,b) for a,b in zip(samples,samples[1:]) if a[0]<=z<b[0]),samples[-2:])
                f=(z-lo[0])/(hi[0]-lo[0])
                rows.append((z,*(mix(x,y,f) for x,y in zip(lo[1:],hi[1:]))))
            def spring(v,t,k):
                v=cloth(v,t,k)
                lug=sin(pi*k)
                v.z+=lug*(.374*sin(t*3.+k*.741)+.297*cos(t+6.11*k))
                return v
            def dye(p,t,k):
                z=rows[round(k*(len(rows)-1))][0]
                main=turquoise if (z-83.)%5.46<2.48 else chalk
                return pigment(main,maroon,.067+.046*cos(4.*t+3.*k))
            m.rings(rows,chalk,n,1,power,paint=dye,warp=spring)
        def cloth(v,t,k):
            d=(.314*cos(t*8.-k*2.97)+.263*cos(t*5.+k*4.))*sin(pi*k)
            v.x+=d*sin(t)
            v.y-=d*cos(t)
            return v
        stripes([(78.432,13.627,9.34),(81.,14.034,9.561),(84.71,14.92,9.87),
            (90.,15.064,9.99),(94.,15.618,10.12),(99.,16.941,10.02),
            (103.12,17.04,9.72),(107.715,15.129,8.46),(110.1,10.43,7.23),
            (111.,6.02,5.834)],29,.868)
        # Roll-edged sailor stripe sleeves, with a hidden underarm panel.
        for s,k in BONE.items():
            self.arm(s)
            m.set("Arm"+k)
            profile=[(92.72,5.36,5.67,17.426*s,.2),(93.62,5.857,6.127,17.49*s,.17),
                (95.1,5.93,6.28,17.427*s,.094),(98.74,6.36,6.57,16.951*s,.0),
                (102.2,6.58,6.39,16.155*s,.0),(107.,5.38,5.931,14.203*s,.0),
                (109.15,3.12,3.84,12.952*s,.12),(109.7,1.,1.8,12.471*s,.11)]
            stripes(profile,21,1.)
            m.rings([(91.97,5.27,5.68,17.62*s,.18),(92.4,6.14,6.314,17.546*s,.19),
                (94.06,6.15,6.5,17.433*s,.18),(94.7,5.939,6.25,17.41*s,.15)],
                chalk,18,paint=lambda p,t,k:pigment(twine,chalk,step(.03,.42,k)))
            m.hoop((17.431*s,.18,93.97),(6.134,6.469),.192,'54afae',18,5)
        # Pinafore straps secured with two warm brass snaps.
        for s in BONE:
            points=[(s*7.79,-10.172,91.41),(s*8.661,-9.916,97.68),
                (s*9.7,-8.77,104.),(s*10.617,-6.35,109.13),
                (s*10.341,-1.76,110.642),(s*10.078,3.764,110.191),
                (s*9.213,7.412,106.655),(s*7.265,9.889,99.61),
                (s*2.214,10.378,92.44),(-s*5.433,10.671,84.118)]
            a.strap(points,1.928,salmon,res=3,n=8,thick=.23)
            self.stud(e,(7.974*s,-10.625,96.281),1.192,gold)
            for off in (-1.493,1.493):
                ps=[(x+off,y-.313,z) for x,y,z in points[:5]]
                a.tube(ps,.114,thread,4,2)
        # Broad bib and a pocket for the tangle of kite string.
        m.set(self.body_weight)
        m.rings([(74.575,14.693,9.628),(77.513,15.944,11.619),
                 (79.33,15.976,11.52),(81.486,15.94,11.449),
                 (83.617,15.073,10.984),(85.311,14.919,10.428)],salmon,29,
                 power=.777,paint=lambda p,t,k:pigment(red,salmon,.349+.57*step(.0,.571,k)))
        m.hoop((.0,.0,84.91),(15.11,10.987),.5,red,32,6)
        # A turned waist seam makes one continuous band over both legs.
        m.rings([(76.226,16.241,12.252),(77.819,16.627,12.373),
                 (80.131,16.481,12.17),(81.431,15.744,11.687)],red,27,2,power=.709,
                 paint=lambda p,t,k:pigment(red,salmon,.284+.581*step(.18,.53,k)))
        for i in (77.47,80.381):
            seam=[(16.635*signpow(sin(t*.0874),.709),-12.436*signpow(cos(t*.0874),.709),i)
                   for t in range(72)]
            a.tube(seam,.133,thread,5,loop=True,axis=Z)
        for side in (-1,1):
            a.strap([(side*10.6,-10.62,76.217),(side*10.64,-11.176,78.01),
                     (side*10.6,-10.276,81.511)],.879,salmon,thick=.291)
        rows=[]
        for j in range(8):
            u=j/7
            strip=[]
            for i in range(21):
                x=(i-10)/10
                strip.append((x*(12.4-2.171*u),-12.217+2.142*abs(x)**2.43+1.25*u,
                    80.119+14.861*u+.747*cos(.981*x)*u))
            rows.append(strip)
        a.cloth(rows,salmon,reverse=True)
        a.tube(rows[-1],.244,thread,5)
        a.box((.0,-11.311,89.57),(11.334,1.116,6.657),pigment(salmon,thread,.32),edge=.65)
        a.box((.0,-11.813,92.03),(11.861,.613,1.046),red,edge=.227)
        fan(e,(.0,-11.951,89.152),2.514,chalk,light,gold)
        # Neck, kerchief and its loose tails.
        m.set('Neck')
        m.rings([(105.,5.123,5.156),(110.,4.387,4.169),(115.,4.261,4.46,.0,.24),
                 (121.,4.81,5.211,.0,.53),(124.144,6.14,5.787)],self.skin,18,
                 paint=lambda p,t,k:pigment(self.skin,self.shade,.196+.36*k))
        m.set('Chest')
        def v_neck(v,t,k):
            v.z-=max(.0,cos(t))**3*(7.422-3.252*k)
            v.z-=max(.0,-cos(t))**2*(5.442-2.672*k)
            v.y-=.836*max(.0,cos(t))*sin(k*pi)
            v.z+=.83+.774*k
            return v
        m.rings([(108.83,13.87,10.724),(109.831,14.381,10.998),
            (111.979,11.421,10.284),(113.19,7.781,7.475),(112.875,4.039,4.012)],
            sun,34,warp=v_neck,paint=lambda p,t,k:pigment(gold,sun,.22+.729*step(.16,.68,k)))
        m.orb((-.74,-11.783,104.089),(3.022,2.094,2.494),gold,13,7)
        a.hoop((-.71,-11.7,104.221),(2.108,2.393),.453,sun,14,5,Y,Z)
        # Two fine piped hems on the kerchief.
        for k in (.063,.166):
            seam=[]
            for j in range(54):
                t=j*TAU/54
                p=V(((14.22+2.44*k)*sin(t),-(11.34+3.241*k)*cos(t),109.016+4.616*k))
                seam.append(v_neck(p,t,k))
            m.tube(seam,.146,chalk,4,axis=Z,loop=True)
        a.set('Scarf')
        for s in (-1.,1.):
            a.tube([(-.681,-11.2,103.5),(s*1.026-.744,-12.14,101.518),
                (s*2.367-.3,-12.819,99.219),(s*2.651-.223,-13.236,96.579+1.123*s),
                (s*2.955,-13.422,95.167+1.39*s)],
                [1.17,1.626,1.995,1.598,.162],sun,7,3,axis=X,ratio=.246,
                paint=lambda p,t,k:pigment(gold,sun,.4+.464*sin(k*pi)))
    def trousers(self):
        m=self.main
        for side,k in BONE.items():
            shin='Calf'+k
            thigh='Thigh'+k
            foot='Foot'+k
            toe='Toe'+k
            def leg(v):
                if v.z>63.:return blend_weight(thigh,"Pelvis",step(63.,73.,v.z))
                if v.z<16.:return blend_weight(foot,shin,step(6.,13.91,v.z))
                return blend_weight(shin,thigh,step(36.,44.7,v.z))
            x=side*7.321
            m.set(leg)
            m.rings([(16.,3.442,3.64,x,.151),(25.7,4.241,4.6,x,.21),
                      (35.46,4.127,4.672,x,-.34),(39.4,4.88,5.25,x,-.682),
                      (42.21,5.012,5.334,x,-.624),(47.99,5.762,6.364,x,-.418),
                      (57.151,6.719,7.431,x,-.073),(62.611,6.829,7.973,x,.08)],
                      self.skin,16,smooth=2,paint=lambda p,t,k:pigment(self.skin,'dc7054',
                            .23*exp(-((p.z-41)/2.6)**2)+.362*step(47,57,p.z)))
            def durham(p,t,k):
                c=sin(6.*t+2.73*k)*.27*sin(pi*k)
                return p+V((sin(t)*c,-cos(t)*c,.0))
            m.rings([(48.733,6.924,7.221,x,-.261),(51.34,8.22,9.37,x,-.131),
                (55.174,8.81,9.964,x,-.021),(63.,9.154,11.151,x,.184),
                (69.421,9.146,11.844,x,.129),(74.936,9.207,12.196,side*7.173,.082),
                (78.872,8.085,11.336,side*6.433,.063)],salmon,19,smooth=2,power=.881,warp=durham,
                paint=lambda p,t,k:pigment(salmon,red,.131-.13*sin(6.*t+.378)+.25*step(.317,.0,k)))
            m.set(thigh)
            m.rings([(48.721,7.817,8.89,x,-.262),(49.27,8.534,9.45,x,-.264),
                (52.,8.627,9.757,x,-.09),(52.668,8.512,9.434,x,-.071)],thread,19,power=.842)
            m.hoop((x,-.142,52.23),(8.618,9.738),.137,chalk,19,5)
            m.set(leg)
            m.tube([(x+8.471*side,.0,52.),(x+9.12*side,.32,62.),
                    (x+9.144*side,.25,67.),(x+8.44*side,.231,75.)],.18,red,5,3)
            a=self.folds.set(leg)
            a.strap([(x,11.922,76.144),(x,11.922,71.671),(x,11.573,68.35)],[4.,3.69,2.391],
                    pigment(salmon,red,.19),axis=X,res=2)
            a.line((x-3.581,12.313,75.751),(x+3.581,12.313,75.751),.28,thread,5)
            # Ochre rubber boots. The top crumples where the shin meets
            # the ankle, so a flexed heel cannot lift the entire shaft.
            def last(v,t,k):
                v.z+=.994*step(-10.,-15.,v.y)
                v.x=x+(v.x-x)*(1.+.107*cos(t))
                return v
            def shoe(v):
                if v.z>=8.:return blend_weight(foot,shin,step(7.,13.4,v.z))
                return blend_weight(foot,toe,step(-5.,-12.,v.y))
            m.set(shoe)
            m.rings([(.093,5.043,10.29,x,-4.242),(.513,5.681,10.83,x,-4.242),
                (1.81,5.685,10.864,x,-4.243),(2.48,5.63,10.836,x,-4.24),
                (2.917,5.43,10.797,x,-4.23)],deep,19,power=.784,warp=last,
                paint=lambda p,t,k:pigment(deep,chalk,.88*step(.683,.72,k)))
            m.rings([(2.676,5.47,10.63,x,-4.217),(3.644,5.588,10.781,x,-4.23),
                (5.79,5.487,10.43,x,-4.041),(7.198,5.167,9.01,x,-3.09),
                (8.317,4.86,6.7,x,-1.484),(10.367,4.725,5.48,x,-.216),
                (14.363,4.734,5.132,x,.084),(20.31,5.316,5.91,x,.272),
                (24.316,5.547,6.214,x,.341)],sun,19,smooth=2,power=.883,warp=last,
                paint=lambda p,t,k:pigment(gold,sun,.13+.714*step(.11,.48,k)+.113*cos(t*3.)))
            m.set(shin)
            m.hoop((x,.334,23.934),(5.529,6.066),.641,deep,17,6)
            m.hoop((x,.317,22.123),(5.551,6.044),.233,red,18,5)
            m.rings([(22.73,4.667,5.279,x,.3),(25.287,4.706,5.13,x,.374),
                     (26.521,4.584,5.016,x,.44)],chalk,16)
            m.hoop((x,.38,25.84),(4.657,5.11),.19,salmon,15,5)
            m.line((x,5.923,19.817),(x,6.416,26.3),(.918),wood,8,ratio=.327)
            m.orb((x,6.378,26.318),(1.217,.724,.589),wood,8,5)
            self.stud(self.metal.set(shin),(x,-5.357,19.518),1.504,red)
    def accessory(self):
        # A small creel for collecting shingle, wicker over two strips
        # of steam-bent ash. The back is the view when she runs ahead.
        m=self.folds.set("Chest")
        for d in (-1.,1.):
            m.tube([(d*7.12,8.21,104.11),(d*5.41,11.06,100.622),(d*5.213,12.86,96.3)],
                   .694,wood,8,3)
            m.line((d*6.872,9.817,84.),(d*6.133,12.151,85.87),.54,wood)
        m.set(self.body_weight)
        m.rings([(77.42,7.63,3.61,.0,13.19),(78.16,8.212,4.023,.0,13.121),
            (94.97,10.473,5.237,.0,13.454),(96.34,10.624,5.479,.0,13.423)],twine,20)
        for i in range(12):
            k=i/11.
            c=gold if i%3==1 else 'e09849' if i%2==0 else 'efb45a'
            m.hoop((.0,13.13+.227*k,78.093+16.44*k),(7.947+2.721*k,3.943+1.412*k),
                   .844,c,23,5,warp=lambda v,t:v+Z*.111*sin(6.*t))
        for a in range(15):
            t=TAU*a/15
            m.line((8.165*sin(t),13.19-3.979*cos(t),77.816),
                   (10.644*sin(t),13.44-5.417*cos(t),95.667),.316,ochre,6)
        m.hoop((.0,13.431,96.),(10.604,5.546),1.02,wood,24,7)
        m.line((.0,13.41,96.03),(.0,13.41,96.11),4.568,wood,17,ratio=2.1,axis=Y)
        for i in range(3):
            spot=V(((i-1)*5.53,14.37+sin(i*2),96.54+1.271*sin(i*3.+1.422)))
            m.orb(spot,(2.989,2.743,3.933),[chalk,pool,salmon][i],12,8,
                  (.0,(i-1)*.49,.057*i))
            m.hoop(spot+Z*1.767,(2.687,2.484),.174,shell,14,6)
        a=self.metal.set(self.body_weight)
        m.set(self.body_weight)
        for j in range(2):
            m.tube([(-9.613,14.814,91.),(-6.782,17.961,89.713-j*.718),
                    (.0,19.629,86.72-j*1.27),(6.782,17.961,89.713-j*.718),
                    (9.613,14.914,90.927)],.262,deep if j==0 else chalk,6,3)
        # An enamel bobber, painted with a tiny sea bream.
        a.orb((.0,19.397,86.),(3.811,1.33,3.731),turquoise,16,8)
        a.hoop((.0,19.41,86.17),3.421,.336,sun,18,5,X,Z)
        a.orb((.28,20.71,86.02),(2.19,.263,1.302),salmon,12,6)
        a.orb((-1.68,20.733,86.17),(.792,.357,1.294),thread,9,5,(.0,.21,.0))
        a.orb((1.471,20.96,86.27),.371,light,8,5)
        a.orb((1.514,21.12,86.29),.201,ink,6,5)

if __name__=='__main__':
    Zhu().build()
