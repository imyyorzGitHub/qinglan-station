extends "res://tests/itinerary.gd"
## Both directions of a real swipe, including a cancelled one. Verify
## the same selection after a pad press, a quick key and a text resize.
var table
func run():
    opt=OS.get_cmdline_user_args()
    prefix="gallery/reverse"
    for f in opt:
        if f.begins_with("prefix="):prefix=f.substr(7)
    art=DisplayServer.get_name()!="headless"
    if not art:root.size=Vector2i(1440,810)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    b=g.book
    h=g.hands
    table=g.trips
    dt=1./60.
    g.prefs.large="large" in opt
    g.prefs.reduced="reduced" in opt
    g.touch="touch" in opt
    h.pad="pad" in opt
    spend(1.4)
    await test()
    if failed:return
    g.sound.stop_all()
    print("PASS flip ",checks," checks, ",opt)
    quit()
func show(label,seconds):
    if failed:return
    spend(seconds)
    if not label or not ("all" in opt or label in opt or ("touch" in opt and label in ["before","tally"])):return
    await snap(label)
func drag(p,q,abort=false):
    var touch=InputEventScreenTouch.new()
    touch.index=1
    touch.position=p
    touch.pressed=true
    h.read(touch)
    var slide=InputEventScreenDrag.new()
    slide.index=1
    slide.position=q
    slide.relative=q-p
    h.read(slide)
    touch.position=q
    touch.pressed=false
    touch.canceled=abort
    h.read(touch)
func icon(id):
    # Require a real hit rectangle when drawing is available.
    if not art:h.invoke(id);return
    for hit in g.ui.hits:
        if hit[1]==id:
            var p=hit[0].get_center()
            if not check(g.ui.hit_at(p)==id,"reachable "+id):return
            drag(p,p)
            return
    check(false,"missing "+id)
func test():
    if not check(table.STOPS.size()==18 and table.DAYS.size()==table.ALL.size(),"captions"):return
    for i in table.ALL.size():
        var k=table.ALL[i]
        if not check(table.DAYS[i]==table.record(k).day and table.view(i),"picture and day "+k):return
    h.press(KEY_T)
    if not check(table.pick==0 and g.modal==table.BOARD,"front"):return
    await show("cover",.465)
    h.press(KEY_8)
    await show("before",.292)
    if "pad" in opt:
        h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
        h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,false)
    elif "touch" in opt:icon("nextleaf")
    else:h.press(KEY_V)
    if not check(table.pick==16 and table.previous==7 and table.offset()==9,"paired stop"):return
    await show("fold",.131)
    if not check((table.progress()==1.)==g.prefs.reduced,"motion preference"):return
    await show("turn",.107)
    await show("press",.108)
    await show("letters",.31)
    if not check(table.progress()==1. and table.open_page()==1,"reverse"):return
    h.press(KEY_9)
    await show("door",.211)
    if not check(table.pick==17,"last row"):return
    h.press(KEY_DOWN)
    if not check(table.pick==9,"end to start"):return
    h.press(KEY_UP)
    if not check(table.pick==17,"start to end"):return
    if "long" in opt:
        for i in 9:
            h.press(KEY_1+i)
            if not check(table.pick==9+i,"shortcuts"):return
            await show("stop"+str(i+10),.312)
    var p=g.ui.get_viewport().get_visible_rect().size*.5+Vector2(-219.,-96.)
    drag(p,p+Vector2.RIGHT*94.,true)
    if not check(table.pick==17,"cancel"):return
    drag(p,p+Vector2(91.,-226.))
    if not check(table.pick==17,"vertical gesture"):return
    drag(p,p+Vector2.RIGHT*237.)
    if not check(table.pick==8 and table.previous==17,"reverse swipe"):return
    await show("homeward",.17)
    drag(p,p-Vector2.RIGHT*211.)
    if not check(table.pick==17 and table.previous==8,"turn mid-animation"):return
    # Input can change the destination during a flip, even at low fps.
    h.press(KEY_6)
    if not check(table.pick==14 and table.progress()==1.,"instant choice"):return
    await show("tally",.317)
    if art and not ("all" in opt or "touch" in opt or "tally" in opt):await snap("tally")
    icon("stop@16")
    if not check(table.pick==16,"last invitation"):return
    h.press(KEY_ESCAPE)
    if not check(g.mode=="title" and g.modal=="" and table.live==-1,"back to title"):return
    h.press(KEY_T)
    if not check(table.pick==0 and table.progress()==1.,"fresh start"):return
    h.press(KEY_V)
    h.press(KEY_8)
    h.press(KEY_E)
    spend(3.856)
    if not check(g.supper.phase=="platform" and table.live==16 and table.pick==16,"open without a PNG"):return
    h.press(KEY_F2)
    h.invoke("daypass")
    if not check(g.modal==table.BOARD and table.pick==16 and table.progress()==1.,"same page on return"):return
    await show("another",.398)
    h.press(KEY_ESCAPE)
    if not check(g.modal=="pause" and table.live==16,"cancel transfer"):return
