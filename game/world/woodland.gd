extends RefCounted
## Far foliage is reconstructed from four sides and the top of each species.
const W=192
const SET=["Lime","Oak","Golden","Fir","Italian","Bush","Brush"]
const SIZE=[9.12,10.48,8.91,8.68,10.45,3.84,3.84]
const MID=[3.56,3.96,3.23,3.63,4.51,.46,.46]
const LEAVES=preload("res://shaders/woodland.gdshader")
const PATH="res://assets/nature/leaflight.field"
var groups={}
var mesh
var mat
var records=[]
var shapes={}
func build():
    if not FileAccess.file_exists(PATH): return false
    var length=W*W*20*SET.size()
    var data=FileAccess.get_file_as_bytes(PATH).decompress(length,FileAccess.COMPRESSION_ZSTD)
    if data.size()!=length: return false
    var studies=Image.create_from_data(W*5,W*SET.size(),false,Image.FORMAT_RGBA8,data)
    studies.generate_mipmaps()
    mat=ShaderMaterial.new()
    mat.shader=LEAVES
    mat.set_shader_parameter("studies",ImageTexture.create_from_image(studies))
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for side in 5:
        var front=Vector3.BACK.rotated(Vector3.UP,side*PI*.5) if side<4 else Vector3.UP
        var top=Vector3.UP if side<4 else Vector3.FORWARD
        var right=top.cross(front)
        var center=Vector3.UP*(.183 if side==4 else .0)
        for v in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(0,1),Vector2(1,0),Vector2(1,1)]:
            st.set_uv(v)
            st.set_uv2(Vector2(float(side),0.))
            st.set_normal(front)
            st.add_vertex(center+right*(v.x-.5)+top*(.5-v.y))
    mesh=st.commit()
    return true
func collect(parent,parts):
    if not build(): return
    for i in SET.size():
        for entry in parts[SET[i]]:
            shapes[entry[1]]=i
    for prop in parent.get_children():
        if prop.get_child_count()<1: continue
        var first=prop.get_child(0)
        if not first is MeshInstance3D or not shapes.has(first.mesh): continue
        var i=shapes[first.mesh]
        var cell=Vector2i(floori(prop.position.x/27.),floori(prop.position.z/27.))
        if not groups.has(cell): groups[cell]=[]
        var detail=Node3D.new()
        detail.name="Branches"
        for part in prop.get_children():
            prop.remove_child(part)
            detail.add_child(part)
        prop.add_child(detail)
        var center=prop.transform*(Vector3.UP*MID[i])
        var pose=Transform3D(prop.transform.basis.scaled(Vector3.ONE*SIZE[i]),center)
        groups[cell].append([i,detail,pose])
    for cell in groups:
        var children=groups[cell]
        var batch=MultiMesh.new()
        batch.transform_format=MultiMesh.TRANSFORM_3D
        batch.use_custom_data=true
        batch.mesh=mesh
        batch.instance_count=children.size()
        var stamps=MultiMeshInstance3D.new()
        stamps.multimesh=batch
        stamps.set_meta("uphill",cell.y<0)
        stamps.material_override=mat
        stamps.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for index in children.size():
            var entry=children[index]
            batch.set_instance_transform(index,entry[2])
            batch.set_instance_custom_data(index,Color(float(entry[0]),.0,.0,1.))
            records.append([entry[2].origin,entry[1],batch,index,entry[0]])
        parent.add_child(stamps)
    groups.clear()
    shapes.clear()
var recent=Vector3(1100.,0.,960.)
var last_level=-1
func update(camera:Vector3,level:int):
    if level==last_level and recent.distance_squared_to(camera)<.076: return
    last_level=level
    recent=camera
    var trees=[12.72,21.7,33.8,56.][level]
    var shrubs=[7.38,12.11,19.24,34.][level]
    for rec in records:
        var cutoff=trees if rec[4]<5 else shrubs
        var edge=cutoff+(1.06 if rec[1].visible else -.83)
        var near_view=camera.distance_squared_to(rec[0])<edge*edge
        if rec[1].visible==near_view: continue
        rec[1].visible=near_view
        rec[2].set_instance_custom_data(rec[3],Color(float(rec[4]),0. if near_view else 1.,0.,1.))
