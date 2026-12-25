extends "res://tests/porch.gd"
## Start from the actual morning scene. Choose a passing kitten, hold
## a gust in mid-air, compose, print and return to a waiting delivery.
var near
var a
var view
var printed
var taken={}
func grab(key):
    if key in taken:return
    taken[key]=true
    await shot(key)
func tap(k):
    var pt=Vector2.ZERO
    for r in g.ui.hits:
        if r[1]==k:pt=r[0].get_center()
    if DisplayServer.get_name()=="headless":
        h.invoke(k)
        return
    check(pt!=Vector2.ZERO,"on-screen "+k)
    h.down(33,pt,false,true)
    h.up(33,pt)
func command(code,pad_id,key):
    if g.touch:tap(key)
    elif h.pad:
        h.gamepad(pad_id,true)
        h.gamepad(pad_id,false)
    else:h.press(code)
func hold():
    command(KEY_C,JOY_BUTTON_LEFT_SHOULDER,"still")
func switch():
    command(KEY_V,JOY_BUTTON_RIGHT_STICK,"subject")
func step_on():
    command(KEY_F,JOY_BUTTON_X,"pose")
func flick():
    if DisplayServer.get_name()=="headless":return
    await process_frame
    await RenderingServer.frame_post_draw
func check_lens(key):
    var q=near.subject(near.zoom)
    var uv=view.unproject_position(q)/root.get_visible_rect().size
    var gap=q.distance_to(view.global_position)
    var ray=(q-view.global_position).normalized()
    check(uv.distance_to(Vector2(.5,.5))<.178,key+" centered "+str(uv))
    check(view.is_position_in_frustum(q) and gap>.441 and view.fov>6.,key+" in frame")
    check(view.position.y>g.land.floor_y(view.position.x,view.position.z)+.116,key+" above terrain")
    if "trace" in flags:print(key,"   ",near.focus.key,"   ",q,"   ",uv,"   ",view.position,"  ",view.fov,"°   ",gap,"m  ",ray," dir ",near.heading())
