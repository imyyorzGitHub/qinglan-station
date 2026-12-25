extends "res://tests/tongs.gd"
## Cover the three public entrances, interruption, steering, holding
## hands across the jump, three gestures, reload and the change of room.
var walk_scene
var pair
var lanterns
var toe
var hi=.0
var fingers=.0
var hinge=.0
var lift=.0
var max_stage=.0
var path_length=.0
var seen_lines=[]
var lamplight=.0
var run_paid=0
var closest_home=INF
var hand_frame=0
var trip_max=.0
var diff_angle=.0

func align_handles():
    walk_scene=g.homeward
    pair=walk_scene.pair
    lanterns=walk_scene.lamps

func check_fair(while_walking):
    if game_day!=5:return
    if while_walking:check(f.guest==null,"captain off duty")
    else:
        check(f.guest==g.crowd.people.lan,"captain at fair")
        if f.guest:check(f.guest.visiting and not f.guest.strolling,"clear duty")

func frame(dt1):
    var last_angle=g.lens.cam.basis.z
    var old=pair.centre
    g.advance(dt1)
    frames+=1
    if g.mode!="stroll":return
    var step1=pair.centre.distance_to(old)
    path_length+=step1
    trip_max=maxf(trip_max,step1/dt1)
    var angle=g.lens.cam.basis.z.angle_to(last_angle)
    diff_angle=maxf(diff_angle,angle)
    if walk_scene.words and not walk_scene.words in seen_lines:seen_lines.append(walk_scene.words)
    closest_home=minf(closest_home,walk_scene.distance_home)
    max_stage=maxf(max_stage,maxf(pair.height,lamps_glint()))
    lift=maxf(lift,lanterns.whale.height)
    lamplight=maxf(lamplight,lanterns.twin.energy)
    if pair.clock>.51:
        hi=maxf(hi,pair.quality)
        check(pair.quality<.000015,"contact %.6f at %.3f"%[pair.quality,pair.clock])
    for lamp in [lanterns.whale,lanterns.twin]:
        hinge=maxf(hinge,lamp.pivot)
        fingers=maxf(fingers,lamp.error)
        check(lamp.root.is_visible_in_tree()==lamp.child.sk.is_visible_in_tree(),"attached to a visible hand")
        check(lamp.where.is_finite() and lamp.height>.38 and lamp.height<1.659,"lantern "+str(lamp.height))
    if pair.jumping:hi=maxf(hi,pair.quality)
    if walk_scene.speaker>=0:
        var actor=walk_scene.faces[walk_scene.speaker]
        if actor.voicing and actor.tick_speech.x>.06:hand_frame+=1
    check(g.hero.grounded==not pair.jumping,"support")
    if frames%17==0:
        check(b.tender==run_paid and b.phase==b.CLOSED,"no change to stock")
        check(not pair.child.desired_load and not g.hero.can_fly,"the lantern hand")
        check(g.lens.passenger.is_finite() and g.lens.cam.position.is_finite(),"valid camera")
        check(pair.p.strolling and walk_scene.keeper.strolling,"actor control")

func lamps_glint():
    var peak1=.0
    for wick in lanterns.lights:peak1=maxf(peak1,wick.level)
    return peak1

func spend(t):
    var n=maxi(1,ceili(t/dt))
    for k in n:frame(t/n)

func key_hit(code,pad1,tag):
    if g.touch:
        keys.invoke("laneway@"+tag)
    elif keys.pad:joy(pad1)
    else:
        on_keyboard(code,true)
        on_keyboard(code,false)

func call_lamp(n):
    var prev=walk_scene.blink
    for i in n:
        key_hit(KEY_E,JOY_BUTTON_A,"call")
        spend(.125)
    check(walk_scene.taps==n,"buffer %d"%n)
    spend(maxf(1.215,n*.838))
    check(walk_scene.blink==prev+n,"one gesture per press")
    check(walk_scene.stamps&(1<<(n-1)) and walk_scene.last==n,"message "+str(n))

