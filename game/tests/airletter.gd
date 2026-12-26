extends "res://tests/porch.gd"
## Visit the first stop with a blank album. Launch from the lighthouse,
## catch the letter, land on the ridge and take it back out in a portrait.
var m
var post
var widest=.0
var worst=.0
var seen=0
var place
func run():
    flags=OS.get_cmdline_user_args()
    prefix="windpost"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    f=g.film
    p=f.porch
    x=g.hero.body
    h=g.hands
    m=g.moments
    post=m.post
    if "reduced" in flags:g.prefs.reduced=true
    if "large" in flags:g.prefs.large=true
    spend(.68)
    h.press(KEY_T)
    h.press(KEY_1)
    spend(.431)
    h.press(KEY_E)
    var b=g.book
    var a=g.air
    if "sailor" in flags or "apron" in flags:
        b.clothes=2 if "sailor" in flags else 1
        g.loft.chest.restore(g)
    if "touch" in flags:g.touch=true
    if "pad" in flags:h.pad=true
    spend(1.45)
    check(g.mode=="field" and g.trips.live==0 and b.wind_mail()==0,"first stop")
    camera()
    h.press(KEY_7)
    spend(.194)
    check(g.mode=="photo" and m.chosen==m.FREE and not post.letter.visible,"no letter yet")
    h.press(KEY_P)
    spend(.71)
    check(g.mode=="field" and not x.desired_load,"free to fly")
    if g.prefs.reduced:
        g.lens.snap_angle(a.path_yaw(1),.093)
    await snap("start")
    h.keys[KEY_SPACE]=true
    h.press(KEY_SPACE)
    spend(2.21)
    check(g.hero.glide>.89 and not g.hero.grounded,"gliding")
    h.keys[KEY_W]=true
    for j in ceili(5./step):
        g.advance(step)
        var delta=x.position-a.SITES[1]
        delta.y=.0
        if delta.length()<1.26 or g.hero.grounded:break
    h.keys.clear()
    await snap("glide")
    for j in ceili(8./step):
        g.advance(step)
        if not g.hero.grounded:
            check(not post.letter.visible,"hands are still on the umbrella")
        if m.pose==m.LETTER:break
    print("ROOF ",x.position," bearing ",x.rotation.y," mail ",b.letters," grounded ",g.hero.grounded)
    check(g.hero.grounded and a.on_tiles and b.wind_mail()==1 and 6 in b.letters,"one blue letter")
    check(m.pose==m.LETTER,"quiet reading")
    place=x.position
    var album="album" in flags
    if album:b.letters.append_array([5,7])
    await snap("tile")
    check(g.prefs.reduced==(m.at>=.0),"step first unless motion reduced")
    if m.at<.0:
        var turn=-m.at
        follow(.472*turn)
        await snap("step")
        follow(.528*turn)
        await snap("back")
    follow(1.078)
    check(post.letter.visible,"lift the envelope")
    await snap("read")
    await shot("opportunity")
    if "leave" in flags:
        h.keys[KEY_W]=true
        spend(.321)
        check(not post.letter.visible and m.pose==m.FREE and x.position.distance_to(place)>.076,"walk immediately")
        h.keys.clear()
        spend(.431)
    elif "handover" in flags:
        var seal=post.letter.transform
        camera()
        follow(step)
        check(m.pose==m.LETTER and seal.origin.distance_to(post.letter.position)<.032 and post.letter.visible,"continuous engagement")
    else:
        follow(1.834)
        await snap("horizon")
        check(x.head_x<.0 and x.head_y>.12,"follow her gaze")
        follow(2.12)
        check(m.pose==m.FREE and not post.letter.visible,"put it away")
    if g.mode=="field":
        camera()
        if h.pad:
            pad(JOY_BUTTON_DPAD_LEFT)
        elif g.touch:
            for j in 5:h.invoke("pose")
        else:h.press(KEY_7)
    check(g.mode=="photo" and m.chosen==m.LETTER and m.close,"revisit in camera")
    follow(1.237)
    await snap("study")
    follow(1.563)
    await snap("sun")
    await shot("camera")
    check(m.pose==m.LETTER and post.letter.visible and not x.desired_load,"portrait")
    var finder=m.finder
    check(finder.preferred.get("family")==finder.PAPER,"paper in focus")
    if g.touch:await tap_button("subject")
    elif h.pad:pad(JOY_BUTTON_RIGHT_STICK)
    else:h.press(KEY_V)
    spend(.551)
    check(finder.active and finder.caption()=="小满收","address")
    await snap("address")
    await shot("menu")
    check(post.memory==1,"blue stamp")
    var stamp=post.letter.to_global(post.WITHIN)
    corners(finder)
    var tap=g.lens.cam.unproject_position(stamp)
    if "finger" in flags:
        touch_point(tap)
        check(finder.extent<.42,"postal mark tapped on paper")
    else:check(finder.pick(tap),"tap the stamp")
    spend(.352)
    await snap("beam")
    if not g.prefs.reduced:
        check(post.second[1].visible,"first glint")
        spend(.384)
        await snap("rest")
        check(not post.second[1].visible or post.second[1].scale.x<.31,"between glints")
        spend(.284)
        check(post.second[1].visible,"second glint")
        await snap("again")
    check(finder.caption()=="灯塔替我眨了眼","title on zoom")
    spend(.637)
    await snap("stamp")
    if album:
        check(post.leaves==[1,0,2],"preserve collection order")
        h.press(KEY_F)
        spend(.653)
        check(finder.caption()=="屋顶上有一片海" and post.second[0].visible and post.pictures[0].visible,"sail")
        await snap("boat")
        spend(2.71)
        await snap("toward")
        h.press(KEY_F)
        spend(.039)
        await snap("one")
        spend(.673)
        check(finder.caption()=="伞上的小花" and post.second[2].visible and post.pictures[2].visible,"daisies")
        await snap("flowers")
        h.press(KEY_F)
        spend(.743)
        check(post.memory==1,"back to lighthouse")
    else:
        h.press(KEY_F)
        spend(.47)
        check(finder.caption()=="小满收" and finder.extent>.99,"one letter unzoom")
        h.press(KEY_F)
        spend(.595)
        check(finder.caption()=="灯塔替我眨了眼","one letter zoom")
    h.press(KEY_C)
    var grip=post.letter.transform
    spend(.397)
    check(m.finder.frozen and grip==post.letter.transform,"hold the frame")
    if g.touch:await tap_button("portrait")
    elif h.pad:pad(JOY_BUTTON_Y)
    else:h.press(KEY_R)
    spend(.256)
    check(finder.active and finder.caption()=="花形蜡印" and grip==post.letter.transform,"flip frozen envelope")
    await snap("fold")
    finder.magnify(-4.)
    spend(.537)
    await snap("seal")
    h.press(KEY_V)
    h.press(KEY_C)
    follow(.483)
    check(not finder.active and not finder.frozen and g.lens.style=="follow","resume portrait")
    if h.pad:pad(JOY_BUTTON_X)
    elif g.touch:h.invoke("pose")
    else:h.press(KEY_F)
    spend(.875)
    check(m.chosen==m.FREE and m.pose==m.FREE and not post.letter.visible,"forward to free")
    h.press(KEY_A)
    follow(.961)
    check(m.pose==m.LETTER and post.letter.visible,"back to letter")
    h.press(KEY_A)
    spend(.969)
    check(m.pose==m.WAVE and not post.letter.visible,"skip the salt bun")
    h.press(KEY_P)
    spend(.453)
    check(g.mode=="field" and not post.letter.visible and not x.desired_load and g.hero.can_fly,"return to hike")
    check(seen>9 and widest<1.03 and worst<.0001,"pinch and wrist")
    if g.touch:
        await tap_button("ledger")
        spend(.371)
        await tap_button("read@0")
    else:
        if h.pad:pad(JOY_BUTTON_DPAD_UP)
        else:h.press(KEY_B)
        spend(.384)
        await shot("diary")
        if h.pad:pad(JOY_BUTTON_Y)
        else:h.press(KEY_P)
    spend(.422)
    check(g.modal=="mail" and m.can_read(),"diary")
    await shot("mail")
    if h.pad:pad(JOY_BUTTON_Y)
    elif g.touch:await tap_button("stamp_view")
    else:h.press(KEY_P)
    spend(.318)
    check(g.mode=="photo" and not g.modal and m.journal and finder.active and finder.caption()=="小满收","take out a page of the diary")
    await shot("unfold")
    if album:
        h.press(KEY_A)
        spend(.121)
        check(post.memory==2,"choose umbrella in album")
    if g.touch:await tap_button("back")
    else:h.press(KEY_P)
    spend(.663)
    check(g.modal=="mail" and g.mode=="field" and g.memo==(2 if album else 0) and not post.letter.visible,"return to that letter")
    await shot("return")
    h.press(KEY_ESCAPE)
    check(g.modal=="ledger","same place in diary")
    h.press(KEY_ESCAPE)
    check(g.mode=="field" and not g.modal and g.hero.can_fly and not post.lit,"still on the roof")
    if "quick" in flags:
        camera()
        h.press(KEY_7)
        h.press(KEY_C)
        h.press(KEY_V)
        spend(1.52)
        check(finder.active and finder.caption()=="小满收" and not finder.frozen,"pose and focus in the same frame")
        h.press(KEY_2)
        h.press(KEY_7)
        h.press(KEY_V)
        h.press(KEY_4)
        spend(1.736)
        check(not finder.active and not post.lit and not m.unfold and m.pose==m.MOTH,"change of mind")
        h.press(KEY_P)
        spend(.47)
    if "cargo" in flags:await carry()

    print("READ ",seen," contact samples, wrist ",rad_to_deg(widest)," degrees, grip ",worst*1000.," mm, ",calls," checks ",bad," failed")
    g.sound.stop_all()
    quit(1 if bad else 0)

