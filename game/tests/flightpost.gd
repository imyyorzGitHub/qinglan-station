extends "res://tests/porch.gd"
## Pursuit, side and travel photographs of the actual pigeon. No
## pre-rendered scenery. Verify the eye stays above the height field.
var flight=preload("res://actors/crossing.gd").new()
var r
var bird
var cam
var closest=999.
var tandem=999.
var reach=999.
var settle=.0
var worst=.0
var speeds=.0
var turn=.0
var k=0

func image1(tag):
    if DisplayServer.get_name()=="headless" or ("all" not in flags and tag not in flags):return
    g.ui.hide()
    await shot(tag)

func body(dt,control=Vector2.ZERO,sprint=false,brake=false):
    var eye=cam.eye
    var prev=cam.aim
    var change=flight.run(dt,control,sprint,brake)
    g.lens.tick(dt)
    if DisplayServer.get_name()!="headless":g.town.kit.distance_models(cam.eye,g.prefs.quality)
    var center=bird.to_global(Vector3(.0,.125,.0))
    var screen=g.lens.cam.unproject_position(center)/root.get_visible_rect().size
    worst=maxf(worst,screen.distance_to(Vector2(.5,.5)))
    check(not g.lens.cam.is_position_behind(center),"in front")
    check(screen.x>.063 and screen.y>.07 and screen.x<.93 and screen.y<.91,"on screen")
    check(cam.eye.y>=r.air.sample(cam.eye)-.42,"no clipping")
    check(bird.position.distance_to(cam.eye)>.413,"wings free")
    for chick in flight.company.flock:
        check(chick.position.is_finite() and chick.basis.is_finite(),"follower stable")
        check(chick.position.y>=r.air.sample(chick.position)-.062,"swallow clears roofs")
        var gap=chick.position.distance_to(r.position+Vector3.UP*.136)
        check(gap>.511,"pigeon separation")
        closest=minf(closest,gap)
        for j in chick.mark:
            var other=flight.company.flock[j]
            var apart=chick.position.distance_to(other.position)
            tandem=minf(tandem,apart)
            check(apart>.18,"streamers apart")
        var eye_gap=chick.position.distance_to(cam.eye)
        reach=minf(reach,eye_gap)
        check(eye_gap>.477,"camera free")
        if r.stamp and r.swirl>2.01:
            settle=maxf(settle,gap)
            check(gap<6.13,"flock follows")
    if k>0:
        var speed=eye.distance_to(cam.eye)/dt
        var roll=(prev-eye).angle_to(cam.aim-cam.eye)/dt
        speeds=maxf(speeds,speed)
        turn=maxf(turn,roll)
    k+=1
    return change

func begin(which,origin):
    actor_date(which)
    flight.prepare(g,which,origin)
    r=flight.road
    cam=flight.camera
    flight.begin()
    g.lens.tick(step)
    k=0

func actor_date(which):
    g.posthouse.capsule.show()
    g.posthouse.closure(.0,true)
    if "sunset" in flags:g.land.daylight(.938)
    elif "morning" in flags:g.land.daylight(.11)
    else:g.land.daylight(.331+.126*(which-1))

func test_home(which):
    begin(which,g.land.at(1.817,2.04,1.07))
    r.pilot(r.SIGHT)
    var mark=-1
    var past=-1
    var prior=0
    var saved=false
    var trail=String.num_int64(which)
    var arrive=0
    print("Postage ",which," from ",r.position," to ",r.view," home ",r.home)
    for j in ceili(33./step):
        var hit=body(step)
        if hit:
            past=j
            mark=0
            print("Collected at ",j," ",r.time," ",r.position)
        if mark>=0:mark+=1
        if j==5:await image1(trail+"out")
        if j==55:await image1(trail+"rise")
        if j==90:await image1(trail+"fly")
        if mark in [1,21,55,74,105,147]:await image1(trail+"gate"+str(mark))
        if r.near and not saved:
            await image1(trail+"in")
            saved=true
        if r.landing:
            arrive=j
            break
    print(which," ",arrive," end ",r.position," in ",r.time," s, turning ",turn," rad/s, eye ",speeds," m/s, worst ",worst)
    check(r.stamp and past>0,"landmark")
    check(r.near and r.landing,"returns")
    flight.end()

func angles():
    begin(2,g.land.at(1.817,2.04,1.07))
    for j in 4:
        r.reset(Vector3(-3.,15.44,20.31),-PI*.81)
        flight.begin()
        cam.change(j)
        for i in 79:
            body(step,Vector2(.0,.0),false,true)
            if i in [31,63,71]:await image1("hero"+str(j)+"s"+str(i))
    r.reset(Vector3(31.6,3.51,36.66),-.792)
    flight.begin()
    for i in 160:
        var s=Vector2(.0,.96) if i<41 else Vector2(.724,-.761)
        body(step,s,true)
        if i in [5,25,45,60,75,90,105,140]:await image1("current"+str(i))
    flight.end()

func run():
    flags=OS.get_cmdline_user_args()
    prefix="postflight"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("fps="):step=1./float(option.substr(4))
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    f.skip()
    g.advance(.04)
    g.ui.hide()
    g.fade=.0
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    p.stage=g.land.at(1.5,2.81)
    g.posthouse.active=true
    bird=g.posthouse.bird
    for i in 4:await test_home(i+1)
    if "short" not in flags:await angles()
    print("Spacing ",closest," pair ",tandem," lens ",reach," range ",settle)
    print("Courier ",calls," checks ",bad," issues, worst ",worst)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
