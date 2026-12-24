"""Height of the two pastries at two millimetre intervals.

Run against the very same showcase meshes as the counter in Godot. Use
the first ray hit on the lattice, the fruit or the curved edges of a roll.
Local coordinates use positive Z towards the viewer in the game.
"""
from pathlib import Path
import struct
import bpy
from mathutils.bvhtree import BVHTree

def bake_pastries():
    output=Path(__file__).resolve().parents[1]/'game/assets/props/glaze.field'
    deps=bpy.context.evaluated_depsgraph_get()
    data=[]
    for name in ['Pie','Roll']:
        trees=[BVHTree.FromObject(obj,deps) for obj in bpy.data.objects
               if obj.type=='MESH' and obj.name.startswith(name+'_')]
        assert trees, name
        for j in range(-64,65):
            for i in range(-64,65):
                height=0
                for tree in trees:
                    hit=tree.ray_cast((i*.002,-j*.002,.37),(0.,0.,-1.),.37)[0]
                    if hit:height=max(height,hit.z)
                data.append(round(height*100000.))
        top=max(data[-129*129:])
        print('height',name,top,'hundredths of a mm')
        assert 8800<top<23000
    output.write_bytes(struct.pack('<%dH'%len(data),*data))
    print('Built',output.name,output.stat().st_size)

if __name__=='__main__':
    bake_pastries()
