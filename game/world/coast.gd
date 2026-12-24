extends Node3D
## Side-on coastal route, walkable from the post office to the station.
signal reached(index: int)
const VILLAGE = preload("res://assets/models/village.glb")
const COURIER = preload("res://assets/models/courier.glb")
const PAINT = preload("res://shaders/paint.gdshader")
const WASH = preload("res://shaders/wash.gdshader")
const HORIZON = preload("res://shaders/horizon.gdshader")
const SITES = [Vector2(-14,3.15),Vector2(-1,4.2),Vector2(11,4.8),Vector2(24,3.45)]
const DOORS = [Vector2(-13.05,.24),Vector2(-1,-.45),Vector2(11,-.48),Vector2(24,.84)]
const BOUNDS = Rect2(-18.4,.04,46.96,4.72)
# Low walls, flower pots, cats and the edge of the station awning.
# Each mark defines X, minimum walkable Z and a flat half-width.
const FRONT = [Vector3(-16.35,.87,.68),Vector3(-14.3,.37,1.75),Vector3(-12.56,.61,.23),
    Vector3(-11.67,.64,.41),Vector3(-10.47,.41,.14),Vector3(-4.50,.41,.15),
    Vector3(-2.18,.25,.25),Vector3(6.142,.54,.20),Vector3(8.3,.45,.16),
    Vector3(19.33,.93,.15),Vector3(20.39,1.41,.63),Vector3(24.,1.27,3.87),
    Vector3(25.36,1.53,.13),Vector3(27.71,1.34,.51)]
var camera: Camera3D
var courier: Node3D
var root_actor: Node3D
var body: Dictionary = {}
var village: Node3D
var sky_mat: ShaderMaterial
var sun: DirectionalLight3D
var mill: Node3D
var train: Node3D
var gulls: Array[Node3D]=[]
var flags: Array[Node3D]=[]
var materials: Dictionary={}
var clock: float = 0
var can_walk := false
var title := true
var focus := -1
var target_index := -1
var destination := Vector2.ZERO
var has_dest := false
var speed := Vector2.ZERO
var pad := Vector2.ZERO
var running := false
var phase := 0.0
var reduced := false
var camera_dist := 9.45
var heading := 0.0
var last_index := 0
var mouse_drag := false
var current := Vector2(-4.37,4.08)
var camera_ready := false
var prev_pitch := 0.0
var marker: MeshInstance3D
var show_points := false
var cached:SubViewport
var render_scale:=Vector2.ONE
var previous_camera:=Transform3D.IDENTITY
var previous_pos:=Vector2(1e3,1e3)
var was_moving:=false
var previous_marker:=Vector2.INF
var waypoints:Array[Vector2]=[]
var light_paint:=false

func redraw_scene():
    if cached and visible:cached.render_target_update_mode=SubViewport.UPDATE_ONCE

