extends "res://tests/lane.gd"
## Leave, click, play with the outstretched hand, or let the voices
## carry the scene. Volume and frame pacing do not decide the outcome.
var m
var v
var rate=30.
var calls=0
var worst=.0
var tip=.0
var wear=.0
var pictures={}
var picked=false
var distance1=1.16
var borne=.0
var rates={}
var past={}
var last_frame=-3.
var lowest_hat=INF
var road=Vector2(1.33,5.48)

func stage():
    var p=c.people.pu
    p.actor.position=g.land.at(road.x,road.y)
    p.path.clear()
    p.speed=.0
    p.wait=6.
    var near1=road+Vector2.from_angle(borne)*distance1
    var at=g.land.at(near1.x,near1.y)
    var facing=p.actor.position-at
    g.hero.warp(at,atan2(facing.x,facing.z))
    p.actor.rotation.y=atan2(-facing.x,-facing.z)
    step(.83)

func capture(id):
    if pictures.has(id):return
    await snap(id)
    pictures[id]=true

func spare():
    g.quest.interact("say_pu")
    if not check(m.active and f.number==0,"private conversation"):return
    step(1.056)
    f.advance(true)
    step(.747)
    f.advance(true)
    step(.771)
    check(m.asking(f) and not m.stamped,"no forced tap")
    h.press(KEY_ESCAPE)
    check(g.mode=="field" and not m.active and m.MARK not in b.tutorial,"no stamp for a skip")
    step(.62)
    g.quest.interact("say_pu")
    check(not m.active and f.partner=="pu","other conversation takes precedence")
    f.skip()
    step(.841)

func measure_motion():
    var continuous=f.timer-last_frame<1.01/rate and f.timer>last_frame
    for k in 2:
        var actor=man if not k else v
        var sleeve=m.hands[k]
        for bone in ["Fore","Hand","MiddleTip"]:
            var joint=actor.bone(bone+sleeve)
            var id=bone+str(k)
            if continuous and past.has(id):
                var linear=joint.origin.distance_to(past[id].origin)*rate
                var rotation=joint.basis.get_rotation_quaternion().angle_to(past[id].basis.get_rotation_quaternion())*rate
                keep(id+" vel",linear)
                keep(id+" rot",rotation)
            past[id]=joint
        var hat=actor.bone("Hat")
        var mid=actor.bone("MiddleTip"+sleeve)
        var tip1=mid*Vector3(.0,-.023,.0)
        lowest_hat=minf(lowest_hat,hat.origin.distance_to(tip1))
    last_frame=f.timer
func keep(id,x):
    if not rates.has(id) or x>rates[id].x:rates[id]=Vector2(x,f.timer)

func tick1():
    g.advance(1./rate)
    if not m.active or f.number!=2:return
    if "motion" in flags:measure_motion()
    if not m.peak_held:return
    if m.raw>=0. and m.raw<=m.CONTACT:
        calls+=1
        worst=maxf(worst,m.miss)
        for k in 2:
            var actor=man if k==0 else v
            var sleeve=m.hands[k]
            var fore=actor.bone("Fore"+sleeve)
            var wrist=actor.bone("Hand"+sleeve)
            var stretch=(wrist.origin-fore.origin).angle_to(-wrist.basis.y)
            wear=maxf(wear,stretch)
            check(stretch<1.652,"wrist angle "+str(stretch))
            var facing=-wrist.basis.x*m.lobe(k)
            tip=maxf(tip,(actor.basis*facing).angle_to(m.palm_normal(k)))
        check(m.stamped and m.MARK in b.tutorial,"mark at contact")

