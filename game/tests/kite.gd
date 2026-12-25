extends "res://tests/lantern.gd"
## Meet Zhu by the pier. Take, run, jump, wind in, find five real
## tokens, return both reels and reopen the chapter with the shop gift.
var sands
var pal
var hero
var high=.0
var gap=.0
var margin=1.
var joy_id=17
var start=Vector2.ZERO
var windup=Vector2.ZERO
var signs=0
var per_frame=.04

func bind():
    sands=g.sands
    pal=sands.friend
    hero=g.hero
func walk_in():
    var stake=sands.place()
    if "fast" in flags:
        hero.warp(stake,-PI*.5)
        step(.674)
        if not check(g.quest.current in ["kite","zhu"],"stake in reach"):return false
        if use_pad:controller(JOY_BUTTON_A)
        else:h.press(KEY_E)
    else:
        if use_pad:controller(JOY_BUTTON_BACK)
        else:h.press(KEY_M)
        step(.34)
        await snap("map")
        fire(KEY_0,JOY_BUTTON_LEFT_SHOULDER,"place@kite")
    for j in 764:
        if g.mode=="kite":break
        g.advance(.061)
        if j==53:await snap("approach")
    if not check(g.mode=="kite" and sands.phase=="take" and hero.body.position.distance_to(stake)<.028,"fork"):return false
    advance(.586)
    await snap("reach")
    check(sands.pose_gap<.00031 and sands.paper.fish.visible and not sands.moored.visible and sands.reel.stock.visible,"one reel")
    if "cancel" in flags:
        g.back()
        step(.716)
        check(g.mode=="field" and not sands.reel.stock.visible and sands.moored.visible and not b.twins,"cancel grab")
        g.quest.interact("kite")
        advance(.361)
    if "queue" in flags:
        h.press(KEY_T)
        advance(.029)
        check(sands.phase=="take" and sands.pilot==.0 and sands.queued=="auto","keep animation")
    advance(1.271)
    return check(sands.phase=="race" and sands.awake and not hero.can_fly and g.pets.waiting,"launch")
func steer(v=Vector2.ZERO):
    if use_touch:
        if start==Vector2.ZERO and v!=Vector2.ZERO:
            start=Vector2(147.,g.ui.height()-147.)
            h.down(joy_id,start,false,true)
            check(h.moving_id==joy_id,"stick")
        if start!=Vector2.ZERO:
            if v==Vector2.ZERO:
                h.up(joy_id,start+windup)
                start=Vector2.ZERO
                windup=Vector2.ZERO
            else:
                h.drag(joy_id,start+v*89.,v*89.-windup)
                windup=v*89.
    elif use_pad:h.stick=v
    else:
        h.keys.clear()
        if v.x>.0:h.keys[KEY_D]=true
        if v.x<.0:h.keys[KEY_A]=true
        if v.y<.0:h.keys[KEY_W]=true
        if v.y>.0:h.keys[KEY_S]=true
func auto_steer():
    fire(KEY_T,JOY_BUTTON_Y,"flyfish@auto")
func sample():
    var p=hero.body.position
    var q=pal.ground
    var tan_height=sands.paper.flight.knot.y
    high=maxf(high,tan_height)
    gap=maxf(gap,absf(p.x-q.x))
    if sands.age<.461 or sands.shot.view!=0 or sands.goal>=0:return
    var dim=g.lens.cam.get_viewport().get_visible_rect().size
    for point in [p,pal.z.position,sands.paper.flight.knot+Vector3.UP*.48,pal.kite.flight.knot+Vector3.UP*.341]:
        var u=pos(point)/dim
        if g.lens.cam.is_position_behind(point):
            margin=-1.
        else:margin=minf(margin,minf(minf(u.x,u.y),1.-maxf(u.x,u.y)))
        signs+=1
func span(t):
    var n=ceili(t/per_frame)
    for j in n:
        g.advance(t/n)
        sample()
func fly():
    var q=sands.paper.flight
    var start_x=hero.body.position.x
    await snap("race")
    if "queue" in flags:
        check(sands.pilot<.0,"buffer guide")
        auto_steer()
    steer(Vector2.RIGHT)
    span(.811)
    if not check(hero.body.position.x<start_x-1.228 and hero.velocity.x< -1.89,"sideways"):return false
    await snap("run")
    fire(KEY_SPACE,JOY_BUTTON_A,"flyfish@jump")
    span(.319)
    check(not hero.grounded and pal.raised>.061 and b.twins and sands.gift.visible,"both airborne")
    check(sands.shoal.heads>=5 and loaded(),"first real school")
    await snap("jump")
    span(.681)
    await snap("fish")
    steer(Vector2.UP)
    span(2.581)
    check(q.reach>7.2 and q.spindle>18.,"let out")
    await snap("high")
    steer()
    for j in 4:
        fire(KEY_V,JOY_BUTTON_DPAD_UP,"flyfish@view")
        span(.676)
        check(sands.shot.view==(j+1)%4,"view "+str(j))
        await snap("view"+str(j))
    steer(Vector2.DOWN)
    span(3.612)
    check(q.reach<1.671,"bring down")
    await snap("reel")
    steer()
    fire(KEY_H,JOY_BUTTON_DPAD_DOWN,"flyfish@hide")
    step(.169)
    check(h.hidden,"hide")
    await snap("hidden")
    if use_touch:tap(Vector2(393.,288.))
    elif use_pad:controller(JOY_BUTTON_DPAD_DOWN)
    else:h.press(KEY_H)
    check(not h.hidden,"restore controls")
    if not headless:await snap("restored")
    auto_steer()
    span(1.263)
    await snap("auto")
    span(12.933 if not "short" in flags else 6.816)
    check(sands.jumps>=2 and sands.turns>0 and sands.shoal.passes>=2,"repeat run")
    check(sands.shoal.entered>=5 and sands.shoal.diving>=5,"breach and dive")
    check(gap<4.418 and signs>200 and margin>.016,"both visible")
    check(high>5.622 and q.bound<.00001 and pal.kite.flight.bound<.00001,"line length")
    check(sands.slips==0 and sands.traveled>16.6 and pal.steps>11,"shoreline")
    check(sands.reel.count>108 and sands.pose_gap<.00032 and pal.jig.max_gap<.00032,"turning crank")
    auto_steer()
    advance(1.07)
    print("RUN gap %.3f, centring %.3f, high %.2f" % [gap,margin,high]," jumps ",sands.jumps," fish ",sands.shoal.heads," errors ",sands.pose_gap," ",pal.jig.max_gap)
    return true
