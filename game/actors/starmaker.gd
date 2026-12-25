extends RefCounted
## The hand-cranked miniature and the airborne companion share one set
## of articulated paper panels. No mesh or material state is shared.
const FORM=preload("res://assets/actors/skywhale.glb")
const LANTERN=preload("res://shaders/skywhale.gdshader")
const BRUSH=preload("res://assets/textures/ochre.png")
const SURFACES=["Washi","Frame","Spec","Blink","Glass","Wing","WingGold","Fluke","FlukeGold","Cabin","Lamplight","Halo"]
const PILOT=Vector3(-.4,2.579,2.)
const GUEST=Vector3(.4,2.579,2.)
var whale:Node3D
var mats=[]
var clock=.0
var phase=.0
var cabinet=false
var shade=Vector4(4.,.0,4.,.0)
var seat:ShaderMaterial
var flash=.0
var lamps=100.
var current=1.
var twilight=1.
var weight=1.
var bank=.0
var wink=.0
func build(host,tiny=false):
    whale=FORM.instantiate()
    host.add_child(whale)
    cabinet=tiny
    whale.name="PaperWhale"
    for piece in whale.find_children("*","MeshInstance3D",true,false):
        var surface=String(piece.name).get_slice("_",1)
        var layer=SURFACES.find(surface)
        assert(layer>=0,"Unpainted lantern part: "+surface)
        var mat=ShaderMaterial.new()
        if surface=="Halo":
            mat.shader=preload("res://shaders/halation.gdshader")
        else:
            mat.shader=LANTERN
            mat.set_shader_parameter("layer",layer)
            mat.set_shader_parameter("brush",BRUSH)
        if surface=="Cabin":seat=mat
        piece.material_override=mat
        piece.extra_cull_margin=3.72
        piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mats.append(mat)
    light()
    return whale
func release():
    if is_instance_valid(whale):whale.queue_free()
    whale=null
    mats.clear()
    seat=null
func light():
    var u=Vector4(phase,weight,bank,wink)
    var v=Vector4(lamps,current,twilight,1. if cabinet else .0)
    if seat:seat.set_shader_parameter("riders",shade)
    for mat in mats:
        mat.set_shader_parameter("tide",u)
        mat.set_shader_parameter("show",v)
        mat.set_shader_parameter("clock",clock)
func step(dt,pace=1.):
    clock+=dt
    phase+=(1.143+1.57*pace)*dt
    var close=fposmod(clock,7.96)
    wink=smoothstep(1.572,1.704,close)*(1.-smoothstep(1.796,2.062,close))
    wink=maxf(wink,smoothstep(5.045,5.167,close)*(1.-smoothstep(5.25,5.481,close)))
    light()
