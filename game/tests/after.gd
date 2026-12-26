extends SceneTree
## Test the physical neighbourhood after each shift. Supply "all" for stills.
const Game=preload("res://main.gd")
var g
var f
var b
var keys
var h
var flags=[]
var game_day=2
var prefix="fair"
var dt=.046
var failures=0
var checks=0
var activity
func _initialize():
    call_deferred("run")
func check(ok,label):
    if not ok:
        failures+=1
        printerr("FAIL ",label," state ",g.mode," ",f.stage if f else "","  ",g.hero.body.position," ",g.quest.current," ",g.toast)
    checks+=1
    return ok
func step(sec):
    var n=maxi(1,ceili(sec/dt))
    for _k in n:
        g.advance(sec/n)
        if g.mode=="party" and f.season==4 and f.stage=="celebrate" and f.age>2.121:
            var d=h.body.hand_contact().distance_to(f.guest.actor.hand_contact())
            check(absf(d-.034585)<.002,"hold at "+str(f.age))
func photo(name):
    if DisplayServer.get_name()=="headless" or not ("all" in flags or name in flags): return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+name+".png")
func resume(reason):
    g.save_game(false)
    var restored=Game.Book.new()
    check(restored.restore(JSON.parse_string(JSON.stringify(g.saved))),"load "+reason)
    check(b.paper_ship==restored.paper_ship,"paper "+reason)
    check(b.tender==restored.tender and b.earned==restored.earned and b.golden==restored.golden and b.keepsakes==restored.keepsakes and b.outing==restored.outing,"economy "+reason)
func cook(items):
    b.milled=true
    for j in 3:
        b.shake(j)
        b.gather(2*j)
        b.gather(2*j+1)
    for j in items: check(b.add(j),"recipe")
    if "frills" in flags:
        for i in b.tray.size():check(b.decorate(i,[1,18,11,16][i]),"decorate")
    check(b.pack(),"pack")
    check(b.bake(3),"bake")
func sell(items):
    cook(items)
    b.set_out()
    while b.remaining_slots().size()>0:
        if "boat" in flags and b.day==1 and b.remaining_slots().size()==1:
            b.paper_ship=1
            for option in flags:
                if option.begins_with("ink="):b.paper_ship=int(option.substr(4))+1
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                b.sell(k)
                break
func work():
    var menus=[[],[0,1,0,1],[1,1,0,1],[0,0,0],[1,1,1,1],[0,0,0]]
    var recipe=menus[1+(b.day-1)%5]
    if "few" in flags:
        if b.season() in [1,3]: recipe=[0,0,0]
        else: recipe=[1,1,1,1]
    cook(recipe)
    g.sync()
    step(.71)
    h.warp(g.town.landmarks.counter,.04)
    g.quest.shop()
    var frames=0
    while frames<741 and b.phase!=b.CLOSED:
        step(.08)
        if g.crowd.can_serve():
            for k in b.remaining_slots():
                if b.tray[k]==b.order():
                    g.quest.serve(k)
                    break
        frames+=1
    step(2.16)
    print("Recipe ",b.tray,"  income ",b.projected(),"  guest ",f.guest.name if f.guest!=null else "-")
    check(b.phase==b.CLOSED and g.mode=="field","finish")
    resume("closed")
func walk():
    keys.press(KEY_M)
    step(.26)
    await photo("map")
    if "touch" in flags: keys.invoke("place@fair")
    elif "pad" in flags:
        keys.press(KEY_M)
        keys.gamepad(JOY_BUTTON_LEFT_STICK,true)
        keys.gamepad(JOY_BUTTON_LEFT_STICK,false)
    else: keys.press(KEY_V)
    step(.78)
    await photo("go")
    var attempts=0
    while g.mode=="field" and attempts<264:
        step(.114)
        attempts+=1
    if f.stage=="meet":
        step(.64)
        await photo("meet")
        step(7.7)
    if not check(g.mode=="chat" and g.film.id=="outing","arrive at gathering"): return
    step(1.78)
    await photo("hello")
    keys.press(KEY_ENTER)
    step(1.76)
    await photo("story")
    while g.mode=="chat":
        g.film.advance(true)
        step(.25)
    check(f.stage=="play","participate")
func touch_target(target,drag=false):
    var cam=g.lens.cam
    var pt=cam.unproject_position(target)
    var id=4 if "touch" in flags else 100
    if drag:
        keys.down(id,pt-Vector2(57.,-52.),false,"touch" in flags)
        keys.drag(id,pt,Vector2(57.,-52.))
    else:
        keys.down(id,pt,false,"touch" in flags)
    keys.up(id,pt)
