"""A bitten apricot pie, a half-eaten roll and the bakery's summer fan.
The bakery makes all of them in centimetres. The pastry has the same
crimps, lattice and filling before and after a bite. At the cut we see
the inside of each strand, with torn crumb and a few beads of hot jam.
"""
from pathlib import Path
import sys, bmesh
from math import atan
sys.path.insert(0,str(Path(__file__).resolve().parent))
from props import *
from boulangerie import roll, apricot_pie, BAKE, FRUIT, CREAM, CARAMEL

butter="ffd58a"
biscuit="d58134"
honey="ff9326"
marmalade="d84317"
brass="e2a340"
beech="cc8838"
blue="164660"
ice="ffeec8"
lake="21858b"
sun="ff833e"
spruce="145b60"

def edge(x,z,bun):
    # A small crescent at the side nearest the diner. A different
    # depth for the thick edge of the roll and the pie's thin wall.
    z=z-(6.18 if bun else 4.82)
    dx=x+.47+.172*sin(z*.63)
    t=max(-5.,min(5.,dx))
    fold=.14*cos(4.31*t)+.034*sin(t*5.81+z*1.33)
    return min(14.,(4.697 if bun else 6.147)+(.219 if bun else .256)*dx**2+.0024*dx**4+(.055 if bun else .116)*z*z+fold)

