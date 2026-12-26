extends "res://tests/thermals.gd"
## Two flights on one physics timeline. The spare, unrendered traveller
## never sees the viewfinder. Compare every step past the shutter, all
## the way back to the ground, using the very same updraft and terrain.
var flight
var f
var prefix=""
var site=1
var age=1.673
var gap=1.
var seen=0
var plain
var pad
var touch
var render
var jump_at
var stick_at
var direction=Vector2.ZERO
var opening
var wrote=false

func begin_day():
    super.begin_day()
    pad="pad" in opt
    touch="touch" in opt
    render=DisplayServer.get_name()!="headless"
    g.prefs.reduced="reduced" in opt
    g.prefs.large="large" in opt
    g.prefs.running=false
    g.lens.stop_motion=g.prefs.reduced
    g.ui.show()
    g.touch=touch
    hands.pad=pad
    hands.hidden="hidden" in opt
    for flag in opt:
        if flag.begins_with("prefix="):prefix=flag.substr(7)
        if flag.begins_with("age="):age=float(flag.substr(4))
        if flag.begins_with("site="):site=int(flag.substr(5))
    if "red" in opt:
        book.ocean=false
        g.air.set_sail()
    if "hop" in opt:
        home=g.land.at(-11.,21.)
        if "shop" in opt:home=g.land.at(-3.38,.731)
        theta=.861
        if "bread" in opt:
            book.delivered=false
            g.restore_cargo()
        age=.261
    else:
        home=g.air.source(site)
        theta=g.air.path_yaw(site)+PI
    h.warp(home,theta)
    g.field(theta+PI,.0)
    lens.snap_angle(theta+PI,.117,4.03)
    skip_ahead(.703)
    h.halt=.0
    f=g.moments.finder
    flight=f.flight
    plain=Game.Traveler.new()
    plain.setup(g,g.land,g.nav,false)
    plain.warp(h.body.position,h.body.rotation.y)
    plain.can_fly=h.can_fly
    plain.pier_breeze=h.pier_breeze
    print("READY ",h.body.position," heading ",h.body.rotation.y," heading of camera ",lens.yaw," opt ",opt)

func shoot(tag):
    if not render or prefix=="":return
    for i in 2:await process_frame
    await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+tag+".png")==OK,"save image")
    await process_frame

func seek(id):
    for item in g.ui.hits:
        if item[1]==id:return item[0].get_center()
    check(false,"missing "+id)
    return Vector2.ZERO

func press(k,joy,id):
    if failed:return
    if touch:
        if not render:hands.invoke(id)
        else:
            var at=seek(id)
            if failed:return
            hands.down(7,at,false,true)
            hands.up(7,at)
    elif pad:
        hands.gamepad(joy,true)
        hands.gamepad(joy,false)
    else:tap(k)

func leap(on):
    if on:plain.jump()
    if touch:
        if on:
            if render:
                jump_at=seek("jump")
                hands.down(5,jump_at,false,true)
            else:
                jump_at=Vector2.ONE*152.
                hands.jump_id=5
                hands.contact[5]=[jump_at,jump_at,false,"jump",false,true]
                h.jump()
        else:hands.up(5,jump_at)
    elif pad:hands.gamepad(JOY_BUTTON_X,on)
    else:key(KEY_SPACE,on)

func steer(want):
    direction=want
    if touch and not want.is_zero_approx():
        if hands.moving_id<0:
            stick_at=Vector2(157.,g.ui.height()-156.)
            hands.down(2,stick_at,false,true)
        hands.drag(2,stick_at+87.*want,87.*want)
        if not check(hands.moving_id==2 and hands.stick.distance_to(want)<.001,"steering"):return
    elif touch:
        if hands.moving_id>=0:hands.up(2,stick_at,true)
    else:hands.stick=want

