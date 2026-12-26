"""Two continuous, skinned hands for fitting the windbell.

Work in centimetres in the plane of the clapper. +Y up, +Z towards us.
Origins are the centre of the enamel blossom and the pinch on the paper.
The arms use the same closed knuckle construction as the full figure.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from atelier import *
from palms import Shell, average

def plane(p):
    return V((p[0],-p[2],p[1]))

def ortho(axis,aim):
    return (axis-axis.dot(aim)*aim).normalized()

skin='ffce9e'
apple='eb664e'
vanilla='ffedcb'
bead='fba125'
pin='ffd271'

class Peal:
    def __init__(self,coin):
        self.coin=coin
        self.side=1 if coin else -1
        self.name='Coin' if coin else 'Slip'
        self.joints=[]
        self.obj=Model(self.name+'Palm','Bloom')
        self.shell=Shell()
        self.wrist=V((-14.493,-8.02,1.047) if coin else (-8.846,-8.521,2.88))
        self.top=V((-11.321,-3.223,-2.671) if coin else (-5.254,-3.988,.021))
        self.f=(self.top-self.wrist).normalized()
        self.u=ortho(V((.586,-.871,-.305) if coin else (.642,-.817,.212)),self.f)
        self.n=self.u.cross(self.f).normalized()
        self.direction=V((.469,.746,-.472) if coin else (.587,.673,-.456)).normalized()
        self.rotation=ortho(self.u,self.direction)
        self.sky=self.rotation.cross(self.direction)
        self.dist=(self.top-self.wrist).length
        self.elbow=self.wrist-self.direction*20.62
        self.joint('Arm','',self.elbow-self.direction*19.)
        self.joint('Fore','Arm',self.elbow)
        self.joint('Wrist','Fore',self.wrist)
        self.surface()
        self.cuff()
    def joint(self,name,parent,point):
        pos=V(point)
        pos.x*=self.side
        self.joints.append((name,parent,plane(pos)))
    def wrinkle(self,angle,t):
        v=.159*exp(-((t+19.64)/2.619)**2)+.11*exp(-((t+.18)/.918)**2)
        v+=.176*exp(-((t-5.946)/1.954)**2)+.043+.063*cos(angle+.83)
        return pigment(skin,'e6724f',v)
    def arm(self,t):
        return self.wrist+self.direction*t+self.sky*(-1.153*step(-17.,-31.,t))+self.rotation*(.629*step(-4.,-18.,t))
    def palm(self,t):
        k=step(-3.419,2.04,t)
        return self.arm(t).lerp(self.wrist+self.f*t,k)
    def filament(self,start,points,thick,knuckle,across):
        """Transport the surface at each basal opening up to a rounded tip."""
        points=[V(p) for p in points]
        q=self.shell
        count=len(start)
        root=average([q.p[k] for k in start])
        thumb=knuckle=='Thumb'
        radius=thick[-1]
        end=points[-1]
        along=(end-points[-2]).normalized()
        for a in [.391,.756,1.099,1.398]:
            points.append(end+along*(radius*sin(a)))
            thick.append(radius*cos(a))
        self.joint(knuckle,'Wrist',root)
        mid=points[2]
        self.joint(knuckle+'Tip',knuckle,mid)
        before=len(q.faces)
        row=start
        outward=V(across)
        for i,(p,r) in enumerate(zip(points,thick)):
            aim=(points[min(i+1,len(points)-1)]-(root if i==0 else points[i-1])).normalized()
            if i==0:
                # Fit a circle to the rim of the saddle without twisting
                # the skin across the web between the fingers.
                primary=ortho(q.p[start[0]]-root,aim)
                secondary=aim.cross(primary)
                errors=V((.0,.0))
                for j,id in enumerate(start):
                    d=q.p[id]-root
                    a=TAU*j/count
                    errors+=V((cos(a)*d.dot(primary)+sin(a)*d.dot(secondary),cos(a)*d.dot(secondary)-sin(a)*d.dot(primary)))
                phase=atan2(errors.y,errors.x)
                u=primary*cos(phase)+secondary*sin(phase)
            u=ortho(u,aim)
            v=aim.cross(u)
            nxt=[]
            for j in range(count):
                a=j*TAU/count
                w=u*cos(a)+v*sin(a)
                col=pigment(skin,'f4705a',.134+.088*exp(-((i-1.83)/.675)**2)+.191*step(2.,5.,i)+.063*w.dot(outward))
                growth=step(-1.,.623,i)
                bend=step(1.21,2.86,i)
                links={'Wrist':1.-growth,knuckle:growth*(1.-bend),knuckle+'Tip':growth*bend}
                nxt.append(q.point(p+w*r,col,links))
            q.join(row,nxt)
            row=nxt
        q.faces.append(tuple(row))
        normal=ortho(outward,along)
        nail=end-along*radius*.567
        q.plates.append((before,len(q.faces),knuckle+'Tip',nail,normal,along,radius*.54,radius*.65))
    def surface(self):
        q=self.shell
        # Twenty samples around the oval. Indices 18,19,0,1 are the
        # outside of the radial edge. The thumb grows out of this rim.
        rings=[]
        rows=[(-26.,3.63,3.475),(-22.,3.431,3.277),(-19.7,3.284,3.1),(-17.32,3.4,3.21),
              (-13.66,3.377,3.29),(-8.949,2.979,2.822),(-4.612,2.656,2.273),
              (-3.46,2.432,2.017),(-2.419,2.429,1.894),(-.547,2.48,1.789),
              (.13,2.483,1.762),(1.447,2.795,1.896),(2.36,3.07,2.041),
              (3.405,3.289,2.084),(4.488,3.45,1.977),(5.197,3.454,1.694)]
        offset=3 if self.coin else 2
        low=10
        hi=13
        for j,(t,rx,ry) in enumerate(rows):
            k=step(-3.,1.247,t)
            if t>0:t*=self.dist/6.897
            bone=step(-21.897,-18.64,t)
            hand=step(-2.31,1.19,t)
            links={'Arm':1.-bone,'Fore':bone-hand,'Wrist':hand}
            center=self.palm(t)
            u=self.rotation.lerp(self.u,k).normalized()
            n=self.sky.lerp(self.n,k).normalized()
            ring=[]
            for i in range(20):
                a=TAU*i/20
                cu=-cos(a)
                cv=sin(a)
                if t>1.:
                    cu=mix(cu,min(max(((i if i<=10 else 20-i)-5)*.25,-1),1),step(2.2,5.8,t)*.89)
                    cv=signpow(cv,1.-.513*step(.43,5.,t))
                p=center+u*cu*rx+n*cv*ry
                p+=n*(step(4.84,1.96,t)*step(-.77,1.786,t)*step(.2,-.785,cu)*.719)
                ring.append(q.point(p,self.wrinkle(a,t),links))
            if rings:q.join(rings[-1],ring,[(j+offset)%20 for j in [18,19,0,1]] if low<j<=hi else ())
            else:q.faces.append(tuple(reversed(ring)))
            rings.append(ring)
        # Four shared interdigital webs.
        edge=[None]*20
        hubs=[]
        for i in range(9):
            h=(i-4)*.788
            z=(.0,.068,.343,.423,.276,.086,.164,-.128,-.857)[i]
            center=self.top+self.u*h+self.f*z
            for s in [-1,1]:
                p=center+self.n*s*(1.356-.278*(h/3.2)**2)
                names=['Finger'+str(j) for j in range(4) if 2*j<=i<=2*j+2]
                w=.398 if i%2 else .264
                links={'Wrist':1.-w,**{name:w/len(names) for name in names}}
                edge[(s*(i+1))%20]=q.point(p,pigment(skin,apple,.18),links)
            if i%2==0:
                hpoint=center+self.u*(-.29 if i==0 else .234 if i==8 else 0.)+self.f*(.174 if i%8==0 else -.413)
                hubs.append(q.point(hpoint,pigment(skin,apple,.228),'Wrist'))
        edge[0]=hubs[0]
        edge[10]=hubs[-1]
        q.join(rings[-1],edge)
        for j,points in enumerate(self.fingers()):
            k=j*2+1
            opening=[hubs[j],edge[k],edge[k+1],edge[k+2],hubs[j+1],edge[-k-2],edge[-k-1],edge[-k]]
            size=[1.,.981,.933,.842][j]
            self.filament(opening,points,[r*size for r in [.836,.851,.851,.796,.763]],'Finger'+str(j),(.09,.12,-1.))
        start=[rings[low][(i+offset)%20] for i in (18,19,0,1)]
        start+=[rings[j][(2+offset)%20] for j in range(low,hi)]
        start+=[rings[hi][(i+offset)%20] for i in (2,1,0,19)]
        start+=[rings[j][(18+offset)%20] for j in range(hi,low,-1)]
        self.filament(start,self.thumb(),[1.362,1.18,1.103,1.084,1.02],'Thumb',(.11,-.21,1.))
        # Remove the six unused control points inside the thumb socket.
        live=sorted({j for face in q.faces for j in face})
        indices={old:j for j,old in enumerate(live)}
        q.p=[q.p[j] for j in live]
        q.links=[q.links[j] for j in live]
        q.color=[q.color[j] for j in live]
        q.faces=[tuple(indices[i] for i in face) for face in q.faces]
        q.smooth()
        q.check()
        self.fit()
        q.export(self.obj,self.side)
    def fingers(self):
        if self.coin:
            return [
                [(-12.816,-1.027,-2.526),(-11.51,-.273,-3.737),(-10.492,.177,-4.299),(-8.9,.537,-4.437),(-7.137,.545,-3.875)],
                [(-11.496,-2.355,-3.296),(-10.828,-1.967,-4.52),(-9.464,-1.556,-4.812),(-7.76,-1.346,-4.608),(-6.124,-1.292,-3.848)],
                [(-10.64,-3.812,-4.163),(-9.671,-3.519,-4.767),(-8.372,-3.273,-4.977),(-6.969,-3.237,-4.713),(-5.982,-3.184,-3.904)],
                [(-9.309,-5.54,-5.233),(-8.49,-5.51,-5.663),(-7.539,-5.012,-5.36),(-6.578,-4.984,-4.986),(-5.945,-4.918,-4.388)]]
        return [
            [(-6.521,-1.49,.072),(-5.261,-.482,-.646),(-3.996,.061,-1.223),(-2.361,.253,-1.22),(-.815,.328,-.701)],
            [(-5.263,-2.549,-.314),(-3.966,-2.076,-1.07),(-2.771,-1.926,-1.336),(-1.806,-2.286,-1.18),(-1.66,-2.732,-.478)],
            [(-4.006,-4.296,-.55),(-3.155,-4.21,-1.318),(-1.836,-4.313,-1.549),(-1.318,-4.465,-.911),(-1.652,-4.836,-.15)],
            [(-2.894,-6.509,.041),(-2.092,-6.794,-.771),(-1.363,-7.28,-.753),(-1.586,-7.938,.011),(-2.412,-8.057,.716)]]
    def thumb(self):
        return ([(-12.256,-4.441,3.232),(-11.31,-3.919,3.999),(-10.235,-3.421,4.699),(-8.671,-2.874,4.833),(-6.618,-2.218,4.147)] if self.coin else
            [(-7.746,-5.254,4.89),(-5.471,-3.534,4.856),(-3.805,-2.438,4.071),(-2.262,-1.289,2.514),(-.896,-.294,.999)])
    def fit(self):
        """The closed grip is the bind pose. Check the two contact pads
        after subdivision. Distances here are in centimetres."""
        q=self.shell
        for a,b,name,*_ in q.plates:
            if name not in ('ThumbTip','Finger0Tip'):continue
            ids={index for i,face in enumerate(q.faces) if a<=q.origin[i]<b for index in face}
            def gap(p):
                if self.coin:
                    # Annulus protecting the enamel, 8.31 cm major radius.
                    r=sqrt(p.x*p.x+p.y*p.y)
                    return sqrt((abs(p.z)-2.63)**2+(r-8.31)**2)-.84
                # Paper covers x=-1.1 to 8.9 with contact x=0.
                z=p.z if name=='ThumbTip' else -p.z
                return max(-1.1-p.x,p.x-8.9,z)
            g=min(gap(q.p[i]) for i in ids)
            print(self.name,name,'pad',round(g*10.,3),'mm')
            assert -.006<g<.047
    def cuff(self):
        m=self.obj
        def mirror(p):
            return V((self.side*p.x,p.y,p.z))
        X=mirror(self.rotation)
        Y=mirror(self.sky)
        F=mirror(self.direction)
        def here(d,x=0.,y=0.):
            return mirror(self.arm(-d))+X*x+Y*y
        # On her right wrist, the little bead from the stamp counter.
        if not self.coin:
            m.set('Fore')
            for t,k,tint in [(3.578,1.,'b53a31'),(3.181,.994,'e45539')]:
                m.hoop(here(t),(2.472*k,2.138*k),.165,tint,36,7,X,Y)
            v=X*.339+Y*.942
            m.orb(here(3.419)+v*2.244,(.673,.743,.688),bead,15,8,grad=lambda p,t,k:pigment('d85a19','ffe274',.58+.295*sin(k)))
            m.orb(here(3.343)+v*2.876,(.239,.249,.136),'ffefae',11,6)
            m.hoop(here(3.419)+v*2.263,.67,.058,pin,18,5,Y,F)
        # A small rolled hem, stitched twice, and raglan folds where
        # the sleeve disappears out of the first-person shot.
        m.set('Arm')
        rows=[(21.9,3.93),(21.58,4.212),(21.81,4.598),
              (22.215,4.618),(23.41,4.674),(23.89,4.611),(24.621,4.971),(25.372,5.544),
              (27.553,6.915),(30.331,7.258),(34.212,7.139),(39.,6.438),
              (43.,5.536),(47.,5.366),(52.,6.661),(61.,7.12),(78.,6.98)]
        # Pick up the same radial gathers as the full figure in tailoring.py.
        # Sweep the folds in the two oppositely handed local frames.
        U=X
        Vv=-F.cross(U)
        prev=None
        for t,r in curve(rows,3):
            p=here(t,1.076*step(23.,32.,t)+1.49*step(38.,52.,t),.51*step(24.,41.,t))
            k=(t-24.)/19.7
            depth=step(24.,27.4,t)*(1.-step(48.,62.,t))
            row=[]
            for i in range(42):
                a=TAU*i/42.
                j=a*self.side+.208+.296*k+.127*sin(2.*a+3.7*k)
                fold=(.48+.52*cos(7.*j+.243*sin(3.*a+6.*k)))**2*(1.-step(.13,.763,k))
                fold+=.74*(.5+.5*sin(j*9.-k*6.))**3*step(.312,.911,k)
                w=.437*sin(4.*a+.42*sin(k*7.1))+.194*cos(9.*a-4.1*k)-fold
                v=p+(U*sin(a)-Vv*cos(a))*(r+w*depth)+F*(depth*(.412*sin(7.*a)+.422*fold))
                shade=.328*step(.053,-.173,k)+.327*depth*fold+.044*cos(a*3.+k*.814)
                row.append(m.pt(v,pigment('fff1d6','b47756',shade)))
            if prev:m.bridge(prev,row)
            else:m.close(row,True)
            prev=row
        m.close(prev)
        for t,r in [(22.069,4.629),(23.76,4.67)]:
            m.hoop(here(t),r,.141,'fff8db',32,6,X,Y)
        def stitch(a,k):
            return here(22.58+k)+(X*cos(a)+Y*sin(a))*4.708
        for i in range(32):
            a=TAU*i/32
            m.line(stitch(a,.19),stitch(a+.079,.27),.064,'eab485',4)
    def export(self):
        self.obj.v=[tuple(plane(p)) for p in self.obj.v]
        self.obj.object(rig(self.name,self.joints))

if __name__=='__main__':
    begin()
    for coin in (True,False):
        Peal(coin).export()
    finish('actors/peal')
