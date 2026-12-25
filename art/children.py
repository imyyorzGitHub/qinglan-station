"""Figures of Qinglan. Build with blender -b -t 3 --python art/children.py
The body, costume and portrait are separate skinned meshes using one skeleton.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from atelier import *

def blend_weight(a,b,f):
    t=clamp(f)
    return {a:1-t,b:t}

DIGITS=(('Index',-2.387,3.916),('Middle',-.784,4.614),('Ring',.764,4.204),('Little',2.123,3.368))
def skeleton(articulated=False):
    bones=[
      ('Pelvis',None,(0,0,73)), ('Spine','Pelvis',(0,0,80)),
      ('Chest','Spine',(0,0,95)), ('Neck','Chest',(0,.5,111)),
      ('Head','Neck',(0,0,122)), ('Hat','Head',(0,0,149)),
      ('Bob','Head',(0,9,138)), ('Locks','Head',(0,-6,145)),
      ('Bows','Hat',(0,16,147)), ('Scarf','Chest',(0,-10,107)),
      ('Pouch','Spine',(-13,3,84)), ('Lip','Head',(0,-13.9,124.4)),
      ('Mouth','Head',(0,-13.9,124.4)),
      ('Blink','Head',(0,-13.9,133.95)),('Look','Blink',(0,-13.9,133.95)),
      ('Happy','Head',(0,-13.9,133.95)), ('Brow','Head',(0,-13.9,138.8)),
    ]
    for i,s in [(-1,'R'), (1,'L')]:
        bones.extend([
          ('Arm'+s,'Chest',(i*14,0,106)), ('Fore'+s,'Arm'+s,(i*18.4,.85,85.2)),
          ('Hand'+s,'Fore'+s,(i*19.2,-2.3,65.5)), ('Thigh'+s,'Pelvis',(i*7.1,0,72)),
          ('Calf'+s,'Thigh'+s,(i*7.2,-.8,40.5)), ('Foot'+s,'Calf'+s,(i*7.3,0,8.3)),
          ('Toe'+s,'Foot'+s,(i*7.3,-9,2.6)),
        ])
        if articulated:
            bones.extend([('Curl'+s,'Bob',(i*12.78,5.36,134.73)),
                          ('Temple'+s,'Locks',(i*13.48,-6.95,139.61))])
            for finger,dy,length in DIGITS:
                bones.extend([
                    (finger+s,'Hand'+s,(19.36*i,-3.22+dy,60.025)),
                    (finger+'Tip'+s,finger+s,(18.84*i,-3.494+dy,59.6-length*.491))])
            bones.extend([('Thumb'+s,'Hand'+s,(18.683*i,-4.376,63.957)),
                          ('ThumbTip'+s,'Thumb'+s,(17.534*i,-6.207,61.41))])
    return bones

class Figure:
    clothes='376280'; seam='86b1c4'; cuff='5887a2'; trim='e7ac5f'
    linen='fff1d6'; hair='5b3328'; hair_dark='361f1e'; hair_lit='875038'
    skin='ffca98'; shade='d1785c'; cheek='ff8467'; belt='985335'
    coat='ed4f32'; band='dc4324'; sole='532d25'; shoe='a95935'
    freckles=True; hat=True; bows=True; eye='79422b'
    def __init__(self,name='Man',lod=0):
        self.name=name
        self.lod=lod
        self.main=Model('Costume','Pigment')
        self.face=Model('Portrait','Porcelain','Head')
        self.line=Model('Ink','Ink','Head')
        self.dots=Model('Features','Ink','Head')
        self.hairmesh=Model('Hair','Velvet','Head')
        self.weave=Model('Bonnet','Pigment','Hat')
        self.metal=Model('Findings','Enamel')
        self.folds=Model('Trimming','Pigment')
        self.strands=Model('Accents','Ink','Head')
        self.meshes=[self.main,self.face,self.line,self.hairmesh,self.weave,self.metal,self.strands,self.folds,self.dots]
    def build(self):
        begin()
        joints=skeleton(not self.lod)+getattr(self,'extra_bones',[])
        if not self.lod:
            # The three hats tie in different places. The straw brim
            # carries the first few centimetres of its two streamers.
            self.tail_pivots={'Man':((5.13,26.2,143.7),(10.03,33.11,134.71)),
                              'Apron':((1.84,18.9,140.24),(5.41,20.61,132.96)),
                              'Sailor':((1.47,17.25,141.86),(4.66,17.84,130.3))}[self.name]
            for i,s in [(-1,'R'), (1,'L')]:
                for (tag,parent),(x,y,z) in zip([('Tail'+s,'Bows'),('Tip'+s,'Tail'+s)],self.tail_pivots):
                    joints.append((tag,parent,(x*i,y,z)))
        arm=rig(self.name,joints)
        self.portrait()
        self.locks()
        if self.hat: self.straw()
        self.suit()
        self.trousers()
        self.shadow()
        self.accessory()
        objects=[]
        for m in self.meshes:
            # Fit the broad, shade-giving bonnet around the fringe.
            for j,(pos,w) in enumerate(zip(m.v,m.w)):
                if m in (self.hairmesh,self.strands) and w in ('Head','Bob','Locks'):
                    x,y,z=[v*100 for v in pos]
                    limit=145.-.21*y+.055*x
                    z=z-5.9*step(limit-1.,limit+12.5,z)*step(-5,12,y)
                    y-=2.6*step(limit-2.,limit+10.,z)*step(1,15,y)
                    m.v[j]=(x*.01,y*.01,z*.01)
                if w=='Hat' or w=='Bows':
                    x,y,z=[v*100 for v in pos]
                    outer=step(16.5,27,sqrt(x*x+y*y))
                    x*=1.085+.102*outer
                    y=y*(1.09+.104*outer)-1.37
                    z=z-2.86+.22*outer
                    m.v[j]=(x*.01,y*.01,z*.01)
                if w in ['Head','Bob','Locks','Hat','Bows','Mouth','Lip','Blink','Look','Happy','Brow']:
                    x,y,z=m.v[j]
                    m.v[j]=(x,y-.009,z-.012)
                if not self.lod and w in ('Locks','Bob','Bows'):
                    x,y,z=(a*100 for a in m.v[j])
                    self.loose_ends(m,j,w,x,y,z)
            objects.append(m.object(arm))
        from portrait_light import shade as paint_light
        paint_light(objects)
        self.projection(objects)
        if not self.lod:
            from strand import chart
            chart(self,objects)
        print([(m.name,len(m.v),sum(len(f)-2 for f in m.f)) for m in self.meshes])
        finish('actors/'+self.name.lower(), not self.lod)
    def loose_ends(self,m,j,joint,x,y,z):
        side='L' if x>=0 else 'R'
        if joint=='Bob':
            # Weight continuously around the nape; the ink strokes follow
            # the same field as the hair instead of detaching on turns.
            weight=step(136.9,119.3,z)*step(2.16,15.91,abs(x))
            m.w[j]=blend_weight(joint,'Curl'+side,weight)
        elif joint=='Locks':
            weight=step(141.2,130.67,z)*step(8.2,12.41,abs(x))
            m.w[j]=blend_weight(joint,'Temple'+side,weight)
        else:
            k=self.tail_pivots[0]
            l=self.tail_pivots[1]
            if self.name=='Man':
                top=step(22.94,31.98,y)
                distal=step(139.61,129.57,z)
            else:
                top=step(k[2]+.43,k[2]-6.22,z)
                distal=step(l[2]+3.278,l[2]-4.225,z)
            # Partition of unity even on dress collars of different lengths.
            m.w[j]={joint:1-top,'Tail'+side:top*(1-distal),'Tip'+side:top*distal}
    def shadow(self):
        # A cheap, articulated silhouette for cascaded sunlight.
        m=Model('Shadow','Shadow')
        self.meshes.append(m)
        m.set('Head')
        m.orb((0,0,136),(15,15,17),self.skin,10,6)
        m.orb((0,7,132),(17,12,14),self.hair,9,5)
        if self.hat:
            m.set('Hat')
            m.orb((0,0,150.2),(29.8,31,2.39),self.linen,16,4,(-.17,0,0))
            m.orb((0,0,153),(19,20,10),self.linen,8,4)
        m.set('Chest')
        m.orb((0,0,98),(16.2,9.62,16.91),self.linen,8,6)
        m.set('Pelvis')
        m.orb((0,0,75),(15.3,10.2,15.1),self.clothes,8,5)
        for i,s in [(-1,'R'),(1,'L')]:
            m.set('Arm'+s)
            m.orb((i*15,0,101),(7.62,6.3,9.4),self.linen,7,4)
            m.line((i*15,0,101),(i*18.4,.83,84.),3.6,self.linen,6)
            m.set('Fore'+s)
            m.line((i*18.4,.83,86),(i*19.3,-3.1,57.4),[3.62,2.5],self.skin,6)
            m.set('Thigh'+s)
            m.line((i*7,0,74),(i*7.2,-.78,39.5),[8.91,5.52],self.clothes,7)
            m.set('Calf'+s)
            m.line((i*7.2,-.78,41),(i*7.3,0,9.14),[4.72,3.66],self.skin,6)
            m.set('Foot'+s)
            m.orb((i*7.3,-4.,6.51),(5.1,10.6,7),self.shoe,7,5)
    def projection(self,objects):
        """Embed neutral facial coordinates, independent of age and costume.

        Artist's ink forms are editable meshes for posing in Blender. At
        runtime the next pen stroke is evaluated on the curved skin itself;
        e.g. the upper lash can glide over a pupil without scaling the iris.
        Only the connected front of the face is charted, never the ears or
        back of the skull. Store cm in a normalized 32 x 40 cm square.
        """
        mesh=objects[self.meshes.index(self.face)].data
        uv=mesh.uv_layers.new(name='Visage',do_init=False)
        points=self.chart
        for poly in mesh.polygons:
            if any(j>=len(points) or points[j][1]>-2 for j in poly.vertices):continue
            for loop in poly.loop_indices:
                x,y,z=points[mesh.loops[loop].vertex_index]
                uv.data[loop].uv=(.5+x/32.,1.-(z-116.)/40.)
        mesh.uv_layers.active_index=0
        mesh.update()

    def portrait(self):
        m=self.face
        ink=self.line
        rows=curve([
          (119.5,1.05,1.95,0,-6.3),(120,3.9,5.8,0,-5.5),
          (121.6,7.2,9.5,0,-3.2),(124.5,10.75,12.3,0,-1.25),
          (128,13,13.54,0,-.43),(129.25,13.56,13.95,0,-.13),(130.25,13.85,14.13,0,.13),(131.28,14.09,14.25,0,.32),
          (132.85,14.32,14.32,0,.51),(135.7,14.5,14.4,0,.72),
          (139,14.58,14.83,0,.96),(142.45,14.27,14.82,0,1.09),
          (146.2,13.35,13.97,0,1.28),(150.5,10.56,11.28,0,1.53),
          (153.2,6.6,7.56,0,1.64),(154.45,.65,1.11,0,1.64)], 2 if not self.lod else 1)
        def head_power(z): return .89+.11*step(128,119,z)
        def face_y(x,z,rx,ry,y):
            w=head_power(z)
            front=pow(max(0,1-pow(abs(x/rx),2./w)),w*.5)
            # Single, soft continuous bridge and upturned tip.
            nose=1.15*exp(-((z-130.18)/1.08)**2-(x/1.15)**2)+.56*exp(-((z-131.7)/3.)**2-(x/.88)**2)
            cheek=.31*exp(-((abs(x)-7.4)/3.58)**2-((z-130.7)/2.24)**2)
            lip=.17*exp(-(x/3.2)**2-((z-125.6)/1.27)**2)
            return y-ry*front-nose-cheek-lip
        def y_at(x,z):
            j=0
            while j+2<len(rows) and rows[j+1][0]<z: j+=1
            r=[mix(a,b,clamp((z-rows[j][0])/(rows[j+1][0]-rows[j][0]))) for a,b in zip(rows[j],rows[j+1])]
            return face_y(x,z,r[1],r[2],r[4])
        def skin(p):
            x,y,z=p; x=abs(x)
            if y>0: return pigment(self.skin,self.shade,.15)
            base=pigment(self.skin,'ffe4b7',.18*step(123,131,z))
            red=.74*exp(-((x-7.8)/3.33)**2-((z-130.42)/1.97)**2)+.3*exp(-(x/1.4)**2-((z-130.14)/1.21)**2)
            base=pigment(base,self.cheek,red)
            return pigment(base,self.shade,.25*step(137.,144.,z)+.23*step(124.,119.,z))
        prev=None
        detail=64 if not self.lod else 36
        for j,(z,rx,ry,x,y) in enumerate(rows):
            row=[]
            for i in range(detail):
                t=(i/detail-.5)*TAU
                # Reserve extra loops around the nose.
                t=t-.53*sin(t)
                w=head_power(z)
                xx=rx*signpow(sin(t),w)
                yy=face_y(xx,z,rx,ry,y) if abs(t)<pi*.5 else y-ry*signpow(cos(t),w)
                p=V((xx,yy,z))
                row.append(m.pt(p,skin(p),(i/detail,j/len(rows))))
            if prev is not None: m.bridge(prev,row)
            else: m.close(row,True)
            prev=row
        m.close(prev)
        self.chart=[tuple(a*100 for a in p) for p in m.v]
        def point(x,z,off=.2): return (x,y_at(x,z)-off,z)
        def pen(pts,w,c,off=.2,steps=2,n=5):
            ink.tube([point(x,z,off) for x,z in pts],w,c,n=n,res=steps,axis=Z)
        def oval(x,z,a,b,c,off=.31,n=14,tilt=0):
            # Front-facing concentric contours follow the face curvature.
            loc=point(x,z,off)
            mid=ink.pt(loc,c if not callable(c) else c(0,0))
            ring=[]
            for k in range(n):
                u,v=cos(TAU*k/n),sin(TAU*k/n)
                xx=x+u*a; zz=z+v*b+tilt*u
                ring.append(ink.pt(point(xx,zz,off-.01),c if not callable(c) else c(u,v)))
            for k in range(n): ink.face(mid,ring[k-1],ring[k])
        inkcol='3b211d'
        for s in (-1,1):
            # ear and helix
            m.orb((s*13.7,-.24,131.4),(2.3,1.88,3.36),self.skin,14,8,(.1,.18*s,-.18*s))
            m.orb((s*14.25,-1.71,131.55),(1.16,.54,2.1),'ef906d',10,6)
            m.tube([(s*13,-2.15,131.5),(s*14.38,-2.15,132.65),(s*15.1,-2,131.95),(s*14.4,-2,130)],
                  [.24,.44,.42,.14],'ffbd8a',n=6,res=2)
            # Lashes and the warm reflected colour in the eyes.
            ink.set('Blink')
            ex=5.88*s; ez=135.18
            inner=[]
            lash=[]
            lower=[]
            for j in range(13):
                u=j/6.-1.
                x=ex+s*3.34*u
                z=ez+.27*u
                up=z+2.64*(max(0.,1-u*u)**.65)-.67
                down=z-1.45*(max(0.,1-u*u)**.79)-.67
                lash.append((x,up))
                lower.append((x,down))
                inner.append([point(x,mix(down,up,k/4.),.27+.2*(1-u*u)*sin(k*pi/4.)) for k in range(5)])
            ink.cloth(inner,lambda p,u,v:pigment('fffbeb','cba994',.85*step(.51,.97,u)),s>0)
            pen(lash,[.04,.16,.22,.26,.29,.32,.34,.348,.345,.33,.32,.27,.12],inkcol,.52,1,6)
            pen(lower,[.016]+[.055]*9+[.09,.11,.16],'884832',.36,1)
            for j in range(getattr(self,'lashes',3)):
                x,z=lash[-2-j]
                pen([(x-.32*s,z-.14),(x+.47*s,z+.11),(x+(1.0-.17*j)*s,z+.61+.18*j)],[.16,.14,.015],inkcol,.54)
            pen([(x,z+.7) for x,z in lash[2:11]],[.012,.072,.09,.092,.095,.093,.09,.052,.016],'aa6146',.24,1)
            ink.set('Look')
            x=ex-.38*s; z=ez-.21
            oval(x,z,1.77,2.18,'351816',.61,20)
            oval(x,z-.06,1.53,1.97,lambda u,v:pigment(self.eye,'db873d',step(.2,-1,v)),.72,18)
            oval(x,z+.04,1.1,1.61,'271b1c',.79,18)
            oval(x-.52,z+.85,.44,.53,'fffceb',.94,10)
            oval(x+.76,z-.91,.21,.23,'ffdf99',.91,7)
            ink.set('Happy')
            pen([(ex-3.2*s,134.65),(ex-2.2*s,135.45),(ex-.36*s,135.94),(ex+1.45*s,135.85),(ex+3.32*s,134.97)],[.055,.24,.29,.29,.084],inkcol,.54)
            ink.set('Brow')
            pen([(2.5*s,139.16),(4*s,140.09),(6.3*s,140.51),(8*s,140.36),(9.7*s,139.68)],
               [.08,.34,.41,.32,.04],self.hair_dark,.29)
            ink=self.dots
            if self.freckles:
                for j,(x,z,r) in enumerate([(2.21,130.73,.085),(3.41,131.03,.115),(4.54,130.44,.092),(5.63,130.95,.085),(6.46,131.25,.132),(7.07,130.63,.097),(8.16,131.19,.104),(8.94,130.25,.105),(7.85,129.87,.078)]):
                    oval(s*(x+.19*sin(s*j)),z+.24*cos(s*2+j),r*1.13,r,'b85b3b',.16,6)
            pen([(s*.52,129.74),(s*.76,129.88),(s*1.09,129.85)],[.022,.083,.04],'b66645',.19,1)
            ink=self.line
        # Mouth is a smile and an independently stretched inner contour for speech.
        ink.set('Mouth')
        oval(0,125.7,2.32,.96,'783128',.28,18)
        oval(0,125.31,1.67,.49,'ee8671',.34,16)
        ink.set('Lip')
        pen([(-2.81,126.21),(-2.01,125.79),(-1.03,125.59),(.2,125.53),(1.72,125.71),(2.72,126.08),(3.03,126.47)],[.065,.112,.117,.122,.124,.128,.06],'6b3028',.38)
        pen([(-1.21,125.21),(-.3,125.14),(.6,125.17),(1.1,125.25)],[.07,.17,.15,.03],'ed9069',.25)
        oval(.34,125.17,.44,.084,'fff1ca',.48,8)
        ink.set('Head')
    def locks(self):
        m=self.hairmesh
        accents=self.strands
        # Dark bob beneath many individually curled short locks.
        def paint(v,t,k):
            c=pigment(self.hair_dark,self.hair,.81*step(.19,.7,k))
            return pigment(c,self.hair_lit,.28*step(135.,151.,v.z))
        m.set('Head')
        m.rings([(134,2,3,0,9),(139,14.89,14.9,0,1.82),(144,16.32,15.71,0,1.29),(148,17.13,16.27,0,.03),(153,15.27,15.88,0,.07),(156,6.52,6.5,0,.67),(157,1.2,1.5,0,.37)],self.hair,26,paint=paint)
        m.set('Bob')
        m.rings([(117.8,6.4,2.2,0,9.1),(119,13,6.3,0,8.25),(123.6,17.73,9.85,0,7.53),(128.6,17.24,11,0,6.97),(135.2,16.2,13.07,0,5.14),(140.1,15.32,14.85,0,2.37),(145.6,14.46,13.6,0,2.92)],
                self.hair,20,paint=paint)
        self.brush={}
        def lock(pts,widths,col,axis,ratio=.52,silk=False,back=False):
            def high(v,t,k):
                streak=.237*step(-.4,1.,cos(t-.67))+.293*exp(-((k-.33-.078*sin(t*2))/.139)**2)
                tone=pigment(col,self.hair_lit,streak)
                return pigment(tone,self.hair_dark,.53*step(.44,1,k))
            start=len(m.v)
            m.tube(pts,widths,col,n=8 if not self.lod else 5,res=4 if not self.lod else 2,axis=axis,ratio=ratio,paint=high)
            for idx in range(start,len(m.v)):self.brush[idx]=m.uv[idx]
            if (not self.lod) and silk:
                norm=V((0,1 if back else -1,0))
                if abs(axis.y)>.72: norm=V((1 if pts[1][0]>0 else -1,0,0))
                path=[V(p)+norm*(ratio*w+.013)+axis*(.18*w) for p,w in zip(pts,widths)]
                accents.set(m.bone)
                accents.tube(path,[.014,.072]+[.069]*(len(path)-3)+[.003],pigment(col,self.hair_lit,.592),n=4,res=4,axis=axis,ratio=.56)
        for index in range(17 if self.lod==0 else 11):
            u=index/(16 if not self.lod else 10)
            a=(u-.5)*3.4
            direction=V((sin(a),cos(a),0))
            tangent=V((cos(a),-sin(a),0))
            def p(h,r,sw):
                return direction*r+tangent*sw+V((0,3.15,h))
            r=1.12*sin(index*2.08)
            d=sin(1.83*index)
            b=cos(.981*index)
            pts=[p(150,13.9,.8),p(141,14.31,1.52),p(131.37,15.04,-.82+.326*b),
                 p(124.,16.21+.91*r,.4+.669*d),p(119.71+r,14.6+.772*b,1.63+1.071*d),
                 p(118.6+1.41*r,11.6+.772*b,2.26+1.971*d),p(120.2+r,10.27+1.169*b,.66+2.138*d)]
            lock(pts,[2.12,3.53,3.38,3.24,2.13,1.11,.016],pigment(self.hair,self.hair_dark,random.random()*.48),tangent,.61,index%3==1,True)
        for s in (-1,1):
            m.set('Bob')
            def side(coords,widths,c=None,axis=Y,ratio=.66,silk=False):
                lock([(s*x,y,z) for x,y,z in coords],widths,c or self.hair,axis,ratio,silk)
            side([(13,0,143),(15.1,3,136),(16.6,4.2,129.7),(17.5,2.2,124),(15.9,.67,120.9),(12.42,.9,119.83),(11.5,.55,121.06)],[1.7,3.,3.21,3.52,2.11,1.24,.04],silk=True)
            side([(13.51,4.5,136),(16.4,4.75,131.56),(18.1,5.2,127.1),(19.82,5.08,124.52),(20.71,4.17,124.72)],[1.82,2.07,1.85,1.01,.02],ratio=.48)
            side([(15.7,.98,135),(15.02,1.79,129.84),(15,-.56,126.8),(13.43,-2.08,123.35),(13.75,-2,121.5),(14.58,-1.87,121.17)],[.36,1.3,1.95,1.51,.63,.02],axis=X,ratio=.74)
            side([(14.77,.7,135.9),(16.6,1.45,128.3),(19.26,.84,124.9),(19.61,-1.82,123.44),(18.9,-3.21,122.79)],[.26,.75,.82,.49,.025],axis=X)
            if not self.lod:
                # Thin, swept highlights that break the silhouette at the
                # ears and above the collar when the girl pivots in place.
                side([(14.74,4.15,131.04),(18.41,4.82,126.21),(19.81,3.36,121.59),(18.69,1.66,119.21),(16.67,.56,119.33)],[.14,.46,.62,.295,.014],self.hair,axis=Y,ratio=.78)
                side([(14.72,8.16,132.49),(17.52,9.64,127.73),(18.89,11.24,123.74),(20.43,10.91,122.66),(21.86,9.71,123.24)],[.09,.58,.763,.481,.021],self.hair_dark,axis=Y,ratio=.69)
                side([(15.5,9.23,131.38),(17.02,13.32,126.43),(15.71,13.69,119.94),(13.97,11.98,118.41),(11.37,11.52,118.16)],[.12,.83,.71,.49,.021],self.hair,axis=Y,ratio=.71)
                side([(15.56,-.58,130.33),(16.79,-.65,125.72),(15.78,-2.43,122.29),(15.19,-3.06,120.71)],[.13,.414,.267,.014],self.hair_dark,axis=Y)
            m.set('Locks')
            side([(7,-10.71,151),(11.2,-10,147),(13.96,-8.02,142),(13.92,-7.14,137.9),(12.68,-7.68,134.5),(13.22,-8,131.13)],[2.36,3.31,2.74,2.25,1.07,.03],axis=X,ratio=.81,silk=True)
            side([(11,-8,148),(14.33,-5.5,143),(15.28,-4.13,138),(13.86,-4.45,133.15),(14.34,-5.61,129.33),(13.74,-5.23,127.63)],[1.82,2.44,2.07,1.63,.87,.025],axis=X,ratio=.77)
            side([(12.4,-6,144),(14.91,-5.13,139.82),(16.9,-5.2,137.42),(17.16,-5.3,134.8),(16.4,-5.93,133.31)],[.35,.76,.88,.36,.015],axis=X)
            side([(13.26,-8.62,143.56),(14.11,-8.5,138.5),(12.47,-8.52,135.13),(11.94,-9.29,132.6),(12.8,-9.25,130.66)],[.52,.68,.75,.49,.02],axis=X)
        m.set('Locks')
        # Windswept, asymmetrical fringe. Preserve the line of the eyebrows.
        lock([(4,-7,153.86),(2,-12.45,150),(-2.8,-14.54,146.4),(-6.77,-13.63,143.6),(-10.3,-10.7,140.47),(-11.7,-9.68,136.9)],[1.62,3.38,3.52,2.58,1.47,.055],self.hair,X,.73,True)
        lock([(5.5,-8,152),(4.8,-13.4,148.55),(2.06,-14.73,144.94),(-.9,-14.62,141.51),(-2.95,-14.36,139.44)],[1.26,2.95,1.97,1.03,.022],self.hair,X,.8,True)
        lock([(3.02,-12.6,149.2),(1.33,-14.14,146.8),(-.58,-14.97,144),(-4.75,-14.29,141.41),(-6.83,-13.47,140.26)],[1.2,1.69,1.31,.67,.018],pigment(self.hair,self.hair_lit,.12),X,.7)
        lock([(4.25,-11.24,150.42),(5.18,-13.37,147.9),(4.37,-14.95,144.5),(3.91,-14.85,142.41),(1.97,-14.34,140.563)],[1.21,1.73,1.02,.61,.029],self.hair,X,.73)
        lock([(3.42,-9.2,153),(6.66,-13.28,149),(8.63,-12.51,145.73),(9.37,-11.66,142),(10.91,-10.5,138.51)],[1.88,2.83,2.77,1.32,.034],self.hair,X,.78,True)
        lock([(-2,-10.71,151),(-5.41,-13.65,147.5),(-8.27,-12.68,145.2),(-11.57,-10.14,143.6),(-14.36,-7.39,141.42),(-15,-6.78,138.6)],[1.6,3.41,2.92,2.46,1.58,.02],self.hair,X,.7)
        lock([(2.98,-14.03,148.41),(-.38,-16.08,145.41),(-2.1,-15.63,143.81),(-3.34,-14.44,141.08),(-3.21,-14.35,139.42)],[.46,.61,.42,.2,.018],self.hair_dark,X,.6)
        lock([(-3.14,-13.61,150.83),(-8.24,-14.18,147.32),(-10.15,-12.31,144.12),(-11.01,-10.65,141.64),(-10.34,-10.46,140.08)],[.63,1.38,1.41,.8,.014],self.hair,X,.58)

        if not self.lod:
            from strand import guides
            guides(self,m)

    def straw(self):
        m=self.weave
        acc=self.strands.set('Hat')
        buff,body,border,shadow='ffdf92','f5bf66','bc743b','df994c'
        def brim(p,t=0,k=0):
            p=V(p)
            q=clamp((p.xy.length-15)/11)
            p.z+=-.218*p.y+.071*p.x+q*(.72*sin(3*t+.54)+.39*cos(t*5-1.17))-.31*q
            return p
        # The broad brim turns up in front and droops over her back.
        def grain(p,t,k):
            f=.64+.2*cos(t*7+k*6)+.14*cos(t*33)
            if k<.28: return pigment(shadow,body,f)
            return pigment(body,buff,f)
        rows=[(151,14.5,15.8),(150.51,19.63,20.4),(149.54,24.55,24.91),(149.3,26.22,26.63),(149.72,26.45,26.93),(150.12,26.34,26.88),(150.46,24.65,25.01),(151.44,19.65,20.4),(151.92,14.76,16.12)]
        m.rings(rows,body,44,cap=False,warp=brim,paint=grain)
        m.hoop((0,0,149.87),(26.32,26.81),.31,shadow,48,5,warp=brim)
        m.rings([(151.1,16.89,17.6),(152.25,17.12,17.7),(156.11,16.41,16.88),(160,14,14.55),(162.64,10.93,11.25),(164.3,6.26,6.66),(164.91,.57,.61)],body,32,smooth=2,warp=brim,paint=lambda p,t,k:pigment(body,buff,.07+.51*k+.11*sin(t*28)))
        m.rings([(151.78,17.28,17.98),(152.21,17.46,17.97),(155.5,16.93,17.48),(156.12,16.77,17.17)],self.band,38,cap=False,warp=brim,paint=lambda p,t,k:pigment('ab3024',self.band,.52+.4*k+.19*cos(t*16.+k*9)))
        m.hoop((0,0,155.97),(16.75,17.14),.21,self.coat,32,5,warp=brim)
        m.hoop((0,0,152.0),(17.29,17.94),.23,'bc3224',32,5,warp=brim)
        def dash(r,z,count,phase,yoff=.49):
            rng=random.Random(365+count)
            for i in range(count):
                a=(i+phase+rng.uniform(-.12,.12))*TAU/count
                b=a+TAU/count*rng.uniform(.21,.64)
                def on(t,d,h): return brim((sin(t)*(r+d),-cos(t)*(r+d+yoff),z+h),t)
                w=.082+rng.random()*.056
                c=pigment(border,buff,rng.uniform(.02,.63))
                f=[acc.pt(p,c) for p in (on(a,-.23,0),on(mix(a,b,.5),-w,-.08),on(b,.26,0),on(mix(a,b,.52),w,.08))]
                acc.close(f); acc.close([acc.pt(p,c) for p in (on(a,-.23,0),on(mix(a,b,.5),-w,-.08),on(b,.26,0),on(mix(a,b,.52),w,.08))],True)
        if not self.lod:
            for j,r in enumerate([18.64,19.89,21.2,22.41,23.71,24.83,25.91]):
                dash(r,151.62-(r-18.66)*.195,58+j*2,j%2*.5)
                if j%2==0: dash(r,150.41-(r-19.6)*.199,58+j*2,.29+j%3)
            for j,(r,z) in enumerate([(15.99,157.28),(15.32,158.5),(14.26,159.75),(13.23,160.8),(11.9,162.05),(10.35,162.97),(8.29,163.71),(6.31,164.48),(4.4,164.86)]):
                dash(r+.038,z-.038,int(r*3.3),.18*j)
        # Pin with a field daisy and two leaves.
        c=brim((-13.09,-12.45,155.61))
        u=V((.746,-.663,.02)); v=V((-.06,.1,1)).normalized()
        normal=u.cross(v).normalized()
        for angle in (-.37,.15,2.85):
            ray=u*cos(angle)+v*sin(angle)
            m.tube([c-normal*.34,c+ray*3.2,c+ray*5.93-normal*.3],[.38,1.28,.017],'74924b',n=6,axis=normal.cross(ray),ratio=.22)
        m.line(c-normal*1.626,c+normal*1.24+v*.59,.698,'e2982a',9)
        c+=normal*.829+v*.59
        for j in range(10):
            t=j*TAU/10
            vec=u*cos(t)+v*sin(t)
            m.tube([c,c+vec*2.19+normal*.29,c+vec*3.45+normal*.517,c+vec*(3.82+.11*sin(j*1.742))+normal*.421],[.18,.817,.674,.083],'fff9e4',n=6,res=2,axis=normal.cross(vec),ratio=.33)
        m.orb(c+normal*.61,1.114,'f99e19',12,8)
        for j in range(9):
            t=j*TAU/9
            m.orb(c+normal*1.431+(u*cos(t)+v*sin(t))*.531,.211,'ffda5e',6,4)
        if not self.bows: return
        # Back bow, two loose swallowtails. Bones are moved by the wind and gait.
        m.set('Bows')
        m.orb((0,17.81,149.8),(2.8,1.59,2.03),self.band,12,6)
        for s in (-1,1):
            for dy,c0 in [(0,self.band),(.62,self.coat)]:
                m.tube([(s*.8,17.6+dy,150.22),(4.3*s,18.33+dy,151.4),(8.8*s,17.9+dy,152.28),(10.4*s,16.93+dy,152.9)],[(1.04,.3),(2.29,.39),(3.21,.54),(2.7,.18)],c0,n=7,res=2,axis=Z)
            coord=[(s*1.01,18.02,150.2),(s*5.64,22.7,148.29),(s*7.52,27.7,145.26),(s*9.62,29.66,139.1),(s*8.7,31.6,133.-s*2),(s*12.15,34.03,128.66-s*2.6)]
            m.strap(coord,[.96,2.27,2.23,2.13,2.36,2.83],self.coat,res=3,thick=.35,paint=lambda p,t,k:pigment('b53720',self.coat,.79+.28*cos(t*3+.21)+.27*cos(9*k)))
            m.orb((s*1.7,19.03,149.42),(.24,.26,1.01),'be3824',7,4)
        m.set('Hat')

    def body_weight(self,v):
        if v.z<85: return blend_weight('Pelvis','Spine',step(77,85,v.z))
        return blend_weight('Spine','Chest',step(88,99,v.z))
    def stud(self,m,p,w=1.,color='f9bc59',back=False):
        d=1 if back else -1
        m.orb(p,(w,w*.44,w),'663927',9,5)
        m.orb(V(p)+Y*(.24*d*w),(w*.86,w*.52,w*.86),color,9,6)
        if not self.lod: m.orb(V(p)+V((-.23,d*.69,.32))*w,w*.2,'fff3b0',6,3)
    def suit(self):
        m=self.main
        lines=self.strands
        met=self.metal
        m.set('Neck')
        m.rings([(106,5.55,4.91),(110,4.94,4.55),(114,4.46,4.38),(118,4.62,4.52),(123,5.31,5.45)],
          self.skin,16,paint=lambda p,t,k:pigment(self.skin,self.shade,step(.27,.89,k)*.71))
        m.set(self.body_weight)
        def fold(v,t,k):
            w=.41*(1-step(.48,.96,k))*(.65*sin(t*9.01+k)+sin(t*4.-k*7))
            return V((v.x+sin(t)*w,v.y-cos(t)*w,v.z))
        m.rings([(76.5,12.,7.8),(81.1,12.7,8.48),(86.3,13.14,8.99),(91,13.03,8.29),(97.7,14.36,8.99),(101.41,15.21,8.58),(106,15.68,7.),(108.52,13.2,6.41),(110.53,7.39,5.09),(110.84,4.61,4.31)],
            self.linen,26,smooth=2,power=.91,warp=fold,paint=lambda p,t,k:pigment(self.linen,'d8b495',.15+.12*cos(t*8.+k*5.)+.15*cos(11*t-1.7*k)))
        m.set('Chest')
        # Collar tips and small button hidden beneath the neckerchief.
        for s in (-1,1):
            self.folds.set('Chest').cloth([[(1.3*s,-9.2,105.15),(5.6*s,-9.26,102.22),(9.9*s,-7.01,106.43)],
                     [(2.15*s,-8.69,108.67),(5.36*s,-8.71,108.61),(9.86*s,-6.88,108.1)],
                     [(2.56*s,-5.1,110.63),(4.61*s,-5.12,110.75),(8.1*s,-5.16,110.41)]],'ffefce',s<0,True)
            lines.set('Chest').tube([(1.3*s,-9.25,105.15),(5.6*s,-9.34,102.22),(9.9*s,-7.08,106.43)],.093,'c8926e',n=4)
        m.set(self.body_weight)
        wash=pigment(self.clothes,'232838',.46)
        # Bib, waistband and the topmost folded seam.
        m.rings([(76.2,14.19,9.39),(79.39,13.97,9.44),(82.2,13.15,9.31),(84.03,13.62,9.61)],
            self.clothes,20,power=.84,cap=False)
        m.rings([(82.46,13.54,9.48),(83,13.98,9.74),(84.16,13.92,9.84),(84.41,13.65,9.6)],self.cuff,24,power=.86,cap=False)
        def chest_y(x,z):
            return -10.44+.0292*x*x+.092*max(0,z-97)
        rows=[]
        for z,w in [(81,12.8),(85,12.23),(89,11.92),(95,11.12),(101,10.32),(101.43,10.32)]:
            rows.append([(x*w/6,chest_y(x*w/6,z),z-.63*cos(x*.2618)) for x in range(-6,7)])
        self.folds.set(self.body_weight).cloth(rows,lambda p,u,v:pigment(self.clothes,self.cuff,.32*step(.91,1,v)),reverse=True)
        lines.set(self.body_weight)
        for j in [-1,-2]:
            lines.tube([V(p)-Y*.035 for p in rows[j]],.16 if j==-1 else .065,self.cuff if j==-1 else self.seam,5)
        # Overalls pocket and folded ticket.
        self.folds.set(self.body_weight).cloth([[(-2.5,-10.6,91),(3.1,-10.67,91)],[(-2.1,-10.6,95.81),(3.7,-10.61,96.66)]],'fbe7b3',reverse=True)
        rows=[]
        for z,w in [(86.44,3.86),(88.52,5.5),(94.51,5.73),(95.13,5.83)]:
            rows.append([(x*w/4,chest_y(x*w/4,z)-.71,z+(.77*(x/4)**2 if z<90 else 0)) for x in range(-4,5)])
        self.folds.set(self.body_weight).cloth(rows,lambda p,u,v:pigment(self.clothes,self.cuff,.46*step(0,1,v)),reverse=True)
        lines.tube(rows[-1],.16,self.cuff,n=5)
        lines.tube(rows[-2],.086,self.seam,n=5)
        for s in (-1,1):
            lines.tube([r[0 if s<0 else -1] for r in rows],.113,self.seam,n=5)
            m.set(self.body_weight)
            # Indigo webbing rings over the shoulder and crosses at the back.
            path=[(8.45*s,-8.71,98.71),(8.87*s,-8.34,102.63),(9.73*s,-6.52,107.3),(10.01*s,-3.5,109.62),(10.22*s,.3,110.14),(9.83*s,4.2,108.89),(8.4*s,6.62,105.87),(6.5*s,8.64,101.09),(4*s,9.52,95.77),(-.15*s,9.22,88.37),(-2.4*s,9.73,83.02)]
            m.strap(path,2.25,self.clothes,thick=.43,n=8)
            if not self.lod:
                for u in (-1,1):
                    lines.tube([(x+1.69*u,y+(.26 if y>0 else -.26),z+.19) for x,y,z in path],.077,self.cuff,n=4,res=2)
            met.set('Chest')
            self.stud(met,(s*8.44,-9.53,99.32),1.07)
            met.hoop((s*8.94,-8.89,102.27),(2.13,1.65),.19,'f0ad52',n=12,m=5,u=X,v=Z)
            m.strap([(s*9,-9.12,101.77),(s*9.35,-8.6,103.76),(s*9.5,-7.56,105.65)],2.17,self.cuff,thick=.35)
            self.arm(s)
        from tailoring import neckerchief
        neckerchief(self,m,lines)

    def arm(self,i):
        m=self.main
        s='R' if i<0 else 'L'
        a,b,h='Arm'+s,'Fore'+s,'Hand'+s
        def weights(p):
            if p.z<72: return blend_weight(h,b,step(62.896,68.482,p.z))
            return blend_weight(b,a,step(81.7,88.7,p.z))
        m.set(weights)
        # Stop under the cuff on clothed arms. Hidden skin can otherwise
        # cut through the fabric when an elbow is folded against the chest.
        # Run one continuous section from the heel of the fingers up
        # through the turning wrist. Two capped meshes intersected and
        # left a dark seam when the palms were turned towards the floor.
        arm_profile=[
            (58.363,1.06,1.93,19.133*i,-3.354),(58.711,1.483,2.617,19.209*i,-3.325),
            (59.314,1.794,2.955,19.244*i,-3.277),
            (60.2,2.037,3.21,19.22*i,-3.1),(61.431,2.32,3.294,19.24*i,-2.961),
            (62.55,2.45,3.23,19.21*i,-2.81),(63.818,2.401,2.932,19.218*i,-2.514),
            (64.961,2.309,2.63,19.22*i,-2.388),(65.66,2.284,2.511,19.218*i,-2.337),
            (66.598,2.331,2.505,19.205*i,-2.226),(67.734,2.366,2.516,19.2*i,-2.098),
            (69,2.44,2.56,19.18*i,-1.91),
            (76.18,3.26,3.46,18.96*i,-.21),(81.31,3.56,3.61,18.74*i,.39),(84.3,3.23,3.48,18.48*i,.86),
            (86.12,3.28,3.52,18.16*i,.75),(89.6,3.62,3.71,17.61*i,.28),(97.76,3.91,4.04,15.72*i,.1),
            (103.7,3.65,3.71,14.23*i,.1)]
        end=getattr(self,'cuff_end',104.)
        def rosy(p,t,k):
            blush=.191*exp(-((p.z-84.)/2.4)**2)+.16*step(89.,94.,p.z)
            blush+=.054*exp(-((p.z-65.71)/.89)**2)
            blush+=.122*exp(-((p.z-60.)/1.295)**2)
            blush+=.092*exp(-((p.z-63.)/1.9)**2)*step(18.78,17.,i*p.x)
            return pigment(self.skin,self.shade,blush)
        m.rings([r for r in arm_profile if r[0]<=end],self.skin,16 if self.lod else 23,paint=rosy)
        m.set(a)
        def pleat(v,t,k):
            c=(.46*sin(t*6+k*2.17)+.29*sin(t*9.1-k*.21))*(1-k)**.66
            return v+V((sin(t)*c,-cos(t)*c,0))
        if not self.lod and getattr(self,'puffed',True):
            from tailoring import sleeve
            sleeve(self,m,i)
        elif getattr(self,'puffed',True):
            m.rings([(91.75,4.02,4.35,17.42*i,.08),(94.11,4.51,4.97,17.47*i,.12),(95.31,6.11,6.41,17.18*i,.12),(98,6.99,7.11,16.98*i,.08),(101.8,6.86,6.86,16.4*i,0),(106.6,6.1,5.97,15.5*i,0),(109.12,4.1,4.01,14.39*i,.21),(109.77,1.36,1.95,13.22*i,0)],
              self.linen,22,smooth=2,warp=pleat,paint=lambda p,t,k:pigment(self.linen,'d9b392',.12+.16*sin(t*6.3+k*2)+.33*step(.43,.12,k)))
            m.rings([(90.79,4.08,4.22,17.63*i,.06),(91,4.8,4.86,17.63*i,.06),(93.43,5.14,5.29,17.55*i,.03),(94.43,5.23,5.41,17.42*i,.02),(94.96,4.97,4.97,17.4*i,.11)],
                self.linen,16,paint=lambda p,t,k:pigment('d2a07c',self.linen,step(0,.51,k)))
            m.hoop((17.5*i,0,94.11),(5.27,5.42),.122,'e6c4a1',16,5)
        m.set(h)
        if not self.lod or getattr(self,"articulated",False):
            self.fingers(i,s,h)
            return
        # Lighter one-piece fingers on the townsfolk.
        for j,(dy,l) in enumerate([(-2.34,3.82),(-.86,4.43),(.64,4.27),(2.06,3.22)]):
            m.tube([(19.46*i,-3.08+dy,61.39),(19.21*i,-3.36+dy,59.71),(18.72*i,-3.58+dy,59.51-l*.63),(17.77*i,-3.73+dy,59.51-l),(17.46*i,-3.79+dy,59.34-l)],
                  [1.12,1.03,.95,.72,.18],self.skin,n=7,paint=lambda p,t,k:pigment(self.skin,'f08c66',.41*step(.56,.96,k)))
        m.tube([(18.61*i,-4.88,63.62),(17.85*i,-5.48,62.45),(17.17*i,-6.46,60.85),(16.93*i,-6.46,59.31),(16.99*i,-6.46,58.94)],
             [1.06,1.38,1.26,.85,.12],self.skin,n=8,res=2)

    def fingers(self,side,s,hand):
        m=self.main
        # The underside is rosy, the back of the distal joint catches a
        # thin oval highlight. Keep the heel flush with the palm when bent.
        for j,(finger,dy,length) in enumerate(DIGITS):
            bone=finger+s
            tip=finger+'Tip'+s
            mid=59.6-length*.491
            end=59.43-length
            def weights(v):
                if v.z>59.034:
                    return blend_weight(hand,bone,step(61.091,59.071,v.z))
                return blend_weight(bone,tip,step(mid+1.276,mid-1.064,v.z))
            def skin(p,t,k):
                warm=.117+.205*step(.53,.96,k)+.139*step(19.04,17.51,p.x*side)
                warm+=.187*exp(-((k-.49)/.096)**2)+.192*step(.196,.0,k)
                return pigment(self.skin,'f38463',warm)
            m.set(weights)
            w=(1.014,.987,.97,.856)[j]
            q=[(19.47,-3.07,61.34),(19.344,-3.211,60.345),(19.286,-3.282,59.461),
               (18.989,-3.415,mid+.45),(18.829,-3.489,mid-.053),
               (18.343,-3.646,end+1.136),(17.979,-3.735,end+.547),
               (17.765,-3.798,end+.25),(17.635,-3.811,end)]
            m.tube([(x*side,y+dy,z) for x,y,z in q],[r*w for r in [1.08,1.034,.939,.859,.864,.817,.763,.571,.159]],
                   self.skin,n=11 if self.lod else 15,ratio=.952,paint=skin,res=2)
            m.set(tip)
            p=((18.325+.675*w)*side,-3.689+dy,end+1.049)
            m.orb(p,(.169,.514*w,.673*w),'ffd5b1',10,6,rot=(.04,.459*side,.081*side),
                  grad=lambda v,t,a:pigment('f79679','ffe7ce',.56-.386*sin(a)))
        root='Thumb'+s
        tip='ThumbTip'+s
        def weight(p):
            if p.z>62.546: return blend_weight(hand,root,step(64.594,62.603,p.z))
            return blend_weight(root,tip,step(62.535,60.51,p.z))
        m.set(weight)
        m.tube([(19.02*side,-3.761,64.528),(18.773*side,-4.316,64.109),(18.411*side,-4.874,63.513),
                (17.956*side,-5.453,62.522),(17.501*side,-6.143,61.521),
                (17.081*side,-6.583,60.768),(16.853*side,-6.739,59.788),
                (16.769*side,-6.806,59.327),(16.74*side,-6.834,58.989),(16.732*side,-6.851,58.813)],
             [.586,1.083,1.307,1.282,1.167,1.161,1.047,.914,.586,.201],self.skin,
             n=12 if self.lod else 17,res=2,paint=lambda v,t,k:pigment(self.skin,'f77c59',
                 .081+.272*step(.583,.879,k)+.238*exp(-((k-.461)/.096)**2)))
        m.set(tip)
        m.orb((17.351*side,-7.626,59.996),(.706,.276,.787),'ffc69b',13,7,(-.227,.213*side,.452*side),
              grad=lambda v,t,a:pigment('f6a286','ffe8d4',.553-.413*sin(a)))
        m.set(hand)

    def trousers(self):
        m=self.main
        lines=self.strands
        met=self.metal
        m.set('Pelvis')
        m.rings([(66,11.85,7.63),(68,14.21,9.16),(71.97,15.36,10.32),(76.,14.99,9.97),(80.13,13.87,9.44),(82.21,13.32,9.27)],
            self.clothes,22,power=.79)
        for i in (-1,1):
            s='R' if i<0 else 'L'
            a,b,f,t='Thigh'+s,'Calf'+s,'Foot'+s,'Toe'+s
            def leg(p):
                if p.z>62: return blend_weight(a,'Pelvis',step(65,75,p.z))
                if p.z<17: return blend_weight(f,b,step(5,12,p.z))
                return blend_weight(b,a,step(36,44.5,p.z))
            m.set(leg)
            m.rings([(10.,2.69,2.83,7.3*i),(17.26,2.96,3.31,7.3*i,.13),(24.5,3.78,4.47,7.26*i,.49),(30.3,4.17,4.91,7.22*i,.36),
                (36.21,3.93,4.35,7.21*i,-.43),(39.81,4.57,4.83,7.21*i,-.73),(41.67,4.63,4.96,7.2*i,-.81),(44.36,4.77,5.1,7.2*i,-.44),
                (51.27,5.38,5.76,7.16*i,-.08),(59.7,6.33,6.62,7.13*i,.03),(67.6,6.76,7.49,7.1*i,.16)],
                self.skin,13,smooth=2,paint=lambda p,t,k:pigment(self.skin,self.shade,.32*exp(-((p.z-40.35)/2.89)**2)+.3*step(50,55,p.z)+.14*step(24,17,p.z)))
            m.rings([(52.85,6.61,7.64,7.21*i,.01),(56.3,7.43,8.61,7.14*i,.08),(61.14,7.69,8.91,7.22*i,.03),(66.86,8.18,9.79,7.22*i,.06),(71.22,8.26,9.73,7.12*i,.02),(76.2,7.5,9.08,7.08*i,.02),(78.46,6.56,8.33,7.11*i,.03)],
                self.clothes,18,power=.83,paint=lambda p,t,k:pigment(self.clothes,'192e40',.12+.1*cos(6*t+k*2.7)+.1*step(.28,.09,k)))
            m.set(a)
            m.rings([(52.44,6.41,7.66,7.24*i,.08),(52.61,7.49,8.36,7.29*i,.17),(54.12,7.58,8.64,7.31*i,.14),(56.32,7.65,8.76,7.32*i,.02),(56.85,7.38,8.55,7.24*i,.06)],
                self.cuff,18,power=.82,paint=lambda p,t,k:pigment(self.clothes,self.cuff,.25+.72*step(.06,.6,k)))
            lines.set(a)
            lines.hoop((7.27*i,.08,55.71),(7.64,8.74),.13,self.seam,20,4)
            lines.set(leg)
            lines.tube([(14.81*i,0,56.71),(15.15*i,0,63),(15.49*i,0,69),(15.35*i,0,74),(14.04*i,0,79)],.127,self.cuff,5,2)
            m.set('Pelvis')
            pocket=[[(i*5.92,10.43,67.96),(i*8.73,9.68,68.72),(i*12.46,7.81,70.27)],
              [(i*4.76,10.76,73.2),(i*8.21,10.36,73.63),(i*12.9,7.93,74.6)],
              [(i*4.79,10.33,76.26),(i*8.67,9.62,76.52),(i*12.78,7.86,77.44)]]
            self.folds.set('Pelvis').cloth(pocket,pigment(self.clothes,self.cuff,.26),reverse=True)
            lines.set('Pelvis').tube(pocket[-1],.15,self.seam,n=5,res=2)
            m.set(b)
            m.rings([(10.7,3.1,3.2,7.3*i,.16),(13.72,3.54,3.73,7.3*i,.11),(14.26,3.67,3.93,7.32*i,.22),(17.46,3.61,4.,7.31*i,.16),(20.86,3.96,4.4,7.28*i,.31),(21.4,4.26,4.69,7.28*i,.32),(22.71,4.16,4.76,7.31*i,.33),(23.27,3.73,4.37,7.32*i,.37)],self.linen,14)
            for z,w in [(20.34,.35),(19.14,.21)]: m.hoop((7.28*i,.25,z),(3.97,4.39),w,self.coat,14,5)
            def sole(p): return blend_weight(f,t,step(-6.,-12.4,p.y))
            m.set(sole)
            # Curved shoe lasts, broad toe, dark layered leather outsoles.
            def last(p,t,k):
                p.x+=i*.48*max(cos(t),0)
                p.x=mix(7.3*i,p.x,1+.19*cos(t))
                p.z+=.94*step(-10.2,-15.1,p.y)
                return p
            m.rings([(.09,4.67,9.74,7.3*i,-4.4),(.49,5.19,10.26,7.3*i,-4.4),(1.73,5.25,10.36,7.3*i,-4.4),(2.33,5.26,10.37,7.3*i,-4.4),(2.74,5.11,10.26,7.3*i,-4.4)],
                self.sole,18,power=.79,warp=last,paint=lambda p,t,k:pigment(self.sole,'e99c54',.78*step(.49,.78,k)))
            m.rings([(2.53,5.07,10.21,7.3*i,-4.4),(3.41,5.14,10.32,7.3*i,-4.37),(5.46,4.97,10.07,7.3*i,-4.07),
                    (6.54,4.86,8.78,7.3*i,-3.14),(7.66,4.73,6.71,7.3*i,-1.59),(10.2,4.45,5.14,7.3*i,-.36),(13.8,4.26,4.54,7.3*i,.04)],
                 self.shoe,18,smooth=2,power=.88,warp=last,paint=lambda p,t,k:pigment(self.sole,self.shoe,.41+.58*sin(k*2.49)))
            m.set(f)
            m.rings([(11.79,4.42,4.71,7.3*i),(12.12,4.81,5.16,7.3*i),(14.41,4.76,5.08,7.3*i),(14.72,4.49,4.87,7.3*i)],self.belt,14)
            m.hoop((7.3*i,0,14.27),(4.68,5.07),.16,'df8c49',14,5)
            met.set(f)
            lines.set(f)
            for j,(z,y) in enumerate([(8.,-8.29),(9.32,-6.59),(10.74,-5.66)]):
                for d in (-1,1):
                    met.orb((7.3*i+2.22*d,y+1.09,z),.43,'dc9446',7,4)
                m.tube([(7.3*i-2.28,y+1.01,z),(7.3*i,y-.16,z+.45),(7.3*i+2.28,y+1.04,z+.23)],.214,'f5c586',n=5,res=2)
            m.box((7.27*i,4.73,14.76),(1.97,1.21,3.89),self.shoe,edge=.32)
    def accessory(self):
        m=self.main
        line=self.strands
        met=self.metal
        # Cross-body satchel. Its back remains readable in a follow shot.
        m.set(self.body_weight)
        path=[(-14.42,6.01,79.32),(-14.98,-.63,79.29),(-13.32,-5.96,79.97),(-10.31,-8.61,81.7),(-6.97,-10.81,85.36),(-2.16,-11.94,90.61),(2.29,-11.76,95.71),(6.31,-10.82,100.21),(9.94,-8.31,104.62),(11.73,-5.29,108.71),(12.07,-.33,110.65),(11.83,4.1,109.56),(9.35,7.41,106.02),(5.41,9.35,100.51),(.73,10.11,94.61),(-5.07,10.17,89.17),(-10.81,8.41,84.51),(-14.41,6.24,80.64)]
        from tailoring import satchel_strap
        satchel_strap(self,path)
        m.set('Pouch')
        # Slant the bag to rest behind the right hip.
        def local(mesh):
            return mesh.set('Pouch').transform((-13.12,11.14,76.56),(.02,-.21,.58))
        local(m)
        m.orb((0,0,0),(9.51,4.32,7.75),'8e4c2c',16,8,power=.48,tilt=.47)
        m.orb((0,.51,-.45),(9.11,4.37,6.93),'c2763c',16,8,power=.49,tilt=.46)
        m.orb((0,1.63,3.41),(9.41,4.37,4.32),'af6133',16,8,power=.41,tilt=.45)
        m.orb((0,5.67,1.1),(1.71,.58,3.98),'753722',10,6,power=.51,tilt=.53)
        local(met)
        self.stud(met,(0,6.27,-.44),.93,'f4bb54',True)
        local(line)
        line.tube([(-8.04,4.99,.57),(-6.5,5.61,.28),(-3.48,5.86,.1),(3.77,5.86,.13),(6.92,5.55,.31),(8.01,4.91,.67)],.106,'efaf5a',n=5,res=2)
        for mesh in (line,met,m): mesh.transform()

if __name__=='__main__':
    Figure().build()
