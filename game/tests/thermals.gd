extends "res://tests/upswing.gd"
## One flight in the free camera. First all three letters have to
## have been collected, so the updraft no longer turns the camera for us.
var home
var theta
func begin_day():
    episode="sky"
    super.begin_day()
    book.letters=[4,5,6,7]
    book.ocean=true
    if "lemon" in opt:
        for j in 7:book.cellar.append([60,20,0,0])
        book.wing=1
    g.air.set_sail()
    h.body.target=Vector3.ZERO
    home=g.air.source(1)
    theta=g.air.path_yaw(1)+PI
    h.warp(home,theta)
    g.field(theta+.347,.0)
    lens.snap_angle(theta+.347,-.014,2.364)
    lens.can_drift=false
    skip_ahead(1.136)
    g.banner_time=.0
    g.toast_time=.0
    if not hands.hidden:tap(KEY_H)

func stage(angle,pitch,radius,span,from=Vector2.ZERO,to=Vector2.ZERO):
    var turn=lens.goal_yaw
    var slope=lens.goal_pitch
    var width=lens.goal_radius
    var ticks=roundi(span/dt)
    for i in ticks:
        if done or failed:return
        var q=(i+1.)/ticks
        var c=smoothstep(.0,1.,q)
        lens.drift(lens.goal_yaw-lerpf(turn,theta+angle,c),lerpf(slope,pitch,c)-lens.goal_pitch)
        lens.zoom(lerpf(width,radius,c)-lens.goal_radius)
        hands.stick=from.lerp(to,c).rotated(lens.yaw)
        await frame()
        if "trace" in opt and (i==0 or frames%6==0):
            print("track %.2f "%(frames*dt),h.body.position.snapped(Vector3.ONE*.01)," r ",snappedf(lens.clear_radius,.01)," flying ",h.do_glide," contact ",h.grounded)

func perform():
    if not check(h.grounded and h.can_fly and g.mode=="field" and hands.hidden,"on the hill"):return
    marker("风从花里来")
    await stage(.174,.016,2.936,1.224)
    if done:return
    key(KEY_SPACE,true)
    marker("_接住风")
    await stage(.571,-.098,3.251,1.581)
    if done or not check(h.skyhook.spread>.934 and not h.grounded,"fully open"):return
    var dir=Vector2(-.995,-.11).normalized()
    await stage(1.374,.094,3.226,1.28)
    if done:return
    marker("飞过灯塔")
    var away=Vector2(-.89,.373).normalized()
    await stage(2.971,.764,3.932,2.48,dir,away)
    if done:return
    var turn=Vector2(-.784,.627).normalized()
    await stage(3.819,.399,3.195,1.839,away,turn)
    if done:return
    marker("栈桥上见")
    key(KEY_SPACE,false)
    await stage(4.919,.137,3.494,1.124,turn,Vector2.DOWN)
    if done:return
    await stage(6.195,.086,2.742,1.316,Vector2.DOWN,Vector2.ZERO)
    await stage(7.676,.054,2.243,1.972)
    check(g.land.deck_height(h.body.position.x,h.body.position.z)>.2 and h.grounded and not h.umbrella.visible and not h.splash and h.body.position.distance_to(home)>9.,"soft landing")