func unwrapped():
    check(not walk_scene.active and not lanterns.active and not lanterns.group.visible,"no stray light")
    check(not b.footpath,"no walk to restore")
    check(not walk_scene.keeper.strolling and not pair.p.strolling,"actors released")
    check(g.lens.passenger==Vector3.ZERO and not g.lens.strolling,"camera release")
    check_fair(false)

func persist(loc):
    resume(loc)
    var restored=Game.Book.new()
    var saved=JSON.parse_string(JSON.stringify(g.saved))
    check(restored.restore(saved),"round trip "+loc)
    check(restored.footpath.size()==6 and Vector2(restored.footpath[0],restored.footpath[1]).distance_to(pair.centre)<.00002,"on course")
    var prior=saved.duplicate(true)
    for tag in ["lamp_message","night_home","footpath"]:prior.erase(tag)
    check(restored.restore(prior) and restored.footpath.is_empty(),"previous edition")
    for bad in [[-1,-4,3.1,0,1,2],["lane",2,3.1,1,1,7],[4,5,2.3,0,2,41],[3,4,2.3,2,0,4],[100,10,1.7,1,1,1],[3,-1,3.1,1]]:
        prior.footpath=bad
        check(not restored.restore(prior) and restored.footpath.is_empty(),"bad route rejected")
    prior.footpath=[]
    prior.night_home=b.day+1
    check(not restored.restore(prior),"future")
    prior.night_home=0
    prior.lamp_message=2
    check(not restored.restore(prior),"no walk yet")
    prior.lamp_message=0
    check(restored.restore(prior),"good again")

func reload():
    var old=pair.centre
    var last=walk_scene.last
    var last_signal=walk_scene.stamps
    var guiding=pair.auto_home
    var save=JSON.parse_string(JSON.stringify(g.saved))
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    keys=g.hands
    h=g.hero
    a=g.salon
    g.saved=save
    g.play(true)
    align_handles()
    check(g.mode=="stroll" and walk_scene.active,"back on the pier")
    check(old.distance_to(pair.centre)<.011,"restore coordinates")
    check(last==walk_scene.last and last_signal==walk_scene.stamps,"remember lights")
    check(guiding==pair.auto_home,"keep guiding")
    spend(.739)
    check_fair(true)

func opening():
    align_handles()
    if game_day!=1:
        check(not walk_scene.available(),"morning")
        keys.press(KEY_5)
        check(g.mode=="field","morning isn't evening")
        sell([0,0,1,1])
        g.sync()
        step(.271)
    check_fair(false)
    run_paid=b.tender
    if "map" in flags:
        keys.press(KEY_M)
        step(.57)
        check("homeward" in g.ui.folio.catalogue,"invitation")
        await photo("invite")
        keys.invoke("homeward")
    elif game_day==1:
        g.after_film("end")
        step(.547)
        await photo("finish")
        if keys.pad:joy(JOY_BUTTON_Y)
        elif g.touch:keys.invoke("homeward")
        else:keys.press(KEY_F)
    else:keys.press(KEY_5)
    if not check(g.mode=="stroll" and walk_scene.active,"holding hands"):return
    check(g.modal=="" and lanterns.active and g.lens.strolling,"street clear")
    check_fair(true)
    spend(.983)
    await photo("pair")
    persist("together")
    check(g.prints.where()=="牵手回家","album entry")
    if "still" in flags:
        key_hit(KEY_H,JOY_BUTTON_DPAD_DOWN,"hide")
        check(keys.hidden,"hide")
        await photo("full")
        if g.touch:tap(Vector2(279,312))
        else:key_hit(KEY_H,JOY_BUTTON_DPAD_DOWN,"hide")
        check(not keys.hidden,"reveal")
    call_lamp(2)
    if "interrupt" in flags:
        if g.touch:
            keys.down(8,Vector2(129.,684.),false,true)
            keys.drag(8,Vector2(129.,576.),Vector2.UP*108.)
            spend(1.425)
            keys.up(8,Vector2(129.,576.))
        else:
            on_keyboard(KEY_W,true)
            spend(1.425)
            on_keyboard(KEY_W,false)
        check(pair.centre.y<32.76,"towards the shop "+str(pair.centre))
        spend(.352)
        var held=pair.centre
        g.panel("pause")
        step(1.031)
        check(pair.centre==held and g.modal=="pause","freeze")
        g.back()
    key_hit(KEY_T,JOY_BUTTON_Y,"lead")
    spend(2.021)
    check(pair.auto_home and pair.path,"direct")
    check(walk_scene.lamps.active,"keeping the lamps")
    key_hit(KEY_SPACE,JOY_BUTTON_X,"jump")
    spend(.346)
    check(pair.height>.216 and pair.jumping,"hop")
    await photo("jump")
    spend(.69)
    check(not pair.jumping and h.grounded,"land")
    if "interrupt" in flags:
        key_hit(KEY_T,JOY_BUTTON_Y,"lead")
        spend(.77)
        check(not pair.path and pair.speed<.01,"hold")
        key_hit(KEY_F,JOY_BUTTON_LEFT_SHOULDER,"face")
        spend(1.251)
        await photo("front")
        key_hit(KEY_F,JOY_BUTTON_LEFT_SHOULDER,"face")
        spend(1.162)
        key_hit(KEY_T,JOY_BUTTON_Y,"lead")
        spend(.807)
    call_lamp(1)
    persist("carrying")
    if "load" in flags:await reload()
    if not walk_scene.active:return
    await photo("road")

