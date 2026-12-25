extends "res://tests/porch.gd"
## A tap is still a tap. Hold, drag, lift and turn before putting the
## kitten down on the lane. Confirm that the hands find their target.
var c
var pet
var bone_error=.0
var worst=.0
var peak=.0
var speed_peak=.0
var prev
var landings=0
var size=Vector3.ONE*.001
func run():
    flags=OS.get_cmdline_user_args()
    prefix="fur"
    for opt in flags:
        if opt.begins_with("prefix="): prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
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
    c=g.pal
    pet=g.pets
    if "touch" in flags: g.touch=true
    if "pad" in flags:h.pad=true
    if "reduced" in flags:g.prefs.reduced=true
    if "large" in flags:g.prefs.large=true
    spend(.67)
    h.press(KEY_ENTER)
    f.skip()
    spend(3.8)
    if "sailor" in flags or "apron" in flags:
        g.book.clothes=2 if "sailor" in flags else 1
        g.loft.chest.restore(g)
    check(g.mode=="field","outside")
    if "flour" in flags:
        g.book.flour_dab=1
        spend(.316)
        check(x.portrait.get_shader_parameter("flour_dab")==1.,"flour stays on a change of costume")
    g.quest.seek("cat",true)
    for j in ceili(10./step):
        if g.mode=="act":break
        spend(step)
    check(g.mode=="act" and g.book.cat_friend and g.book.pet_today,"first caress")
    spend(.85)
    await shot("short")
    scan("short")
    spend(1.31)
    check(g.mode=="field" and c.phase=="" and x.desired_load,"short returns with bread")
    g.quest.pat()
    spend(.886)
    await shot("head")
    scan("head")
    var id=2 if g.touch else 100
    var point=g.lens.cam.unproject_position(pet.face.global_position)
    h.down(id,point,false,g.touch)
    check(c.pointer==id,"touch either ear")
    for i in 38:
        var at=point+Vector2(75.*sin(i*.47),47.*cos(i*.34))
        h.drag(id,at,at-point)
        point=at
        spend(.064)
        if i in [7,14,21,28]:scan("rub"+str(i))
        if i==15:await shot("scratch")
    check(c.phase=="pat","wait for strokes")
    h.up(id,point)
    if g.touch:h.invoke("liftcat")
    elif h.pad:h.gamepad(JOY_BUTTON_A,true)
    else:h.press(KEY_E)
    spend(step)
    if h.pad:h.gamepad(JOY_BUTTON_A,false)
    check(c.phase=="lift" and pet.hugged,"stand up")
    for j in 7:
        advance(.147)
        scan("leap"+str(j))
        await shot("leap"+str(j))
    advance(.76)
    check(c.phase=="walk" and not x.desired_load,"free walk")
    await shot("walk")
    scan("walk")
    if h.pad:h.gamepad(JOY_BUTTON_Y,true)
    elif g.touch:h.invoke("catcam")
    else:h.press(KEY_R)
    advance(1.513)
    check(c.front and g.lens.portrait>.991,"joint portrait")
    await shot("front")
    scan("front")
    if h.pad:h.gamepad(JOY_BUTTON_X,true)
    elif g.touch:
        point=g.lens.cam.unproject_position(pet.face.global_position)
        h.down(id,point,false,true)
        h.up(id,point)
    else:h.press(KEY_SPACE)
    advance(.616)
    check(c.nuzzles==1 and c.nestling>.94,"nose to cheek")
    if "flour" in flags:
        check(g.book.flour_dab==2 and pet.forehead.get_shader_parameter("flour_dab")==1.,"transfer flour to the kitten")
        check(g.prints.where()=="两只小花猫","name the photograph")
    else:check(g.book.flour_dab==0 and g.prints.where()=="我和麦粒","name the clean pair")
    scan("snooze")
    await shot("snooze")
    h.hidden=true
    g.ui.queue_redraw()
    await shot("close")
    h.hidden=false
    if h.pad:h.gamepad(JOY_BUTTON_X,false)
    h.mouse_look(Vector2(-176.,51.))
    advance(.687)
    await shot("right")
    h.mouse_look(Vector2(356.,-75.))
    advance(.74)
    await shot("left")
    h.press(KEY_R)
    advance(.6)
    var start=x.position
    h.keys[KEY_S]=true
    advance(.746)
    await shot("path")
    h.keys.erase(KEY_S)
    h.keys[KEY_D]=true
    advance(.7)
    await shot("lane")
    h.keys.erase(KEY_D)
    advance(.368)
    check(start.distance_to(x.position)>.667,"walk while holding")
    if g.touch:h.invoke("back")
    elif h.pad:h.gamepad(JOY_BUTTON_A,true)
    else:h.press(KEY_E)
    for i in 5:
        advance(.164)
        await shot("down"+str(i))
    advance(.364)
    check(g.mode=="field" and not pet.hugged and x.desired_load and pet.together,"all objects restored")
    check(x.vessel=="Saltbread","bread intact")
    check(absf(g.land.floor_y(pet.cat.position.x,pet.cat.position.z)-pet.cat.position.y)<.002,"floor")
    check(pet.cat.position.distance_to(x.position)<1.74 and g.nav.navigable(pet.cat.position,.16),"safe landing")
    check(g.lens.portrait==.0 and is_equal_approx(g.lens.goal_radius,c.saved_camera.z),"restore lens")
    scan("rest")
    await shot("land")
    if "angles" in flags:await angles()
    if "scenery" in flags:await portraits()
    check(bone_error<.072,"reachable ears")
    check(worst<.006,"palms on fur")
    print("Cat ",calls," tests, ",bad," failures. Max errors palm ",worst," stroke ",bone_error,". Peak speed ",speed_peak," m/s")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(0 if bad==0 else 1)

