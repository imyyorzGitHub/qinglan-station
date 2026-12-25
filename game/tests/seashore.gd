extends "res://tests/picnic.gd"
## The beach surface underneath each trade token has a different slope.
## Try the reach from either side, with and without the first delivery.
var girl
var which=2
var gap=.563
var yaw=1.763
var at
func day_one():
    b.introduced=true
    if "load" not in args:
        b.delivered=true
    if "tray" in args:
        b.water=true
        b.gates=[0,2,0]
        batch()
func run():
    draw=DisplayServer.get_name()!="headless"
    trace="trace" in args
    prefix="touch"
    dt=1./30.
    for item in args:
        if item.begins_with("prefix="):prefix=item.substr(7)
        if item.begins_with("art="):pics=item.substr(4).split(",")
        if item.begins_with("fps="):dt=1./float(item.substr(4))
        if item.begins_with("gap="):gap=float(item.substr(4))
        if item.begins_with("yaw="):yaw=float(item.substr(4))
        if item.begins_with("index="):which=int(item.substr(6))
    await boot()
    girl=g.hero.body
    if "apron" in args or "sailor" in args:
        b.clothes=1 if "apron" in args else 2
        g.sync()
    if "loop" in args:
        for i in 9:
            which=i
            yaw=i*2.334+.22
            gap=[.055,.233,.391,.578,.746,.891,1.012,1.159,1.296][i]
            await test_one()
    else:await test_one()
    await stop()
    print("SEASHORE ",checks," checks ",failed," fail")
    quit(1 if failed else 0)
func test_one():
    at=g.yard.places[which]
    var away=Vector3(sin(yaw),.0,cos(yaw))*gap
    var start=at+away
    var side=Vector3(away.z,.0,-away.x).normalized()
    g.hero.warp(g.land.at(start.x,start.z))
    girl.rotation.y=yaw+PI
    g.pets.together=false
    var spot=g.hero.body.position
    g.lens.pursuit(.0,yaw)
    g.ui.visible=false
    span(.47)
    if "side" in args:
        g.lens.staging(at+side*2.647+Vector3.UP*.612+away*.177,at+away*.59+Vector3.UP*.706,42.,.0)
    elif "front" in args:
        g.lens.staging(at+side*1.319+Vector3.UP*.934-away.normalized()*1.917,at+away*.39+Vector3.UP*.641,39.,.0)
    if trace:print("READY ",which," ",spot.distance_to(at)," ",g.quest.current," ",girl.vessel)
    if trace:
        print("BONES ",girl.bone("ArmR").origin," ",girl.bone("ForeR").origin," ",girl.bone("HandR").origin," ",girl.socket())
    await photo("start")
    var old=b.earned
    var count=ceili(1.44/dt)
    g.hands.press(KEY_E)
    var focus=0.
    var max_step=.0
    var last=spot
    var knee_min=INF
    var glove_gap=.0
    for n in count:
        g.advance(dt)
        var t=(n+1)*dt
        if trace and (n%2==0 or n<4) and t<1.112:
            var x=girl.bone("ArmR").origin
            var y=girl.socket()
            print("AT %.3f "%t,x.snapped(Vector3.ONE*.001)," ",y.snapped(Vector3.ONE*.001)," ",girl.to_local(at).snapped(Vector3.ONE*.001))
        for mark in [.10,.2,.3,.4,.5,.6,.7,.8,.9,1.]:
            if t+.0001>=mark and t-dt+.0001<mark:await photo("take%d"%roundi(mark*10.))
        focus=maxf(focus,girl.position.distance_to(spot))
        var knee=girl.to_global(girl.bone("CalfR").origin)
        knee_min=minf(knee_min,knee.y-g.land.floor_y(knee.x,knee.z))
        for mitt in g.galley.draught.mitts:
            if mitt.visible:
                var j=g.galley.draught.mitts.find(mitt)
                var hand=girl.bone("Hand"+("L" if j==0 else "R")).origin
                glove_gap=maxf(glove_gap,hand.distance_to(mitt.position))
        max_step=maxf(max_step,girl.position.distance_to(last))
        last=girl.position
    var reach=g.quest.shore
    if trace or "measure" in args:
        print("KNEE %.4f  MITTS %.4f"%[knee_min,glove_gap])
        print("TOUCH #%d  times %d gap %.4f closest %.4f slide %.4f"%( [which,reach.hits,reach.error,reach.minimum,focus] ))
    check(b.earned==old+1,"token "+str(which))
    check(not g.yard.shells[which].visible,"once")
    check(g.hero.grounded and g.mode=="field","back on the path")
    check(focus<1.234 and max_step<dt*5.66,"no long slide")
    check(not reach.active and reach.token==null,"nothing left in hand")
    check(knee_min>.021,"right knee")
    check(glove_gap<.001,"mitt follows wrist")
    check(reach.hits>=1,"touch")
    if reach.hits>0:check(reach.error<.013,"reached surface")
