"""Xiaoman's short overalls, knitted socks and school boots.

Draft in centimetres while the bones are still straight. Each trouser leg
turns into one side of the waistband. Both sides share the same saddle,
including the skin weights and the inside leg seam. An extra line of warm
top-stitching catches the light beside the darker indigo fold.
"""
from atelier import *

def weights(p):
    # Ease each leg into the yoke. Both sides meet on x=0, so a high
    # step moves the centre seam without pulling an entire pocket along.
    if p.z >= 77.:
        w=step(77.,85.,p.z)
        return {'Spine':w,'Pelvis':1.-w}
    zone=.051+4.32*step(56.86,65.91,p.z)
    left=step(-zone,zone,p.x)
    span=step(77.,60.46+1.74*step(1.,10.,abs(p.x)),p.z)
    arc=step(10.4,4.1,abs(p.y))*step(9.1,1.73,abs(p.x))
    tension=(1.-.313*arc*step(56.818,62.33,p.z))*span
    return {'Pelvis':1.-tension,'ThighL':left*tension,'ThighR':(1.-left)*tension}

def seam(m,pts,col,width=.072,pitch=.907,face=Y,depth=.013):
    """Thin raised chain stitch, flat enough to collapse with distant LODs."""
    position=0.
    next_at=.021
    for a,b in zip(pts,pts[1:]):
        q,r=V(a),V(b)
        length=(q-r).length
        if length<.001:continue
        forward=(r-q)/length
        side=forward.cross(face).normalized()*width
        while next_at<position+length:
            radius=pitch*.337
            p=q+forward*(next_at-position)+face*depth
            verts=[m.pt(p+v,col) for v in
                   (-forward*radius-side,-forward*radius+side,forward*radius+side,forward*radius-side)]
            if (side.cross(forward)).dot(face)<0:verts.reverse()
            m.face(*verts)
            next_at+=pitch
        position+=length

