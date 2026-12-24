"""blender --background --factory-startup --python-exit-code 1 -P tests/check_art.py"""
from pathlib import Path
import json
import struct
import bpy

root = Path(__file__).resolve().parents[1]
models = root/'game/assets/models'
assert bpy.app.background, 'Use Blender in background mode only.'

def inspect_glb(filename):
    with (models/filename).open('rb') as f:
        magic, ver, length = struct.unpack('<4sII',f.read(12))
        assert magic==b'glTF' and ver==2 and length==(models/filename).stat().st_size
        size, kind=struct.unpack('<I4s',f.read(8))
        assert kind==b'JSON'
        data=json.loads(f.read(size))
    assert not any('uri' in item for item in data['buffers'])
    for mesh in data['meshes']:
        for part in mesh['primitives']:
            assert all(key in part['attributes'] for key in ('POSITION','NORMAL','COLOR_0'))
    names={entry['name'] for entry in data['nodes'] if 'mesh' in entry}
    print(filename,len(names),'colored mesh nodes')
    return names

def inspect_scene(filename,glbs,required):
    bpy.ops.wm.open_mainfile(filepath=str(root/'art'/filename),load_ui=False,use_scripts=False)
    assert bpy.context.scene.camera is not None
    objs={o.name:o.data for o in bpy.context.scene.objects if o.type=='MESH'}
    assert required<=set(objs),required-set(objs)
    assert glbs==set(objs),(glbs-set(objs),set(objs)-glbs)
    count=0
    for name,mesh in objs.items():
        assert len(mesh.vertices)>0 and len(mesh.polygons)>0,name
        colors=mesh.color_attributes.get('Color')
        assert colors and colors.domain=='POINT' and len(colors.data)==len(mesh.vertices)
        count+=len(mesh.vertices)
    print(filename,len(objs),'mesh objects,',count,'vertices, editable color attributes OK')

scene = inspect_glb('village.glb')
player = inspect_glb('courier.glb')
yard = inspect_glb('freight.glb')
assert not scene.intersection(player)
inspect_scene('Qinglan.blend',scene|player,{'Courier','CanvasSails','Railcar','Gull'})
inspect_scene('Freight.blend',yard,{'SunPass','SeaPass','VoidPass','Rails','Seafront'} |
              {f'{part}{i}' for i in range(4) for part in ['Wagon','Guest','Parcel','Stall']})
print('Blender and glTF sets match.')
