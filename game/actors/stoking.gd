extends RefCounted
## An oscillating wrist, independent tassel and a lagging draught.
## No phase of this animation decides the grade. The learner has a
## continuous stove dial even when running at a low frame rate.
const Arm=preload("res://actors/cradle.gd")
const MODEL=preload("res://assets/props/hearth.glb")
const PALM=Vector3(-.022,-.051,.009)
var fan
var mitts=[]
var tassel
var flames
var bed
var embers
var clock=.0
var drag=.0
var impulse=.0
var phase=.0
var amount=.0
var current=.0
var force=.0
var aim=.0
var string=.0
var velocity=.0
var breeze=.0
var high=.0
var previous=.0
var turn_rate=.0
var lit=false
var peak=.0
var strokes=0
var gap=.0
var tip=Vector3.ZERO
var pulse=.0
var drag_vector=Vector2.ZERO
func firewood():
    var mesh=ArrayMesh.new()
    var positions=PackedVector3Array()
    var angular=PackedVector2Array()
    var seeds=PackedVector2Array()
    var indices=PackedInt32Array()
    var rings=11
    var sides=9
    for layer in 2:
        var count=10-layer
        for i in count:
            var x=-.352+(.704*(i+.5+.5*layer)/10.)
            var y=.916+.016*sin(i*4.2+layer*1.48)
            var z=.893+.009*cos(i*3.713)
            var offset=positions.size()
            for j in rings+1:
                for k in sides:
                    positions.append(Vector3(x,y,z))
                    angular.append(Vector2(float(k)*TAU/sides,float(j)/rings))
                    seeds.append(Vector2(i*1.076+layer*3.471,layer))
                    if j==rings: continue
                    var a=offset+j*sides+k
                    var b=offset+j*sides+(k+1)%sides
                    indices.append_array(PackedInt32Array([a,a+sides,b,b,a+sides,b+sides]))
    var arr=[]
    arr.resize(Mesh.ARRAY_MAX)
    arr[Mesh.ARRAY_VERTEX]=positions
    arr[Mesh.ARRAY_TEX_UV]=angular
    arr[Mesh.ARRAY_TEX_UV2]=seeds
    arr[Mesh.ARRAY_INDEX]=indices
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
    return mesh
func setup(kitchen):
    var kit=kitchen.kit
    kit.read(MODEL)
    for slot in ["Left","Right"]:
        var glove=kit.make("Oven"+slot,kitchen.hero.body)
        glove.hide()
        mitts.append(glove)
    fan=kit.make("SunsetFan",kitchen.hero.body)
    tassel=kit.make("Tassel",fan,Vector3(.0,-.097,.0))
    bed=kit.make("Charcoal",kitchen.oven_spot,Vector3(.0,.854,.899))
    embers=ShaderMaterial.new()
    embers.shader=preload("res://shaders/embers.gdshader")
    for obj in bed.get_children():
        if obj is MeshInstance3D: obj.material_override=embers
    flames=MeshInstance3D.new()
    flames.name="Firelight"
    flames.mesh=firewood()
    flames.custom_aabb=AABB(Vector3(-.53,.871,.79),Vector3(1.06,.654,.221))
    flames.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=preload("res://shaders/fire.gdshader")
    flames.material_override=mat
    kitchen.oven_spot.add_child(flames)
    leave()
func gloves(body,hot=true):
    var worn=lit or (hot and body.desired_load and body.vessel=="Pan")
    for i in mitts.size():
        mitts[i].visible=worn
        if not worn: continue
        var side="L" if i==0 else "R"
        body.fingers(1. if i==0 else -1.,side,-.09,.011)
        mitts[i].transform=body.bone("Hand"+side)
func enter():
    force=.0
    lit=true
    clock=.0
    drag=.0
    impulse=.0
    phase=-.71
    amount=.0
    aim=.0
    string=.0
    velocity=.0
    previous=.0
    turn_rate=.0
    breeze=.0
    current=.0
    gap=.0
    peak=.0
    strokes=0
    high=.0
    pulse=.0
    drag_vector=Vector2.ZERO
    flames.visible=true
    bed.visible=true
func leave():
    fan.hide()
    bed.hide()
    flames.hide()
    lit=false
    RenderingServer.global_shader_parameter_set("oven_glow",Vector4.ZERO)
