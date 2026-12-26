extends SceneTree
## Exercise real pointer events, including a cancelled touch, refunds, edits,
## and a direct delivery at the counter. No internal drag calls.
const Game=preload("res://main.gd")
var g
var b
var w
var k
var cam
var touch=false
var opts
var errors=0
var here=Vector2.ZERO
func _initialize():
    call_deferred("run")
func spend(t):
    var n=ceili(24.*t)
    for j in n: g.advance(t/n)
func check(flag,label):
    if flag: return true
    errors+=1
    printerr("FAIL ",label," at ",here," mode=",g.mode," hand=",w.type," tray=",b.tray," fruit=",b.fruit()," target=",w.target," text=",w.last," paid=",b.tender)
    return false
func capture(name):
    if not (name in opts or "all" in opts): return
    g.ui.queue_redraw()
    for m in 2: await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/pastry-"+name+".png")
func press(p:Vector2,down:bool,cancel=false):
    var e=InputEventScreenTouch.new() if touch else InputEventMouseButton.new()
    if touch: e.index=0
    else: e.button_index=MOUSE_BUTTON_LEFT
    e.position=p
    e.pressed=down
    e.canceled=cancel
    here=p
    g.hands.read(e)
func move(p):
    var e=InputEventScreenDrag.new() if touch else InputEventMouseMotion.new()
    if touch: e.index=0
    e.position=p
    e.relative=p-here
    here=p
    g.hands.read(e)
func drag(from,to,photo="",cancel=false):
    if touch: to+=Vector2(0.,48.)
    await process_frame
    if "trace" in opts:print("before ",photo," ",g.mode," ",g.modal," here ",from," button ",g.ui.hit_at(from)," hero ",g.hero.body.position," w ",k.table_target," cam ",cam.position," angles ",cam.rotation," field ",cam.fov," frame ",g.lens.shot_at," angle ",g.lens.style," to ",g.lens.shot_end," prep ",k.handmade.active)
    press(from,true)
    var travel=w.type
    for j in range(1,12):
        move(from.lerp(to,j/11.))
        g.advance(.032)
        if j==8 and not photo.is_empty(): await capture(photo)
    if photo.begins_with("try"): await capture(photo+"preview")
    press(to,false,cancel)
    print("Drag ",travel," cancelled" if cancel else "", " tray ",b.tray," dough ",b.dough()," apricots ",b.fruit()," total ",b.projected()," paid ",b.tender)
    spend(.52)
    await process_frame
func slot(index):
    return cam.unproject_position(k.tray_point(index))