func offer():
    g.quest.interact("say_pu")
    if not check(m.active and g.mode=="chat","hello at "+str(v.position)+" "+str(m.available(g))):return
    if "auto" in flags:g.prefs.autoplay=true
    for j in ceili(24.*rate):
        if g.mode!="chat":break
        tick1()
        if g.mode!="chat":break
        if f.number<2 and f.timer>1.567 and not g.prefs.autoplay:
            f.advance()
        if f.number==2:
            if f.timer>.393:await capture("reach")
            if f.timer>.934:
                await capture("waiting")
                if not picked and not m.committed and not g.prefs.autoplay:
                    if "drag" in flags:
                        var a1=pos(m.hand[0])
                        var b1=pos(m.hand[1])
                        h.down(22,a1,false,true)
                        var drag=a1.lerp(b1,.344)
                        h.drag(22,drag,drag-a1)
                        step(.213)
                        check(m.finger==22 and m.scrub>.125 and not m.stamped,"halfway")
                        h.up(22,drag,true)
                        step(.573)
                        check(m.finger==-1 and m.scrub<.025 and f.number==2 and not m.stamped,"cancel gesture")
                        await process_frame
                        h.down(23,a1,false,true)
                        h.drag(23,b1,b1-a1)
                        step(.376)
                        await capture("held")
                        check(m.finger==23 and m.scrub>.528,"hold")
                        h.up(23,b1)
                    elif "pad" in flags:
                        h.joy=0
                        h.pad=true
                        h.controller.trial=true
                        h.gamepad(JOY_BUTTON_A,true)
                        h.gamepad(JOY_BUTTON_A,false)
                    elif "touch" in flags:tap(pos(m.hand[1]))
                    else:h.press(KEY_E)
                    picked=true
                    check(m.committed,"clap")
            if m.committed:
                if m.raw>-.193:await capture("pull")
                if m.raw>=.0:
                    await capture("touch")
                    if "cut" in flags:
                        h.press(KEY_ESCAPE)
                        break
                if m.over>.133:await capture("bounce")
                if m.over>.368:await capture("smile")
                if m.over>.573:await capture("nose")
                if m.over>.681:await capture("cheek")
                if m.over>.811:await capture("rub")
                if m.over>1.141:await capture("lower")
        elif f.number>2 and f.timer>1.02:
            await capture("cheers" if f.number==3 else "again")
            if not g.prefs.autoplay:f.advance()
    check(not m.active and g.mode=="field","returned to the lane")
    check(calls>0 and worst<.002 and tip<.01,"palms meet in space")
    check(not f.palms.ash and not is_instance_valid(m.smoke),"flour cloud gone")
    check(b.tutorial.count(m.MARK)==1 and not m.available(g),"one postmark")
    if "pad" in flags:check(h.controller.trace.size()==1 and h.controller.trace[0][1]=="tap","physical click")
func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    for word in flags:
        if word.begins_with("prefix="):prefix=word.substr(7)
        if word.begins_with("fps="):rate=float(word.substr(4))
        if word.begins_with("dist="):distance1=float(word.substr(5))
        if word.begins_with("turn="):borne=float(word.substr(5))
    if "slope" in flags:road=Vector2(3.27,16.581)
    await enter({})
    a.leave()
    f=g.film
    c=g.crowd
    man=g.hero.body
    m=f.palms
    v=c.where("pu")
    if "day" in flags:
        b.repaired=false
        b.home=false
        b.rang=false
        b.tender=10
        b.letters=[]
        c.where("lan").hide()
    if not "clean" in flags:b.flour_dab=1
    step(1.13)
    var cash=b.tender
    var sold=b.sold.duplicate()
    stage()
    if "skip" in flags:
        spare()
        stage()
    await offer()
    check(b.tender==cash and b.sold==sold,"no till activity")
    step(.717)
    check((m.DUST in b.tutorial)==(b.flour_dab>0),"handmade only")
    if v.portrait:check((v.portrait.get_shader_parameter("flour_dab")>.75)==(b.flour_dab>0),"mark on face")
    var copy=Game.Book.new()
    var raw=JSON.parse_string(JSON.stringify(b.save_data()))
    check(copy.restore(raw) and m.MARK in copy.tutorial,"restored")
    if b.home:
        check(b.dawn(),"dawn")
        g.sync()
        step(.623)
        if v.portrait:check(v.portrait.get_shader_parameter("flour_dab")==.0,"washed")
    if "motion" in flags:
        print(rates," hat ",lowest_hat)
        check(not rates.is_empty() and lowest_hat>.152,"brim clearance")
        for key in rates:
            check(rates[key].x<(4.6 if key.ends_with("vel") else 24.),"finite speeds "+key)
    print("Palm • ",count," checks, ",errors," failed • ",calls," frames, gap ",worst," tilt ",tip," wrist ",wear)
    quit(1 if errors else 0)
