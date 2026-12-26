extends RefCounted
## Counter and sliding gauges. The same world coordinates drive the handles,
## the liquid, pointer picking and the rack focus. No cut to a menu scene.
const Stock=preload("res://systems/bottler.gd")
const Pigment=preload("res://actors/corsage.gd")
const Lenses=preload("res://shaders/fizz.gdshader")
const Model=preload("res://assets/props/seltzer.glb")
const Face=preload("res://assets/fonts/bold.otf")
const Pen=preload("res://assets/fonts/brush.ttf")
const X=-2.395
const Z=20.873
const ANGLE=2.84
const GAUGE=1.0032
const STEP=.005162
const WIDTH=.28
const RACK=.067
const GLOW=["ff9f1a","46b899","d95b18","db483a","e4a127","ae4918"]
const HALO=["fff674","d9ff7e","ffbc38","ffb232","ffe63f","ffac33"]
const CLUES=["柠 1   蜜 1","柠 1","蜜 1","柠 2   蜜 1"]
var g
var kit
var camera
var root
var truck
var face
var hanging
var small
var shutters
var support
var labels=[]
var costs=[]
var slides=[]
var digits=[]
var meters=[]
var stock=[]
var valves=[]
var needles=[]
var levels=[.0,.0,.0,.0,.0,.0]
var speed=[.0,.0,.0,.0,.0,.0]
var dials=[.0,.0,.0,.0,.0,.0]
var target=[.0,.0,.0,.0,.0,.0]
var clock=.0
var enamel
var brass
var pointers=[]
var selling=false
var focus=0
var route=0
var near=false
var stamp=0
static func install(town):
    var land=town.land
    var part=land.at(X,Z,.108)
    var rot=Basis(Vector3.UP,ANGLE)
    var foot=part+rot*Vector3(.0,.0,1.224)
    town.landmarks["fountain"]=land.at(foot.x,foot.z)
    town.block(X,Z,1.254,.618,2.662,ANGLE)
    return part
static func x_of(i):
    return -.42+i*WIDTH
func piece(key,node,position=Vector3.ZERO):
    var obj=kit.make(key,node,position)
    if key not in ["Spritz"]:
        if not enamel:
            enamel=Pigment.paint(1)
            brass=Pigment.paint(3)
        for mesh in obj.get_children():
            if not mesh is MeshInstance3D:continue
            mesh.lod_bias=1.57
            mesh.material_override=brass if mesh.name=="Brass" else enamel
    return obj
func line(where,txt,p,size,col="fff4cc",brush=false):
    var label=Label3D.new()
    label.text=txt
    label.font=Pen if brush else Face
    label.font_size=96
    label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    label.modulate=Color(col)
    label.outline_size=0
    label.position=p
    label.pixel_size=size/96.
    label.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    where.add_child(label)
    return label
func well(position,r,h,k):
    var water=MeshInstance3D.new()
    var tube=CylinderMesh.new()
    tube.radial_segments=32 if k>=4 else 28
    tube.top_radius=.5
    tube.bottom_radius=.5
    tube.height=1.
    tube.rings=1
    water.mesh=tube
    water.position=position+Vector3.UP*h*.5
    water.scale=Vector3(2.*r,h,2.*r)
    var mat=ShaderMaterial.new()
    mat.shader=Lenses
    var dye=Color(GLOW[k])
    var sun=Color(HALO[k])
    mat.set_shader_parameter("concentrate",Vector3(dye.r,dye.g,dye.b))
    mat.set_shader_parameter("light_top",Vector3(sun.r,sun.g,sun.b))
    mat.set_shader_parameter("reservoir",k>=4)
    mat.set_shader_parameter("seed",4.89+.67*k)
    mat.set_shader_parameter("factor",r/h)
    water.material_override=mat
    water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    face.add_child(water)
    meters.append(mat)
