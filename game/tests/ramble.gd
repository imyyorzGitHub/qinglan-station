extends "res://tests/picnic.gd"
## A voluntary walk. Start at the counter, wait for Mai-li, then walk
## using the normal point-to-ground controller. All shell and apron
## checks go through the same keys used by a player.
var nose
var hero
var k
func day_one():
    b.introduced=true
    if "letter" in args or "flower" in args or "mother" in args:
        b.delivered=true
    if "mother" in args:
        b.water=true
        b.gates=[0,2,0]
        batch()
        b.set_out()
        for _i in b.tray.size():
            for slot in b.remaining_slots():
                if b.tray[slot]==b.order():
                    b.sell(slot)
                    break
        b.mend()
        b.rang=true
        b.home=true
        b.dawn()
    if "flower" in args:
        b.water=true
        b.gates=[0,2,0]
func motion():
    return [g.mode,g.quest.current,hero.body.position,k.cat.position,nose.phase,nose.gap,k.next,k.route.size(),k.lead_speed]
func steer():
    if g.touch:g.hands.invoke("findit")
    elif g.hands.pad:
        g.hands.gamepad(JOY_BUTTON_Y,true)
        g.hands.gamepad(JOY_BUTTON_Y,false)
    else:g.hands.press(KEY_X)
func escort():
    if g.touch:g.hands.invoke("guide")
    elif g.hands.pad:
        g.hands.gamepad(JOY_BUTTON_Y,true)
        g.hands.gamepad(JOY_BUTTON_Y,false)
    else:g.hands.press(KEY_T)
func run():
    draw=DisplayServer.get_name()!="headless"
    trace="trace" in args
    prefix="maihe"
    for a1 in args:
        if a1.begins_with("prefix="):prefix=a1.substr(7)
        if a1.begins_with("art="):pics=a1.substr(4).split(",")
        if a1.begins_with("fps="):dt=1./float(a1.substr(4))
    await boot()
    hero=g.hero
    k=g.pets
    nose=g.scout
    nose.debug=trace
    var ui=g.hands
    if "flower" in args:
        hero.warp(g.land.at(-18.47,-6.911))
        k.cat.position=g.land.at(-18.02,-6.14)
    elif "mother" in args:
        hero.warp(g.land.at(4.47,32.49))
        k.cat.position=g.land.at(4.63,33.411)
    span(.287)
    if trace:print("START ",motion())
    ui.press(KEY_C)
    for n in ceili(11./dt):
        if g.mode=="act":break
        g.advance(dt)
    span(.826)
    check(g.mode=="act" and g.pal.phase=="pat","pat")
    await photo("offer")
    if trace:
        print("REQUEST from ",motion()," grounded ",hero.grounded," permitted ",nose.permitted()," ready ",not k.waiting," legal ",g.nav.navigable(k.cat.position)," snap ",g.nav.snap(k.cat.position)," scent ",nose.guide.choose(k.cat.position))
    steer()
    if trace:print("ACTION ",motion()," grounded ",hero.grounded," message ",g.toast)
    var closest=INF
    for _i in ceili(.251/dt):
        g.advance(dt)
        var anchor=hero.body.position+Vector3.UP*.876
        closest=minf(closest,g.lens.cam.position.distance_to(anchor))
    check(closest>1.48,"portrait to field avoids crossing hat")
    if trace:print("ASK ",motion())
    check(g.mode=="field" and nose.active() and k.leading,"voluntary walk")
    if nose.active():await explore()
    await stop()
    print("RAMBLE ",checks," checks ",failed," fail")
    quit(1 if failed else 0)
func explore():
    var target=nose.goal.target
    var key=nose.goal.key
    var place=hero.body.position
    print("POI ",key," ",target)
    await photo("sniff")
    if "soon" in args:
        escort()
        check(nose.accompanying and not hero.moving_to,"wait for the cat to take a step")
        span(.91)
        check(hero.body.position.distance_to(place)<.061,"leave room")
        span(1.623)
        check(hero.moving_to and nose.accompanying,"take off")
        escort()
        span(.516)
        check(not hero.moving_to and not nose.accompanying and nose.active(),"wait together")
        escort()
        span(.327)
        check(hero.moving_to,"return to the walk")
        g.hands.keys[KEY_A]=true
        span(.143)
        g.hands.keys.erase(KEY_A)
        check(not hero.moving_to and not nose.accompanying,"steer freely")
        span(.307)
        place=hero.body.position
    span(.92)
    await photo("lift")
    span(2.81)
    if trace:print("STOP ",motion())
    await photo("wait")
    check(hero.body.position.distance_to(place)<.042,"no auto-pilot")
    check(nose.waiting or nose.phase=="dig","waits nearby")
    check(nose.gap<5.94,"stays in view")
    check(absf(k.face.rotation.x)<.836,"natural head tilt")
    if "return" in args:
        var new_start=k.cat.position
        g.hands.press(KEY_C)
        span(3.4)
        check(not nose.active() and not k.leading and k.together,"come back")
        check(k.cat.position.distance_to(place)<minf(2.,new_start.distance_to(place)),"back at our feet")
        return
    var first=false
    var saw=false
    if "pair" in args:
        escort()
        check(nose.accompanying,"follow the cat")
    else:check(hero.go(target,2.758),"walk to destination")
    for n in ceili(28./dt):
        g.advance(dt)
        if trace and n%roundi(1./dt)==0:print("STEP ",motion())
        if not nose.active():break
        if n==roundi(1.336/dt):await photo("tail")
        if not first and nose.phase=="lead" and nose.steps>9.73:
            first=true
            await photo("heel")
        if nose.phase=="dig" and not saw and nose.age>.234:
            saw=true
            await photo("dig")
    span(.36)
    print("END ",motion())
    if "pair" in args:
        check(not hero.moving_to and not nose.accompanying and g.mode=="field","we choose the interaction")
    check(not nose.active() and nose.focus==key,"found "+key)
    check(k.cat.position.distance_to(hero.body.position)>.373,"room for two")
    check(nose.steps>1. or saw,"kitten moved")
    check(not nose.guide.visited.is_empty(),"remember")
    await photo("found")
    if key.begins_with("shell"):
        check(g.quest.current==key,"shell, not kitten")
        var old=b.earned
        g.hands.press(KEY_E)
        span(.72)
        check(b.earned==old+1 and not g.yard.shells[int(key.substr(5))].visible,"collected")
        var new=nose.guide.choose(k.cat.position)
        check(new.is_empty() or new.key!=key,"no duplicates")
        await photo("collect")
    if key.begins_with("air"):
        check(g.quest.wind_spot==int(key[-1]),"air guide")
        g.hands.keys[KEY_SPACE]=true
        g.hands.press(KEY_SPACE)
        span(2.146)
        check(hero.glide>.0 and not hero.grounded,"lift off")
        await photo("glide")
    if "smell" in args:
        for n in ceili(36./dt):
            g.advance(dt)
            if nose.hint:break
        check(nose.hint and not nose.active(),"voluntary curiosity")
        await photo("ask")
        if nose.hint:
            g.hands.invoke("findit")
            span(.283)
            check(nose.active() and nose.goal.key!=key,"search again")
            g.hands.press(KEY_P)
            span(.149)
            check(g.mode=="photo" and not nose.active() and not k.leading,"stop for photo")
