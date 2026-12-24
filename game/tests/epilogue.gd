extends SceneTree
## Walk in through the front door. Reopen the save while weighing, then
## drive the engine. Check that the next morning the outdoor world is intact.
const Game=preload("res://main.gd")
var g
var b
var h
var a
var r
var flags
var count=0
var errors=0
var headless
var pointer=31
func _initialize():
    call_deferred("run")
func check(allowed,label):
    if allowed: count+=1
    else:
        errors+=1
        printerr("FAIL: ",label," ",g.mode," ",g.modal," ",g.hero.body.position," action=",a.stroll.action," ",a.stroll.closest)
    return allowed
func step(sec):
    var n=maxi(1,ceili(sec/(.097 if "slow" in flags else .0366)))
    for _i in n: g.advance(sec/n)
func view(id):
    if headless or (not "all" in flags and not id in flags): return
    if g.modal!="": step(.27)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/attic-"+id+".png")
    print("Picture ",id)
func enter(saved):
    if is_instance_valid(g):
        g.sound.stop_all()
        g.queue_free()
        await process_frame
        await process_frame
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    # A new Sky allocates GLES radiance targets on its first presentation.
    # Never free a world before that first actual draw on graphical runs.
    if not headless: await RenderingServer.frame_post_draw
    h=g.hands
    b=g.book
    a=g.loft
    r=a.rail
    if "touch" in flags: g.touch=true
    if "large" in flags: g.prefs.large=true
    if "reduced" in flags: g.prefs.reduced=true
    if not saved.is_empty():
        g.saved=saved
        g.play(true)
        step(.74)
        return
    g.play(false)
    g.film.skip()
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
    check(b.mend(),"windbell")
    b.rang=true
    b.home=true
    b.letters=[4]
    g.sync()
    g.hero.warp(g.land.at(-4.514,-.37),.4)
    step(.784)
    g.quest.interact("home")
    step(.833)
func pos(n):
    return g.lens.cam.unproject_position(n)
func tap(where):
    h.down(pointer,where,false,true)
    h.up(pointer,where)
