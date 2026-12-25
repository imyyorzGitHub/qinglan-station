extends "res://tests/supper.gd"
## Real savepoints through a performance, both fares, returning the actors
## to the street on a rainy day, and direct access to the encore.
const S=preload("res://systems/spool.gd")
var box
var spool
var deck
var paid=false
var initial
var at
var before
func snap(id):
    if real_taps and not "all" in flags and not id in flags:
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
    else:
        await super.snap(id)
func fire(code,btn,key):
    if use_pad:controller(btn)
    elif real_taps:button(key)
    elif use_touch:h.invoke(key)
    else:h.press(code)
func more():
    fire(KEY_E,JOY_BUTTON_A,"winder@okay")
func approach():
    if not check(loaded() and box.available(),"save and show"):return false
    if "fast" in flags:
        g.hero.warp(g.town.landmarks.lantern,-2.236)
        advance(1.04)
        if not check(g.quest.current=="lantern","prompt at cart"):return false
        h.press(KEY_E)
    else:
        h.press(KEY_M)
        advance(.286)
        await snap("map")
        fire(KEY_9,JOY_BUTTON_RIGHT_STICK,"place@lantern")
        var close=false
        for j in 257:
            if g.mode!="field":break
            g.advance(.079)
            if not close and g.hero.body.position.distance_squared_to(g.town.landmarks.lantern)<20.137:
                close=true
                await snap("street")
    step(.863)
    print("LANTERN ",g.mode," at ",g.hero.body.position," stop ",g.town.landmarks.lantern," phase ",box.phase)
    if not check(g.mode=="lantern" and box.phase=="invite","cart"):return false
    at=box.old_position
    before=g.crowd.people.gu.actor
    check(not g.lantern.flight.active and before==box.host.actor,"meet actual painter")
    await snap("entry")
    more()
    step(1.829)
    return check(box.phase=="turn","play")
func turn_at(angle):
    return box.art.point(box.art.KEY+Vector3(.108*sin(angle),.108*cos(angle),.11))
func drag_wind(n,cancel=false):
    var base=box.art.key_angle
    var pos=turn_at(base)
    h.down(pointer,pos,false,true)
    if not check(box.drag==pointer,"touch crank "+str(pos)):return
    for j in range(1,30):
        var end=turn_at(base+n*j*PI/29.)
        h.drag(pointer,end,end-pos)
        advance(.039)
        pos=end
    h.up(pointer,pos,cancel)
func wind_hold(on):
    if use_touch:
        if on:
            if real_taps:h.down(pointer,click_point("winder@help"),false,true)
            else:box.down(pointer,Vector2.ZERO,"winder@help")
        elif real_taps:h.up(pointer,click_point("winder@help"))
        else:box.release(pointer,Vector2.ZERO,false)
    elif use_pad:h.gamepad(JOY_BUTTON_X,on)
    elif on:h.keys[KEY_SPACE]=true
    else:h.keys.erase(KEY_SPACE)
func show():
    var turns=0
    while spool.part<S.DEPART and turns<9:
        var act=spool.part
        var key=str(act)
        check(loaded() and initial==b.tender,"ledger "+key)
        check(is_instance_valid(box.art.q.whale) and box.rider.on and not g.lantern.flight.active,"arranged "+key)
        await snap("act"+key)
        if act==S.SHORT and use_touch:
            drag_wind(1.45,true)
            check(spool.x==.0 and is_equal_approx(spool.crank,.0),"cancelled hand")
            drag_wind(1.716)
            check(absf(spool.x-1.716)<.0005,"physical rotation")
            drag_wind(-1.071)
            check(absf(spool.x-.645)<.0005,"physical rewind")
        if act in [S.SHORT,S.HAT]:
            fire(KEY_B,JOY_BUTTON_Y,"winder@notes")
            step(.164)
            await snap("book"+key)
            check(box.sheet==int(act==S.HAT),"book page")
            fire(KEY_B,JOY_BUTTON_Y,"winder@notes")
            advance(.3)
            await snap("off"+key)
        if act==S.LOOP and "extra" in flags:
            h.keys[KEY_D]=true
            step(5.674)
            h.keys.erase(KEY_D)
            check(spool.x>7. and spool.reached,"overtime")
        if act==S.CAT and paid:
            fire(KEY_X,JOY_BUTTON_DPAD_RIGHT,"winder@cat")
            check(spool.paid,"second coin")
        if not spool.reached:
            wind_hold(true)
            var fine=true
            for j in 122:
                advance(.083)
                if j==12:await snap("mid"+key)
                var err=box.rider.skin.distance_to(box.art.grip())
                if err>.001:fine=false
                if spool.reached:break
            wind_hold(false)
            check(fine,"wrist "+key)
        step(.648)
        print("SPOOL ",spool.part," time ",spool.x," reached ",spool.reached," max ",spool.high)
        if not check(spool.reached,"finish "+key):return false
        await snap("stop"+key)
        more()
        advance(1.327)
        if not check(spool.part==act+1 and b.lantern>=spool.part and loaded(),"locked "+key):return false
        if "resume" in flags and act==S.LOOP:
            g.back()
            step(.634)
            if not check(g.mode=="field" and g.hero.body.position.distance_to(at)<.024,"exit midway"):return false
            h.press(KEY_E)
            step(.869)
            await snap("resume")
            more()
            step(.854)
            if not check(box.phase=="turn" and spool.part==S.PEG and spool.x==2.,"resume"):return false
        turns+=1
    check(b.red_ticket==paid and spool.tickets().lower==(10000 if paid else 9900) and spool.tickets().possible==0,"paid once")
    await snap("board")
    fire(KEY_B,JOY_BUTTON_Y,"winder@notes")
    step(.197)
    await snap("till")
    fire(KEY_B,JOY_BUTTON_Y,"winder@notes")
    step(.244)
    await snap("ready")
    return check(spool.part==S.DEPART and box.sheet==-1,"finale")
