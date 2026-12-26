extends "res://tests/fountain.gd"
## An evening with Su. Use the brass collars, buy and return the same
## jar, switch the lamps on, sail, then resume the very same soda order.
const Hull=preload("res://actors/marigold.gd")
var visit
var sail
var cash
var baseline
var trail
var recipe_before
var page_before
var serial=0
var glancing=0
var closest=INF
var narrow=INF
func advance(sec):
    super.advance(sec)
    if "dusk" in flags and sail and sail.active:
        var festival=g.fairs.program
        var point=sail.home.position
        var camera=g.lens.cam.position
        for lamp in festival.swarm:
            if not lamp.visible:continue
            var o=lamp.global_position
            glancing+=1
            var d=o.distance_to(camera)
            if d<closest:
                closest=d
                if "trace" in flags:print("Sky lamp ",d," eye ",camera," lamp ",o," scale ",lamp.scale.x)
            narrow=minf(narrow,o.distance_to(point))

func shot(key):
    if not headless and ("all" in flags or key in flags):
        print("PHOTO ",key)
    await snap(key)
func down1(at):
    if headless:s.down(pointer,at,false)
    else:h.down(pointer,at,false,true)
func drag1(at,d):
    if headless:s.dragged(pointer,at)
    else:h.drag(pointer,at,d)
func up1(at,cancel=false):
    if headless:s.up(pointer,at,cancel)
    else:h.up(pointer,at,cancel)
func choose(key,code,button1):
    if use_pad:controller(button1)
    elif real_taps:button("spritz@"+key)
    elif use_touch:h.invoke("spritz@"+key)
    else:h.press(code)
func put(from,to,cancel=false,pause=false):
    serial+=1
    var one=sail.point(Hull.pot(-from-1)+Vector3.UP*.113 if from<0 else Hull.cap(from))
    var two=sail.point(Hull.pot(-to-1)+Vector3.UP*.113 if to<0 else Hull.cap(to))
    if use_touch or cancel or from>=0 or to<0:
        down1(one)
        if not check(s.drag==pointer and visit.picked>=0,["picked",from,one,visit.origin,visit.market.places]):return
        var tail=one
        for j in 8:
            var next=one.lerp(two,(j+1.)/8.)
            drag1(next,next-tail)
            tail=next
            advance(.052)
            if j==6 and pause:await shot("carry"+str(serial))
        check(visit.dest==maxi(-1,to),["intended destination",from,to,visit.dest])
        up1(two,cancel)
        check(s.drag<0 and not visit.target.is_finite(),"clean release")
    elif use_pad:
        for j in 7:
            if visit.focus==to:break
            controller(JOY_BUTTON_DPAD_RIGHT)
        controller(JOY_BUTTON_A)
    else:h.press(KEY_1+to)
    if pause:
        advance(.536)
        await shot("pour"+str(serial))
        advance(.731)
    else:advance(1.35)
    check(loaded() and b.tender==cash and b.cellar==baseline,"separate account")