def trousers(o):
    m=o.main
    pen=o.strands
    denim=o.clothes
    dye=pigment(denim,'191d32',.57)
    wash=pigment(denim,'b1cccb',.229)
    sailor=o.name=='Sailor'
    underneath=o.name=='Apron'
    thread='e5bf75' if not sailor else 'e6dcc6'
    half=24 if not underneath else 15
    bridge=8 if not underneath else 5
    count=half+bridge
    limit=78.43 if sailor else (81.18 if underneath else 83.729)
    mid=67.944
    def leg(index,z,s):
        t=TAU*index/count-pi/4
        # Pull in the inside panel at the cuff. Two asymmetric creases
        # turn up and in from the side seam, with wear along their ridge.
        c=sin(t)
        d=cos(t)
        u=(z-53.)/12.
        stretch=step(53.,65.,z)
        outer=step(.0,.61,c)
        field=(.051*cos(7.*t+u*2.3)+.157*cos(4.*t+u+s*.131))
        v1=exp(-((z-(61.17-1.713*c+1.172*s*d))/.976)**2)*outer
        v2=exp(-((z-(57.41+1.84*d+.431*s))/1.13)**2)*outer
        v3=exp(-((c-.287+.26*u+.114*s)/.166)**2)*step(56.,62.5,z)*max(.0,d)
        tuck=field-.341*v1-.219*v2-.361*v3
        r=7.185+.651*stretch
        x=7.537+.184*stretch+(r+tuck)*signpow(c,.863)
        x=max(.359,x)+.241*step(1.381,.0,x)
        y=.063-signpow(d,.851)*(8.386+.991*stretch+tuck)
        z+=.448*c+.127*sin(2.0*t)+.162*s*d
        return V((x*s,y,z)),tuck
    def sew(p,anchor,z):
        # Fan the rows out along the outside leg and pack them closer
        # together along the inside seam. Preserve vertical ordering.
        r=p.lerp(anchor,step(60.631,67.944,z))
        u=clamp((z-56.61)/(mid-56.61))
        r.z=z+mix(p.z-z,anchor.z-mid,u)
        return r
    def saddle(index,s):
        if index<=half:
            t=pi*index/half
            side=sin(t)
            edge=cos(t)
            notch=.243*exp(-((t-.647)/.116)**2)+.146*exp(-((t-2.49)/.137)**2)
            x=s*(15.926-notch)*signpow(side,.897)
            y=-(10.521-notch)*signpow(edge,.914)
            z=mid+1.261*edge*edge+.207*edge
            if index in (0,half):x=.0
        else:
            t=(index-half)/bridge*pi
            x=.0
            y=10.521*cos(t)
            z=mid+1.261-.207*cos(t)-5.483*sin(t)
        return V((x,y,z))
    def waistband(u,z,s):
        t=u*pi
        x=sin(t)
        y=cos(t)
        q=clamp((z-mid)/(limit-mid))
        # Two diagonal creases next to the pocket opening, soft across
        # the front. The folded top edge of the bib covers this join.
        compression=exp(-((u-.333)/.121)**2)
        inset=exp(-((z-(71.+(u-.28)*14.+s*.31))/1.237)**2)*compression
        yoke=exp(-((z-(78.33+.724*cos(4.137*t)))/.639)**2)
        ridge=.132*sin(t*6.12+.27*s)*sin(q*3.01)-.498*inset-.208*yoke
        width=mix(15.926,13.687,q*q)+.128*sin(4.13*q)
        depth=mix(10.521,9.577,step(.2,1.,q))+.227*sin(pi*q)
        r=V((s*(width+ridge)*signpow(x,.897),-(depth+ridge)*signpow(y,.914),z))
        if u==.0 or u==1.:r.x=.0
        rise=(1.-smooth(z))*y*y*(1.261+.207*y)
        r.z+=rise
        return r,ridge
    def smooth(z):return step(mid,76.331,z)
    def colour(shadow,p,a):
        width=step(1.,6.31,abs(p.x))
        k=.551+.481*shadow-.13*step(60.,56.,p.z)+.056*sin(a*12.76)
        light=pigment(dye,wash,clamp(k))
        return pigment(light,dye,.117*(1.-width))
    def waist_row(u,z,s):
        p,ridge=waistband(u,z,s)
        return p
    shared={}
    # Dyed piping on the inside of each turn-up, then an uninterrupted
    # outer face all the way from the hem to the waistband.
    for s in [1,-1]:
        m.set(weights)
        lo=[]
        start=52.86
        levels={}
        for z in [start,55.4,56.317,57.429,58.459,59.96,61.33,62.281,63.313,64.383,65.43,66.396]:
            hi=[]
            for j in range(count):
                anchor=saddle(j,s)
                p,tuck=leg(j,z,s)
                bottom=step(60.631,67.944,z)
                p=sew(p,anchor,z)
                assert levels.get(j,.0)<p.z<anchor.z
                levels[j]=p.z
                hi.append(m.pt(p,colour(tuck*(1.-bottom),p,j/count)))
            if lo:m.bridge(lo,hi,flip=s<0)
            lo=hi
        hi=[]
        for j in range(count):
            p=saddle(j,s)
            if j in shared:
                assert (V(m.v[shared[j]])*100.-p).length<.0001
                assert m.w[shared[j]]==weights(p)
                hi.append(shared[j])
            else:
                idx=m.pt(p,colour(.0,p,j/count))
                if j==0 or j>=half:shared[j]=idx
                hi.append(idx)
        m.bridge(lo,hi,flip=s<0)
        lo=hi[:half+1]
        for z in [68.64,69.916,71.,72.141,73.681,75.161,76.24,77.47,78.18,78.43,79.34,81.18,82.31,83.729]:
            if z>limit:break
            hi=[]
            for j in range(half+1):
                p,ridge=waistband(j/half,z,s)
                key=(z,j)
                if key in shared:hi.append(shared[key])
                else:
                    idx=m.pt(p,colour(ridge,p,j/count))
                    if j in (0,half):shared[key]=idx
                    hi.append(idx)
            m.bridge(lo,hi,False,s<0)
            lo=hi
        # A turned hem wraps the *same* silhouette. Both visible edges
        # use its radius, including the inside and rear of the thigh.
        def turn(t,z,offset):
            p,r=leg(t,z,s)
            angle=t*TAU/count-pi/4
            outward=V((sin(angle)*s,-cos(angle),.0))
            top=step(52.7,56.7,z)
            p+=outward*(offset+.051*sin(7.*angle+2.64*top))
            p.z+=.119*top*cos(3.*angle+.372*s)
            return p
        # A dark, tapered facing goes right into each trouser leg.
        # Its far edge lives inside the thigh. It blocks the light even
        # on a low angle as Xiaoman vaults over a raised boardwalk.
        side='ThighL' if s>0 else 'ThighR'
        m.set(side)
        def facing(t):
            a=t*TAU/count-pi/4
            return V((s*(7.16+4.777*sin(a)),.04-5.064*cos(a),56.914))
        lo=[m.pt(facing(j),dye) for j in range(count)]
        for z,off,col in [
            (53.321,-.371,dye),(52.448,-.36,dye),(52.314,-.129,denim),(52.426,.264,pigment(denim,o.cuff,.46)),
            (52.86,.353,o.cuff),(54.95,.341,o.cuff),(56.144,.374,o.cuff),
            (56.572,.43,pigment(o.cuff,'d1ddcb',.181)),(56.722,.156,o.cuff),(56.481,-.21,dye)]:
            hi=[m.pt(turn(j,z,off),col) for j in range(count)]
            if lo:m.bridge(lo,hi,flip=s<0)
            lo=hi
        if underneath:continue
        pen.set(side)
        path=[turn(j,55.72,.425) for j in range(count)]
        pen.tube(path,.076,o.seam,n=4,axis=Z,loop=True)
        for j in range(count):
            a=turn(j,55.24,.443)
            b=turn(j+1,55.24,.443)
            t=(j+.5)*TAU/count-pi/4
            seam(pen,[a.lerp(b,.267),a.lerp(b,.317)],thread,.053,.978,V((s*sin(t),-cos(t),0)))
        pen.set(weights)
        edge=[]
        for z in [56.61,57.271,58.61,59.96,61.33,62.281,63.313,64.383,65.43,66.54,67.944]:
            p,r=leg(half/2,z,s)
            p=sew(p,saddle(half/2,s),z)
            edge.append(p+X*s*.074)
        edge.extend(waist_row(.5,z,s)+X*s*.067 for z in [69.9,71.,72.141,74.6,77.17,78.261])
        pen.tube(edge,.128,pigment(denim,o.cuff,.61),n=4,axis=Y)
        for side in [-1.,1.]:
            seam(pen,[p+Y*(side*.309) for p in edge],pigment(thread,o.seam,.613),.056,.874,X*s)
        # Front diagonal pocket. Recess the mouth between two piping
        # lines. Both the base layer and the stitching share weights.
        end=78.113 if sailor else 80.74
        piping=[]
        for n in range(12):
            f=n/11.
            p=waist_row(.194+.247*f,end-7.88*f+.62*sin(f*pi),s)
            piping.append(p+V((.112*s,-.116,.0)))
        pen.tube(piping,[.078]+[.264]*10+[.06],dye,n=5,axis=Z,ratio=.714)
        pen.tube([v+Z*.27 for v in piping],.124,pigment(denim,o.cuff,.68),n=4,axis=Z)
        seam(pen,[v-Z*.36 for v in piping],pigment(thread,o.seam,.531),.069,.831,V((.732*s,-.681,.0)))
        for pt in (piping[1],piping[-2]):
            o.metal.set(weights).orb(pt-Y*.119+X*(.121*s),.281,'e3a95b',7,4)
        # The back pockets are sewn onto the curved trousers. A tiny
        # red tab peeks out of the pocket opposite the shoulder bag.
        def pocket(u,v):
            a=.704+.204*u
            z=69.68+.981*abs(u-.5)*2.+v*(6.837-.684*abs(u-.5)*2.)-.83*u
            p=waist_row(a,z,s)
            return p+V((s*cos((a-.5)*pi),-cos(pi*a),.0))*(.217+.174*v+.123*sin(u*pi))
        fabric=o.folds.set(weights)
        rows=[[pocket(j/9.,k) for j in range(10)] for k in [.0,.252,.544,.828,.944,1.]]
        fabric.cloth(rows,lambda p,u,v:pigment(denim,o.cuff,.125+.114*v),flip=s<0,reverse=True)
        pen.tube(rows[-1],.114,o.cuff,n=4,axis=Z)
        path=[pocket(.027,.97-n*.183) for n in range(6)]+[pocket(j/10.,.042) for j in range(1,10)]+[pocket(.967,.055+n*.181) for n in range(6)]
        seam(pen,path,pigment(thread,o.seam,.473),.069,.761,V((s*.495,.889,.0)))
        seam(pen,[v+Y*.041 for v in rows[3]],o.seam,.062,.793,Y)
        if s>0:
            patch=pocket(.0,.581)
            m.set(weights).box(patch,(1.098,.537,1.974),'de4932',(.0,.1,-.831),.117)
        if not sailor:
            band=[waist_row(j/half,80.373,s)+Z*(.123*cos(j*.618)) for j in range(half+1)]
            pen.tube(band,.113,o.cuff,n=5,axis=Z)

