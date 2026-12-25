extends "res://tests/crossing.gd"
## Load the real game in a new tree at both ends and in the middle of the
## crossing. In a graphical run find every button from its rendered bounds
## and send touches through the input handler just like a tablet.
var headless=false
var channel=""
var reloads=0
var presses=0
var cursors={}
func boot(snapshot={}):
    if is_instance_valid(g):
        g.sound.stop_all()
        await process_frame
        await create_timer(.1).timeout
        g.queue_free()
        await process_frame
        await process_frame
    g=Game.new()
    g.no_input=true
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    h=g.hero
    v=g.voyage
    a=v.walk
    sea=v.sea
    keys=g.hands
    if "reduced" in flags:g.prefs.reduced=true
    g.prefs.large="large" in flags
    g.touch=true
    if snapshot.is_empty():
        g.play()
        g.film.skip()
        b.delivered=true
        b.water=true
        b.gates=[0,2,0]
        sell([0,0,1,1])
        b.mend()
        b.rang=true
        b.home=true
        b.cat_friend=true
        b.letters=[4]
        b.clothes=2
        b.dawn()
        g.sync()
        step(.741)
        h.warp(g.town.landmarks.dock,.26)
        g.lens.snap_angle(-2.136,.274,4.286)
        g.lens.pursuit(.0)
    else:
        g.saved=snapshot
        g.play(true)
        reloads+=1
func transfer(expect):
    g.save_game(false)
    var snapshot=JSON.parse_string(JSON.stringify(g.saved))
    var old=sea.center
    var old_target=sea.target
    var pos=h.body.position
    var goods=b.freight.duplicate()
    var cargo=b.crates.duplicate()
    var funds=b.tender
    var rolled=sea.hoist
    var bank=sea.yaw
    print("Load ",reloads+1," in ",expect," with ",snapshot.deck," ",goods," ",cargo)
    await boot(snapshot)
    if not check(g.mode==expect,"loaded "+expect):return false
    check(b.tender==funds and b.home and b.day==2,"identity")
    check(b.freight==goods and b.crates==cargo,"manifest")
    if expect=="sail":
        check(v.ship.aboard and v.stage=="helm","crew")
        check(old.distance_to(sea.center)<.013 and old_target==sea.target,"position & course")
        check(rolled==sea.hoist and absf(bank-sea.yaw)<.001,"sail")
    elif expect=="isle":
        check(h.body.position.distance_to(pos)<.253 and v.stage=="walk","feet")
        check(v.ship.hull.position.z>100.,"moored")
    else:
        check(h.body.position.distance_to(pos)<.21 and v.stage=="","home")
    step(.793)
    g.banner_time=.0
    return true
func finger(point,down,id=7):
    var ev=InputEventScreenDrag.new() if down==-1 else InputEventScreenTouch.new()
    ev.index=id
    ev.position=point
    if down==-1:
        ev.relative=point-cursors.get(id,point)
    else:ev.pressed=down==1
    keys.read(ev)
    cursors[id]=point
func render():
    if not headless:
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
func find_button(label):
    for item in g.ui.hits:
        if item[1]==label:
            var mid=item[0].get_center()
            if g.ui.hit_at(mid)==label:return mid
    return Vector2.INF
func button(label,hold=.079):
    presses+=1
    if headless:
        keys.invoke(label)
        step(hold)
    else:
        await render()
        var p=find_button(label)
        if p==Vector2.INF:
            check(false,"button "+label+" not in "+str(g.ui.available()))
            return
        finger(p,1)
        step(hold)
        finger(p,0)
    step(.141)
func reaching(stage):
    for j in ceili(30./dt):
        if a.action==stage:break
        step(dt)
    check(a.action==stage,"reach "+stage)
func collected(where):
    await button("harbor")
    check(a.shelves,"manifest open")
    await button("grove@"+str(where))
    reaching("pick")
    step(3.11)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="trips"
    headless=DisplayServer.get_name()=="headless"
    dt=.089
    for opt in flags:
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    await boot()
    step(1.3)
    g.banner_time=.0
    await button("map")
    await button("canal")
    if not to_stage("board"):
        end_trip()
        return
    step(.691)
    await button("cross")
    check(v.stage=="helm","depart")
    step(.74)
    await button("east")
    check(v.lens.style==1,"switch camera")
    await button("cross")
    check(not sea.hoist,"furl")
    var starting=sea.center
    var yaw=sea.yaw
    await render()
    var oar=Vector2.INF if headless else find_button("stroke")
    var handle=Vector2(151.,g.ui.height()-133.)
    var aim=Vector2(g.ui.width()*.727,337.)
    if not headless:
        finger(oar,1)
        check(keys.fan_id==7,"hold oar")
    else:keys.fan_id=7
    finger(handle,1,8)
    finger(aim,1,9)
    for j in 9:
        finger(handle+Vector2(6.*(j+1),-.12),-1,8)
        finger(aim+Vector2(11.,1.)*(j+1),-1,9)
        step(.042)
    finger(handle,0,8)
    finger(aim,0,9)
    check(absf(v.lens.requested.x)>.04,"drag orbit")
    check(absf(yaw-sea.yaw)>.017,"steer")
    step(2.657)
    if not headless:finger(oar,0)
    else:keys.fan_id=-1
    check(sea.strokes>=2 and sea.center.distance_to(starting)>1.1,"repeated strokes")
    check(keys.moving_id==-1 and keys.camera_id==-1 and keys.fan_id==-1,"release")
    if not await transfer("sail"):
        end_trip()
        return
    await button("harbor")
    check(sea.target==0,"aim at home")
    await button("harbor")
    check(sea.target==1,"aim at island")
    await button("skipper")
    check(sea.traveling and sea.hoist,"pilot")
    if not to_stage("walk",84.):
        end_trip()
        return
    step(.81)
    await button("skipper")
    reaching("counter")
    step(4.933)
    check(a.soda.waiting,"garnish")
    await button("squeeze@1")
    step(.56)
    if not headless:
        await render()
        var hit=g.lens.cam.unproject_position(a.soda.glasses[0].cup.to_global(Vector3.UP*.08))
        finger(hit,1)
        finger(hit,0)
    else:keys.invoke("squeeze@0")
    step(.733)
    check(a.soda.turns==2,"both cups")
    await button("cross")
    step(6.81)
    check(b.soda and 11 in b.letters,"the girl's note")
    await collected(1)
    await collected(4)
    check(b.freight==[3,2],"salt and lemon")
    if not await transfer("isle"):
        end_trip()
        return
    await button("harbor")
    await button("unload@3")
    check(a.shelves and b.freight==[2],"put salt back")
    await button("grove@2")
    reaching("pick")
    step(3.1)
    await collected(1)
    check(b.freight==[2,0,3],"repack")
    await button("harbor")
    await button("grove@0")
    if not to_stage("helm",37.):
        end_trip()
        return
    step(1.82)
    if not await transfer("sail"):
        end_trip()
        return
    await button("skipper")
    if not to_stage("",90.):
        end_trip()
        return
    step(.683)
    check(b.crates==[2,0,3] and b.freight.is_empty(),"unloaded as ordered")
    await transfer("field")
    check(b.soda and b.cargo_day==2 and b.crates==[2,0,3],"stored")
    print("Re-opened ",reloads," saves across ",presses," touches. Real drawing ",not headless)
    end_trip()
