extends "res://tests/fountain.gd"
## Order four, seen from the same low counter at the harbour. A reversal,
## a cancelled drag, a short ration and undo must leave the order intact.
const Handle=preload("res://actors/confluence.gd")
var dial
var arm

func select_key(code,pad_key,id):
    if real_taps:button("spritz@"+id)
    elif use_touch:h.invoke("spritz@"+id)
    elif use_pad:controller(pad_key)
    else:h.press(code)

func record(id,seconds=.0):
    if seconds>0:advance(seconds)
    await snap(id)

func start():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="effort/lever"
    for k in flags:
        if k.begins_with("prefix="):prefix=k.substr(7)
    use_touch="touch" in flags
    use_pad="pad" in flags
    real_taps=not headless and use_touch and "real" in flags
    await enter({})
    a.leave()
    if "morning" in flags:check(b.dawn(),"morning")
    for k in 3:Bottle.turn_in(b,k,recipe(k))
    g.sync()
    step(.827)
    if not await route_in():return false
    await record("customer",1.68)
    act()
    await record("dial",.774)
    select_key(KEY_F,JOY_BUTTON_RIGHT_STICK,"balance")
    if not check(s.phase=="balance","open drawer"):return false
    dial=s.balance.link
    arm=s.balance.frame
    await record("half",.287)
    await record("grip",.743)
    print("On table ",s.q," ",dial.sides," ",dial.loose," main ",s.bill())
    return true

func journey():
    if not await start():return
    var row=s.q.duplicate()
    check(row==[40,0,0,20],"previous flavour")
    check(dial.notch==2 and dial.loose==2,"spare honey")
    select_key(KEY_D,JOY_BUTTON_DPAD_RIGHT,"right")
    await record("move",.167)
    await record("pour",.198)
    await record("land",.219)
    await record("chosen",.592)
    check(s.q==[60,0,0,10] and s.bill()==3750,"borrow a single scoop")
    check(arm.places[0].size()==4 and arm.places[1].size()==4,"exactly four tokens")
    select_key(KEY_A,JOY_BUTTON_DPAD_LEFT,"left")
    await record("backwards",.412)
    await record("reset",.517)
    check(s.q==row and s.bill()==3500,"same order")
    select_key(KEY_S,JOY_BUTTON_DPAD_DOWN,"forward")
    await record("small",.816)
    select_key(KEY_S,JOY_BUTTON_DPAD_DOWN,"forward")
    await record("combine",.896)
    select_key(KEY_S,JOY_BUTTON_DPAD_DOWN,"forward")
    await record("new",.936)
    await gesture(row)
    if "series" in flags:await continue_on()

func run():
    await journey()
    await process_frame
    g.sound.stop_all()
    await create_timer(.157).timeout
    print("TELEGRAPH ",count," passed, ",errors," failed")
    quit(int(errors>0))

func touch_start(p):
    if headless:s.down(pointer,p,false)
    else:h.down(pointer,p,false,true)
    return check(s.drag==pointer,"take hold")

func touch_end(p,abort=false):
    if headless:s.up(pointer,p,abort)
    else:h.up(pointer,p,abort)
    advance(.231)
    return check(s.drag<0 and arm.picked<0,"let go")

func pull_to(n,should_cancel=false):
    var point=pos(arm.drawer.to_global(arm.HINGE+arm.GRIP))
    var end=point+Vector2(g.ui.width()*.091*n,0.)
    if not touch_start(point):return
    check(arm.picked==2,"lever, not the tray")
    for i in 5:
        var next=point.lerp(end,(i+1.)/5.)
        if headless:s.dragged(pointer,next)
        else:h.drag(pointer,next,(end-point)/5.)
        advance(.063)
    check(absf(arm.magnet)>.62 and signf(arm.magnet)==signf(n),"picked direction")
    await snap("hold" if should_cancel else "pull")
    touch_end(end,should_cancel)

