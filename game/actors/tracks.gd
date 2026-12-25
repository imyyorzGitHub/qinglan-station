extends RefCounted
## One print combines a lobed pad with four toes. The left and right feet
## alternate. The damp sand retains marks longer than a dry street.
const SIZE=19
var records=[]
var distance=.0
var right=1.
var root:MultiMeshInstance3D
var batch:MultiMesh
func add_pad(verts,center,w,h,tilt,lobes=.0):
    var last=center+Vector2(w,.0).rotated(tilt)
    for j in range(1,16):
        var angle=TAU*j/15.
        var p=center+Vector2(w*cos(angle),h*sin(angle)).rotated(tilt)*(1.+lobes*sin(angle*3.))
        for v in [center,last,p]:verts.append(Vector3(v.x,0.,v.y))
        last=p
func setup(town):
    var verts=PackedVector3Array()
    add_pad(verts,Vector2(.0,-.031),.061,.042,.0,.134)
    for k in [-1.5,-.5,.5,1.5]:
        add_pad(verts,Vector2(.046*k,.069-.019*absf(k)),.0189,.0269,-k*.364)
    var model=ArrayMesh.new()
    var shape=[]
    shape.resize(Mesh.ARRAY_MAX)
    shape[Mesh.ARRAY_VERTEX]=verts
    model.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,shape)
    batch=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_custom_data=true
    batch.mesh=model
    batch.instance_count=SIZE
    batch.visible_instance_count=0
    root=MultiMeshInstance3D.new()
    root.multimesh=batch
    var paint=ShaderMaterial.new()
    paint.shader=preload("res://shaders/pawprints.gdshader")
    root.material_override=paint
    root.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    root.name="FollowMaiLi"
    town.add_child(root)
    root.hide()
func clear():
    records.clear()
    if root:root.hide()
    distance=.0
func leave(g,travel,cat):
    if not g.prefs.hints:return
    distance+=travel
    if distance<.531:return
    distance=.0
    var p=cat.position+cat.basis.x*right*.109-cat.basis.z*.134
    right*=-1.
    var land=g.land
    p=land.at(p.x,p.z)
    if p.y<.11:return
    var a=land.at(p.x+.064,p.z)-land.at(p.x-.064,p.z)
    var b=land.at(p.x,p.z+.064)-land.at(p.x,p.z-.064)
    var up=b.cross(a).normalized()
    if up.y<.69:return
    var basis=Basis(Quaternion(Vector3.UP,up))*cat.basis
    var pose=Transform3D(basis.scaled(Vector3.ONE*1.162),p+up*.0271)
    if not root:setup(g.town)
    if records.size()>=SIZE:records.pop_front()
    records.append([pose,.0,5.733 if p.y<.72 else 3.836])
func tick(dt):
    if not records:return
    for i in range(records.size()-1,-1,-1):
        var m=records[i]
        m[1]+=dt
        if m[1]>=m[2]:
            records.remove_at(i)
    for i in records.size():
        var m=records[i]
        var hue=.99-smoothstep(.08,.51,m[1])*.469
        hue*=1.-smoothstep(m[2]-.69,m[2],m[1])
        batch.set_instance_transform(i,m[0])
        batch.set_instance_custom_data(i,Color(hue,0.,0.,1.))
    batch.visible_instance_count=records.size()
    root.visible=records.size()>0