func advance(t):
    var frames=ceili(t/step)
    for j in frames:
        g.advance(t/frames)
        if c.phase=="walk":
            worst=maxf(worst,c.grip_error)
        var at=pet.back.global_position
        if prev!=null:speed_peak=maxf(speed_peak,prev.distance_to(at)*frames/t)
        prev=at

func scan(tag):
    if c.phase=="pat":bone_error=maxf(bone_error,c.brush_error)
    if "joints" in flags:
        var pad=Vector3(.022,-.046,.009)
        print(tag," ",c.phase," ",snappedf(c.age,.001)," chest ",x.bone("Chest").origin.snapped(size)," palm ",(x.bone("HandR")*pad).snapped(size)," head ",x.to_local(pet.face.global_position).snapped(size)," back ",x.to_local(pet.back.global_position).snapped(size)," grip %.3f brush %.3f"%[c.grip_error,c.brush_error])

func angles():
    var spots=[Vector2(-3.85,1.63),Vector2(13.,6.25),Vector2(-14.4,-17.27),Vector2(-20.,-6.31),Vector2(-5.61,26.41),Vector2(3.14,33.62),Vector2(4.1,-21.11),Vector2(8.,-2.18)]
    var z=0
    for f2 in spots:
        prev=null
        var where=g.nav.snap(g.land.at(f2.x,f2.y))
        var angle=TAU*float(z)/8.
        g.hero.warp(g.nav.snap(where+Vector3(cos(angle),0,sin(angle))),angle)
        pet.cat.position=where
        pet.cat.rotation.y=angle
        pet.route.clear()
        g.quest.pat()
        check(c.phase=="pat","space "+str(z))
        if c.phase!="pat":continue
        var material=pet.face.get_child(0).material_override
        check(material.shader.resource_path.ends_with("/marmalade.gdshader"),"fur")
        g.hands.keys[KEY_E]=true
        spend(.664)
        g.hands.keys.erase(KEY_E)
        scan("extra"+str(z))
        check(c.lift,"held")
        advance(1.482)
        check(c.phase=="walk","reach "+str(z))
        if z%3==1:
            g.panel("pause")
            var where_now=pet.cat.global_transform
            spend(.571)
            check(pet.cat.global_transform==where_now,"stay still")
            g.back()
            g.save_game(false)
            check(g.saved and g.book.cat_friend,"interrupted save")
        if z%2==0:
            c.portrait()
            advance(.54)
            c.stroke_more()
            advance(.654)
            await shot("extra"+str(z))
        if g.mode=="companion":
            x.rotation.y=angle+.326
            prev=null
            g.back()
            advance(1.21)
            var floor_y=g.land.floor_y(pet.cat.position.x,pet.cat.position.z)
            check(absf(floor_y-pet.cat.position.y)<.003 and g.nav.navigable(pet.cat.position,.16),"terrain "+str(z))
            check(pet.cat.position.distance_to(g.hero.body.position)<1.72,"stay near "+str(z))
            check(c.phase=="" and not pet.hugged and pet.together and x.desired_load,"friend "+str(z))
            landings+=1
        z+=1
    check(landings==8,"slopes and walls")
    g.book.delivered=true
    g.book.tray=[0,1,1,0]
    g.book.phase=g.book.PACKED
    g.restore_cargo()
    check(x.vessel=="Pan","ready with tray")
    g.quest.pat()
    h.press(KEY_E)
    spend(.912)
    check(c.phase=="pat" and not c.lift,"wait by tray")
    spend(2.71)
    check(c.phase=="" and not pet.hugged and x.vessel=="Pan" and g.book.tray==[0,1,1,0],"keep both hands for raw dough")
    g.quest.pat()
    spend(.452)
    g.back()
    spend(.24)
    check(g.mode=="field" and not pet.hugged and c.phase=="" and x.vessel=="Pan","interrupt at knee")
    g.book.phase=g.book.WAIT
    g.book.tray=[]
    g.restore_cargo()
    g.quest.pat()
    spend(.41)
    c.invite()
    spend(.542)
    g.back()
    spend(2.01)
    check(g.mode=="field" and not pet.hugged and c.phase=="" and not x.desired_load,"interrupt while springing up")

func portraits():
    var spots=[[-3.11,2.66,.128],[4.,21.62,-.06],[5.,5.,1.22],[-11.,-7.1,1.15],[-17.,-4.7,1.93],[4.24,31.15,PI],[12.11,14.14,-1.68],[-3.83,6.36,-.73]]
    var z=0
    for s in spots:
        var spot=g.nav.snap(g.land.at(s[0],s[1]))
        g.hero.warp(g.nav.snap(spot+Vector3(0,0,.811)),s[2])
        pet.cat.position=spot
        pet.cat.rotation.y=s[2]
        pet.route.clear()
        g.quest.pat()
        if c.phase!="pat": continue
        spend(.34)
        c.invite()
        spend(1.84)
        g.hero.warp(spot,s[2])
        c.portrait()
        h.hidden=true
        spend(1.247)
        await shot("stroll"+str(z))
        c.stroke_more()
        spend(.756)
        await shot("high"+str(z))
        g.back()
        spend(1.38)
        z+=1
