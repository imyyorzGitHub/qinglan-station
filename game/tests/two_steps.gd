extends "res://tests/parlour.gd"
## First verify both boot paths and the separation of the palms without
## the lantern. Then deliberately interrupt the auto walk and turn around.
const Pair=preload("res://actors/tandem.gd")
var pair=Pair.new()
var highest=.0
var info=[]
var peak_speed=.0
var baseline=.0
var off_deck=0
var total=.0
var fastest=.0
var hand_jump=.0
var arm=0.
var shots=0
var steps=[0,0]
var peak_delta=Vector2.ZERO

func inspect(dt1,wish=Vector2.ZERO,run1=false):
    frames+=1
    var then=pair.clasped
    pair.stroll(dt1,wish,run1)
    var man=pair.child
    var lan=pair.captain
    var f1=pair.quality
    if pair.clock>.529:
        if f1>highest:
            highest=f1
            info=[frames,pair.centre,pair.jump_age,man.transform,lan.transform,man.hand_contact(),lan.hand_contact()]
        if pair.jumping:hand_jump=maxf(hand_jump,f1)
        var stair=pair.clasped.distance_to(then)
        fastest=maxf(fastest,stair/dt1)
        if man.step_side!=0:steps[0]+=1
        if lan.step_side!=0:steps[1]+=1
    arm=maxf(arm,absf(pair.turning))
    peak_speed=maxf(peak_speed,maxf(h.actual_speed,pair.p.speed))
    var d=absf(pair.captain.position.y-h.safe.y)
    if d>baseline:baseline=d;peak_delta=pair.centre
    check(pair.clasped.is_finite(),"together")
    for v in [man,lan]:
        if not g.nav.navigable(v.position,.229):off_deck+=1
    check(pair.width>.62 and pair.width<.81,"gap")

func walk_to(q:Vector2,leaps=false,home=false):
    var s=pair.street
    if not check(pair.guide(q,home),"path "+str(q)):return
    var stop=pair.path[-1]
    var way=pair.path.duplicate()
    var prev=pair.centre
    var before=pair.distance
    var start=pair.clock
    var limit=prev.distance_to(q)*1.9+36.
    var t=.0
    while t<limit and not pair.path.is_empty():
        if leaps and t>1.8 and pair.jump_age>1.364:
            check(pair.leap(),"can hop")
        inspect(dt)
        t+=dt
    for j in ceili(.719/dt):inspect(dt)
    var err=pair.centre.distance_to(stop)
    total+=pair.distance-before
    print("Walk ",prev," to ",q," ",snappedf(pair.distance-before,.01)," m / ",snappedf(pair.clock-start,.01)," s, error ",err)
    if not check(err<.249 and not pair.jammed,"arrive"):print("bad path ",way," at ",pair.centre," jam ",pair.jammed)
    check(g.nav.navigable(h.body.position),"safe boots")

func rehearsal():
    pair.reset(pair.street.pier)
    for i in ceili(1.6/dt):inspect(dt)
    walk_to(pair.street.porch,false,true)
    if "brief" in flags:return
    walk_to(pair.street.pier,true)
    pair.guide(pair.street.porch)
    for i in ceili(3.1/dt):inspect(dt)
    check(pair.auto_home,"later")
    for i in ceili(.927/dt):inspect(dt,Vector2.DOWN,true)
    check(not pair.auto_home,"break stride")
    for i in ceili(.616/dt):inspect(dt,Vector2.DOWN)
    inspect(dt)
    walk_to(Vector2(4.14,16.51),true)
    if "tour" in flags:
        for goal in [Vector2(3.,25.),Vector2(-13.,22.),Vector2(-15.,4.),Vector2(-20.,-2.4),Vector2(9.,15.),Vector2(8.,-3.)]:
            walk_to(goal,true)
    for i in ceili(14./dt):
        var t=i*dt
        var r=Vector2(cos(t*1.12),sin(t*1.12))
        if t>3.47:r=Vector2.UP.rotated(floor(t*3.07)*2.784)
        if fmod(t,2.27)<.099:pair.leap()
        inspect(dt,r,true)
    walk_to(pair.street.porch,true,true)

func run():
    await set_scene()
    if check(pair.setup(g),"wider network"):
        print("Two people ",pair.street.count," accessible cells")
        rehearsal()
        pair.finish()
    print("Tandem ",frames," frames ",total," m, steps ",steps,", hand error ",highest," jump ",hand_jump," speed ",peak_speed," stair ",baseline," near ",peak_delta," wrist ",fastest," gap ",arm," clips ",off_deck)
    print("Worst ",info)
    check(highest<.002,"palms")
    check(off_deck==0,"walls")
    print("Checks ",checks," failures ",failures)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(failures!=0))