func _ready():
    var layer := CanvasLayer.new()
    layer.layer=-20
    add_child(layer)
    var bg:=ColorRect.new()
    layer.add_child(bg)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    sky_mat=ShaderMaterial.new()
    sky_mat.shader=HORIZON
    sky_mat.set_shader_parameter("painting",preload("res://assets/art/sea.png"))
    bg.material=sky_mat
    var env:=WorldEnvironment.new()
    env.environment=Environment.new()
    env.environment.background_mode=Environment.BG_CANVAS
    env.environment.background_canvas_max_layer=-10
    add_child(env)
    sun=DirectionalLight3D.new()
    add_child(sun)
    sun.rotation_degrees=Vector3(-48,-37,0)
    sun.shadow_enabled=true
    sun.shadow_bias=.046
    sun.shadow_normal_bias=1.15
    sun.directional_shadow_max_distance=35
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    camera=Camera3D.new()
    camera.near=.08
    camera.far=110
    camera.fov=44.0
    camera.current=true
    add_child(camera)
    var pigments:=NoiseTexture2D.new()
    var fbm:=FastNoiseLite.new()
    fbm.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
    fbm.frequency=.065
    fbm.fractal_octaves=4
    pigments.noise=fbm
    pigments.width=512
    pigments.height=512
    pigments.seamless=true
    if cached:pigments.changed.connect(redraw_scene)
    for role in ["wood","ground","grass","leaves","figure"]:
        var mat:=ShaderMaterial.new()
        mat.shader=PAINT
        mat.set_shader_parameter("pigments",pigments)
        mat.set_shader_parameter("leaf",role in ["grass","leaves"])
        mat.set_shader_parameter("wind",.042 if role=="leaves" else (.036 if role=="grass" else 0.))
        mat.set_shader_parameter("ground",role=="ground")
        mat.set_shader_parameter("figure",role=="figure")
        materials[role]=mat
    village=VILLAGE.instantiate()
    add_child(village)
    for obj in village.find_children("*","MeshInstance3D",true,false):
        var nm:=str(obj.name)
        var role:="wood"
        if nm.begins_with("Grass") or nm.begins_with("Wildflowers"):
            role="grass"
            obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        elif nm.begins_with("TreeLeaves") or nm=="Hedges": role="leaves"
        elif nm=="RollingMeadow": role="ground"
        obj.material_override=materials[role]
    mill=village.find_child("CanvasSails",true,false)
    train=village.find_child("Railcar",true,false)
    var bird=village.find_child("Gull",true,false)
    gulls.append(bird)
    for i in range(5):
        var g:Node3D=bird.duplicate()
        village.add_child(g)
        g.scale=Vector3.ONE*(.52+.11*i)
        gulls.append(g)
    root_actor=COURIER.instantiate()
    add_child(root_actor)
    for obj in root_actor.find_children("*","MeshInstance3D",true,false):
        body[str(obj.name)]=obj
        obj.material_override=materials.figure
    courier=body["Courier"]
    courier.rotation.y=2.64
    courier.scale=Vector3.ONE*1.06
    var ring := TorusMesh.new()
    ring.outer_radius=.295
    ring.inner_radius=.234
    ring.rings=24
    ring.ring_segments=6
    marker=MeshInstance3D.new()
    marker.mesh=ring
    var ink=StandardMaterial3D.new()
    ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ink.albedo_color=Color("#ffe396")
    marker.material_override=ink
    marker.cast_shadow=0
    add_child(marker)
    marker.hide()
    _update_camera(0,true)
    _pose(0)

func _level(x:float,y:float)->float:
    return .27*sin(x*.34+.2)+.11*cos(.48*y+.4*x)+.1*cos(x*.7)+.042*(y+2)+.11*sin(.55*y-.23*x)

func elevation(x:float,z:float)->float:
    var y:=-z
    var height:=_level(x,y)
    for i in 4:
        var u:float=SITES[i].x
        var v:float=SITES[i].y
        var a:=clampf((abs(x-u)-(2.82 if i in [0,3] else 2.08))/1.8,0.,1.)
        var b:=clampf((abs(y-v)-2.25)/2.5,0.,1.)
        var t:=maxf(a,b)
        height=lerpf(_level(u,v),height,t*t*(3.-2.*t))
    return height

func xyz(v:Vector2,h:float=0.)->Vector3:
    return Vector3(v.x,elevation(v.x,v.y)+h,v.y)

func _process(delta):
    var dt:=minf(delta,.23 if cached else .12)
    clock+=dt*(.18 if reduced else 1.)
    if can_walk:
        _move(dt)
    _pose(dt)
    _update_camera(dt)
    mill.rotation.z=-clock*.307-.515
    train.position.x=50.-fmod(clock*4.+44.,117.)
    for i in gulls.size():
        var t:float=clock*.094+.49*i+1.52
        var g:=gulls[i]
        g.position=Vector3(16.*sin(t)+sin(i*29.)*6.+1.8,6.6+sin(t*2.2+i)*1.47+i*.45,-6.7+cos(t)*4.1-i*1.38)
        g.rotation=Vector3(.08*cos(t*1.7),atan2(sin(t)*4.1,cos(t)*16.),.18*cos(2.2*t+i))
    marker.visible=has_dest and can_walk
    if marker.visible:
        marker.position=xyz(destination,.062)
        marker.scale=Vector3.ONE*(1.+.165*sin(clock*7.4))
    if cached and not title:
        var new_marker=destination if marker.visible else Vector2.INF
        if (current!=previous_pos or was_moving or previous_marker!=new_marker or
                camera.position.distance_to(previous_camera.origin)>.002 or
                not camera.basis.is_equal_approx(previous_camera.basis)):
            redraw_scene()
        previous_camera=camera.transform
        previous_pos=current
        previous_marker=new_marker
        was_moving=speed.length_squared()>.01

