extends "res://tests/seashore.gd"
var c
var plan
var hero
var shadow
var pointer=62
var stamp={}
var poses=0
func run():
    draw=DisplayServer.get_name()!="headless"
    trace="trace" in args
    prefix="sandcastle"
    dt=1./30.
    for item in args:
        if item.begins_with("prefix="):prefix=item.substr(7)
        if item.begins_with("art="):pics=item.substr(4).split(",")
        if item.begins_with("fps="):dt=1./float(item.substr(4))
    await begin()
    if g.mode=="shade":
        await play()
    await stop()
    print("SUNSHADE ",checks," checks ",failed," fail")
    quit(1 if failed else 0)
func begin():
    await boot(stamp)
    c=g.cove
    plan=c.q
    hero=g.hero
    shadow=c.scene
    if not stamp:
        hero.warp(g.land.at(12.643,20.016),.18)
        g.lens.pursuit(.0,PI+.317)
        span(.41)
        await photo("bay")
    if "map" in args:
        g.hands.press(KEY_M)
        span(.26)
        check(g.modal=="map","open atlas")
        await photo("map")
        g.hands.invoke("place@tide")
    else:g.quest.seek("tide",true)
    for _n in ceili(9.15/dt):
        if g.mode!="field":break
        g.advance(dt)
    check(g.mode=="shade" and c.active,"shade")
    if trace:print("BEACH ",g.mode," at ",hero.body.position," wanted ",c.place()," action ",g.quest.current," ",g.toast)
    if g.mode!="shade":return
    span(.786)
    await photo("open")
    var grip=hero.body.bone("HandL")*c.shade.PALM
    check(hero.umbrella.visible and c.shade.spread>.99,"keep the shade over the sand")
    check(grip.distance_to(hero.umbrella.transform*c.shade.LEATHER)<.0002,"hand on shaft")
    check(c.shade.material.get_shader_parameter("sliding")>.999,"outer ribs extended")
    span(1.047)
    await photo("start")
    span(1.96)
    check(plan.reached==b.neighbours and shadow.awake,"initial progress")
    check(surfaces(),"unique shells")
    await photo("stand")
func surfaces():
    var numbers=[int(shadow.shell.get_meta("rank"))]
    for crab in shadow.clan:
        var host=crab.home
        if not host or not host.is_inside_tree():return false
        var n=int(host.get_meta("rank"))
        if n in numbers:return false
        numbers.append(n)
    return numbers.size()==4 and numbers[0]==3-plan.reached
func at_screen(i):
    var point=plan.points[i] if i>=0 else plan.space()
    return g.lens.cam.unproject_position(shadow.location(point,.124))
func try_one(i,wrong=false):
    var name=str(i) if not wrong else "wrong"
    if g.touch:
        var p=at_screen(i)
        g.hands.down(pointer,p,false,true)
    elif g.hands.pad:
        for j in 35:
            if plan.actor>=0:break
            plan.steer(plan.points[i])
            span(.069)
    else:g.hands.press(KEY_1+i)
    span(.611)
    check(plan.actor==i,"choose "+name)
    if trace:print("CHOOSE ",name," ",plan.stage," ",plan.points)
    await photo("choose"+name)
    if g.touch:
        var p=at_screen(i)
        if "taps" in args:
            g.hands.up(pointer,p)
            span(.28)
            g.hands.down(pointer,at_screen(-1),false,true)
        else:
            var target=at_screen(-1)
            for step in 14:
                var end=p.lerp(target,float(step+1)/14.)
                g.hands.drag(pointer,end,end-p)
                span(.052)
        g.hands.up(pointer,at_screen(-1))
    elif g.hands.pad:
        g.hands.gamepad(JOY_BUTTON_A,true)
        g.hands.gamepad(JOY_BUTTON_A,false)
    else:g.hands.press(KEY_E)
    var seen={}
    var over=false
    var min_gap=INF
    for j in ceili(12.1/dt):
        g.advance(dt)
        var phase=plan.stage
        min_gap=minf(plan.any_distance(),min_gap)
        if phase not in seen and plan.t>.279:
            seen[phase]=true
            if trace:print("TEST ",name," ",phase," ",plan.points[i]," ",plan.reached," ",b.neighbours)
            await photo(phase+name)
        if phase=="change" and plan.take>.417 and not over:
            over=true
            await photo("mid"+name)
        if plan.actor<0:break
    span(.991)
    check(plan.actor==-1,"returns "+name)
    check(min_gap>-.032,"space between neighbours")
    check(surfaces(),"four homes after "+name)
func play():
    var first=2-b.neighbours
    var gestures=b.earned
    var pay=b.tender
    if first==2 and "quick" not in args:
        await try_one(0,true)
        check(plan.wrong==1 and b.neighbours==0,"no ill-fitting house")
    for i in range(first,-1,-1):
        if plan.actor>=0:break
        await try_one(i)
        check(b.neighbours==3-i,"remember move "+str(i))
        check(b.earned==gestures and pay==b.tender,"no fee, no coins")
        if i>0 and "resume" in args:
            stamp=copy()
            await stop()
            await begin()
            check(plan.reached==3-i,"resume at low tide")
    check(c.finished and b.neighbours==3,"moved in")
    await photo("complete")
    span(1.992)
    g.hands.press(KEY_H)
    span(.18)
    await photo("photo")
    g.hands.press(KEY_H)
    if "again" in args:
        g.hands.press(KEY_R)
        span(.672)
        check(not c.finished and plan.reached==0,"play again")
        await try_one(2)
        check(b.neighbours==3,"replay preserves reward")
    g.hands.press(KEY_ESCAPE)
    span(.923)
    check(not c.active and g.mode=="field" and b.neighbours==3,"go home")
    var prev=copy()
    var reader=Book.new()
    check(reader.restore(prev),"read")
    prev.erase("neighbours")
    check(reader.restore(prev) and reader.neighbours==0,"previous saves")
    prev.neighbours=4
    check(not reader.restore(prev),"reject spare rank")
    await photo("home")
    check(c.rail and c.rail.visible and c.pendants.size()==3,"permanent window")
    if "window" in args:
        var saved=copy()
        await stop()
        await boot(saved)
        c=g.cove
        check(c.rail and c.rail.visible and c.pendants.size()==3,"three cords on load")
        g.hero.warp(g.land.at(-5.246,-.371),PI*1.287)
        var place=c.rail.global_position+Vector3.DOWN*.246
        g.lens.pursuit(.0,.393)
        span(.886)
        check(c.noticed,"earshot")
        await photo("walk")
        g.ui.visible=false
        g.lens.staging(place+Vector3(-.312,.164,1.541),place,39.,.0)
        span(.326)
        await photo("pendants")
        g.lens.staging(place+Vector3(2.027,.122,4.219),place+Vector3.RIGHT*.7,44.,.0)
        span(.514)
        await photo("window")
        g.sync()
        check(c.pendants.size()==3,"only one set")
        b.neighbours=0
        g.sync()
        check(not c.rail.visible,"new slot clears ornaments")
