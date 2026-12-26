extends SceneTree
## Work the roller with a keyboard, pointer, touch or controller. Check
## pressing, leaving, both pastries, scarce ingredients and quick assembly.
const Game=preload("res://main.gd")
var g
var h
var k
var b
var q
var w
var pin
var dt=1./58.
var flags
var errors=0
var checked=0
var captures={}
var prefix="knead"
var max_gap=.0
var palm_gap=.0
var peel_gap=.0
var calls=0
func _initialize(): call_deferred("run")
func confirm(yes,why):
    checked+=1
    if not yes:
        print("FAIL ",why," ",b.tray," / ",b.fruit()," ",g.mode)
        errors+=1
func spend(t):
    var n=ceili(t/dt)
    for i in n:
        g.advance(t/n)
        var work=k.handmade
        if work.state=="assemble" and work.local_time>.591 and work.local_time<=work.LEAD+work.BAKE_TIME+.16:
            for s in [-1.,1.]:
                var fresh=h.to_global(h.bone("HandL" if s>0. else "HandR")*Vector3(-.018*s,-.063,.009))
                var want=work.ideal[0 if s>0. else 1]
                var d=fresh.distance_to(want)
                if work.kind==0:palm_gap=maxf(palm_gap,d)
                else:peel_gap=maxf(peel_gap,d)
                if d>.005 and "points" in flags:print("%s %.3f side %d  err=%.2f"%[work.kind,work.local_time,s,1000.*d],fresh-want)
        if g.mode=="prep" and k.handmade.state=="press" and k.handmade.elapsed>.094:
            for side in [-1.,1.]:
                var grip=pin.to_global(Vector3(.251*side,.0,.0))+Vector3.UP*.013
                var hand=h.to_global(h.bone("HandL" if side>0. else "HandR")*Vector3(-.022*side,-.051,.009))
                max_gap=maxf(max_gap,grip.distance_to(hand))
                calls+=1
func shot(id,offset=null,focus=Vector3(.0,1.025,-.369),angle=34.):
    if DisplayServer.get_name()=="headless" or not ("all" in flags or id in flags): return
    if captures.has(id):return
    captures[id]=true
    var cam=g.lens.cam
    var old=cam.global_transform
    var fov=cam.fov
    var near=cam.near
    if offset!=null:
        var point=k.table_pos+focus
        g.ui.hide()
        cam.fov=angle
        cam.near=.025
        cam.global_position=point+offset
        cam.look_at(point)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+id+".png")
    cam.global_transform=old
    cam.fov=fov
    cam.near=near
    g.ui.show()
var here=Vector2.ZERO
var touch=false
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
func panel_point(name):
    for item in g.ui.hits:
        if item[1]==name:return item[0].get_center()
    return Vector2.ZERO
func next_frame():
    g.ui.queue_redraw()
    await process_frame
    await process_frame
func swipe_sequence(p):
    var m=k.handmade
    await next_frame()
    confirm(g.ui.hit_at(p)=="knead","grabbable pin")
    press(p,true)
    spend(.126)
    confirm(m.active and m.id>=0,"real input grab")
    var hgt=root.get_visible_rect().size.y
    move(p+Vector2.DOWN*hgt*.074)
    spend(.58)
    # One finger lifts halfway through a stroke and no other pointer
    # or passage of time should do the rest of the work.
    press(here,false,true)
    spend(.42)
    var before=m.progress
    spend(.386)
    confirm(m.active and m.id==-1 and before==m.progress and before>.0 and before<1.,"cancel releases grip")
    g.panel("pause")
    spend(.586)
    confirm(g.modal=="pause" and before==m.progress,"work stops while paused")
    g.back()
    await next_frame()
    press(p,true)
    for d in [1.,-1.,1.,-1.,1.]:
        for j in 5:
            move(p+Vector2.DOWN*hgt*(d*.19-.077*d*(4-j)))
            spend(.075)
        spend(.285)
        if m.state!="press":break
    press(here,false)
    spend(.612)
    confirm(m.state=="pick" and m.id==-1 and g.hands.contact.is_empty(),"strokes complete and lift")
func ready_board():
    flags=OS.get_cmdline_user_args()
    for arg in flags:
        if arg.begins_with("prefix="): prefix=arg.substr(7)
    if "slow" in flags: dt=.109
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    b=g.book
    h=g.hero.body
    k=g.galley
    pin=k.rolling.pin
    w=g.craft
    q=g.quest
    g.touch="touch" in flags
    touch=g.touch
    g.prefs.large="large" in flags
    b.clothes=1 if "apron" in flags else 2 if "sailor" in flags else 0
    b.delivered=true
    b.milled=true
    b.water=true
    b.gates=[0,2,0]
    b.shaken=7
    b.picked=[true,true,true]
    b.fruit_bits=63
    if b.clothes:
        # Outfits become available on the first night back home.
        for j in [0,1,0,1]: b.add(j)
        b.pack()
        b.bake(3)
        b.set_out()
        for i in b.tray.size():
            for slot in b.remaining_slots():
                if b.tray[slot]==b.order():
                    b.sell(slot)
                    break
        b.mend()
        b.rang=true
        b.home=true
        b.dawn()
        b.milled=true
        b.shaken=7
        b.picked=[true,true,true]
        b.fruit_bits=63
    g.sync()
    g.prefs.reduced="reduced" in flags
    if "pad" in flags:g.hands.pad=true
    g.hero.warp(g.galley.rim.approach(g.galley))
    q.prepare()
    spend(1.26)