def pattern(mesh,first,start):
    # Project the hand-drawn patterns onto the finished last.
    # Work in local centimetres before the shoe is turned or weighted.
    from mathutils.bvhtree import BVHTree
    undo=mesh.matrix.inverted()
    verts=[undo@(V(p)*100.) for p in mesh.v[first:]]
    faces=[tuple(i-first for i in f) for f in mesh.f[start:]]
    body=BVHTree.FromPolygons(verts,faces)
    def pin(p,n,lift=.024):
        p=V(p)
        n=V(n).normalized()
        hit,normal,index,travel=body.ray_cast(p+n*22.,-n,36.)
        if hit is None: raise ValueError("Pin missed surface: "+str(p))
        return hit+n*lift
    return pin

def school_boot(o,i):
    # The tibia used to push a rigid stocking through the leather tongue
    # on long steps. Use a single falloff for stocking, welt and last.
    s='R' if i<0 else 'L'
    foot,shin,toe='Foot'+s,'Calf'+s,'Toe'+s
    def split(p):
        k=step(9.3,17.1,p.z)
        bend=step(-6.,-12.4,p.y)
        return {foot:(1.-bend)*(1.-k),shin:k,toe:(1.-k)*bend}
    m=o.main
    pen=o.strands
    metal=o.metal
    trim=o.folds
    for mesh in (m,pen,metal,trim):
        mesh.set(split).transform((i*7.3,.0,.0))
    leather=o.shoe
    bright=pigment(o.shoe,'ffad58',.423)
    shadow=pigment(o.sole,o.shoe,.462)
    thread='f1be78'
    # Sock cuff. A pair of thin bands and a folded edge sit above the boot.
    m.rings([(11.41,3.363,3.668),(13.58,3.521,3.83,0,.082),
             (15.243,3.694,3.932,0,.166),(16.14,3.553,3.887,0,.216),
             (16.866,3.789,4.239,0,.261),(17.398,3.762,4.136,0,.252),
             (18.13,3.704,4.098,0,.274),(19.628,3.817,4.341,0,.287),
             (20.71,3.942,4.424,0,.316),(21.136,4.211,4.691,0,.323),
             (21.612,4.286,4.754,0,.352),(22.813,4.151,4.733,0,.378),
             (23.16,3.914,4.424,0,.405),(23.17,3.564,4.151,0,.427)],
             o.linen,18,warp=lambda p,t,k:p+Z*(.132*sin(3.14*t+2.34*k)*step(.79,.282,k)),
             paint=lambda p,t,k:pigment(o.linen,'c48e73',.27*step(.64,.18,k)+.153*exp(-((k-.27)/.082)**2)))
    for z,w in [(20.276,.319),(19.124,.207)]:m.hoop((0,.253,z),(3.961,4.413),w,o.coat,18,6)
    def last(p,t,k):
        p.x=p.x*(1+.173*cos(t))+.388*i*max(cos(t),0)
        p.z+=.946*step(-10.2,-15.06,p.y)
        return p
    # A darker rubber sole and a stitched leather welt just above it.
    m.rings([(.09,4.756,9.766,0,-4.4),(.328,5.072,10.157,0,-4.4),
             (.61,5.229,10.314,0,-4.4),(1.138,5.314,10.331,0,-4.4),
             (1.73,5.326,10.415,0,-4.4),(1.977,5.304,10.412,0,-4.4),
             (2.028,5.413,10.526,0,-4.4),(2.419,5.414,10.551,0,-4.4),
             (2.692,5.114,10.286,0,-4.4)],o.sole,22,power=.809,warp=last,
             paint=lambda p,t,k:pigment(o.sole,'e6a955',.741*step(.68,.781,k)))
    # Instep volumes, buffed at the tip. Wrinkle the leather near the
    # place where the shoe bends and shade the turn into the tongue.
    def crease(p,t,k):
        p=last(p,t,k)
        wrinkle=exp(-((p.y+8.861+.157*p.x)/.46)**2)
        p.z-=.219*wrinkle*step(4.57,7.32,p.z)
        return p
    def color(p,t,k):
        q=.094+.462*step(7.98,13.32,-p.y)*step(2.7,6.84,p.z)
        v=pigment(leather,bright,q)
        toe_line=exp(-((p.y+9.583+.051*p.x)/.693)**2)
        v=pigment(v,shadow,.674*toe_line+.48*step(.672,.14,k))
        return pigment(v,shadow,.213*step(8.345,10.52,p.z))
    first=len(m.v)
    start=len(m.f)
    m.rings([(2.577,5.086,10.228,0,-4.387),(3.21,5.201,10.36,0,-4.342),
             (4.484,5.162,10.341,0,-4.363),(5.269,5.115,10.213,0,-4.081),
             (5.816,4.979,9.861,0,-3.793),(6.427,4.89,8.73,0,-3.213),
             (7.028,4.824,7.422,0,-2.416),(7.672,4.748,6.643,0,-1.782),
             (8.817,4.624,5.816,0,-1.036),(10.818,4.511,5.17,0,-.441),
             (12.211,4.479,4.951,0,-.021),(14.64,4.329,4.686,0,.08)],
             o.shoe,22,power=.887,cap=False,warp=crease,paint=color)
    front=pattern(m,first,start)
    # The turned collar encloses the stocking rather than capping it
    # with a solid disc. Keep the lining attached to the same joints.
    m.rings([(11.989,4.443,4.879),(12.106,4.748,5.089),
             (12.462,4.834,5.176),(14.236,4.771,5.103),
             (14.632,4.622,5.021),(14.829,4.432,4.88),
             (14.787,4.164,4.568),(14.47,4.012,4.446),(12.71,4.037,4.41)],
             o.belt,18,cap=False,
             paint=lambda p,t,k:pigment(pigment(shadow,o.belt,step(.04,.312,k)),o.sole,step(.652,.857,k)))
    m.hoop((0.,0.,14.472),(4.717,5.057),.134,bright,18,5)
    # Tip stitching follows a curved seam from one side of the toe to
    # the other. The sides and the heel are faced with darker hide.
    seam_points=[]
    edging=[]
    for k in range(25):
        t=k*pi/24.
        y=-9.511-sin(t)*.987
        p=V((i*.273,y,3.061))
        n=V((cos(t),.0,sin(t)))
        seam_points.append(front(p,n,.021))
        edging.append(front(p-Y*.224,n,.069))
    pen.tube(seam_points,.081,shadow,n=4,axis=Y)
    seam(pen,edging,thread,.051,.674,-Y)
    for d in [-1.,1.]:
        side=[(-5.081,7.681),(-3.867,7.192),(-.792,6.656),
              (2.117,5.969),(3.418,4.632),(3.863,2.777)]
        sewn=curve(side,4)
        def trace(p,lift=.02,offset=.0):
            y,z=p
            return front((.0,y,z+offset),X*d,lift)
        path=[trace(j) for j in sewn]
        m.strap(path,[.361]*len(path),shadow,axis=Z,n=6,res=1,thick=.117)
        seam(pen,[trace(j,.162) for j in sewn],thread,.054,.793,X*d)
    # Punched brass eyelets with three crossed pairs of laces. Lay the
    # under strand first so the arch of the upper one remains readable.
    stages=[8.328,9.801,11.362,12.851]
    eyelets=[]
    for n,z in enumerate(stages):
        pair=[]
        for d in [-1.,1.]:
            p=front((d*2.227+.174*i,.0,z),-Y,.098)
            pair.append(p)
            metal.orb(p,(.544,.342,.502),'e7a142',8,4)
            pen.orb(p-Y*.272,(.353,.197,.313),'583125',7,4)
        eyelets.append(pair)
        if n>0:
            for side in [0,1]:
                a=eyelets[n-1][side]
                b=pair[1-side]
                hump=1.038+.381*side
                m.tube([a,a.lerp(b,.141)-Y*(.531+side*.173),a.lerp(b,.496)-Y*hump+Z*.147,
                        a.lerp(b,.831)-Y*(.562+.238*side),b],
                        .218,'efbc74' if side==0 else 'ffda88',n=5,res=2,axis=Z)
    for k,d in enumerate([-1.,1.]):
        a=eyelets[-1][k]
        m.tube([a,a-Y*.58+Z*.42,(1.421*d,-5.483,13.679),(.0,-5.826,13.328)],.233,thread,n=5,res=2,axis=Z)
        m.tube([(0.,-5.94,13.44),(1.742*d,-6.172,14.052),(2.776*d,-5.952,13.824),
                (2.371*d,-5.732,13.412),(.04*d,-5.731,13.362)],.192,'ffc878',n=5,res=2,axis=Y)
        m.tube([(0.,-5.931,13.389),(.729*d,-6.311,12.617),(1.699*d,-6.48,11.447-.287*d)],
               [.201,.191,.116],thread,n=5,res=3,axis=Y)
    m.orb((.0,-5.917,13.377),(.686,.392,.551),'efb669',9,5)
    m.box((.0,4.873,14.758),(1.917,1.32,3.936),shadow,edge=.32)
    m.strap([(.0,5.686,12.917),(.0,5.728,15.361),(.0,5.191,16.712),(.0,4.472,16.386),
             (.0,4.272,14.61)],.737,o.shoe,n=6,res=2,thick=.177)
    pen.line((-.53,5.77,13.621),(.53,5.77,13.621),.121,thread,n=4)
    for mesh in (m,pen,metal,trim):mesh.transform()