func witness():
    for i in ceili(6.1/step):
        g.advance(step)
        if a.state=="run" and g.quest.current=="cat" and a.breeze.turning>.52:break
    var from=x.position
    var look=Vector3(g.lens.goal_yaw,g.lens.goal_pitch,g.lens.goal_radius)
    check(a.state=="run" and g.quest.current=="cat","follow the leaf")
    h.press(KEY_P)
    spend(.104)
    check(g.mode=="photo" and not near.active,"viewfinder")
    var first=near.preferred
    print("Impressions ",near.options.map(func(q):return q.key),"    ",first.label if first else "none")
    if not first:
        check(false,"at least one option")
        return
    check(first.key=="cat","kitten first")
    await flick()
    await grab("find")
    if "point" in flags:
        var pt=view.unproject_position(g.pets.back.global_position)
        h.down(12,pt,false,true)
        h.up(12,pt)
    else:switch()
    spend(.362)
    check(near.active and near.focus.key=="cat","center kitten")
    if not near.active:return
    check_lens("start")
    await grab("cat")
    for i in ceili(16./step):
        g.advance(step)
        if not near.active:break
        if a.state=="run" and a.streak>4.16:await grab("road")
        if a.state=="watch" and a.crouch>.61:await grab("watch")
        if a.state=="spring" and a.streak>.2:await grab("leap")
        if a.state=="investigate":
            if a.streak>.12:await grab("heap")
            if a.streak>.537:break
    check(a.flower!=null and a.streak>=.423,"landed on the nose "+a.state+" "+str(a.streak))
    if not near.active:return
    await flick()
    hold()
    var time=a.clock
    var pose=g.pets.face.global_transform
    spend(.668)
    check(a.clock==time and g.pets.face.global_transform==pose and near.frozen,"hold the petals")
    check(g.prints.where()=="鼻尖上的花","caption "+g.prints.where())
    await grab("nose")
    check_lens("burst")
    var old=view.fov
    if g.touch:
        tap("zoom-in")
        tap("zoom-in")
    else:h.resize_view(-1.487)
    spend(.721)
    check(view.fov<old and near.frozen and time==a.clock,"optical zoom")
    check_lens("whiskers")
    await grab("whiskers")
    var matte=view.position
    h.down(7,Vector2(509,427),false,true)
    h.drag(7,Vector2(716,429),Vector2(207,2))
    h.up(7,Vector2(716,429))
    spend(.46)
    check(matte.distance_to(view.position)>.15 and pose==g.pets.face.global_transform,"orbit while frozen")
    check_lens("perspective")
    await grab("threequarters")
    command(KEY_R,JOY_BUTTON_Y,"portrait")
    spend(.39)
    await grab("reset")
    if DisplayServer.get_name()!="headless":
        g.prints.path="user://test-"+str(Time.get_ticks_usec())+"-"
        g.prints.disk=true
        command(KEY_Q,JOY_BUTTON_RIGHT_SHOULDER,"hang")
        await flick()
        await flick()
        spend(.461)
        check(g.modal=="printing" and g.prints.pending and g.prints.pending.place=="鼻尖上的花","print the right moment")
        await grab("paper")
        h.press(KEY_ENTER)
        check(g.prints.records[0] and g.prints.records[0].place=="鼻尖上的花","local frame")
        check(g.modal=="" and near.frozen and a.clock==time,"keep composing")
        spend(.1)
        await flick()
    var amount=near.options.size()
    for i in amount:
        step_on()
        spend(.31)
        check(near.frozen and near.active,"another subject")
        if not near.active:break
        var tag=near.focus.key
        check_lens(tag)
        await grab(tag)
        if near.focus.family==near.PEOPLE:
            h.resize_view(-1.543)
            spend(.612)
            await grab(tag+"face")
        await flick()
    switch()
    spend(.37)
    check(not near.active and near.frozen and g.lens.style=="follow","back to Xiaoman")
    await grab("saved")
    hold()
    spend(.323)
    check(not near.frozen and a.clock>time,"action resumes")
    h.press(KEY_4)
    spend(2.191)
    check(g.moments.wings.visible and not near.active,"portrait pose")
    await grab("wings")
    h.press(KEY_C)
    switch()
    spend(.34)
    h.press(KEY_P)
    spend(.691)
    check(not near.frozen and not near.active and g.mode=="field" and g.lens.style=="follow","leave with P")
    check(Vector3(g.lens.goal_yaw,g.lens.goal_pitch,g.lens.goal_radius).distance_to(look)<.001,"original lens angles")
    check(x.position.distance_to(from)<.018 and x.desired_load and x.vessel=="Saltbread","no lost errand")
    await grab("continue")
func walk():
    var b=g.book
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.cat_friend=true
    g.sync()
    for row in [["pond",-16.95,8.98],["dock",1.67,34.34],["sand",-4.,22.57],["flower",9.73,12.45],["square",2.,4.52]]:
        var q=g.nav.snap(g.land.at(row[1],row[2]))
        if row[0]=="sand":
            q=g.nav.snap(g.sands.kid.global_position+Vector3(1.22,.0,.96))
        g.hero.warp(q,.551)
        g.field(.0,.0)
        spend(3.136)
        h.press(KEY_P)
        spend(.391)
        h.press(KEY_C)
        spend(.16)
        var ids=near.options.map(func(item):return item.key)
        print(row[0]," ",x.position," ",ids)
        check(near.frozen,"freeze place")
        for item in near.options.duplicate():
            if not item.body.visible:continue
            near.point_at(item)
            spend(.52)
            check_lens(item.key)
            await grab(item.key)
            h.resize_view(-1.61)
            spend(.59)
            await grab(item.key+"face")
            if "orbit" in flags:
                for i in 12:
                    h.mouse_look(Vector2(98.8,0.))
                    spend(.371)
                    check_lens(item.key+str(i))
        h.press(KEY_ESCAPE)
        check(not near.active and not near.frozen,"escape")
        spend(.33)
    check(taken.has("tao") and taken.has("duck0") and taken.has("zhu"),"smith, pond and friend")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="glass"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    f=g.film
    x=g.hero.body
    p=f.porch
    a=g.stoop.leaves
    near=g.moments.finder
    view=g.lens.cam
    g.touch="touch" in flags
    h.pad="pad" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    spend(.371)
    g.play()
    f.skip()
    if "others" in flags:await walk()
    else:await witness()
    print("Box camera ",calls," checks, ",bad," failed")
    g.sound.stop_all()
    await create_timer(.17).timeout
    quit(1 if bad else 0)
