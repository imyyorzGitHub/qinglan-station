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
    if "gift" in flags:
        b.bouquet=[1,[[0,0,144,1],[1,-65,92,2],[2,68,95,5],[3,16,55,8]]]
        if "daisy" in flags:b.bouquet=[0,[[0,0,111,14]]]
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
    if "gift" in flags:await flower()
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
func flower():
    var kiss=f.keepsake
    var book=kiss.book
    if not checkit(kiss.ready and f.animation=="pocket","gift"):return
    check(not b.home and not g.blooms.delivered,"still at the dock")
    if "skip" in flags:f.skip()
    else:
        var times=[["take",.417],["hand",.84],["show",1.189],["lift",1.521],["press",1.949],["pin",2.286],["release",2.603],
            ["gift",3.114],["step",3.341],["admire",3.872],["undo",4.384],["reach",4.951],["takeout",5.201],["diary",5.619],["cover",6.314]]
        if "hurry" in flags:
            g.hands.press(KEY_E)
            step(.327)
        else:
            for item in times:
                var next=item[1]-f.timer
                if next>.0:step(next)
                if "probe" in flags:print("HANDS ",item[0]," pin ",kiss.gap,"  pose ",kiss.palms,"  book ",kiss.cover_gap)
                await shot(item[0])
                if item[0] in ["show","pin","release","admire"]:
                    var aim=kiss.at(.0,1.349,-.362)
                    if "brims" in flags:
                        await shot("hats"+item[0],r.basis.inverse()*kiss.rot*Vector3(-1.481,.076,-.18),r.basis.inverse()*(aim-r.base),30.)
                        await shot("bird"+item[0],r.basis.inverse()*kiss.rot*Vector3(.0,1.364,.01),r.basis.inverse()*(aim-r.base),34.)
        if not checkit(kiss.reading and book.root.visible,"read"):return
        var viewport=g.ui.get_viewport().get_visible_rect().size
        if "touch" in flags:
            var p=viewport*Vector2(.669,.528)
            g.hands.down(42,p,false,true)
            step(.213)
            for n in 8:
                var change=-viewport*Vector2(.042,.0)
                p+=change
                g.hands.drag(42,p,change)
                step(.112)
                if n==3:await shot("turn")
            g.hands.up(42,p)
            step(.634)
        else:
            g.hands.press(KEY_SPACE)
            step(.337)
            await shot("turn")
            step(.661)
        print("PIN ",kiss.gap," held ",kiss.palms," head ",kiss.head," book ",kiss.cover_gap," open ",book.opened)
        check(book.opened>.973 and kiss.reading,"opens")
        check(kiss.head>.375,"hat clearance")
        check(kiss.gap<.002,"pin in her hand")
        check(kiss.cover_gap<.002,"fore edge within reach")
        await shot("page")
        if "idle" in flags:
            for j in 6:
                step(.642)
                await shot("pause"+str(j))
        if "twice" in flags:
            var p=viewport*Vector2(.44,.437)
            for j in 2:
                g.hands.down(77,p,false,true)
                g.hands.up(77,p)
                step(.946)
                check(absf(book.opened-j)<.001,"reopen")
        g.hands.press(KEY_E)
        step(.821)
        await shot("read")
        step(1.431)
    if not checkit(g.mode=="chat" and f.id=="return" and g.blooms.delivered,"kept"):return
    step(.631)
    await shot("kiss")
    f.next()
    step(1.21)
    await shot("lapel")
    f.skip()
    check(b.home and g.blooms.studs[0].root.visible and not book.root.visible and not kiss.ready,"wearing")
func checkit(value,title):
    check(value,title)
    return value
