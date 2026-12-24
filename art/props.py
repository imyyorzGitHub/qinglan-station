"""Shared joinery, ceramics and other hand-built objects in Qinglan."""
from atelier import *
from contextlib import contextmanager
from random import uniform as rnd, choice, random as coin
umber='60372b'
cedar='a75a36'
honey='cd7744'
oak='895039'
wood='b56e43'
soft='df9c54'
straw='eab458'
chestnut='693629'
steel='456264'
jade='247d76'
mint='53a997'
pine='226361'
dark='223c42'
milk='fff1ce'
lemon='ffbd33'
cream='f8db9b'
coral='e54b2f'
cherry='a52e25'
blue='49749b'
moss='659746'
leaves=['88ac41','709d42','407e42','9ebd47','3e875b']
blossom=['ffcea0','f88570','f14637','fff4dc','ffbb1d']
mortar='bba088'
rock=['b7987c','c29d7c','b49179','cfa67d','d8ba90','aa8b7c','aca28e']
brick=['c15734','b54a28','dd7543','cd5c28','bb5231','bd6435','ad4a32']
ceramic=['e78e46','d26e3b','cc5c32','b45b34','d87c44']
def between(a,b): return (V(a)+V(b))*.5

class Object:
    def __init__(self,name):
        self.name=name; self.layers={}
        self.matrix=Matrix.Identity(4)
    def __getattr__(self,s):
        if s not in self.layers:
            self.layers[s]=Model(self.name+'_'+s,s)
            self.layers[s].matrix=self.matrix
        return self.layers[s]
    @contextmanager
    def at(self,p=(0,0,0),angle=0.,size=1.):
        old=self.matrix
        r=Euler(angle if type(angle) in (tuple,list) else (0.,0.,angle)).to_matrix().to_4x4()
        matrix=Matrix.Translation(V(p))@r@Matrix.Diagonal((size,size,size,1.))
        self.matrix=self.matrix@matrix
        for m in self.layers.values(): m.matrix=self.matrix
        try:
            yield self
        finally:
            self.matrix=old
            for m in self.layers.values(): m.matrix=self.matrix
    def done(self):
        n=0
        for m in self.layers.values():
            if m.v: m.object()
            n+=sum(len(f)-2 for f in m.f)
        print(self.name,n)
def tension(m):
    # Stitch by position. The rigid wall is fastened along the whole width
    # and each point shared between canvas, hem and embroidery receives
    # exactly the same weight, including points on a neighbouring panel.
    for i,(_,y,z) in enumerate(m.v):
        k=clamp(-y/1.42)
        hem=step(-.43,-.678,z)
        m.c[i]=(*m.c[i][:3],1.-.109*k-.117*hem)

def timber(m,a,b,w,d,c,edge=0):
    a,b=V(a),V(b); v=b-a
    m.box((a+b)*.5,(w,d,v.length),c,Z.rotation_difference(v.normalized()),edge=edge)
def slat(m,p,d,c,axis=0,marks=2,h=.28):
    m.box(p,d,c)
    a=0 if axis==0 else 2
    b=2 if a==0 else 0
    for j in range(marks):
        v=V(p); v.y-=d[1]*.5+h*.4
        v[a]+=d[a]*rnd(-.28,.28)
        v[b]+=d[b]*rnd(-.33,.33)
        length=d[a]*rnd(.071,.34)
        dims=[h,h,h];dims[a]=length
        m.box(v,dims,shade(c,rnd(.7,.92) if coin()<.76 else rnd(1.14,1.28)))
def arch(m,x,y,z,r,b,col,n=16,deep=0):
    # In a wall facing -Y, springing line z and thickness b.
    pts=[]
    for i in range(n+1):
        a=pi*i/n
        pts.append((x+r*cos(a),y,z+(r if deep<=0 else deep)*sin(a)))
    m.tube(pts,b,col,6,axis=Y)
def half(m,x,y,z,r,col,n=20):
    m.close([m.pt((x+r*cos(pi*i/n),y,z+r*sin(pi*i/n)),col) for i in range(n+1)])
def circle(m,x,y,z,r,col,n=16,ry=None):
    ry=r if ry is None else ry
    m.close([m.pt((x+r*cos(TAU*i/n),y,z+ry*sin(TAU*i/n)),col) for i in range(n)])
