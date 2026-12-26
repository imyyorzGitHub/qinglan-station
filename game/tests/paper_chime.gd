extends "res://tests/summer_reel.gd"
## The two final stops in the guest book. Keep the player's camera and
## interaction hints. Let the real pendulum ring, with no audio cues here.
func begin_day():
    if DisplayServer.get_name()=="headless":root.size=Vector2i(1440,810)
    g.trips.begin(g.trips.ALL.find("echo" if episode=="shop" else "wingpost"))
    skip_ahead(1.43 if episode=="shop" else 3.76)
    if "foley" in opt:g.sound.settings(.0,.92)

func perform():
    if episode=="shop":await listen()
    else:await gust()

func gust():
    var t=g.supper
    var board=t.breeze
    if not check(t.phase=="platform" and t.summary.ok and t.summary.bags==26 and board.mask==18,"two new people"):return
    marker("车站")
    await wait_seconds(.655)
    tap(KEY_V)
    if not check(board.out,"spin the pinwheel"):return
    marker("信箱")
    await wait_seconds(3.123)
    if not check(board.fold[1].rest==1. and board.fold[4].rest==.0,"waiting"):return
    marker("顾先生")
    var cam=g.lens.cam
    var p=cam.unproject_position(t.people[2].body.to_global(Vector3(.0,.966,.344)))
    var q=cam.unproject_position(t.people[4].body.to_global(Vector3(.0,.966,.344)))
    var flat=DisplayServer.get_name()=="headless"
    if flat:t.down(100,p,"supper@6")
    else:hold_mouse(p,true)
    if not check(t.drag==100,"hold ticket"):return
    var n=roundi(.894/dt)
    for i in n:
        var u=smoothstep(.0,1.,float(i+1)/n)
        var place=p.lerp(q,u)+Vector2.UP*(31.18*sin(PI*u))
        if flat:t.dragged(100,place)
        else:glide_mouse(place)
        await frame()
    if not check(t.exchange.choice and t.exchange.choice.delta==0,"same order"):return
    marker("还是二十六")
    await wait_seconds(1.128)
    if flat:t.release(100,q,false)
    else:hold_mouse(q,false)
    if not check(t.summary.ok and t.summary.bags==26 and t.picks==[0,1,0,1,2,2],"both invited"):return
    marker("陶叔")
    await wait_seconds(2.463)
    check(board.fold[1].rest==1. and board.fold[4].rest==1. and book.bags==23 and book.tender==5,"both at rest")

func listen():
    var bike=g.milk
    var post=bike.chorus
    var bell=g.chime.breeze
    if not check(bike.ready() and post.invited(bike) and book.vanes==63,"six colours"):return
    marker("面包房")
    await wait_seconds(1.103)
    tap(KEY_SPACE)
    marker("起飞")
    if not check(post.active and post.looking,"up to the eaves"):return
    var heard=0
    var horn=false
    for i in roundi(8.73/dt):
        await frame()
        if post.strike>=0:marker("碰")
        if bell.notes!=heard:
            heard=bell.notes
            marker("铃声")
        if bell.answers and not horn:
            horn=true
            marker("汽笛")
    check(not post.active and not post.looking and post.hits==3 and heard==3 and horn and book.tender==24 and book.bags==49,"echo")
