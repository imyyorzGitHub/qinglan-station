extends RefCounted
## A single point on the bridle carries the load. The circle at the end
## of the wooden reel coincides with the first vertex of the line.
const Air=preload("res://systems/downwind.gd")
const ThreadLight=preload("res://shaders/kite_line.gdshader")
const Fabric=preload("res://shaders/skyfish.gdshader")
const Stock=preload("res://assets/props/skyfish.glb")
const SAMPLES=23
var flight=Air.new()
var fish:Node3D
var cloth:ShaderMaterial
var string:MeshInstance3D
var strand=ImmediateMesh.new()
var outline=ShaderMaterial.new()
var little=false
var ratio=1.
var paid=.0
var bend=Vector3.ZERO
var live=false
var has_stamp=false

func build(g,tiny=false,scale=1.,parent=null):
    little=tiny
    ratio=scale
    var kit=g.town.kit
    if not kit.parts.has("Skyfish"):kit.read(Stock)
    fish=kit.make("Skyfish",g.town if parent==null else parent)
    cloth=ShaderMaterial.new()
    cloth.shader=Fabric
    cloth.set_shader_parameter("blue",float(little))
    cloth.set_shader_parameter("quiet",.36 if g.prefs.reduced else 1.)
    for geom in fish.get_children():
        geom.material_override=cloth
        geom.lod_bias=1.231
        geom.extra_cull_margin=1.44
        geom.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    kit.miniature("SmallCarp",fish,12.67 if parent==null else 7.159,0.,cloth)
    if parent!=null:return
    string=MeshInstance3D.new()
    g.town.add_child(string)
    outline.shader=ThreadLight
    string.material_override=outline
    string.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    string.mesh=strand
    sleep()
func print_wings(g):
    if not cloth:return
    has_stamp=not little and not g.book.emblem.is_empty() and g.seal.art.canvas!=null
    cloth.set_shader_parameter("printed",has_stamp)
    if has_stamp:cloth.set_shader_parameter("print_image",g.seal.art.canvas.paper())
    cloth.set_shader_parameter("quiet",.36 if g.prefs.reduced else 1.)
func sleep():
    fish.hide()
    string.hide()
    live=false
func launch(where,amount,trim):
    flight.launch(where,amount,1.743 if little else .241,trim)
    fish.show()
    string.show()
    bend=Vector3.ZERO
    live=true
    pose()
func tick(dt,where,speed):
    flight.tick(dt,where,speed)
    pose()
func pose():
    fish.transform=Transform3D(flight.face.scaled(Vector3.ONE*ratio),flight.knot)
    cloth.set_shader_parameter("playhead",flight.time+flight.seed)
    cloth.set_shader_parameter("filling",flight.taut)
    cloth.set_shader_parameter("afterturn",flight.trailing)

# Analytic length of a parabolic bow, with end points a chord d apart
# and midpoint h off that chord. Five Newton steps handle loose loops.
static func arc(d:float,h:float)->float:
    if h<.000001:return d
    var k=4.*h
    return .5*(sqrt(d*d+k*k)+d*d/k*asinh(k/maxf(.0001,d)))
static func solve(d:float,l:float)->float:
    var slack=maxf(.0,l-d)
    if slack<.00001:return .0
    var h=sqrt(.375*d*slack+.25*slack*slack)
    for i in 4:
        var line=arc(d,h)
        var slope=(sqrt(d*d+16.*h*h)-line)/maxf(h,.00001)
        h=maxf(.0001,h+(l-line)/maxf(slope,.001))
    return h
func trail(dt,cam,dusk,far,playmate):
    if not live:return
    var start=flight.pivot
    var end=flight.knot
    var off=end-start
    var d=off.length()
    if d<.023:
        string.hide()
        return
    var eye=cam.global_position
    var gap=eye.distance_squared_to(start)
    if gap>1980.:
        string.hide()
        return
    string.show()
    outline.set_shader_parameter("playmate",playmate)
    var own=1. if not little and not far else .0
    var dir=off/d
    var side=Vector3.DOWN+.094*flight.wind
    var axis=side.slide(dir).normalized()
    var amount=solve(d,flight.reach)
    var sag=axis*(amount+.012*d/(1.+flight.pull*.171))
    var rate=1.-exp(-16.44*dt)
    var wave=clampf(flight.slack*2.31,.0,1.)
    bend=bend.lerp(sag,rate)
    var bow=bend.slide(dir).normalized()*sag.length()
    var p=dir.cross(axis)
    var hue=Color("ffedbc") if not little else Color("d1fff7")
    var n=10 if far or gap>281. else SAMPLES
    var last=start
    strand.clear_surfaces()
    strand.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
    paid=.0
    for i in n+1:
        var t=float(i)/n
        var k=4.*t*(1.-t)
        var cross=p*wave*.018*sin(7.63*t-flight.time*7.411)
        var site=start+off*t+k*(bow+cross)
        var normal=(off+4.*(1.-2.*t)*bow).cross(eye-site).normalized()
        var width=clampf(.00176+.00089*eye.distance_to(site),.00211,.02143)
        paid+=last.distance_to(site)
        last=site
        var colour=hue.darkened(.071+.142*dusk+.113*smoothstep(11.,38.,sqrt(gap)))
        strand.surface_set_uv(Vector2(paid,own))
        strand.surface_set_color(colour)
        strand.surface_add_vertex(site+normal*width)
        strand.surface_set_color(colour.darkened(.315))
        strand.surface_add_vertex(site-normal*width)
    strand.surface_end()
