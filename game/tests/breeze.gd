extends "res://tests/porch.gd"
## Idle expression, free walking, camera portrait controls and cargo.
var m
var w
var place
var cat
var s
var reach=0.
var rim=0.
var controls=0
var shot_id=""
var start=Vector3.ZERO
var outfit=""
func run():
    flags=OS.get_cmdline_user_args()
    prefix="breeze"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    x=g.hero.body
    p=g.film.porch
    f=g.film
    m=g.moments
    w=g.book
    cat=g.pets
    if "touch" in flags:g.touch=true
    if "pad" in flags:h.pad=true
    if "reduced" in flags:g.prefs.reduced=true
    if "large" in flags:g.prefs.large=true
    spend(.68)
    h.press(KEY_ENTER)
    f.skip()
    w.clothes=2 if "sailor" in flags else (1 if "apron" in flags else 0)
    if w.clothes:g.loft.chest.restore(g)
    outfit=x.outfit
    place=g.nav.snap(g.land.at(-3.84,4.67))
    g.hero.warp(place,-.201)
    g.lens.snap_angle(.117,.098,2.84)
    spend(1.419)
    m.clear()
    check(g.mode=="field" and x.vessel=="Saltbread","fresh bread")
    spend(4.476)
    record("idle")
    await shot("idle")
    check(m.pose==m.LOAF and x.sniff>.79,"smell bread")
    h.keys[KEY_W]=true
    spend(.389)
    h.keys.erase(KEY_W)
    check(x.sniff==.0 and m.pose==0 and x.position.distance_to(place)>.187,"can leave immediately")
    spend(.432)
    g.hero.warp(place,-.116)
    start=x.position
    if g.touch:h.invoke("photo")
    else:h.press(KEY_P)
    check(g.mode=="photo","open viewfinder")
    if h.pad:h.gamepad(JOY_BUTTON_Y,true)
    elif g.touch:h.invoke("portrait")
    else:h.press(KEY_R)
    spend(.952)
    check(g.lens.portrait>.99 and m.close,"face the camera")
    for j in 6:
        if j>0:
            if h.pad:h.gamepad(JOY_BUTTON_X,true)
            elif g.touch:h.invoke("pose")
            else:h.press(KEY_F)
        spend(1.19 if j!=3 else 2.812)
        check(m.chosen==j and m.pose==j,"pose "+str(j))
        record("scene"+str(j))
        if j==0:await shot("menu")
        if j==m.PEACE:
            var index=x.bone("IndexTipR")*Vector3(.0,-.021,.0)
            var mid=x.bone("MiddleTipR")*Vector3(.0,-.024,.0)
            check(index.distance_to(mid)>.031 and index.x>mid.x,"open two fingers")
        h.hidden=true
        g.ui.queue_redraw()
        await shot("frame"+str(j))
        if j==3:
            check(m.wings.visible and m.wings.position.distance_to(m.finger)<.005,"landing")
        if j in [m.HAT,m.PEACE,m.MOTH,m.WAVE]:
            for k in 3:
                spend(.303)
                reach=maxf(reach,m.error)
                record("drift"+str(j)+str(k))
        if j in [1,2,3,5]:
            var cam=g.lens
            var side=cam.goal_yaw
            cam.snap_angle(x.rotation.y-1.114,.112,2.348)
            spend(.467)
            await shot("side"+str(j))
            cam.snap_angle(side,.095,2.356)
            spend(.494)
        h.hidden=false
        check(x.vessel==("Saltbread" if j in [0,5] else ""),"free hands "+str(j))
    check(x.position.distance_to(start)<.014,"no shifting")
    h.press(KEY_2)
    spend(.733)
    g.back()
    spend(.867)
    check(g.mode=="field" and m.pose==0 and not m.wings.visible,"stop posing")
    check(x.vessel=="Saltbread" and x.wink==0. and x.sniff==0.,"cargo")
    check(is_equal_approx(g.lens.goal_radius,2.84),"distance restored")
    w.delivered=true
    g.restore_cargo()
    m.clear()
    m.turn=0
    spend(4.263)
    check(m.pose==m.HAT and m.amount>.906,"sunhat")
    await shot("wind")
    spend(1.941)
    h.keys[KEY_W]=true
    spend(.481)
    h.keys.erase(KEY_W)
    check(m.pose==0 and absf(x.helm)<.001,"loose brim")
    w.tray=[1,1,0,0]
    w.phase=w.BAKED
    g.restore_cargo()
    h.press(KEY_P)
    h.press(KEY_F)
    spend(.89)
    h.press(KEY_P)
    spend(.637)
    check(g.mode=="field" and w.tray==[1,1,0,0] and x.vessel=="Pan","tray")
    check(reach<.011 and rim<.049,"arms and cap")
    print("Breeze ",outfit," ",calls," tests, ",bad," issues, largest wrist error ",reach," rim ",rim)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(bad>0))
func record(what):
    if m.pose==m.HAT:rim=maxf(rim,x.bone("IndexTipR").origin.distance_to(m.point))
    if "bones" not in flags:return
    var r=Vector3.ONE*.001
    print(what," ",m.pose," %.3f"%m.amount," gap %.3f"%m.error," mark ",m.point.snapped(r)," wrist ",x.bone("HandR").origin.snapped(r)," tip ",x.to_local(m.finger).snapped(r)," hat ",x.bone("Hat").origin.snapped(r)," cargo ",x.item_spot.position.snapped(r))
