extends "res://tests/stroll.gd"
## A walk directed by tapping a real 3D point. Cross a reload boundary,
## keep the pulse train in order, and allow one command to take both
## to tea. Exercise interrupted paths separately from guided ones.
var station
var retina
var hello_at=-1.
var greeted_at=-1.
var glimpses=0
var lit=0
var last_reading=0

func touch_lamp(wick,cancel=false):
    var where=retina.unproject_position(wick.where)
    check(not retina.is_position_behind(wick.where),"facing the light")
    tap(where,Vector2.INF,cancel)

func observe():
    var old=station.answered
    frame(dt)
    if station.answered>old:
        if station.answered==3:hello_at=pair.clock
        if station.answered<=3 and lanterns.twin.root.is_visible_in_tree() and not retina.is_position_behind(lanterns.twin.where):glimpses+=1
    if greeted_at<.0 and station.words==station.GUESS[0][1]:
        greeted_at=pair.clock
        check(hello_at>=.0 and greeted_at-hello_at>=.142,"line after third pulse")
    if station.answered and lanterns.twin.energy>.681:
        if last_reading!=station.answered:
            lit+=1
            last_reading=station.answered

func street_taps():
    var before=pair.centre
    touch_lamp(lanterns.whale,true)
    check(station.taps==0 and not pair.path,"release a cancelled finger")
    for i in 6:
        touch_lamp(lanterns.whale)
        spend(.041)
    check(station.taps==3,"three taps at most")
    spend(2.051)
    check(station.blink==3 and station.stamps==4,"three real flashes")
    touch_lamp(lanterns.whale)
    spend(1.163)
    touch_lamp(lanterns.whale)
    spend(.991)
    touch_lamp(lanterns.whale)
    spend(1.336)
    check(station.blink==6 and station.packets==3 and station.stamps==7 and station.last==2,"read distinct words")
    check(pair.centre==before,"no accidental movement")
    keys.press(KEY_F)
    spend(1.564)
    var target=Vector2(3.423,31.73)
    var ground=pair.street.world(target)
    var at=retina.unproject_position(ground)
    check(not retina.is_position_behind(ground),"pier in view")
    tap(at)
    check(not pair.path.is_empty() and not pair.auto_home and station.marked.is_finite(),"tap the pier")
    spend(.811)
    keys.press(KEY_G)
    check(station.invited and pair.auto_home,"from a tapped point to tea")
    spend(.553)
    on_keyboard(KEY_W,true)
    spend(.34)
    on_keyboard(KEY_W,false)
    check(not station.invited and not pair.path,"take over from either guide")
    spend(.796)
    var next=Vector2(3.471,26.67)
    tap(retina.unproject_position(pair.street.world(next)))
    spend(3.968)
    check(not pair.path and pair.centre.distance_to(next)<.091,"tap destination "+str(pair.centre))
    check(not station.marked.is_finite(),"remove the marker")
    persist("tapped")

func receive_signals():
    keys.press(KEY_T)
    for i in ceili(30./dt):
        observe()
        if station.porch:break
    check(station.porch and station.answered==0,"porch in sight")
    if "early" in flags:
        # The initial greeting must survive an early answer.
        touch_lamp(lanterns.whale)
    for i in ceili(7.91/dt):observe()
    check(greeted_at>hello_at and glimpses>=1,"saw the greeting")
    var n=4 if "early" in flags else 3
    check(station.answered==n and lit==n,"all flashes crest "+str(lit))
    check(station.announced and station.at_home and station.near,"home")
    touch_lamp(lanterns.twin)
    spend(.234)
    touch_lamp(lanterns.twin)
    for i in ceili(4.21/dt):observe()
    check(lit==n+2 and station.answered==lit,"two back to us")
    check(b.lamp_message==2,"at supper")
    persist("reply")
    if "load" in flags:
        await reload()
        station=walk_scene
        retina=g.lens.cam
        check(station.announced and station.at_home,"already greeted")
    keys.press(KEY_SPACE)
    spend(.278)
    check(pair.jumping,"last hop")
    keys.press(KEY_ESCAPE)
    step(.318)
    unwrapped()
    check(g.hero.grounded and g.hero.can_fly and h.body.position.distance_to(h.safe)<.064,"release on the ground")

func direct():
    keys.press(KEY_G)
    check(station.invited and pair.auto_home,"take me straight home")
    for i in ceili(45./dt):
        observe()
        if a.active:break
    check(a.active and g.mode=="parlour","through the door")
    check(b.night_home==b.day and b.lamp_message==0,"remember a quiet night")
    check(hello_at>=.0 and greeted_at>hello_at,"all the way to the last signal")
    unwrapped()
    resume("tea")

func run():
    await set_scene()
    align_handles()
    station=walk_scene
    retina=g.lens.cam
    if game_day!=1:
        sell([0,1,0,1])
        g.sync()
        step(.733)
    run_paid=b.tender
    keys.press(KEY_5)
    if check(station.active,"walk"):
        spend(1.282)
        if "direct" in flags:direct()
        else:
            street_taps()
            await receive_signals()
    print("Steps ",path_length," lit ",lit," lines ",seen_lines)
    print("Third ",hello_at," noticed ",greeted_at," visible ",glimpses," frames ",frames," checks ",checks," failures ",failures)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(failures!=0))
