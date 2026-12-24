"""A table just wide enough for two, with red-check linen and tea for the ferry captain."""
import sys
from math import hypot
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from boulangerie import ceramic

bonewhite='ffffde'
china='fff5d6'
azure='4e928c'
ink='144754'
bronze='be6933'
sunset='df4739'
amber='f2a546'
check='ffb39b'
warm='ec7b41'
gingham=['ffe8bc','ffad8a','e54a31']
grape='614467'

def dot_blossom(m,p,r,axis,up,v,colors=(china,'f3a738'),n=5):
    for j in range(n):
        a=j*TAU/n
        d=cos(a)*up+sin(a)*v
        along=-sin(a)*up+cos(a)*v
        m.tube([p,p+d*(r*.36),p+d*(r*.716),p+d*r],[r*.063,r*.247,r*.223,r*.011],
             colors[0],6,axis=along,ratio=.356)
    m.line(p-axis*.014,p+axis*(r*.181),r*.26,colors[1],10)

def seat(o,x,sz):
    with o.at((x,6.36,0),.112 if x<0 else -.18,sz):
        m=o.Furnish
        for j in range(4):
            with o.at((0,0,0),j*TAU*.25+pi*.25):
                m.line((0,-21.21,-11.26),(0,-13.,39.4),2.18,ink,9)
                m.line((0,-19.1,1.),(0,-18.4,5.306),2.476,'cf8243',10)
                m.line((0,-18.61,6.89),(0,-18.36,9.13),2.252,amber,9)
                m.line((0,-14.74,32.37),(0,-9.0,39.2),2.61,azure,9)
        m.hoop((0,0,18.7),16.41,1.48,azure,24,6)
        m.rings([(37.79,14.7,14.7),(38.39,19.82,19.82),(40.88,20.5,20.5),
                 (41.17,20.1,20.1)],honey,28)
        m.hoop((0,0,39.94),20.06,.557,'f6bc71',32,6)
        color='1f756e' if x<0 else '356283'
        def indent(p,t,k=0.):
            r=p.xy.length
            p.z+=.48*step(5,15,r)+.41*sin(t*8)*step(14,21,r)
            p.z-=.7*step(5.,.1,r)
            return p
        m.rings([(41.1,18.,18.),(41.97,20.36,20.36),(43.31,20.941,20.941),
                 (44.46,20.2,20.2),(45.1,16,16),(45.36,6,6),(45.36,.51,.51)],color,
                 32,warp=indent,paint=lambda p,t,k:shade(color,.86+.18*k+.087*cos(t*8.)))
        m.hoop((0,0,43.21),20.938,.381,china,36,5,warp=indent)
        for j in range(4):
            a=j*TAU*.25+pi*.25
            m.orb((12.8*cos(a),12.8*sin(a),45.51),(1.26,1.26,.59),amber,9,5)
        dot_blossom(m,V((0,0,44.95)),4.1,Z,X,Y)

