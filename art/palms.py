"""A continuous arm for close-ups. Units are centimetres in the artist's pose.

Set up four connected knuckle openings and a radial opening for the thumb.
The control surface is closed (including under the sleeve). All interpolated
vertices inherit a partition of their neighbours' bone weights. The little
nail plates conform to the last joint, including its bend and taper.
"""
from atelier import *
from mathutils.bvhtree import BVHTree

def average(values):
    return sum(values, V((0,0,0))) / len(values)

def edge(a,b):
    return (a,b) if a<b else (b,a)

class Shell:
    def __init__(self):
        self.p=[]
        self.links=[]
        self.color=[]
        self.faces=[]
        self.plates=[]
    def point(self,p,c,links):
        self.p.append(V(p))
        self.links.append(links if isinstance(links,dict) else {links:1.})
        self.color.append(V(rgb(c)))
        return len(self.p)-1
    def join(self,lo,hi,skip=()):
        assert len(lo)==len(hi)
        for i in range(len(lo)):
            if i in skip:continue
            j=(i+1)%len(lo)
            self.faces.append((lo[i],lo[j],hi[j],hi[i]))
    def smooth(self):
        # One Catmull-Clark step. Keep face adjacency for the nail patches.
        faces=self.faces
        tris={}
        around=[[] for _ in self.p]
        near=[[] for _ in self.p]
        for i,f in enumerate(faces):
            for x,y in zip(f,f[1:]+f[:1]):
                around[x].append(i)
                a=tris.setdefault(edge(x,y),{})
                assert x not in a and x!=y
                a[x]=i
                near[x].append(y)
        assert all(len(v)==2 for v in tris.values())
        assert len(self.p)-len(tris)+len(faces)==2
        assert all(len(links)>=3 for links in near)
        centers=[]
        for f in faces:
            centers.append(self.between(f))
        seams={}
        for e,adj in tris.items():
            seams[e]=self.between(list(e)+[centers[i] for i in adj.values()])
        nxt=[]
        for i,vv in enumerate(near):
            # R is the mean of edge midpoints, F of incident face centres.
            p=self.p[i]
            F=average([self.p[centers[k]] for k in around[i]])
            R=(p+average([self.p[k] for k in vv]))*.5
            n=len(vv)
            nxt.append((F+2*R+(n-3)*p)/n)
        self.p[:len(nxt)]=nxt
        self.faces=[]
        self.origin=[]
        for i,f in enumerate(faces):
            for k,id in enumerate(f):
                right=seams[edge(id,f[(k+1)%len(f)])]
                left=seams[edge(f[k-1],id)]
                self.faces.append((id,right,centers[i],left))
                self.origin.append(i)
    def between(self,ids):
        w=defaultdict(float)
        for i in ids:
            for k,x in self.links[i].items():w[k]+=x/len(ids)
        return self.point(average([self.p[i] for i in ids]),
                          average([self.color[i] for i in ids]),w)
    def check(self):
        # Adjacent triangles share a point by construction. Other pairs
        # should not overlap at rest between the four fingers or the thumb.
        triangles=[(f[0],f[i],f[i+1]) for f in self.faces for i in range(1,len(f)-1)]
        volume=BVHTree.FromPolygons(self.p,triangles,all_triangles=True)
        for i,j in volume.overlap(volume):
            if i<j:
                assert set(triangles[i]).intersection(triangles[j]),(i,j)
    def export(self,m,side):
        start=len(m.v)
        def hand(p):
            return (p.x*side,p.y,p.z)
        for p,tint,w in zip(self.p,self.color,self.links):
            links={k:v for k,v in w.items() if v>.00008}
            assert len(links)<=4 and abs(sum(links.values())-1.)<.001
            m.pt(hand(p),tint,bone=links)
        for f in self.faces:
            m.face(*(start+j for j in (reversed(f) if side<0 else f)))
        for a,b,bone,center,normal,along,width,length in self.plates:
            patch=[f for f,s in zip(self.faces,self.origin) if a<=s<b]
            bvh=BVHTree.FromPolygons(self.p,patch)
            across=along.cross(normal).normalized()
            tip=normal.cross(across).normalized()
            m.set(bone)
            def plate(u,v,r):
                pos=center+across*u*width+tip*v*length
                hit,n,index,dist=bvh.ray_cast(pos+normal*2.9,-normal,5.5)
                assert hit is not None,(bone,tuple(pos),u,v)
                tint=pigment('faac96','ffe5d2',clamp(.529+.193*v+.27*step(.87,.0,r)+.232*step(.73,.87,v)))
                # The very edge sits just inside the cuticle.
                rise=.059-.061*r*r+.016*step(.82,.9,v)
                return m.pt(hand(hit+n*rise),tint)
            cap=plate(0,0,0)
            n=14
            for t in (.413,.727,.922,1.):
                row=[plate(signpow(cos(j*TAU/n),.819)*t,signpow(sin(j*TAU/n),.834)*t,t) for j in range(n)]
                if t<.5:
                    for i in range(n):
                        l,r=row[i],row[(i+1)%n]
                        m.face(cap,l,r) if side>0 else m.face(cap,r,l)
                else:
                    m.bridge(prev,row,flip=side>0)
                prev=row
        return start

