extends "res://tests/summer_reel.gd"
## Two continuous shots. For the first the camera is moved, but a
## Space press still determines when each bird and foot leaves the ground.
## For the second retain the live UI, including the provisional count.
func begin_day():
    if DisplayServer.get_name()=="headless":root.size=Vector2i(1440,810)
    if episode=="slips":
        g.saved=g.trips.record("tram")
        g.play(true)
        g.tram.office(1)
        skip_ahead(1.7)
        g.supper.open()
        skip_ahead(1.47)
        for code in [KEY_1,KEY_3,KEY_3,KEY_4,KEY_6]:
            tap(code)
            skip_ahead(.298)
        skip_ahead(.51)
    else:
        g.play()
        g.film.skip()
        skip_ahead(3.513)
        hands.hidden=true
    if "foley" in opt:g.sound.settings(.0,.9)

func perform():
    if episode=="slips":await exchange()
    else:await flutter()

func exchange():
    var t=g.supper
    if not check(t.phase=="platform" and t.summary.ok and t.summary.bags==17,"seventeen"):return
    marker("四人")
    await wait_seconds(.916)
    var cam=g.lens.cam
    var p=cam.unproject_position(t.people[2].body.to_global(Vector3(.0,.966,.344)))
    var q=cam.unproject_position(t.people[3].body.to_global(Vector3(.0,.966,.344)))
    marker("取券")
    var flat=DisplayServer.get_name()=="headless"
    if flat:t.down(100,p,"supper@6")
    else:hold_mouse(p,true)
    if not check(t.drag==100,"pick up"):return
    var n=roundi(.674/dt)
    for i in n:
        var u=smoothstep(.0,1.,float(i+1)/n)
        var place=p.lerp(q,u)+Vector2.UP*(19.56*sin(PI*u))
        if flat:t.dragged(100,place)
        else:glide_mouse(place)
        await frame()
    if not check(t.exchange.choice and t.exchange.choice.delta==6 and t.summary.bags==17,"preview"):return
    marker("还没松手")
    await wait_seconds(1.868)
    marker("交换")
    if flat:t.release(100,q,false)
    else:hold_mouse(q,false)
    if not check(t.summary.bags==23 and t.summary.ok and book.tickets[2]==[1,0,1,2,0,1],"more bread"):return
    await wait_seconds(1.92)
    marker("请上车")
    tap(KEY_E)
    if not check(t.phase=="boarding","aboard"):return
    for i in ceili(6./dt):
        if t.phase=="ride" or failed or done:break
        await frame()
    if not check(t.phase=="ride","off we go"):return
    marker("开车")
    await wait_seconds(.93)
    if "sample" in opt:
        tap(KEY_3)
        marker("送到船长座位")
        for i in ceili(9.8/dt):
            if t.given or failed or done:break
            await frame()
        if not check(t.given>0,"the first slice"):return
        marker("给妈妈的")
        await wait_seconds(1.937)

func flutter():
    var cap=g.whistler.cap
    var model=h.body
    var start_pos=model.position
    var side=-1. if "flip" in opt else 1.
    var bearing=model.rotation.y
    var land=-1.
    var jump=-1.
    var combined=false
    var peak=.0
    var closest=1.
    var wing=.5
    var last_phase=""
    marker("失声的铃")
    for i in ceili(10.2/dt):
        if done or failed:return
        var t=frames*dt
        if i==roundi(.51/dt) or i==roundi(2.064/dt):
            tap(KEY_SPACE)
            marker("起跳")
        if cap.phase!=last_phase:
            last_phase=cap.phase
            if last_phase!="":marker(last_phase)
            if last_phase=="roost":land=t
            if last_phase=="leave" and cap.together:combined=true
        if land>=.0 and jump<.0 and t>land+2.231:
            jump=t
            tap(KEY_SPACE)
            marker("比比看")
        # A gradual pan from the lane to her face. Keep enough sky
        # in the last two seconds for both full wing extensions.
        var sweep=smoothstep(2.754,5.237,t)
        var close=smoothstep(3.525,5.32,t)*(1.-smoothstep(5.961,6.927,t))
        var last=smoothstep(5.689,7.311,t)
        var angle=bearing+side*(1.812-.932*sweep-.111*last)
        var rise=model.position.y-start_pos.y
        peak=maxf(peak,rise)
        var lift=smoothstep(2.779,3.745,t)*(1.-smoothstep(3.819,4.695,t))
        var launch=smoothstep(6.24,6.873,t)*(1.-smoothstep(7.365,8.531,t))
        var at=start_pos+Vector3.UP*(1.09+.11*sweep+.203*close+.396*lift+.943*launch+.19*rise)
        var lead=1.218-.253*smoothstep(.692,2.822,t)
        at+=model.basis.z*(lerpf(lead,.181,sweep)+.692*launch)
        var distance=4.889-1.21*sweep-.869*close+.627*last
        var dir=Vector3(sin(angle),.024+.122*(1.-sweep)-.143*last,cos(angle)).normalized()
        var eye=at+dir*distance
        g.lens.staging(eye,at,38.15-3.14*close+2.38*last,.0)
        await frame()
        if "measure" in opt or (not "flip" in opt and t<=7.16):
            var vroot=h.body
            var gull=g.whistler.bird
            var cam=g.lens.cam
            var dims=g.get_viewport().get_visible_rect().size
            var head=vroot.to_global(vroot.bone("Hat").origin+Vector3.UP*.108)
            var beak=gull.to_global(gull.joint("Brow").origin+Vector3.UP*.091)
            var point=cam.unproject_position(head)/dims
            var tip=cam.unproject_position(beak)/dims
            var heel=cam.unproject_position(vroot.position)/dims
            var span_a=cam.unproject_position(gull.to_global(gull.joint("Keel")*gull.left_tip))/dims
            var span_b=cam.unproject_position(gull.to_global(gull.joint("Keel")*gull.right_tip))/dims
            if t<=7.16:
                for p in [point,tip]:
                    closest=minf(closest,minf(p.x,1.-p.x))
                    closest=minf(closest,minf(p.y,1.-p.y))
                wing=minf(wing,minf(span_a.y,span_b.y))
            if "measure" in opt:print("FRAME %d %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f"%[i,point.x,point.y,tip.x,tip.y,heel.x,heel.y,span_a.x,span_a.y,span_b.x,span_b.y])
        if jump>=.0 and t>jump+1.937:break
    if not "flip" in opt:
        print("Headroom %.3f • tips %.3f"%[closest,wing])
        check(closest>.06 and wing>.007,"both heads and wingtips in view")
    check(land>.0 and combined and peak>.44 and h.grounded,"hop and flutter")
