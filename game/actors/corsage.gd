extends RefCounted
## One assembly for three scenes. A fresh stalk starts at the pin in the
## workroom. The very same recipe is scaled down for a coat or a hat.
const Posy=preload("res://systems/posy.gd")
const Paper=preload("res://shaders/petal.gdshader")
const Wash=preload("res://assets/textures/ochre.png")
const SIZE=[1.,.976,1.074,1.,.944,.97]
const RADII=[.043,.045,.041,.031,.039,.041]
var kit
var root:Node3D
var pin:Node3D
var bow:Node3D
var heads=[]
var wires=[]
var types=[]
var dye=-1
var paper
var metal
static func paint(type):
    var mat=ShaderMaterial.new()
    mat.shader=Paper
    mat.set_shader_parameter("type_of",type)
    mat.set_shader_parameter("wash",Wash)
    return mat
static func recolour(node,mat,gleam=null):
    for piece in node.get_children():
        if piece is MeshInstance3D:
            piece.material_override=gleam if gleam and piece.name=="Turned" else mat
func make(atelier,parent,study=false):
    kit=atelier
    root=Node3D.new()
    root.name="Pin"
    parent.add_child(root)
    if study:
        paper=paint(1)
        metal=paint(3)
    pin=part("SprigPin")
    return self
func part(key):
    var node=kit.make(key,root)
    if paper:recolour(node,paper,metal)
    return node
func empty():
    if is_instance_valid(root):root.queue_free()
    root=null
    heads=[]
    wires=[]
    types=[]
    bow=null
    dye=-1
func tint(n):
    if dye==n:return
    if is_instance_valid(bow):bow.queue_free()
    dye=n
    bow=part("Satin"+str(n))
    bow.position=Vector3(.0,.022,.0)
func fit(q):
    if not q:
        root.hide()
        return
    root.show()
    dress(int(q[0]),q[1])
func dress(colour,flowers):
    tint(colour)
    while heads.size()>flowers.size():
        heads.pop_back().queue_free()
        wires.pop_back().queue_free()
        types.pop_back()
    for i in flowers.size():
        var row=flowers[i]
        var type=int(row[0])
        if i==types.size():
            types.append(type)
            heads.append(part("Tissue"+str(type)))
            wires.append(part("SprigWire"))
        elif types[i]!=type:
            heads[i].queue_free()
            types[i]=type
            heads[i]=part("Tissue"+str(type))
        adjust(i,row)
    bow.visible=not flowers.is_empty()
static func center(i,row):
    var p=Posy.point(row)
    return Vector3(p.x,.041-.112*p.y+.0031*i,-p.y)
static func facing(row):
    var p=Posy.point(row)
    var roll=-(p.x*.916)
    var spin=row[3]*Posy.RADIANS-atan2(p.x,p.y)*.896
    return Basis(Vector3.BACK,roll)*Basis(Vector3.RIGHT,.243-.82*p.y)*Basis(Vector3.UP,spin)
func adjust(i,row):
    var top=center(i,row)
    # Only neighbours in contact layer up. Leave space for the centre of a
    # small flower instead of burying it in the larger one's underside.
    for j in i:
        var p=heads[j].position
        if Vector2(p.x-top.x,p.z-top.z).length()<.075:
            top.y=maxf(top.y,p.y+.0084)
    aim(i,top,facing(row),SIZE[types[i]])
func aim(i,top,rot,unit):
    var base=Vector3(((i%3)-1)*.0026,.008+.00169*i,.0)
    var u=top-base
    var side=u.cross(Vector3.UP).normalized()
    if u.length()<.001 or side.length_squared()<.009:return
    var front=u.normalized()
    var t=Basis(side,front.cross(side).normalized(),-front)
    wires[i].transform=Transform3D(t.scaled_local(Vector3(1.,1.,u.length()*10.)),base)
    heads[i].transform=Transform3D(rot.scaled(Vector3.ONE*unit),top)
func shadows(desk):
    var tr=desk.global_transform.affine_inverse()*root.global_transform
    var list=PackedVector4Array()
    for i in Posy.MAXIMUM:
        if i>=heads.size():list.append(Vector4.ZERO)
        else:
            var head=tr*heads[i].position
            list.append(Vector4(head.x,head.z,head.y,RADII[types[i]]*tr.basis.x.length()))
    return list
