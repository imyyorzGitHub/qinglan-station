extends RefCounted
## One visibility value per street counter. Material instances used for
## hand-held objects are never faded. Sub-pixel proxies stay independent
## because the follow lens is always inside the near tier at this range.
var root:Node3D
var local:Transform3D
var volumes=[]
var pigments={}
var surfaces={}
var labels=[]
var level=.0
var blocked=false
var strength=.0
var previous=-1.
var kit

func setup(library,where:Node3D,boxes):
    root=where
    local=where.global_transform.affine_inverse()
    kit=library
    for row in boxes:
        var size=Vector3(row[3],row[4],row[5])
        volumes.append(AABB(Vector3(row[0],row[1],row[2])-size*.5,size))
    attach(root)

func attach(source:Node3D):
    var shared=kit.materials.values()
    for mesh in source.find_children("*","GeometryInstance3D",true,false):
        if mesh is Label3D:
            labels.append([mesh,mesh.modulate.a,mesh.outline_modulate.a])
            continue
        if not mesh is MeshInstance3D or String(mesh.name).begins_with("Small"):continue
        var mat=mesh.material_override
        if not mat is ShaderMaterial:continue
        if mat in shared:
            if not pigments.has(mat):
                pigments[mat]=mat.duplicate()
            mat=pigments[mat]
            mesh.material_override=mat
        elif mat.shader in [kit.SURFACE,kit.SOFT_SURFACE]:
            # A loose topping or a new purchase may also be carried.
            continue
        elif mat.shader not in [preload("res://shaders/theatre.gdshader"),
                preload("res://shaders/maple.gdshader"),preload("res://shaders/fizz.gdshader"),
                preload("res://shaders/petal.gdshader")]:
            continue
        if not surfaces.has(mat):
            surfaces[mat]=true
            mat.set_shader_parameter("counter_cut",strength)

func lighting():
    # Mode changes update shared paint. Refresh the local variants
    # without swapping these materials out from under animated meshes.
    for original in pigments:
        var mat=pigments[original]
        if mat.shader==original.shader:continue
        mat.shader=original.shader
        for param in ["horizon","texture_a","texture_b","kind","dry"]:
            mat.set_shader_parameter(param,original.get_shader_parameter(param))
        mat.set_shader_parameter("counter_cut",strength)

func covers(eye:Vector3,stand:Vector3,wide:bool)->bool:
    var from=local*eye
    var base=local*stand
    var toward=base-from
    var side=Vector3.UP.cross(toward).normalized()
    var extra=.089 if wide else .0
    for volume in volumes:
        var b:AABB=volume
        if b.grow(.098+extra).has_point(from):return true
        # Test the face, the chest and the grip on a carried parcel.
        # Shorten the rays near the body, so a player behind a till
        # sees the counter in front of her even in a three-quarter shot.
        var reach=maxf(.01,toward.length())
        var stop=maxf(.0,1.-.114/reach)
        var box=b.grow(.027+extra)
        for h in [1.477,1.159,.809]:
            var end=from.lerp(base+Vector3.UP*h,stop)
            if box.intersects_segment(from,end)!=null:return true
            var arm=side*(.212 if h>1.024 else .131)
            if box.intersects_segment(from,end+arm)!=null or box.intersects_segment(from,end-arm)!=null:return true
    return false

func frame(eye,stand,follow,instant,dt):
    if follow and root.is_visible_in_tree() and stand.distance_squared_to(root.global_position)<144.:
        blocked=covers(eye,stand,blocked)
        var target=1. if blocked else .0
        level=target if instant else move_toward(level,target,dt/(.129 if blocked else .235))
    else:
        level=.0
        blocked=false
    if level==previous:return
    previous=level
    strength=smoothstep(.0,1.,level)
    for mat in surfaces:mat.set_shader_parameter("counter_cut",strength)
    for tag in labels:
        tag[0].modulate.a=tag[1]*(1.-strength)
        tag[0].outline_modulate.a=tag[2]*(1.-strength)
