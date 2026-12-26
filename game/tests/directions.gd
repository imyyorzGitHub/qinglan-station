extends SceneTree
## Follow real UI hit rectangles as a graph. Every choice has to be
## reachable using four directions, even on the two-column settings page.
const Game=preload("res://main.gd")
var g
var h
var ui
var joy
var prefix=""
var no_pixels=false
var count=0
var fail=0
var views=0
var flags=[]
var missed=[]
func _initialize():call_deferred("run")
func check(ok,why):
    count+=1
    if ok:return true
    fail+=1
    if fail<20:printerr("FAIL ",why," ",g.mode," ",g.modal," ",h.tab)
    return false

func button(id):
    var ev=InputEventJoypadButton.new()
    ev.device=14
    ev.button_index=id
    for down in [true,false]:
        ev.pressed=down
        h.read(ev)
func tilt(v):
    var ev=InputEventJoypadMotion.new()
    ev.device=14
    ev.axis=JOY_AXIS_LEFT_X
    ev.axis_value=v.x
    h.read(ev)
    ev.axis=JOY_AXIS_LEFT_Y
    ev.axis_value=v.y
    h.read(ev)
    g.advance(.031)
func keyboard(key):
    var ev=InputEventKey.new()
    ev.keycode=key
    for down in [true,false]:
        ev.pressed=down
        h.read(ev)
func reachable(start):
    var parent={}
    parent[start]=""
    var tree=[start]
    while tree:
        var at=tree.pop_front()
        for dir in joy.DIRS:
            var target=ui.across(at,dir)
            if target and target not in parent:
                parent[target]=at
                tree.append(target)
    return parent.keys()
func draw(label,links=true):
    ui.appear=1.
    ui.queue_redraw()
    for i in 2:await process_frame
    if not no_pixels:
        await RenderingServer.frame_post_draw
        if prefix:
            check(root.get_texture().get_image().save_png("res://../build/%s-%s.png"%[prefix,label])==OK,"picture")
    views+=1
    if not check(ui.hits.size()>0 and ui.drawn_page==g.modal,"draw "+label):return
    if "keys" in flags:print(label," ",ui.available())
    var bounds=Rect2(.0,.0,ui.width(),ui.height())
    for entry in ui.hits:
        var spot=entry[0].get_center()
        check(ui.hit_at(spot)==entry[1],"overlap "+entry[1])
        check(bounds.has_point(spot),"bounds "+entry[1])
    if not links:return
    var choices=ui.available()
    for start in choices:
        var found=reachable(start)
        if found.size()!=choices.size() and missed.size()<8:
            var missing=choices.filter(func(id):return id not in found)
            print("ISOLATED ",label," ",start," -> ",missing)
            missed.append([start,missing])
        check(found.size()==choices.size(),"unreachable from "+start+" "+label)

func run():
    flags=OS.get_cmdline_user_args()
    for flag in flags:
        if flag.begins_with("prefix="):prefix=flag.substr(7)
    no_pixels=DisplayServer.get_name()=="headless"
    Engine.time_scale=.000001
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.preview_quality=1
    root.add_child(g)
    await g.booted
    ui=g.ui
    h=g.hands
    joy=h.controller
    joy.trial=true
    g.prefs.large="large" in flags
    for j in 16:g.advance(.05)
    button(JOY_BUTTON_DPAD_UP)
    await draw("welcome")
    g.saved={"day":5}
    await draw("resume")
    g.saved.clear()
    g.play()
    g.film.skip()
    for j in 17:g.advance(.063)
    button(JOY_BUTTON_START)
    await draw("pause")
    check(g.modal=="pause" and h.tab=="back","initial choice")
    button(JOY_BUTTON_DPAD_DOWN)
    check(h.tab=="options","pause down")
    button(JOY_BUTTON_DPAD_RIGHT)
    check(h.tab=="help","horizontal pair")
    button(JOY_BUTTON_A)
    check(g.modal=="help","help panel")
    await draw("help")
    button(JOY_BUTTON_B)
    check(g.modal=="pause" and h.tab=="help","pause memory")
    await draw("pause2",false)
    button(JOY_BUTTON_DPAD_LEFT)
    button(JOY_BUTTON_A)
    check(g.modal=="options" and h.tab=="setting@music","open")
    await draw("settings")
    var before=g.prefs.music
    button(JOY_BUTTON_LEFT_SHOULDER)
    check(h.tab=="decrease@music" and g.prefs.music<before,"left")
    button(JOY_BUTTON_A)
    check(h.tab=="decrease@music" and g.prefs.music<=.668,"stay")
    button(JOY_BUTTON_RIGHT_SHOULDER)
    check(h.tab=="setting@music","right")
    tilt(Vector2(0.,.34))
    check(h.tab=="setting@music","slack")
    tilt(Vector2(0.,.81))
    check(h.tab=="setting@effects","adjacent")
    for i in 3:g.advance(.097)
    check(h.tab=="setting@effects","hold delay")
    for i in 2:g.advance(.084)
    check(h.tab=="setting@dialogue","repeat")
    tilt(Vector2.ZERO)
    for i in 3:button(JOY_BUTTON_DPAD_DOWN)
    check(h.tab=="setting@rumble","rumble")
    button(JOY_BUTTON_A)
    check(joy.trace.size()==1,"taste")
    for i in 9:button(JOY_BUTTON_LEFT_SHOULDER)
    check(joy.motor<0 and is_zero_approx(g.prefs.rumble),"off")
    await draw("silent",false)
    button(JOY_BUTTON_DPAD_DOWN)
    button(JOY_BUTTON_RIGHT_SHOULDER)
    check(g.prefs.deadzone>.171 and h.tab=="setting@deadzone","deadzone")
    check(joy.stick(Vector2(.16,.0),g.prefs.deadzone)==Vector2.ZERO,"neutral")
    check(joy.stick(Vector2(.16,1.),g.prefs.deadzone).is_normalized(),"full")
    await draw("neutral",false)
    button(JOY_BUTTON_DPAD_RIGHT)
    check(h.tab=="setting@invert","switches")
    keyboard(KEY_UP)
    check(h.tab=="setting@reduced","keyboard")
    keyboard(KEY_ENTER)
    check(g.prefs.reduced and h.tab=="setting@reduced","keyboard stays")
    button(JOY_BUTTON_START)
    check(g.modal=="pause" and h.tab=="options","return options")
    button(JOY_BUTTON_B)
    check(g.modal=="" and h.tab=="","no action leaks")
    for page in ["finish","reset","sleep"]:
        g.panel(page)
        await draw(page)
        g.back()
    print("DIRS ",views," pages ",count," checks ",fail," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(fail!=0))
