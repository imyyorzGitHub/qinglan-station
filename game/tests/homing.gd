extends "res://tests/outgoing.gd"
## End-to-end first invitation from either perch via the public input
## surface. Optional detour, pause, abandonment and keyboard-free play.
var w
var first=0
var gone=false
var stop_at=""

func grow():
    for i in 9:b.shell(i)
    g.hero.warp(g.land.at(-8.31,21.08),.24)
    h.garden()
    for row in [[4,-8.42,22.86,.11],[1,-9.72,22.8,.0],[3,-10.91,22.65,.0]]:
        g.yard.select(row[0])
        g.yard.aim=g.land.at(row[1],row[2])
        g.yard.angle=row[3]
        check(g.yard.build(),[row,g.yard.message])
    g.back()
    spend(.516)

func dawn1():
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    shift([1,0,0,1])
    b.mend()
    b.rang=true
    b.home=true
    if "second" in flags:b.dawn()
    if "existing" in flags:
        check(Promise.receive(b,2,true),"first reservation")
        first=2
    g.sync()
    g.hero.warp(g.land.at(-5.41,1.78),.24)
    g.field(.13,.0)
    g.fade=.0
    g.banner_time=.0
    spend(.616)
    if "yard" in flags:grow()
    check(b.restore(b.save_data()),"starting save")
    check(w.available(),"available after tea")

func watch(next_id):
    g.ui.queue_redraw()
    if DisplayServer.get_name()!="headless":
        if not "all" in flags and not next_id in flags:return
        await shot(next_id)
        if "buttons" in flags:print(next_id," ",g.ui.hits)

func reach_stage(id,seconds):
    if bad>4:return false
    var size=ceili(seconds/step)
    var history1=[]
    for j in size:
        if w.phase==id:return true
        if not history1 or history1[-1]!=w.phase:history1.append(w.phase)
        g.advance(step)
    if w.phase==id:return true
    print("Waiting for ",id, " stalled in ",g.mode," ",w.phase," ",w.t," at ",w.part," modal ",g.modal," stages ",history1," position ",g.hero.body.position," current ",g.quest.current," ",g.toast)
    check(false,id)
    return false

func go():
    h.press(KEY_M)
    spend(.413)
    await watch("map")
    if "yard" in flags:
        g.back()
        check(w.boxes()!=0,"private box")
        await watch("box")
        if h.pad:h.gamepad(JOY_BUTTON_LEFT_STICK,true)
        elif g.touch:h.invoke("postal@yard")
        else:h.press(KEY_F)
    elif g.touch or "map" in flags:h.invoke("place@pigeon")
    else:h.press(KEY_7)
    if not reach_stage("welcome",9.):return
    check(g.mode=="post" and not w.received,"public perch")
    spend(.651)
    await watch("coo")
    spend(.916)
    await watch("bird")
    if not w.letterbox:check(g.posthouse.rail.is_visible_in_tree(),"perch visible")
    if "short" in flags:h.press(KEY_E)
    if not reach_stage("choose",7.):return
    spend(.283)
    await watch("desk")

func tap(point,dragged=Vector2.INF):
    h.down(7,point,false,true)
    if dragged!=Vector2.INF:
        h.drag(7,dragged,dragged-point)
        h.up(7,dragged)
    else:h.up(7,point)

func next():
    if g.touch:h.invoke("postal@start")
    elif h.pad:
        h.gamepad(JOY_BUTTON_A,true)
        h.gamepad(JOY_BUTTON_A,false)
    else:h.press(KEY_E)

func cancel_if(name1):
    if stop_at!=name1:return false
    g.back()
    if w.alarm:
        var still=w.t
        spend(.97)
        check(w.t==still,"stopped while choosing")
        await watch("back")
        h.press(KEY_E)
        check(not w.alarm and w.phase==name1,"resume")
        spend(.1)
        g.back()
        h.press(KEY_X)
    gone=true
    check(w.phase=="" and g.mode=="field","leave "+name1)
    check(Promise.pending(b,Promise.date(b))==first,"no commitment")
    check(not g.posthouse.active and not g.posthouse.capsule.visible,"free again")
    return true