func air_trip():
    var road=deck.road
    more()
    step(.86)
    await snap("close")
    step(.733)
    await snap("shine")
    step(.468)
    await snap("open")
    step(1.076)
    await snap("first")
    if not check(deck.active and box.phase=="flight" and g.pets.hugged and g.hero.body.seated,"boarded"):return false
    g.save_game(false)
    var pos=b.player_pos
    check(loaded() and Vector2(pos[0],pos[1]).distance_to(Vector2(at.x,at.z))<.019,"save on dry land")
    step(3.15)
    await snap("sky")
    var first=false
    for i in range(1214):
        if road.at!=-1 and not (road.lit&(1<<road.at)):
            var target=road.at
            if not first:
                await snap("ring")
                first=true
            fire(KEY_F,JOY_BUTTON_A,"winder@ring")
            step(.645)
            await snap("echo"+str(target))
        if road.count()==5 or (road.count() and not "allfive" in flags):break
        g.advance(.078)
    check(road.count()==(5 if "allfive" in flags else 1),"light answers")
    g.advance(.065)
    await snap("controls")
    fire(KEY_C,JOY_BUTTON_DPAD_RIGHT,"winder@cat")
    step(2.872)
    await snap("hug")
    if use_touch:
        var point=Vector2(162.,g.ui.height()-132.)
        h.down(pointer,point,false,true)
        h.drag(pointer,point+Vector2(86.,-90.),Vector2(86.,-90.))
        advance(.68)
        h.up(pointer,point+Vector2(86.,-90.))
    else:
        h.keys[KEY_A]=true
        advance(.55)
        h.keys.erase(KEY_A)
    check(not road.auto and not deck.pause,"manual")
    await snap("manual")
    fire(KEY_T,JOY_BUTTON_Y,"winder@guide")
    step(.538)
    check(road.auto,"take me home")
    await snap("lead")
    fire(KEY_E,JOY_BUTTON_B,"winder@leave")
    step(1.019)
    await snap("home")
    if not check(not deck.active and box.phase=="return" and b.lantern==8 and loaded(),"return"):return false
    more()
    step(.956)
    return check(g.mode=="field" and g.hero.body.position.distance_to(at)<.187,"back")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="stepin"
    for k in flags:
        if k.begins_with("prefix="):prefix=k.substr(7)
    use_touch="touch" in flags
    use_pad="pad" in flags
    real_taps=not headless and use_touch and "real" in flags
    await enter({})
    a.leave()
    if "lights" in flags:
        for i in 4:earn(i)
    if "morning" in flags or "rain" in flags:
        if "rain" in flags:earn(0)
        check(b.dawn(),"morning")
    if "apron" in flags:b.clothes=1
    if "sailor" in flags:b.clothes=2
    if "pin" in flags:b.bouquet=[0,[[0,0,144,4],[3,71,91,11],[1,-56,88,8]]]
    if "emblem" in flags:b.emblem=[[0,0,5,0,256,256],[0,3,2,5,352,375]]
    box=g.lantern
    spool=box.s
    deck=box.flight
    paid="sponsor" in flags
    initial=b.tender
    g.sync()
    step(.924)
    if await approach() and await show() and await air_trip():
        check(initial==b.tender and not g.pets.hugged and not g.hero.body.seated and g.hero.body.visible,"home intact")
        check(not g.crowd.people.gu.strolling and before.visible and not g.crowd.anchored,"painter free")
        if "rain" in flags:check(g.rain.rain>.46 and g.sound.showers>.4,"rain returns")
        await snap("end")
        if "encore" in flags:
            h.press(KEY_E)
            step(.428)
            check(box.phase=="invite","encore on field")
            h.press(KEY_E)
            step(2.63)
            check(deck.active,"encore in air")
            g.back()
            step(.542)
            g.back()
            step(.754)
            h.press(KEY_E)
            step(.378)
            h.press(KEY_R)
            step(.678)
            check(box.phase=="turn" and spool.part==0 and b.lantern==8,"replay with save")
            g.back()
            step(.52)
        if "reload" in flags:
            g.save_game(false)
            var save=JSON.parse_string(JSON.stringify(g.saved))
            g.sound.stop_all()
            await create_timer(.164).timeout
            await enter(save)
            step(.55)
            check(b.lantern==S.RETURN and b.red_ticket==paid and b.tender==initial and g.mode=="field","reopened")
        if not headless or "reload" in flags:
            g.hero.warp(g.land.at(-2.81,.827),-2.71)
            step(1.377)
            check(g.lantern.keepsake.whale.visible and g.lantern.hook.visible,"mobile")
            g.lens.staging(g.town.bakery.to_global(Vector3(-.267,2.172,5.369)),g.lantern.hook.global_position-Vector3.UP*.313,34.6,.0)
            g.hands.hidden=true
            step(1.318)
            await snap("token")
            g.lens.pursuit(.0,-.032)
            advance(1.071)
            await snap("bell")
    await process_frame
    g.sound.stop_all()
    await create_timer(.174).timeout
    print("THEATRE ",count," passed, ",errors," failed")
    quit(int(errors>0))
