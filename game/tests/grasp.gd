extends SceneTree
## Contact check for the parcel and cookie sheet. Probe the pad of each
## palm in the moving board's local frame, including during an exchange.
const Game=preload("res://main.gd")
var flags=[]
var g
var h
var m
var t
var f
var prefix="grip"
var maximum=.0
var average=.0
var counts=0
var errors=0
func _initialize(): call_deferred("run")
func check(what,when,ok):
    if not ok:
        print("FAIL ",what," ",when)
        errors+=1
func shot(label,actor,dir,distance,at=Vector3(.0,1.087,.254)):
    if DisplayServer.get_name()=="headless" or not ("all" in flags or label in flags): return
    var focus=actor.to_global(at)
    if dir.length()>.0:
        var where=focus+actor.basis*dir.normalized()*distance
        g.lens.staging(where,focus,36.,.0)
        g.lens.tick(.05)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+label+".png")
func log_once(label,p,obj):
    var l=p.bone("HandL")
    var r=p.bone("HandR")
    print(label,"   tray ",p.item_spot.position," ",p.item_spot.rotation,"   LH ",l.origin,"   RH ",r.origin," L direction ",l.basis,"  ",obj.name)
    print("     grips ",obj.to_local(p.to_global(l*Vector3(-.022,-.046,.009)))," ",obj.to_local(p.to_global(r*Vector3(.022,-.046,.009))))
func sample(p,obj,bottom):
    for i in [-1,1]:
        var socket=p.bone("HandL" if i>0 else "HandR")
        var middle=socket*Vector3((-.02755 if bottom>-.01 else -.022)*i,-.046,.009)
        var pos=obj.to_local(p.to_global(middle))
        var gap=absf(pos.y-bottom)*obj.global_basis.get_scale().y
        var radius=Vector2(.138,.092) if bottom<-.02 else Vector2(.467,.246)
        var miss=Vector2(maxf(.0,absf(pos.x)-radius.x),maxf(.0,absf(pos.z)-radius.y))
        gap=maxf(gap,miss.length()*obj.global_basis.get_scale().y)
        average+=gap
        maximum=maxf(maximum,gap)
        counts+=1
func report(label,limit=.02):
    if counts==0:
        check("measurements",label,false)
        return
    print("  ",label,"  %d samples: mean gap %.2f mm, maximum %.2f mm"%[counts,1000.*average/counts,maximum*1000.])
    if not "peek" in flags: check("contact",label,maximum<=limit)
    counts=0
    maximum=.0
    average=.0
func pass_item(label,a,b):
    var item=a.carry
    for i in 76:
        g.advance(1./60.)
        sample(a if i<35 else b,item,-.028)
        if i in [22,34,48]:
            if "verbose" in flags:
                log_once(label+" A",a,item)
                log_once(label+" B",b,item)
            var center=a.to_local(item.global_position)
            await shot(label+str(i),a,Vector3(1.,.02,.013),1.37,center)
            await shot(label+"low"+str(i),a,Vector3(-1.,-.31,-.05),1.068,center)
    report(label,.037)
func run():
    flags=OS.get_cmdline_user_args()
    for arg in flags:
        if arg.begins_with("prefix="): prefix=arg.substr(7)
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hero.body
    f=g.film
    m=g.crowd.where("lin")
    t=g.crowd.where("tao")
    for i in 42: g.advance(1./30.)
    await shot("opening",h,Vector3.ZERO,.0)
    g.ui.hide()
    await shot("mid",h,Vector3(.41,.099,1.),1.95)
    await shot("under",h,Vector3(-.181,-.41,1.),.986,h.item_spot.position)
    await shot("parcel",h,Vector3(.139,.59,1.),.89,h.item_spot.position+Vector3.UP*.046)
    for speed in [.0,1.37,3.19,4.46,5.72]:
        for i in 121:
            h.tick(1./60.,speed,.0,false,.22*sin(i*.124))
            sample(h,h.carry,-.028)
            if i==45 and "verbose" in flags: log_once("run %.1f"%speed,h,h.carry)
            if i==41 and speed>5.:
                await shot("jog",h,Vector3(.891,-.089,.361),1.315,h.item_spot.position+Vector3.UP*.086)
        report(str(speed),.013)
    g.play()
    while g.mode=="chat" and f.number<4:
        for i in 49: g.advance(.029)
        f.advance(true)
    await pass_item("gift",m,h)
    if g.mode=="chat": f.skip()
    for i in 59: g.advance(.018)
    f.start_chat("dock",Game.Tale.dock(g.book),"tao")
    await pass_item("dock",h,t)
    f.skip()
    for i in 60: g.advance(.019)
    g.book.tray=[1,0,1,0]
    g.book.phase=g.book.BAKED
    g.galley.give_tray()
    for i in 175:
        h.tick(.019,4.03 if i>71 else .0)
        if i>=37: sample(h,h.carry,-.0035)
        if i==57:
            if "verbose" in flags: log_once("pan",h,h.carry)
            await shot("oven",h,Vector3(-.117,.267,1.),1.954,h.item_spot.position+Vector3.UP*.072)
            await shot("basin",h,Vector3(.261,-.343,1.),1.35,h.item_spot.position)
    report("pan",.016)
    print("Hands ",errors," failed")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.36).timeout
    quit(0 if not errors else 1)
