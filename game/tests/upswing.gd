extends "res://tests/summer_reel.gd"
## A single uncut take. Start on the pier on the second evening.
## From the first frame only use the stick, sprint, jump, camera
## controls and the same updraft guide that a player can choose.
var lens
func begin_day():
    super.begin_day()
    lens=g.lens
    h.warp(g.land.at(4.093,32.846),PI-.073)
    g.field(PI+.51,.0)
    lens.snap_angle(PI+.51,-.034,2.184)
    skip_ahead(1.818)
    g.banner_time=.0
    g.toast_time=.0
    if not hands.hidden:tap(KEY_H)

func circle(angle,height,r,span,direction=Vector2.ZERO):
    var start_angle=lens.goal_yaw
    var lift=lens.goal_pitch
    var radius=lens.goal_radius
    var total=roundi(span/dt)
    for j in total:
        if done or failed:return
        var u=smoothstep(.0,1.,(j+1.)/total)
        lens.drift(lens.goal_yaw-lerpf(start_angle,angle,u),lerpf(lift,height,u)-lens.goal_pitch)
        lens.zoom(lerpf(radius,r,u)-lens.goal_radius)
        hands.stick=direction.rotated(lens.yaw)
        await frame()
        if not check(g.pets.cat.position.distance_to(h.body.position)>.548,"give Mai-li room"):return

func perform():
    if not check(h.can_fly and g.mode=="field" and hands.hidden,"wrong start"):return
    if not check(g.nav.navigable(h.body.position) and book.day==2,"on the pier"):return
    marker("等风")
    await circle(PI+.279,.014,2.379,1.236)
    marker("_栈桥")
    var north=Vector2(-.014,-1.).normalized()
    await circle(PI-.106,.048,2.653,1.561,north)
    if done:return
    marker("小满，快跑")
    key(KEY_SHIFT,true)
    await circle(PI-.862,.069,2.946,.489,north)
    if done:return
    tap(KEY_SPACE)
    await circle(PI-1.483,.167,3.878,1.452,north)
    if done:return
    key(KEY_SHIFT,false)
    hands.stick=Vector2.ZERO
    marker("_上岸")
    g.air.choose(1)
    lens.can_drift=false
    await circle(.037,.234,4.041,1.242)
    if done:return
    lens.can_drift=true
    await walk()
    if done or not check(h.body.position.distance_to(g.air.source(1))<.36,"found the updraft"): return
    marker("借把伞")
    await wait_seconds(1.22)
    if done:return
    key(KEY_SPACE,true)
    await wait_seconds(2.143)
    if done or not check(h.glide>.97,"umbrella"):return
    marker("_飞")
    key(KEY_W,true)
    for j in ceili(5./dt):
        await frame()
        var delta=h.body.position-g.air.SITES[1]
        delta.y=.0
        if delta.length()<1.26 or h.grounded or done:break
    key(KEY_W,false)
    key(KEY_SPACE,false)
    if done:return
    marker("屋顶上的信")
    await wait_seconds(1.56)
    if done or not check(6 in book.letters and g.air.on_tiles,"landed"):return
    var view=lens.goal_yaw
    await circle(view-1.071,.019,3.176,2.)
    if done:return
    await circle(view-2.596,.034,2.411,2.31)
    await wait_seconds(.973)