func setup(game,base):
    g=game
    kit=g.town.kit
    camera=g.lens.cam
    root=Node3D.new()
    g.town.add_child(root)
    root.name="TideSoda"
    root.position=base
    root.rotation.y=ANGLE
    if not kit.parts.has("Spritz"):kit.read(Model)
    truck=piece("Spritz",root)
    hanging=piece("FizzSign",root,Vector3(.0,1.916,.804))
    line(hanging,"海 风 汽 水",Vector3(0.,-.003,.038),.193,"fff6d2",true)
    face=piece("SpritzWorks",root)
    kit.miniature("SmallSoda",root,12.76,47.)
    small=Node3D.new()
    face.add_child(small)
    piece("DraftCap",small)
    for j in 4:
        var x=x_of(j)
        var grip=piece("GaugeSleeve",small)
        slides.append(grip)
        pointers.append(piece("MeterClip",grip))
        well(Vector3(x,GAUGE,RACK),.0816,STEP*80.,j)
        line(small,Stock.DRINKS[j],Vector3(x,1.566,.133),.064,"fffada")
        var price=line(small,"",Vector3(x,1.499,.134),.04888,"ffe68d")
        costs.append(price)
        var label=line(grip,"0",Vector3(.0,.001,.119),.0493)
        digits.append(label)
        var units=line(small,CLUES[j],Vector3(x,.9213,.2589),.041,"6a3826")
        labels.append(units)
    for j in 2:
        var s=2.*j-1.
        well(Vector3(.75*s,1.0356,.00461),.1429,.3967,j+4)
        stock.append(line(small,"",Vector3(s*.746,.922,.2589),.044,"793b23"))
        var tap=piece("FizzValve",small,Vector3(.826*s,1.121,.122))
        tap.scale=Vector3.ONE*.821
        valves.append(tap)
    shutters=piece("NewFlavour",small,Vector3(.42,1.252,.213))
    line(shutters,"等第二班船",Vector3(.0,-.092,.013),.031,"ffefc2")
    change(0,Stock.EMPTY)
func set_near(v):
    near=v
    hanging.visible=v
    small.visible=v
func set_air(t):
    if not is_instance_valid(root):return
    var d=root.global_position.distance_squared_to(camera.global_position)
    root.visible=d<46.*46.
    if not root.visible:return
    face.visible=d<29.*29.
    set_near(d<12.4*12.4)
    if not near or g.prefs.reduced:return
    hanging.rotation.x=.015+.039*sin(t*1.958)+.026*cos(t*1.191)
func update_display(q):
    var rem=Stock.spare(route,q)
    for j in 4:
        target[j]=q[j]/80.
        digits[j].text=Stock.amount(q[j])
    for j in 2:
        var count=rem[j]
        target[j+4]=count/80.
        stock[j].text=Stock.SYRUPS[j]+" "+Stock.amount(count)+" 勺"
func change(which,q):
    route=which
    for j in 4:
        costs[j].text=Stock.amount(Stock.PRICES[route][j])+" 枚 / 升"
        slides[j].visible=j<Stock.number(route)
    shutters.visible=route==0
    update_display(q)
    flow(.0,true)
func flow(dt,force=false):
    clock+=dt
    for k in 6:
        var distance=target[k]-levels[k]
        var pull=1.-exp(-dt*17.71)
        var surge=minf(1.,absf(distance)*5.)
        levels[k]+=distance*pull
        if k>3:dials[k]+=distance*pull*TAU*1.74
        speed[k]=maxf(surge,speed[k]*exp(-dt*5.27))
        if force or g.prefs.reduced:
            speed[k]=.0
            levels[k]=target[k]
        var mat=meters[k]
        mat.set_shader_parameter("level",levels[k])
        mat.set_shader_parameter("motion",speed[k])
        mat.set_shader_parameter("clock",.0 if g.prefs.reduced else clock)
        if k<4:
            slides[k].position=Vector3(x_of(k),GAUGE+STEP*80.*levels[k],RACK)
            pointers[k].visible=selling and k==focus
        else:valves[k-4].rotation.z=dials[k]
func where(p):
    return root.to_global(p)
func shot(eye,aim,angle,instant=false):
    if instant:g.lens.staging(where(eye),where(aim),angle,.0)
    else:g.lens.track(where(eye),where(aim),angle)
func front(instant=false,slide=.0):
    var eye=Vector3(.0,1.519,1.959)
    var aim=Vector3(.0,1.219,.133)
    if slide>.0:g.lens.staging(where(eye),where(aim),36.3,slide)
    else:shot(eye,aim,36.3,instant)
func street(instant=false):
    shot(Vector3(2.27,1.59,3.746),Vector3(.06,1.214,.03),38.04,instant)
func on_screen(p):
    return camera.unproject_position(where(p))
