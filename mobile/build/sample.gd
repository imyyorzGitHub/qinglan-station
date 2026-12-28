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
const Bicycle = preload("res://actors/basket_cycle.gd")
const Rider = preload("res://actors/pedaller.gd")
const Ticket = preload("res://systems/vouchers.gd")
const Nectar = preload("res://systems/nectar.gd")
const Soda = preload("res://systems/bottler.gd")
const Reel = preload("res://systems/spool.gd")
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
    player.seated = key=="seated" or key=="sit_taste"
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
    if key.begins_with('pan_') or key in ["seated","copper","petals","idle","hold","run","walk","carry","trot","leap","float"]:
        player.phase = 0.
    else: player.pose("taste" if key=="sit_taste" else key,duration)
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

# Capture the original two-person arm/hand solve and all five table props
# together. Keep the water, camera and interactive timing live on the phone.
const Lan = preload("res://assets/actors/lan.glb")
class PlaceSetting:
    extends "res://actors/tea_table.gd"
    func frame(_delta):
        pass
    func pour():
        pass
class ObjectSockets:
    func read(_path):
        pass
    func make(_id,where,p=Vector3.ZERO):
        var piece=Node3D.new()
        where.add_child(piece)
        piece.position=p
        return piece
func track_socket(dst,object):
    var q=object.basis.orthonormalized().get_rotation_quaternion()
    var p=object.position
    var sign_q=-1. if q.w < 0. else 1.
    for component in [q.x,q.y,q.z,q.w]:
        dst.append(roundi(component*sign_q*16384.))
    for component in [p.x,p.y,p.z,object.basis.x.length()]:
        dst.append(roundi(component*8192.))
func pedals():
    # Express the solved rider in the bicycle frame so the same steering,
    # banking and slope transform is applied to the rack, legs and hands.
    player.free()
    player = Actor.new()
    root.add_child(player)
    player.dress(Man)
    player.terrain = Quay.new()
    var road=Node3D.new()
    root.add_child(road)
    var scene={"town":road}
    var bike=Bicycle.new()
    bike.kit=ObjectSockets.new()
    bike.g=scene
    # Use an empty Node3D for the attachment points in the source bicycle.
    bike.frame=bike.kit.make("frame",road)
    bike.fork=bike.kit.make("fork",bike.frame,Bicycle.AXIS)
    bike.crank=bike.kit.make("crank",bike.frame,Bicycle.HUB)
    for side in [-1.,1.]:
        bike.pedals.append(bike.kit.make("pedal",bike.crank,Vector3(side*Bicycle.PEDAL,side*Bicycle.CRANK,0.)))
    bike.wheels.append(bike.kit.make("rear",bike.frame,Bicycle.REAR))
    bike.wheels.append(bike.kit.make("front",bike.fork,Bicycle.FRONT-Bicycle.AXIS))
    bike.stand=bike.kit.make("stand",bike.frame,Bicycle.LEVER)
    var rider=Rider.new()
    rider.board(player,bike)
    for clip in ["pedal","roll_in"]:
        var running=clip=="pedal"
        var n=40 if running else 19
        var poses=[]
        for j in range(-51,n):
            var f=float(maxi(0,j))/float(n if running else n-1)
            var phase=f*TAU if running else .0
            var effort=1. if running else f
            bike.pose(Vector3.ZERO,.0,.0,.0,.0,.0,phase)
            rider.step(1./60.,effort,effort,1.,effort)
            var b=player.sk.get_bone_pose_rotation(0)
            var v=player.sk.get_bone_pose_position(0)
            var axial=player.global_transform.basis.orthonormalized().get_rotation_quaternion()
            if j>=0:
                player.sk.set_bone_pose_rotation(0,axial*b)
                player.sk.set_bone_pose_position(0,player.global_transform*v)
                poses.append(sample())
                player.sk.set_bone_pose_rotation(0,b)
                player.sk.set_bone_pose_position(0,v)
        frames[clip]={"duration":.85 if running else .451,"stride":3.974 if running else 0.,"poses":poses}
    print("Pedal contact ",rider.foot_error," m, handlebar ",rider.hand_error," m")
    rider.step_off()
    road.free()

func verandah():
    if player:player.free()
    var origin=Node3D.new()
    root.add_child(origin)
    var people=[]
    for body in [Man,Lan]:
        var person=Actor.new()
        root.add_child(person)
        person.dress(body)
        person.seated=true
        person.sit_blend=1.
        person.terrain=null
        people.append(person)
    var game={"town":{"kit":ObjectSockets.new()},"book":{"day":2,"paper_ship":0,"sold":[]},"crowd":{"SIZE":{"lan":1.167}}}
    var event={"g":game,"task":0,"t":0.,"time":0.,"inclination":1.,"family":people,"speaker":-1,"running":true,"later":false}
    var scene=PlaceSetting.new()
    scene.prepare(event,origin,"Roll")
    for i in 60: scene.step(1./75.)
    var track=[]
    var gap=0.
    for task in 4:
        var duration=[4.96,4.23,4.771,4.441][task]
        var n=[70,60,74,72][task]
        var duo=[[],[]]
        var sockets=[]
        var dt=duration/(5.*(n-1))
        event.task=task
        for i in n:
            for j in range(5 if i else 1):
                event.t=maxf(.0,(5*(i-1)+j+1)*dt)
                event.time+=dt
                scene.step(dt)
            for side in 2:
                player=people[side]
                duo[side].append(sample())
                gap=maxf(gap,scene.distance_to_grip[side])
            var row=[]
            for part in [scene.jug,scene.cups[0],scene.cups[1],scene.pieces[0],scene.pieces[1]]:
                track_socket(row,part)
            row.append(roundi(scene.flow*4096))
            row.append(roundi(scene.heights[0]*8192.))
            row.append(roundi(scene.heights[1]*8192.))
            sockets.append(row)
        for side in 2:
            var key=("lan_" if side else "")+"tea"+str(task)
            frames[key]={"duration":duration,"stride":0.,"poses":duo[side]}
        track.append(sockets)
    print("Tea grip deviation ",gap)
    scene.clear()
    origin.free()
    for p in people:p.free()
    player=null
    return track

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
    record("seated",3.36,24)
    record("sit_taste",1.87,28)
    record("receive",1.54,24)
    record("serve",1.54,24)
    reach()
    forge()
    pedals()
    var tableware=verandah()
    var result = {"tea":tableware,"bones":names,"motions":frames,"voices":Readings.TAKES,"fairs":Bakery.FAIRS,"people":Paint.PEOPLE,
        "rides":{"days":Ticket.RUNS,"orders":Ticket.DEMAND,"shops":Ticket.KEYS,"labels":Ticket.SHOPS},
        "syrup":{"drinks":Soda.DRINKS,"stock":Soda.STOCK,"prices":Soda.PRICES},
        "nectar":{"orders":Nectar.REQUESTS,"cost":Nectar.COST,"fabric":Nectar.CANVAS},
        "reels":Reel.CARDS}
    var out = FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
    out.store_string(JSON.stringify(result))
    out.close()
    print("Sampled ", names.size(), " joints in ",frames.size()," clips")
    quit(0)
