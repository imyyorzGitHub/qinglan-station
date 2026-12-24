extends SceneTree
## Reproduce the arrival with the ordinary clothes, deck and camera.
const Game=preload("res://main.gd")
var g
var b
var f
var r
var x
var m
var a
var prefix="hug"
var flags=[]
var dt=1./30.
var age=.0
var errors=0
var calls=0
var lowest=10.
var closest=10.
func _initialize(): call_deferred("run")
func check(ok,key):
    calls+=1
    if not ok:
        errors+=1
        printerr("FAIL ",key," ",g.mode," ",f.animation," at ",age)
func step(t):
    var n=maxi(1,ceili(t/dt))
    for i in n:
        g.advance(t/n)
        if r.ready:
            var a=x.to_global(x.bone("Head")*Vector3(.0,.124,-.009))
            var c=m.to_global(m.bone("Head")*Vector3(.0,.103,-.012))
            closest=minf(closest,a.distance_to(c))
            if r.t>1.889 and r.t<5.28:
                for v in [x,m]:
                    for foot in ["FootR","FootL"]:
                        lowest=minf(lowest,v.to_global(v.bone(foot).origin).y-r.base.y)
        if "angles" in flags and r.ready and r.t>1.41 and r.t<5.25 and i%3==0:
            report()
func report():
    var a=x.to_global(x.bone("Head")*Vector3(.0,.124,-.009))
    var c=m.to_global(m.bone("Head")*Vector3(.0,.103,-.012))
    var b1=x.to_global(x.bone("Chest").origin)
    var d=m.to_global(m.bone("Chest").origin)
    var left=x.to_global(x.bone("FootL").origin)
    var right=m.to_global(m.bone("FootR").origin)
    print("DIST %.3f   heads %.4f   x %.4f   y %.4f  z %.4f  cloth %.4f   feet %.4f %.4f"%[r.t,a.distance_to(c),a.x-c.x,a.y-c.y,a.z-c.z,b1.distance_to(d),left.y-r.base.y,right.y-r.base.y])
func print_pose(label):
    print(label," positions ",x.position," ",m.position)
    for v in [x,m]:
        var desc=[]
        for pt in ["Pelvis","Chest","Head","Hat","ArmL","ArmR","HandL","HandR","FootL","FootR"]:
            var p=v.to_global(v.bone(pt).origin)
            var local=r.basis.inverse()*(p-r.base)
            desc.append(pt+":"+str(local.snapped(Vector3.ONE*.001)))
        print("    ",desc)
func shot(label,offset=null,focus=null,fov=35.):
    if DisplayServer.get_name()=="headless" or not (label in flags or "all" in flags): return
    var lens=g.lens.cam
    var old=lens.transform
    var zoom=lens.fov
    if offset!=null:
        g.ui.hide()
        if focus==null: focus=Vector3(.0,1.141,-.17)
        lens.position=r.base+r.basis*(focus+offset)
        lens.fov=fov
        lens.look_at(r.base+r.basis*focus)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+label+".png")
    lens.transform=old
    lens.fov=zoom
    g.ui.show()
func setup_day():
    g.play()
    f.skip()
    b.delivered=true
    b.cat_friend=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    for j in 3:
        b.shake(j)
        b.gather(2*j)
        b.gather(2*j+1)
    for k in [0,0,1,1]: b.add(k)
    b.pack()
    b.bake(3)
    b.set_out()
    while b.remaining_slots().size()>0:
        for j in b.remaining_slots():
            if b.tray[j]==b.order():
                b.sell(j)
                break
    check(b.mend(),"paid")
    b.rang=true
    g.sync()
    g.hero.warp(g.quest.goal_spot("ferry"),.06)
    g.lens.snap_angle(PI,.21,4.5)
    g.lens.pursuit(.0)
    g.banner_time=.0
    step(1.147)
func run():
    flags=OS.get_cmdline_user_args()
    for k in flags:
        if k.begins_with("prefix="): prefix=k.substr(7)
        elif k.begins_with("fps="): dt=1./float(k.substr(4))
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    await process_frame
    b=g.book
    f=g.film
    r=f.reunion
    x=g.hero.body
    m=g.crowd.people.lan.actor
    if "reduced" in flags: g.prefs.reduced=true
    if "touch" in flags: g.touch=true
    setup_day()
    check(g.mode=="field" and g.quest.current=="ferry","at the dock")
    await shot("dock")
    if "near" in flags: g.hero.warp(g.land.at(2.884,35.69),.75)
    if "other" in flags: g.hero.warp(g.land.at(4.646,36.735),-2.2)
    if "front" in flags: g.hero.warp(g.land.at(3.27,37.047),PI)
    if "left" in flags: g.hero.warp(g.land.at(.594,34.877),1.)
    step(.12)
    g.quest.interact("ferry")
    check(g.mode=="film" and f.animation=="reunion","see her")
    var order=[
        ["call",.566],["rush",.902],["run",1.17],["tiptoe",1.416],
        ["offer",1.611],["meet",1.821],["bow",1.927],["nest",2.13],
        ["hold",2.638],["squeeze",3.42],["smile",4.13],["girl",4.341],
        ["ease",4.63],["leave",4.945],["reply",5.423],["break",5.941]]
    age=.0
    for k in order:
        step(k[1]-age)
        age=k[1]
        await shot(k[0])
        if k[0]=="hold":
            if "pose" in flags: print_pose("full")
            await shot("over",Vector3(.0,2.291,.141))
            await shot("out",Vector3(-1.858,.0,.31))
            await shot("coat",Vector3(.47,.03,-1.747))
            await shot("arms",Vector3(-.67,.12,1.816))
            await shot("shadow",Vector3(3.74,.16,.351),Vector3(.0,.887,-.138))
        if k[0]=="squeeze" and "rig" in flags:
            for i in 12:
                var a=TAU*i/12.
                await shot("view"+str(i),Vector3(sin(a)*1.625,.116,cos(a)*1.625),Vector3(.0,1.262,-.087))
            await shot("stance",Vector3(.387,.288,2.346),Vector3(.0,.487,-.121))
            await shot("heel",Vector3(-1.969,-.026,.312),Vector3(.0,.444,-.121))
            await shot("frontleg",Vector3(-.44,.128,-1.898),Vector3(.0,.512,-.121))
        if "skip" in flags and age>1.87:
            f.skip()
            break
    if not "skip" in flags: step(.617)
    print("Reunion ",snappedf(r.span,.001)," m.  Head ",snappedf(r.head_gap,.001),"  Hands ",snappedf(r.palm_gap,.001))
    print("Minimum head spacing ",snappedf(closest,.0001)," m, ankle height ",snappedf(lowest,.0001)," m")
    if not "skip" in flags:
        check(r.palm_gap<.021,"both pairs of hands reach the fabric")
        check(closest>.351,"clearance")
        check(lowest>.081,"both pairs of shoes on deck")
    check(g.mode=="chat" and f.id=="return","talk")
    await shot("first")
    check(not r.ready and not g.crowd.people.lan.strolling,"restored")
    f.skip()
    step(1.307)
    await shot("apart")
    check(b.home and g.mode=="film" and f.animation=="end","home")
    f.skip()
    check(g.modal=="finish","ending")
    # Flush queued AudioStreamPlayback before disconnecting the players.
    await process_frame
    await create_timer(.137).timeout
    g.sound.stop_all()
    await create_timer(.212).timeout
    g.queue_free()
    await process_frame
    await process_frame
    print("Reunion ",calls," checks ",errors," failures")
    quit(int(errors>0))