func run():
    opts=OS.get_cmdline_user_args()
    touch="touch" in opts
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.touch=touch
    g.play()
    g.film.skip()
    spend(1.)
    b=g.book
    k=g.galley
    w=g.craft
    cam=g.lens.cam
    b.delivered=true
    b.milled=true
    b.water=true
    b.gates=[0,2,0]
    b.shaken=7
    b.picked=[true,true,true]
    b.fruit_bits=63
    g.sync()
    g.hero.warp(g.galley.rim.approach(g.galley))
    g.quest.prepare()
    spend(3.6)
    await capture("start")
    print("centres ",w.bin(0),w.bin(1)," slots ",slot(0)," ",slot(1)," ",slot(3))
    await drag(w.bin(0),slot(0),"carry")
    check(w.placed and b.tray.is_empty(),"stage")
    await capture("dough")
    await drag(w.bin(1),slot(0),"abort",true)
    check(w.placed and b.tray.is_empty() and b.fruit()==6,"cancel")
    await drag(w.bin(1),slot(0),"fruit")
    check(b.tray==[1] and b.projected()==2 and b.fruit()==5,"roll")
    check(g.ui.hit_at(w.bin(1))=="","decorating leaves the basket free")
    check(g.ui.hit_at(w.bin(0))=="","roller leaves the dough free")
    await drag(w.bin(1),slot(0),"add")
    check(b.tray==[0] and b.projected()==3 and b.fruit()==4,"upgrade")
    await capture("pie")
    await drag(slot(0),w.bin(1),"less")
    check(b.tray==[1] and b.fruit()==5,"one refunded")
    await drag(slot(0),w.bin(0))
    check(b.tray==[] and b.fruit()==6 and b.dough()==4,"refund entire roll")
    for i in 3:
        g.hands.press(KEY_1)
        spend(.54)
    check(b.tray==[0,0,0] and b.dough()==1 and b.fruit()==0 and b.projected()==9,"one dough spare")
    spend(2.61)
    await capture("three")
    await drag(w.projected(k.ingredients[0]),slot(1),"trysplit",true)
    check(b.tray==[0,0,0] and w.plan.is_empty(),"cancelled preview")
    await drag(w.projected(k.ingredients[0]),slot(1),"trysplit")
    check(b.tray==[0,1,0,1] and b.projected()==10 and b.dough()==0 and b.fruit()==0,"split one pie")
    await capture("split")
    await drag(slot(1),slot(3),"tryjoin")
    check(b.tray==[0,0,0] and b.dough()==1 and b.fruit()==0 and b.projected()==9,"joined a pair")
    g.hands.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
    g.hands.gamepad(JOY_BUTTON_RIGHT_SHOULDER,false)
    spend(.43)
    check(b.tray==[0,0,1,1] and b.projected()==10,"pad split")
    g.hands.press(KEY_R)
    spend(.43)
    check(b.tray==[0,0,0] and b.projected()==9,"keyboard join")
    g.hands.pad=false
    for i in 3:
        g.hands.press(KEY_BACKSPACE)
        spend(.29)
    check(b.tray==[] and b.dough()==4 and b.fruit()==6,"reset batches")
    for i in 4: await drag(w.bin(1),slot(i))
    check(b.tray==[1,1,1,1] and b.fruit()==2 and b.projected()==8,"four rolls")
    await capture("four")
    for i in [1,2]:
        await drag(w.bin(1),slot(i),"convert"+str(i))
        g.save_game(false)
        check(Game.Book.new().restore(g.saved),"restored edit")
    if not check(b.tray==[1,0,0,1] and b.fruit()==0 and b.projected()==10,"rearrange full tray"):
        g.sound.stop_all()
        await create_timer(.2).timeout
        quit(1)
        return
    await capture("improved")
    g.hands.press(KEY_ENTER)
    spend(.94)
    g.hero.warp(g.town.landmarks.oven)
    g.quest.oven()
    spend(2.48)
    await capture("pale")
    for i in 320:
        if k.temp<.583: g.hands.keys[KEY_SPACE]=true
        else: g.hands.keys.erase(KEY_SPACE)
        if k.browning>.94: break
        g.advance(.04)
    await capture("golden")
    g.hands.keys.clear()
    spend(2.371)
    check(b.phase==b.BAKED,"baked")
    g.hero.warp(g.town.landmarks.counter)
    g.quest.shop()
    for _j in 300:
        g.advance(.04)
        if g.crowd.can_serve(): break
    spend(.37)
    await capture("customer")
    var hand=cam.unproject_position(g.crowd.eye(g.crowd.order_key())-Vector3.UP*.34)
    await drag(cam.unproject_position(k.hand_positions(0)),hand,"wrong")
    check(b.tender==0 and b.sold.is_empty(),"no mistaken sale")
    await drag(cam.unproject_position(k.hand_positions(1)),hand,"serve")
    check(b.tender==3 and b.sold==[1],"sale")
    await capture("thanks")
    await drag(cam.unproject_position(k.hand_positions(1)),hand)
    check(b.tender==3 and b.sold==[1],"no double charge")
    print("Tests of ",("touch" if touch else "mouse")," complete, errors: ",errors)
    g.sound.stop_all()
    await create_timer(.187).timeout
    quit(1 if errors else 0)