func day():
    var before=b.save_data()
    before.erase("flowerboat")
    var old=Game.Book.new()
    if not check(old.restore(before) and not old.flowerboat,"old ledger with no parade"):return
    before.flowerboat=true
    check(not old.restore(before),"boat cannot be started early")
    if "morning" in flags:check(b.dawn(),"morning")
    elif "dusk" in flags:
        for k in 4:earn(k)
    var issued=2 if "served" in flags else 3
    for k in issued:Bottle.turn_in(b,k,recipe(k))
    g.sync()
    g.update_hour(true)
    advance(.683)
    if not await route_in():return
    visit=s.pollen
    sail=visit.hull
    if not check(s.phase=="hello","new customer"):return
    advance(1.163)
    await shot("line")
    act()
    advance(.774)
    if issued==2:
        if not check(not visit.available(s),"early notice"):return
        s.replace(recipe(2))
        s.charge()
        s.command("okay")
        for j in 153:
            if s.phase=="served":break
            advance(.079)
        if not check(s.phase=="served" and b.cellar.size()==3,"first receipt"):return
    else:
        s.select(2,10)
        s.select(2,8)
        check(s.past.size()==2,"made a draft")
    advance(1.057)
    if not check(visit.available(s),"offer the evening trip"):return
    page_before=s.phase
    recipe_before=s.q.duplicate()
    trail=s.past.duplicate(true)
    baseline=b.cellar.duplicate(true)
    cash=b.tender
    await shot("counter")
    if use_pad and s.phase=="dial":
        h.pad=true
        var e=InputEventJoypadMotion.new()
        e.axis=JOY_AXIS_TRIGGER_LEFT
        e.axis_value=.81
        e.device=h.joy
        h.controller.motion(e)
        e.axis_value=.0
        h.controller.motion(e)
    else:choose("flowerboat",KEY_G,JOY_BUTTON_DPAD_UP)
    advance(.941)
    if not check(visit.stage=="talk" and s.counter.guest.name=="su","florist aboard"):return
    if "short" in flags:
        choose("skip",KEY_F,JOY_BUTTON_Y)
    else:
        for i in 4:
            advance(.534)
            await shot("tale"+str(i))
            act()
    advance(1.48)
    if not check(visit.stage=="mix" and sail.home.visible,"table set"):return
    await shot("start")
    for i in 6:
        var u=sail.point(Hull.cap(i))
        check(visit.spot_at(u,false)==i,["label hit",i,u])
    await put(-1,2,true)
    if not check(visit.decision==0 and visit.market.count(visit.market.places)==0,"no purchase after cancel"):return
    choose("cast",KEY_SPACE,JOY_BUTTON_Y)
    check(not b.flowerboat and visit.stage=="mix","no lamp oil yet")
    await put(-1,2,false,true)
    await shot("buy")
    check(visit.market.difference(visit.market.places)==-50,"honey loses half")
    await put(2,1,false,true)
    await shot("convert")
    check(visit.market.difference(visit.market.places)==50 and visit.market.places[0]==1,"split without paying twice")
    await put(1,-1)
    await shot("back")
    check(visit.market.count(visit.market.places)==0,"put down")
    choose("undo",KEY_Z,JOY_BUTTON_X)
    advance(1.46)
    check(visit.market.lights(visit.market.places)==1,"undo refund")
    await put(-2,0,false,true)
    check(visit.market.lights(visit.market.places)==2,"pump both")
    await shot("rich")
    await put(-3,3,false,true)
    check(visit.market.count(visit.market.places)==3 and visit.market.lights(visit.market.places)==1,"third jar")
    await shot("third")
    choose("notes",KEY_B,JOY_BUTTON_RIGHT_STICK)
    advance(.644)
    await shot("costs")
    check(visit.stage=="compare" and visit.compare==3,"see three")
    choose("prev",KEY_LEFT,JOY_BUTTON_DPAD_LEFT)
    advance(.344)
    await shot("two")
    check(visit.compare==2,"see two")
    if not use_pad and not use_touch:
        for key in [KEY_0,KEY_4,KEY_KP_0,KEY_KP_2]:
            h.press(key)
            check(visit.compare==[0,4,0,2][[KEY_0,KEY_4,KEY_KP_0,KEY_KP_2].find(key)],"number on the price tag")
    choose("notes",KEY_B,JOY_BUTTON_A)
    advance(.353)
    check(visit.stage=="mix" and visit.market.count(visit.market.places)==3,"kept actual purchases")
    await put(3,-3)
    await shot("prepared")
    choose("cast",KEY_SPACE,JOY_BUTTON_Y)
    advance(.977)
    if not check(b.flowerboat and loaded() and visit.stage=="after","parade is saved"):return
    await shot("lit")
    act()
    advance(1.277)
    await shot("leave")
    act()
    advance(.803)
    if not check(visit.stage=="float" and visit.flotilla.along,"parade underway"):return
    await shot("parade")
    for j in (32 if "journey" in flags else 8):
        advance(.771)
        if j%2==1:
            choose("next",KEY_D,JOY_BUTTON_RIGHT_SHOULDER)
            advance(.433)
        if use_touch:
            down1(Vector2(.224,.617)*g.get_viewport().get_visible_rect().size)
            if not headless:h.up(pointer,Vector2(.224,.617)*g.get_viewport().get_visible_rect().size)
        else:act()
        advance(.179)
        check(visit.flotilla.done==j+1,["paper lantern",j,visit.flotilla.done])
        await shot("flower"+str(j))
    if "again" in flags:
        choose("again",KEY_R,JOY_BUTTON_X)
        advance(.733)
        check(visit.stage=="mix" and not visit.flotilla.along,"moor")
        choose("clear",KEY_R,JOY_BUTTON_LEFT_STICK)
        advance(.383)
        await shot("return")
        check(visit.market.count(visit.market.places)==0,"clear")
        choose("cast",KEY_SPACE,JOY_BUTTON_Y)
        advance(.814)
        check(visit.stage=="float" and b.flowerboat,"sail again with the ready float")
    if "dusk" in flags:
        print("Sky lamps ",glancing," nearest eye ",closest," nearest deck ",narrow)
        check(glancing>100 and closest>=2.1 and narrow>2.36,"clear to the boat")
    h.press(KEY_ESCAPE)
    advance(1.382)
    check(not visit.active and not visit.flotilla.along and not sail.home.visible,"put away")
    check(s.phase==page_before and s.q==recipe_before and s.past==trail and b.cellar==baseline and b.tender==cash,"order intact")
    await shot("kept")
    if s.phase=="dial" and s.q!=s.base:
        h.press(KEY_ESCAPE)
        h.press(KEY_X)
    else:h.press(KEY_ESCAPE)
    advance(.991)
    if not check(g.mode=="field" and b.flowerboat and loaded(),"back on the quay"):return
    check(visit.flotilla.far.visible,"keepsake")
    await shot("harbor")
    if "reload" in flags:
        g.save_game(false)
        var copy=JSON.parse_string(JSON.stringify(g.saved))
        visit=null
        s=null
        sail=null
        st=null
        await enter(copy)
        advance(.762)
        if not check(b.flowerboat and b.cellar==baseline and b.tender==cash,"kept a day later"):return
        check(g.fizz.pollen.flotilla.far.visible,"keepsake on reload")
        await shot("resume")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    use_touch="touch" in flags
    use_pad="pad" in flags
    real_taps=not headless and use_touch and "real" in flags
    prefix="flowerfloat"
    for arg in flags:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
    await enter({})
    a.leave()
    await day()
    g.sound.stop_all()
    await process_frame
    await create_timer(.216).timeout
    print("FLOWERFLOAT ",count," passed, ",errors," failed")
    quit(int(errors>0))