func _pose(dt:float):
    var w:=clampf(speed.length()/3.2,0.,1.)
    var a:float=sin(phase)
    var breath:=sin(clock*2.99)
    root_actor.position=xyz(current,.012)
    materials.ground.set_shader_parameter("courier_at",current)
    var ground_y:float=.005*breath + (.038*abs(cos(phase))-.016)*w
    courier.position.y=ground_y
    courier.rotation.x=lerpf(courier.rotation.x,-.105*w,clampf(dt*10.,0.,1.))
    courier.rotation.z=-w*a*.034
    for s in ["L","R"]:
        var u:float=1. if s=="L" else -1.
        var step:float=a*u
        body["Thigh"+s].rotation.x=-.539*step*w
        body["Boot"+s].rotation.x=(.088+.73*maxf(cos(phase)*u,0.))*w
        body["Sleeve"+s].rotation.x=.08+.496*step*w+breath*.022
        body["Wrist"+s].rotation.x=-.19-.43*w
        body["Ribbon"+s].rotation.x=sin(clock*5.86+u)*.18+.21*w
    body.SunHat.rotation.y=sin(clock*1.064)*.17*(1.-w)
    body.SunHat.rotation.x=.04*breath-.052*w
    body.SunHat.rotation.z=.041*sin(clock*1.68)

func _update_camera(dt:float,snap:bool=false):
    var eye:Vector3
    var look:Vector3
    var fov:=48.
    if title:
        eye=Vector3(-7.45,2.82,14.22)
        look=Vector3(-5.26,3.78,-2.5)
        if not reduced and not cached:
            eye.x+=.34*sin(clock*.18)
            eye.y+=.061*sin(clock*.271)
    elif focus>=0:
        var v:Vector2=DOORS[focus]
        var pull:=1.7 if focus==1 or focus==2 else 0.
        eye=Vector3(v.x-1.46,3.34,v.y+10.05+pull)
        look=Vector3(v.x+5.65+pull*.6,2.62+pull*.69,v.y-1.5)
        fov=48.5
    else:
        var x:=current.x
        var ht:=elevation(x,current.y)
        eye=Vector3(x+sin(heading)*camera_dist,ht+camera_dist*.352, current.y+cos(heading)*camera_dist)
        look=Vector3(x,ht+2.085,current.y)
        fov=48.5
    var t:=1.0 if snap or reduced or cached else (1.0-exp(-dt*6.3))
    camera.position=camera.position.lerp(eye,t)
    var basis:=Basis.looking_at((look-eye).normalized(),Vector3.UP)
    camera.quaternion=camera.quaternion.slerp(basis.get_rotation_quaternion(),t)
    camera.fov=lerpf(camera.fov,fov,t)
    var pitch:=camera.rotation.x
    var hf:=.5 + tan(pitch)*.5/tan(deg_to_rad(camera.fov*.5))
    sky_mat.set_shader_parameter("horizon",clampf(hf-.014,.24,.65))
    sky_mat.set_shader_parameter("pan",clampf(camera.position.x*.0017-camera.rotation.y*.126,-.075,.075))
    var size:=get_viewport().get_visible_rect().size
    sky_mat.set_shader_parameter("stretch",clampf(1.77778*size.y/size.x,.87,1.16))

func _move(dt:float):
    var v:=pad + Vector2(float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)))
    var rate:=5.55 if Input.is_key_pressed(KEY_SHIFT) or running else 3.83
    if v.length()>.05:
        has_dest=false
        waypoints.clear()
        v=v.normalized().rotated(-heading)
        target_index=-1
    elif has_dest:
        var next:Vector2=destination if waypoints.is_empty() else waypoints.front()
        var diff:=next-current
        rate=5.28 if target_index>=0 else 4.32
        if diff.length()<=maxf(rate*dt,.064):
            current=next
            if waypoints.is_empty():
                var target:=target_index
                stop()
                if target>=0:reached.emit(target)
                return
            waypoints.pop_front()
            diff=(destination if waypoints.is_empty() else waypoints.front())-current
            rate=minf(rate,diff.length()/maxf(.001,dt))
        v=diff.normalized()
    else: v=Vector2.ZERO
    speed=v*rate
    if speed.length()>.1:
        current=restrict_pos(current+speed*dt)
        courier.rotation.y=lerp_angle(courier.rotation.y,atan2(speed.x,speed.y),1.-exp(-dt*17.))
        phase+=speed.length()*dt*3.54
    else: phase=0

