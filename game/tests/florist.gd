extends "res://tests/supper.gd"
## Leave the critical path by the baker's gate. Make a lapel pin, undo two
## actions, walk away, and restore the result from a JSON round trip.
var shop
var bench
var des
var solo=false
func snap(id):
    if real_taps and not "all" in flags and not id in flags:
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
    else:
        await super.snap(id)
func focus():
    shop=g.blooms
    bench=shop.art
    des=shop.q
func start():
    if solo:
        await enter({})
        a.leave()
        check(b.dawn(),"new morning")
        if "apron" in flags:b.clothes=1
        if "sailor" in flags:b.clothes=2
        if not "late" in flags:b.bouquet=[3,[[0,0,136,0],[4,-43,62,4],[3,53,94,1]]]
        g.sync()
    else:
        var day=Game.Book.new()
        day.introduced=true
        day.delivered=true
        var stamp=day.save_data()
        stamp.erase("bouquet")
        stamp.erase("posy")
        await enter(stamp)
    focus()
    check(shop.offered() and loaded(),"wax paper")
    g.hero.warp(g.land.at(3.35,.91),1.732)
    g.lens.pursuit(.0,-1.23)
    advance(1.271)
    await paths()
func paths():
    if "road" in flags:h.press(KEY_U)
    else:
        h.press(KEY_M)
        advance(.286)
        await snap("map")
        if use_pad:controller(JOY_BUTTON_LEFT_STICK)
        elif real_taps:button("place@petals")
        else:h.invoke("place@petals")
    var reached=false
    for i in 172:
        if g.mode!="field":break
        g.advance(.071)
        if g.hero.body.position.distance_to(g.town.landmarks.petals)<2.471 and not reached:
            await snap("street")
            reached=true
    print("Florist ",g.mode," at ",g.hero.body.position," goal ",g.town.landmarks.petals," active ",shop.phase)
    if not check(g.mode=="petals" and shop.making,"find shop"):return
    advance(.42)
    await snap("near")
    if "quick" in flags:h.press(KEY_E)
    advance(.871+maxf(.0,shop.entry-shop.visit))
    await snap("desk")
func move_finger(j,v,cancel=false):
    var origin=bench.photo(bench.piece(j))
    var p=bench.photo(Vector3(v.x,.081,bench.REST.z-v.y))
    h.down(pointer,origin,false,true)
    if headless:
        shop.drag(pointer,p)
        shop.up(pointer,p,cancel)
        h.contact.clear()
        return
    for i in 8:
        var at=origin.lerp(p,(i+1)/8.)
        h.drag(pointer,at,(p-origin)*.125)
        advance(.047)
        if i==4:await snap("drag"+str(j))
    h.up(pointer,p,cancel)
