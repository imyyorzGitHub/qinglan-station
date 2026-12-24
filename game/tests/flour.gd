extends SceneTree
## At the counter in the watermill the sack passes through both hands.
const Game=preload("res://main.gd")
var opt=[]
var g
var b
var h
var q
var fail=0
var checks=0
var prefix="miller"
var dt=1./33.
var t=.0
func _initialize(): call_deferred("run")
func check(ok,caption):
    checks+=1
    if not ok:
        fail+=1
        printerr("FAIL ",caption," ",h.body.position," at ",t,"s")
    return ok
func step(seconds):
    var n=maxi(1,ceili(seconds/dt))
    for j in n:
        var pace=seconds/n
        g.advance(pace)
        t+=pace
func snap(name,angle=null,offset=Vector3(.0,1.18,-.136),fov=36.):
    if DisplayServer.get_name()=="headless" or not ("all" in opt or name in opt): return
    var cam=g.lens.cam
    var view=cam.transform
    var old=cam.fov
    if angle!=null:
        g.ui.hide()
        var target=h.body.position+offset
        cam.position=angle+target
        cam.look_at(target)
        cam.fov=fov
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+name+".png")
    cam.transform=view
    cam.fov=old
    g.ui.show()
func run():
    opt=OS.get_cmdline_user_args()
    for s in opt:
        if s.begins_with("fps="): dt=1./float(s.substr(4))
        if s.begins_with("prefix="): prefix=s.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    b=g.book
    h=g.hero
    q=g.quest
    g.play()
    g.film.skip()
    step(4.)
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    g.sync()
    var sill=g.town.sacks[1]
    var p=g.town.landmarks.mill
    h.warp(p,PI)
    g.lens.pursuit(.0,.74)
    step(1.04)
    if "debug" in opt:
        print("window: ",sill.global_transform," landmark ",p," rel ",h.body.to_local(sill.global_position))
        for off in [.51,.45,.401,.38,.349,.29]:
            var a=sill.global_position+Vector3.BACK*off
            a.y=g.land.floor_y(a.x,a.z)
            var route=g.nav.route(p,a)
            print("  ",a," yes ",g.nav.navigable(a)," end ",route[-1]," offset ",sill.global_position-a)
        print("shoulders: ",h.body.bone("ArmL")," elbows ",h.body.bone("ForeL").origin," hand ",h.body.bone("HandL").origin)
    await snap("start")
    await snap("before",Vector3(-2.42,.109,.686))
    await snap("wide",Vector3(-2.62,.84,2.473))
    await snap("arm",Vector3(2.186,-.33,.384))
    await test()
    print("Flour ",checks," checks ",fail," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(fail>0))
func test():
    var x=g.town.mill_lift
    var mark=g.town.landmarks.mill
    var pair=[g.town.sacks[0],g.town.sacks[2]]
    var counters=0
    var routes=[Vector3.ZERO,Vector3(1.392,.0,.762),Vector3(-1.86,.0,.612),Vector3(.38,.0,1.151),
        Vector3(-.689,.0,.169),Vector3(.42,.0,-.024),Vector3(-4.,.0,6.51),Vector3(4.531,.0,2.9)]
    for j in routes.size():
        b.milled=false
        b.carried_home=0
        if "carry" in opt:b.delivered=false
        h.cancel()
        g.sync()
        var pos=mark+routes[j]
        if j==7: pos=g.town.landmarks.source
        h.warp(g.land.at(pos.x,pos.z),j*1.727)
        step(.729)
        if j>5: q.seek("mill",true)
        else: q.interact("mill")
        var end=t+33.
        while t<end and h.moving_to:step(dt)
        if not check(x.active,"approach "+str(j)):continue
        if j==0:
            await snap("ready",Vector3(-2.139,.346,.763))
            step(.192)
            await snap("raise",Vector3(-1.63,.046,.171))
            await snap("turn")
            step(.178)
            await snap("hands",Vector3(-1.218,.237,-.061),Vector3(.0,1.132,-.221))
            await snap("hold",Vector3(-1.243,.37,.57),Vector3(.0,1.132,-.221))
            await snap("back",Vector3(1.782,-.118,.89))
            step(.11)
            await snap("lift",Vector3(-1.741,.073,.192))
            step(.099)
            await snap("high",Vector3(-2.314,-.146,-.298))
            step(.21)
            await snap("throw",Vector3(-2.641,.19,.54))
            step(.486)
            await snap("done",Vector3(2.069,.149,1.28))
        elif j==7:
            step(.324)
            await snap("walking")
            step(.192)
            await snap("picking")
            step(.222)
            await snap("flying")
            step(.665)
        else: step(1.403)
        counters+=1
        if "debug" in opt:
            print("  arrival ",j," ",h.body.position,"  ",x.faces," contacts, mm ",x.gap*1000.," ",x.handoff)
        check(b.milled and not x.active and x.handoff==counters,"received")
        check(not x.sack.visible and pair[0].visible and pair[1].visible,"just one sack")
        check(not x.handover.visible and g.pack.goods[6].visible and g.pack.busy.is_empty(),"in the basket")
        check(x.gap<.007 and x.faces>0,"contact")
        check(g.pack.actual==64 and b.carried_home==64,"booked")
        var ledger=Game.Book.new()
        check(ledger.restore(b.save_data()),"restore")
        check(h.body.desired_load==("carry" in opt),"carry after")
    check(counters==routes.size(),"all visits")