def lantern(o,p,scale=1.):
    with o.at(p,0.,scale):
        o.Brass.line((0,0,-1),(0,-34,-1),2.2,dark)
        o.Brass.line((0,0,-19),(0,-23,-1),1.5,dark,6)
        o.Brass.hoop((0,-31,-7),5.3,1.3,steel,10,4,X,Z)
        o.Glow.rings([(-43,8,8,0,-31),(-22,12,12,0,-31)],'ffce69',6)
        o.Brass.rings([(-49,2.4,2.4,0,-31),(-46,4.5,4.5,0,-31),(-43,10,10,0,-31),(-41,10,10,0,-31)],dark,8)
        o.Brass.rings([(-23,14,14,0,-31),(-20,14,14,0,-31),(-14,6,6,0,-31),(-11,2,2,0,-31)],'436362',8)
        for j in range(6):
            a=j*TAU/6
            o.Brass.line((8*sin(a),-31-8*cos(a),-43),(12*sin(a),-31-12*cos(a),-21),.95,dark,4)
def rope(o,a,b,sag,w=1.,col=umber,flags=0):
    def path(k):
        v=V(a).lerp(V(b),k)
        return v-Z*(sag*4*k*(1-k))
    o.Furnish.tube([path(j/10) for j in range(11)],w,col,n=5)
    for j in range(flags):
        l=path((j+.12)/flags); r=path((j+.88)/flags)
        pt=(l+r)*.5
        size=min(47.,(r-l).length*1.52)
        m=o.Cloth
        tint=['dd4e2e','f8bd4d','f8eed2','45a99c','e8784f','ed9d42','82b455'][j%7]
        for side in range(2):
            m.paint(1.)
            u=m.pt(l,tint); v=m.pt(r,tint)
            m.paint(.47)
            i=m.pt(pt.lerp(l,.54)-Z*size*.58+Y*3.,shade(tint,1.06)); k=m.pt(pt.lerp(r,.54)-Z*size*.58+Y*3.,tint)
            m.paint(.08)
            t=m.pt(pt-Z*size+V((3,1.9,0)),shade(tint,.91))
            m.close([u,v,k,i],bool(side));m.close([i,k,t],bool(side))
            m.paint()
def sunflower(o,p,r,col='ffb821',face=V((0,-.78,.61)),petals=8):
    m=o.Leaves
    face=face.normalized()
    u=face.cross(X).normalized(); v=face.cross(u).normalized()
    # Bent two-sided petals with a raised centre.
    for j in range(petals):
        a=TAU*j/petals
        d=u*cos(a)+v*sin(a); tangent=-u*sin(a)+v*cos(a)
        w=2.46/petals
        p=V(p)
        pts=[p+d*r*.16,p+d*r*.67-tangent*r*w+face*r*.16,p+d*r*rnd(.91,1.19)+face*r*.19,p+d*r*.67+tangent*r*w+face*r*.12]
        m.close([m.pt(q,col) for q in pts])
    m.orb(p+face*(r*.14),r*.36,'f7aa2a' if col!='ffb821' else '844323',7,3)
def twig(m,p,q,w,c):
    # Raised central rib and a sharp point. Use physical volumes for the larger leaves.
    p,q=V(p),V(q)
    d=(q-p).normalized()
    u=d.cross(Z)
    if u.length<.02: u=X
    u.normalize()
    mid=p.lerp(q,.53)
    a=m.pt(p,shade(c,.72)); l=m.pt(mid-u*w,c); r=m.pt(mid+u*w,c)
    k=m.pt(mid+Z*w*.47,shade(c,1.19)); end=m.pt(q,c)
    m.face(k,l,a);m.face(r,k,a);m.face(k,end,l);m.face(r,end,k)
def bouquet(o,p,w,h,flowers=7,count=24,palette=None):
    m=o.Leaves
    p=V(p)
    for _ in range(count):
        start=p+V((rnd(-.46,.46)*w,rnd(-.15,.15)*min(w,48),0))
        tip=start+V((rnd(-.29,.29)*h,rnd(-.88,.49)*h,rnd(.31,1.07)*h))
        m.paint(.57)
        twig(m,start,tip,rnd(.092,.19)*h,choice(leaves))
    for _ in range(flowers):
        q=p+V((rnd(-.53,.53)*w,rnd(-.46,.02)*h,rnd(.35,1.06)*h))
        m.paint(.62)
        color=choice(palette or blossom)
        if flowers>6:
            m.orb(q,(h*.147,h*.139,h*.142),color,5,3)
            m.orb(q+V((0,-.106,.079))*h,h*.064,'ffcf52',4,2)
        else:
            sunflower(o,q,h*.21,color,petals=6)
    m.paint()