def bake(which,kind):
    before=set(bpy.context.scene.objects)
    which()
    src,=set(bpy.context.scene.objects)-before
    bun=kind=='Roll'
    m=src.data
    clay=bmesh.new()
    clay.from_mesh(m)
    # Refine only the edge where the bite falls. Slice in a temporarily
    # flattened space and put both the crumb and the pastry back on the
    # curved surface. The knots of the outer plait stay in register.
    def near(p):
        return p.y>.027 and abs(p.x)<.066 and p.z<.125
    for step_size in (.069,.039,.021,.012):
        edges=[e for e in clay.edges if e.calc_length()>step_size and (near(e.verts[0].co) or near(e.verts[1].co) or near((e.verts[0].co+e.verts[1].co)*.5))]
        if not edges:break
        bmesh.ops.subdivide_edges(clay,edges=edges,cuts=1,use_grid_fill=True)
    def curve(p):return .01*edge(p.x*100,p.z*100,bun)
    for v in clay.verts:v.co.y-=curve(v.co)
    cut=bmesh.ops.bisect_plane(clay,geom=clay.verts[:]+clay.edges[:]+clay.faces[:],
          dist=2.e-6,plane_co=(0,0,0),plane_no=(0,1,0),clear_outer=True)
    edges=[e for e in cut['geom_cut'] if isinstance(e,bmesh.types.BMEdge) and e.is_boundary]
    rim=bmesh.ops.holes_fill(clay,edges=edges,sides=0)['faces']
    # Make the caps separate from the glossy browned surface, preserving
    # the normals and colour of the crust at the boundary.
    cover=Object('Broken'+kind)
    section=cover.Furnish
    rgba=clay.verts.layers.color.get("Color")
    lots=[]
    rng=random.Random(121 if bun else 96)
    from mathutils.geometry import tessellate_polygon
    for i,f in enumerate(rim):
        points=[v.co.copy()*100 for v in f.verts]
        mask=sum(v[rgba][3] for v in f.verts)/len(points)
        if len(points)<3:continue
        is_jam=.54<mask<.73
        is_sugar=mask<.532
        z=sum(p.z for p in points)/len(points)
        label=1 if is_jam else 2 if is_sugar else 3 if z>7.65 else 0
        offset=(.053 if label==1 else .1 if label==2 else .148 if label==3 else .0)+rng.uniform(.003,.036)
        indices=tessellate_polygon([[V((p.x,p.z,.0)) for p in points]])
        sheet=[]
        for tri in indices:
            a,b,c=[points[j] for j in tri]
            if (b-a).cross(c-a).y<0:b,c=c,b
            sheet.append((a,b,c))
        if not sheet:continue
        lots.append((label,sheet,offset))
    if not lots:raise ValueError('No torn edge on '+kind)
    bmesh.ops.delete(clay,geom=rim,context="FACES_ONLY")
    for v in clay.verts:v.co.y+=curve(v.co)
    clay.normal_update()
    clay.to_mesh(m)
    clay.free()
    m.update()
    src.name='Nibbled'+kind+'_Furnish'
    m.name=src.name
    print('Crescent',kind,len(m.polygons),'surfaces',len(lots))
    for label,sheet,offset in lots:
        verts={}
        section.paint([BAKE,FRUIT,CREAM,BAKE][label])
        def where(p):
            x,z=p.x,p.z
            p=V((x,edge(x,z,bun)+offset,z))
            key=round(x,3),round(z,3)
            if key in verts:return verts[key]
            fleck=.54+.13*sin(2.47*x+2.3*z)+.18*sin(9.28*x-6.41*z)+.081*cos(21.9*z)
            base=["df853c","c24119","fabd69","db7c23"][label]
            top=["ffe9b0","ffa821","ffffce","ffdea0"][label]
            k=section.pt(p,pigment(base,top,fleck))
            verts[key]=k
            return k
        def patch(a,b,c,depth):
            # Follow the torn edge even across broad faces. Split the
            # longest side first, so adjacent triangles share cut points.
            ab=(a-b).length_squared
            bc=(b-c).length_squared
            ca=(a-c).length_squared
            if max(ab,bc,ca)>.663 and depth<7:
                if bc>=max(ab,ca):a,b,c=b,c,a
                elif ca>=max(ab,bc):a,b,c=c,a,b
                mid=(a+b)*.5
                patch(a,mid,c,depth+1)
                patch(mid,b,c,depth+1)
            elif (a-b).cross(b-c).length_squared>1.e-11:
                ids=where(a),where(b),where(c)
                if len(set(ids))==3:section.face(*ids)
        for a,b,c in sheet:patch(a,b,c,0)
    # Sponge and irregular pores, golden fruit caught on the cut;
    # these are visible only as the bread leaves the lips.
    for k in range(103 if bun else 64):
        x=rng.uniform(-3.17,2.87)
        z=rng.uniform(.958,7.34 if bun else 4.78)
        y=edge(x,z,bun)
        if y>(7.93 if bun else 9.459):continue
        side=atan((edge(x+.04,z,bun)-edge(x-.04,z,bun))/.08)
        t=rng.uniform(.064,.182)
        tone=rng.choice(["ffefa5","edab55","f0a547","b9591e","fff2c4","ffca50","ffec9e"])
        section.paint(BAKE).orb((x,y+.053,z),(t*.921,t*.666,t*1.079),tone,6,3,(-.034,.043,side))
    # A vein of marmalade is baked into the spiral. The pie has
    # thicker segments, almost melting into one another at the top.
    def ripe(x):
        center=(5.69+.423*sin(x*1.18)+.38*cos(x*2.71)) if bun else (4.611+.216*cos(x*1.19))
        return center+.086*sin(7.461*x)+.148*sin(3.72*x)
    xs=[j*.181-.469 for j in range(-16,17)]
    def drop(x,rise,extra=.0):
        z=ripe(x)+rise
        return V((x,edge(x,z,bun)+.092+extra,z))
    line=[drop(x,.074) for x in xs]
    widths=[(.28 if bun else .923)*(.911+.161*sin(x*3.3)+.064*cos(9*x))*step(3.29,2.09,abs(x+.469)) for x in xs]
    section.paint(FRUIT)
    section.tube(line,widths,'ec6514',9,res=2,axis=Z,ratio=.41 if bun else .238,
        paint=lambda p,t,k:pigment("9a2c14","ff7517",.578+.196*sin(31.3*k)+.319*sin(t)))
    for k in range(14):
        x=rng.uniform(-2.861,1.943)
        z=ripe(x)+rng.uniform(-.119,.081)
        y=edge(x,z,bun)+.116
        slope=atan((edge(x+.04,z,bun)-edge(x-.04,z,bun))/.08)
        size=rng.uniform(.15,.48) if bun else rng.uniform(.43,.894)
        rot=(.094*cos(x*4),.461*sin(x*4.83),slope)
        section.paint(FRUIT).orb((x,y,z),(size*.639,.169,size*1.314),
                  rng.choice(["d9580e","f66413","ff7811"]),8,6,rot,power=.765)
        if k%3==0:
            p=V((-sin(slope),cos(slope),.0))*.251+V((x,y,z))
            section.paint(CREAM).orb(p,(size*.16,.074,size*.177),"ffbc4a",6,4,rot)
    if not bun:
        for j in range(12):
            x=-3.191+j*.494
            z=5.733+.487*sin(x*2.416)
            y=edge(x,z,bun)+.129
            slope=atan((edge(x+.07,z,bun)-edge(x-.07,z,bun))/.14)
            section.paint(FRUIT).orb((x,y,z),(.42,.234,.816),
                            'e75613' if j%2 else 'ec6514',8,6,(.05,.531*cos(j),slope),power=.739)
    cover.done()

