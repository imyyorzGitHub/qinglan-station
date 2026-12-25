"""Costumes and silhouettes for the port and the orchard.
Run with blender -b -t 3 -P art/neighbours.py [-- actor names].
The actors have a common reference skeleton, so the same walking and hand
IK can address their feet, eyes and wrists regardless of silhouette.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from children import *

# hair, shade, highlight, skin, pant, blouse, trim, leather, build XY, head XYZ
PEOPLE={
  'Lin':('d4ccc5','72675f','fffcea','f8be91','437268','a15864','ffe3a6','76443d',1.18,1.32,1.03,1.01,.966),
  'Tao':('593322','3b2524','a2694a','e99a67','d9962e','f9ecca','1b456a','37424e',1.29,1.43,1.09,1.,.981),
  'Lan':('44282b','281823','865548','fbc194','223858','2f4564','dc3c37','573631',1.03,1.12,.916,.921,.98),
  'Su':('9f4d2b','64302c','df8948','fabe8d','c35146','fff3d0','fdc95a','9f4e28',1.,1.02,.994,.98,1.),
  'Pu':('683723','421f1a','aa6029','eda979','5a483d','3d8d94','e95531','7b422c',1.,1.,1.109,1.08,1.072),
  'Gu':('202c33','171925','3d5960','f4bc8a','364856','a8be7b','30615b','5e3a2e',.975,.99,.925,.91,.997)}
gold='f7c15d'
milk='fff5de'
sea='1b5266'
rope='fbc970'
steel='495562'
leather='8c502f'
warm='e69e57'
red='d53223'
sky='a1ced3'
russet='7c3c2a'
def xpin(m,p,r,c):
    for h in range(6):
        t=h*TAU/6
        m.orb(V(p)+r*.51*V((sin(t),0,cos(t))),(r*.32,r*.19,r*.52),c,7,4,(0,t,0))
    m.orb(V(p)-Y*.17*r,r*.36,'ffaf2c',8,5)
def two_colors(tone,t,amount=.18):
    return pigment(tone,'49233b',amount*(.43+.5*cos(t*8.)))

class Neighbour(Figure):
    def __init__(self,name):
        super().__init__(name,1)
        (self.hair,self.hair_dark,self.hair_lit,self.skin,self.clothes,self.linen,
         self.trim,self.shoe,self.width,self.depth,self.hx,self.hy,self.hz)=PEOPLE[name]
        self.articulated=True
        self.puffed=name not in ("Lan","Tao","Gu")
        self.cuff_end=69. if name in ("Lan","Gu") else 89.6 if name=="Tao" else 104.
        self.lashes=0 if name in ('Tao','Pu','Gu') else 3
        self.freckles=name in ['Pu','Su']
        self.hat=name in ['Tao','Lan','Pu']
        self.eye={'Lin':'794b39','Tao':'583228','Lan':'694744','Pu':'763928','Su':'609280','Gu':'47566a'}[name]
        self.dress=name in ['Lin','Su']
        self.cheek='e67753' if name=='Tao' else 'f8896c'
    def arm_point(self,x,y,z):
        # Translate the whole palm to its new wrist after the torso is
        # widened. Tapering the palm itself dislocates the fingertips
        # from the pads used by the tool solvers.
        sx=1.+.98*(self.width-1.)
        sy=1.+.98*(self.depth-1.)
        cx=copysign(19.2,x)
        hand=1.+.263*(sx-1.)
        blend=step(66.7,79.,z)
        return (mix(cx*sx+(x-cx)*hand,x*sx,blend),
                mix(-2.3*sy+(y+2.3)*hand,y*sy,blend),z)
    def build(self):
        begin()
        bones=[]
        for key,parent,point in skeleton(True):
            # Xiaoman's extra hair joints belong to her own hairstyle.
            if key.startswith(('Curl','Temple')):continue
            if key.startswith(('Arm','Fore','Hand','Index','Middle','Ring','Little','Thumb')):
                point=self.arm_point(*point)
            bones.append((key,parent,point))
        if self.dress:
            # The skirts and apron follow the thigh angles. A separate
            # pair of pleats lets the cloth flatten across the lap once
            # the wearer sits without flattening either leg underneath.
            bones += [('PleatL','Pelvis',(7.1,0,72)), ('PleatR','Pelvis',(-7.1,0,72))]
        arm=rig(self.name,bones)
        self.lod=0
        self.portrait()
        self.lod=1
        self.coiffure()
        self.hats()
        self.coat()
        self.lower()
        self.shadow()
        objects=[]
        for m in self.meshes:
            for j,(p,w) in enumerate(zip(m.v,m.w)):
                x,y,z=(q*100 for q in p)
                if w in ['Head','Bob','Locks','Hat','Bows','Mouth','Lip','Blink','Look','Happy','Brow']:
                    if w in ['Blink','Look','Happy']:
                        fy={'Lin':.61,'Tao':.644,'Lan':.81,'Pu':1.09,'Su':.956,'Gu':.7}[self.name]
                        z=mix(134.9,z,fy)
                        y-=.13
                    if w=='Brow' and self.name in ['Lin','Tao','Gu']:
                        z=(z-140)*(1.8 if self.name=='Tao' else 1.)+139.5
                        y-=.12
                    x*=self.hx
                    y=y*self.hy-.89
                    z=(z-120.)*self.hz+118.5
                    if self.name=='Tao' and z<136.:
                        x*=1.+.088*step(138.,126.,z)
                    if self.name in ('Su','Gu','Lan'): z-=3.45
                    if self.name=='Lin':
                        y-=1.79
                        z-=.97
                else:
                    k=.98*step(50,70,z)*(1.-step(109,116,z))
                    if self.name in ('Gu','Tao','Lan') and m is self.main and w in ['ArmL','ArmR'] and z>91.:
                        root=(16.-(z-101.)*.146)*(1 if x>0 else -1)
                        x=mix(root,x,.91 if self.name=='Tao' else .815)
                        y*=.88 if self.name=='Tao' else .83
                    bones_here=w.keys() if isinstance(w,dict) else (w,)
                    if z<79. and any(isinstance(b,str) and b.startswith(('Fore','Hand','Index','Middle','Ring','Little','Thumb')) for b in bones_here):
                        x,y,z=self.arm_point(x,y,z)
                    else:
                        x*=1.+(self.width-1)*k
                        y*=1.+(self.depth-1)*k
                m.v[j]=(x*.01,y*.01,z*.01)
            objects.append(m.object(arm))
        from portrait_light import shade as paint_light
        paint_light(objects)
        self.projection(objects)
        print(self.name,sum(sum(len(f)-2 for f in m.f) for m in self.meshes),'triangles')
        finish('actors/'+self.name.lower())
    def specs(self,heavy):
        m=self.metal.set('Head')
        c=sea if heavy else '9f5935'
        r=4.36 if heavy else 4.02
        z=134.3 if heavy else 132.85
        for s in [-1,1]:
            axis=V((.987,.16*s,0.))
            m.hoop((s*5.71,-15.78,z),r,.38 if heavy else .219,c,21,6,axis,Z)
            m.tube([(9.82*s,-15.01,z+.87),(12.72*s,-12.3,z+1.5),(14.52*s,-6.23,z+1.83),(15.4*s,-.8,134.11)],.277,c,6,2)
            m.orb((s*9.72,-15.24,z+1.1),.395,gold,7,4)
            m.tube([(s*7.2,-15.8,z+3.69),(s*8.07,-15.53,z+3.06),(s*8.93,-15.37,z+2.33)],[.011,.207,.027],milk,5,2)
        m.tube([(-1.77,-16.3,z),(0,-16.73,z+.76),(1.77,-16.3,z)],.259,c,6,3)
    def coiffure(self):
        name=self.name
        m=self.hairmesh.set('Head')
        a=self.strands.set('Head')
        h=self.hair
        dark=self.hair_dark
        light=self.hair_lit
        def flow(p,t,k):
            shine=.43*exp(-((k-.333+.07*sin(3*t))/.093)**2)+.13*(1.+cos(t))
            return pigment(pigment(h,light,shine),dark,.51*step(.4,.99,k))
        def curl(points,widths,axis=X,ratio=.66,detail=2):
            m.tube(points,widths,h,7,detail,axis=axis,ratio=ratio,paint=flow)
        m.rings([(131.5,5,4,0,10.2),(135.8,14.95,11.32,0,4.81),(143.3,16.4,15.27,0,1.85),
            (149.8,16.41,16,0,.83),(154.1,12.6,13.89,0,1.92),(156.5,8.,9.,0,2.61),(157.64,.73,1.32,0,2.05)],
            h,20,paint=lambda p,t,k:pigment(dark,light,.61*k+.14*cos(9*t)))
        if name not in ('Lan','Su'):
            m.orb((.0,7.46,137.5),(15.47,11.9,14.),h,17,8,grad=lambda p,t,u:pigment(dark,h,.55+.44*sin(u)))
        if name in ['Gu','Lin']: self.specs(name=='Gu')
        if name=='Lin':
            m.orb((0,16.77,149.2),(12.2,10.,11.61),h,17,9,grad=lambda p,t,u:pigment(dark,light,.57+.106*cos(8*t)+.184*sin(u)))
            m.hoop((0,13.4,144.7),9.68,1.21,self.trim,17,5,X,Z)
            a.line((-10.76,16.84,142.33),(13.34,16.84,157.43),.61,russet,6)
            a.orb((13.71,16.84,157.96),1.76,'3b9286',10,5)
            # Widow's peak and the swept-back curls at her temples.
            for s in [-1,1]:
                curl([(0,-11.2,144.36),(s*3.9,-12.2,146.6),(10.5*s,-9.36,146.19),
                      (s*14.12,-4.69,144.83),(s*14.71,2.2,144.91),(s*10.12,8.,146.82)],
                     [1.44,4.27,5.46,4.51,3.86,.31],Z,.79)
                curl([(13.71*s,-4.1,143.14),(14.76*s,-4.83,139.12),(13.47*s,-6.07,135.61),
                      (14.36*s,-5.86,132.77),(14.79*s,-4.11,133.14)],[2.87,2.6,1.85,.79,.048],Y,.63)
                for i in range(3):
                    a.tube([(.7*s,-14.46,144.77+i*1.44),(s*4.8,-15.97,145.53+i*1.96),
                        (s*11,-13.22,145.33+i*1.76),(s*15,-9.24,145.+i*1.47)],
                        [.025,.19,.23,.023],light,4,2)
                for j in range(2):
                    a.tube([(8.79*s,-11.87,132.84+j*1.6),(10.57*s,-10.73,132.5+j*2.23),
                        (11.63*s,-9.42,131.84+j*3.24)],[.13,.094,.015],'b56751',4)
                a.orb((14.78*s,-1.82,128.81),.97,gold,7,5)
        if name=='Tao':
            # Salt and pepper whiskers, round nose, creases and sideburns.
            m.rings([(116.2,1.,1.,0,-4.),(117.1,6.44,5.,0,-4.6),(120.46,11.56,9.57,0,-2.86),
               (123.25,13.21,12.16,0,-1.45),(124.54,13.42,11.92,0,-.92),(126.11,12.12,11.57,0,.12)],
                h,22,paint=lambda p,t,k:pigment(dark,h,.49+.43*k+.066*cos(t*12.)))
            self.face.orb((0,-14.23,130.47),(2.89,2.36,2.27),'dd784e',14,8,grad=lambda p,t,k:pigment('c6583c','faab6b',.5+.48*sin(k)))
            for s in [-1,1]:
                curl([(13*s,-4.73,142.),(14.34*s,-4.01,136.),(13.26*s,-5.,130.11),
                       (12.12*s,-6.43,125.51),(10.13*s,-7.73,122.45)],[3.62,2.78,2.13,2.68,3.66],Y,.68)
                curl([(.09*s,-14.21,128.24),(2.61*s,-14.91,128.41),(5.74*s,-14.01,127.39),
                      (8.91*s,-13.,126.88),(11.12*s,-11.1,128.61)],[1.25,1.72,1.77,1.24,.14],Z,.89)
                curl([(2.53*s,-14.,140.3),(4.74*s,-13.79,140.96),(8.12*s,-12.29,140.45),(10.31*s,-10.26,139.79)],
                     [.26,.95,1.08,.15],Z,.51)
                for i in range(4):
                    a.tube([((5.16+i)*s,-11.83+i*.38,123.61),((5.37+i)*s,-11.78+i*.43,121.88),((4.3+i)*s,-10.87+i*.49,120.)],
                        [.059,.25,.026],'ac8473',4)
        if name in ['Lan','Su']:
            m.set('Bob')
            pony=name=='Su'
            m.rings([(119.9,8.,5.,0,11.1),(124.,14.,10.,0,8.06),(132.,16.83,12.08,0,6.4),
                    (138.13,15.75,13.,0,4.84),(144.88,16.2,12.,0,4.41)],h,18,
                    paint=lambda p,t,k:pigment(dark,h,.57+.12*cos(t*8.)+.19*k))
            for j in range(10 if not pony else 6):
                side=(j/(9. if not pony else 5.)-.5)
                a0=side*(3.68 if not pony else 2.2)
                radial=V((sin(a0),cos(a0),0))
                axis=V((cos(a0),-sin(a0),0))
                length=32.+3.*cos(j*3.1)+11.*(1.-abs(side*2))
                def p(z,dist,sway):
                    return radial*dist+axis*sway+V((0.,6.8,z))
                if pony:
                    start=V((-4,18,142))
                    curl([start,start+V((side*13,5,2.1)),start+V((side*19+4,8,-6)),
                         start+V((side*21+7,7,-16)),start+V((side*19+4,10.,-26)),start+V((side*12+3,16.,-27+side*8.))],
                         [2.4,4.46,4.48,3.38,2.31,.027],X,.87)
                else:
                    curl([p(144,10.6,.46),p(136,11.64,1.46),p(125.,12.41,-.4),p(114.,14.21,.53),
                      p(139-length*.79,16.8,.6),p(138.-length,15.77,2.),p(136.-length,12.99,3.13)],
                      [2.6,4.68,4.07,4.31,3.64,2.73,.056],axis,.73)
            if pony:
                self.folds.set('Bob').orb((-4,18.03,142.79),(6.96,4.6,6.071),self.trim,12,6)
                for j in range(2):
                    self.folds.tube([(-4.,19.8,143.),(-11.-3.*j,21.,142.),(-12.-j*6,18.71,136.),(-15.-j*6,20.,130.+j)],
                                    [1.72,2.26,2.,2.69],self.trim,5,2,ratio=.14)
        if name in ['Lan','Su','Pu','Gu']:
            m.set('Locks')
            r=-1 if name in ['Pu','Lan'] else 1
            for s in [-1,1]:
                curl([(s*9.,-10,147.1),(s*13.7,-7.41,143.),(s*14.47,-5.92,137.93),
                    (s*13.14,-6.43,133.31),(s*14.36,-5.41,131.5 if name=='Gu' else 127.43)],[2.57,3.85,2.43,1.43,.018],X,.88)
                if name in ['Lan','Su','Pu']:
                    curl([(14.38*s,2.,134.),(15.31*s,4.,128.63),(16.6*s,2.5,124.32),(18.41*s,2.5,123.75)],
                        [1.23,2.59,1.92,.069],Y,.74)
            def fringe(points,width):
                curl([(x*r,y,z) for x,y,z in points],width,X,.69)
            fringe([(5.,-10.88,152.),(2.,-14.73,148.1),(-5.1,-14.23,145.21),(-10.47,-12.32,143.11),(-12.73,-10.37,139.01)],
                   [2.83,4.62,4.33,2.82,.039])
            fringe([(2.,-13.64,149.36),(1.,-15.13,145.22),(-3.31,-14.86,141.22),(-6.,-13.82,139.27)],[1.14,2.89,2.16,.024])
            fringe([(3.18,-11.43,151.24),(7.4,-13.96,146.7),(10.98,-12.8,143.1),(11.67,-10.94,138.53)],[1.,3.6,2.93,.044])
            if name=='Pu':
                for j in range(4):
                    a0=j*4.8-9
                    fringe([(a0,-12.36,147.),(a0-1.52,-15.43+abs(a0)*.18,144.),(a0+.77,-15.74+abs(a0)*.21,141.54),
                           (a0-.41,-14.28+abs(a0)*.23,137.91+sin(j*2.69)*1.2)],[1.41,2.76,2.04,.04])
            if name=='Su':
                for k,(x,y,z,r) in enumerate([(13,-11.8,146.9,3.21),(15,-10.,143.52,2.47),(11.57,-12.,150.24,2.02)]):
                    xpin(self.folds.set('Locks'),(x,y,z),r,milk if k!=1 else 'ff9e76')
            if name=='Gu':
                m.set('Head')
                for j in range(5):
                    pts=[(-7+j*1.3,1.,148.),(-10+j*3.1,-4.,155.),(-12+j*3.05,-7.,159.+j),(-12+j*4.,-5.,157.+j)]
                    curl(pts,[2.81,3.41,2.82,.021],X,.81)

    def hats(self):
        m=self.weave.set('Hat')
        met=self.metal.set('Hat')
        if self.name in ('Tao','Lan'):
            navy='213352' if self.name=='Lan' else '28597e'
            c=milk if self.name=='Lan' else '5b91a6'
            # Curved visor, embroidered cord, anchor and crossed lanyards.
            m.rings([(144.33,16.74,16.65),(145.,17.45,17.69),(150.7,17.55,17.8),(151.9,16.87,16.8)],navy,24)
            m.rings([(149.4,17.,17.,0,.8),(151.24,19.85,20.,0,-1.),(155.65,20.46,21.8,0,-1.3),(157.2,19.05,19.41),
                    (158.6,14.,14.),(159.4,7.,7.),(159.67,1.,1.)],c,23,
                    warp=lambda p,t,k:V((p.x,p.y,p.z-.138*p.y+.19*cos(t*7.))))
            m.orb((0,-14.61,145.19),(14.74,11.33,.94),navy,22,5,rot=(.109,0,0))
            for s in [-1,1]:
                self.stud(met,(s*13.73,-11.84,147.43),1.03,gold)
            met.tube([(-14.1,-11.83,147.39),(-10.,-15.64,146.61),(0,-18.56,146.),(10.,-15.64,146.61),(14.1,-11.83,147.39)],.43,gold,6,3)
            met.orb((0,-22.89,155.61),(3.38,.63,3.73),navy,14,7)
            met.hoop((0,-23.57,157.24),.72,.23,gold,11,5,X,Z)
            met.line((0,-23.56,156.74),(0,-23.55,153.86),.28,gold,6)
            met.line((-1.61,-23.56,155.98),(1.61,-23.56,155.98),.25,gold,6)
            met.tube([(-2.48,-23.53,155.55),(-1.93,-23.59,154.33),(0,-23.59,153.72),(1.93,-23.59,154.33),(2.48,-23.53,155.55)],
                 [.11,.36,.34,.36,.11],gold,6,2)
        if self.name=='Pu':
            m.rings([(143.84,16.81,16.86),(147.47,17.66,18.44),(149.2,19.32,19.16),
                (153.19,20.,19.69),(156.,18.56,17.13),(159.37,11.54,12.01),(160.74,5.53,6.49),(160.94,1.,1.)],
                self.trim,24,smooth=2,paint=lambda p,t,k:pigment(red,'ff9955',.127*cos(t*8)+.61*k),
                warp=lambda p,t,k:V((p.x+3.4*k,p.y+2.4*k,p.z-.13*p.x)))
            m.orb((-.73,-15.1,144.85),(13.01,10.7,1.16),russet,20,6,rot=(.114,.11,0))
            m.orb((3.3,1.75,161.14),(2.36,2.,1.71),russet,9,5)
            met.orb((-9.81,-17.34,152.6),(3.1,.76,3.13),milk,12,6,rot=(0,0,-.39))
            met.orb((-10.06,-17.88,152.71),(2.06,.83,2.04),gold,10,5,rot=(0,0,-.39))
    def coat(self):
        m=self.main
        n=self.name
        c=self.linen
        h=self.hair
        met=self.metal.set('Chest')
        d=self.folds
        m.set('Neck')
        m.rings([(107,5.26,5.),(114,4.78,4.56),(121,4.97,4.99),(124,5.18,5.57)],
            self.skin,12,paint=lambda p,t,k:pigment(self.skin,self.shade,.1+.42*k))
        for s in [-1,1]:
            self.arm(s)
            if n in ('Tao','Lan','Gu'):
                # Rolled cuffs for Tao, uniform cuffs and epaulettes for Lan.
                m.set('Arm'+('R' if s<0 else 'L'))
                m.rings([(86.3,4.63,4.98,18.2*s,.76),(88.46,5.16,5.36,17.91*s,.63),(94.54,5.71,5.82,17.61*s,.3),
                       (100.11,7.12,7.33,16.03*s,.0),(104.,7.03,6.94,15.6*s,.0),(108.,5.38,5.38,14.4*s,.0),(109.35,3.81,3.71,s*13.8,0.),(109.9,1.43,1.43,13.2*s,.0)],
                       c,16,smooth=2)
                m.rings([(86.,5.22,5.74,s*18.3,.7),(87.,5.66,5.91,s*18.2,.7),(90.88,5.63,5.87,18.*s,.4),(91.57,5.01,5.38,17.8*s,.3)],self.trim if n=='Tao' else c,12)
                if n=='Tao':
                    m.hoop((s*17.28,.1,94.21),(5.87,6.04),.811,self.trim,14,5)
                    m.hoop((s*16.58,.1,98.8),(6.86,7.211),.86,self.trim,14,5)
                if n in ['Lan','Gu']:
                    m.set(lambda p:blend_weight('Fore'+('R' if s<0 else 'L'),'Arm'+('R' if s<0 else 'L'),step(81.,89.,p.z)))
                    # A few extra rows carry the bend through the sleeve.
                    m.rings([(66.,3.51,4.,s*19.2,-2.31),(68,4.11,4.26,s*19.,-1.84),
                        (74.3,4.62,4.83,s*18.98,-.66),(79.,4.87,5.18,s*18.85,.31),
                        (82.03,4.84,5.33,s*18.53,.61),(83.31,5.18,5.87,s*18.41,.71),
                        (84.94,5.27,5.93,s*18.32,.85),(86.7,5.11,5.46,s*18.26,.67),
                        (89.,4.72,5.07,s*18.,.57)],c,17,
                        paint=lambda p,t,k:pigment(c,self.clothes,.17+.27*exp(-((p.z-82.15)/.96)**2)))
                    for i in range(2):
                        m.hoop((s*19.15,-1.68+i*.58,69.12+i*2.5),(4.23+i*.18,4.57+.19*i),.694,gold if n=='Lan' else self.trim,12,5)
                    if n=='Lan':
                        m.set('Arm'+('R' if s<0 else 'L')).box((s*14.56,-.83,109.54),(7.81,5.26,1.35),gold,rot=(0,s*.164,0),edge=.41)
        m.set(self.body_weight)
        torso=[(74.,13.77,9.4),(78.,14.12,9.38),(80.8,13.54,9.),(86.9,13.12,9.),(90.41,13.27,8.96),(94.32,13.77,9.34),
            (98.46,15.05,9.73),(102.37,15.51,9.06),(105.41,15.42,8.01),(108.76,12.62,6.24),(111.,6.,5.67)]
        m.rings(torso,c,17,smooth=2,power=.92,paint=lambda p,t,k:two_colors(c,t))
        if n=='Tao':
            for z,x,y in [(93.,13.8,9.44),(97.22,15.21,9.86),(101.46,15.79,9.54),(105.51,15.71,8.24)]:
                m.rings([(z-1.,x,y),(z+1.,x+.13,y-.44 if z>101 else y+.13)],self.trim,20,power=.91)
        if n in ['Lin','Tao','Pu','Su']:
            bib=self.clothes if n=='Tao' else ('e9e4c1' if n=='Lin' else ('ffbe57' if n=='Pu' else self.clothes))
            if n in ['Tao','Lin','Su']:
                for s in [-1,1]:
                    d.set('Chest').strap([(s*6.7,-9.86,96.91),(s*7.8,-9.32,101.27),(s*10.21,-6.61,107.),
                        (s*10.,-3.4,109.2),(s*9.26,1.46,110.6),(s*8.,6.49,107.61),(s*6.23,9.29,101.22),(s*4.96,10.22,91.14),(s*3.74,9.43,86.32),(s*2.73,9.65,79.97)],
                        2.26,bib,res=2,thick=.53)
                    self.stud(met,(s*6.9,-9.92,98.6),1.,gold)
                d.set(self.body_weight).cloth([
                     [(-12.81,-5.96,79.2),(-7.,-8.31,79.2),(0,-9.82,79.2),(7.,-8.31,79.2),(12.81,-5.96,79.2)],
                     [(-9.67,-7.43,91.),(-6.28,-9.34,91.),(0,-10.48,91.),(6.28,-9.34,91.),(9.67,-7.43,91.)],
                     [(-8.7,-8.83,99.71),(-6.4,-9.43,99.71),(0,-10.6,99.71),(6.4,-9.43,99.71),(8.7,-8.83,99.71)]],bib,reverse=True)
                d.tube([(-8.5,-8.96,98.52),(-4.,-10.27,98.42),(0,-10.71,98.32),(4.,-10.27,98.42),(8.5,-8.96,98.52)],.241,
                    self.trim if n=='Tao' else milk,6,2)
                if n=='Lin':
                    xpin(met,(2.,-10.95,93.71),2.06,self.clothes)
                if n=='Tao':
                    d.box((.0,-10.61,90.27),(11.,.51,8.41),'b87431',edge=.25)
                    d.box((.0,-10.81,93.97),(11.,.43,.67),'fbd164')
            if n=='Pu':
                m.set('Chest').rings([(104.,8.,8.9),(106.,9.4,9.33),(110.,8.33,8.16),(112.,7.93,8.11),(114.,5.21,6.5)],bib,17)
                d.set('Scarf').tube([(1.,-8.51,109.),(.0,-10.17,104.68),(1.91,-10.31,98.32),(5.67,-9.71,93.02)],
                           [2.86,2.12,3.74,2.17],bib,7,2,ratio=.29)
                d.set(self.body_weight).strap([(11.,.11,109.71),(10.,-6.54,107.6),(5.,-9.59,99.8),(-1.31,-9.91,93.13),
                    (-9.57,-7.84,84.62),(-14.,-4.44,78.4)],1.89,leather,res=2,thick=.41)
                d.set('Pouch').box((-16.,.81,72.),(9.51,17.,15.4),russet,edge=1.3)
                d.box((-18.56,.11,76.),(5.51,17.6,7.4),leather,edge=.83)
                d.box((-19.64,.0,71.57),(3.74,3.91,4.3),gold,edge=.3)
                m.set('Chest').rings([(89.,13.89,9.53),(91.,14.,9.58)],milk,16)
        if n in ['Gu','Lan','Lin','Su']:
            d.set('Chest')
            lapel=milk if n!='Gu' else self.trim
            for s in [-1,1]:
                d.cloth([[(s*1.,-9.51,102.),(s*4.96,-9.79,99.84),(s*11.6,-5.54,105.74)],
                  [(s*.41,-8.33,106.),(s*7.31,-7.76,106.49),(s*10.34,-5.38,109.16)],
                  [(s*1.04,-5.97,110.),(s*6.28,-4.98,111.17),(s*7.11,.0,110.8)]],lapel,reverse=True)
            if n in ['Lan','Gu']:
                if n=='Gu':
                    m.set(self.body_weight).rings([(78.1,14.6,9.91),(84.,14.24,9.83),(97.71,15.9,10.41),(102.,15.84,9.74)],
                           self.trim,19)
                    d.box((0,-10.61,103.14),(10.43,2.81,4.2),russet,edge=.88)
                    d.box((0,-11.27,103.14),(3.33,3.43,3.5),warm,edge=.71)
                for i in range(4):
                    for s in ([-1,1] if n=='Lan' else [0]):
                        self.stud(met.set(self.body_weight),(s*4.46,-9.78 if s else -10.56,82.+4.73*i),.91,gold)
                if n=='Lan':
                    m.set('Chest').rings([(106.,5.3,7.66),(108.41,7.11,8.82),(112.54,7.22,6.77),(114.21,5.49,6.03)],red,14)
                    m.orb((1.,-8.66,107.),(3.1,2.31,2.32),self.trim,9,6)
                    d.set('Scarf').tube([(1.,-9.51,107.),(2.61,-10.33,103.12),(-.21,-10.41,98.7),(-1.55,-10.71,95.)],
                                [1.27,2.29,2.49,1.23],self.trim,7,2,ratio=.31)
        m.set(self.body_weight).rings([(76.94,15.61,11.29),(78.96,15.92,11.33),(81.14,15.47,10.85),(82.13,14.82,10.31)],
               self.trim if self.dress else self.shoe,17)
        if not self.dress:
            met.set('Pelvis').box((0,-11.59,79.63),(5.83,.89,4.1),gold,edge=.33)
            met.box((0,-12.,79.63),(2.81,.31,1.74),leather)

    def lower(self):
        n=self.name
        m=self.main
        c=self.clothes
        m.set('Pelvis')
        m.rings([(65.,12.7,8.4),(69.7,15.31,10.24),(73.71,15.74,10.51),(78.,14.44,9.93)],c,18,power=.87)
        for i,s in [(-1,'R'),(1,'L')]:
            a,b,f='Thigh'+s,'Calf'+s,'Foot'+s
            def leg(p):
                if p.z>63:return blend_weight(a,'Pelvis',step(64.,73.,p.z))
                if p.z<17:return blend_weight(f,b,step(5.,12.,p.z))
                return blend_weight(b,a,step(36.,44.5,p.z))
            m.set(leg)
            if self.dress or n=='Pu':
                # Keep the covered portion of each leg under the moving hem.
                calf=[(8.,3.18,3.31,i*7.3),(19.,3.56,4.03,i*7.3),(28.,4.11,4.81,i*7.3,.44)]
                if n!='Lin': calf.extend([(40.,4.21,4.87,i*7.2,-.81),(44.,4.76,5.01,i*7.2,-.4)])
                if n=='Pu': calf.extend([(53.,5.63,6.,i*7.2),(67.,6.85,7.37,i*7.1)])
                elif n=='Lin': calf.append((34.,4.,4.13,i*7.22))
                else: calf.append((47.,4.11,4.63,i*7.1))
                m.rings(calf,self.skin if n!='Lin' else '475652',11)
                if n=='Pu':
                    m.rings([(46.,6.43,7.31,i*7.2),(48.,7.23,7.68,7.25*i),(55.,7.92,8.34,i*7.2),
                        (66.,8.14,9.66,i*7.19),(72.,7.97,9.61,i*7.13),(76.,7.6,8.33,i*7.08)],c,13)
                    m.rings([(45.63,6.85,7.44,i*7.2),(47.,7.34,7.73,i*7.22),(50.,7.61,8.12,i*7.24)],'926f50',13)
                    m.rings([(12.,4.,4.2,i*7.3),(21.,4.17,4.47,i*7.31),(24.,4.4,4.78,i*7.3)],milk,12)
                    for j in range(2):m.hoop((i*7.3,.1,23.-1.5*j),(4.36,4.78),.51,self.linen,14,5)
            else:
                m.rings([(10.,4.91,5.03,i*7.3),(16.,5.9,6.23,i*7.3),(24.33,5.59,6.49,i*7.31,.2),
                         (36.8,5.77,6.46,i*7.24,-.66),(40.5,6.02,6.82,i*7.19,-.73),(44.48,6.34,7.11,i*7.2,-.57),
                         (55.43,7.18,7.71,i*7.13,.13),(66.,7.94,9.78,i*7.2),(72.,7.98,9.77,i*7.2),(76.,7.59,9.,i*7.11)],
                          c,13,power=.86,paint=lambda p,t,k:two_colors(c,t,.25))
                m.set(b)
                m.rings([(12.,5.36,5.61,i*7.3),(13.,6.6,6.96,i*7.3),(16.28,6.68,7.18,i*7.3),(17.,6.08,6.7,i*7.3)],
                          pigment(c,milk,.14),12)
                if n=='Tao':
                    m.rings([(7.,5.72,6.03,i*7.3),(15.,7.12,7.76,i*7.3),(27.,7.39,7.77,i*7.23),(29.,7.82,8.41,i*7.24)],
                             self.shoe,13)
                    m.hoop((i*7.22,.13,27.1),(7.59,8.12),.68,gold,14,5)
            m.set(lambda p:blend_weight(f,'Toe'+s,step(-6.,-12.,p.y)))
            m.rings([(.2,4.87,9.98,7.29*i,-4.6),(.62,5.67,10.8,i*7.29,-4.53),(2.7,5.67,10.8,i*7.29,-4.53)],
                   self.sole,15,power=.77)
            m.rings([(2.4,5.51,10.73,i*7.28,-4.46),(4.61,5.37,10.37,i*7.28,-4.37),(6.63,4.96,9.46,i*7.29,-3.67),
                     (8.,4.53,6.84,i*7.28,-1.6),(10.3,4.46,5.26,i*7.28,-.17),(14.21,4.39,4.91,i*7.29)],
                     self.shoe,14,power=.84,paint=lambda p,t,k:pigment(self.sole,self.shoe,.47+.53*sin(k*2.6)))
            m.set(f)
            if n not in ['Tao','Lin','Gu']:
                for j in range(2): m.line((i*7.3-2.49,-9.94+2.61*j,7.1+1.43*j),(i*7.3+2.49,-9.94+2.61*j,7.1+1.43*j),.43,milk,5)
        if not self.dress: return
        def skirt(p):
            k=step(74.,44.,p.z)
            f=step(-7.,7.,p.x)
            return {'PleatL':f*k,'PleatR':(1.-f)*k,'Pelvis':1.-k}
        def ruffle(p,t,k):
            return p+V((sin(t),-cos(t),.4))*(.33+.66*(1.-k))*cos(t*9.+.29*k)
        m.set(skirt)
        hem=26. if n=='Lin' else 42.
        m.rings([(hem,24.15,22.9),(hem+3.,24.42,22.6),(57.,21.31,18.82),(67.,18.9,14.26),(73.,17.,12.),(79.,14.21,10.01)],
               c,28,warp=ruffle,paint=lambda p,t,k:pigment(c,'412638',.14+.109*sin(t*9.+k*.22)))
        for k in (0.,2.53):
            m.rings([(hem+1.+k,24.61,23.32),(hem+2.37+k,24.59,23.19)],milk,28,warp=lambda p,t,k:ruffle(p,t,.03))
        if n=='Lin':
            # The apron uses the same rings as the pleated skirt, so the
            # silhouette follows the two moving thighs with no intersections.
            m.set(skirt)
            def apron(p,t,k):
                return pigment('f8e4c3','987057',.145+.08*sin(9*t))
            row=[]
            for j,(z,rx,ry) in enumerate([(39.,24.69,21.96),(49.,24.15,21.32),(57.,22.45,19.23),(67.,20.15,15.68),(73.,17.9,13.12),(78.,14.8,11.01)]):
                points=[]
                for i in range(15):
                    t=(i-7)*1.07/7.
                    v=V((sin(t)*rx,-cos(t)*ry,z+(.073*(i-7)**2 if j==0 else 0.)))
                    v=ruffle(v,t,j*.2)
                    points.append(m.pt(v,apron(v,t,j*.2)))
                if row: m.bridge(row,points,False)
                row=points
            m.set('Pelvis')
            for i in [-1,1]:
                m.orb((i*4.46,12.17,78.76),(6.5,2.96,3.46),self.trim,10,6,(0,-.31*i,0))
            m.orb((0,12.76,78.96),2.96,self.trim,9,6)

if __name__=='__main__':
    for name in (sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else PEOPLE):
        Neighbour(name).build()