func to_granny():
    var cutoff=pair.clock+34.
    while walk_scene.active and not walk_scene.at_home and pair.clock<cutoff:
        frame(dt)
    if not check(walk_scene.at_home,"reached bakery"):return
    spend(3.643)
    check(closest_home<.271,"on doorstep")
    check(walk_scene.answered==3,"three flashes on doorstep "+str(walk_scene.answered))
    check(lamplight>.51,"matching lantern")
    check(lanterns.twin.root.is_visible_in_tree() and lanterns.whale.root.is_visible_in_tree(),"both lamps after arrival")
    check(pair.captain.sk.is_visible_in_tree(),"both walkers after arrival")
    await photo("door")
    call_lamp(3)
    spend(.844)
    check(walk_scene.stamps==7,"all three")
    check(walk_scene.last==b.lamp_message and b.lamp_message==3,"last code to kitchen")
    check(b.night_home==b.day and b.tender==run_paid,"home")
    check(g.prints.where()=="小鲸灯，晚安","album label")
    persist("home")
    check(hinge<.000013 and fingers<.00032,"grip and hook")
    check(hand_frame>4,"mouth movement")
    check(lift>.971 and max_stage>.953,"light up")
    await photo("window")
    if "pin" in flags and DisplayServer.get_name()!="headless":
        keys.press(KEY_Q)
        await process_frame
        await RenderingServer.frame_post_draw
        await process_frame
        check(g.modal=="printing" and g.prints.pending.place=="小鲸灯，晚安","pin")
        await photo("pin")
        g.back()
    key_hit(KEY_G,JOY_BUTTON_DPAD_UP,"tea")
    check(g.mode=="parlour" and a.active,"through the door")
    unwrapped()
    step(.728)
    if a.phase=="welcome":check(a.line==a.Lines.opening(b)[0][1] and "吃面包" in a.line,"pick up at tea")
    await photo("answer")
    resume("sitting")
    a.leave()
    step(.791)
    check(g.mode=="field" and g.hero.can_fly,"outside again")
    keys.press(KEY_5)
    spend(1.566)
    check(walk_scene.active and pair.centre.distance_to(pair.street.pier)<.014,"repeat")
    keys.press(KEY_ESCAPE)
    step(1.026)
    unwrapped()
    check(g.mode=="field" and g.hero.can_fly,"free again")
    resume("out again")
    check(b.dawn(),"next morning")
    resume("morning")
    check(not walk_scene.available(),"rest")
    check(b.night_home==b.day-1 and b.lamp_message==3,"last night's memory")

func run():
    await set_scene()
    await opening()
    if walk_scene.active:await to_granny()
    print("Family ",seen_lines)
    print("Contact ",hi," hinge ",hinge," grip ",fingers," metres ",path_length," angle ",diff_angle)
    print("Lights ",lamplight," raised ",lift," frames ",frames," checks ",checks," failures ",failures)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(failures!=0))
