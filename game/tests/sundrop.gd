extends "res://tests/seedflight.gd"
## The same welcome is reachable from the HTML roof, on a controller
## and by touching the 3D kitten. Test a new story and a borrowed one.
func run():
    flags=OS.get_cmdline_user_args()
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
    h=g.hands
    x=g.hero.body
    f=g.film
    p=f.porch
    r=g.flower_round
    b=g.book
    meadow=r.field
    var entry=f.doorstep
    if "touch" in flags:g.touch=true
    if "pad" in flags:h.pad=true
    if "reduced" in flags:g.prefs.reduced=true
    if "resume" in flags:
        g.saved=g.trips.record("breeze")
        g.saved.windseed=false
    var snapshot=JSON.stringify(g.saved)
    spend(.78)
    await shot("welcome")
    if "roof" in flags:entry.enter(g,2)
    elif "pad" in flags:
        h.gamepad(JOY_BUTTON_X,true)
        h.gamepad(JOY_BUTTON_X,false)
    elif DisplayServer.get_name()!="headless":
        var at=g.lens.cam.unproject_position(g.pets.face.global_position)
        print("Cat screen ",at," / ",g.ui.W,"x",g.ui.H)
        await process_frame
        await RenderingServer.frame_post_draw
        check(g.ui.available()[0]=="play","play is first")
        check(g.ui.hit_at(at)=="doorstep","cat has a hit region")
        var n=10 if g.touch else 100
        h.down(n,at,false,g.touch)
        h.up(n,at)
    else:h.press(KEY_C)
    check(entry.packed and g.mode=="title","cat greets us")
    if not entry.packed:quit(1);return
    if not "fast" in flags:
        for pair in [["nuzzle",.31],["whiskers",.74],["sneeze",1.27],["flight",1.58],["feather",1.978],["brim",2.65],["wait",3.528]]:
            spend(pair[1]-entry.clock)
            if pair[0]=="nuzzle":check(g.pets.mien.lid>.821,"eyes closed")
            if pair[0]=="whiskers":
                await take("nose",g.pets.face,Vector3(.0,.019,.074),Vector3(.176,.016,.673),30.)
            if pair[0]=="feather":check(x.head_x<.36,"looks up")
            await shot(pair[0])
        check(not entry.first and meadow.hat().distance_to(entry.seed.global_position)<.011,"contact on brim")
        check(not b.windseed and JSON.stringify(g.saved)==snapshot,"only a greeting")
        await take("hat",x,Vector3(.12,1.49,.13),Vector3(.51,.171,1.36),23.)
        h.press(KEY_C)
        spend(.39)
        check(entry.calls==2 and not entry.first,"a second pat")
    if "trial" in flags:
        h.press(KEY_T)
        h.press(KEY_2)
        h.press(KEY_ENTER)
        spend(1.)
        var borrowed=g.trips.record("oneleft")
        check(g.trips.live==1 and not entry.carried and b.windseed==borrowed.windseed and b.nursery==borrowed.nursery,"trial unaffected")
    elif "resume" in flags:
        h.press(KEY_ENTER)
        spend(.096)
        check(g.mode=="field" and not entry.carried and not b.windseed,"original save unaffected")
    else:
        h.press(KEY_ENTER)
        spend(.924)
        check(g.mode=="chat" and entry.carried and b.windseed and meadow.brim.visible,"a seed in the story")
        await shot("opening")
        g.back()
        spend(3.52)
        check(g.mode=="field" and not entry.hint and b.windseed,"a seed to plant")
        await shot("way")
        resume("the roof")
        await jump()
    print("Sundrop ",calls," checks ",bad," failures")
    g.sound.stop_all()
    await process_frame
    quit(int(bad>0))