func send():
    if await cancel_if("choose"):return
    if g.touch:
        var board=w.desk.box1
        for j in 4:
            var spot=g.lens.cam.unproject_position(board.stocks[j].global_position)
            tap(spot)
            check(w.code==j+1,"tap stamp")
            spend(.4)
        var press=g.lens.cam.unproject_position(board.stocks[code-1].global_position)
        var paper1=g.lens.cam.unproject_position(board.root.to_global(board.PIN))
        if "lift" in flags:
            for j in 2:
                press=g.lens.cam.unproject_position(board.stocks[code-1].global_position)
                paper1=g.lens.cam.unproject_position(board.root.to_global(board.PIN))
                h.down(9,press,false,true)
                var via=press.lerp(paper1,.49)
                h.drag(9,via,via-press)
                spend(.438)
                check(w.carrying and board.case1.visible and not board.stocks[code-1].visible,"lift stock")
                check(g.lens.cam.unproject_position(board.case1.global_position).distance_to(via)<12.,"following")
                if j==0:
                    await watch("carry")
                    h.up(9,via,true)
                    spend(.618)
                    check(w.phase=="choose" and not w.carrying and board.stocks[code-1].visible,"put it back")
                else:
                    h.drag(9,paper1,paper1-via)
                    spend(.287)
                    await watch("carry2")
                    var at=board.case1.position
                    h.up(9,paper1)
                    check(board.release==at and w.part==1.,"continue")
                    spend(.148)
                    await watch("down")
        else:tap(press,paper1)
    else:
        if h.pad:
            for j in 4:
                if w.code==code:break
                h.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
        else:h.press(KEY_1+code-1)
        spend(.436)
        await watch("stock")
        next()
    check(w.code==code and w.phase=="stamp","selected")
    spend(.768)
    await watch("stick")
    if not reach_stage("write",5.):return
    spend(.581)
    check(w.progress()<=.1,"waiting for the writer")
    await watch("pen")
    if g.touch:
        h.down(4,Vector2(404.,422.),false,true)
        for j in 17:
            var v=Vector2(18.,14.*cos(j*.64))
            h.drag(4,Vector2(404.+j*18.,422.)+v,v)
            g.advance(step)
        h.up(4,Vector2(711.,466.))
    else:
        h.keys[KEY_SPACE]=true
        spend(1.54)
        h.keys.erase(KEY_SPACE)
    check(w.progress()>.063,"moving lead")
    await watch("ink")
    if await cancel_if("write"):return
    next()
    next()
    if not reach_stage("written",15.):return
    spend(.31)
    await watch("letter")
    if "again" in flags:
        check(w.phase=="written","first signature")
        if h.pad:h.gamepad(JOY_BUTTON_Y,true)
        elif g.touch:h.invoke("postal@undo")
        else:h.press(KEY_Z)
        check(w.phase=="choose","write again")
        spend(.4)
        check(w.desk.box1.stocks[code-1].visible,"stock returned")
        flags.erase("again")
        await send()
        return
    if g.touch:tap(Vector2(364.,617.),Vector2(475.,392.))
    else:next()
    spend(1.123)
    await watch("fold1")
    if await cancel_if("fold"):return
    spend(1.713)
    await watch("fold2")
    if not reach_stage("summon",12.):return
    spend(.687)
    await watch("call")
    if not reach_stage("hello",3.):return
    spend(.893)
    await watch("perch")
    if g.touch:tap(Vector2(717.,426.))
    elif h.pad:h.gamepad(JOY_BUTTON_LEFT_SHOULDER,true)
    else:h.press(KEY_C)
    spend(.736)
    check(w.nuzzle>.0,"nuzzle")
    await watch("pet")
    if await cancel_if("hello"):return
    spend(1.394)
    next()
    spend(1.047)
    await watch("clasp")
    if not reach_stage("launch",3.):return
    spend(.307)
    await watch("rise")
    spend(.48)
    await watch("sky")
    if not reach_stage("fly",4.):return
    spend(.39)
    await watch("start")
    check(g.posthouse.insert.visible and not w.desk.page.node.visible,"loaded")
    if await cancel_if("fly"):return
    var road=w.road
    if h.pad:h.gamepad(JOY_BUTTON_LEFT_STICK,true)
    else:h.invoke("postal@still")
    check(w.spin.pause,"still frame")
    var keep=road.position
    for j in 4:
        if h.pad:h.gamepad(JOY_BUTTON_RIGHT_STICK,true)
        else:h.invoke("postal@camera")
        spend(.731)
        await watch("angle"+str(j+1))
    check(keep==road.position,"stops")
    h.press(KEY_R)
    if g.touch:
        h.down(7,Vector2(121.,538.),false,true)
        var yaw=road.heading
        h.drag(7,Vector2(187.,551.),Vector2(66.,13.))
        spend(.43)
        check(absf(angle_difference(yaw,road.heading))>.078,"steer")
        h.up(7,Vector2(187.,551.))
    var coast="coast" in flags
    if h.pad:h.gamepad(JOY_BUTTON_Y if coast else JOY_BUTTON_LEFT_SHOULDER,true)
    elif g.touch:h.invoke("postal@home" if coast else "postal@wind")
    else:h.press(KEY_T if coast else KEY_V)
    spend(.663)
    await watch("trip")
    var sight=false
    for j in ceili(28./step):
        if w.phase!="fly":break
        g.advance(step)
        if not sight and road.stamp:
            sight=true
            await watch("gust")
            spend(2.372)
            await watch("escorts")
    check(coast or sight,"find the stamped place")
    if w.phase!="dive":
        check(false,"autopilot reaches the office")
        return
    if await cancel_if("dive"):return
    spend(w.scene.path.start_run+.3)
    await watch("villa")
    if not reach_stage("receive",6.):return
    spend(.642)
    await watch("pu")
    if not reach_stage("read",7.):return
    spend(3.276)
    await watch("read")
    if await cancel_if("read"):return
    check(Promise.pending(b,Promise.date(b))==first,"not yet booked")
    spend(2.317)
    await watch("surprise")
    check(w.received and Promise.pending(b,Promise.date(b))==code,"the correct order")
    check(coast or b.windmarks[code-1]==b.day,"pin")
    check(b.restore(b.save_data()),"post receipt")
    spend(2.3)
    await watch("date")
    spend(2.883)
    await watch("end")
    next()
    check(g.mode=="field" and w.phase=="" and not g.posthouse.active,"back home")
    check(not g.crowd.people.pu.strolling,"pu free")
    check(not g.posthouse.capsule.visible,"ring empty")
    spend(.686)
    await watch("home")
    h.press(KEY_B)
    h.press(KEY_V)
    spend(.347)
    check(g.page==3 and g.ui.postage_index+1==code,"find pending order")
    await watch("book")
    g.back()
    check(not g.crowd.people.pu.visiting,"walk released")
    print("Delivered ",code," wind ",road.stamp," duration ",road.time,"s. Next bake ",b.postbook," wind dates ",b.windmarks)

func exhibit():
    h.press(KEY_M)
    h.invoke("place@postoffice")
    if not reach_stage("wall",30.):return
    spend(.73)
    await watch("wall")
    h.press(KEY_1+code-1)
    spend(1.726)
    check(not w.survey and w.wall_index==code-1,"see pin")
    await watch("pin")
    h.press(KEY_V)
    check(g.modal=="ledger" and g.page==3,"see book")
    g.back()
    g.back()
    check(g.mode=="field","leave wall")

func run():
    flags=OS.get_cmdline_user_args()
    prefix="postman"
    step=.065
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("code="):code=int(option.substr(5))
        if option.begins_with("stop="):stop_at=option.substr(5)
        if option.begins_with("fps="):step=1./float(option.substr(4))
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    h=g.hands
    b=g.book
    w=g.homing
    f.skip()
    g.touch="touch" in flags
    h.pad="pad" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    dawn1()
    await go()
    if not bad:await send()
    if not bad and not gone and "wall" in flags:await exhibit()
    if not bad and not gone and "sell" in flags:
        check(b.phase==b.CLOSED,"night before")
        await make()
        if not bad:await sales()
    print("Invitation ",code," ",calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
