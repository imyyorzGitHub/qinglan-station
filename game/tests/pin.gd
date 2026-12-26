extends SceneTree
## Press pastry shortcuts during rolling, interrupt a placement and
## reopen after a save. Inspect the working reach on both handles.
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
var prefix="pin"
var max_gap=.0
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
        if g.mode=="prep" and k.rolling.factor==1.:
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
func run():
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
    var detailed=true
    for side in ["L","R"]:
        for digit in ["Thumb","Index","Middle","Ring","Little"]:
            detailed=detailed and h.index.has(digit+side) and h.index.has(digit+"Tip"+side)
    confirm(detailed,"twenty finger joints")
    spend(.721)
    g.ui.hide()
    g.lens.staging(k.window_pos+Vector3(.319,1.662,2.491),k.window_pos+Vector3(.0,1.709,-.771),31.,.0)
    g.lens.tick(.013)
    await shot("alcove")
    g.lens.staging(k.window_pos+Vector3(.261,1.402,.717),k.window_pos+Vector3(-.249,1.726,-.788),33.,.0)
    g.lens.tick(.013)
    await shot("china")
    g.ui.show()
    g.hero.warp(k.rim.approach(k))
    q.prepare()
    spend(3.)
    await shot("setup")
    await shot("hands",Vector3(.371,.424,.853))
    await shot("ready",Vector3(.622,.313,1.459),Vector3(.0,1.196,-.479),44.)
    await shot("plate",Vector3(.193,.28,.515),Vector3(-.898,.99,.314))
    await shot("bun",Vector3(.173,.242,.464),Vector3(.886,.997,.314))
    var heights=[]
    w.stage()
    for i in 15:
        spend(.043)
        if is_instance_valid(w.blank): heights.append(w.blank.scale.y)
        if i in [1,3,5,7,9,11,14]:
            await shot("hand"+str(i),Vector3(.34,.355,.964))
            await shot("knead"+str(i))
    confirm(heights.min()<.56 and w.placed and b.tray.is_empty(),"flat dough, no charge")
    confirm(w.blank.global_position.distance_to(k.pan.to_global(k.SLOTS[0]))<.004,"correct plate")
    q.remove_bun()
    spend(.347)
    confirm(not w.placed and not is_instance_valid(k.rolling.dough),"clear worktop")
    await shot("return")
    w.stage()
    spend(.259)
    await shot("flour",Vector3(.367,.368,1.457),Vector3(.0,1.149,-.304),39.)
    q.mixing(1)
    spend(.361)
    confirm(b.tray==[1] and b.dough()==3 and b.fruit()==5,"one roll")
    q.remove_bun()
    spend(.136)
    q.mixing(0)
    spend(.19)
    await shot("button")
    await shot("working",Vector3(.146,.359,.892))
    g.hands.press(KEY_1)
    confirm(b.tray==[0],"ignore double click")
    spend(.161)
    var where=g.lens.cam.unproject_position(k.tray_point(0))
    confirm(w.begin(0,where,"sort@0",g.touch,false),"pick up before animation ends")
    confirm(w.source==k.slices[0] and w.source.scale.y>.68 and not k.moving,"full size on pickup")
    w.release(0,where,true)
    g.hands.press(KEY_2)
    spend(.19)
    await shot("second")
    spend(.163)
    g.hands.press(KEY_2)
    spend(.304)
    g.hands.press(KEY_1)
    spend(.257)
    g.save_game(false)
    confirm(b.tray==[0,1,1,0] and b.fruit()==0,"fast tray and no doubles")
    var clone=Game.Book.new()
    confirm(clone.restore(JSON.parse_string(JSON.stringify(g.saved))) and clone.tray==b.tray,"restore while rolling")
    spend(.592)
    confirm(not is_instance_valid(k.rolling.dough) and not k.moving and k.slices.size()==4,"cleanup")
    await shot("packed")
    g.hands.press(KEY_E)
    spend(.647)
    confirm(k.rim.leaving and h.desired_load and h.vessel=="Pan","tray in her hands")
    spend(k.rim.TAKE-.647+.041)
    confirm(not k.rim.leaving and h.at_pin==.0 and pin.position==k.rolling.REST and b.phase==b.PACKED,"take the tray")
    await shot("out")
    q.prepare()
    spend(.98)
    confirm(b.phase==b.WAIT and b.tray==[0,1,1,0] and g.mode=="prep","reopen tray")
    g.hands.press(KEY_BACKSPACE)
    spend(.146)
    q.mixing(1)
    spend(.333)
    g.back()
    spend(.621)
    confirm(not is_instance_valid(k.rolling.dough) and g.mode=="field" and h.at_pin==.0,"step away")
    print("Handles ",calls," maximum %.2fmm"%(max_gap*1000.))
    confirm(calls>70 and max_gap<.011,"hand contact")
    print("Rolling ",checked," checks, ",errors," failed")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.356).timeout
    quit(1 if errors else 0)