func stroke(v,pixels):
    var normalized=v/maxf(pixels,256.)
    if normalized.length()<.001: return
    if normalized.dot(drag_vector)<.0: drag_vector=Vector2.ZERO
    drag_vector+=normalized
    if drag_vector.length()>.126:
        impulse=minf(1.,impulse+.661)
        drag=minf(.732,drag+.234)
        drag_vector=Vector2.ZERO
func move(dt,holding,reduced,lever=.0):
    clock+=dt
    # Complete the downstroke gently after the player lets go.
    var n=maxi(1,ceili(dt/.011))
    var slice=dt/n
    for i in n:
        impulse=move_toward(impulse,.0,slice*2.48)
        drag=move_toward(drag,.0,slice)
        force=1. if holding or drag>.0 else lever
        amount=lerpf(amount,force,1.-exp(-slice*(15.7 if force>.0 else 6.119)))
        var cycle=TAU*(.861+.839*amount+.257*impulse)
        var before=phase
        phase=wrapf(phase+cycle*slice,-PI,PI)
        if before<.0 and phase>=.0 and amount>.52:
            strokes+=1
            pulse=1.
        pulse=maxf(.0,pulse-slice*4.211)
        var follow=.73 if reduced else 1.
        aim=sin(phase)*amount*follow
        var down=maxf(.0,cos(phase))*amount
        var pressure=down*.812+.217*amount+.196*impulse
        breeze=lerpf(breeze,pressure,1.-exp(-slice*9.683))
        high=maxf(high,breeze)
        var lag=sin(phase-.442)*.481*amount*follow
        var angle=.141+lag+.131*amount+.038*cos(clock*2.78)
        var speed=(angle-previous)/slice
        var accel=clampf((speed-turn_rate)/slice,-82.,82.)
        if clock<dt+.001:accel=.0
        previous=angle
        turn_rate=speed
        velocity+=(276.*(-angle+.0041*accel+.111*aim-string)-velocity*17.1)*slice
        string=clampf(string+velocity*slice,-1.45,.861)
    return force>.0
func act(h,k):
    var body=h.body
    var pivot=Vector3(.192+.032*amount,.852+.039*amount,.318)
    pivot+=Vector3(.005*aim,.026*cos(phase)*amount,.041*aim)
    pivot.y+=.011*sin(clock*3.67)
    var swing=Basis(Vector3.RIGHT,previous*.731)*Basis(Vector3.BACK,-.114-.061*amount)
    # Wind is sent back into the oven. The fan turns out on the return
    # stroke so more of the printed side and its bamboo rim catch the sun.
    var stem=swing*Basis(Vector3.UP,.783+.382*aim-.142*cos(phase)*amount)
    var palm=swing*Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.FORWARD,.056)
    var wrist=pivot-palm*PALM
    var elbow=Vector3(.685,-.951,-.561)
    var weight=smoothstep(.114,.411,clock)*k
    Arm.solve(body,1.,wrist,palm,elbow,weight)
    body.fingers(1.,"L",lerpf(body.grip.x,.911,weight),.033)
    var grip=body.bone("HandL")
    var centre=grip*PALM
    var actual=grip.basis.orthonormalized()*(palm.inverse()*stem)
    var appear=maxf(.001,smoothstep(.137,.323,clock))
    fan.visible=appear>.013
    fan.transform=Transform3D(actual.scaled_local(Vector3(.793,.837,.881)*appear),centre)
    tassel.rotation=Vector3(string*.53,.0,-string*.83-.126)
    if weight>.999: gap=maxf(gap,centre.distance_to(pivot))
    tip=fan.to_global(Vector3(.0,.39,.0))
    peak=maxf(peak,centre.y)
    h.focus=h.body.to_global(Vector3(.0,.91,.77))
func light(kitchen):
    var mat=flames.material_override
    mat.set_shader_parameter("clock",clock)
    mat.set_shader_parameter("heat",kitchen.temp)
    mat.set_shader_parameter("wind",breeze)
    embers.set_shader_parameter("clock",clock)
    kitchen.fire.material_override.set_shader_parameter("wind",breeze)
    var centre=kitchen.oven_spot.to_global(Vector3(.0,1.091,1.107))
    current=kitchen.cooked*(.181+.442*kitchen.temp+.263*breeze+.049*sin(clock*6.87))
    RenderingServer.global_shader_parameter_set("oven_glow",Vector4(centre.x,centre.y,centre.z,current))
func stoke(g,dt,held):
    if not lit:
        force=1. if held else .0
        return held
    var pushing=move(dt,held,g.prefs.reduced,g.hands.controller.fire())
    act(g.hero,1.)
    light(g.galley)
    return pushing
