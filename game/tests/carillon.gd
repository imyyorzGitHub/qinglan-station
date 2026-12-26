extends "res://tests/itinerary.gd"
## Read-only live diorama, real input, hardware playback, station guides.
func paint():
    g.ui.queue_redraw()
    await process_frame
    await process_frame
func tap(name1):
    await paint()
    var p=Vector2.INF
    for item in g.ui.hits:
        if item[1]==name1:p=item[0].get_center()
    if not check(p!=Vector2.INF,"button "+name1):return
    if not check(g.ui.hit_at(p)==name1,"free target "+name1):return
    h.down(8,p,false,true)
    h.up(8,p)
func run():
    opt=OS.get_cmdline_user_args()
    prefix="sill/melody"
    var where="tram"
    var station=0
    for arg in opt:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
        if arg.begins_with("from="):where=arg.substr(5)
        if arg.begins_with("route="):station=int(arg.substr(6))
        if arg.begins_with("fps="):dt=1./float(arg.substr(4))
    art="art" in opt or "all" in opt
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    h=g.hands
    b=g.book
    if "large" in opt:g.prefs.large=true
    if "touch" in opt:g.touch=true;g.prefs.touch=true
    if "pad" in opt:h.pad=true
    if "reduced" in opt:g.prefs.reduced=true
    g.saved=Pass.record(where)
    if not check(g.saved!=null and g.saved.size()>0,where):return
    if art:
        g.prefs.quality=2 if not "soft" in opt else 0
        g.apply_prefs()
    g.play(true)
    spend(1.596)
    if not check(g.mode=="field","free"):return
    var before=b.save_data()
    var old=g.lens.cam.global_transform
    var m=g.pocket
    h.press(KEY_M)
    spend(.49)
    await snap("map")
    if not b.home:
        await paint()
        h.press(KEY_F)
        if not check(g.modal=="map" and not "miniport" in g.ui.available(),"not yet"):return
        finish()
        return
    if "touch" in opt:await tap("miniport")
    elif "pad" in opt:h.gamepad(JOY_BUTTON_START,true)
    else:h.press(KEY_F)
    if not check(g.modal==m.PANEL and m.model.cam.current and g.sound.at_table,"open on map"):return
    spend(.626)
    var furniture=m.model.parts.size()
    if not check(m.model.notes.size()==38 and m.model.bulbs.size()==8 and m.count_lights()==0,"onsets and lights"):return
    await snap("first")
    if art and "short" in opt:finish();return
    if "touch" in opt:
        var p=m.crank()
        for finger in 2:
            var ray=Vector2.RIGHT.rotated(finger*.491)*39.
            h.down(5,p+ray,false,true)
            if not check(m.knob,"grab key"):return
            for j in 18:
                ray=ray.rotated(.216)
                h.drag(5,p+ray,Vector2.ZERO)
                g.advance(dt)
            if not check(absf(m.spun)>3.7,"crank angle"):return
            h.up(5,p+ray,finger==0)
            if not check(m.playing==(finger==1),"cancel only first crank"):return
    elif "pad" in opt:h.gamepad(JOY_BUTTON_X,true)
    else:h.press(KEY_SPACE)
    spend(3.543)
    if not check(m.pos>3.51 and m.pos<3.68 and m.playing,"playing"):return
    if not check(m.model.train[0].position.distance_to(m.model.around(-1.323,.32594,.03331))<.0001,"no market yet"):return
    h.press(KEY_R)
    spend(.961)
    await snap("window")
    if not check(m.porch>.99 and m.close,"at home"):return
    h.press(KEY_ESCAPE)
    spend(.9)
    h.press(KEY_SPACE)
    var at=m.pos
    spend(.26)
    if not check(not m.playing and at==m.pos,"frozen"):return
    h.press(KEY_D)
    spend(1.05)
    await snap("station")
    if not check(m.selected==0,"first station"):return
    h.press(KEY_F)
    spend(.95)
    await snap("gears")
    if not check(m.bench>.99 and m.mechanism,"brass"):return
    h.press(KEY_ESCAPE)
    spend(1.1)
    if "touch" in opt:
        var point=Vector2(876.,313.)
        h.down(9,point,false,true)
        h.drag(9,point+Vector2.LEFT*259.,Vector2.LEFT*259.)
        g.advance(dt)
        h.up(9,point+Vector2.LEFT*259.)
        if not check(m.selected==1,"swipe the turntable"):return
        spend(1.1)
        var cart=m.projector(m.model.sights[2],Vector3(.0,.061,.0))
        h.down(1,cart,false,true)
        h.up(1,cart)
        if not check(m.selected==2,"touch a station"):return
    if "pad" in opt:
        h.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
        spend(.994)
        if not check(m.selected==1,"pad station"):return
    h.press(KEY_SPACE)
    spend(28.52)
    if not check(not m.playing and absf(m.pos-m.Box.LEN)<.001,"stop"):return
    h.press(KEY_ESCAPE)
    if not check(g.modal=="map" and not m.model.root.visible and not g.sound.at_table and g.lens.cam.current,"returned to map"):return
    h.press(KEY_M)
    if not check(before==b.save_data() and g.lens.cam.global_transform==old,"untouched ledger and view"):return
    h.press(KEY_PERIOD)
    if not check(m.model.cam.current and m.model.parts.size()==furniture and m.pos==.0,"re-enter "+str(m.model.parts.size())):return
    # Presentation fixture. Use a distinct record just for the miniature.
    var model=m.model
    model.refresh({"departures":17,"first_bake":[0,0,0],"cellar":[2,1,4,1,5,3,3],"lantern":8,"breakfast":[2,[1,0,1,0,1,2]]})
    if not check(model.full and model.sea.visible and m.count_lights()==4,"homecoming"):return
    if not check(not model.pips[1].visible and model.pips[4].visible and not model.players[1].visible and model.players[5].visible,"recorded visitors"):return
    if not check(model.rolls[2][0].visible and not model.rolls[2][1].visible and not model.rolls[3][0].visible,"last pie"):return
    h.press(KEY_SPACE)
    spend(1.42)
    await snap("full")
    if not check(m.night and m.playing and m.model.incense.visible,"light"):return
    if art:
        h.press(KEY_4)
        spend(1.24)
        h.press(KEY_R)
        spend(.836)
        await snap("whale")
        h.press(KEY_Q)
        spend(1.268)
        await snap("family")
        h.press(KEY_H)
        spend(.858)
        await snap("bare")
        h.press(KEY_H)
    g.panel("")
    if not check(g.lens.cam.current and not m.player.playing,"settled"):return
    h.press(KEY_PERIOD)
    h.press(KEY_1+station)
    if not check(not model.full and m.selected==station,"back in the saved town"):return
    spend(1.68)
    if "touch" in opt:await tap("box@visit")
    elif "pad" in opt:h.gamepad(JOY_BUTTON_A,true)
    else:h.press(KEY_E)
    if where=="picnic":
        if not check(g.modal==m.PANEL and m.until>m.clock,"arms full"):return
        finish()
        return
    if not check(g.modal=="" and not m.model.root.visible and g.lens.cam.current,"bound for station"):return
    for j in ceili(32./dt):
        if g.mode!="field" and not (station==0 and g.mode=="loft"):break
        g.advance(dt)
    var expect=["station","loft" if b.day==1 else "depot","fountain","lantern"][station]
    if not check(g.mode==expect,"expected "+expect):return
    spend(.86)
    if not check(b.tender==before.tender and b.day==before.day,"never buys or sleeps"):return
    await snap("there")
    finish()
func finish():
    if failed:return
    print("PASS music box ",checks," checks ",opt)
    g.sound.stop_all()
    quit(0)
