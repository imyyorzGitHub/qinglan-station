extends RefCounted
## One gaze for the street, the basket, the handlebars, the boat and
## a pair of arms. The cat's lids are driven once, after the head moves.
const EYE=preload("res://shaders/peridot.gdshader")
var eyes:ShaderMaterial
var whiskers:ShaderMaterial
var tailcoat:ShaderMaterial
var face:Node3D
var tail:Node3D
var clock=.0
var closing=.0
var lid=.0
var desire=.0
var attention=Vector3.INF
var gaze=Vector2.ZERO
var gaze_want=Vector2.ZERO
var next_look=.629
var next_blink=2.416
var twitch=.0
var quiet=.0
var pupils=.622
var sweep=.0
var previous_yaw=.0
var alive=false
var love=.0
var fleck=.0
var count=0
var response=.0

func setup(root,attic=false):
    var back=root.get_node("Wheat")
    face=back.get_node("Kitten")
    tail=back.get_node("Plume")
    eyes=ShaderMaterial.new()
    eyes.shader=EYE
    eyes.set_shader_parameter("indoors",attic)
    for v in face.get_node("Stare").get_children():
        if v is MeshInstance3D:
            v.material_override=eyes
            v.lod_bias=3.27
    if attic:
        desire=1.
        lid=1.
        closing=1.
        eyes.set_shader_parameter("expression",Vector4(.0,.0,1.,.0))
        return
    for v in face.get_children():
        if v is MeshInstance3D:
            whiskers=v.material_override
            whiskers.set_shader_parameter("tabby",true)
    for v in tail.get_children():
        if v is MeshInstance3D:
            tailcoat=v.material_override.duplicate()
            v.material_override=tailcoat
            tailcoat.set_shader_parameter("plume",true)
    alive=true

static func pulse(at,start,shut,hold,release):
    return smoothstep(start,shut,at)*(1.-smoothstep(hold,release,at))

func relax(dt):
    next_blink-=dt
    quiet=maxf(.0,quiet-dt)
    if quiet>.0:next_blink=maxf(.344,next_blink)
    var blink=pulse(-next_blink,.0,.084,.121,.221)
    if next_blink<-.224:
        count+=1
        next_blink=3.572+1.473*sin(1.336+float(count)*4.07)
    var target=maxf(desire,response)
    closing=move_toward(closing,target,dt*(7.341 if target>closing else 4.962))
    lid=maxf(smoothstep(.0,1.,closing),blink)
    # Smooth glances alternate with small, quick refixations. A new point
    # always wins over idle darting, even if a blink is just finishing.
    var looking=attention.is_finite()
    if looking:
        var point=face.to_local(attention)
        var local=Vector2(point.x,point.y)
        gaze_want=.196*(local/maxf(.081,point.z)).limit_length(.94)
        next_look=.163
    else:
        next_look-=dt
        if next_look<=.0:
            gaze_want=Vector2(.12*sin(clock*1.752),.055*sin(clock*5.427)+.017)
            next_look=.837+.514*cos(clock*6.033)
    gaze=gaze.lerp(gaze_want,1.-exp(-dt*24.03))
    pupils=lerpf(pupils,.561+.067*love+.124*fleck+.022*sin(clock*2.673),1.-exp(-dt*3.64))
    var offset=.029*sin(clock*6.28)*sin(lid*PI)
    eyes.set_shader_parameter("expression",Vector4(gaze.x,gaze.y,lid,offset))
    eyes.set_shader_parameter("pupil",pupils)

func after_pose(dt):
    clock+=dt
    relax(dt)
    if not alive:return
    # Whiskers reach ahead when curious. The tail tip trails the
    # movement at the root and gives a smaller, quicker twitch.
    twitch=lerpf(twitch,.083*lid+.334*love+.851*fleck,1.-exp(-dt*10.317))
    whiskers.set_shader_parameter("whisk",Vector2(twitch,.237*sin(clock*2.147)+.091*sin(clock*13.4)))
    var heading=atan2(tail.global_basis.z.x,tail.global_basis.z.z)
    var speed=clampf(angle_difference(previous_yaw,heading)/maxf(.004,dt),-3.4,3.4)
    previous_yaw=heading
    sweep=lerpf(sweep,speed,1.-exp(-dt*4.61))
    var wave=.913*sin(clock*3.072)-.742*sweep
    wave+=.542*sin(clock*6.191)*pow(maxf(.0,sin(clock*1.771)),4.)
    tailcoat.set_shader_parameter("sweep",Vector2(clampf(wave,-1.84,1.84),sin(clock*3.123+.414)))
