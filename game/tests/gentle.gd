extends SceneTree
const Game=preload("res://main.gd")
var g
var f
var flags=[]
var errors=0
var dt=.0333333
var checks=0
func _initialize():
    call_deferred("run")
func check(ok,what):
    if not ok:
        errors+=1
        printerr("FAIL ",what," ",g.mode," ",f.stage)
    checks+=1
func advance(sec):
    var n=maxi(1,ceili(sec/dt))
    for _s in n: g.advance(sec/n)
func photo(label):
    if DisplayServer.get_name()=="headless" or not (label in flags or "all" in flags): return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/bird-"+label+".png")
func run():
    flags=OS.get_cmdline_user_args()
    if "slow" in flags: dt=.099
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    f=g.birds
    g.play(false)
    g.film.skip()
    g.quest_time=.0
    g.banner_time=.0
    g.gain_time=.0
    var h=g.hero
    var l=g.lens
    var p=f.birds[0]
    for b in f.birds: check(b.home.y>g.land.floor_y(b.spot.x,b.spot.z),"perch high enough")
    advance(1.)
    await photo("path")
    var pt=p.body.position
    l.staging(pt+Vector3(.39,.217,.77),pt+Vector3.UP*.127,30.,.0)
    p.body.rotation.y=.161
    p.delay=4.
    p.mind=4.
    p.bearing=.061
    f.time=.034
    advance(.05)
    await photo("little")
    advance(.041)
    await photo("peck")
    l.staging(pt+Vector3(-.747,.307,.039),pt+Vector3.UP*.121,29.,.0)
    advance(.612)
    await photo("wing")
    h.warp(pt+Vector3.RIGHT*.824,.21)
    advance(.231)
    check(p.motion=="rise","startled")
    l.staging(p.body.position+Vector3(.81,.066,-.471),p.body.position+Vector3.UP*.132,34.,.0)
    await photo("lift")
    advance(.266)
    l.staging(p.body.position+Vector3(1.,.542,-.28),p.body.position+Vector3.UP*.119,28.,.0)
    await photo("flight")
    advance(1.781)
    l.staging(p.body.position+Vector3(.89,.08,1.67),p.body.position,34.,.0)
    check(p.motion=="watch" and p.body.position.distance_to(p.home)<.001,"on sign")
    await photo("sign")
    h.warp(g.land.at(-7.96,1.79),.0)
    g.pets.cat.position=g.land.at(-5.7,2.4)
    g.pets.delay=20.
    p.delay=.01
    advance(2.81)
    check(p.motion in ["forage","hop"],"back")
    var b=g.book
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(2*i)
        b.gather(2*i+1)
    for j in [0,1,0,1]: b.add(j)
    b.pack()
    b.bake(3)
    b.set_out()
    for j in b.tray.size():
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                b.sell(k)
                break
    if "evening" in flags:
        b.mend()
        b.rang=true
        b.home=true
    b.cat_friend=true
    if "blue" in flags: b.clothes=2
    for i in 9: b.shell(i)
    g.sync()
    h.warp(g.land.at(-8.31,21.08),.24)
    g.hands.garden()
    var positions=[[0,-8.42,22.86,.0]]
    if "share" in flags: positions.append([2,-7.03,21.87,.0])
    for row in positions:
        g.yard.select(row[0])
        g.yard.aim=g.land.at(row[1],row[2])
        g.yard.angle=row[3]
        g.hands.plant()
    g.back()
    g.quest.gift(0)
    advance(1.51)
    check(g.mode=="sit","sit")
    await photo("seat")
    if "touch" in flags: g.hands.invoke("seeds")
    elif "pad" in flags: g.hands.gamepad(JOY_BUTTON_Y,true)
    else: g.hands.press(KEY_F)
    advance(.781)
    check(f.stage=="call","raised hand")
    await photo("hand")
    advance(1.154)
    await photo("near")
    advance(1.18)
    check(f.stage=="palm" and f.visitor.position.distance_to(f.perch())<.01,"landed")
    await photo("friend")
    if "keep" in flags:
        advance(2.53)
        await photo("shared")
        advance(1.56)
        await photo("whole")
        quit(1 if errors else 0)
        return
    var centre=f.perch()
    l.staging(centre+Vector3(.46,.21,.81),centre+Vector3.UP*.097,31.,.0)
    advance(.011)
    await photo("side")
    advance(maxf(.0,1.1495-f.clock))
    var beak=f.visitor.head.to_global(Vector3(.0,-.0113,.0891))
    print("gap ",snappedf((beak-f.food.position).length()*100.,.001)," cm  ",f.visitor.position,"  wrist ",h.body.to_global(h.body.bone("HandR").origin))
    check(beak.distance_to(f.food.position)<.012,"crumbs are within a beak's reach")
    await photo("taste")
    l.staging(centre+Vector3(-.6,.092,.696),centre+Vector3.UP*.13,29.,.0)
    advance(.43)
    await photo("beak")
    advance(1.74)
    await photo("palm")
    l.pursuit(.0)
    advance(1.)
    await photo("hands")
    advance(2.37)
    await photo("bye")
    advance(1.736)
    check(f.stage=="wait" and not f.food.visible and not f.visitor.visible and h.body.sharing==0.,"take off")
    g.hands.press(KEY_F)
    advance(2.78)
    check(f.stage=="palm","revisit")
    g.hands.press(KEY_E)
    advance(2.29)
    check(g.mode=="field" and f.stage=="wait" and not f.visitor.visible and h.body.sharing<.01,"interrupted on palm")
    g.quest.gift(0)
    advance(.57)
    g.hands.press(KEY_F)
    advance(.67)
    g.back()
    advance(.53)
    check(g.mode=="field" and f.stage=="wait" and not f.food.visible and h.body.sharing==.0,"interrupt while calling")
    print("PASS" if not errors else "FAIL"," sparrows ",checks," checks, ",errors," errors")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if errors else 0)
