extends "res://tests/passage.gd"
var q
var k
var cap
var lens
var peak=.0
var tilt=.0
var slip=.0
var feet=0
var happy=.0
var dip=.0
var contacts=0
var clearance=INF
var cheeky=false
var airy=0
var last=Vector3.ZERO
var frames=0
var initial=3.652
var next=1.681
var turn=INF
var start_x=INF
var frame=.611
var exit_by=""
var captured=false
var milestones={}
var leaving=false

func run():
    flags=OS.get_cmdline_user_args()
    prefix="hat"
    dt=1./30.
    for arg in flags:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
        if arg.begins_with("fps="):dt=1./float(arg.substr(4))
        if arg.begins_with("wait="):initial=float(arg.substr(5))
        if arg.begins_with("next="):next=float(arg.substr(5))
        if arg.begins_with("turn="):turn=float(arg.substr(5))
        if arg.begins_with("x="):start_x=float(arg.substr(2))
        if arg.begins_with("frame="):frame=float(arg.substr(6))
        if arg.begins_with("exit="):exit_by=arg.substr(5)
    g=Game.new()
    g.no_input=true
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    keys=g.hands
    h=g.hero
    b=g.book
    q=g.whistler
    k=q.bird
    cap=q.cap
    lens=g.moments.finder
    g.prefs.reduced="reduced" in flags
    g.prefs.large="large" in flags
    g.touch="touch" in flags
    g.play()
    g.film.skip()
    if is_finite(start_x):h.warp(g.land.at(start_x,2.14),.091)
    if is_finite(turn):h.body.rotation.y=turn
    step(initial)
    await play_cap()
    print("CAP ",flags," ",checks," checks ",failures," failures. speed %.2f tilt %.2f slip %.3f mm samples %d face %.2f depth %.3f starts %d last %s"%[peak,tilt,slip*1000.,feet,happy,dip,cap.attempts,q.stage])
    quit(1 if failures else 0)

func hop():
    if g.touch and DisplayServer.get_name()!="headless":
        await button("jump")
    elif "pad" in flags:
        keys.gamepad(JOY_BUTTON_X,true)
        keys.gamepad(JOY_BUTTON_X,false)
    else:
        keys.press(KEY_SPACE)

func shot(tag):
    if tag in milestones:return
    milestones[tag]=true
    if "show" in flags:print(tag," at ",snappedf(frames*dt,.01)," ",cap.phase," ",snappedf(cap.age,.01)," bird ",k.position," joy ",h.body.joy," v ",q.h.velocity)
    await photo(tag)

func sample():
    step(dt)
    frames+=1
    peak=maxf(peak,last.distance_to(k.position)/dt)
    last=k.position
    if cap.phase=="":return
    if cap.phase=="leave" and cap.together:
        cheeky=true
        var hat=h.body.to_global(h.body.bone("Hat")*cap.CENTRE)
        var keel=k.to_global(k.joint("Keel").origin)
        if cap.age<.46:clearance=minf(clearance,keel.y-hat.y)
    if cap.phase=="rise":airy+=1
    if cap.contact>=1.:
        for s in [1.,-1.]:
            var p=k.to_global(k.joint("Foot"+("L" if s>.0 else "R")).origin)
            var offset=p.distance_to(cap.sole(s))
            slip=maxf(slip,offset)
            feet+=1
        var a=h.body.carry.global_basis.y.normalized().angle_to(Vector3.UP)
        tilt=maxf(tilt,rad_to_deg(a))
        happy=maxf(happy,h.body.joy)
        dip=maxf(dip,cap.sink)
        contacts+=1

func play_cap():
    print("WALK ",h.body.position," ",h.body.outfit," bearing ",h.body.rotation.y," cargo ",h.body.vessel," ",h.body.desired_load," bird ",k.position," ",q.stage," ",q.index," hop ",q.hop_age)
    var origin=h.body.position
    await hop()
    step(minf(.451,next*.472))
    await shot("echo")
    print("FIRST ",cap.invitation," ",q.jump," ",q.hop_age," ",h.burst," ",h.actual_speed," ",h.body.gesture)
    step(next-minf(.451,next*.472))
    await shot("reply")
    if "single" not in flags:await hop()
    last=k.position
    var seen=false
    for i in ceili(11.5/dt):
        sample()
        var t=cap.age
        if cap.phase in ["spring","rise","roost"]:seen=true
        if cap.phase=="spring":
            if t>.116:await shot("brace")
        elif cap.phase=="rise":
            if t>.146:await shot("lift")
            if t>cap.length*.413:await shot("high")
            if t>cap.length*.72:await shot("flare")
            if t>cap.length-.131:await shot("drop")
        elif cap.phase=="roost":
            await shot("land")
            if t>.131:await shot("duck")
            if t>.59:await shot("giggle")
            if t>1.48:await shot("peek")
            if t>2.113:await shot("laugh")
            if t>3.46:await shot("balance")
        elif cap.phase=="leave":
            if cap.together and t>.135:
                await shot("together")
                if "both" in flags and not captured:await picture()
            if t>.22:await shot("off")
            if t>.67:await shot("return")
        if not captured and "portrait" in flags and ((cap.phase=="roost" and t>=frame) or (cap.phase=="rise" and frame<.0 and t-cap.length>=frame)):
            await picture()
        if exit_by!="" and cap.phase==exit_by and not leaving and t>=.161:
            leaving=true
            if "third" in flags:await hop()
            else:g.quest.seek("dock",false)
        if seen and cap.phase=="":break
        if not seen and i*dt>2.2:break
    await shot("after")
    if "single" in flags or "miss" in flags:
        check(not seen and cap.attempts==0,"one jump")
        return
    if not check(seen and cap.attempts==1,"one visit"):return
    check(cap.phase=="" and h.body.visitor==null,"release visitor")
    check(peak<12.412,"continuous travel")
    if exit_by=="":
        check(tilt<12.1,"bread stays upright")
        check(contacts*dt>4.11 and airy*dt>.928,"complete landing")
        check(happy>.81 and dip>.034,"giggle")
        check(slip<.0011,"no sliding")
        check(h.body.position.distance_to(origin)<.011,"feet stay")
        if "portrait" in flags:check(captured,"portrait captured")
    else:
        check(leaving,"interrupt")
        if "third" not in flags:check(h.body.position.distance_to(origin)>1.534,"walk on")
        elif exit_by=="roost":
            print("CLEARANCE ",clearance)
            check(cheeky and clearance>.113 and clearance<.588,"jump together")
            if "both" in flags:check(captured,"catch takeoff")
    if "route" in flags:
        if not h.moving_to:g.quest.seek("dock",false)
        for i in ceili(19.11/dt):
            step(dt)
            if g.mode=="chat":break
        check(q.index==q.PATH.size()-1 and h.body.position.z>28.7,"back to guiding")
        print("GUIDE ",q.index," ",q.stage," ",k.position," ",g.mode," ",h.body.position)

func picture():
    captured=true
    keys.press(KEY_P)
    check(lens.flight.active,"candid")
    step(.437)
    await shot("full")
    keys.press(KEY_F)
    step(.461)
    await shot("close")
    keys.press(KEY_R)
    step(.461)
    await shot("reverse")
    keys.press(KEY_C)
    check(g.mode=="field","resume")