func restrict_pos(p:Vector2)->Vector2:
    p=p.clamp(BOUNDS.position,BOUNDS.end)
    for a in FRONT:
        p.y=maxf(p.y,a.y-maxf(0.,absf(p.x-a.x)-a.z)*.81)
    return p

func lane(x:float)->Vector2:
    return Vector2(x,maxf(1.71,1.95-.66*sin(.28*x+.4)-.23*sin(.69*x)))

func find_route():
    waypoints.clear()
    var distance:=current.distance_to(destination)
    var blocked:=false
    var n:=ceili(distance/.15)
    for i in range(1,n):
        var point:=current.lerp(destination,float(i)/n)
        if restrict_pos(point).y>point.y+.002:
            blocked=true
            break
    # Follow the same winding lane that was used to build the Blender mesh.
    if not blocked and (target_index<0 or distance<6.):return
    var first:=lane(current.x)
    if current.y<first.y-.17:waypoints.append(first)
    var count:=ceili(absf(destination.x-current.x)/2.)
    for i in range(1,count):
        waypoints.append(lane(lerpf(current.x,destination.x,float(i)/count)))
    var last:=lane(destination.x)
    if destination.y<last.y-.17:waypoints.append(last)

func stop():
    speed=Vector2.ZERO
    pad=Vector2.ZERO
    has_dest=false
    waypoints.clear()
    target_index=-1

func go_to(i:int,instant:=false):
    target_index=i
    destination=DOORS[i]+Vector2(0,1.23)
    if instant:
        current=destination
        stop()
        target_index=-1
        courier.rotation.y=PI
        _update_camera(0,true)
    else:
        has_dest=true
        find_route()

func pick_ground(at:Vector2):
    at*=render_scale
    var src=camera.project_ray_origin(at)
    var ray=camera.project_ray_normal(at)
    if ray.y>-.044:return
    var p=src+ray*(elevation(current.x,current.y)-src.y)/ray.y
    for step in 5: p=src+ray*(elevation(p.x,p.z)-src.y)/ray.y
    destination=restrict_pos(Vector2(p.x,p.z))
    target_index=-1
    has_dest=true
    find_route()

func nearest()->int:
    var best:=3.9
    var near:=-1
    for i in 4:
        var d:float=current.distance_to(DOORS[i])
        if d<best:
            best=d
            near=i
    return near

func lessen(value:bool):
    reduced=value
    for m in materials.values():m.set_shader_parameter("breeze",0.0 if value else 1.0)

func set_stamps(journal,groups:Array):
    for f in flags:f.queue_free()
    flags.clear()
    for i in 4:
        var group:Array=groups[i]
        var n=journal.count(group)
        if n==0:continue
        # Gold lanterns over each door remember how many letters were delivered.
        var v:Vector2=DOORS[i]
        var x:float=v.x
        for j in n:
            var m=MeshInstance3D.new()
            var globe=SphereMesh.new()
            globe.radius=.079
            globe.height=.207
            globe.radial_segments=10
            globe.rings=5
            m.mesh=globe
            var mat:=StandardMaterial3D.new()
            mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
            mat.albedo_color=Color("#ffdf70")
            m.material_override=mat
            m.cast_shadow=0
            m.position=xyz(Vector2(x-.27+.184*j,v.y-.032),2.51)
            add_child(m)
            flags.append(m)

func detail(full:bool,moving:=false):
    var cheap=not full or (cached!=null and moving)
    if cheap!=light_paint:
        light_paint=cheap
        for role in materials:
            var mat:ShaderMaterial=materials[role]
            var tex=mat.get_shader_parameter("pigments")
            mat.shader=WASH if cheap else PAINT
            mat.set_shader_parameter("pigments",tex)
            mat.set_shader_parameter("leaf",role in ["grass","leaves"])
            mat.set_shader_parameter("wind",.042 if role=="leaves" else (.036 if role=="grass" else 0.))
            mat.set_shader_parameter("ground",role=="ground")
            mat.set_shader_parameter("figure",role=="figure")
            mat.set_shader_parameter("breeze",0.0 if reduced or cached else 1.0)
    for o in village.get_children():
        if str(o.name).begins_with("Grass_"):o.visible=not cheap
    for g in gulls:g.visible=full
    redraw_scene()

