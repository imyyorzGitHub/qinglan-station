extends SceneTree
## All socket arrangements, both senses of rotation, partial fills, spill
## points and travel times. A solved field must not light the mill early.
const Game=preload("res://main.gd")
var g
var q
var r
var m
var b
var args=[]
var prefix="spring"
var dt=1./30.
var checks=0
var failed=0
var wrists=preload("res://tests/wrist.gd").new()
var paths=0
var leaks=0
var err=.0
var radius=.0
var landfall=.0
var active=.0
var slides=0
func _initialize():call_deferred("run")
func check(ok,s):
    checks+=1
    if ok:return
    failed+=1
    if failed<10:printerr("FAIL ",s," ",g.mode," ",r.turns," ",r.connected," ",m.outflow," open ",m.open," ",m.head)
func step(t):
    if t<=.0:return
    var n=ceili(t/dt)
    for i in n:
        g.advance(t/n)
        if g.mode=="sluice":wrists.watch(g.hero.body,q.dial.offset,q.dial.contact)
func snap(name,delta=null,look=null,fov=35.):
    if DisplayServer.get_name()=="headless" or not (name in args or "all" in args):return
    var cam=g.lens.cam
    var old=cam.transform
    var angle=cam.fov
    if delta!=null:
        cam.fov=fov
        cam.position=r.ROOT+look+delta
        cam.look_at(r.ROOT+look)
        g.ui.hide()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+name+".png")
    cam.transform=old
    cam.fov=angle
    g.ui.show()
func tour():
    var combos=0
    for a in 4:
        for h in 4:
            for j in 4:
                combos+=1
                r.restore([a,h,j])
                var count=0 if a!=0 else 1 if h!=2 else 2 if j%2!=0 else 3
                check(r.connected==count and m.open==count and m.reached==r.locked,"path")
                var flowing=1 if a in [0,3] else 0
                if a==0 and h in [2,3]: flowing=2
                if count==3: flowing=3
                check(m.outflow.size()==flowing and m.falling.visible==(flowing<3),"spill")
                for i in 3:check(m.gutters[i].visible==(i<flowing),"surface")
                if flowing<3:leaks+=1
                var prev=m.path(r,.0)
                for t in range(1,401):
                    var at=m.path(r,m.distance_down*t/400.)
                    radius=maxf(radius,at.distance_to(prev))
                    prev=at
                    paths+=1
                var end=Vector3(1.48,m.DEPTH,2.22) if r.locked else m.leak_at
                err=maxf(err,end.distance_to(prev))
    check(combos==64 and leaks==62,"all 64")
    check(err<.001,"sill")
    check(radius<.016,"continuity")
func project(i):
    var p=r.blocks[i].global_position+Vector3.UP*.263
    return g.lens.cam.unproject_position(p)
func twist(i,a,ending="",straight=false):
    var c=project(i)
    var x=c.distance_to(g.lens.cam.unproject_position(r.blocks[i].global_position+Vector3(.53,.263,.0)))
    var press=Vector2.RIGHT*x
    var last=c if straight else c+press
    var code=12 if g.touch else 100
    g.hands.down(code,last,false,g.touch)
    check(q.dial.id==code and q.dial.gate==i,"selected "+str(i)+" vs "+str(q.dial.gate))
    for j in 7:
        var v=a*float(j+1)/7.
        var p=c+press.rotated(v) if not straight else c+Vector2(v*x*.817,.0)
        g.hands.drag(code,p,p-last)
        step(dt)
        last=p
    if absf(a)>.51:
        check(r.hand_active and r.blocks[i].position.y>.03 and r.turns==b.gates,"physical drag")
    match ending:
        "leave":
            g.back()
            check(g.mode=="field","leave")
            step(.48)
            q.sluice()
            step(.67)
        "lost":
            g.hands.clear()
            g.hands.up(code,last)
        "extra":
            g.hands.down(14,project(2),false,true)
            g.hands.drag(14,project(2)+Vector2(67.,.0),Vector2(67.,.0))
            g.hands.up(14,project(2))
            check(q.dial.id==code and r.hand_index==i,"extra")
            g.hands.up(code,last,true)
        _:
            g.hands.up(code,last,ending=="cancel")
    check(q.dial.id==-1 and not r.hand_active,"released")
    slides+=1
func mistakes():
    for trial in ["cancel","leave","lost","extra"]:
        twist(0,-1.34,trial)
        step(.466)
        check(r.turns==[3,0,1] and b.gates==r.turns and r.rotating==-1 and m.outflow==[3],"kept on "+trial)
    twist(1,.241)
    step(.627)
    check(b.gates==[3,0,1] and b.gates==r.turns,"short")
    twist(1,-1.304)
    step(.526)
    check(b.gates==[3,3,1] and b.gates==r.turns,"reverse")
    twist(1,1.431,"",true)
    step(.416)
    check(b.gates==[3,0,1] and b.gates==r.turns,"forward")
    twist(2,2.798)
    step(.42)
    check(b.gates==[3,0,3] and b.gates==r.turns,"half")
    twist(2,-2.75)
    step(.47)
    check(b.gates==[3,0,1] and b.gates==r.turns,"half again")