func carry():
    # A new customer can appear while she is reading. Use the same
    # loaded tray as the window test. The four buns are never spent.
    var b=g.book
    g.hero.warp(g.nav.snap(g.land.at(-3.84,4.67)),-.201)
    b.tray=[1,0,1,0]
    b.phase=b.BAKED
    g.restore_cargo()
    spend(1.4)
    var stock=b.tray.duplicate()
    check(x.vessel=="Pan" and x.desired_load,"buns in hand")
    h.press(KEY_H)
    h.press(KEY_B)
    h.press(KEY_P)
    h.press(KEY_P)
    spend(.86)
    check(not h.hidden,"the letter has its own controls")
    check(m.journal and post.letter.visible and m.finder.caption()=="小满收" and not x.desired_load,"lay the tray aside")
    await shot("parcel")
    h.press(KEY_V)
    spend(.71)
    await snap("hat")
    h.press(KEY_H)
    h.press(KEY_P)
    check(g.modal=="mail" and not h.hidden and not post.lit and not post.letter.visible,"wrap after portrait")
    for j in 2:h.press(KEY_ESCAPE)
    spend(.8)
    check(x.vessel=="Pan" and x.desired_load and not g.hero.can_fly,"keep the cargo")
    check(b.tray==stock and b.sold.is_empty(),"no sale")
    await shot("tray")

