extends "res://tests/coals.gd"
## Geometry and order of operations at the oven. Exercise both sides of
## the rack transfer and the undo path, including after rising has begun.
var x
var carried
var walls=0
var press=0
var close=.0
var speed=.0
var egress=.0
var missed=0
var maximum=.0
func advance():
    var p=h.body.position
    var v=carried.global_position
    g.advance(dt)
    var run=h.body.position.distance_to(p)/dt
    var tray=carried.global_position.distance_to(v)/dt
    # The mitts come off when we undo a cold batch. A finished
    # batch stays hot all the way to the shop window.
    var worn=g.mode=="bake" or b.phase==b.BAKED
    if k.draught.mitts[0].visible!=worn or k.draught.mitts[1].visible!=worn: missed+=1
    speed=maxf(speed,run)
    egress=maxf(egress,tray)
    if x.active:
        maximum=maxf(maximum,x.grip)
        if g.nav.inside(h.body.position.x,h.body.position.z,.252):walls+=1
        if carried!=k.pan or k.slices.size()!=4:missed+=1
        if x.on_rack:close=maxf(close,carried.position.distance_to(x.rack.origin))
        if x.grasp>.95: press+=1
        if "trace" in flags:
            print("t ",snappedf(x.t,.001)," body ",h.body.position," yaw ",snappedf(h.body.rotation.y,.01)," tray ",carried.position," grip ",snappedf(x.grip*1000.,.001),"mm speed ",snappedf(tray,.01))
func at(t):
    for i in ceili(1.9/dt):
        if not x.active or (x.t>=t if not x.returning else x.t<=t): break
        advance()
func cycle(pos,yaw,delay):
    h.warp(pos,yaw)
    h.hold_still(.0)
    step(.512)
    q.oven()
    for j in ceili(4./dt):
        if g.mode=="bake": break
        g.advance(dt)
    if not check(g.mode=="bake" and x.active,"approach"): return
    if delay>0.:
        for i in ceili(delay/dt): advance()
        g.back()
        check(x.returning and x.abort,"remove")
        for i in ceili(1.72/dt):
            if g.mode!="bake":break
            advance()
        check(not f.lit and g.mode=="field" and not x.active,"outside")
        check(carried==h.body.carry and b.phase==b.PACKED and b.tray==[1,0,0,1],"same pan")
        check(not h.body.backwards and h.body.at_pin==.0 and h.body.desired_load,"free")
        return
func run():
    await start()
    if prefix=="stove":prefix="tray"
    x=k.transfer
    carried=h.body.carry
    var goal=g.town.landmarks.oven
    if not "single" in flags:
        cycle(goal,PI,.137)
        cycle(g.land.at(-7.52,1.076),1.28,.364)
        cycle(g.land.at(-8.155,1.711),-PI*.5,.61)
        cycle(g.land.at(-9.42,.72),-.09,.832)
        cycle(goal,.299,1.29)
        cycle(goal,-.87,2.238)
        cycle(goal,PI,5.1)
    cycle(g.land.at(-6.38,1.33),-2.28,.0)
    var i=0
    for time in [.093,.291,.448,.604,.71,.786,.918,1.037,1.213,1.368,1.49,1.61]:
        at(time)
        if i==3 or i==4:
            await snap("grasp"+str(i),Vector3(-.933,-.152,.259),carried.global_position,34.)
            await snap("rear"+str(i),Vector3(.671,.934,1.36),h.body.global_position+Vector3.UP*.936,44.)
        await snap("put"+str(i))
        i+=1
    check(not x.active and not x.returning and x.on_rack,"rack")
    step(.556)
    await snap("fan")
    var warm=false
    for j in ceili(8./dt):
        if k.temp<.42:warm=true
        if k.temp>.65:warm=false
        down(warm)
        g.advance(dt)
        if x.returning:break
    down(false)
    check(x.returning and not x.abort and k.browning>=1.,"hot")
    i=0
    for time in [1.49,1.282,1.075,.924,.795,.7,.627,.425,.27,.111,.0]:
        at(time)
        await snap("take"+str(i))
        i+=1
    check(h.body.carry==carried and b.phase==b.BAKED and b.warmth==3 and g.mode=="field","out")
    step(.646)
    await snap("out")
    check(missed==0 and press>5 and walls==0,"no obstruction")
    check(close<.004,"rack")
    check(speed<4.2 and egress<8.61,"no jumps")
    check(maximum<.008,"palms")
    print("TRAY ",checks," checks ",fail," issues. Foot ",speed," m/s, tray ",egress," m/s, mislaid ",missed,", walls ",walls,", shelf ",close,". Palm samples ",press,", gap ",maximum*1000.," mm")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(fail>0))