func craft():
    var goal=b.contract()
    var money=b.tender
    var existing=b.bouquet.duplicate(true)
    if use_touch:
        if real_taps:tap(bench.photo(bench.piece(0)))
        else:shop.drop(0)
    elif use_pad:controller(JOY_BUTTON_A)
    else:h.press(KEY_1)
    advance(.32)
    await snap("pick")
    advance(.332)
    await snap("arc")
    advance(.329)
    await snap("first")
    advance(.411)
    if not check(des.flowers.size()==1 and des.flowers[0][0]==0,"one daisy"):return
    if use_pad:
        controller(JOY_BUTTON_DPAD_DOWN)
        controller(JOY_BUTTON_A)
    elif use_touch:await move_finger(1,Vector2(-.06,.09))
    else:h.press(KEY_2)
    advance(1.261)
    if not check(des.flowers.size()==2 and des.flowers[1][0]==1,"poppy"):return
    if use_touch:await move_finger(4,Vector2(.078,.123),true)
    if not check(des.flowers.size()==2,"cancel gesture"):return
    if use_touch:await move_finger(3,Vector2(.07,.088))
    else:h.press(KEY_4)
    advance(1.339)
    check(des.flowers.size()==3,"star spray")
    h.press(KEY_5)
    advance(1.391)
    var old=des.arrangement()
    if use_pad:controller(JOY_BUTTON_LEFT_SHOULDER)
    elif real_taps:button("florist@undo")
    else:h.press(KEY_Z)
    check(des.flowers.size()==3,"undo")
    h.press(KEY_Z)
    check(des.flowers.size()==2,"undo twice")
    h.press(KEY_Y)
    h.press(KEY_Y)
    check(des.arrangement()==old,"redo twice")
    await snap("laid")
    if real_taps:tap(bench.photo(bench.spool(1)))
    elif use_pad:controller(JOY_BUTTON_X)
    else:h.press(KEY_C)
    advance(.32)
    if not check(des.colour==1,"change ribbon"):return
    h.press(KEY_R)
    advance(.17)
    await snap("turn")
    check(des.arrangement()!=old and des.valid(des.arrangement()),"spin")
    h.press(KEY_ESCAPE)
    advance(.372)
    await snap("leave")
    check(shop.phase=="leave" and b.bouquet==existing,"confirm discard")
    h.press(KEY_ESCAPE)
    advance(.611)
    if use_pad:controller(JOY_BUTTON_Y)
    elif real_taps:button("florist@tie")
    else:h.press(KEY_SPACE)
    advance(.498)
    await snap("ends")
    advance(.53)
    await snap("twist")
    advance(.569)
    await snap("pull")
    advance(.347)
    await snap("knot")
    advance(1.469)
    await snap("keep")
    if not check(shop.phase=="keep","bow"):return
    if "again" in flags:
        h.press(KEY_R)
        advance(1.041)
        check(shop.on_desk(),"retie")
        h.press(KEY_SPACE)
        advance(3.147)
    var recipe=des.arrangement()
    if use_pad:controller(JOY_BUTTON_A)
    elif real_taps:button("florist@tie")
    else:h.press(KEY_ENTER)
    advance(.893)
    check(g.mode=="field" and b.contract()==goal and g.hero.body.visible,"free to go")
    check(b.tender==money and loaded(),"no cost")
    var man=solo and not existing.is_empty()
    check((b.posy if man else b.bouquet)==recipe,"wrapped")
    await snap("away")
    if solo:
        g.lens.staging(g.hero.body.to_global(Vector3(.686,1.656,1.22)),g.hero.body.to_global(Vector3(.091,1.36,.0)),34.2,.0)
        g.ui.hide()
        advance(.29)
        await snap("bonnet")
        if "sides" in flags and b.posy:
            var head=g.hero.body
            var target=shop.studs[1].root.to_global(Vector3(.0,.025,-.073))
            var camera=g.lens.cam
            for n in 3:
                camera.fov=31.62
                camera.position=target+head.global_basis*Vector3(.0,.139,.736).rotated(Vector3.UP,-.29+n*1.33)
                camera.look_at(target)
                await snap("badge"+str(n))
        g.ui.show()
    if "reload" in flags:
        g.save_game(false)
        await enter(JSON.parse_string(JSON.stringify(g.saved)))
        focus()
        check(g.mode=="field" and b.contract()==goal and loaded() and recipe==(b.posy if man else b.bouquet),"save")
        await snap("again")
        var bad=b.save_data()
        bad.bouquet=[2,[[1,23,119,1],[1,23,119,1]]]
        check(not Game.Book.new().restore(bad),"duplicate")
        bad.bouquet=[2,[[13,0,133,0]]]
        check(not Game.Book.new().restore(bad),"unknown flower")
        bad.bouquet=[2,[[1,0,90,24]]]
        check(not Game.Book.new().restore(bad),"turn too far")
        bad.bouquet=[2,[[1,-62,11,1]]]
        check(not Game.Book.new().restore(bad),"off mat")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="summer"
    for s in flags:
        if s.begins_with("prefix="):prefix=s.substr(7)
    use_touch="touch" in flags
    use_pad="pad" in flags
    real_taps=use_touch and not headless and "real" in flags
    solo="home" in flags
    await start()
    if shop.on_desk():await craft()
    g.sound.stop_all()
    await create_timer(.118).timeout
    print("WAX ",count," passed, ",errors," failed")
    quit(1 if errors else 0)