func simulate(holding):
    if failed:return
    plain.tick(dt,direction,lens.yaw,false,holding,true,g.crowd)
    g.advance(dt)
    seen+=1
    if plain.body.position.distance_to(h.body.position)>.00021:
        print("AT ",seen," ",h.body.position," ",plain.body.position," ",h.velocity," ",plain.velocity," ",h.dy," ",plain.dy," stick ",hands.stick," ",direction)
    check(plain.body.position.distance_to(h.body.position)<.00021,"path")
    check(plain.velocity.distance_to(h.velocity)<.0001 and is_equal_approx(h.dy,plain.dy),"momentum")
    check(h.grounded==plain.grounded and h.do_glide==plain.do_glide,"cloth and ground")

func motion():
    var v=h.body
    return [v.transform,v.bone("Hat"),v.bone("Head"),v.bone("HandL"),v.bone("FootL"),v.bone("FootR"),h.umbrella.transform,h.velocity,h.dy,h.glide,h.skyhook.bank,h.time_off,h.jump_at,h.jump_queue,h.pivot.stance,g.elapsed,book.seconds]

func original():
    var c=lens
    return [c.yaw,c.pitch,c.radius,c.goal_yaw,c.goal_pitch,c.goal_radius,c.shoulder,c.desired_field,c.clear_radius,c.inertia,c.focus,c.can_drift,c.aligning,c.orbit_rate,c.shot_age,c.style,c.cam.transform,c.cam.fov,hands.hidden]

func bounds(id):
    var margin=1.
    var at=Vector2.ZERO
    for mark in flight.outline:
        var q=lens.cam.unproject_position(mark)/root.get_visible_rect().size
        var d=minf(minf(q.x,1.-q.x),minf(q.y,1.-q.y))
        if d<margin:
            margin=d
            at=q
    gap=minf(gap,margin)
    print(id," margin ",snappedf(margin,.001)," near ",at," eye ",lens.cam.global_position," fov ",snappedf(lens.cam.fov,.01)," caption ",g.prints.where())
    return check(margin>.07,"in frame")

