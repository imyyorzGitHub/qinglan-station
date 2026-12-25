extends "res://tests/supper.gd"
## Ride from the shop to real mailboxes on the terrain. Reload during
## flight, at the kerb, in the saddle, in the middle of a round, after
## the last parcel and after parking. Never simulate a second payday.
const Sheet=preload("res://systems/round_sheet.gd")
var bike
var due
var purse
var delta=.075
var total_trip=0.
var ticks=0
func scene():
    await enter({})
    a.leave()
    for j in range(1,today):earn(j%5)
    b.cat_friend=not "solo" in flags
    check(b.restore_line(),"repair")
    if "print" in flags:b.emblem=[[0,0,5,0,256,256],[0,3,2,5,352,375]]
    arrangement=Pass.all(today).choices[0]
    check(Pass.board(b,arrangement),"reserve tasting")
    for i in 6:
        if arrangement[i]:check(Pass.punch(b,i,arrangement[i]),"punch")
    check(Pass.confirm(b),"order")
    due=Pass.ordered(b)
    purse=b.tender+Pass.credit(b)
    g.sync()
    g.start_day()
    advance(2.153)
    bike=g.milk
    check(g.mode=="field" and b.day==today+1 and bike.offered(),"next morning")
    check(Sheet.total(b)==due and b.tender==purse and Sheet.open(b) and loaded(),"order paid")
    check(bike.vehicle.bags.size()==Sheet.remaining(b),"serving every passenger")
    print("OUT ",b.day," packages ",b.run_sheet," bells ",b.doorbells," park ",bike.where()," clearance ",bike.leave_room())
    await snap("day")
    advance(2.35)
    await snap("borrow")
func reload_saddle():
    var saved=b.run_sheet.duplicate(true)
    var loc=bike.where()
    g.save_game(false)
    if not check(loaded(),"legal on bicycle"):return false
    await enter(JSON.parse_string(JSON.stringify(g.saved)))
    bike=g.milk
    if not check(bike.ready() and bike.where().distance_to(loc)<.13 and b.run_sheet==saved,"restore bicycle"):return false
    return check(bike.vehicle.bags.size()==Sheet.remaining(b),"restore rack")
func seat(show=false):
    if use_touch or use_pad:
        h.press(KEY_M)
        advance(.41)
        await snap("map")
        if use_pad:controller(JOY_BUTTON_Y)
        elif real_taps:button("cycle")
        else:h.invoke("cycle")
    else:h.press(KEY_Y)
    for i in 193:
        if not g.hero.moving_to:break
        g.advance(delta)
    if not check(g.mode=="cycle" and bike.phase=="mount","get on bicycle"):return false
    if show:
        advance(.381)
        await snap("swing")
        advance(.447)
        await snap("straddle")
    advance(1.583)
    if not check(bike.ready(),"riding"):return false
    advance(.749)
    check(bike.sign.is_empty() and bike.hero.body.terrain==null,"bicycle collision released")
    if show:await snap("start")
    return true
func action(command,k,p):
    if use_pad:controller(p)
    elif real_taps:
        await snap("buttons")
        button("rider@"+command)
    elif use_touch:h.invoke("rider@"+command)
    else:h.press(k)
func ring():
    await action("ring",KEY_SPACE,JOY_BUTTON_X)
func guide():
    await action("guide",KEY_T,JOY_BUTTON_Y)
func deliver(n):
    var road=bike.road
    var who=bike.focus
    var old=Sheet.remaining(b)
    await guide()
    if not check(road.waiting or bike.parcels.active(),"assist "+str(who)):return false
    var t=.0
    var glance=true
    var passby=true
    while road.waiting and t<31.:
        g.advance(delta)
        t+=delta
        if t>2.39 and glance:
            glance=false
            await snap("street"+str(n))
        if road.far()<5.81 and passby:
            passby=false
            await snap("to"+str(who))
    total_trip+=t
    print("AT ",who," after ",t," s, ",bike.where()," dist ",road.distance(who)," stuck ",road.trouble)
    if not check(bike.reachable()==who and not road.trouble and t<31.,"guided to front door"):return false
    advance(.729)
    await snap("here"+str(who))
    if not bike.parcels.active():await ring()
    advance(.364)
    if not check(bike.parcels.active() and bike.parcels.spot==who and Sheet.remaining(b)==old,"bell"):return false
    if n==0 and "reload" in flags:
        if not await reload_saddle():return false
        if not check(not bike.parcels.active() and Sheet.remaining(b)==old,"undelivered on reload"):return false
        await ring()
        advance(.364)
    advance(.379)
    await snap("sail"+str(who))
    advance(.466)
    await snap("flag"+str(who))
    advance(1.243)
    if not check(not bike.parcels.active() and Sheet.remaining(b)==old-1 and b.tender==purse,"received"):return false
    check(b.doorbells&(1<<who) and (b.run_sheet[1]&(1<<who)) and bike.vehicle.numbers.find(who)==-1,"punched")
    check(loaded(),"after delivery")
    await snap("drop"+str(who))
    if n==0 and "reload" in flags:
        if not await reload_saddle():return false
        if not check(bike.carrying==b.cat_friend,"passenger"):return false
        await snap("back")
        if g.rain.season:
            var umbrella=g.rain.canopies.gu
            var initial=umbrella.transform
            var eye=g.lens.cam.global_position
            var aim=g.hero.body.position+Vector3.UP*1.51
            umbrella.basis=Basis(Vector3.RIGHT,.27).scaled(Vector3.ONE*1.16)
            umbrella.global_position=eye.lerp(aim,.331)-umbrella.basis.y*.789+g.lens.cam.basis.x*.981
            check(g.rain.covers_lens(umbrella,eye,aim),"tilted umbrella edge")
            umbrella.global_position+=g.lens.cam.basis.x
            check(not g.rain.covers_lens(umbrella,eye,aim),"clear umbrella")
            umbrella.global_position=aim+(aim-eye)*.71-Vector3.UP*.764
            check(not g.rain.covers_lens(umbrella,eye,aim),"keep background")
            umbrella.transform=initial
        check(bike.parcels.lots[who].visible and bike.parcels.flags[who].rotation.z<-.46,"delivery survives")
        await snap("reload")
    return true
