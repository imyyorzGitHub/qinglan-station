extends "res://tests/passage.gd"
func route():
    var from=g.land.at(-1.22,2.14)
    var to=g.town.landmarks.dock
    print(g.nav.route(from,to))
    for j in 32:
        var z=j+2.
        var s=""
        for k in 22:
            var x=-2.+k*.45
            var at=g.land.at(x,z)
            s+="#" if g.nav.inside(x,z,.28) else ("o" if g.land.road(x,z)>.74 else ("." if g.land.road(x,z)>.31 else " "))
        print("%2d  "%z,s," y=%.2f"%g.land.floor_y(3.,z))
func run():
    flags=OS.get_cmdline_user_args()
    prefix="lead"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
    g=Game.new()
    g.no_input=true
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    b=g.book
    h=g.hero
    keys=g.hands
    g.prefs.reduced="reduced" in flags
    g.touch="touch" in flags
    g.play()
    if "opening" in flags:
        g.film.porch.restore()
        for j in 4:
            step(.732)
            g.film.advance(true)
        step(1.764)
        await photo("loaf")
        step(.459)
        check(g.whistler.bird.visible and g.whistler.stage=="answer","call")
        await photo("answer")
        step(.947)
        await photo("again")
    g.film.skip()
    step(.843)
    if "where" in flags:route()
    var guide=g.whistler
    var k=guide.bird
    await photo("first")
    step(2.619)
    await photo("hello")
    check(k.visible and guide.index==0 and guide.stage=="wait","bird waiting")
    var far=.0
    if "stop" in flags:
        h.jump()
        step(.517)
        check(guide.jump>.0,"jump with me")
        await photo("hop")
        step(1.01)
    g.quest.seek("dock",false)
    var best=100.
    var worst=.0
    var high=100.
    var leak=0
    var opening=100.
    var boundary=100.
    var dist=0.
    var travel=0
    var previous=k.position
    var label=""
    for i in ceili(15./dt):
        if "run" in flags:h.route_speed=5.71
        step(dt)
        var lead=k.position.z-h.body.position.z
        var delta=k.position-previous
        if absf(k.position.z-21.705)<.413:
            opening=minf(opening,1.417-absf(k.position.x-3.2))
        if k.position.z<22.26 and guide.stage=="fly":
            for item in g.town.obstacles:
                if item[4]>1.844 and item[7]:
                    var r=Vector2(item[0]-k.position.x,item[1]-k.position.z).length()-item[2]
                    boundary=minf(boundary,r)
        if h.body.position.z<28.:
            best=minf(best,lead)
            far=maxf(far,lead)
            high=minf(high,(k.position-h.body.position-Vector3.UP*1.16).length())
            if k.visible:
                var pt=g.lens.cam.unproject_position(k.position+Vector3.UP*.18)/root.get_visible_rect().size
                if pt.x<.0 or pt.x>1. or pt.y<.0 or pt.y>1.:leak+=1
            travel+=1
        if i>1:worst=maxf(worst,delta.length()/dt)
        var r=str(roundi(i*dt*3.84))
        if label!=r:
            await photo("lead"+r)
            label=r
            if "report" in flags:print(r," guide ",guide.stage," ",guide.index," ",k.position," girl ",h.body.position," ahead %.3f"%lead)
        if dist<=.226 and "stop" in flags and h.body.position.z>8.:
            h.cancel()
            step(2.932)
            await photo("wait")
            check(guide.stage=="rest" and k.position.z<18.,"stop early at "+str(k.position))
            dist+=1.
            g.quest.seek("dock",false)
        previous=k.position
        if h.arrived or (not h.moving_to and i>6):break
    step(1.436)
    await photo("meet")
    print("guide ",guide.index," ",guide.step_count," strides, ",travel," frames. ahead %.2f..%.2f clearance %.3f speed %.2f exits %d"%[best,far,high,worst,leak])
    check(guide.stage=="rest" and guide.index==guide.PATH.size()-1,"meet "+guide.stage)
    check(worst<14.52,"speed")
    check(high>.69,"passing")
    check(best>.398,"stay ahead")
    print("Pier %.2f Street %.2f"%[opening,boundary])
    check(opening>.711,"through arch")
    check(boundary>.731,"past lanterns")
    print(checks," buoy checks ",failures," failures")
    quit(1 if failures else 0)
