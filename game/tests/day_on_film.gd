extends SceneTree
## Reproducible playthrough for Godot Movie Maker. Drive a real session
## from the title screen, using keys, navigation, pointer and hold events.
## No items, income, poses, locations or camera frames are injected.
const Game=preload("res://main.gd")
var g
var h
var book
var hands
var opt
var dt=1./30.
var frames=0
var start=0
var finish=999999
var stride=0
var capture=false
var failed=false
var done=false
var marks={}
var data=""
var directory=""
var cursor=Vector2.ZERO
func _initialize():
    call_deferred("run")
func marker(id):
    if id in marks:
        var suffix=2
        while id+"-"+str(suffix) in marks: suffix+=1
        id=id+"-"+str(suffix)
    marks[id]=frames
    print("%06d %7.2f • %s    %s   %s"%[frames,frames*dt,id,g.mode,h.body.position])
func check(that,thing):
    if that: return true
    if not failed:
        printerr("ERROR in film ",thing," frame ",frames," mode ",g.mode," ",g.modal," goal ",book.contract()," at ",h.body.position," toast ",g.toast)
        failed=true
        quit(1)
    return false
func frame():
    if failed or done: return
    g.advance(dt)
    if frames>=start and (capture or (stride>0 and (frames-start)%stride==0)):
        await process_frame
        if directory!="":
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_jpg(directory.path_join("f%06d.jpg"%frames),.91)
    elif frames%249==0 and not capture:
        await process_frame
    frames+=1
    if frames>=finish and not failed:
        done=true
        stop()
func stop():
    marker("last")
    if data!="":
        var f=FileAccess.open(data,FileAccess.WRITE)
        f.store_string(JSON.stringify({"fps":1./dt,"marks":marks,"frames":frames,"start":start},"  ",false))
        f.close()
    g.sound.stop_all()
    call_deferred("drain")
func drain():
    await create_timer(.21).timeout
    quit(1 if failed else 0)
func wait_seconds(t):
    if done or failed: return
    for i in roundi(t/dt):
        await frame()
        if done or failed: return
func key(code,held):
    var e=InputEventKey.new()
    e.keycode=code
    e.pressed=held
    hands.read(e)
func tap(code):
    key(code,true)
    key(code,false)
func walk():
    for i in ceili(36./dt):
        if not h.moving_to or g.mode!="field" or done: break
        await frame()
func speech():
    var n=0
    while not done and g.mode=="chat" and n<16:
        marker(g.film.id+str(g.film.number))
        var text=g.film.line
        var read=maxf(g.film.phrase.length+.33,1.029+.113*text.length())
        await wait_seconds(clampf(read,1.91,5.926))
        if done: return
        tap(KEY_ENTER)
        n+=1
    if g.mode=="film" and not done:
        marker(g.film.animation)
        await wait_seconds(g.film.duration+.17)
func hold_mouse(p,on):
    cursor=p
    var e=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.position=p
    e.pressed=on
    hands.read(e)
func glide_mouse(p:Vector2):
    var e=InputEventMouseMotion.new()
    e.position=p
    e.relative=p-cursor
    cursor=p
    hands.read(e)
func carry(from:Vector2,to:Vector2,span=.69):
    if done: return
    glide_mouse(from)
    await wait_seconds(.15)
    hold_mouse(from,true)
    var n=roundi(span/dt)
    for j in n:
        var f=smoothstep(.0,float(n),j+1.)
        glide_mouse(from.lerp(to,f)-Vector2(0,89.*sin(f*PI)))
        await frame()
        if done: return
    hold_mouse(to,false)
    await wait_seconds(.523)
func pastry(j):
    return g.lens.cam.unproject_position(g.galley.tray_point(j))
func dough():
    marker("bench")
    await wait_seconds(1.48)
    marker("knead")
    await carry(g.craft.bin(0),pastry(0),.682)
    if done or not check(g.craft.placed,"staged dough"): return
    for j in 4:
        marker("roll"+str(j))
        await carry(g.craft.bin(1),pastry(j))
        if done or not check(book.tray.size()==j+1,"tray slot "+str(j)): return
    await wait_seconds(1.04)
    for j in [1,2]:
        marker("apricot"+str(j))
        await carry(g.craft.bin(1),pastry(j),.771)
        if done: return
    if not check(book.projected()==10 and book.tray.size()==4,"possible 10"): return
    await wait_seconds(1.16)
    marker("tin")
    tap(KEY_E)
    await wait_seconds(1.11)
func bake():
    marker("tray")
    await wait_seconds(1.49)
    marker("oven")
    for i in ceili(19./dt):
        if g.mode!="bake" or done: break
        if g.galley.temp<.51 and not hands.key(KEY_SPACE): key(KEY_SPACE,true)
        if g.galley.temp>.69 and hands.key(KEY_SPACE): key(KEY_SPACE,false)
        await frame()
    key(KEY_SPACE,false)
    if done or not check(book.warmth==3 and book.phase==book.BAKED,"golden crust"): return
    marker("done")
    await wait_seconds(1.04)