func sail():
    var a=activity
    step(.181)
    for boats in [a.toys,a.hulls]:
        for j in 4:
            var ship=boats[j].get_node_or_null("Flagship")
            if b.paper_ship and j==0:
                check(ship!=null and ship.material_override.get_shader_parameter("plate")==b.paper_ship-1,"launch the matching flagship")
            else:check(ship==null,"other hull")
    await photo("blanket")
    step(1.933)
    await photo("first")
    if "touch" in flags: touch_target(a.buoys[0].position+Vector3.UP*.262)
    else: keys.keys[KEY_D]=true
    step(.277)
    if "pad" in flags: keys.gamepad(JOY_BUTTON_A,true);keys.gamepad(JOY_BUTTON_A,false)
    else: keys.press(KEY_SPACE)
    step(.651)
    await photo("drive")
    keys.keys.erase(KEY_D)
    check(a.recover>0.,"gust")
    var cat=g.pets.cat.position
    check(cat.y>3.026 or absf(cat.x+17.)>4.44 or absf(cat.z-7.52)>3.81,"kitten waits ashore")
    resume("race")
    for lap in 5:
        var use=0
        if f.stage=="celebrate": break
        for j in b.tray.size():
            if not a.buoys[j].visible: continue
            touch_target(a.buoys[j].position+Vector3.UP*.262,j%2==1)
            var t=.0
            while a.buoys[j].visible and t<7.1:
                step(.087)
                t+=.087
                if (a.position/a.LIMIT).length()>1.006: check(false,"in basin")
            use+=1
            await photo("collect"+str(j))
        if use==0: break
    check(f.stage=="celebrate" and a.stamps==b.tray.size(),"gather")
    check(a.hulls.filter(func(v):return v.visible).size()==b.tray.size(),"one boat per wrapper")
    step(.981)
    await photo("bright")
    step(1.713)
    await photo("win")
    step(2.38)
    await photo("wave")
func gather_flowers():
    var a=activity
    step(1.16)
    await photo("bower")
    check(h.body.desired_load,"woven basket")
    step(.79)
    await photo("first")
    if "touch" not in flags: keys.keys[KEY_A]=true
    else: touch_target(a.drops[0].bud.position)
    step(.324)
    keys.keys.erase(KEY_A)
    if "pad" in flags: keys.gamepad(JOY_BUTTON_X,true);keys.gamepad(JOY_BUTTON_X,false)
    else: keys.press(KEY_SPACE)
    step(.227)
    await photo("jump")
    check(not h.grounded or a.caught_in_air>0,"leap")
    step(.58)
    resume("orchard")
    var now=0
    for trial in 360:
        if f.stage!="play": break
        if a.gathered!=now:
            now=a.gathered
            await photo("catch"+str(now))
        if trial==19: await photo("next")
        if trial==72: await photo("run")
        for j in a.drops.size():
            var row=a.drops[j]
            if row.phase!=1: continue
            if "manual" in flags:
                var vec=row.spot-h.body.position
                keys.stick=Vector2(vec.x,vec.z).limit_length()
            else:
                touch_target(row.spot,j%2==1)
            if row.clock>.53 and row.clock<.68 and row.bud.position.distance_to(h.body.position)<2.37: keys.press(KEY_SPACE)
            break
        if trial%12==0 and "trace" in flags:
            var notes=[]
            for row in a.drops:
                if row.phase==1: notes.append([row.spot,row.bud.position])
            print(trial," t",a.time," goal",a.goal," here",h.body.position," ",a.gathered,"/",a.total," target ",notes)
        step(.095)
        var v=h.body.position-a.ORIGIN
        if (Vector2(v.x,v.z)/a.RADIUS).length()>1.01: check(false,"stay inside")
    keys.stick=Vector2.ZERO
    check(a.total==6-b.fruit() and a.gathered==a.total,"matching stones")
    check(h.body.garland!=null and b.circlet and f.stage=="celebrate","finish")
    step(1.58)
    await photo("win")
    step(1.593)
    await photo("wave")
    check(not h.body.desired_load and h.body.garland.visible,"complete wreath")
    if "outfits" in flags:
        for i in 3:
            b.clothes=i
            g.loft.chest.restore(g)
            step(.687)
            await photo("cap"+str(i))
