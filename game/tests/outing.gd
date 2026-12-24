extends SceneTree
## Exercise the real invitation, fare, vehicle, boarding and disembarkation
## controls. Kitchen sales fund the windshaft with no credit or free parts.
const Game=preload("res://main.gd")
var g
var car
var b
var flags=[]
var errors=0
var dt=.04
var checks=0
var rail
var h
var keys
func _initialize():
    call_deferred("run")
func check(ok,what):
    if not ok:
        errors+=1
        printerr("FAIL ",what,"  ",g.mode," ",car.stage," t=",car.age," at ",h.body.position)
    checks+=1
    return ok
func step(sec):
    var n=maxi(1,ceili(sec/dt))
    for _s in n: g.advance(sec/n)
func photo(label):
    if DisplayServer.get_name()=="headless" or not (label in flags or "all" in flags): return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/outing-"+label+".png")
func sell(menu):
    b.milled=true
    for j in 3:
        b.shake(j)
        b.gather(2*j)
        b.gather(2*j+1)
    for k in menu: b.add(k)
    b.pack()
    b.bake(3)
    b.set_out()
    for j in b.tray.size():
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                b.sell(k)
                break
func resume(label):
    g.save_game(false)
    var temp=Game.Book.new()
    var ok=temp.restore(JSON.parse_string(JSON.stringify(g.saved)))
    check(ok,"restore "+label)
    check(temp.wind_car==b.wind_car and temp.terminus==b.terminus and temp.tender==b.tender and temp.day==b.day and temp.rides==b.rides,"save "+label)
    var loc=g.land.at(temp.player_pos[0],temp.player_pos[1])
    check(g.nav.navigable(loc),"resume on ground "+label)
