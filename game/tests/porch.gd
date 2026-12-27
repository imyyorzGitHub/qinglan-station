extends SceneTree
## The morning gust, the silent bell, and a jump down to Granny.
const Game=preload("res://main.gd")
var g
var f
var p
var h
var x
var flags=[]
var step=1./30.
var prefix="morning"
var calls=0
var bad=0
var initial
var old
var speed=.0
var min_hat=100.
var min_cat=100.
func _initialize(): call_deferred("run")
func check(ok,what):
    calls+=1
    if not ok:
        printerr("FAIL ",what," ",g.mode," ",f.number," ",g.elapsed)
        bad+=1
func spend(t):
    var n=maxi(1,ceili(t/step))
    for i in n:
        g.advance(t/n)
        if p.active:
            var head=g.pets.face.global_position
            var foot=g.town.lamp_bases[0]
            min_cat=minf(min_cat,Vector2(head.x,head.z).distance_to(foot))
            var hat=x.to_global(x.bone("Hat")*Vector3(.0,.01,.0))
            var dist=hat.distance_to(g.town.bell.to_global(Vector3(.0,-.44,.0)))
            min_hat=minf(min_hat,dist)
            if old!=null: speed=maxf(speed,x.position.distance_to(old)/(t/n))
            old=x.position
func shot(tag,offset=null,at=null,zoom=35.):
    if "report" in flags:
        var ground=p.stage
        print(tag," t=%.2f/%.2f  finger "%[p.time,p.free],(p.tip()-ground).snapped(Vector3.ONE*.001)," gap ",(p.rim()-p.tip()).snapped(Vector3.ONE*.001)," shoulder ",(x.to_global(x.bone("ArmL").origin)-ground).snapped(Vector3.ONE*.001)," head ",(x.to_global(x.bone("Head").origin)-ground).snapped(Vector3.ONE*.001))
    if DisplayServer.get_name()=="headless" or ("all" not in flags and tag not in flags): return
    var lens=g.lens.cam
    var keep=lens.transform
    var z=lens.fov
    if offset!=null:
        g.ui.hide()
        var target=p.stage+(Vector3(.18,2.079,-.24) if at==null else at)
        lens.position=target+offset
        lens.fov=zoom
        lens.look_at(target)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+tag+".png")
    lens.transform=keep
    lens.fov=z
    g.ui.show()
