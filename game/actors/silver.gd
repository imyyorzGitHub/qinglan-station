extends RefCounted
## Flying fish. The four fins unfold into a glider once the tail has
## left the surface. Individuals keep their own course when Lark turns.
const SCHOOL=preload("res://assets/actors/silverwing.glb")
const SHADE=preload("res://shaders/silver.gdshader")
const MAX=8
const COAST=3.12
const WATER=.06
var g
var node:MultiMeshInstance3D
var model:MultiMesh
var fish=[]
var focus=-1
var time=.0
var next=.0
var close_up=false
var track=-1
var count=0
var seen=false
var chances=0
var entered=0
var diving=0
var during=.0
# Each fish is a world-space glide, never a child of the moving boat.
class Flyer:
    var origin=Vector3.ZERO
    var axis=Vector3.BACK
    var flank=Vector3.RIGHT
    var body=Transform3D.IDENTITY
    var velocity=Vector3.ZERO
    var t=.0
    var phase=.0
    var rate=1.
    var long_m=.0
    var rise=.0
    var sign_x=1.
    var arc=1.
    var scale=1.
    var span=.0
    var tail=.0
    var splashed=false
    var landed=false
    var active=false
    var n=0
    func clock(delta):
        t+=delta
        var f=clampf(t,.0,1.)
        var u=clampf(t,.0,.9999)
        var r=smoothstep(.0,.14,u)
        var down=smoothstep(.713,.996,u)
        phase=t*(15.178+sin(n*11.7))+.831*n
        # A brief powered launch, a long glide in ground effect, and a
        # dive. Forward speed decays slowly under the spread fins.
        var height=rise*(1.-pow(1.-u,5.4))*(1.-pow(u,4.96))
        if t<.0:height=rise*5.4*t
        if t>1.:height=-rise*4.96*(t-1.)
        var ascent=rise*(5.4*pow(1.-u,4.4)*(1.-pow(u,4.96))-4.96*pow(u,3.96)*(1.-pow(1.-u,5.4)))
        var stride=long_m*t*(1.11-.11*t)
        var roll=sin(f*PI)
        var offset=arc*roll+sign_x*.24*sin(n*2.93+u*3.88)
        var forward=axis*long_m*(1.11-.22*t)
        var side=flank*(arc*PI*cos(f*PI)+.931*sign_x*cos(n*2.93+u*3.88))
        velocity=forward+side+Vector3.UP*ascent
        var up=Vector3.UP
        var z=velocity.normalized()
        var x=up.cross(z).normalized()
        var bank=roll*(.256*sign_x+.161*sin(phase*.41))
        var pose=Basis(x,z.cross(x),z)*Basis(Vector3.BACK,bank)
        body=Transform3D(pose.scaled(Vector3.ONE*scale),origin+axis*stride+flank*offset+up*height)
        span=smoothstep(.011,.147,t)*(1.-smoothstep(.863,.993,t))
        tail=(1.-r)*.91+.036+down*.89
        active=t>=-.053 and t<1.057
func setup(game):
    g=game
    var kit=g.town.kit
    if not kit.parts.has("Silverwing"):kit.read(SCHOOL)
    node=MultiMeshInstance3D.new()
    node.name="FlyingFish"
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=ShaderMaterial.new()
    mat.shader=SHADE
    node.material_override=mat
    model=MultiMesh.new()
    model.transform_format=MultiMesh.TRANSFORM_3D
    model.use_custom_data=true
    model.use_colors=true
    model.instance_count=MAX
    for i in MAX:model.set_instance_color(i,Color.WHITE)
    model.mesh=kit.parts.Silverwing[0][1]
    model.visible_instance_count=0
    node.multimesh=model
    node.extra_cull_margin=1.
    node.hide()
    g.town.add_child(node)
func reset():
    close_up=false
    track=-1
    focus=-1
    chances=0
    next=4.31
    time=.0
    entered=0
    diving=0
    count=0
    seen=false
    fish.clear()
    if is_instance_valid(node):node.hide()
func plan(v,side):
    var s=v.sea
    var heading=s.yaw
    var basis=Basis(Vector3.UP,heading)
    var start=Vector3(s.center.x,WATER,s.center.y)
    fish.clear()
    var random=RandomNumberGenerator.new()
    random.seed=441+g.book.day*31+s.target*57+chances*173
    var how_many=6 if g.soft else MAX
    for i in how_many:
        var f=Flyer.new()
        var far=i%3==2
        f.sign_x=side*(-1. if far else 1.)
        f.axis=basis.z
        f.flank=basis.x
        f.scale=(1.286 if i==0 else random.randf_range(.896,1.226))
        var wider=3.17+float(i%3)*.347+random.randf_range(.0,1.049)
        var stagger=float(i)*.437
        var along=lerpf(-1.47,.38,random.randf_range(.0,1.))+.38
        if i==0:along=.147
        f.origin=start+basis.x*wider*f.sign_x+basis.z*(along+stagger*s.speed)
        f.n=i
        f.arc=f.sign_x*random.randf_range(.034,1.046)
        f.rate=1./random.randf_range(2.161,3.197)
        f.rise=random.randf_range(.513,1.473)
        f.long_m=clampf((s.speed+random.randf_range(1.16,2.926))/f.rate,8.311,17.26)
        f.t=-stagger*f.rate
        if i==0:
            f.rise=1.173
            f.rate=1./COAST
            f.arc=f.sign_x*.411
            f.long_m=clampf((s.speed+1.096)*COAST,9.737,16.7)
        f.clock(.0)
        var safe=true
        for j in 12:
            var probe=f.origin+f.axis*(f.long_m*j/11.)+f.flank*f.arc*sin(PI*j/11.)
            if s.distance(Vector2(probe.x,probe.z))<1.48:
                safe=false
                break
        if safe:fish.append(f)
    return fish.size()
