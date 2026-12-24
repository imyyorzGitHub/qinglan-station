extends SceneTree
## Compare the two sockets at the midpoint of a handoff. Measure the prop
## on both sides, including when a player quickly advances a line.
const Game=preload("res://main.gd")
var g
var f
var h
var crew
var failures=0
var dt=1./60.
var opts
var frames=0
func _initialize():
    call_deferred("run")
func spend(t):
    for i in roundi(t/dt): g.advance(dt)
func check(ok,id):
    if ok: return
    failures+=1
    printerr("FAIL exchange ",id)
func snapshot(name):
    if not "still" in opts: return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/gift-"+name+".png")
func measure(giver,receiver,id):
    var start=giver.carry
    var near=999.
    var max_dist=.0
    var hop=.0
    var last=start.global_position
    for i in 74:
        g.advance(dt)
        var a=giver.item_spot.global_position
        var b=receiver.item_spot.global_position
        var v=start.global_position
        var from_a=v.distance_to(a)
        var from_b=v.distance_to(b)
        if i>=26 and i<=45:
            near=minf(near,a.distance_to(b))
            max_dist=maxf(max_dist,minf(from_a,from_b))
        if i>8:
            if last.distance_to(v)>.061 and "report" in opts:
                print("jump ",i," ",last," -> ",v)
            hop=maxf(hop,last.distance_to(v))
        last=v
        if i in [27,35,43,51]:
            if i==35 or "report" in opts:
                print("   ",id," ",i," ",giver.to_local(a)," facing ",receiver.to_local(b)," separation ",a-b,"  gap ",a.distance_to(b))
            if i==35 or "all" in opts: await snapshot(id+str(i))
        if "swift" in opts and i==4:
            f.advance(true)
            check(f.sender==null,id+" ended")
            return
    print(id," closest %.1f cm  tray gap %.1f cm  max frame travel %.1f cm"%[near*100.,max_dist*100.,hop*100.])
    check(near<.228 and max_dist<.165 and hop<.092,id+" in hand")
    check(giver.carry==null and receiver.carry==start,id+" transfer")
var pt_previous=Vector2.ZERO
func point(at,down:int,cancel=false):
    var event
    if "touch" in opts:
        event=InputEventScreenTouch.new() if down!=-1 else InputEventScreenDrag.new()
        event.index=0
    else:
        event=InputEventMouseButton.new() if down!=-1 else InputEventMouseMotion.new()
        if down!=-1: event.button_index=MOUSE_BUTTON_LEFT
    event.position=at
    if down==-1:
        event.relative=at-pt_previous
    else:
        event.canceled=cancel
        event.pressed=down==1
    g.hands.read(event)
    pt_previous=at
func slide(start,end,cancel=false):
    if cancel: end=start.lerp(end,.31)
    point(start,1)
    var n=ceili(.471/dt)
    for j in n:
        point(start.lerp(end,float(j+1)/n),-1)
        g.advance(dt)
        if j==n/2 and not cancel and not g.chime.count: await snapshot("start"+str(g.chime.step))
    point(end,0,cancel)
func run():
    opts=OS.get_cmdline_user_args()
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hero.body
    f=g.film
    crew=g.crowd
    g.play()
    while g.mode=="chat" and f.number<4:
        spend(1.27)
        f.advance(true)
    await measure(crew.where("lin"),h,"intro")
    if g.mode=="chat": f.skip()
    spend(.96)
    f.start_chat("dock",Game.Tale.dock(g.book),"tao")
    await measure(h,crew.where("tao"),"loaf")
    f.skip()
    spend(.9)
    g.book.tender=10
    g.book.phase=g.book.CLOSED
    f.start_chat("repair",Game.Tale.dock(g.book),"tao")
    for j in 2:
        spend(1.337)
        f.advance(true)
    await measure(crew.where("tao"),h,"repair")
    if g.mode=="chat": f.skip()
    spend(.386)
    check(g.book.repaired and h.desired_load and crew.where("tao").carry==null,"copper")
    var bell=g.chime
    g.hero.warp(g.land.at(.37,-.741),2.97)
    spend(.21)
    g.quest.interact("bell")
    spend(1.27)
    await snapshot("hang")
    check(g.mode=="chime" and not g.book.rang,"ready")
    g.back()
    check(g.mode=="field" and not g.book.rang and h.carry!=null and not g.town.clapper.visible,"pack away")
    spend(.31)
    g.quest.interact("bell")
    check(g.mode=="chime","try again")
    spend(.78)
    if "drag" in opts or "touch" in opts:
        await slide(bell.disc(),bell.eye()+Vector2.RIGHT*11.,true)
        spend(.061)
        check(bell.step==bell.TIE and bell.drag_id==-1,"cancelled")
        spend(.718)
        await slide(bell.disc(),bell.eye()+Vector2.DOWN*45.)
        spend(.689)
    elif "hold" in opts:
        g.hands.keys[KEY_SPACE]=true
        spend(.651)
    else:
        g.hands.press(KEY_SPACE)
        spend(.892)
    check(bell.step==bell.PULL and bell.count==0,"hook")
    await snapshot("tied")
    if "hold" in opts:
        spend(5.71)
        g.hands.keys.erase(KEY_SPACE)
    else:
        for n in 3:
            spend(.791)
            if "drag" in opts or "touch" in opts:
                var from=bell.ribbon()
                var to=from+Vector2.RIGHT*bell.side*bell.unit()*.556
                await slide(from,to)
                spend(.151)
            elif "pad" in opts:
                g.hands.gamepad(JOY_BUTTON_A,true)
                g.hands.gamepad(JOY_BUTTON_A,false)
                spend(.371)
            else:
                g.hands.press(KEY_D if n!=1 else KEY_A)
                spend(.371)
            await snapshot("ring"+str(n))
            check(bell.count==n+1,"swing "+str(n)+" = "+str(bell.count))
        spend(1.68)
    check(g.book.rang and g.mode=="chat","windbell responded")
    f.skip()
    spend(.49)
    var mom=crew.where("lan")
    check(crew.on_deck and mom.visible and mom.position.distance_to(g.town.ferry.position)<3.,"mother on deck")
    await snapshot("deck")
    f.skip()
    spend(.413)
    check(not crew.on_deck and mom.position.distance_to(g.land.at(3.17,35.92))<.1 and g.book.rang,"mother on shore")
    print("Exchange checks failed ",failures)
    g.sound.stop_all()
    await create_timer(.177).timeout
    quit(1 if failures else 0)