func ring_up():
    marker("counter")
    for j in book.tray.size():
        for i in ceili(17./dt):
            if g.crowd.can_serve() and g.quest.sold_time<=.0 or done: break
            await frame()
        if done or not check(g.crowd.can_serve(),"buyer "+str(j)): return
        marker("customer"+str(j))
        await wait_seconds(1.22)
        if done: return
        var slot=-1
        for k in book.remaining_slots():
            if book.tray[k]==book.order():
                slot=k
                break
        var buyer=g.crowd.order_key()
        var cam=g.lens.cam
        var origin=cam.unproject_position(g.galley.hand_positions(slot))
        var dest=cam.unproject_position(g.crowd.eye(buyer)-Vector3.UP*.25)
        marker("serve"+str(j))
        await carry(origin,dest,.6)
        if done or not check(book.sold.size()==j+1,"sale "+str(j)): return
    await wait_seconds(3.24)
    marker("closed")
func wind():
    marker("open_map")
    tap(KEY_M)
    await wait_seconds(1.94)
    if done: return
    marker("walk_breeze")
    hands.invoke("wind@1")
    await walk()
    await wait_seconds(1.33)
    if done or not check(h.body.position.distance_to(g.air.source(1))<.35,"standing in the wind"): return
    marker("parasol")
    key(KEY_SPACE,true)
    await wait_seconds(2.21)
    if done or not check(h.glide>.97,"unfurl"): return
    marker("fly")
    key(KEY_W,true)
    for j in ceili(5./dt):
        await frame()
        var delta=h.body.position-g.air.SITES[1]
        delta.y=.0
        if delta.length()<1.26 or h.grounded or done: break
    key(KEY_W,false)
    key(KEY_SPACE,false)
    marker("land")
    await wait_seconds(2.47)
    if done or not check(6 in book.letters,"letter received"): return
    marker("leave_roof")
    key(KEY_W,true)
    await wait_seconds(1.87)
    key(KEY_W,false)
    await wait_seconds(.52)
func hang():
    var chime=g.chime
    marker("copper")
    await wait_seconds(.926)
    if done: return
    await carry(chime.disc(),chime.eye(),.864)
    await wait_seconds(.691)
    if done or not check(chime.step==chime.PULL,"bell is tied"): return
    for j in 3:
        marker("chime"+str(j))
        var x=chime.ribbon()
        await carry(x,x+Vector2.RIGHT*chime.side*chime.unit()*.574,.573)
        if done or not check(chime.count==j+1,"heard "+str(j+1)): return
        await wait_seconds(.341)
    await wait_seconds(.772)
    if done or not check(g.mode=="chat" and book.rang,"third peal"): return
    await speech()
func creek(knob,angle):
    var cam=g.lens.cam
    var r=g.town.race
    var src=r.blocks[knob].global_position+Vector3.UP*.263
    var p=cam.unproject_position(src)
    var radius=cam.unproject_position(src+Vector3.RIGHT*.47)-p
    var start=-.27 if knob!=2 else 1.24
    var arm=radius.rotated(start)
    var at=p+arm
    glide_mouse(at)
    await wait_seconds(.174)
    hold_mouse(at,true)
    var count=ceili((.52+.069*absf(angle))/dt)
    for j in count:
        glide_mouse(p+arm.rotated(angle*smoothstep(.0,float(count),j+1.)))
        await frame()
        if done or failed: return
    hold_mouse(cursor,false)
    await wait_seconds(.743 if knob!=2 else .211)
func pick_from_branch(i):
    var p=g.fruit.starts[i]
    var camera=g.lens.cam
    var size=root.get_visible_rect().size
    var q=g.quest
    for j in ceili(9./dt):
        if done or failed or not h.moving_to or g.mode!="field":break
        await frame()
        var d=p-h.body.position
        if Vector2(d.x,d.z).length()>4.15:continue
        if camera.is_position_behind(p):continue
        var at=camera.unproject_position(p)
        if not Rect2(size*.094,size*.812).has_point(at) or q.pluck.screen_fruit(g,at)!=i:continue
        marker("reach")
        glide_mouse(at)
        hold_mouse(at,true)
        hold_mouse(at,false)
        if not check(q.auto_tag=="pluck"+str(i),"jump target"):return
        await walk()
        marker("leap")
        await wait_seconds(1.291)
        check(q.pluck.picked==1,"raised palm")
        return
    check(false,"ripe apricot in view")
