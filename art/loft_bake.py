"""Small static visibility volume for the attic.
Run blender -b art/town/attic.blend -t 2 -P art/loft_bake.py.
One tile per 6.25 cm of elevation. This is spatial lighting data, independent
of screen size and camera. The model's albedo remains entirely editable.
"""
from pathlib import Path
import bpy, numpy as np, zlib, math, time
from mathutils.bvhtree import BVHTree
from mathutils import Vector
start=time.time()
points=[]
faces=[]
for o in bpy.context.scene.objects:
    if o.type!="MESH" or o.name.startswith("Lid_") or o.name.endswith(('_Glow','_Brass','_Cloth')): continue
    o.data.calc_loop_triangles()
    off=len(points)
    for v in o.data.vertices:
        p=o.matrix_world@v.co
        q=Vector((p.x,p.z,-p.y))
        points.append(q)
    for t in o.data.loop_triangles:
        idx=tuple(off+i for i in t.vertices)
        faces.append(idx)
tree=BVHTree.FromPolygons(points,faces,all_triangles=True)
ray=tree.ray_cast
def direction(i,n):
    a=i*2.3999632297
    x=1.-(i+.5)*2./n
    r=math.sqrt(1-x*x)
    return Vector((r*math.cos(a),x,r*math.sin(a)))
# Fibonacci sphere for soft bounce, plus two angular sizes of the sun.
samples=tuple(direction(i,36) for i in range(36))
angles=[Vector((.204,.579,-1.)).normalized(),Vector((.19,.274,-1.)).normalized()]
day=[(angles[0]+v*.021).normalized() for v in samples[2::6]]
dusk=[(angles[1]+v*.021).normalized() for v in samples[2::6]]
lamps=[Vector(q) for q in [(-1.82,.947,-2.22),(-2.08,2.901,-.43),(2.43,2.812,-.74),(4.197,1.65,.733)]]
def sun(q,dirs):
    for i in (0,3):
        if ray(q,dirs[i],9.)[0] is not None: break
    else: return 255
    if ray(q,dirs[2],9.)[0] is not None and ray(q,dirs[4],9.)[0] is not None: return 0
    return 42*sum(ray(q,d,9.)[0] is None for d in dirs)
def lamp(p):
    lit=0.
    for l in lamps:
        d=l-p
        r=d.length
        if r>3.7: continue
        if r<.211 or ray(p,d.normalized(),max(.1,r-.21))[0] is None: lit+=1./(1.+r*r)
    return min(255,round(lit*220))
out=np.zeros((8*96,10*160,4),dtype=np.uint8)
for j in range(80):
    h=(j+.5)/16.
    ybase=(j//10)*96
    xbase=(j%10)*160
    for k in range(96):
        z=(k+.5)/16.-3.
        for i in range(160):
            x=(i+.5)/16.-5.
            p=Vector((x,h,z))
            near=.0
            for d in samples:
                r=ray(p,d,.84)[3]
                if r is not None: near+=(1.-r/.84)**1.37
            ao=round(255.*(1.-near/len(samples)))
            key=sun(p,day) if z>-.2 or (z>-2.56 and -2.96<x<2.04) else 0
            set_=sun(p,dusk) if z>-.2 or (z>-2.56 and -2.96<x<2.04) else 0
            out[ybase+k,xbase+i]=[ao,lamp(p),key,set_]
    if j%4==3: print('row',j+1,'of 80',round(time.time()-start,1),'s',flush=True)
data=zlib.compress(out.tobytes(),9)
dest=Path(__file__).resolve().parents[1]/'game/assets/nature/loft.field'
dest.write_bytes(data)
print('Loft illumination',len(data),flush=True)