func market():
    var a=activity
    var m=a.mechanism
    var span=b.tray.size()
    step(1.52)
    await photo("open")
    check(m.active.size()==span and m.left()==5,"enough gears")
    check(a.chosen==6,"first pin")
    keys.press(KEY_E)
    step(.456)
    check(m.picked==[6] and 6 in m.turning,"add one")
    keys.press(KEY_Z)
    step(.327)
    check(m.picked.is_empty(),"undo")
    keys.press(KEY_UP)
    keys.press(KEY_E)
    step(.542)
    await photo("spare")
    check(m.picked==[1] and 1 not in m.turning,"alone")
    var camera=g.lens.cam
    var first=camera.unproject_position(a.axles[1]+Vector3.BACK*.092)
    var to=camera.unproject_position(a.axles[6]+Vector3.BACK*.049)
    for n in 2:
        keys.down(3,first,false,"touch" in flags)
        keys.drag(3,to,to-first)
        step(.081)
        keys.up(3,to,n==0)
        step(.246)
        check(m.picked==([1] if n==0 else [6]),"drag or cancel")
    step(.654)
    resume("board")
    await photo("join")
    keys.press(KEY_C)
    step(.264)
    check(m.picked.is_empty() and m.count==0,"return")
    if "pad" in flags:
        for i in 5:
            if m.won(): break
            keys.gamepad(JOY_BUTTON_Y,true)
            keys.gamepad(JOY_BUTTON_Y,false)
            step(.317)
            keys.gamepad(JOY_BUTTON_A,true)
            keys.gamepad(JOY_BUTTON_A,false)
            step(.28)
        check(m.won(),"help via controller")
    else:
        for j in ([1,2,8,9,5] if "extra" in flags and span==4 else [6,5,8,9]):
            touch_target(a.axles[j]+Vector3.BACK*.04)
            step(.291)
            if m.count>0 and not m.won(): await photo("part"+str(j))
    check(m.won() and m.count==span,"connected")
    await photo("full")
    step(.46)
    await photo("lit")
    step(1.81)
    await photo("win")
    step(1.796)
    await photo("more")
    step(1.033)
    await photo("wave")
    check(f.stage=="celebrate","celebrate")
    for j in span:
        check(a.cartels[j].visible and a.hosts[j].busy,"guests "+str(j))
        check(a.hosts[j].home.distance_to(g.crowd.where(a.hosts[j].who).position)<.58,"vendors "+str(j))
func clasp(trace):
    var u=h.body
    var v=f.guest.actor
    var p=u.hand_contact()
    var q=v.hand_contact()
    if "trace" in flags:
        print("join ",trace," ",snapped(f.age,.01)," pos ",u.position," ",v.position," yaw ",u.rotation.y,"/",v.rotation.y, " distance ",u.position.distance_to(v.position)," angle ",u.to_local(v.position)," err ",p.distance_to(q)," local ",u.to_local(p)," ",u.to_local(q)," in ",v.to_local(q)," size ",[u.scale,v.scale])
    check(absf(p.distance_to(q)-.034585)<.003 and u.position.distance_to(v.position)<.615,"holding hands at "+str(trace))
    return p.distance_to(q)
func gaze():
    var a=activity
    var sky=a.caster
    step(.62)
    await photo("brass")
    check(a.lit==b.projected() and a.lamps.size()==15,"the lit pier")
    check(g.crowd.people.tao.actor.position.distance_to(g.land.at(4.046,29.342))<.31,"Tao lights")
    for j in a.wooden.size():
        var post=a.wooden[j]
        var w=1.51 if j<2 else (2.92 if j==2 else 3.33)
        for side in [-1.,1.]:
            var p=post.to_global(Vector3(w*side,.0,.0))
            var offset=p.y-g.land.floor_y(p.x,p.z)
            if "trace" in flags: print("wood ",j," ",p," off ",offset," navigable ",g.nav.navigable(p,.17))
            var depth=3.91 if j==2 else (.62 if j>=3 else .37)
            check(offset<depth and not g.nav.navigable(p,.17),"posts grounded and solid "+str(j)+" "+str(side)+" "+str(offset))
    step(2.633)
    check(a.stage==0 and h.body.desired_load,"planisphere")
    var cam=g.lens.cam
    await photo("first")
    for i in 3:
        check(i==a.stage and not sky.solved,"fresh")
        var origin=cam.unproject_position(sky.front)
        var target=cam.unproject_position(sky.rear)
        check(origin.distance_to(target)>25.,"two stars")
        resume("stars")
        if i==0:
            keys.down(6,origin,false,true)
            var pixel=origin-sky.spin*cam.get_viewport().get_visible_rect().size.y/2.882
            keys.drag(6,pixel,pixel-origin)
            step(.07)
            keys.up(6,pixel)
        elif "pad" in flags:
            keys.gamepad(JOY_BUTTON_Y,true)
            keys.gamepad(JOY_BUTTON_Y,false)
        elif "touch" in flags and i==1:
            touch_target(sky.rear)
        elif i==2 and "manual" not in flags:
            step(4.42)
            await photo("assist")
            keys.invoke("party")
        else:
            for j in 186:
                if sky.solved: break
                if absf(sky.wheel.x)>.063: keys.keys[KEY_LEFT if sky.wheel.x>.0 else KEY_RIGHT]=true
                if absf(sky.wheel.y)>.063: keys.keys[KEY_UP if sky.wheel.y>.0 else KEY_DOWN]=true
                step(.075)
                keys.keys.clear()
        for t in 35:
            if sky.solved: break
            step(.087)
        check(sky.solved,"align "+str(i))
        step(1.324)
        check(a.count==i+1,"chart count")
        await photo("solved"+str(i))
        step(1.897)
        if i<2:
            step(.56)
            await photo("start"+str(i+1))
    if not check(f.stage=="celebrate","lamps to sea"): return
    step(1.78)
    await photo("win")
    clasp(2)
    step(2.493)
    await photo("star")
    clasp(4)
    if "details" in flags:
        f.hidden=true
        var cam_was=cam.global_transform
        var field_was=cam.fov
        var where=h.body.hand_contact()
        for j in 3:
            cam.position=where+h.body.basis*[Vector3(.07,.14,.72),Vector3(-.059,.055,-.63),Vector3(.14,.43,.45)][j]
            cam.look_at(where,Vector3.UP)
            cam.fov=31.
            await photo("detail"+str(j))
        cam.global_transform=cam_was
        cam.fov=field_was
        f.hidden=false
    step(3.326)
    await photo("wave")
    step(5.27)
    await photo("last")
    clasp(11)
    if "long" in flags:
        step(11.676)
        await photo("sky")
        f.hidden=true
        step(.71)
        await photo("night")
        f.hidden=false
    check(a.lanterns_on and g.hour>.993,"night")
    check(a.swarm.filter(func(x): return x.visible).size()>24,"balloons")