func go():
    await wait_seconds(.51)
    if done or not check(g.mode=="field","walkable"): return
    var current=book.contract()
    marker("walk_"+current)
    tap(KEY_T)
    if current=="apricot1" and not book.fell(1):await pick_from_branch(2)
    await walk()
    await wait_seconds(.53)
    if done: return
    if g.mode=="field" and book.contract()==current and not current.begins_with("apricot") and g.quest.current==current:
        tap(KEY_E)
    if g.mode=="film" and g.film.animation=="reunion":
        marker("reunion")
        await wait_seconds(g.film.duration-g.film.timer+.08)
    match g.mode:
        "chat": await speech()
        "chime": await hang()
        "sluice":
            marker("locks")
            await wait_seconds(1.21)
            for k in [0,1,2]:
                if done or failed:return
                marker("sluice"+str(k))
                await creek(k,[1.429,2.92,-1.382][k])
            if done or not check(book.water,"water reaches the mill"):return
            marker("spring")
            await wait_seconds(5.72)
        "field":
            if current.begins_with("apricot"): marker("fruit")
            await wait_seconds(.53)
        "prep": await dough()
        "bake": await bake()
        "counter": await ring_up()
func run():
    opt=OS.get_cmdline_user_args()
    capture="movie" in opt
    for arg in opt:
        if arg.begins_with("fps="): dt=1./float(arg.substr(4))
        if arg.begins_with("from="): start=int(arg.substr(5))
        if arg.begins_with("to="): finish=int(arg.substr(3))
        if arg.begins_with("data="): data=arg.substr(5)
        if arg.begins_with("boards="): directory=arg.substr(7)
        if arg.begins_with("every="): stride=int(arg.substr(6))
    if directory!="":
        DirAccess.make_dir_recursive_absolute(directory)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    book=g.book
    h=g.hero
    hands=g.hands
    marker("title")
    await wait_seconds(3.2)
    if done: return
    tap(KEY_ENTER)
    marker("silent")
    await wait_seconds(1.92)
    if done: return
    var edge=g.lens.cam.unproject_position(g.film.porch.rim())
    await carry(edge,edge+Vector2(164.,17.),.723)
    await wait_seconds(3.01)
    if done or not check(not g.film.porch.active,"the clapper"): return
    await speech()
    if done or not check(book.introduced,"introduced"): return
    marker("village")
    await wait_seconds(3.37)
    if done: return
    marker("cat")
    g.quest.seek("cat",true)
    await walk()
    if done or not check(g.mode=="act","cat"): return
    marker("pat")
    await wait_seconds(1.007)
    if done:return
    tap(KEY_E)
    await wait_seconds(1.73)
    if done or not check(g.pal.phase=="walk","kitten"):return
    marker("arms")
    tap(KEY_R)
    await wait_seconds(1.239)
    if done:return
    tap(KEY_H)
    await wait_seconds(.612)
    if done:return
    tap(KEY_SPACE)
    await wait_seconds(2.167)
    if done:return
    tap(KEY_H)
    tap(KEY_R)
    await wait_seconds(.911)
    if done:return
    marker("together")
    key(KEY_S,true)
    await wait_seconds(.818)
    key(KEY_S,false)
    await wait_seconds(.514)
    if done:return
    tap(KEY_E)
    await wait_seconds(2.714)
    if done or not check(g.mode=="field" and h.body.vessel=="Saltbread","bread returned"):return
    await go()
    await wait_seconds(2.31)
    if done or failed: return
    if not "ground" in opt: await wind()
    for n in 43:
        if done or failed: return
        if book.home or g.modal=="finish": break
        await go()
    if done or not check(book.home and book.sold.size()==4 and book.repaired,"family at home"): return
    marker("card")
    await wait_seconds(3.72)
    if done: return
    if "echo" in opt:
        await across_town()
        if done or failed:return
    print("PASS • ",book.steps," steps, ",book.first_bake," ",book.letters)
    stop()

# There is time to play after the story card. Run back through the village
# in the evening light, turn the camera and play with the repaired bell.
func across_town():
    if g.modal=="finish":tap(KEY_ESCAPE)
    if not check(g.mode=="field" and not g.modal,"evening out"):return
    await wait_seconds(.757)
    marker("evening_out")
    if not check(g.quest.seek("bell",true),"walk home"):return
    tap(KEY_H)
    for i in ceili(35./dt):
        var place=g.chime.breeze.stand(g.chime)
        var gap=h.body.position.distance_to(place)
        if gap<9.4:
            var dx=wrapf(g.lens.goal_yaw+.892,-PI,PI)
            var dy=.071-g.lens.goal_pitch
            hands.mouse_look(Vector2(clampf(dx,-1.72*dt,1.72*dt)/.0053,clampf(dy,-.445*dt,.445*dt)/.0041))
            hands.resize_view(clampf(3.19-g.lens.goal_radius,-1.5*dt,1.5*dt))
        if g.chime.breeze.age>=.0:break
        await frame()
        if done:return
    if not check(g.chime.breeze.age>=.0,"jump"):return
    marker("again")
    for i in 3:
        if i>0:
            if not check(g.quest.current=="bell","in reach"):return
            tap(KEY_E)
        marker("hop"+str(i))
        await wait_seconds(1.46 if i!=1 else 1.663)
        if done or not check(g.chime.breeze.notes==i+1,"answer"):return
    marker("far_horn")
    await wait_seconds(2.31)
    if done:return
    check(g.chime.breeze.answers==1,"the horn")
