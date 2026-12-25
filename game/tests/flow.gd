extends SceneTree
## A repeatable warmup, sprint, leap, swerve, landing, head turn and rest
## on all three costumes. Verify the captive roots, deflection and settling.
const Game=preload("res://main.gd")
var g
var h
var args
var prefix="stream"
var now=.0
var dt=1./60.
var tests=0
var bad=0
var taking={}
var peak=.0
var tail_min=100.
var tail_max=-100.
var tail_vel=.0
func _initialize(): call_deferred("run")
func shot(outfit,label,toward,at=Vector3(.0,1.334,.0),distance=1.43):
    if not ("all" in args or outfit in args): return
    if DisplayServer.get_name()=="headless": return
    var pos=h.to_global(at)
    var id=outfit+"-"+label
    if taking.has(id): return
    taking[id]=true
    var cam=g.lens.cam
    cam.fov=32.
    cam.near=.027
    cam.global_position=pos+h.global_basis*toward.normalized()*distance
    cam.look_at(pos)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+id+".png")
func check(ok,note):
    tests+=1
    if ok: return
    bad+=1
    if bad<=7: print("FAIL ",h.outfit," ",note," t=",now)
func ramp():
    # Uniform, irregular and single-step clocks see the same linear load.
    var model=preload("res://actors/streamers.gd")
    for hz in [2.84,4.18]:
        for damping in [.471,.711]:
            var ref=model.Bend.new()
            var start=Vector3(.24,-.11,.1)
            var end=Vector3(-.37,.264,.003)
            ref.sample(start,.161,hz,damping)
            ref.sample(end,.1,hz,damping)
            for spans in [[.001,.013,.056,.03],[.04,.06],[.02,.02,.02,.02,.02]]:
                var probe=model.Bend.new()
                probe.sample(start,.161,hz,damping)
                var elapsed=.0
                for time in spans:
                    elapsed+=time
                    probe.sample(start.lerp(end,elapsed/.1),time,hz,damping)
                check(probe.angle.distance_to(ref.angle)<.000011,"ramp angle")
                check(probe.rate.distance_to(ref.rate)<.000076,"ramp rate")
func run():
    args=OS.get_cmdline_user_args()
    for a in args:
        if a.begins_with("prefix="): prefix=a.substr(7)
        if a.begins_with("fps="): dt=1./float(a.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hero.body
    ramp()
    g.play()
    g.film.skip()
    g.ui.hide()
    g.hero.warp(g.land.at(-.617,3.11),-.047)
    h.carry_object()
    h.wind=.853
    for outfit in ["man","apron","sailor"]:
        h.change(load("res://assets/actors/"+outfit+".glb"))
        now=.0
        peak=.0
        tail_min=100.
        tail_max=-100.
        tail_vel=.0
        var last=h.bone("TipR").origin
        check(h.index.has("Whale")== (outfit=="man"),"satchel")
        var hook=null
        var charm_sweep=.0
        if h.index.has("Whale"):
            hook=h.sk.get_bone_rest(h.index.Whale).origin
        var rest=.0
        var momentum=.0
        while now<6.1:
            now+=dt
            var jump=now>=2. and now<2.79
            var vx=smoothstep(.92,1.2,now)*5.625*(1.-smoothstep(3.47,3.668,now))
            var vy=5.92-14.83*(now-2.) if jump else .0
            var turn=8.41*sin(TAU*clampf((now-1.467)/1.372,.0,1.))
            h.wind=.853*(1.-smoothstep(4.11,4.57,now))
            if now>3.9:
                h.target=h.to_global(Vector3(2.3 if now<4.52 else .0,1.27,1.1))
            else:
                h.target=Vector3.ZERO
            h.tick(dt,vx,vy,jump,turn)
            if hook!=null:
                var charm=h.bone("Pouch").affine_inverse()*h.bone("Whale")
                check(charm.origin.distance_to(hook)<.000002,"broken link")
                var tip=charm.basis*Vector3.DOWN
                charm_sweep=maxf(charm_sweep,tip.length_squared()-tip.y*tip.y)
                check(tip.is_finite() and tip.y<-.535 and tip.dot(h.streamers.OUT)>-.0002,"pendant")
            var head=h.bone("Head")
            var end=h.bone("TipR")*Vector3(-.036,-.09,-.046)
            var local=head.affine_inverse()*end
            var speed=last.distance_to(end)/dt
            peak=maxf(peak,h.streamers.bands[1].angle.x)
            tail_vel=maxf(tail_vel,speed if now>.915 else .0)
            tail_min=minf(tail_min,local.z)
            tail_max=maxf(tail_max,local.z)
            check(end.is_finite() and speed<(7. if now>.915 else INF),"speed "+str(speed))
            check(local.z<-.113 and local.z>-.532 and local.y<.514,"within reach "+str(local))
            last=end
            if now>=3.61 and now<3.79: momentum=maxf(momentum,h.streamers.bands[0].angle.x)
            if now>5.57: rest=maxf(rest,h.streamers.ends[0].rate.length())
            if now>=.78: await shot(outfit,"back",Vector3(-.427,.161,-1.))
            if now>=.831: await shot(outfit,"breeze",Vector3(.58,-.061,1.))
            if now>=1.391: await shot(outfit,"jog",Vector3(1.,-.059,.092))
            if now>=1.646: await shot(outfit,"spin",Vector3(-.377,.113,-1.))
            if now>=2.361: await shot(outfit,"air",Vector3(1.,-.119,-.43))
            if now>=2.751: await shot(outfit,"reach",Vector3(.7,-.047,-1.))
            if now>=2.88: await shot(outfit,"land",Vector3(-1.,-.056,.076))
            if now>=3.71: await shot(outfit,"stop",Vector3(1.,.078,-.013))
            if now>=4.36: await shot(outfit,"look",Vector3(-.8,-.13,1.))
        if hook!=null: check(charm_sweep>.014,"swing")
        check(peak>.414 and momentum>.029,"bounce")
        check(rest<.078,"settle "+str(rest))
        print(outfit," ",1./dt," fps   peak ",peak," momentum ",momentum,"  tip range ",tail_min," .. ",tail_max,"   speed ",tail_vel,"  rest ",rest)
    print("Ribbon ",tests," checks, ",bad," failed")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.352).timeout
    quit(1 if bad else 0)
