extends SceneTree
## Physical jump, touch a specific apricot, leave halfway, and verify
## that just one other fruit starts to fall when it leaves the twig.
const Game=preload("res://main.gd")
var g
var o
var b
var h
var q
var grab
var tag="pick"
var dt=1./30.
var worst=.0
var tries=0
var bad=0
var checks=0
var hits=0
var kind="tap"
func _initialize(): call_deferred("run")
func check(ok,s):
    if not ok:
        bad+=1
        printerr("FAIL ",s," at ",h.body.position," auto ",q.auto_tag," off ",h.time_off)
    checks+=1
    return ok
func step(t):
    for n in ceili(t/dt): g.advance(dt)
func snap(key,i,theta=.0,d=3.23):
    if DisplayServer.get_name()=="headless" or ("all" not in o and not key in o): return
    var lens=g.lens
    if not "field" in o:
        var target=h.body.position+Vector3.UP*1.213
        if grab.caught>=0: target=target.lerp(grab.piece.global_position,.331)
        var d1=Vector3(sin(theta),.071,cos(theta))*d
        lens.cam.position=target+h.body.basis*d1
        lens.cam.look_at(target)
        lens.cam.fov=39.
        g.ui.visible=false
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+tag+"-"+key+".png")
func place(i,d):
    b.shaken=0
    b.picked=[false,false,false]
    b.fruit_bits=0
    b.milled=false
    grab.cancel()
    grab.closest=INF
    grab.contact=.0
    g.fruit.refresh()
    q.harvester.active=false
    q.cool=.0
    q.auto_tag=""
    var target=g.fruit.starts[i]
    var out=target-g.town.green.trees[i>>1].position
    out.y=.0
    out=out.normalized()
    var p=target+out*d
    p=g.land.at(p.x,p.z)
    if not g.nav.navigable(p):
        p=g.nav.snap(p)
    var diff=target-p
    var yaw=atan2(diff.x,diff.z)
    h.warp(p,yaw)
    h.halt=.0
    g.lens.snap_angle(yaw+PI,.026,4.037)
    g.lens.pursuit(.0)
    step(.21)
func jump(i,far):
    var cap=kind+str(i)
    place(i,3.27 if far else .45)
    var start=g.fruit.starts[i]
    if far:
        var c=g.lens.cam
        var pos=c.unproject_position(start)
        check(grab.screen_fruit(g,pos)==i,"click order "+cap)
        q.touch_world(pos)
        check(q.auto_tag=="pluck"+str(i),"path "+cap)
        if not h.moving_to: return
        var t=.0
        while h.moving_to and t<5.:
            t+=dt
            step(dt)
        check(t<5. and not h.moving_to,"arrival "+cap)
    else:
        g.hands.press(KEY_SPACE)
    var foot=h.body.position
    await snap(cap+"ready",i,1.19,3.23)
    var t=.0
    var before=grab.picked
    var recorded=false
    var raised=false
    var down=false
    var stowed=false
    var smile=false
    var downbeat=false
    while t<1.32:
        step(dt)
        t+=dt
        if not raised and h.time_off>.105:
            raised=true
            await snap(cap+"rising",i,1.241,3.44)
        if not recorded and grab.caught>=0:
            recorded=true
            check(b.got_fruit()==1 and b.drop_at(i^1) and b.shaken==(1<<(i>>1)),"only opposite fruit rolls")
            check(grab.caught==i and not g.fruit.world[i].visible,"one copy")
            await snap(cap+"reach",i,1.119,3.313)
        if not down and grab.clock>.11:
            down=true
            await snap(cap+"close",i,.799,2.054)
            await snap(cap+"take",i,-.84,3.918)
        if not smile and grab.clock>.214:
            smile=true
            await snap(cap+"smile",i,-.23*grab.side,2.89)
        if not downbeat and grab.clock>.35:
            downbeat=true
            await snap(cap+"show",i,-.547*grab.side,2.367)
        if not stowed and grab.clock>.527:
            stowed=true
            await snap(cap+"pocket",i,1.216,2.678)
    tries+=1
    if check(grab.picked==before+1 and recorded,"pluck "+cap): hits+=1
    check(grab.caught<0 and h.grounded,"free "+cap)
    check(b.fell(i>>1) and b.got_fruit()>=1,"detached "+cap)
    check(grab.tight<.003 and grab.contact<.012,"in palm")
    print(cap," at ",foot," rel ",start-foot," contact ",snappedf(grab.contact,.001)," near ",snappedf(grab.closest,.001)," got ",b.got_fruit())
    worst=maxf(worst,grab.contact)
    await snap(cap+"land",i,1.41,3.875)
    step(1.314)
func run():
    o=OS.get_cmdline_user_args()
    for s in o:
        if s.begins_with("fps="):dt=1./float(s.substr(4))
        if s.begins_with("prefix="):tag=s.substr(7)
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    h=g.hero
    b=g.book
    q=g.quest
    grab=q.pluck
    g.play()
    g.film.skip()
    step(4.31)
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    g.sync()
    if "touch" in o:g.touch=true
    if "other" in o: h.body.change(load("res://assets/actors/apron.glb"))
    step(1.71)
    place(1,2.99)
    check(grab.seek(g,1),"early route")
    step(.16)
    g.hands.keys[KEY_S]=true
    step(.14)
    g.hands.keys.clear()
    step(.51)
    check(not h.moving_to and b.shaken==0,"walk cancels")
    for by_touch in [false,true]:
        kind="touch" if by_touch else "tap"
        for i in 6:
            if "one" in o and i!=0:continue
            await jump(i,by_touch)
            await process_frame
    place(0,1.17)
    var tree=g.town.green.trees[0].position
    h.warp(g.land.at(tree.x,tree.z-.644),.0)
    var old=grab.picked
    g.hands.press(KEY_SPACE)
    step(1.2)
    check(grab.picked==old and b.fell(0) and b.got_fruit()==0,"landing beside trunk knocks down pair")
    step(1.)
    for i in 2:
        check(g.fruit.world[i].visible,"remains in field")
        check(g.fruit.world[i].position.distance_to(g.fruit.ends[i])<.159,"rests on grass")
    print("Jump-picked ",hits," / ",tries,". Max contact ",worst,". ",checks," checks and ",bad," failures.")
    g.sound.stop_all()
    await create_timer(.31).timeout
    quit(int(bad>0))