func run():
    await ready_board()
    var hand=k.handmade
    var keys=g.hands
    await shot("start")
    keys.press(KEY_SPACE)
    confirm(hand.active and hand.state=="press","at the board")
    spend(.296)
    await shot("toss")
    spend(.436)
    await shot("pin")
    confirm(not hand.progress and b.dough()==4 and b.fruit()==6,"no passive charge")
    g.back()
    confirm(not hand.active and g.mode=="prep" and k.ingredients[3].visible,"leave empty-handed")
    var bowls=[[0,"lattice"],[1,"curl"]]
    if "reverse" in flags: bowls.reverse()
    for row in bowls:
        var recipe=row[0]
        var code=row[1]
        spend(.893)
        var p=g.lens.cam.unproject_position(pin.global_position)
        if "swipe" in flags:
            await swipe_sequence(p)
        elif g.touch:
            await next_frame()
            press(p,true)
        elif keys.pad:
            keys.gamepad(JOY_BUTTON_LEFT_STICK,true)
            keys.gamepad(JOY_BUTTON_A,true)
        else:
            var e=InputEventKey.new()
            e.keycode=KEY_SPACE
            e.pressed=true
            keys.read(e)
        confirm(hand.active and hand.state in ["press","pick"],"fresh portion")
        spend(.683)
        await shot("push")
        spend(.48)
        await shot("draw")
        spend(.303)
        await shot("grain")
        spend(.467)
        await shot("flat")
        spend(1.33)
        confirm(hand.state=="pick" and hand.progress>=1.,"worked through each strip")
        keys.keys.clear()
        keys.pad_confirm=false
        await shot("choose")
        var n=b.tray.size()
        if touch or "swipe" in flags:
            if not keys.contact.is_empty(): press(here,false)
            await next_frame()
            var on=panel_point("mix@"+str(recipe))
            confirm(on!=Vector2.ZERO,"recipe control")
            press(on,true)
            press(on,false)
        elif keys.pad: keys.gamepad(JOY_BUTTON_A if not recipe else JOY_BUTTON_X,true)
        else: keys.press(KEY_1+recipe)
        confirm(b.tray.size()==n+1 and b.tray[-1]==recipe and hand.state=="assemble","one order")
        var before=.0
        for i in 24:
            var stamp=.22+.122*i
            spend(stamp-before)
            before=stamp
            await shot(code+str(i))
            if hand.active and i==7:
                g.save_game(false)
                var clone=Game.Book.new()
                confirm(clone.restore(JSON.parse_string(JSON.stringify(g.saved))) and clone.tray==b.tray and b.flour_dab==1 and clone.flour_dab==1,"save in mid-fold")
        spend(.79)
        confirm(not hand.active and k.slices[-1].visible,"landed")
        await shot(code)
    confirm(b.fruit()==3 and b.dough()==2,"two charges")
    confirm(palm_gap<.008 and peel_gap<.008,"hands stay on pastry through release")
    keys.pad_confirm=false
    keys.keys.clear()
    q.mixing(0)
    spend(.467)
    confirm(b.fruit()==1,"one apricot remains")
    keys.press(KEY_SPACE)
    spend(.94)
    keys.press(KEY_E)
    spend(2.746)
    keys.press(KEY_1)
    confirm(hand.state=="pick" and b.tray.size()==3 and b.fruit()==1,"never borrow fruit")
    keys.press(KEY_2)
    spend(.405)
    keys.press(KEY_2)
    keys.press(KEY_R)
    confirm(b.dough()==0 and b.fruit()==0 and b.tray.size()==4,"charge exactly once despite repeat")
    g.back()
    confirm(not hand.active and g.mode=="prep" and k.slices[3].visible,"keep the last bun")
    keys.press(KEY_SPACE)
    confirm(not hand.active and b.projected()==2*(b.price(0)+b.price(1)),"no ghost portion")
    keys.press(KEY_E)
    spend(.731)
    confirm(g.mode=="field" and b.phase==b.PACKED and h.vessel=="Pan","return to the street with all four")
    print("Handles ",calls," maximum %.2fmm"%(max_gap*1000.))
    confirm(calls>17 and max_gap<.021,"hand contact")
    print("Pie %.3fmm, roll %.3fmm"%[1000.*palm_gap,1000.*peel_gap])
    print("Handmade ",checked," checks, ",errors," failed")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if errors else 0)