func run():
    args=OS.get_cmdline_user_args()
    for s in args:
        if s.begins_with("prefix="):prefix=s.substr(7)
        if s.begins_with("fps="):dt=1./float(s.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    q=g.quest
    r=g.town.race
    b=g.book
    m=r.channel
    g.play()
    g.film.skip()
    b.delivered=not "loaf" in args
    if "apron" in args:b.clothes=1
    if "sailor" in args:b.clothes=2
    g.sync()
    g.touch="touch" in args
    g.hands.pad="pad" in args
    g.prefs.large="large" in args
    g.prefs.reduced="reduced" in args
    step(.113)
    g.hero.warp(g.town.landmarks.source+Vector3(.68,.0,.0) if "approach" in args else g.town.landmarks.source)
    q.sluice()
    for i in ceili(3./dt):
        if g.mode=="sluice": break
        step(dt)
    check(g.mode=="sluice","approach")
    if g.mode!="sluice":
        print("Approach ",g.hero.body.position," -> ",g.hero.auto_target," path ",g.hero.route," auto ",q.auto_tag," ground ",g.hero.grounded," err ",g.toast," inside ",g.nav.inside(-15.36,-17.307,.306))
    step(.767)
    tour()
    r.restore([3,0,1])
    step(.764)
    if "drag" in args:mistakes()
    await snap("before")
    var hub=q.dial.rest-r.ROOT
    await snap("hands",Vector3(.814,.477,-.812),hub,31.)
    await snap("port",Vector3(.052,.327,1.91),hub+Vector3(.049,.033,.0),39.)
    await snap("bench",Vector3(-2.016,1.933,3.49),Vector3(.09,.241,.1),34.)
    await snap("stream",Vector3(-.951,.862,1.241),Vector3(.0,.28,.11),41.)
    await snap("splash",Vector3(-1.711,.956,.421),Vector3(-.721,.18,.111),42.)
    var index=0
    for i in [0,1,1,2]:
        if "drag" in args:twist(i,1.281 if index!=3 else -1.184)
        elif "pad" in args:
            for j in 4:
                if q.shelf==i:break
                g.hands.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
                g.hands.gamepad(JOY_BUTTON_DPAD_RIGHT,false)
            g.hands.gamepad(JOY_BUTTON_A,true)
            g.hands.gamepad(JOY_BUTTON_A,false)
        elif "tap" in args:
            g.hands.down(9,project(i),false,true)
            g.hands.up(9,project(i))
        else:q.rotate_gate(i)
        step(.155)
        await snap("turn"+str(index))
        if index==0:
            await snap("pull",Vector3(-.423,.43,1.333),hub+Vector3(.117,.081,.0),39.)
            await snap("wheel",Vector3(.804,.113,.949),hub+Vector3(.189,.193,.0),42.)
        step(.206)
        await snap("rise"+str(index))
        check(r.rotating==-1,"reset")
        if i!=2:
            step(.446)
            await snap("flow"+str(index))
            if index==0:await snap("blocked",Vector3(.851,1.77,1.42),Vector3(.677,.231,.0),39.)
            check(g.mode=="sluice" and not b.water and r.water==.0,"still")
        index+=1
    check(g.mode=="film" and b.water and r.locked,"unlocked")
    for i in [.291,.592,1.03,1.54,1.87,2.36,2.96,3.536,3.741,4.27,5.17]:
        step(i-g.film.timer)
        if i<1.3:check(r.drive==.0,"dry wheel")
        if i>2.56:check(r.drive==1.,"spinning")
        if i<2.4:check(r.water==.0,"dry pond")
        if i>3.73:check(r.water==1.,"filled")
        await snap("movie"+str(roundi(i*10)))
        if i>2.7 and i<3.:
            await snap("path",Vector3(-2.21,4.913,2.94),Vector3(.76,.173,.366),38.)
            var w=g.town.wheel.global_position-r.ROOT
            await snap("mill",Vector3(6.339,2.476,3.967),w+Vector3(.0,-.31,.13),38.)
            await snap("spray",Vector3(2.323,1.366,2.825),w+Vector3(.0,-1.621,.493),33.)
            await snap("tip",Vector3(3.546,.75,-2.487),w+Vector3(.0,-1.18,-.383),37.)
            var wheel=g.town.wheel
            var base=wheel.to_global(Vector3(.0,-2.,.0))
            step(.017)
            check(wheel.to_global(Vector3(.0,-2.,.0)).z>base.z,"wheel follows flow")
    step(1.27)
    check(g.mode=="field" and b.water and r.stream.visible and r.pond.visible and r.drive==1.,"back")
    wrists.summary()
    check(wrists.count>=6 and wrists.bend<53.,"comfortable turn")
    check(q.dial.grip_error<.0055 and q.dial.longest<.413,"spindle")
    check(q.dial.angles>.49 and q.dial.turned>=4,"tilt")
    if "loaf" in args:check(g.hero.body.desired_load and g.hero.body.vessel=="Saltbread","kept bun")
    print("HELM ",q.dial.grip_error*1000.," mm  reach ",q.dial.longest,"  tilt ",q.dial.angles,"  turns ",q.dial.turned)
    print("TORRENT ",checks," checks ",failed," issues, ",paths," samples, max step ",radius,", lip ",err," across ",leaks," leaks. ",slides," drags.")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(failed>0))
