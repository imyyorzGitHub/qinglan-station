extends RefCounted
## Four paper designs on one sheet. A tiny displacement in the local
## face normal represents the thickness of the layers in a folded stack.
const Sheet=preload("res://actors/crease.gd")
const STOCK=preload("res://shaders/chiyogami.gdshader")
const COLOURS=[
    ["麦粒","ec5038","83322b","ffbc38"],
    ["海燕","127eaa","17486f","ffc844"],
    ["杏花","f07a39","96372e","ffd338"],
    ["柠檬","14a681","146459","ffcb31"]]
var sheet=Sheet.new()
var node:MeshInstance3D
var card:ImmediateMesh
var surface:ShaderMaterial
var current=-1
var last=-1.
var half=Sheet.HALF

func mount(parent,i,span=Sheet.HALF):
    half=span
    node=MeshInstance3D.new()
    node.name="WaxPaper"
    card=ImmediateMesh.new()
    node.mesh=card
    surface=ShaderMaterial.new()
    surface.shader=STOCK
    node.material_override=surface
    parent.add_child(node)
    tint(i)
    return self

func tint(i):
    if current==i:return
    current=i
    var row=COLOURS[i]
    surface.set_shader_parameter("plate",i)
    surface.set_shader_parameter("ink",Color(row[1]))
    surface.set_shader_parameter("shade",Color(row[2]))
    surface.set_shader_parameter("trim",Color(row[3]))

func place(amount):
    if last==amount:return
    last=amount
    sheet.place(floori(amount),fposmod(amount,1.))
    card.clear_surfaces()
    card.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    for f in sheet.facets:
        var v=sheet.positions(f)
        var n:Vector3=(v[1]-v[0]).cross(v[2]-v[0]).normalized()
        var code=f[4]
        var rank=code[2]
        var front=code[3]
        var s=code[4]
        var low=code[5]
        # Order the nested packets on either side of each new fold.
        var z=f[1]
        if sheet.step>=1:
            if not code[0] or sheet.step>=2:z=rank
        if sheet.step>=3:
            var blend=smoothstep(.375,.983,sheet.u) if sheet.step==3 else 1.
            z=lerpf(z,-s*(12.+front*rank),blend)
        if sheet.step>=4 and low:
            var blend=smoothstep(.274,.916,sheet.u) if sheet.step==4 else 1.
            z=lerpf(z,-s*(42.-front*rank),blend)
        if sheet.step>=5:
            var blend=smoothstep(.375,.982,sheet.u) if sheet.step==5 else 1.
            z=lerpf(z,-front*((29. if low else 11.)+front*rank),blend)
        var weight=.00038 if sheet.step<3 else (.00022 if sheet.step==3 else .000143)
        var bias=n*(z*weight*(1. if n.z>=.0 else -1.))
        var col=1.
        if sheet.step>=1:
            col=1. if code[1] else .963
            if code[0]:col=1.
            elif not low:col=.913 if sheet.step<6 else .842
        card.surface_set_normal(n)
        card.surface_set_color(Color(col,col,col))
        for j in 3:
            card.surface_set_uv(f[3][j])
            card.surface_add_vertex((v[j]+bias)*half)
    card.surface_end()

func get_point(side,layer,x,y):
    return node.to_global(sheet.point(side,layer,x,y)*half)

static func finished(parent,index,size=.141):
    var model=load("res://actors/chart.gd").new()
    model.mount(parent,index,size*.5)
    model.place(7.)
    return model.node

static func stow(pastry,index):
    var old=pastry.get_node_or_null("Ship")
    if is_instance_valid(old):old.free()
    var boat=finished(pastry,index,.14)
    boat.name="Ship"
    boat.rotation.y=PI+.16-pastry.rotation.y
    boat.position=boat.basis*Vector3(.0,.012,.128)
    return boat