func park_here():
    await action("leave",KEY_E,JOY_BUTTON_A)
    advance(1.022)
    await snap("stand")
    advance(2.233)
    await snap("onfoot")
    print("OFF ",g.mode," ",bike.phase," ",bike.label," spot ",bike.where()," rider ",g.hero.body.position)
    if not check(g.mode=="field" and bike.offered() and not bike.carrying and not bike.sign.is_empty(),"park"):return false
    check(g.hero.body.terrain==g.nav and not g.hero.body.seated and g.nav.navigable(g.hero.body.position,.249),"feet")
    return check(b.wheels and not b.wheels[3] and loaded(),"save after parking")
func journey():
    await scene()
    if not await seat(true):return
    if "free" in flags:
        await manual()
        await park_here()
        return
    var n=0
    while n<4 and Sheet.open(b):
        if not await deliver(n):return
        if n==0 and "split" in flags:
            if not await park_here():return
            if "reload" in flags:
                g.save_game(false)
                await enter(JSON.parse_string(JSON.stringify(g.saved)))
                bike=g.milk
                if not check(g.mode=="field" and bike.offered() and bike.vehicle.bags.size()==Sheet.remaining(b),"restore parked"):return
                advance(.437)
            if not await seat():return
            await snap("kitten")
        if n==0 and "lend" in flags:
            await action("entrust",KEY_X,JOY_BUTTON_DPAD_LEFT)
            advance(.411)
            await snap("request")
            check(bike.answer and Sheet.open(b),"ask Pu")
            h.press(KEY_ESCAPE)
            check(not bike.answer and Sheet.open(b),"cancel Pu")
            await action("entrust",KEY_X,JOY_BUTTON_DPAD_LEFT)
            await action("entrust",KEY_E,JOY_BUTTON_A)
            advance(.271)
            check(b.run_sheet[2] and b.tender==purse and bike.vehicle.bags.is_empty(),"thank Pu")
            break
        n+=1
    check(not Sheet.open(b) and loaded() and bike.focus==6,"empty")
    if "reload" in flags and not await reload_saddle():return
    if bike.road.distance(6)>3.:
        await guide()
        for j in 450:
            if not bike.road.waiting:break
            g.advance(delta)
        check(bike.road.distance(6)<3.66,"home")
    advance(.71)
    await snap("home")
    if not await park_here():return
    h.press(KEY_B)
    h.press(KEY_J)
    check(g.modal=="breakfast" and b.bags==due and b.tender==purse,"order book")
    h.press(KEY_ESCAPE)
    h.press(KEY_ESCAPE)
    h.press(KEY_T)
    advance(1.877)
    check(g.mode!="cycle" and (g.hero.moving_to or g.hero.body.position.distance_to(bike.where())>1.73),"main story continues")
    print("FINISH ",total_trip," s feet ",bike.driver.foot_error," hands ",bike.driver.hand_error)
func manual():
    var entry=bike.where()
    h.keys[KEY_SHIFT]=true
    h.keys[KEY_W]=true
    advance(.874)
    check(bike.rolling.speed>2.41 and bike.where().distance_to(entry)>.864,"pedal")
    await snap("go")
    h.keys[KEY_A]=true
    var a0=bike.rolling.yaw
    advance(.533)
    await snap("turn")
    check(absf(angle_difference(bike.rolling.yaw,a0))>.131,"steer")
    h.keys.erase(KEY_A)
    h.keys.erase(KEY_W)
    advance(.463)
    await snap("coast")
    h.keys[KEY_S]=true
    advance(.672)
    check(bike.rolling.speed<.164,"brake")
    h.keys.clear()
    advance(.538)
    for j in 4:
        h.press(KEY_V)
        advance(1.63)
        await snap("view"+str(j))
    h.press(KEY_T)
    advance(.61)
    h.keys[KEY_W]=true
    advance(.63)
    h.keys.clear()
    check(not bike.road.waiting,"cancel assist")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="cycle"
    for s in flags:
        if s.begins_with("day="):today=int(s.substr(4))
        if s.begins_with("prefix="):prefix=s.substr(7)
        if s.begins_with("fps="):delta=1./int(s.substr(4))
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=use_touch and not headless and "real" in flags
    await journey()
    print("BICYCLE ",count," passed ",errors," failed")
    g.sound.stop_all()
    quit(1 if errors else 0)
