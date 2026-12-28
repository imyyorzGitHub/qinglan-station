extends SceneTree
## Sample the actual game rig, in metres, for the offline renderer. Do not bake the
## face or fingers into a flipbook. In-game props still attach to moving bones.
const Actor = preload("res://actors/performer.gd")
const Tao = preload("res://assets/actors/tao.glb")
const Lin = preload("res://assets/actors/lin.glb")
const Man = preload("res://assets/actors/man.glb")
const Readings = preload("res://systems/readings.gd")
const Bakery = preload("res://systems/bakery.gd")
const Paint = preload("res://actors/palette.gd")
const Smith = preload("res://actors/coppersmith.gd")
const Breeze = preload("res://actors/first_breeze.gd")
var player
var names = []
var frames = {}
class Quay:
    func support(_spot):
        return .0
func _initialize():
    call_deferred("roll")

func record(key, duration, n, speed = 0., carry = false, air = false, model = Man, prefix = ""):
    if player: player.free()
    player = Actor.new()
    root.add_child(player)
    player.dress(model)
    player.terrain = Quay.new()
    player.desired_load = carry
    if carry:
        player.vessel = 'Pan' if key.begins_with('pan_') else 'Saltbread'
        player.vessel_size = .886 if player.vessel == 'Pan' else .947
        if key == "copper" or key == "petals":
            player.vessel = "Blossom" if key=="petals" else "Copper"
            player.vessel_size = 1.
    var airborne = key == "float" or key == "leap"
    if key == "float":
        player.flying = 1.
        player.suspended = Vector4(.9,.03,.18,.45)
    if names.is_empty():
        for b in player.sk.get_bone_count():
            names.append(String(player.sk.get_bone_name(b)))
    var delta = duration / n
    var substeps = ceili(delta * 90.)
    var h = delta / substeps
    for _i in roundi(.96 / h):
        player.tick(h, speed, -.43, airborne)
    if key.begins_with('pan_') or key in ["copper","petals","idle","hold","run","walk","carry","trot","leap","float"]:
        player.phase = 0.
    else: player.pose(key,duration)
    var series = []
    for _i in n:
        series.append(sample())
        for _s in substeps:player.tick(h, speed, -.43, airborne)
    frames[prefix+key] = {"duration":duration, "stride":duration * speed, "poses":series}
    print(key," ",series.size()," frames, stride ",speed*duration," m, phase ",player.phase)

func sample():
    var pose = []
    for tag in names:
        var b=player.sk.find_bone(tag)
        if b<0:
            pose.append([0,0,0,16384,0,0,0])
            continue
        var q = player.sk.get_bone_pose_rotation(b).normalized()
        var t = player.sk.get_bone_pose_position(b) - player.sk.get_bone_rest(b).origin
        var r = -1. if q.w < .0 else 1.
        pose.append([roundi(q.x*16384.*r),roundi(q.y*16384.*r),roundi(q.z*16384.*r),roundi(q.w*16384.*r),
                     roundi(t.x*8192.),roundi(t.y*8192.),roundi(t.z*8192.)])
    return pose

func reach():
    player.free()
    player = Actor.new()
    root.add_child(player)
    player.dress(Man)
    player.terrain = Quay.new()
    var start = Breeze.new()
    start.girl=player
    var bell=Node3D.new()
    root.add_child(bell)
    start.bell=bell
    start.stage=Vector3(.165,0.,-1.196)
    bell.position=Vector3(.684,2.754,-1.59)
    start.kitten=start.stage+Vector3(.849,0.,.48)
    start.landing=start.stage+Vector3(-.51,0.,1.056)
    player.relying_on_floor=false
    for i in 84:
        start.time=.976
        start.balance(1./90.)
    # One clip is parameterised by angle, not time. Sample an actual IK
    # solution at each point so moving backwards with a finger works too.
    for key in ["reach","ring","release"]:
        var series=[]
        var n=33 if key=="ring" else 28
        for i in n:
            var x=float(i)/(n-1)
            start.strength=(x if key=="reach" else 1.)
            start.free=1.26*x if key=="release" else -1.
            bell.rotation.z=lerpf(-.23,.265,x) if key=="ring" else .0
            for _j in 3:start.balance(1./90.)
            series.append(sample())
        frames[key]={"duration":1.26,"stride":.0,"poses":series}
    print("Fingertip gap ", start.gap)
    bell.free()

func forge():
    # The mallet head is a live hinge. Solve each reachable grip using
    # the same dimensions as the coppersmith's vice and the desktop actor.
    player.free()
    player = Actor.new()
    root.add_child(player)
    player.dress(Tao)
    player.scale=Vector3.ONE*1.173
    player.terrain = Quay.new()
    var op = Smith.new()
    op.close=true
    op.place=1.
    op.extended=1.
    op.age=.807
    op.mallet=Node3D.new()
    op.jaw=Node3D.new()
    op.rivet=Node3D.new()
    op.stem=Node3D.new()
    root.add_child(op.jaw)
    root.add_child(op.mallet)
    var series=[]
    for i in 64:
        player.tick(1./90.,0.,0.,false)
    for i in 33:
        op.lift=float(i)/32.
        op.pose(.0)
        player.tick(1./90.,0.,0.,false)
        op.direct(player)
        series.append(sample())
    print("Tao's peen and handle grip offset ",op.max_gap)
    frames["forge"]={"duration":.493,"stride":.0,"poses":series}
    for m in [op.jaw,op.mallet,op.rivet,op.stem]:m.free()

func roll():
    if OS.get_cmdline_user_args().size() != 1:
        quit(2)
        return
    record("idle",3.213,36)
    record("hold",3.213,32,0.,true)
    record("pan_hold",3.213,32,0.,true)
    # Time one full cycle using the same stride law as Performer.
    for speed in [1.55,4.15]:
        var stride = lerpf(.913+speed*.185,1.18+speed*.33,smoothstep(1.36,2.79,speed))
        for loaded in [false,true]:
            record(("carry" if loaded else "walk") if speed<2. else ("trot" if loaded else "run"),stride/speed,32,speed,loaded)
        record("pan_carry" if speed<2. else "pan_trot",stride/speed,32,speed,true)
    record("leap",.75,14,2.81,false,true)
    record("float",2.35,25,1.33,false,true)
    for key in ["bell","wave","pat","shore","cheer","pick","shake","hand","salute","crank","knead","taste","pass","bow","listen","sale","knock","plant","stretch"]:
        record(key,1.32 if key not in ["wave","pat","knead"] else 1.8,26,0.,key in ["taste","pass"])
    record("hold",3.213,24,0.,true,false,Tao,"tao_")
    record("hold",3.213,24,0.,true,false,Lin,"lin_")
    record("copper",2.56,24,0.,true,false,Tao,"tao_")
    record("copper",2.56,24,0.,true)
    record("petals",2.61,24,0.,true)
    reach()
    forge()
    var result = {"bones":names,"motions":frames,"voices":Readings.TAKES,"fairs":Bakery.FAIRS,"people":Paint.PEOPLE}
    var out = FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
    out.store_string(JSON.stringify(result))
    out.close()
    print("Sampled ", names.size(), " joints in ",frames.size()," clips")
    quit(0)