func run():
    flags=OS.get_cmdline_user_args()
    if "slow" in flags: dt=.097
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    car=g.tram
    rail=g.town.line
    b=g.book
    h=g.hero
    keys=g.hands
    if "touch" in flags: g.touch=true
    if "large" in flags: g.prefs.large=true
    if "pad" in flags: keys.pad=true
    g.play()
    g.film.skip()
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.cat_friend="solo" not in flags
    sell([0,1,0,1])
    g.sync()
    g.banner_time=.0
    step(.91)
    h.warp(rail.anchor[1])
    step(.69)
    keys.press(KEY_E)
    step(1.02)
    await photo("broken")
    keys.press(KEY_R)
    check(not b.wind_car and b.tender==10,"do not touch the main quest")
    g.back()
    check(b.mend(),"fix bell first")
    b.rang=true
    b.home=true
    b.letters=[4]
    b.dawn()
    check(8 in b.letters,"note on second morning")
    g.sync()
    step(.86)
    g.quest.interact("platform1")
    step(.67)
    keys.press(KEY_R)
    check(not b.wind_car and b.tender==0,"no overdraft")
    g.back()
    sell([1,1,1,1])
    check(b.tender==8,"enough coins")
    g.sync()
    h.warp(g.land.at(-4.17,.72))
    step(.961)
    if "morning" in flags:
        g.hour=.29
        g.goal_hour=.29
        g.land.daylight(.29)
    keys.press(KEY_M)
    step(.33)
    await photo("map")
    if "pad" in flags: keys.gamepad(JOY_BUTTON_Y,true)
    else: keys.press(KEY_R)
    for i in 220:
        step(.1)
        if g.mode!="field": break
    if not check(g.mode=="depot" and car.here==1,"walk to station"):
        quit(1)
        return
    step(.91)
    resume("unfunded")
    await photo("mend")
    keys.press(KEY_E)
    check(not b.wind_car,"require explicit repair")
    if keys.pad: keys.gamepad(JOY_BUTTON_Y,true)
    else: keys.invoke("repair")
    step(.96)
    await photo("repair")
    check(b.wind_car and car.rotor.visible and b.tender==0,"one repair")
    resume("fixed")
    step(.724)
    await photo("whirl")
    step(3.27)
    check(car.stage=="choose" and not b.restore_line(),"repeated transaction")
    await photo("depot")
    if "touch" in flags: keys.invoke("ride@2")
    else:
        keys.press(KEY_1)
        check(car.dest==0,"west")
        keys.press(KEY_RIGHT)
        check(car.dest==2,"east")
        keys.press(KEY_E)
    step(.891)
    resume("boarding")
    await photo("board")
    step(.762)
    await photo("enter")
    step(.568)
    await photo("swivel")
    step(.318)
    await photo("spin")
    step(car.BOARD-car.age+.016)
    step(.892)
    check(g.mode=="tram" and car.stage=="on" and b.terminus==2,"depart")
    resume("moving")
    step(1.677)
    check(car.cat_on==b.cat_friend,"cat")
    await photo("crew")
    keys.press(KEY_E)
    step(.484)
    await photo("hello")
    keys.press(KEY_H)
    car.enlarge(-2.16)
    step(.5)
    await photo("close")
    car.enlarge(2.78)
    keys.press(KEY_R)
    step(1.82)
    check(car.pov,"first-person view")
    await photo("pov")
    keys.press(KEY_R)
    step(1.28)
    await photo("sea")
    keys.mouse_look(Vector2(-316.,31.))
    step(1.436)
    await photo("tail")
    keys.mouse_look(Vector2(697.,-91.))
    step(1.627)
    await photo("front")
    keys.mouse_look(Vector2(-381.,60.))
    step(maxf(.1,car.duration-car.age-.57))
    await photo("braking")
    step(1.149)
    await photo("getoff")
    step(1.17)
    await photo("upright")
    step(1.81)
    await photo("exit")
    check(g.mode=="field" and h.grounded and g.nav.navigable(h.body.position) and h.body.position.distance_to(rail.anchor[2])<.2,"arrive")
    check(not car.cat_on and h.body.terrain==g.nav and not h.body.seated,"grounding")
    resume("arrived")
    if "morning" not in flags:
        check(b.dawn(),"new day")
        g.sync()
        step(1.2)
    for target in [0,1,0,2,1]:
        var departure=b.terminus
        g.quest.interact("platform"+str(departure))
        step(.933)
        await photo("from"+str(departure))
        keys.invoke("ride@"+str(target))
        if not check(g.mode=="tram","board "+str(departure)): break
        step(car.BOARD+.16)
        var alt=0
        var walked=.0
        var maxstep=.0
        var signum=car.signum
        while car.stage=="on":
            var prev=car.distance
            g.advance(dt)
            if (car.distance-prev)*signum<-.0001: alt+=1
            maxstep=maxf(maxstep,absf(car.distance-prev))
            walked+=absf(car.distance-prev)
            if departure==2 and target==0 and absf(car.age-4.81)<.5*dt:
                await photo("day")
                keys.press(KEY_H)
            if departure==2 and target==0 and absf(car.age-8.26)<.5*dt: await photo("day2")
            if departure==2 and target==0 and absf(car.age-17.23)<.5*dt: await photo("day3")
            if departure==2 and target==0 and absf(car.age-21.148)<.5*dt: await photo("day4")
        print(departure," -> ",target," travelled ",walked," duration ",car.duration)
        check(alt==0 and maxstep<=dt*car.SPEED+.0001,"monotonic")
        check(absf(car.distance-rail.stations[target])<.001,"exact stop")
        step(3.05)
        check(g.mode=="field" and g.nav.navigable(h.body.position),"exit "+str(target))
        resume("route "+str(target))
    check(b.rides==6,"all directions")
    h.warp(rail.anchor[0])
    g.quest.interact("platform0")
    step(.834)
    await photo("call")
    check(car.stage=="call","signal")
    step(2.75)
    check(car.stage=="choose" and b.terminus==0,"arrive empty")
    keys.invoke("ride@2")
    step(.91)
    g.back()
    step(.85)
    check(g.mode=="field" and car.stage=="still" and b.terminus==2 and not h.body.seated,"skip boarding")
    g.quest.interact("platform2")
    step(.93)
    keys.invoke("ride@0")
    step(6.247)
    keys.press(KEY_SPACE)
    step(.526)
    await photo("turn")
    step(.875)
    check(g.mode=="field" and h.do_glide and h.glide>.56,"unfold umbrella")
    keys.keys[KEY_SPACE]=true
    keys.keys[KEY_W]=true
    await photo("jump")
    step(1.)
    await photo("glide")
    keys.clear()
    step(2.86)
    await photo("land")
    check(h.grounded and h.body.terrain==g.nav,"return to foot")
    resume("jump")
    step(20.)
    check(car.stage=="still" and b.terminus==0 and not car.cat_on,"car continue")
    if b.season()==2:
        # On the third morning the garland stands share the same grid.
        var posts=g.fairs.program.reserves
        check(posts.size()>0 and g.nav.props.size()==1+posts.size(),"one coach plus the flower stands")
        for stamp in posts: check(g.nav.props.has(stamp),"flower stand still solid")
        g.fairs.program.clear()
    check(g.nav.props==[car.stamp],"only the parked coach remains")
    car.clear_stamp()
    check(g.nav.props.is_empty() and g.nav.original.is_empty(),"all reserved cells released")
    print("Outing ",checks," checks ",b.rides," rides, ",errors," errors")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(0 if errors==0 else 1)

