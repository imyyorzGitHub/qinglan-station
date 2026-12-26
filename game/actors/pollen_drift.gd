extends RefCounted
## A small evening parade on the actual sea west of the jetty. Lighted
## paper lilies drift slowly in the wake. They belong to this crossing.
## The boat itself returns to the same anchorage on later days.
const Vessel=preload("res://actors/marigold.gd")
const MAX_FLOATS=24
const CAMERAS=["跟船","船头","远眺","俯瞰"]
const COLORS=[Color("ff8546"),Color("ffef97"),Color("ffc74d")]
const POND=Vector3(-8.623,.06,36.861)
const RADIUS=Vector3(5.174,.0,3.609)
const SEND=Vector3(1.132,.592,-.013)
const LAG=.641
const Halo=preload("res://shaders/porch_halo.gdshader")
var g
var rig
var group
var paper=[]
var done=0
var clock=.0
var camera=0
var course=.0
var first=.0
var rocking=.0
var far
var along=false

class Torch:
    var model
    var flame
    var flare
    var corona
    var foam
    var shade
    var start=Vector3.ZERO
    var target=Vector3.ZERO
    var pos=Vector3.ZERO
    var drift=Vector3.ZERO
    var t=.0
    var order=0
    var base=.0
    var last=.0
    var active=false
    func build(r,holder,index):
        var hue=COLORS[index%3]
        model=r.a.kit.make("FlowerBoat"+str(index%3),holder)
        flame=r.a.kit.make("Candle",model,Vector3(.0,.041,.0))
        flare=Vessel.shade(Halo)
        flare.set_shader_parameter("pastel",Vector3(hue.r,hue.g,hue.b))
        var src=QuadMesh.new()
        src.size=Vector2(.524,.524)
        corona=r.object_mesh(flame,src,flare)
        corona.position.y=.043
        var ripple=TorusMesh.new()
        ripple.inner_radius=.117
        ripple.outer_radius=.124
        ripple.rings=27
        ripple.ring_segments=6
        var mat=Vessel.shade(preload("res://shaders/water_ring.gdshader"))
        foam=r.object_mesh(holder,ripple,mat)
        var ground=QuadMesh.new()
        ground.size=Vector2(.716,.791)
        shade=r.object_mesh(holder,ground,Vessel.shade(preload("res://shaders/pollen_pool.gdshader")))
        shade.rotation.x=-PI*.5
        hide()
    func hide():
        active=false
        model.hide()
        foam.hide()
        shade.hide()
    func begin(where,goal,tangent,j):
        active=true
        start=where
        target=goal
        drift=tangent
        pos=goal
        order=j
        t=.0
        base=fmod(2.364*j,TAU)
        model.show()
        model.rotation=Vector3(.0,base,.0)
        model.position=start
        model.scale=Vector3.ONE*.032
        last=-1.
        foam.hide()
        shade.hide()
    func step(r,dt):
        if not active:return
        t+=dt
        var limit=.234 if r.calm else LAG
        var v=clampf(t/limit,.0,1.)
        var a=t-limit
        var damp=smoothstep(.0,.306,v)
        var wet=a>=.0
        var tremble=.0 if r.calm else .014*sin(t*3.314+base)
        if wet:
            if last<.0:
                r.g.sound.play("drop",-5.72,.966+.044*(order%5))
                r.g.hands.controller.feel("surf",.259)
            pos+=dt*(drift*.624*exp(-1.872*a)+Vector3(.041,.0,.034)*exp(-.26*a))
            model.position=pos+Vector3.UP*(tremble*.48+.018*cos(19.822*a)*exp(-3.86*a))
            var ripple=smoothstep(.0,1.496,a)
            foam.position=pos+Vector3.UP*.003
            foam.scale=Vector3.ONE*(1.0+ripple*1.924)
            foam.visible=ripple<1. and not r.calm
            foam.material_override.set_shader_parameter("fade",1.-ripple)
            shade.position=pos+Vector3.UP*.0016
            shade.show()
            shade.material_override.set_shader_parameter("clock",a*.5 if not r.calm else .0)
        else:
            model.position=start.lerp(target,v)+Vector3.UP*v*(1.-v)*(.261 if r.calm else 1.562)
        last=a
        var low=1.-smoothstep(48.,54.,a)
        if low<=.0:
            hide()
            return
        var light=(.798+.127*sin(t*3.126+base))*low
        flare.set_shader_parameter("amount",.8+2.36*light+maxf(.0,1.-absf(a*4.)))
        flare.set_shader_parameter("star",.33*light)
        model.rotation.x=.067*sin(t+base)+.383*sin(v*PI)
        model.rotation.z=.121*sin(2.042*t+base)
        model.rotation.y=base+minf(6.,t*.117)+v*3.642
        flame.rotation.z=-.132*sin(6.54*t+base)-model.rotation.z
        flame.scale.y=.716+.47*light
        model.scale=Vector3.ONE*maxf(.002,low*damp*1.19)

static func track(phase):
    return POND+Vector3(sin(phase),.0,-cos(phase))*RADIUS

