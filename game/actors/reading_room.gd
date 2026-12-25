extends RefCounted
## Tabletop measurements, window, guests and camera share the same
## room transform. Local +Z faces the open side of the cutaway.
const Kit=preload("res://world/kit.gd")
const Plan=preload("res://systems/lamps.gd")
const STOCK=preload("res://assets/town/parlour.glb")
const LIGHT=preload("res://shaders/lamproom.gdshader")
const BASE=Vector3(-4.292,2.356,-5.54)
const SURFACE={"Parquet":1,"Came":2,"Cloth":3,"Leaves":4,"Walnut":5,"Brass":6,"Rug":7,"Runner":8,"China":9,"Glass":10,"Glow":11,
    "Lens":12,"Enamel":13,"Bloom":14,"Infusion":15}
var kit=Kit.new()
var g
var root:Node3D
var chairs=[]
var pads=[]
var service=preload("res://actors/tea_service.gd").new()
var coats={}
var illumination
var hidden=[]
var warmth=[Vector4.ZERO,Vector4.ZERO,Vector4.ZERO]
const LAMPCOATS=["berry_lamp","honey_lamp","mint_lamp"]
var elapsed=.0
var camera
var tagged=[]
var pendulum
var eaves
var ship
var portrait

func support(_where):
    return BASE.y+.009

func material(face:String,unique=false):
    var kind=SURFACE.get(face,0)
    if not unique and coats.has(kind):return coats[kind]
    var m=ShaderMaterial.new()
    m.shader=LIGHT
    m.set_shader_parameter("kind",kind)
    if kind==11:m.set_shader_parameter("awake",1.)
    m.set_shader_parameter("hearth",BASE)
    m.set_shader_parameter("paper",Kit.A)
    m.set_shader_parameter("washes",Kit.B)
    if illumination:
        m.set_shader_parameter("baked",true)
        m.set_shader_parameter("field",illumination)
    if unique:tagged.append(m)
    else:coats[kind]=m
    return m

func make(key,pos=Vector3.ZERO,yaw=.0,scale1=1.,here=null,unique=[]):
    var group=Node3D.new()
    group.name=key
    (root if here==null else here).add_child(group)
    group.position=pos
    group.rotation.y=yaw
    group.scale=Vector3.ONE*scale1
    for record in kit.parts[key]:
        var shape=MeshInstance3D.new()
        shape.name=record[0]
        shape.mesh=record[1]
        shape.transform=record[2]
        shape.material_override=material(record[0],record[0] in unique)
        shape.lod_bias=1.167 if not g.soft else .657
        shape.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        group.add_child(shape)
    return group

func attach(game):
    if is_instance_valid(root):return
    g=game
    camera=g.lens.cam
    root=Node3D.new()
    root.name="ReadingRoom"
    g.land.add_child(root)
    root.position=BASE
    root.rotation.y=PI
    var bytes=FileAccess.get_file_as_bytes("res://assets/nature/lamplight.field").decompress(1600*896*4,FileAccess.COMPRESSION_ZSTD)
    illumination=ImageTexture.create_from_image(Image.create_from_data(1600,896,false,Image.FORMAT_RGBA8,bytes))
    kit.read(STOCK)
    make("Bayroom")
    make("Entryway")
    eaves=make("Beams")
    make("Canteen")
    make("Remnants")
    ship=make("Keel",Vector3(-4.14,1.55,1.98),PI*.5)
    pendulum=make("Ticktock",Vector3(4.049,1.557,-1.91),-PI*.5)
    make("Harvest")
    for i in 8:
        chairs.append(make("Willow",Plan.chair(i),Plan.angle(i)))
    for i in 9:
        pads.append(make("Trivet",Plan.xyz(Plan.PADS[i],Plan.TRAY)))
    service.attach(self)
    root.hide()

func omit(node):
    if not node or not node.visible:return
    hidden.append(node)
    node.hide()

func show():
    if g.town.meadow.mat:g.town.meadow.mat.set_shader_parameter("parlour",true)
    root.show()
    RenderingServer.global_shader_parameter_set("window_light",Vector4(BASE.x,BASE.y,BASE.z,1.))
    omit(g.town.bakery)
    service.stamp(g)
    for item in g.town.green.root.get_children():
        if item.position.z<.0 or item.get_meta("uphill",false):omit(item)

func leave():
    RenderingServer.global_shader_parameter_set("window_light",Vector4.ZERO)
    for key in LAMPCOATS:RenderingServer.global_shader_parameter_set(key,Vector4.ZERO)
    if g.town.meadow.mat:g.town.meadow.mat.set_shader_parameter("parlour",false)
    root.hide()
    for item in hidden:
        if is_instance_valid(item):item.show()
    hidden.clear()

func illuminate(mat,where):
    mat.set_shader_parameter("boots",where)
    mat.set_shader_parameter("tick",elapsed)
    mat.set_shader_parameter("west",warmth[0])
    mat.set_shader_parameter("mast",warmth[1])
    mat.set_shader_parameter("east",warmth[2])

func roof():
    eaves.visible=camera.global_position.y<BASE.y+3.329
func light(dt,where):
    roof()
    service.tick(self,dt)
    pendulum.rotation=Vector3(.0,-PI*.5,.233*sin(elapsed*3.543))
    elapsed+=dt*(.23 if g.prefs.reduced else 1.)
    for i in 3:
        var src=warmth[i]
        var point=root.to_global(Vector3(src.x,src.y,src.z))
        RenderingServer.global_shader_parameter_set(LAMPCOATS[i],Vector4(point.x,point.y,point.z,src.w))
    for m in coats.values():illuminate(m,where)
    for m in tagged:illuminate(m,where)
