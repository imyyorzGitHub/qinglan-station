extends RefCounted
## The shore cart stays on its wheels between shows. The working
## mechanism, cast and fold-out panorama only have to travel to the GPU
## during a performance.
const SHOW=preload("res://assets/props/magiclantern.glb")
const SURFACE=preload("res://shaders/theatre.gdshader")
const SCREEN=preload("res://assets/textures/river.png")
const GRAIN=preload("res://assets/textures/ochre.png")
const PIGMENTS=["Cedar","Brass","Pearl","Velvet","Swag","PaperSky","Card","Wax","Ribbon","Meadows"]
const S=preload("res://systems/spool.gd")
const POS=Vector2(10.426,20.416)
const YAW=-.19
const KEY=Vector3(.8048,1.043,.259)
const B=Vector3(.89413,1.222,.259)
const C=Vector3(.71522,1.2274,.259)
const CLOCK=Vector3(.796,1.485,.264)
const KNOB=Vector3(.0,.108,.083)
const RADIUS=.108
const FRAME=Vector3(-.25,1.292,.0)
const STAND=Vector3(1.252,.0,.391)
const APPROACH=Vector3(.512,.0,1.041)
const PAINTER=Vector3(-1.351,.0,.326)
var root
var kit
var g
var gear=[]
var dial
var peg
var rod
var paint={}
var scenery=preload("res://actors/windtheatre.gd").new()
var q=preload("res://actors/starmaker.gd").new()
var t=.0
var lit=.93
var curtain=.0
var key_angle=.0
var part=0
var eye=Vector3.ZERO
var aim=Vector3.ZERO
var fov=.0
static func register(town):
    var side=Basis(Vector3.UP,YAW)
    var p=town.land.at(POS.x,POS.y)
    var gate=p+side*APPROACH
    var cart=p+side*Vector3(-.044,.0,-.123)
    town.landmarks["lantern"]=town.land.at(gate.x,gate.z)
    town.block(cart.x,cart.z,1.131,.469,2.036,YAW)
func shade(life):
    if life.point.distance_squared_to(root.position)>276.:return
    for s in [-1.,1.]:
        var at=spot(Vector3(-.04+s*1.062,.0,-.11))
        var ankle=spot(Vector3(-.04+s*.816,.0,.19))
        life.contact(at,.342,.714,root.rotation.y,.52)
        life.contact(ankle,.277,.26,root.rotation.y,.637)
    life.contact(root.position,2.827,1.633,root.rotation.y,.59)
func get_paint(surface):
    if not paint.has(surface):
        var n=PIGMENTS.find(surface)
        assert(n>=0,"Unassigned pigment "+surface)
        var ink=ShaderMaterial.new()
        ink.shader=SURFACE
        ink.set_shader_parameter("layer",n)
        ink.set_shader_parameter("stains",GRAIN)
        ink.set_shader_parameter("river",SCREEN)
        paint[surface]=ink
    return paint[surface]
func make(form,pos=Vector3.ZERO,host=root):
    var p=kit.make(form,host,pos,.0,1.,36.)
    for m in p.get_children():
        m.material_override=get_paint(String(m.name))
        if m.name=="Velvet":m.extra_cull_margin=.91
        m.lod_bias=2.17
        m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return p
func setup(game,position=POS,yaw=YAW):
    g=game
    kit=g.town.kit
    if not kit.parts.has("WonderShow"):kit.read(SHOW)
    root=Node3D.new()
    root.name="WindUpStage"
    g.town.add_child(root)
    root.position=g.land.at(position.x,position.y)
    root.rotation.y=yaw
    make("PepperCart")
    make("WonderShow")
    gear=[make("TideCog24",KEY),make("TideCog16",B),make("TideCog17",C)]
    dial=make("Minute",CLOCK)
    peg=make("ClockPeg",CLOCK-Vector3.BACK*.006)
    rod=make("Turnkey",KEY+Vector3.BACK*.027)
    curtain=.0
    drive(.0,.0,3.,.74)
    kit.miniature("SmallTheatre",root,11.46,36.)
func open():
    if q.whale:return
    scenery.build(self)
    q.build(root,true)
    q.phase=.871
    q.clock=.0
    q.current=1.
    q.twilight=.67
    q.lamps=98.
    q.weight=.644
func close():
    curtain=.0
    scenery.close()
    q.release()
    drive(.0,.0,3.,.71)
func spot(where):
    var pos=root.to_global(where)
    return g.land.at(pos.x,pos.z)
func grip():
    return rod.to_global(KNOB)