func corners(finder):
    var cam=g.lens.cam
    for a in [-.089,.089]:
        for b in [-.058,.058]:
            var goal=post.letter.to_global(Vector3(a,b,.0))
            var pt=cam.unproject_position(goal)
            var origin=cam.project_ray_origin(pt)
            var ray=cam.project_ray_normal(pt)
            var depth=post.touch_depth(origin,ray,false)
            check(is_finite(depth) and absf(depth-origin.distance_to(goal))<.0005,"sheet corner")
    var beyond=post.letter.to_global(Vector3(-.121,.073,.0))
    var pixel=cam.unproject_position(beyond)
    check(post.touch_depth(cam.project_ray_origin(pixel),cam.project_ray_normal(pixel),true)==INF,"leave space beside the stamp")

func touch_point(pt):
    for down in [true,false]:
        var e=InputEventScreenTouch.new()
        e.index=1
        e.pressed=down
        e.position=pt
        h.read(e)

func tap_button(id):
    if DisplayServer.get_name()=="headless":
        h.invoke(id)
        return
    g.ui.show()
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var pt=Vector2.ZERO
    for hit in g.ui.hits:
        if hit[1]==id:pt=hit[0].get_center()
    check(g.ui.hit_at(pt)==id,"tap "+id)
    touch_point(pt)

func pad(button):
    h.gamepad(button,true)
    h.gamepad(button,false)

func camera():
    if h.pad:pad(JOY_BUTTON_DPAD_RIGHT)
    elif g.touch:h.invoke("photo")
    else:h.press(KEY_P)

func follow(dt):
    var n=ceili(dt/step)
    for j in n:
        g.advance(dt/n)
        check(x.bone("FootR").is_finite() and x.bone("FootL").is_finite(),"on the tiles")
        if m.pose!=m.LETTER or m.amount<.999 or m.at<.708:continue
        seen+=1
        var hand=x.bone("HandR")
        var arm=x.bone("ForeR")
        widest=maxf(widest,(hand.origin-arm.origin).angle_to(-hand.basis.y))
        var to_page=post.letter.transform.affine_inverse()
        var index=to_page*x.bone("IndexTipR")*Vector3(.01394905,-.01969957,.00615181)
        var thumb=to_page*x.bone("ThumbTipR")*Vector3(.00073223,-.02088696,-.00004531)
        worst=maxf(worst,post.error)
        worst=maxf(worst,index.distance_to(Vector3(-.019988,-.021806,.00172)))
        worst=maxf(worst,thumb.distance_to(Vector3(-.040853,-.037821,-.001239)))
        check(post.letter.visible,"held")

func snap(tag):
    if tag not in flags and "all" not in flags:return
    g.ui.hide()
    await shot(tag)