func ambient(art,t):
    if not is_instance_valid(art.root):return
    var game=art.g
    var ready=game.book.flowerboat and not along and game.mode not in ["title","fountain","isle","sail","loft","parlour"]
    if not ready:
        if far and far.visible:
            far.hide()
            if game.land.sea_mat and not (rig and rig.active):
                game.land.sea_mat.set_shader_parameter("honey_punt",Vector4(.0,.0,.0,-1.))
        return
    if not far:
        if not art.kit.parts.has("FarPunt"):art.kit.read(Vessel.PATH)
        far=art.kit.make("FarPunt",game.town,Vessel.Berth)
    var move=.0 if game.prefs.reduced else sin(t*1.853)
    far.position.y=Vessel.Berth.y+.023*move
    far.rotation=Vector3(.021*move,Vessel.AZIMUTH+.059*move,.034*move)
    if not far.visible or game.land.sea_mat and absf(rocking-t)>.312:
        far.show()
        rocking=t
        if game.land.sea_mat:
            var q=far.position
            game.land.sea_mat.set_shader_parameter("honey_lights",Vector2.ONE)
            game.land.sea_mat.set_shader_parameter("honey_punt",Vector4(q.x,q.z,far.rotation.y,.0))

func start(boat):
    rig=boat
    g=rig.g
    along=true
    if far:far.hide()
    course=.0
    first=.0
    done=0
    clock=.0
    camera=0
    if not group:
        group=Node3D.new()
        g.town.add_child(group)
        group.name="FlowersOnTheTide"
        for i in MAX_FLOATS:
            var light=Torch.new()
            light.build(rig,group,i)
            paper.append(light)
    group.show()
    rig.fast=.0
    every(.0)
    aim(true)
    g.sound.play("gust2",-8.2,1.218)
    g.sound.play("splash1",-7.,.917,.39)
func stop():
    if not along:return
    along=false
    if group:
        group.hide()
        for p in paper:p.hide()
    rig.fast=.0
func set_camera(by):
    camera=posmod(camera+by,CAMERAS.size())
    g.sound.play("drawer",-7.637,1.346)
    aim(true)
func aim(instant):
    var eye=Vector3(-1.711,1.238,3.629)
    var look=Vector3(.0,.337,.0)
    var lens=34.1
    match camera:
        0:
            var z=0. if rig.calm else sin(clock*.237)
            eye+=Vector3(1.063*z,.283*z,.08*z)
        1:
            eye=Vector3(-2.166,.939,1.578)
            look=Vector3(-1.08,.561,.0)
            lens=36.77
        2:
            eye=rig.home.to_local(rig.home.position+Vector3(1.831,1.301,4.171))
            look.y=.502
            lens=36.04
        3:
            eye=Vector3(.0,6.22,2.77)
            look.x=.73
            lens=43.036
    rig.shot(eye,look,lens,instant)

func water(p):
    var cam=rig.a.camera
    var ray=cam.project_ray_normal(p)
    if ray.y>-.049:return Vector3.INF
    var first1=cam.project_ray_origin(p)
    var v=first1+ray*((POND.y-first1.y)/ray.y)
    var local=rig.home.to_local(v)
    if v.distance_squared_to(rig.home.position)>8.783:return Vector3.INF
    if absf(local.x)<1.627 and absf(local.z)<.837:
        local.z=signf(local.z)*1.357 if absf(local.z)>.027 else 1.357
    if local.x< -1.37:local.z=-1.47 if local.z<.0 else 1.47
    local.x=clampf(local.x,-1.449,2.841)
    return rig.home.to_global(local)

func cast(p=Vector2.INF):
    if first>.0 or not along:return
    var q=water(p) if p.is_finite() else Vector3.INF
    var dir=1. if done%3!=2 or camera==1 else -1.
    if not q.is_finite():
        q=rig.home.to_global(Vector3(.557+sin(done*3.27)*.467,.0,dir*(1.138+.421*absf(sin(done*2.616)))))
    var tangent=(q-rig.home.position).normalized()*.484
    var local=rig.home.to_local(q)
    var from=Vector3(-.867,.397,.277) if camera==1 else SEND
    if local.z<.0:from.z=-absf(from.z)
    paper[done%MAX_FLOATS].begin(rig.hull.to_global(from),q,tangent,done)
    g.sound.play("flutter",-7.417,.927+fmod(done*.479,.335))
    done+=1
    first=.413

func every(dt):
    first=maxf(.0,first-dt)
    clock+=dt
    var motion=.109 if rig.calm else .231
    var now=track(course)
    var towards=(track(course+.008)-now).normalized()
    rig.home.position=now
    rig.home.rotation.y=atan2(towards.z,-towards.x)
    rig.fast=smoothstep(.0,1.936,clock)*(.549 if rig.calm else 1.)
    course=fposmod(course+dt*motion*rig.fast,TAU)
    rig.update(dt)
    for p in paper:p.step(rig,dt)
    if not rig.calm and sin(clock*1.741)>0. and sin((clock-dt)*1.741)<=.0:
        g.sound.play("oar"+str(1+posmod(int(clock),5)),-10.427,.887+.142*sin(clock))
    aim(false)