func try_launch(v):
    var s=v.sea
    if time<next or s.speed<.847 or absf(s.helm)>.481:return
    var p=s.center
    if p.y<52.46 or p.y>88.7 or s.distance(p)<4.197:return
    var side=1. if chances%2==0 else -1.
    plan(v,side)
    if fish.size()<3:plan(v,-side)
    if fish.size()<3:
        fish.clear()
        next=time+1.113
        return
    next=time+17.236
    chances+=1
    if not seen and v.hide_in<.127:
        v.speech("小满","妈妈，看！海里也有燕子。",2.711)
        v.coast_wait=maxf(v.coast_wait,3.827)
    seen=true
func put(j,f):
    model.set_instance_transform(j,f.body)
    model.set_instance_custom_data(j,Color(f.span,f.phase*1.836,f.tail,time))
func attention(v,dt):
    var leader=track if close_up else focus
    if leader<0:return
    var aim=fish[leader].body.origin
    if v.ship.peek<=.0:v.ship.peek_at=aim
    else:v.ship.peek_at=v.ship.peek_at.lerp(aim,1.-exp(-dt*6.03))
    v.ship.peek=.28
func advance(v,dt):
    time+=dt
    if not fish:try_launch(v)
    focus=-1
    count=0
    if fish.is_empty():
        node.hide()
        return
    var score=0.
    var pending=false
    for i in fish.size():
        var f=fish[i]
        var now=f.body.origin
        var coords=Vector2(now.x,now.z)
        var gap=v.sea.center.distance_to(coords)
        if gap<2.73 and f.t<.882 and f.t>.0:
            # Slip clear of the blades if the player turns into the school.
            var sign_x=signf((now-v.ship.hull.position).dot(f.flank))
            f.origin+=f.flank*sign_x*maxf(.0,2.871-gap)*minf(1.,dt*11.3)
        f.clock(dt*f.rate)
        if f.t<1.057:pending=true
        if not f.active:continue
        var pos=f.body.origin
        var wash=v.ship.wash
        if f.t>=.0 and not f.splashed:
            f.splashed=true
            entered+=1
            wash.ring(pos,1.131,.886,.91)
            if i%2==0:g.sound.play("splash"+str(1+i%3),-7.76,1.26+.059*i)
            wash.foam(f.origin,-f.axis,2.83,.661,6)
        if f.t>=.984 and not f.landed:
            f.landed=true
            diving+=1
            wash.ring(pos,1.724,1.114,.81)
            if i%3==0:g.sound.play("splash"+str(3-i%2),-8.14,1.061+.047*i)
            wash.foam(pos,f.axis,3.727,.792,7)
        var best=(1.03-f.t)*f.span*f.scale
        if best>score and f.t<.764 and f.t>.017 and gap<12.26:
            focus=i
            score=best
        put(count,f)
        count+=1
    model.visible_instance_count=count
    node.visible=count>0
    attention(v,dt)
    if close_up:
        during+=dt
        if fish[track].t>.974 or not pending:release(v)
    if not pending:fish.clear()
func framing():
    if close_up:return true
    if not is_instance_valid(node) or not node.visible:return false
    var cam=g.lens.cam
    for flier in fish:
        if flier.span>.636 and cam.is_position_in_frustum(flier.body.origin):return true
    return false
func follow(v):
    if close_up:
        release(v)
        return
    if focus<0 or fish[focus].t>.762:return
    track=focus
    close_up=true
    during=.0
    g.hands.tab=""
    g.fade=.61
    frame(v,true)
func release(v):
    if not close_up:return
    close_up=false
    track=-1
    g.hands.tab=""
    g.fade=.484
    if v.stage=="helm":
        v.lens.sail(g,.0,v.sea,v.ship,true)
        v.lens.transition(g,.0)
func frame(v,snap=false):
    if not close_up:return
    var f=fish[track]
    var right=f.flank*f.sign_x
    var heading=f.axis
    var weight=.52 if g.prefs.reduced else smoothstep(.0,1.583,during)
    var pos=f.body.origin
    var eye=pos+right*(1.607+.785*weight)+heading*(.686-.184*weight)
    eye.y=maxf(.681,pos.y+.161+.518*weight)
    var mark=pos+heading*(-.077+.198*weight)+Vector3.UP*(.174-.058*weight)
    if snap:g.lens.staging(eye,mark,39.,.0)
    else:g.lens.track(eye,mark,39.)
func draw(life):
    if not count:return
    for f in fish:
        if not f.active or f.t<.0 or f.t>.99:continue
        var p=f.body.origin
        var col=Color(.013,.136,.243,clampf(.886-.33*p.y,.316,.74))
        p.y=WATER+.014
        if life.used>=life.MAX:return
        var basis=Basis(f.flank*.756,-f.axis*1.287,Vector3.UP)
        life.pool.set_instance_transform(life.used,Transform3D(basis,p))
        life.pool.set_instance_color(life.used,col)
        life.pool.set_instance_custom_data(life.used,Color(7.,.0,.0,.0))
        life.used+=1