func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    await enter({})
    if not check(a.active,"attic"): quit(1);return
    await view("arrival")
    var previous=a.previous.origin
    h.keys[KEY_A]=true
    step(.516)
    h.keys.clear()
    step(.48)
    check(g.hero.body.position.x<-.217,"walk")
    tap(pos(a.place.to_global(a.stroll.LOOK["mother"])))
    step(2.)
    check(a.name=="妈妈" and a.talk_index==1,"mother")
    await view("talk")
    a.go("window")
    step(2.136)
    check(g.mode=="window","look outside")
    await view("window")
    h.press(KEY_ESCAPE)
    step(.768)
    h.press(KEY_C)
    step(2.29)
    check(g.mode=="basket" and b.cat_friend,"sit with cat")
    await view("pat")
    step(1.741)
    await view("awake")
    step(2.922)
    check(g.mode=="loft","return from nap")
    a.go("trunk")
    step(3.418)
    check(g.mode=="trunk","trunk")
    await view("chest")
    h.press(KEY_RIGHT)
    step(.434)
    await view("turn")
    step(1.843)
    check(g.hero.body.outfit=="apron" and b.clothes==1,"the lost apron")
    await view("apron")
    var pt=pos(g.hero.body.global_position+Vector3.UP*.83)
    h.down(pointer,pt,false,true)
    h.drag(pointer,pt+Vector2(253.,.0),Vector2(253.,.0))
    h.up(pointer,pt+Vector2(253.,.0))
    step(.32)
    check(g.mode=="trunk" and absf(g.hero.body.rotation.y)>2.41,"turn around")
    await view("back")
    h.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
    step(1.526)
    check(b.clothes==2 and g.hero.body.outfit=="sailor","captain")
    await view("sailor")
    h.press(KEY_E)
    step(.749)
    h.press(KEY_R)
    step(3.869)
    check(g.mode=="station" and not r.q.fair(),"station closed")
    await view("empty")
    h.press(KEY_E)
    step(.15)
    check(r.timer>.0 and g.mode=="station","signal stays red")
    await view("hint")
    var p=pos(r.rows[0][0].to_global(Vector3(-.135,.153,.04)))
    var drag=p-Vector2(.0,g.ui.height()*.14)
    h.down(pointer,p,false,true)
    h.drag(pointer,drag,drag-p)
    check(r.q.flour==2,"drag two coins")
    h.up(pointer,drag,true)
    check(r.q.flour==0,"cancel drag")
    h.down(pointer,p,false,true)
    h.drag(pointer,drag,drag-p)
    h.up(pointer,drag)
    h.press(KEY_2)
    step(.953)
    check(b.quote==[2,1] and not r.q.fair(),"partly set")
    await view("weigh")
    var old=g.hero.body.position
    g.save_game(false)
    var saved=JSON.parse_string(JSON.stringify(g.saved))
    check(saved.player_pos.size()==7 and saved.indoors.size()==3,"two positions")
    await enter(saved)
    if not check(a.active and g.mode=="loft","resume indoors"): quit(1);return
    check(g.hero.body.position.distance_to(old)<.001 and b.quote==[2,1],"restored quote")
    check(b.clothes==2 and g.hero.body.outfit=="sailor","clothes on load")
    step(1.9)
    h.press(KEY_E)
    step(.961)
    check(g.mode=="station" and r.q.flour==2 and r.q.fruit==1,"back at scale")
    h.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
    h.gamepad(JOY_BUTTON_DPAD_UP,true)
    step(1.041)
    check(r.q.fair(),"ready")
    await view("balanced")
    h.gamepad(JOY_BUTTON_A,true)
    h.gamepad(JOY_BUTTON_A,false)
    step(1.78)
    check(b.departures==1 and g.mode=="train","first trip")
    await view("run")
    step(1.28)
    await view("train")
    step(2.61)
    await view("stop")
    step(2.054)
    check(g.mode=="loft" and b.tender==0 and r.car_count()==1,"return trip")
    await view("receipt")
    h.press(KEY_B)
    step(.52)
    await view("ledger")
    h.press(KEY_R)
    check(g.modal=="tickets" and g.ui.ticket==0,"receipt opened")
    await view("ticket")
    h.press(KEY_RIGHT)
    check(g.ui.ticket==1,"other market")
    await view("locked")
    h.press(KEY_ESCAPE)
    check(g.modal=="ledger","receipt closed")
    h.press(KEY_2)
    g.hands.invoke("compare")
    await view("proof")
    h.press(KEY_B)
    a.go("door")
    step(3.16)
    check(not a.active and g.mode=="field" and b.indoors.is_empty(),"downstairs")
    check(g.hero.body.position.distance_to(previous)<.158 and g.town.bakery.visible and g.pets.cat.visible,"outside intact")
    check(a.mother.get_parent()==g.town and a.h.get_parent()==g.town,"parents")
    await view("outside")
    g.quest.interact("home")
    step(1.49)
    check(a.active,"upstairs again")
    h.press(KEY_T)
    step(2.83)
    check(g.modal=="sleep","bed")
    await view("sleep")
    h.press(KEY_E)
    step(2.55)
    check(b.day==2 and not a.active and g.mode=="field","dawn")
    check(b.departures==1 and b.quote==[0,0] and b.indoors==[],"new ticket only")
    check(b.clothes==2 and g.hero.body.outfit=="sailor","clothes next morning")
    await view("dawn")
    g.quest.interact("home")
    step(1.41)
    check(a.active,"morning loft")
    await view("morning")
    a.go("trunk")
    step(3.274)
    h.press(KEY_2)
    step(.356)
    h.press(KEY_E)
    step(.957)
    check(b.clothes==1 and g.hero.body.outfit=="apron","leave during change")
    h.press(KEY_R)
    step(2.83)
    check(g.mode=="station" and r.q.budget==16 and r.car_count()==1,"new market")
    for k in 4: h.press(KEY_1)
    step(1.)
    check(r.q.fair(),"second trip")
    await view("picnic")
    h.press(KEY_E)
    step(2.517)
    h.press(KEY_ESCAPE)
    step(1.21)
    check(b.departures==3 and r.car_count()==2,"saved after skip")
    h.press(KEY_ESCAPE)
    step(.914)
    check(g.mode=="field" and g.nav.navigable(g.hero.body.position),"step out")
    await view("baker")
    print("PASS" if not errors else "FAIL"," home: ",count," checks ",errors," errors")
    g.sound.stop_all()
    await create_timer(.178).timeout
    quit(1 if errors else 0)