def build(o,side,suffix,digits,end):
    q=Shell()
    hand,fore,arm=['Hand'+suffix,'Fore'+suffix,'Arm'+suffix]
    def wb(a,b,t):
        return {a:1.-t,b:t}
    def weight(z):
        if z<72.:
            return wb(hand,fore,step(62.896,68.482,z))
        return wb(fore,arm,step(81.7,88.7,z))
    def color(x,z):
        warm=.191*exp(-((z-84.)/2.4)**2)+.16*step(89.,94.,z)
        warm+=.071*exp(-((z-65.61)/.89)**2)
        warm+=.123*exp(-((z-60.)/1.29)**2)
        warm+=.097*exp(-((z-62.97)/2.21)**2)*step(18.78,17.,x)
        return pigment(o.skin,o.shade,warm)

    # The left side of the control ring is the palmar side, with a
    # softer heel below the thumb. Slot one index through each knuckle.
    y=[-6.43,-5.71,-4.86,-4.07,-3.259,-2.495,-1.691,-1.003,-.202]
    heights=[59.87,59.72,59.96,59.48,59.78,59.61,59.91,60.12,60.48]
    broad=[1.098,1.553,1.51,1.703,1.609,1.657,1.42,1.378,.93]
    low=[None]*20
    centers=[]
    for j in range(9):
        for sign in (-1,1):
            x=19.346+sign*broad[j]-.115*((j-3.42)/4.731)**2
            z=heights[j]+(.122 if sign<0 else 0.)
            low[(sign*(j+1))%20]=q.point((x,y[j],z),color(x,z),hand)
        if j%2==0:
            yy=y[j]+(-.212 if j==0 else .244 if j==8 else 0.)
            z=heights[j]-.261+.287*float(0<j<8)
            x=19.24
            centers.append(q.point((x,yy,z),pigment(o.skin,o.shade,.235),hand))
    low[0]=centers[0]
    low[10]=centers[-1]
    for j in range(9):
        names=[digits[n][0]+suffix for n in range(4) if 2*n<=j<=2*n+2]
        pts=[low[j+1],low[-j-1]]
        if j%2==0:pts.append(centers[j//2])
        for id in pts:
            p=q.p[id]
            t=clamp(.5+(60.025-p.z)/2.48,.219,.72)
            q.links[id]={hand:1.-t,**{name:t/len(names) for name in names}}
    profile=[
        (60.93,2.01,3.332,19.26,-3.176),
        (61.67,2.187,3.369,19.262,-3.046),
        (62.08,2.348,3.336,19.234,-2.94),
        (63.18,2.461,3.239,19.21,-2.682),
        (64.307,2.44,2.902,19.207,-2.492),
        (65.299,2.361,2.668,19.229,-2.388),
        (65.96,2.309,2.56,19.224,-2.314),
        (66.764,2.361,2.545,19.205,-2.226),
        (67.824,2.402,2.56,19.2,-2.098),
        (69,2.504,2.61,19.18,-1.91),
        (76.18,3.32,3.537,18.96,-.21),(81.31,3.625,3.714,18.74,.39),(84.3,3.277,3.51,18.48,.86),
        (86.12,3.313,3.56,18.16,.75),(89.6,3.666,3.77,17.61,.28),(97.76,3.974,4.089,15.72,.1),
        (103.7,3.68,3.739,14.23,.1)]
    shell=[low]
    for k,(z,rx,ry,cx,cy) in enumerate(profile):
        if z>end:break
        row=[]
        for i in range(20):
            if i in (18,19) and k in (3,4):
                row.append(-1)
                continue
            angle=TAU*i/20
            box=.86+.14*step(62.51,65.93,z)
            x=cx+rx*signpow(sin(angle),box)
            yy=cy-ry*signpow(cos(angle),box)
            if k<=1:
                edgept=q.p[low[i]]
                blend=(.62,.317)[k]
                yy=mix(yy,edgept.y,blend)
                x=mix(x,edgept.x,blend*.633)
            if k<=2 and i in (17,18,19):
                x+=(.245,.363,.217)[k]
                yy+=(.375,.435,.3)[k]
            if k<=1 and i==0:yy+=.153
            if 1<=k<=5 and i==0:x+=.147
            if 1<=k<=5 and i==17:yy+=.124
            row.append(q.point((x,yy,z),color(x,z),weight(z)))
        q.join(shell[-1],row,(17,18,19) if 3<=k<=5 else ())
        shell.append(row)
    q.faces.append(tuple(shell[-1]))
    for j,(name,dy,length) in enumerate(digits):
        i=2*j+1
        top=[centers[j],low[i],low[i+1],low[i+2],centers[j+1],low[-i-2],low[-i-1],low[-i]]
        root=name+suffix
        tip=name+'Tip'+suffix
        mid=59.6-.491*length
        bottom=59.43-length
        w=(1.01,.989,.957,.847)[j]
        # Two deforming knuckles. Roll the pad into the fingertip with
        # its own half-circle of loops to keep the silhouette on a grip.
        start=len(q.faces)
        rows=[
            (19.29,-3.303,59.294+.215*(j==3),1.204,.822),
            (19.046,-3.427,mid+.629,1.064,.812),
            (18.881,-3.49,mid+.112,1.017,.814),
            (18.728,-3.526,mid-.323,1.014,.813),
            (18.48,-3.613,bottom+1.228,.94,.769),
            (18.186,-3.69,bottom+.74,.893,.758),
            (17.977,-3.746,bottom+.438,.787,.654),
            (17.814,-3.79,bottom+.128,.572,.493),
            (17.712,-3.82,bottom-.011,.332,.267)]
        for k,(cx,cy,z,rx,ry) in enumerate(rows):
            if length<3.9 and k==3: z=mix(rows[2][2],rows[4][2],.518)
            row=[]
            for i in range(8):
                a=TAU*i/8
                x=cx+rx*w*sin(a)
                yy=cy+dy-ry*w*cos(a)+.113*(j==3)-.031*(j==2)
                zz=z-.067*step(.0,6.,k)*sin(a)
                base=clamp(.5+(zz-60.025)/2.48)
                distal=clamp(.5+(mid-zz)/2.235)
                links={hand:base,root:1.-base-distal,tip:distal}
                blush=.081+.242*step(3.,7.,k)+.136*step(19.04,17.51,x)+.113*exp(-((k-2.11)/.933)**2)
                row.append(q.point((x,yy,zz),pigment(o.skin,'f18772',blush),links))
            q.join(row,top)
            top=row
        q.faces.append(tuple(reversed(top)))
        q.plates.append((start,len(q.faces),tip,V((18.329,-3.68+dy+.113*(j==3)-.031*(j==2),bottom+.981)),
                         V((.867,0.,-.497)).normalized(),V((-.517,-.101,-.84)),.397*w,.552*w))

    # Four corners of the thumb saddle, wound around the outward ray.
    # Two free loops turn almost ninety degrees into the opposing thumb.
    root,tip='Thumb'+suffix,'ThumbTip'+suffix
    border=[shell[3][i] for i in (17,18,19,0)]+[shell[k][0] for k in (4,5,6)]
    border+=[shell[6][i] for i in (19,18,17)]+[shell[k][17] for k in (5,4)]
    start=len(q.faces)
    shaft=[V(p) for p in [
        (17.421,-6.062,63.158),(17.166,-6.531,62.432),(17.028,-6.753,61.657),
        (16.956,-6.826,60.929),(16.891,-6.845,60.363),(16.829,-6.86,59.906),
        (16.764,-6.843,59.38),(16.738,-6.872,59.061),(16.73,-6.881,58.822),
        (16.71,-6.873,58.736)]]
    for j,(center,radius) in enumerate(zip(shaft,[1.243,1.197,1.145,1.167,1.168,1.106,.992,.81,.499,.203])):
        row=[]
        axis=(shaft[min(j+1,len(shaft)-1)]-(shaft[j-1] if j else V((18.52,-4.51,63.34)))).normalized()
        towards=V((.878,-.446,0.)).lerp(V((.467,-.869,.043)),step(.0,4.3,j))
        u=(towards-axis*towards.dot(axis)).normalized()
        v=axis.cross(u).normalized()
        for i in range(12):
            a=TAU*i/12.-pi*.75
            p=center+(u*cos(a)+v*sin(a))*radius
            if p.z>=62.005:
                links=wb(hand,root,step(64.238,62.612,p.z))
            else:
                links=wb(root,tip,step(62.487,60.967,p.z))
            rosy=.071+.283*step(3.,7.,j)+.141*exp(-((j-2.3)/.914)**2)
            row.append(q.point(p,pigment(o.skin,'f8765e',rosy),links))
        q.join(border,row)
        border=row
    q.faces.append(tuple(border))
    q.plates.append((start,len(q.faces),tip,V((16.805,-6.808,59.939)),
                     V((.454,-.878,-.146)).normalized(),V((-.126,-.119,-.981)),.627,.722))
    q.smooth()
    q.check()
    q.export(o.main,side)
