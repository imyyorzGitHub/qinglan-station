"""Assemble static occluders for art/porcelain.cpp, including eight chairs.
Run with blender -b art/town/parlour.blend -P art/parlour_bake.py.
Geometry is in metres with Y up. The portable teacups and lights are
shaded at runtime. Clear and coloured glass transmit the direct component.
"""
from pathlib import Path
from math import pi
from mathutils import Vector,Matrix
import bpy,struct
vertices=[]
indices=[]
identity=Matrix.Identity(4)
places=[(-2.45,1.284),(-2.45,-.004),(-1.842,-1.329),(-.619,-1.329),
        (.619,-1.329),(1.842,-1.329),(2.45,-.004),(2.45,1.284)]
seats=[]
for i,(x,z) in enumerate(places):
    turn=Matrix.Rotation(pi*.5 if i<2 else -pi*.5 if i>5 else 0.,4,'Y')
    seats.append(Matrix.Translation((x,0,z))@turn@Matrix.Translation((0.,0.,-.498)))
for o in bpy.context.scene.objects:
    if o.type!='MESH':continue
    item,kind=o.name.split('_',1)
    if item not in ('Bayroom','Entryway','Vestibule','Harvest','Canteen','Remnants','Beams','Willow'):continue
    if kind in ('Glow','Glass','Cloth'):continue
    o.data.calc_loop_triangles()
    for shift in seats if item=='Willow' else [identity]:
        base=len(vertices)
        for v in o.data.vertices:
            p=o.matrix_world@v.co
            vertices.append(shift@Vector((p.x,p.z,-p.y)))
        for t in o.data.loop_triangles:
            indices.append(tuple(base+i for i in t.vertices))
dest=Path(__file__).resolve().parents[1]/'build'/'parlour.bin'
with dest.open('wb') as f:
    f.write(struct.pack('<II',len(vertices),len(indices)))
    for p in vertices:f.write(struct.pack('<fff',*p))
    for t in indices:f.write(struct.pack('<III',*t))
print('Parlour',len(vertices),'positions',len(indices),'triangles',flush=True)