func gesture(row):
    var credit=b.tender
    check(dial.notch==1 and dial.loose==0,"new recipe")
    select_key(KEY_W,JOY_BUTTON_DPAD_UP,"rewind")
    await record("both",.584)
    check(dial.notch==0,"previous group")
    select_key(KEY_1,JOY_BUTTON_LEFT_SHOULDER,"lemon")
    await record("bright",.563)
    check(dial.loose==3,"either spare")
    select_key(KEY_2,JOY_BUTTON_RIGHT_SHOULDER,"honey")
    await record("nectar",.493)
    check(dial.loose==1,"honey bottled")
    for id in 2:
        select_key(KEY_W,JOY_BUTTON_DPAD_UP,"rewind")
        await record("last"+str(id),.527)
    check(dial.notch==2 and dial.loose==2,"back to surplus")
    var hands=s.past.size()
    await pull_to(1,true)
    check(row==s.q and hands==s.past.size(),"aborted")
    advance(.627)
    await pull_to(1)
    await record("tipped",.653)
    check(s.q==[60,0,0,10] and s.bill()==3750,"dragged")
    select_key(KEY_D,JOY_BUTTON_DPAD_RIGHT,"right")
    await record("short",.294)
    check(s.q==[60,0,0,10] and s.wake>.0 and s.past.size()==hands+1,"blocked without honey")
    select_key(KEY_Z,JOY_BUTTON_X,"undo")
    await record("undo",.682)
    check(row==s.q and hands==s.past.size(),"undo one step")
    select_key(KEY_R,JOY_BUTTON_Y,"measure")
    await record("cup",.595)
    check(dial.unit==1,"smaller serving")
    var p=pos(arm.pans[1].to_global(Vector3.UP*.113))
    if touch_start(p):touch_end(p)
    await record("tenth",.773)
    check(s.q==[42,0,0,19] and s.bill()==3525,"tenths")
    check(s.art.digits[3].text=="1.9","extra decimal")
    check(b.tender==credit and b.cellar.size()==3,"unbilled")
    if "cancel" in flags:
        p=pos(arm.drawer.to_global(arm.HINGE+arm.GRIP))
        if touch_start(p):
            h.reset_press()
            check(s.drag<0 and arm.picked<0,"pause release")
        g.fizz.reset()
        check(not arm.drawer.visible and s.drag<0,"no floating arms on restart")
        return
    select_key(KEY_E,JOY_BUTTON_A,"okay")
    await record("lettinggo",.127)
    await record("halfback",.081)
    await record("again",.476)
    check(s.phase=="dial" and not arm.drawer.visible and b.tender==credit,"counter")
    select_key(KEY_Z,JOY_BUTTON_X,"undo")
    await record("older",.645)
    check(s.q==row,"undo across views")
    select_key(KEY_F,JOY_BUTTON_RIGHT_STICK,"balance")
    await record("return",.915)
    select_key(KEY_D,JOY_BUTTON_DPAD_RIGHT,"right")
    await record("prime",.793)
    h.press(KEY_ESCAPE)
    await record("check",.463)
    if not check(s.phase=="dial" and s.q==[60,0,0,10] and not arm.drawer.visible,"escape to counter"):return
    act()
    await record("flask",.996)
    if not check(s.phase=="charge","ready"):return
    act()
    advance(1.568)
    check(b.cellar.size()==4 and b.cellar[3]==[60,0,0,10] and loaded(),"signed exactly")
    advance(7.752)
    await record("served",.688)
    check(s.phase=="served","the customer returns")

func continue_on():
    if not check(s.phase=="served","serve before moving on"):return
    for k in [4,5,6]:
        act()
        await record("order"+str(k),.957)
        act()
        await record("dials"+str(k),.575)
        select_key(KEY_F,JOY_BUTTON_RIGHT_STICK,"balance")
        await record("open"+str(k),.929)
        if not check(s.phase=="balance","open order"):return
        if k==4:
            for j in 3:
                select_key(KEY_A,JOY_BUTTON_DPAD_LEFT,"left")
                await record("dawn"+str(j),.536)
        elif k==6:
            for j in 4:
                select_key(KEY_D,JOY_BUTTON_DPAD_RIGHT,"right")
                await record("end"+str(j),.617)
        check(s.q==recipe(k) and s.bill()==Bottle.pay(k,recipe(k)),"changed prices")
        select_key(KEY_E,JOY_BUTTON_A,"okay")
        await record("return"+str(k),.571)
        act()
        await record("press"+str(k),.928)
        act()
        advance(8.911)
        await record("sale"+str(k),.937)
        check(b.cellar[k]==recipe(k) and loaded(),"sale "+str(k))
    act()
    advance(.91)
    check(g.mode=="field" and g.hero.body.visible and not arm.drawer.visible,"street")