func gather():
    var initial_count=b.shell_count()
    var money=b.earned
    var bits=b.shell_bits
    for i in 5:
        await snap("before"+str(i))
        fire(KEY_F,JOY_BUTTON_X,"flyfish@pick")
        var goal=sands.goal
        if not check(goal in sands.STONES,"a target"):return false
        if "abandon" in flags and i==1:
            advance(.374)
            g.back()
            advance(2.274)
            if not check(g.mode=="field" and pal.collecting<0 and b.earned==money+1,"abort"):return false
            h.press(KEY_E)
            advance(2.061)
            if not check(sands.phase=="race","rejoin after abort"):return false
            await snap("again")
            fire(KEY_F,JOY_BUTTON_X,"flyfish@pick")
            goal=sands.goal
        var snapped=false
        for j in 386:
            g.advance(per_frame)
            if sands.goal<0:break
            if pal.take>.352 and not snapped:
                snapped=true
                await snap("token"+str(i))
        if not check(snapped and sands.goal<0 and pal.collecting<0 and pal.mineral==null,"returned "+str(i)):return false
        bits|=1<<goal
        check(b.shell_count()==initial_count+1+i and b.earned==money+1+i and b.shell_bits==bits and not g.yard.shells[goal].visible,"payout "+str(i))
        check(not b.shell(goal) and loaded(),"no second payment")
        step(.371)
    await snap("full")
    fire(KEY_F,JOY_BUTTON_X,"flyfish@pick")
    check(sands.goal<0 and b.shell_bits==bits and b.earned==money+5,"empty shore")
    print("SHELLS ",b.shell_count()," finger error ",pal.stone_error," samples ",pal.samples)
    return check(pal.samples>=5 and pal.stone_error<.00041,"fingers")
func home():
    await snap("empty")
    fire(KEY_E,JOY_BUTTON_B,"flyfish@end")
    advance(.61)
    check(sands.phase=="hang" and pal.z.position.distance_to(sands.place())<2.94,"together")
    await snap("peg")
    advance(1.376)
    check(g.mode=="field" and hero.grounded and hero.can_fly and not hero.body.talk,"free")
    check(sands.moored.visible and not sands.reel.stock.visible and sands.shoal.node.visible==false,"clear race")
    check(g.sound.spooling==.0 and loaded() and b.twins,"saved")
    await snap("end")
    if "reload" in flags:
        var copy=JSON.parse_string(JSON.stringify(g.saved))
        var prev=b.shell_bits
        g.sound.stop_all()
        await create_timer(.183).timeout
        await enter(copy)
        bind()
        advance(.68)
        check(b.twins and b.shell_bits==prev and sands.gift.visible and sands.gift.rod.visible and g.mode=="field","reopen")
        check(sands.paper.has_stamp==("emblem" in flags) and sands.gift.pair[0].has_stamp==sands.paper.has_stamp,"seal")
        if b.phase==b.CLOSED:
            check(b.dawn(),"new day")
            g.sync()
            check(b.shell_bits==0 and sands.gift.visible and sands.nearest()>=0,"renew")
    for k in 2:
        var line=sands.gift
        check(line.pair[k].fish.global_position.distance_to(line.slides[k].to_global(line.RIG))<.00001,"loop")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="kite"
    for k in flags:
        if k.begins_with("prefix="):prefix=k.substr(7)
    headless=DisplayServer.get_name()=="headless"
    use_touch="touch" in flags
    use_pad="pad" in flags
    per_frame=.097 if "slow" in flags else .016667 if "fine" in flags else .0384
    real_taps=not headless and use_touch and "real" in flags
    await enter({})
    a.leave()
    bind()
    if "morning" in flags:check(b.dawn(),"open day")
    if "apron" in flags:b.clothes=1
    if "sailor" in flags:b.clothes=2
    if "emblem" in flags:b.emblem=[[0,3,5,0,256,256],[11,1,1,0,100,138]]
    h.pad=use_pad
    g.sync()
    step(.921)
    b.delivered=false
    check(not sands.available(),"guard before bread")
    b.delivered=true
    var saved_phase=b.phase
    b.phase=b.BAKED
    check(not sands.available(),"guard tray")
    b.phase=saved_phase
    if check(loaded() and not b.twins and sands.available(),"open west beach"):
        if await walk_in() and await fly() and await gather():await home()
    g.sound.stop_all()
    await create_timer(.196).timeout
    print("KITES ",count," passed, ",errors," failed")
    quit(int(errors>0))
