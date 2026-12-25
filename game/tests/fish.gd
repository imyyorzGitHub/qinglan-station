extends "res://tests/passage.gd"
## A picture at sea ought to preserve the plotted course. Test switches
## in and out of the low angle without steering for the player.
var fish
func swim_for(sec):
    var stages=ceili(sec/dt)
    for j in stages:step(sec/stages)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="fly"
    dt=.047
    headless=DisplayServer.get_name()=="headless"
    for opt in flags:
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    await boot()
    g.touch="touch" in flags
    if "pad" in flags:keys.pad=true
    if "home" in flags:
        v.arrive(g.town.isle.locations.lark)
        step(.618)
        v.board(1)
    else:v.board(0)
    v.skip()
    if "late" in flags:g.land.daylight(.703)
    if "night" in flags:g.land.daylight(.951)
    if "quiet" in flags:g.ui.hide()
    keys.press(KEY_T)
    fish=v.shoal
    for j in ceili(40./dt):
        if fish.focus>=0 or v.stage!="helm":break
        step(dt)
    if not check(fish.focus>=0 and fish.fish.size()>=3,"gliding"):
        end_trip()
        return
    print("First sighting ",sea.center," count ",fish.fish.size()," speed ",sea.speed)
    step(.344)
    check(fish.framing(),"visible in view")
    check(g.prints.where()=="海里的燕子","caption")
    await photo("launch")
    if "watch" in flags:
        for j in 13:
            step(.363)
            await photo("arc"+str(j))
        end_trip()
        return
    var before=sea.center
    if "pad" in flags:keys.gamepad(JOY_BUTTON_RIGHT_STICK,true)
    elif "touch" in flags:await button("fish")
    else:keys.press(KEY_F)
    if not check(fish.close_up,"tracking"):end_trip();return
    var index=fish.track
    step(.366)
    await photo("skim")
    step(.637)
    check(v.stage=="helm" and sea.traveling,"hold course")
    check(fish.track==index and fish.close_up,"same silverwing")
    check(sea.center.distance_to(before)<2.43,"slow motion")
    check(g.prints.where()=="海里的燕子","caption in tracking")
    await photo("profile")
    if "reenter" in flags:
        g.back()
        step(.625)
        check(not fish.close_up and v.stage=="helm" and g.modal=="","leave camera")
        if fish.focus>=0:keys.press(KEY_F)
        step(.996)
    elif "turn" in flags:
        keys.keys[KEY_D]=true
        step(.214)
        check(not fish.close_up and not sea.traveling,"steer away")
        keys.keys.clear()
        keys.press(KEY_T)
    for j in 6:
        step(.81)
        await photo("chase"+str(j))
    step(4.37)
    check(not fish.close_up and v.stage=="helm","automatic return")
    print("Fish ",fish.entered," up and ",fish.diving," down. ",v.stage,"   ",sea.center)
    check(fish.entered>2 and fish.diving==fish.entered and not fish.node.visible,"school returns")
    check(g.prints.where()=="和妈妈出海","back to the boat")
    await photo("settled")
    if to_stage("furl",84.):v.skip()
    check(not fish.node.visible,"fish gone")
    check(g.mode==("field" if "home" in flags else "isle"),"arrived")
    end_trip()
