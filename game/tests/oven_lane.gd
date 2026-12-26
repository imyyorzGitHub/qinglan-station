extends "res://tests/coals.gd"
## Press right as soon as the tray clears the oven. The edge of the
## workbench mustn't catch her ankle. Keep the automatic route optional.
var x
var maximum=.0
var furthest=0.
var aligned=0
var largest={}
var width_min=1.
var old_tray=null
var elapsed=.0
var top_speed=.0
var most=0.
var arrival=INF
var tipping=.0
var drift=.0
var smoke_made=0
var service=false
var heat=0
var min_gap=INF
var hand_movement=.0
var hop=.0
var best=INF
var old_tip=Vector3.INF
var shift=0.

func measure_shot(pan):
    var cam=g.lens.cam
    var mid=x.to_global(x.bone("Head").origin)
    for world in [mid,pan*Vector3(.425,.084,.0),pan*Vector3(-.425,.084,.0)]:
        var point=cam.unproject_position(world)/root.get_visible_rect().size
        var margin=minf(minf(point.x,1.-point.x),minf(point.y,1.-point.y))
        if margin<width_min:
            width_min=margin
            largest={time=k.transfer.t,elapsed=elapsed,point=point}
    aligned+=1

func advance(seconds):
    var old=x.position
    var yaw=x.rotation.y
    var on_rack=g.mode=="bake" and k.transfer.returning
    g.advance(seconds)
    if on_rack:
        var slew=absf(angle_difference(yaw,x.rotation.y))/seconds
        most=maxf(most,slew)
        top_speed=maxf(top_speed,x.position.distance_to(old)/seconds)
        var hand=x.to_global(x.bone("HandL").origin)
        if old_tip.is_finite():hand_movement=maxf(hand_movement,hand.distance_to(old_tip)/seconds)
        old_tip=hand
        var pan1=k.pan.global_transform if k.pan!=null else x.carry.global_transform
        if k.transfer.t<.46:
            maximum=maxf(maximum,rad_to_deg(pan1.basis.y.normalized().angle_to(Vector3.UP)))
            measure_shot(pan1)
        if old_tray!=null and k.transfer.t<.832:
            var amount=pan1.origin.distance_to(old_tray.origin)/seconds
            furthest=maxf(furthest,amount)
        old_tray=pan1
        if "study" in flags and k.transfer.t<.68:
            print("BACK %.3f x %s tilt %.2f° pos %s"%[k.transfer.t,x.position,rad_to_deg(pan1.basis.y.normalized().angle_to(Vector3.UP)),pan1.origin])
    if g.mode!="field":return
    var pos=x.position
    var pan=x.carry.global_transform
    tipping=maxf(tipping,rad_to_deg(pan.basis.y.normalized().angle_to(Vector3.UP)))
    if elapsed<.741:measure_shot(pan)
    if "undo" not in flags:
        var air=g.life.oven_air
        heat+=air.strokes
        if air.cloud.size()>=7:
            var tail=air.cloud.front()
            drift=maxf(drift,air.previous.distance_to(tail.start))
            smoke_made+=1
        check(air.cloud.size()<=air.COUNT,"capped steam history")
        check(x.vessel=="Pan" and b.phase==b.BAKED and b.sold.size()==0,"all buns on board")
    elif "undo" in flags:
        check(g.life.oven_air.strokes==0,"no steam")
    if x.position.x> -7.91 and x.position.x< -5.09:
        min_gap=minf(min_gap,x.position.z-.61)
    if elapsed>.362 and h.actual_speed<.06 and arrival==INF:
        hop+=seconds
    if q.current==("table" if "undo" in flags else "counter"):
        service=true
        if arrival==INF:arrival=elapsed
    best=minf(best,pos.distance_to(g.town.landmarks.counter))
    if "report" in flags and fmod(elapsed,.129)<seconds:
        print("LANE %.3f pos %s yaw %.2f lens %.2f pace %.2f shelf %.2f to %s"%( [elapsed,pos,x.rotation.y,g.lens.yaw,h.actual_speed,tipping,q.current]))

func walk_right(press):
    var event=InputEventKey.new()
    event.keycode=KEY_D
    event.pressed=press
    if "keys" in flags:g.hands.read(event)
    else:g.hands.stick=Vector2(1.,shift) if press else Vector2.ZERO
    g.hands.sprint_touch=press and "run" in flags

func run():
    await start()
    for flag in flags:
        if flag.begins_with("shift="):shift=float(flag.substr(6))
    x=h.body
    h.warp(g.town.landmarks.oven)
    q.oven()
    step(2.119)
    var warm="undo" not in flags
    if not warm:
        g.back()
    for i in ceili(19./dt):
        if g.mode!="bake":break
        if warm:
            if k.temp<.464:down(true)
            if k.temp>.684:down(false)
        advance(dt)
        if k.transfer.returning and k.transfer.t<=.53 and k.transfer.t>.53-dt*1.14:await snap("bakery")
        if k.transfer.returning and k.transfer.t<=.173 and k.transfer.t>.173-dt*1.14:await snap("pivot")
    down(false)
    check(g.mode=="field","door")
    var start_pos=x.position
    await snap("out")
    if "wait" in flags:
        step(.872)
        await snap("still")
    walk_right(true)
    for i in ceili(3.628/dt):
        advance(dt)
        elapsed+=dt
        if elapsed>=.412 and elapsed<.412+dt:await snap("gain")
        if elapsed>=.816 and elapsed<.816+dt:await snap("table")
        if elapsed>=1.39 and elapsed<1.39+dt:await snap("right")
        if not warm and service and x.position.x> -7.297:break
        if service and x.position.x> -2.681:break
        if x.position.x> -1.77:break
    walk_right(false)
    for i in ceili(1.796/dt):
        advance(dt)
        elapsed+=dt
    print("LANE ",start_pos," → ",x.position," best %.3f max speed %.2f m/s %.2f rad/s hand %.2f m/s arrival %.3f gap %.3f stop %.3f lean %.2f° history %.2f steam %d focus %s"%[best,top_speed,most,hand_movement,arrival,min_gap,hop,tipping,drift,heat,q.current])
    print("FOCUS ",aligned," frames, edge ",snappedf(width_min,.001)," at ",largest," / tilt ",snappedf(maximum,.01)," speed ",snappedf(furthest,.01))
    await snap("open")
    if warm:
        check(most<12.9 and top_speed<4.6,"back out smoothly")
        check(min_gap>.246,"ankle space at bench")
        check(aligned>0 and width_min>.028,"the girl and both edges stay in the frame")
        check(tipping<6.52 and maximum<11.,"tray level during turn")
        check(arrival<2.622 and service and hop<.155,"right along the counter")
        check(heat>0 and smoke_made>0 and drift>.839,"warm air left behind")
        check(q.current=="counter" or best<1.39,"reach window")
    else:
        check(b.phase==b.PACKED and heat==0,"cold dough")
        check(min_gap>.246 and aligned>0 and width_min>.028,"clear corner even on the way back")
        check(service and q.current=="table" and arrival<1.,"back to worktable")
    print("FRONT ",checks," checks ",fail," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if fail else 0)