def pot(o,p,w,h,c=None,plant=True,palette=None):
    if not c: c=choice(ceramic)
    with o.at(p):
        o.Furnish.rings([(0,w*.63,w*.63),(.14*h,.71*w,.71*w),(.8*h,.93*w,.93*w),(.81*h,w,w),(h,w,w),(h*1.012,.82*w,.82*w),(.89*h,.78*w,.78*w)],
          c,12,paint=lambda p,t,k:shade(c,.79+.23*k+.16*step(.29,.61,k)-.41*step(.78,1,k)))
        o.Furnish.rings([(.89*h,.79*w,.79*w),(.938*h,.8*w,.8*w)],'674728',10)
        if plant: bouquet(o,(0,0,h*.86),w*1.4,w*1.84,5,22,palette)
def vine(o,p,q,layers=18,color=None):
    m=o.Leaves
    def on(k):
        return V(p).lerp(V(q),k)+V((sin(k*16.)*6.6,sin(k*7)*3.22,cos(k*11.)*1.53))
    m.tube([on(j/10) for j in range(11)],[1.4-j*.114 for j in range(11)],'557030',5)
    for i in range(layers):
        a=on((i+.29)/layers)
        b=a+V((rnd(3,18)*(-1 if i%2 else 1),rnd(-11,-1),rnd(-18,3)))
        m.paint(.74)
        twig(m,a,b,6.7,choice(leaves))
        if color and i%3==1:
            m.orb(a-V((0,6,1)),(4.65,3,3.77),choice(color),6,3)
    m.paint()
def barrel(o,p,scale=1.,color=wood,open_top=False):
    with o.at(p,0.,scale):
        points=[(0,26,26),(8,28,28),(35,31,31),(57,30,30),(79,26,26)]
        m=o.Furnish
        m.rings(points,color,14,cap=not open_top,paint=lambda p,t,k:shade(color,.84+.13*sin(t*4)+.084*cos(t*3)+.14*k))
        if open_top:
            m.rings([(65,25,25),(71,24.6,24.6)],'552b1e',14)
            m.hoop((0,0,79),25.91,1.8,color,14,4)
        for j in range(14):
            t=j*TAU/14
            o.Detail.tube([((r+.09)*sin(t),-(r+.09)*cos(t),z) for z,r,_ in points],.47,chestnut,n=3)
        for z,r in [(7,28),(21.4,30),(59.5,30.4),(74.2,27.56)]:
            m.rings([(z-2.22,r+.79,r+.79),(z+2.22,r+.79,r+.79)],'455256',14,cap=False)
def crate(o,p,scale=1.,yaw=0.,c=wood,filled=False):
    with o.at(p,yaw,scale):
        m=o.Furnish
        m.box((0,0,2),(62,46,4),oak)
        for s in [-1,1]:
            for j in [-1,1]:
                m.box((27*s,20*j,18),(6,5,36),soft)
            for i in range(3):
                m.box((0,s*24,8+i*11),(61,3,9),shade(c,rnd(.85,1.06)))
                m.box((31*s,0,8+i*11),(3,49,9),shade(c,rnd(.85,1.06)))
        if filled:
            m.box((0,0,23),(58,43,6),'935733')
            for j in range(3):
                for i in range(4):
                    q=V((i*13-19,j*13-13,30+rnd(-1,4)))
                    m.orb(q,(7.7,7.22,7.45),choice(['faaf34','ec7a29','f6b637','f7a626']),7,4)
                    if coin()<.31: twig(o.Leaves,q+Z*5,q+Z*10+X*7+Y,2.94,moss)
def bread(o,p,scale=1.,yaw=0.,kind='long',rich=True):
    with o.at(p,yaw,scale):
        m=o.Furnish
        crust='d5752f'
        def bake(v,t,a): return pigment('a74620','ffb84a',.53+.35*cos(a*2.54)+.33*sin(a)+.08*cos(4*t))
        a=15 if kind=='long' else 9
        m.orb((0,0,5.1),(a,7.76,6.76),crust,14 if rich else 8,7 if rich else 4,grad=bake)
        for i in (-1,0,1):
            x=i*a*.41
            coords=[(x+1.71,-4.12,10.56-i*i*.56),(x+.5,-1,11.96-i*i*.41),(x-.87,1.91,11.72-i*i*.76),(x-1.59,4.9,10.12-i*i*.68)]
            m.tube(coords,[.16,1.04,.77,.13],'ffe6a2',n=5 if rich else 3,ratio=.61)
def plank_walk(o,w,d,spacing=26,height=9):
    m=o.Frame
    for j in range(int(d/spacing)):
        m.box((0,j*spacing-d*.5+spacing*.5,0),(w+rnd(-5,5),spacing-1,height),shade(wood,rnd(.82,1.08)))
    for s in [-1,1]: m.box((s*w*.39,0,-height*.92),(16,d,15),umber)