func run():
    flags=OS.get_cmdline_user_args()
    for option in flags:
        if option.begins_with("day="): game_day=int(option.split("=")[1])
        if option.begins_with("prefix="): prefix=option.split("=")[1]
    if "slow" in flags: dt=.114
    if "fine" in flags: dt=.01672
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    keys=g.hands
    h=g.hero
    g.play()
    g.film.skip()
    if "touch" in flags: g.touch=true
    if "large" in flags: g.prefs.large=true
    if "reduced" in flags: g.prefs.reduced=true
    if "pad" in flags: keys.pad=true
    b.delivered=true
    b.cat_friend=true
    b.water=true
    b.gates=[0,2,0]
    sell([0,1,0,1])
    check(b.mend(),"payday")
    b.rang=true
    b.home=true
    b.letters=[4]
    if "apron" in flags: b.clothes=1
    if "sailor" in flags: b.clothes=2
    b.dawn()
    while b.day<game_day:
        sell([0,0,1,1])
        b.dawn()
    g.sync()
    g.banner_time=.0
    activity=f.program
    if not check(f.announced() and not f.after_close(),"event proposed"):
        quit(1)
        return
    h.warp(activity.mark)
    g.lens.snap_angle(activity.facing+PI,.39,3.29)
    g.lens.pursuit(.0)
    step(1.27)
    g.quest.interact("fair")
    step(.41)
    check(g.mode=="field" and b.keepsakes==0,"unavailable before closing")
    await photo("morning")
    work()
    activity=f.program
    step(4.)
    await photo("invite")
    var occasion=b.season()
    if occasion==4 and "pier" in flags:
        g.lens.staging(Vector3(3.311,2.354,20.194),Vector3(3.12,3.326,29.591),54.7,.0)
        step(1.921)
        await photo("pier")
        g.lens.pursuit(.0)
    var coins=b.tender
    await walk()
    if g.mode=="party":
        if occasion==1: await sail()
        elif occasion==2: await gather_flowers()
        elif occasion==3: await market()
        elif occasion==4: await gaze()
        check(b.keepsakes==(1<<(occasion-1)) and b.outing==b.day,"seal")
        check((b.golden==b.keepsakes)==(b.frontier()[0]==b.projected()),"achievement")
        resume("present")
        keys.press(KEY_R)
        step(2.1)
        check(f.stage=="play" and b.tender==coins,"replay")
        keys.press(KEY_ESCAPE)
        step(.91)
        check(g.mode=="field" and not f.open_today(),"back into town")
        await photo("close")
        resume("after")
        if g.mode=="field":
            g.start_day()
            step(2.3)
            check(b.day==game_day+1 and b.tender==coins,"new morning")
            check(not f.after_close(),"tomorrow")
            if occasion==4:
                check(g.nav.props.all(func(p): return p==g.tram.stamp),"only the parked carriage remains")
                check(g.nav.original.keys().all(func(c): return g.tram.stamp.size()>1 and c in g.tram.stamp[1]),"all poles taken down")
            var uncle=g.crowd.WALKS.tao[0]
            check(not g.crowd.people.tao.visiting and g.crowd.where("tao").position.distance_to(g.land.at(uncle.x,uncle.y))<.4,"Tao's home")
            resume("tomorrow")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    print("After ",game_day,": ",checks," checks, ",failures," failures")
    quit(1 if failures else 0)