def crumbs():
    rng=random.Random(150)
    for j in range(3):
        o=Object("Streusel"+str(j))
        m=o.Furnish
        for k in range(4):
            r=rng.uniform(.164,.313)
            m.paint(CREAM if k==1 else BAKE).orb((.184*cos(k*2),.063*k,.147*sin(1.746*k)),(r,.77*r,1.12*r),["b35a16","ffe8a9","f49124","fcca52"][k],6,4,rot=(.1*k,.76*k,.64),power=.687)
        o.done()
    o=Object("Drip")
    m=o.Furnish
    m.paint(FRUIT).orb((.0,0.,.0),(.59,.711,.884),"ef5e0e",13,7)
    m.paint(CREAM).orb((.167,-.576,.37),(.163,.131,.238),"ffb726",8,4)
    m.paint(CREAM).orb((.089,-.709,.123),(.074,.057,.082),"ffeb9e",6,3)
    o.done()

def summer():
    # A rigid bamboo fan. The paper is cupped a little by the bent ribs.
    # Its handle starts at the hand. +Z is the top, -Y faces the diner.
    o=Object("Uchiwa")
    m=o.Held
    m.rings([(-7.62,.689,.416),(-7.31,.812,.49),(-5.4,.79,.55),(.0,.944,.62),
        (6.48,.919,.516),(9.33,1.34,.431),(11.13,2.17,.392)],beech,16,1,
        paint=lambda p,a,t:pigment("ae531e","f5bd6f",.61+.129*cos(5*a)+.179*cos(a)))
    for z in [-7.17,-6.92,4.43,4.67,5.14,5.36]:
        m.hoop((0,.0,z),(.86 if z<0 else 1.03,.52),.143 if z in [-6.92,4.67] else .09,"bc3f19" if z in [-6.92,4.67,5.14] else brass,14,5)
    dark="144365"
    def at(x,z):return .00621*x*x+.0027*(z-16.)**2
    def land(x,z,k=.0,side=1.):
        return V((x,at(x,z)-k*side,z))
    center=18.91
    def circle(t,r=1.,k=.0):
        a=t*TAU
        x=13.08*signpow(sin(a),.921)*r
        z=center+11.961*signpow(cos(a),.88)*r+1.83*(x/13.)**2
        z+=.173*sin(a*17)*r**4
        return land(x,z,k)
    # A pale sun, blue thread paper rim and a splash of sea green below.
    for side in [-1.,1.]:
        old=[]
        for j in range(11):
            row=[]
            for i in range(68):
                p=circle(i/68,(j+.011)/10.,side*.086)
                if j==10:c=blue
                else:c=pigment('ffc66e','fff1bf',.947-.38*(j/10.)**2-.096*cos(i*1.31))
                row.append(m.pt(p,c))
            if old:m.bridge(old,row,flip=side<.0)
            else:m.close(row,rev=side<.0)
            old=row
    rim=[circle(i/68.,1.) for i in range(68)]
    m.tube(rim,.226,blue,8,axis=Y,loop=True)
    m.tube([circle(i/68.,.968,.145) for i in range(68)],.084,lake,6,axis=Y,loop=True)
    for j in range(-10,11):
        b=circle(.46*j/10,.962)
        pts=[]
        for i in range(13):
            t=i/12
            x=(-.98*j/10)*(1.-t)-b.x*t
            z=7.672*(1.-t)+b.z*t
            pts.append(land(x,z,-.16))
        m.tube(pts,[.129-.071*i/12 for i in range(13)],"eba854",6,axis=Y,ratio=.66)
        m.tube([land(p.x,p.z,.091) for p in pts],.038,"f5cf8b",4,axis=Y)
    # Two bent splints on the underside of the fan meet the ferrule.
    for s in [-1.,1.]:
        pts=[land(s*t*11.,6.16+2.21*t+6.76*t**3,-.193) for t in [j/13 for j in range(14)]]
        pts[0].y=.117
        m.tube(pts,[.377-.209*i/13 for i in range(14)],'d48632',8,axis=Y)
    def line(points,r,col,k=.209):
        widths=[(.091*min(1.,t*4.),t*.592) for t in r]
        m.tube([land(x,z,k) for x,z in points],widths,col,6,axis=Y)
    # The front is a little picture of the bay, painted directly onto
    # the curved paper. Two swifts bank low above the foam.
    def disk(x,z,r,c,k=.159):
        edge=[land(x+r*cos(i*TAU/32),z+r*sin(i*TAU/32),k) for i in range(32)]
        mid=m.pt(land(x,z,k),c)
        pts=[m.pt(q,c) for q in edge]
        for i in range(32):m.face(mid,pts[i-1],pts[i])
    disk(-4.33,23.37,3.58,'f77f34')
    def wave(x,t):
        return 16.36-.831*t+.589*cos(.862*x+1.147*t)
    for j,c in enumerate(['62b9ab','278c92','1d597f']):
        def top(t):return wave(t*10.,j*2.32)
        def bottom(t):return wave(t*10.,j*2.32+2.32) if j<2 else 8.087+4.63*t**2
        # Carve the silhouette of the lower fan out of the three bands.
        crest=[]
        edge=[]
        for i in range(63):
            t=i/31.-1.
            x=t*10.967
            k=.167+j*.055
            floor=8.117+4.088*t**2+2.93*t**6
            z=max(floor,top(t))
            crest.append(land(x,z,k))
            edge.append(land(x,min(z,max(floor,bottom(t)-.151)),k))
        m.cloth([crest,edge],c,reverse=True)
        pts=[r for r,e in zip(crest,edge) if r.z-e.z>.02]
        m.tube(pts,[(.035,.115+.047*sin(i*.386)) for i in range(len(pts))],ice,6,axis=Y)
    for j in range(9):
        x=-9.+j*2.18
        disk(x,17.21+.77*cos(x*.813)+.996*sin(j*3.9)**2,.243 if j%2 else .139,lake,.286)
    for i in range(2):
        x=3.16 if i==0 else -2.47
        z=23.3 if i==0 else 20.11
        r=1. if i==0 else .63
        line([(x+a*r,z+b*r) for a,b in [(-5.26,1.65),(-2.87,1.61),(-1.28,.937),(.0,.0),(1.413,2.334),(2.63,3.01),(4.34,3.58)]],
             [.016,.571*r,.917*r,.614*r,.873*r,.479*r,.014],dark,.329+i*.016)
        for q in [-1.,1.]:
            line([(x,z+.74*r),(x+.32*r,z-.11*r),(x+r*(1.051+.718*q),z-r*2.46)],
                 [.072,.692*r,.026],dark,.46)
    line([(-8.431,21.771),(-5.31,21.84),(-3.25,21.576),(-1.481,21.74)],[.047,.24,.15,.026],ice,.326)
    m.orb((.0,-.679,7.37),(1.191,.451,.747),"e54c24",12,6)
    m.orb((.0,-1.093,7.62),(.33,.24,.33),"ffcf36",8,4)
    o.done()

if __name__=='__main__':
    begin()
    bake(apricot_pie,'Pie')
    bake(roll,'Roll')
    crumbs()
    summer()
    finish('props/wafer')