func look():
    var old=original()
    var held=motion()
    var iris=g.moments.iris
    var aperture=iris.stop
    await shoot("start")
    press(KEY_P,JOY_BUTTON_DPAD_RIGHT,"photo")
    if not check(g.mode=="photo" and f.active and flight.active and f.frozen and f.node()==h.body,"shutter"):return
    skip_ahead(.381)
    if not check(motion()==held and g.prints.where()==flight.name,"same instant"):return
    if not bounds("full"):return
    await shoot("full")
    if "pictures" in opt:
        g.ui.hide()
        await shoot("one")
        g.ui.show()
    var side=flight.side
    press(KEY_R,JOY_BUTTON_Y,"portrait")
    skip_ahead(.41)
    if not check(motion()==held,"other side"):return
    if not bounds("reverse"):return
    await shoot("reverse")
    if "pictures" in opt:
        g.ui.hide()
        await shoot("two")
        g.ui.show()
    if not check(side!=flight.side or "shop" in opt,"reversed"):return
    # The trigger can hold the canopy when the X button changes lenses.
    if pad and "hop" not in opt:hands.controller.jumping=true
    press(KEY_F,JOY_BUTTON_X,"pose")
    skip_ahead(.294)
    if not check(flight.setting==1 and motion()==held and iris.stop==aperture,"portrait"):return
    await shoot("near")
    if "pictures" in opt:
        g.ui.hide()
        await shoot("face")
        g.ui.show()
    press(KEY_F,JOY_BUTTON_X,"pose")
    skip_ahead(.291)
    if not check(flight.setting==2 and motion()==held,"panorama"):return
    if not bounds("wide"):return
    if not check(iris.stop==0 and not iris.lens.visible,"distant islands in focus"):return
    await shoot("wide")
    if "pictures" in opt:
        g.ui.hide()
        await shoot("three")
        g.ui.show()
    press(KEY_V,JOY_BUTTON_RIGHT_STICK,"subject")
    skip_ahead(.34)
    if not check(flight.inherited and lens.cam.transform.is_equal_approx(flight.saved) and absf(lens.cam.fov-flight.field)<.001,"opening angle"):return
    await shoot("follow")
    var origin=lens.cam.position
    hands.mouse_look(Vector2(123.,-34.))
    hands.resize_view(-.426)
    skip_ahead(.443)
    if not check(lens.cam.position.distance_to(origin)>.18 and motion()==held,"free movement"):return
    if "aperture" in opt:
        press(KEY_B,JOY_BUTTON_LEFT_STICK,"iris")
        if not check(iris.stop==1 and iris.lens.visible,"focus with the original view"):return
        press(KEY_V,JOY_BUTTON_RIGHT_STICK,"subject")
        press(KEY_F,JOY_BUTTON_X,"pose")
        press(KEY_F,JOY_BUTTON_X,"pose")
        if not check(iris.stop==0 and not iris.lens.visible,"original and panorama have separate apertures"):return
        press(KEY_B,JOY_BUTTON_LEFT_STICK,"iris")
        press(KEY_B,JOY_BUTTON_LEFT_STICK,"iris")
        press(KEY_F,JOY_BUTTON_X,"pose")
        press(KEY_F,JOY_BUTTON_X,"pose")
        press(KEY_F,JOY_BUTTON_X,"pose")
        if not check(iris.stop==2 and iris.lens.visible,"remembered the setting"):return
    if "paper" in opt:
        # Only the printing dialog can cover a paused shutter. Opening or
        # leaving it must not cancel the other finger on the glide button.
        if render:
            press(KEY_Q,JOY_BUTTON_RIGHT_SHOULDER,"hang")
            for i in 8:
                await process_frame
                if not g.taking_picture:break
            if not check(g.modal=="printing" and g.prints.pending.place==flight.name,"caption on card"):return
            skip_ahead(.41)
            await shoot("print")
            press(KEY_E,JOY_BUTTON_A,"attach")
            skip_ahead(.438)
            if not check(g.prints.records[0]!=null and g.prints.records[0].place==flight.name,"mounted on the wall"):return
            wrote=true
        else:
            g.panel("printing")
            g.panel("")
        if not check(g.modal=="" and motion()==held,"after printing"):return
    if render and touch:await shoot("ready")
    if "back" in opt:press(KEY_ESCAPE,JOY_BUTTON_B,"back")
    elif "again" in opt:press(KEY_P,JOY_BUTTON_B,"back")
    else:press(KEY_C,JOY_BUTTON_LEFT_SHOULDER,"still")
    check(g.mode=="field" and motion()==held and not f.frozen and not f.active and not flight.active,"same state")
    check(original()==old and iris.stop==aperture and not iris.lens.visible,"steering lens")
    await shoot("resumed")

func perform():
    if touch:await shoot("ground")
    var hopping="hop" in opt
    if hopping:steer(Vector2.UP)
    leap(true)
    if hopping:leap(false)
    for i in maxi(1,roundi(age/dt)):
        if failed:return
        simulate(not hopping)
    if "turn" in opt:
        steer(Vector2(-.731,-.356))
        for j in maxi(1,roundi(.318/dt)):simulate(true)
    if not check(not h.grounded and (hopping or h.do_glide or age<.23),"in flight"):return
    await look()
    if failed:return
    for i in maxi(1,roundi(.163/dt)):
        if h.grounded:break
        simulate(not hopping)
    if not hopping:
        hands.controller.jumping=false
        leap(false)
    steer(Vector2.ZERO)
    for i in ceili(3.323/dt):
        if failed:return
        if h.grounded:break
        simulate(false)
    check(h.grounded and not h.splash and g.mode=="field","land")
    skip_ahead(.532)
    check(not h.umbrella.visible,"fold")
    print("PASS aerial ",opt," matched ",seen," frames, landed ",h.body.position," margin ",gap," printed ",wrote)