func point(p):
    return g.lens.cam.unproject_position(root.to_global(p))
func hit(at):
    var origin=root.to_local(g.lens.cam.project_ray_origin(at))
    var dir=root.global_basis.inverse()*g.lens.cam.project_ray_normal(at)
    if absf(dir.z)<.001:return Vector2.INF
    var goal=origin+dir*((KEY.z+.11-origin.z)/dir.z)
    return Vector2(goal.x-KEY.x,goal.y-KEY.y)
static func phase(n,m,u,v,rotation):
    var p=v-u
    var a=atan2(p.x,p.y)
    return ((m+n)*a+(m-1)*PI-n*rotation)/m
static func tick(x):
    return deg_to_rad(-135.+clampf(x,.0,5.)*54.)
func drive(crank,minutes,limit,light):
    key_angle=TAU*crank
    var b=phase(24.,16.,KEY,B,key_angle)
    var c=phase(24.,17.,KEY,C,key_angle)
    gear[0].rotation.z=-key_angle
    gear[1].rotation.z=-b
    gear[2].rotation.z=-c
    rod.rotation.z=-key_angle
    peg.visible=is_finite(limit)
    if peg.visible:peg.rotation.z=-tick(limit)
    dial.rotation.z=-tick(minutes)
    lit=light
    for mat in paint.values():mat.set_shader_parameter("state",Vector4(curtain,light,t,minutes))
func animate(dt,s):
    t+=dt
    part=s.part
    curtain=move_toward(curtain,1.,dt*1.041)
    var duration=s.x
    var press=S.bounds(part)[1]
    var brightness=.935
    if part==S.SHORT:
        brightness=1.-.782*smoothstep(2.47,3.,s.x)
    elif part==S.OIL:brightness=.647
    elif part>=S.HAT:press=INF
    if is_inf(press) and part<S.HAT:duration=minf(duration,5.)
    drive(s.crank,duration,press,brightness)
    if q.whale:
        var p=s.x
        var x=lerpf(.16,-.447,p/5.)
        var z=-.059
        var y=1.353
        var yaw=-1.137
        var r=.057
        if part>=S.LOOP and part<=S.OIL:
            x=-.167+.105*cos(p*PI*.43)
            y+=.038*sin(p*1.307)
            yaw=-1.03+.252*sin(p*1.38)
            r=.065
        if part>=S.HAT:
            x=-.188
            yaw=-1.326
            r=.0738
            y=1.29
            z=.034
        var pose=Vector3(.053*sin(1.86*t),yaw,.033*sin(1.376*t))
        q.whale.transform=Transform3D(Basis.from_euler(pose).scaled(Vector3.ONE*r),
            Vector3(x,y+.016*sin(1.713*t)+.004*cos(4.77*t),z))
        q.lamps=float(s.seats())
        q.current=brightness
        q.step(dt,.267)
        scenery.clockwork(dt,s)
func scene(view):
    eye=Vector3(.083,1.319,2.524)
    aim=Vector3(.079,1.326,.0)
    fov=37.46
    match view:
        "invite":
            eye=Vector3(.176,1.402,3.579)
            aim=Vector3(.0,1.163,.0)
            fov=36.8
        "present":
            eye=Vector3(.341,1.57,2.447)
            aim=Vector3(-.821,1.29,.104)
            fov=33.45
        "final":
            eye=Vector3(-.567,1.471,1.457)
            aim=Vector3(-.242,1.316,.021)
            fov=38.1
        "work":
            eye=Vector3(-.368,1.534,2.54)
            aim=Vector3(.146,1.321,.013)
            fov=37.25
        "velvet":
            eye=Vector3(-.431,1.282,1.521)
            aim=Vector3(-.243,1.297,.0)
            fov=37.81
        "lamp":
            eye=Vector3(.278,1.448,.84)
            aim=Vector3(-.309,1.326,.0)
            fov=31.64
        "dial":
            eye=Vector3(.161,1.445,1.084)
            aim=Vector3(.744,1.492,.242)
            fov=36.36
        "key":
            eye=Vector3(.487,1.226,.947)
            aim=Vector3(.806,1.049,.26)
            fov=37.63
        "peek":
            eye=Vector3(-1.146,1.287,1.633)
            aim=Vector3(.78,1.251,.324)
            fov=36.341
        "cart":
            eye=Vector3(-1.775,1.354,3.697)
            aim=Vector3(.0,1.054,.0)
            fov=36.
    eye=root.to_global(eye)
    aim=root.to_global(aim)
func camera(view,duration=.0):
    scene(view)
    g.lens.staging(eye,aim,fov,duration)
