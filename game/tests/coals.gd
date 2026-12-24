extends SceneTree
## Check the fan, wrist and draught with a keyboard, touch strokes, a
## controller, the back button, and a patient baker who never stokes.
const Game=preload("res://main.gd")
var g
var b
var q
var k
var f
var h
var flags=[]
var prefix="stove"
var dt=1./32.
var checks=0
var fail=0
var peak=.0
var rate=.0
var last=.0
var hot=false
var touch=false
var pad=false
var max_arm=.0
var clearance=INF
var pan_width=0.
func _initialize():call_deferred("run")
func check(ok,what):
    checks+=1
    if not ok:
        fail+=1
        printerr("FAIL ",what," at ",f.clock," ",g.mode," ",f.strokes," gust ",f.breeze," gap ",f.gap)
    return ok
func step(t):
    var n=maxi(1,ceili(t/dt))
    for j in n:
        g.advance(t/n)
        if f.lit:
            if f.clock<=t/n+.00001: last=.0
            peak=maxf(peak,absf(f.string))
            rate=maxf(rate,absf(f.string-last)*n/t)
            last=f.string
            if f.clock>.738 and k.pan!=null and not k.transfer.active:
                var cam=g.lens.cam
                var near=cam.unproject_position(k.pan.to_global(Vector3(.468,.067,.071)))
                var base=cam.unproject_position(k.pan.to_global(Vector3(-.468,.067,.071)))
                pan_width=absf(near.x-base.x)
                if base.x>near.x:near=base
                for i in 18:
                    var a=i*TAU/18.
                    var point=f.fan.to_global(Vector3(.154*sin(a),.254+.136*cos(a),-.011))
                    var p=cam.unproject_position(point)
                    if absf(p.y-near.y)<.13*pan_width:
                        clearance=minf(clearance,(p.x-near.x)/maxf(1.,pan_width))
            max_arm=maxf(max_arm,h.body.bone("ArmL").origin.distance_to(h.body.bone("HandL").origin))
func snap(name,offset=null,point=null,field=37.):
    if DisplayServer.get_name()=="headless" or not ("all" in flags or name in flags):return
    var cam=g.lens.cam
    var old=cam.transform
    var wide=cam.fov
    if offset!=null:
        g.ui.hide()
        cam.fov=field
        cam.global_position=offset+point
        cam.look_at(point)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+name+".png")
    cam.transform=old
    cam.fov=wide
    g.ui.show()
func down(value):
    if hot==value:return
    hot=value
    if pad:
        g.hands.gamepad(JOY_BUTTON_A,hot)
        return
    var ev=InputEventScreenTouch.new() if touch else InputEventKey.new()
    if touch:
        ev.index=9
        ev.position=root.get_visible_rect().size*.48
    else:ev.keycode=KEY_SPACE
    ev.pressed=hot
    g.hands.read(ev)
func start():
    flags=OS.get_cmdline_user_args()
    for word in flags:
        if word.begins_with("prefix="): prefix=word.substr(7)
        if word.begins_with("fps="):dt=1./float(word.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    b=g.book
    q=g.quest
    h=g.hero
    k=g.galley
    f=k.draught
    g.play()
    g.film.skip()
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    b.shaken=7
    b.picked=[true,true,true]
    b.fruit_bits=63
    for i in [1,0,0,1]: b.add(i)
    b.pack()
    if "sailor" in flags: b.clothes=2
    if "apron" in flags: b.clothes=1
    g.sync()
    touch="touch" in flags
    pad="pad" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    g.touch=touch
    step(1.19)
func run():
    await start()
    h.warp(g.town.landmarks.oven)
    q.oven()
    step(2.168)
    check(f.lit and f.fan.visible and f.flames.visible,"animated")
    var center=root.get_visible_rect().size*.48
    g.hands.down(13,center,false,true)
    g.hands.drag(13,center+Vector2(0.,270.),Vector2(0.,270.))
    g.hands.up(13,center+Vector2(0.,270.))
    check(f.drag>.0 and not g.hands.fanning(),"gesture")
    step(.11)
    check(f.breeze>.0 and k.temp>.14,"heat after stroke")
    g.back()
    step(1.641)
    check(not f.lit and not f.fan.visible and not f.flames.visible and b.phase==b.PACKED and not k.working,"leave")
    q.oven()
    for i in ceili(3./dt):
        if g.mode=="bake" and not k.transfer.active: break
        step(dt)
    step(.592)
    await snap("rest")
    step(.41)
    await snap("pale")
    await snap("fan",Vector3(.169,.226,1.067),f.fan.to_global(Vector3(.0,.18,.0)),31.)
    if not "wait" in flags:
        down(true)
        var start=k.temp
        for i in 8:
            step(.108)
            await snap("wave"+str(i))
            if i==4:
                var man=h.body
                await snap("baker",Vector3(-1.63,.129,1.339),man.global_position+Vector3(-.142,1.083,.0),36.)
                await snap("grip",Vector3(-.272,.132,.623),f.fan.global_position,36.)
                await snap("print",f.fan.global_basis.z*1.123,f.fan.to_global(Vector3(.0,.141,.0)),29.)
        check(k.temp>start+.366,"more heat")
        await snap("sweep",Vector3(.417,.167,1.02),k.oven_spot.to_global(Vector3(.0,1.051,.954)),37.)
        await snap("glow",Vector3(-.101,.152,.799),k.oven_spot.to_global(Vector3(.0,1.052,.951)),42.)
        if "high" in flags:
            step(.744)
            await snap("high")
            check(k.temp>.986,"hot")
        down(false)
        for i in 8:
            step(.071)
            if i in [0,2,4,7]: await snap("rest"+str(i))
        check(f.breeze<.243,"embers settle")
        check(f.high>.43 and f.strokes>0,"strokes")
    var quiet="wait" in flags
    for i in ceili(19./dt):
        if g.mode!="bake":break
        if not quiet:
            if k.temp<.464:down(true)
            if k.temp>.684:down(false)
        if k.browning<.913 and k.browning+dt*.25>=.913: await snap("ready")
        step(dt)
    down(false)
    step(1.)
    await snap("serve")
    check(g.mode=="field" and b.phase==b.BAKED and not f.lit,"done")
    check(b.warmth==(1 if quiet else 3),"quality")
    check(max_arm<.417,"no stretch")
    check(f.gap<.0041,"grip")
    check(peak<=1.451 and rate<22.,"tassel")
    check(clearance>.04 and pan_width>.01,"tray legible")
    print("Pan space ",clearance,", width ",pan_width,", grasp ",k.transfer.grip)
    print("COALS ",checks," checks ",fail," issues. ",f.strokes," strokes, max wrist offset ",snappedf(f.gap*1000.,.01)," mm, longest reach ",max_arm," m. Tassel ",peak," speed ",rate)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(fail>0))
