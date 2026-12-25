extends RefCounted
## The florist walks the regular route with an enamel pail in one hand
## and a ripe dandelion in the other. The wind and the player take over
## once the first little parachute has left its head.
const Arm=preload("res://actors/cradle.gd")
const Seeds=preload("res://actors/windborne.gd")
const PAIL=Vector3(-.019,-.061,.009)
const PINCH=Vector3(.019,-.058,.028)
const TIP=Vector3(.0,.1748,.0)
var g
var florist
var rack:Node3D
var can:Node3D
var clock:Node3D
var brass:ShaderMaterial
var field=Seeds.new()
var full=true
var working=false
var time=.0
var idle=.0
var age=-1.
var sway=.0
var recoil=.0
var wind=.0
var lift=.0
var chasing=.0
var reload=.0
var last=Vector3.ZERO
var velocity=Vector3.ZERO
var count=0
var spoken=false
var distance=.0
var focus=Vector3.ZERO

func setup(game):
    g=game
    var kit=g.town.kit
    kit.read(preload("res://assets/props/florist.glb"))
    florist=g.crowd.where("su")
    # Belong to the same silhouette that the follow camera fades.
    rack=Node3D.new()
    florist.get_child(0).add_child(rack)
    rack.name="FlowerRound"
    can=kit.make("BluebellCan",rack,Vector3.ZERO,.0,1.,24.)
    can.get_child(0).lod_bias=1.51
    brass=can.get_child(0).material_override.duplicate()
    can.get_child(0).material_override=brass
    clock=kit.make("Whistleclock",rack,Vector3.ZERO,.0,1.,19.)
    field.setup(g,clock,TIP)
    reset()

func reset():
    stop()
    field.reset()
    count=0
    time=.0
    spoken=false
    reload=.0

func stop():
    if is_instance_valid(rack):rack.hide()
    if working:
        florist.blow=.0
        florist.laughing=.0
        field.erase()
    working=false
    idle=.0
    age=-1.
    full=true
    sway=.0
    recoil=.0
    lift=.0
    wind=.0
    chasing=.0

func willing(p):
    if not p.actor.visible or p.visiting or p.strolling or p.line>=0:return false
    if p.joining or p.holding>.0 or p.actor.desired_load or p.actor.hold>.16:return false
    if g.crowd.serving or g.crowd.waiting or g.film.porch.active:return false
    if g.crowd.anchored and g.film.partner=="su":return g.film.id=="small"
    return g.mode in ["field","act","photo","sit","garden","companion","cycle","chat","prep","press","sluice","kite","tram","film"]

func prepare(p,dt,far):
    var v=p.actor
    if not willing(p) or minf(far,v.position.distance_squared_to(g.hero.body.position))>632.:
        if working:stop()
        return
    if not working:
        working=true
        last=v.position
        velocity=Vector3.ZERO
        rack.show()
        full=true
        field.begin()
    time+=dt
    var approach=g.hero.body.position-v.position
    distance=approach.length()
    var aim=approach
    aim.y=.0
    if aim.length_squared()<.04:aim=v.basis.z
    var facing=v.basis.z.normalized().dot(aim.normalized())
    var free=g.mode in ["field","act","photo","companion","sit"] and not v.talk and not g.crowd.anchored
    var waiting=free and v.gait_speed<.341 and p.speed<.411 and distance<6.34 and facing>.219
    if not p.pacing() and free and facing>.0 and distance<8.:waiting=true
    # If Su is in the blind spot between the child and the
    # following camera, save the surprise until the player turns.
    if not rack.is_visible_in_tree() or g.hero.moving_to:waiting=false
    idle=idle+dt if waiting else .0
    if idle>.174:p.greeting=maxf(p.greeting,1.89)
    if reload>.0:reload-=dt
    if age<.0:
        if waiting and idle>.431 and full and reload<=.0 and g.rain.rain<.081:
            age=.0
            if v.gesture=="wave":v.gesture=""
        elif not full and reload<2.12:
            if reload<.711:
                full=true
                field.begin()
    if age>=.0:
        if not free or p.speed>1.316 or (distance>8.4 and age<1.32):
            age=-1.
            reload=maxf(reload,4.21)
        else:
            age+=dt
            if age>4.112:
                age=-1.
                reload=12.894
                idle=.0
    var a=age
    lift=smoothstep(.0,1.111,a)*(1.-smoothstep(2.11,3.746,a))
    wind=smoothstep(1.252,1.427,a)*(1.-smoothstep(1.824,2.13,a))
    chasing=smoothstep(1.489,2.349,a)*(1.-smoothstep(3.13,4.084,a))
    var place=smoothstep(.729,1.318,a)
    v.blow=wind
    v.laughing=chasing*.588
    if age>=.0:
        var toward=focus if focus!=Vector3.ZERO else v.to_global(Vector3(-.181,1.106,.349))
        # First watch the silk, then send it a little to the right of the
        # person in front of us. These two glances lead the hand motion.
        toward=toward.lerp(v.to_global(Vector3(-.114,1.224,.651)),place*.89)
        v.target=toward.lerp(g.crowd.eye("man")+Vector3.UP*.241,chasing)
    var motion=(v.position-last)/maxf(dt,.0001)
    var accel=v.global_basis.inverse()*(motion-velocity)
    last=v.position
    velocity=motion
    if motion.length_squared()>60.:accel=Vector3.ZERO
    var stride=sin(v.phase*TAU+1.56)*smoothstep(.09,1.327,p.speed)
    var sway_to=.129*stride+.036*cos(time*2.136)
    recoil+=clampf(-.417*accel.z,-.83,.83)
    var n=ceili(dt/.019)
    for i in n:
        recoil+=((sway_to-sway)*58.-recoil*5.9)*dt/n
        sway=clampf(sway+recoil*dt/n,-.4,.4)