def folding():
    o=Object('Teatable')
    m=o.Furnish
    seat(o,-64.1,1.)
    seat(o,66.2,1.084)
    # The cross-legs run north-south, with room for two knees.
    for side in (-1,1):
        for s in (-1,1):
            a=V((15.41*side+2.11*s,34.71*s,-9.71))
            b=V((15.41*side+2.11*s,-28.44*s,72.46))
            m.line(a,b,2.237,ink,10)
            m.line(a.lerp(b,.137),a.lerp(b,.182),2.49,amber,10)
            m.line(a.lerp(b,.82),a.lerp(b,.87),2.47,amber,10)
            if side==1:m.line((-18.71,23.41*s,4.33),(18.71,23.41*s,4.33),1.11,azure,9)
        m.line((18.5*side,0,35.81),(19.9*side,0,35.81),4.19,honey,14)
        o.Brass.orb((19.9*side,0,35.81),(1.69,3.14,3.14),amber,12,7)
    m.line((-19.37,0,35.81),(19.37,0,35.81),1.91,ink,9)
    m.rings([(70.9,36.9,36.9),(72.3,40.93,40.93),(76.63,41.48,41.48),
             (77.44,41.02,41.02),(77.61,40.46,40.46)],honey,48)
    m.hoop((0,0,72.4),41.,.571,soft,48,5)
    m.hoop((0,0,74.7),41.,.631,oak,48,5)
    # Scalloped linen: the checks are cut off cleanly at the round hem.
    n=20
    def project(x,y):
        r=hypot(x,y)
        a=atan2(y,x)
        w=step(33,42,r)
        k=min(40.83,r)+w*.42
        return V((k*cos(a),k*sin(a),77.944+w*(.037*sin(x)+.046*cos(y))))
    def inside(a,b):
        q=(a+b)*.5
        lo=a
        hi=b
        for _ in range(11):
            if hypot(*q)<41.07:lo=q
            else:hi=q
            q=(lo+hi)*.5
        return q
    for i in range(n):
        for j in range(n):
            x=(i-n*.5)*4.21
            y=(j-n*.5)*4.21
            p=[V((x,y)),V((x+4.21,y)),V((x+4.21,y+4.21)),V((x,y+4.21))]
            poly=[]
            c=gingham[i%2+j%2]
            for k in range(4):
                a=p[k-1]
                b=p[k]
                old=hypot(*a)<41.07
                new=hypot(*b)<41.07
                if old!=new:
                    poly.append(m.pt(project(*inside(a,b) if old else inside(b,a)),c))
                if new:poly.append(m.pt(project(*b),c))
            if len(poly)>=3:m.close(poly)
    def skirt(j,u):
        a=j*TAU/120
        t=.5+.5*cos(a*20)
        r=41.244+u*(1.46+1.13*t+.64*sin(a*40))
        return V((r*cos(a),r*sin(a),77.961-u*(6.237+4.51*t)))
    for i in range(120):
        for j,(a,b) in enumerate([(0.,.46),(.46,.85),(.85,1.)]):
            c=gingham[(i//2)%2+j%2] if j<2 else bonewhite
            row=[[skirt(i+u,v) for u in [0,1]] for v in [a,b]]
            m.cloth(row,c,reverse=True)
    m.hoop((0,0,77.98),41.263,.537,china,80,6)
    m.tube([skirt(i,1.) for i in range(120)],.479,china,5,2,loop=True)
    for i in range(20):
        a=i*TAU/20
        v=V((cos(a),sin(a),0))
        m.orb(skirt(i*6,1.01)-Z*.663,.893,china,7,4)
    # Wild flowers and a little jar at the far edge of the cloth.
    with o.at((2.,32.36,78.016),.14):
        m.rings([(0,4.1,4.1),(2.,4.55,4.55),(8.,4.21,4.21),(9.77,2.11,2.11),
                 (12.,2.19,2.19),(13.,2.416,2.416)],azure,18,2)
        m.hoop((0,0,12.773),2.33,.36,amber,18,5)
        m.hoop((0,0,3.),4.514,.351,china,18,5)
        for i in range(6):
            a=.717+i*2.128
            p=V((5.144*cos(a),5.641*sin(a),19.71+3.76*sin(i*1.67)))
            q=p.lerp(V((0,0,11.9)),.51)
            m.tube([(0,0,10),(.59*p.x*.44,.59*p.y*.44,14),p],[.21,.23,.15],moss,5,2)
            m.orb(q+V((1.76,0,.98)),(2.32,.39,.74),'80a236',7,5,rot=(.563,-.45,.05))
            dot_blossom(m,p,2.46,V((0,-.71,.71)),X,V((0,.71,.71)),
                        (china if i%3 else 'ff904c','eda72a'),7)
    o.done()


def paintware(m,center,limit,color):
    for j in range(6):
        t=TAU*j/6
        q=V((sin(t),-cos(t),0))
        side=V((cos(t),sin(t),0))
        spot=V(center)+q*limit
        r=limit*.339
        m.orb(spot,(r*1.056,r*.296,r),color,13,7,rot=(0,-.18,t),power=.89)
        m.orb(spot+q*(r*.046)+Z*r*.611+side*r*.536,(r*.813,r*.177,r*.339),jade,9,4,rot=(0,-.73,t))
        m.orb(spot+q*(r*.285)+Z*r*.241-side*r*.335,(r*.214,r*.125,r*.251),china,8,5,rot=(0,-.37,t))
        m.tube([spot+q*(r*.314)+Z*(r*.91),spot+q*(r*.26)+Z*(r*1.24),spot+side*(r*.268)+Z*(r*1.44)],r*.103,chestnut,6)
        for k in range(3):
            f=t+.332+.133*k
            m.orb(center+V((sin(f)*limit,-cos(f)*limit,(k%2-.38)*.24*limit)),(.23,.19,.199),amber,6,4)

def pot():
    o=Object('Apricottea')
    m=o.Held
    m.rings([(.0,5.64,5.64),(.41,5.87,5.87),(.98,5.79,5.79),(1.8,7.16,7.16),(4.,8.441,8.441),
             (7.3,8.935,8.935),(9.4,8.44,8.44),(11.81,6.69,6.69),(12.3,5.43,5.43),(13.31,5.41,5.41)],
             china,36,2,paint=lambda p,t,k:pigment('c5754c',china,.21+.76*step(0,.54,k)))
    paintware(m,V((0,0,6.814)),8.862,'f27035')
    for z,r,w,c in [(.573,5.78,.41,ink),(1.73,7.19,.18,amber),(2.1,7.526,.26,jade),
                      (11.71,6.79,.21,jade),(12.57,5.689,.19,amber),(13.26,5.581,.523,ink)]:
        m.hoop((0,0,z),r,w,c,36,6)
    # Upturned spout and dark centre right at the pouring lip.
    arc=[(6.3,0,5.),(9.811,0,5.7),(11.89,0,7.31),(14.24,0,11.443),(16.61,0,13.41),(18.9,0,13.95)]
    m.tube(arc,[3.492,3.11,2.51,1.477,1.091,1.37],china,14,3,axis=Y)
    m.tube(arc[2:4],.232,honey,5)
    mouth=V(arc[-1])
    heading=V((.97,0,.239)).normalized()
    m.line(mouth-heading*.611,mouth+heading*.077,1.358,ink,18)
    m.hoop(mouth,1.191,.251,amber,21,6,Y,heading.cross(Y))
    m.line(mouth+heading*.053,mouth+heading*.112,.896,'74371c',18)
    # The handle opens under the baker's fingers; wicker wraps the grip.
    m.tube([(-6.06,0,10.44),(-8.37,0,11.28),(-11.71,0,12.23),(-13.23,0,10.791),
            (-13.49,0,8.1),(-12.47,0,5.363),(-9.45,0,3.84),(-6.72,0,4.1)],
            [1.38,1.143,1.027,1.114,1.08,1.204,1.091,1.28],ink,n=10,res=3,axis=Y)
    for j in range(9):
        a=(j-4)*.144
        m.hoop((-13.437+1.09*a*a,0.,8.228+4.046*a),1.046,.347,amber if j%3 else honey,10,5,V((1.,0,-.48*a)),Y)
    m.rings([(13.5,5.699,5.699),(14.67,5.28,5.28),(15.51,3.44,3.44),(16.1,.73,.73)],
            jade,24,2,paint=lambda p,t,k:pigment(ink,azure,k))
    m.hoop((0,0,14.33),5.614,.227,china,24,6)
    m.line((0,0,15.86),(0,0,17.284),.86,amber,12)
    m.orb((0,0,17.71),(1.924,1.924,1.193),'ffb02e',14,8)
    m.orb((1.542,.493,18.581),(1.636,.841,.341),leaves[0],10,5,rot=(0,-.451,.214))
    o.done()
    for j,(key,c) in enumerate([('Bramble',sunset),('Seabird','197f85')]):
        o=Object(key)
        m=o.Held
        m.rings([(.0,3.22,3.22),(.41,3.03,3.03),(.97,3.08,3.08),(1.624,3.923,3.923),
                 (3.91,4.823,4.823),(6.7,5.37,5.37),(7.2,5.462,5.462),(7.4,5.47,5.47),
                 (7.44,5.136,5.136),(6.7,4.972,4.972),(4.,4.35,4.35),(1.84,3.52,3.52),
                 (1.51,3.02,3.02)],china,30,2,
                paint=lambda p,t,k:pigment('c57440',china,.32+.64*sin(k*pi)))
        m.hoop((0,0,.61),3.054,.234,c,24,5)
        m.hoop((0,0,7.278),5.386,.229,c,32,5)
        m.hoop((0,0,1.91),4.127,.162,c,24,5)
        m.hoop((0,0,6.562),5.327,.071,amber,32,5)
        for a in range(9):
            with o.at((0,0,0),a*TAU/9):
                outward=V((.0,-.97,-.263)).normalized()
                up=V((.0,-.263,.97)).normalized()
                dot_blossom(m,V((0,-4.941,4.222)),1.659,outward,up,X,(c,amber))
                m.orb((1.54,-4.647,4.11),.266,amber,8,5)
        m.tube([(4.42,0,5.81),(5.891,0,6.71),(7.43,0,6.82),(8.276,0,5.634),
                (7.64,0,3.818),(6.281,0,2.954),(4.342,0,2.72)],.668,c,9,3,axis=Y)
        o.done()
    o=Object('Willowplate')
    ceramic(o,(0,0,0),14.33,14.33,2.86,'24796d')
    o.done()
    o=Object('Nestplate')
    ceramic(o,(0,0,0),7.9,7.9,2.38,sunset)
    o.done()

def halves():
    # Slice the original model in object space, keeping the lattice, jam,
    # seeds and pastry shader intact. Crumbs and fruit show on the cut.
    import bmesh
    from boulangerie import roll,apricot_pie
    for bake,kind in [(apricot_pie,'Pie'),(roll,'Roll')]:
        before=set(bpy.context.scene.objects)
        bake()
        for source in set(bpy.context.scene.objects)-before:
            for side in [-1,1]:
                mesh=source.data.copy()
                dst=bpy.data.objects.new('Serving'+kind+('A' if side<0 else 'B')+'_Furnish',mesh)
                bpy.context.collection.objects.link(dst)
                b=bmesh.new()
                b.from_mesh(mesh)
                # A slight offset avoids the exact central seam of the
                # pie and a row of coincident edges on the centre knot.
                out=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],
                        dist=.000007,plane_co=(.00042,0,0),plane_no=(side,0,0),clear_inner=True)
                edges=[e for e in out['geom_cut'] if isinstance(e,bmesh.types.BMEdge) and e.is_boundary]
                faces=bmesh.ops.holes_fill(b,edges=edges,sides=0)['faces']
                for f in faces:f.smooth=False
                b.to_mesh(mesh)
                b.free()
                mesh.update()
            bpy.data.objects.remove(source,do_unlink=True)
        for side in [-1,1]:
            o=Object('Filling'+kind+('A' if side<0 else 'B'))
            m=o.Held
            edge=.072
            x=.042+side*edge
            high=6.544 if kind=='Roll' else 4.233
            r=7.31 if kind=='Roll' else 9.56
            m.orb((x,0,.5*high+.52),(.111,r,high*.5),'ffd381',26,9,power=.31)
            seed=random.Random(1038)
            for i in range(48):
                y=seed.uniform(-r*.94,r*.94)
                z=seed.uniform(.91,high-.16)
                w=seed.uniform(.089,.254)
                m.orb((x-side*.099,y,z),(.041,w*.882,w),seed.choice(['ffedb0','eaa658','fbbc6a']),6,4)
            for j in range(7):
                y=r*(j-3)*.268
                z=high+.074+.69*cos(j*2.15)
                m.orb((x-side*.079,y,z),(.097,r*.133,.662),'f47719',9,6,rot=(.31*sin(j),0,0))
                m.orb((x-side*.174,y+.46,z+.171),(.037,.243,.176),'ffb92f',6,5)
            o.done()

if __name__=='__main__':
    begin()
    folding()
    pot()
    halves()
    finish('props/veranda')