func run():
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="): prefix=opt.substr(7)
        if opt.begins_with("fps="): step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    x=g.hero.body
    f=g.film
    p=f.porch
    if "touch" in flags: g.touch=true
    if "pad" in flags: h.pad=true
    if "reduced" in flags: g.prefs.reduced=true
    if "large" in flags: g.prefs.large=true
    if "crossing" in flags:
        await porch_camera_crossing()
        return
    spend(.64)
    h.press(KEY_ENTER)
    check(g.mode=="chat" and f.id=="intro" and p.active,"intro")
    spend(.588)
    await shot("start")
    spend(1.23)
    check(not g.town.clapper.visible,"silent")
    await shot("idle")
    if "long" in flags: spend(21.58)
    initial=g.lens.cam.unproject_position(p.rim())
    var id=0 if g.touch else 100
    var end=initial+Vector2(-239. if "other" in flags else 239.,-13.)
    if "cancel" in flags:
        h.down(id,initial,false,g.touch)
        h.drag(id,end,end-initial)
        spend(.912)
        h.up(id,end,true)
        spend(.724)
        check(p.active and p.free<.0 and p.dragged==-1,"cancel")
    if "key" in flags: h.press(KEY_E)
    elif h.pad: h.gamepad(JOY_BUTTON_A,true)
    else: h.down(id,initial,false,g.touch)
    spend(.327)
    await shot("reach")
    if not h.pad and not "key" in flags:
        h.drag(id,end,end-initial)
        spend(.47)
        await shot("hit")
        if "rig" in flags:
            for i in 8:
                var a=TAU*float(i)/8.
                await shot("arm"+str(i),Vector3(1.34*sin(a),.048,1.34*cos(a)))
            await shot("air",Vector3(1.051,1.76,.621))
            await shot("legs",Vector3(-.317,-.424,2.066),Vector3(.0,1.044,.0))
            await shot("point",Vector3(.07,-.164,.711),p.tip()-p.stage)
        h.up(id,end)
    else:
        if h.pad: h.gamepad(JOY_BUTTON_A,false)
        spend(.075)
    if "skip" in flags:
        g.back()
    else:
        for row in [["swing",.12],["inside",.31],["quiet",.576],["turn",.814],
                    ["mew",1.108],["paw",1.42],["wait",1.686],["push",1.868],
                    ["jump",2.113],["fall",2.331],["heel",2.48],["land",2.609],
                    ["granny",2.847],["apart",3.27]]:
            spend(maxf(.001,row[1]-maxf(.0,p.free)))
            await shot(row[0])
        spend(1.27)
        check(not p.active and g.mode=="chat" and f.number==0,"listen")
        check(p.amplitude>.22,"swung")
        await shot("listen")
        h.press(KEY_ENTER)
        spend(1.67)
        check(f.number==1,"laugh")
        await shot("laugh")
        g.back()
    spend(.68)
    print("On the stool. speed %.3f m/s.  hat %.3f m. finger gap %.4f m. angle %.3f"%[speed,min_hat,p.gap,p.amplitude])
    check(min_cat>.354,"clear the porch lamp "+str(min_cat))
    if not "skip" in flags:
        check(p.gap<.01,"index fingertip at the rim")
        check(min_hat>.501,"clear the brim")
        check(speed<5.05,"stool to ground without a jump cut")
    check(g.mode=="field" and g.book.introduced and not p.active,"delivery")
    check(not is_instance_valid(p.ladder) and is_instance_valid(x.carry) and x.vessel=="Saltbread","bread")
    await shot("field")
    if "street" in flags:
        var su=g.crowd.people.su
        var q=g.quest
        print("Su on her rounds ",su.actor.position," behind ",su.screened," walking ",su.pacing()," focus ",q.current)
        check(su.screened and su.pacing() and q.current!="say_su","passing behind the camera")
        check("say_su" in q.zones,"can still call out")
        g.lens.snap_angle(-1.417,.339,4.497)
        spend(.338)
        await shot("side")
        check(not su.screened and q.current=="say_su","greet in the side view")
        h.press(KEY_E)
        spend(.5)
        check(g.mode=="chat" and f.partner=="su","hello from the lane")
    await process_frame
    await create_timer(.114).timeout
    g.sound.stop_all()
    await create_timer(.186).timeout
    print("Porch ",calls," checks ",bad," failures")
    quit(int(bad>0))

func porch_camera_crossing():
    # The shop and the passers-by are already moving behind the title.
    # At this cadence Su pauses at the lens when Xiaoman lands.
    for i in 51:g.advance(.115)
    h.press(KEY_ENTER)
    for i in 20:g.advance(.115)
    check(p.active,"reached the bell")
    h.press(KEY_E)
    var su=g.crowd.people.su
    var near=0
    var shots=0
    var clear=true
    for i in 64:
        g.advance(.115)
        if p.active:continue
        if f.number==0 and f.timer>2.6:h.press(KEY_ENTER)
        var eye=su.actor.global_position+Vector3.UP*1.39
        if eye.distance_to(g.lens.cam.global_position)>.49:continue
        near+=1
        shots|=1<<f.number
        clear=clear and su.screened and not su.actor.get_child(0).visible and not su.actor.item_spot.visible
        clear=clear and g.crowd.where("lin").get_child(0).visible and x.visible
    print("Close passer-by ",near," frames, shots ",shots)
    check(near>=16 and shots==3,"close passer-by across the first two lines")
    check(clear,"keep the bell conversation clear")
    g.back()
    spend(.68)
    g.lens.snap_angle(.775,.23,5.7)
    spend(.36)
    check(g.mode=="field" and g.book.introduced,"back in the street")
    var in_view=g.lens.cam.is_position_in_frustum(su.actor.global_position+Vector3.UP)
    check(in_view and not su.screened and su.actor.get_child(0).visible and su.actor.item_spot.visible,"Su reappears in side view")
    g.sound.stop_all()
    await process_frame
    print("Porch crossing ",calls," checks ",bad," failures")
    quit(int(bad>0))