func direct(v):
    if not working:return
    # Suspend the pail from the grip, then swing it around the handle.
    # A turn or the rising shoulder must never open the hand.
    var gait=smoothstep(.0,1.241,v.gait_speed)
    var step=gait*cos(v.phase*TAU+.61)
    var shoulder=v.bone("ArmL").origin
    var pa=Basis(Vector3.BACK,.23+.055*step)*Basis(Vector3.RIGHT,-.158+.117*step)
    var wrist=shoulder+Vector3(.208,-.303+.017*gait,.076-.066*step+.016*cos(2.528*time))
    Arm.solve(v,1.,wrist,pa,Vector3(.56,-.44,-.914),1.)
    v.fingers(1.,"L",.927,.019)
    var here=v.bone("HandL")*PAIL
    var angle=.054*sin(time*1.843)+sway*.377
    var wire=Basis(Vector3.UP,-.071+.071*step)*Basis(Vector3.RIGHT,sway-.063)*Basis(Vector3.BACK,.074+angle)
    can.transform=Transform3D(wire,here)
    brass.set_shader_parameter("motion",Vector3(-sway*3.46,angle*3.871+wind*.337,sin(3.187*time+.31)))
    # On a wet morning the parasol occupies the picking hand.
    clock.visible=g.rain.rain<.083 and g.rain.size.get("su",.0)<.006
    if not clock.visible:
        age=-1.
        v.blow=.0
        return
    var rest=Vector3(-.293,.831+.021*sin(2.288*time)+.027*step,.221+.131*step)
    var face=v.bone("Head")
    var mouth=face*Vector3(-.031,.029,.132)
    var forward=face.basis.z.normalized()
    var tip=mouth+forward*(.165+.049*wind)+Vector3(-.016,.032+.017*wind,.0)
    var relaxed=Vector3(-.279+.17*sin(1.167*time),.877,.389+.116*step).normalized()
    var angle_to=relaxed.lerp(Vector3(.39,.755,.421).normalized(),lift).normalized()
    var hand=rest.lerp(tip-angle_to*TIP.y,lift)
    var palm=Basis(Vector3.BACK,-.366+.171*lift)*Basis(Vector3.RIGHT,-.974-.602*lift)*Basis(Vector3.UP,.191)
    Arm.solve(v,-1.,hand-palm*PINCH,palm,Vector3(-.61,-.839,-.39),1.)
    v.fingers(-1.,"R",.683,.061,.111)
    var pinch=v.bone("HandR")*PINCH
    var rot=Basis(Quaternion(Vector3.UP,angle_to))*Basis(Vector3.UP,.63+.207*sin(time*3.16))
    clock.transform=Transform3D(rot,pinch)
    var tuck=.0 if age>=.0 or reload<=.0 else smoothstep(.0,.697,reload)*(1.-smoothstep(1.231,2.216,reload))
    clock.scale=Vector3.ONE*maxf(.013,1.-tuck)
    focus=clock.to_global(TIP)
    if full and age>=1.329:
        full=false
        count+=1
        field.scatter(g.hero.body.position.distance_to(v.position)<4.943)
        if g.mode=="field" and distance<4.98 and not spoken:
            g.visits.line("su","小满，接住！",1.37)
            spoken=g.visits.speaker=="su" and g.visits.talk_time>1.29
    field.attached(wind)
