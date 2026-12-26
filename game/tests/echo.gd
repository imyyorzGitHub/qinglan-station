extends "res://tests/sight.gd"
## The repaired windbell is still a toy for a passing child.
var e
var w
var calls=0
var bad=0
var hz=30
var hit=.0
var proof=.0
var last=Vector3.INF
var speed=.0
var gap=INF
var peak=.0
var crown=INF
var contacts=0
var was=false
func check(ok,what):
    calls+=1
    if not ok:
        printerr("FAIL wind reply ",what," ",g.mode," ",e.age," ",h.body.position)
        bad+=1

func hop_picture(tag):
    if DisplayServer.get_name()=="headless" or (tag not in options and "all" not in options):return
    var keep=c.cam.transform
    var f=c.cam.fov
    var base=w.bell.global_position-Vector3.UP*1.43
    if "wide" not in options:
        c.cam.position=base+Vector3(-1.713,.097,1.722)
        c.cam.look_at(base)
        c.cam.fov=62.24
    else:g.ui.show()
    await git(tag)
    c.cam.transform=keep
    c.cam.fov=f

func watch(t,number):
    var born=-1.
    var high=false
    var shown=[]
    for i in ceili(hz*t):
        g.advance(1./hz)
        var start=e.age>=.0 and born<.0
        if start:born=float(i)/hz
        var now=float(i)/hz-born
        var tip=e.fingertip(h.body)
        var pin=e.point(w)
        var hat=h.body.to_global(h.body.bone("Hat")*Vector3(.0,.01,.0))
        var arm=h.body.to_global(h.body.bone("ArmL").origin)
        var offset=arm-pin
        var inter=hat-pin
        var d=tip.distance_to(pin)
        var rise=h.clearance
        if last.is_finite():
            var v=last.distance_to(tip)*hz
            if v>8. and "diff" in options:
                print("fast t %.3f air %.3f k %.3f speed %.3f "%[e.age,h.time_off,e.reach,v],last," -> ",tip)
            speed=maxf(speed,v)
        last=tip
        gap=minf(gap,d)
        peak=maxf(peak,rise)
        crown=minf(crown,hat.distance_to(w.bell.to_global(Vector3(.0,-.44,.0))))
        if e.tap and not was:
            contacts+=1
            hit=maxf(hit,d)
            proof=maxf(proof,e.result)
        was=e.tap
        if "report" in options and number==0 and (e.age>=.0 or not h.grounded):
            print("t %.3f air %.3f y %.3f k %.3f d %.4f shoulder "%[e.age,h.time_off,rise,e.reach,d],offset.snapped(Vector3.ONE*.001),"  hat ",inter.snapped(Vector3.ONE*.001),"  ",int(e.tap))
        if born<.0 or number!=0:continue
        var label=""
        if start:label="arrive"
        elif not e.tap and now>.067:label="lift"
        if not e.tap and e.jump:label="rise"
        if h.time_off>.061 and not e.tap:label="arm"
        if e.tap and not high:
            high=true
            label="hit"
        elif e.tap:
            label="wait"
            if h.grounded and now<.933:label="back"
            elif h.time_off>.349:label="drop"
            elif h.time_off>.238:label="peal"
            elif now<.93:label="apex"
        if label and label not in shown:
            shown.append(label)
            await hop_picture(label)

func close_up():
    for a in options:
        if a.begins_with("fps="):hz=int(a.substr(4))
    g.prefs.reduced="reduced" in options
    g.apply_prefs()
    g.play()
    g.film.skip()
    b.delivered=true
    b.phase=b.CLOSED
    b.tender=10
    b.mend()
    b.rang=true
    b.home=true
    b.letters=[4]
    b.dawn()
    g.sync()
    w=g.chime
    e=w.breeze
    var stage=e.stand(w)
    h.warp(stage+Vector3(.788,.0,.91) if "far" in options else stage,2.841)
    if "corner" in options:c.snap_angle(-.927,.096,3.221)
    if "player" in options:c.snap_angle(-.41,.2,4.26)
    step(.41)
    g.ui.hide()
    print("Stand ",stage,"  reach ",w.bell.global_position-stage," mode ",g.mode," actor ",h.body.position," current ",g.quest.current)
    for j in 3:
        if "leap" in options:
            e.tap=false
            h.jump()
        elif "action" in options and (j>0 or "far" not in options):
            check(g.quest.current=="bell","priority")
            if "pad" in options:
                g.hands.gamepad(JOY_BUTTON_A,true)
                g.hands.gamepad(JOY_BUTTON_A,false)
            else:g.hands.press(KEY_E)
        else:
            g.quest.interact("bell")
        await watch(2.743 if j==0 else 1.391,j)
        check(e.notes==j+1,"audible")
        if "one" in options:break
    step(.65)
    print("Answer ",e.answers,". Notes ",e.notes," contacts ",contacts," closest ",gap," impact ",hit," proof ",proof," hat ",crown," height ",peak," speed ",speed)
    check(not h.moving_to and h.grounded and g.mode=="field","available")
    check(e.answers==1 or "one" in options,"reply")
    check(hit<.013 and gap<.008 and proof<.013,"tip")
    check(crown>.327,"brim")
    check(speed<13.9,"pace")
    check(peak>.375 and peak<(.971 if "leap" in options else .511),"jump")
    check(b.day==2 and b.rang and b.home and b.phase==b.WAIT and not b.tender,"no cost")
    print("Echo ",calls," checks ",bad," failures")
    if bad>0:quit(1)
