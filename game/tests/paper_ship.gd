extends "res://tests/sales.gd"
## Optional craft for the captain, still on the same four saucers and
## with the same cashbox. No extra ingredient, charge, or day of work.
const Book=preload("res://systems/bakery.gd")
var w
var h
var ready
var pad
var new_ink=1
var low=100.
var headroom=.9
var wall=.9
var near_margin=1.
var touch_margin=1.
var panel_margin=1.
var safe=1.
var safe2=1.
func run():
    args=OS.get_cmdline_user_args()
    prefix="post"
    if "slow" in args:dt=.111
    if "fine" in args:dt=1./60.
    for v in args:
        if v.begins_with("prefix="):prefix=v.substr(7)
        if v.begins_with("ink="):new_ink=int(v.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.play()
    g.film.skip()
    h=g.hands
    h.pad="pad" in args
    g.touch="touch" in args
    g.prefs.large="large" in args
    g.prefs.reduced="reduced" in args
    b=g.book
    w=g.skiff
    pad=w.a
    till=g.galley.cash_register
    b.gates=[0,2,0]
    b.delivered=true
    b.water=true
    b.milled=true
    b.picked=[true,true,true]
    b.fruit_bits=63
    b.shaken=7
    b.phase=b.BAKED
    b.warmth=3
    b.tray=[0,0,0] if "pies" in args else [1,1,1,1] if "rolls" in args else [1,0,0,1]
    b.first_bake=b.tray.duplicate()
    b.first_quality=b.warmth
    b.tender=0
    g.sync()
    g.hero.warp(g.town.landmarks.counter)
    step(.576)
    g.quest.shop()
    step(.616)
    g.back()
    for row in b.tray.size():
        for k in ceili(6.997/dt):
            if g.crowd.can_serve() and g.quest.sold_time<=.0:break
            step(dt)
        check(g.crowd.can_serve(),"reach the counter")
        step(.619)
        if row==b.tray.size()-1:break
        check(not w.offered(),"early invitation")
        if g.taste.invited:h.press(KEY_V)
        var slots=b.remaining_slots()
        if "other" in args:slots.reverse()
        for i in slots:
            if b.tray[i]==b.order():
                total+=b.price(b.order())
                g.quest.serve(i)
                break
        check(b.sold.size()==row+1,"one sold")
        step(1.421)
    await snap("order")
    check(w.offered(),"last order")
    var actor=g.hero.body
    var before=actor.wardrobe[actor.outfit].find_children("*","MeshInstance3D",true,false).map(func(p):return p.visible)
    var last=b.remaining_slots()[0]
    var item=g.galley.bread_slots[last]
    if "cancel" in args:
        h.invoke("skiff@open")
        step(.863)
        h.press(KEY_T)
        step(3.371)
        h.press(KEY_ESCAPE)
        step(.421)
        check(w.offered() and not w.active and not b.paper_ship and not pad.root.visible,"cancelled")
    if h.pad:h.gamepad(JOY_BUTTON_LEFT_STICK,true)
    elif g.touch:h.invoke("skiff@open")
    else:h.press(KEY_V)
    step(.794)
    check(w.active and pad.root.visible and b.tender==total and g.prints.where()==w.LABEL,"pull out the paper")
    if not w.active:quit(1);return
    g.quest.serve(last)
    check(b.phase==b.OPEN,"still not charged")
    for k in 4:
        var i=(new_ink+k+1)%4
        var point1=pad.sample(i)
        var viewport=g.lens.cam.get_viewport().get_visible_rect()
        check(viewport.has_point(point1),"visible paper "+str(i))
        check(pad.pick(point1)==i,"paper hit "+str(i))
        h.down(3,point1,false,true)
        h.up(3,point1)
        step(.268)
        check(w.paper==i,"switch stock "+str(i))
        await snap("stock"+str(i))
    if h.pad:
        h.gamepad(JOY_BUTTON_DPAD_UP,true)
        check(w.paper!=new_ink,"pad")
        h.gamepad(JOY_BUTTON_DPAD_DOWN,true)
    if "clean" in args:
        h.press(KEY_H)
        if g.touch:
            var wake=g.lens.cam.unproject_position(w.a.sheet.node.global_position)
            h.down(6,wake,false,true)
            h.up(6,wake)
            step(.182)
            check(not h.hidden and w.finger==-1 and w.pos==.0 and w.mark==0,"a tap only wakes the tools")
            h.press(KEY_H)
    if "cancel" in args:
        w.step_one()
        step(1.35)
        h.press(KEY_Z)
        step(1.)
        check(w.mark==0 and w.pos==.0 and not w.back,"undo")
    if "cancel" in args:
        var tip=g.lens.cam.unproject_position(pad.sheet.node.global_position)
        h.down(1,tip,false,true)
        h.drag(1,tip+Vector2.DOWN*136.,Vector2.DOWN*136.)
        step(.23)
        h.up(1,tip+Vector2.DOWN*136.,true)
        step(1.111)
        check(w.mark==0 and w.pos==.0 and w.finger==-1,"cancel a gesture")
    if "auto" in args:h.press(KEY_T)
    elif "hold" in args:
        if h.pad:h.gamepad(JOY_BUTTON_X,true)
        else:h.keys[KEY_SPACE]=true
    for n in 7:
        survey(true)
        await snap("f"+str(n))
        var key=str(n)
        check(w.mark==n,"fold "+key)
        if g.touch and "auto" not in args and "hold" not in args:
            var base=g.lens.cam.unproject_position(w.a.sheet.node.global_position)-Vector2(2.,.0)
            var dir=w.axis(base)
            var to=base+dir*226.
            h.down(4,base,false,true)
            for j in 12:
                h.drag(4,base.lerp(to,(j+1)/12.),dir*18.83)
                if j==0:check(w.finger==4,"grip")
                advance_one(.054)
                if j==5:await snap("mid"+key)
            h.up(4,to)
        elif "auto" not in args and "hold" not in args:
            if h.pad:h.gamepad(JOY_BUTTON_A,true)
            else:h.press(KEY_E)
        var delay=.0
        var photo=false
        for j in ceili(2.61/dt):
            if w.mark>n:break
            advance_one(dt)
            delay+=dt
            if w.pos>n+.46 and not photo and not g.touch:
                await snap("mid"+key)
                photo=true
            if n==2 and j==4 and "cancel" in args and not g.touch and "hold" not in args:
                var held=w.pos
                g.panel("pause")
                step(.696)
                check(held==w.pos,"pause")
                g.back()
        check(w.mark==n+1,"advanced at "+key)
    h.keys.erase(KEY_SPACE)
    h.gamepad(JOY_BUTTON_X,false)
    step(.916)
    survey(true)
    await snap("gift")
    var far=Vector2(249.,146.)
    w.down(70,far)
    w.up(70,far)
    check(w.active,"only the confirm button should wrap it")
    if DisplayServer.get_name()!="headless":
        for k in 4:check(g.lens.cam.get_viewport().get_visible_rect().has_point(pad.sample(k)),"can switch last stock")
    check(pad.gaps.max()<.003,"centre of pinch")
    check(pad.thumb_gap<.001,"finger span")
    check(low>.017,"paper over the pad")
    check(wall>.003,"elbows clear the worksurface")
    check(near_margin>.013 and panel_margin>.073,"all corners in view")
    print("margins ",Vector3(headroom,wall,safe)," lens ",Vector3(near_margin,panel_margin,touch_margin)," edge ",safe2)
    check(w.mark==w.LAST and b.paper_ship==0 and b.tender==total,"finish before giving")
    print("FOLD  gap mm ",pad.gaps.map(func(v):return snappedf(v*1000.,.01))," span ",pad.thumb_gap*1000.," samples ",pad.held," clearance ",low*1000.," slot ",last)
    h.press(KEY_E)
    step(.67)
    await snap("ready")
    check(b.paper_ship==new_ink+1 and not w.active and g.crowd.can_serve(),"seal")
    check(item.has_node("Ship"),"ship placed")
    check(before==actor.wardrobe[actor.outfit].find_children("*","MeshInstance3D",true,false).map(func(p):return p.visible),"restore visible meshes")
    var old=b.save_data()
    var legacy=old.duplicate(true)
    legacy.erase("paper_ship")
    var parsed=Book.new()
    check(parsed.restore(legacy) and not parsed.paper_ship,"no prior gift")
    var book2=Book.new()
    check(book2.restore(JSON.parse_string(JSON.stringify(old))) and b.paper_ship==book2.paper_ship,"save")
    old.paper_ship=5
    check(not book2.restore(old),"bad index")
    if "restore" in args:
        h.press(KEY_V)
        step(.916)
        if w.active:
            h.press(KEY_R)
            step(.126)
            h.press(KEY_ESCAPE)
        step(.529)
        check(b.paper_ship==new_ink+1 and item.has_node("Ship"),"discard a revision")
        g.galley.refresh()
        item=g.galley.bread_slots[last]
        check(item.has_node("Ship"),"restored")
    total+=b.price(b.order())
    g.quest.serve(last)
    check(not g.crowd.transfer.is_empty(),"started serving")
    if g.crowd.transfer.is_empty():
        g.sound.stop_all()
        g.queue_free()
        await process_frame
        quit(1)
        return
    var parcel=g.crowd.transfer[-1]
    step(.193)
    await snap("offer")
    step(.444)
    await snap("parcel")
    step(.361)
    await snap("catch")
    step(.549)
    await snap("show")
    var focus=item.global_position
    await snap("package",[focus+Vector3(-.214,.283,-.542),focus,35.])
    await snap("package2",[focus+item.global_basis.orthonormalized()*Vector3(-.579,.209,-.064),focus,34.])
    step(.578)
    await snap("thanks")
    check(parcel.caught and item.get_parent()==parcel.paper and item.has_node("Ship") and item.visible,"same item")
    step(2.011)
    check(g.mode=="field" and b.phase==b.CLOSED and total==b.projected() and b.tender==total,"income")
    print("PAPER ",passed," checks ",errors," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.131).timeout
    quit(1 if errors>0 else 0)
func advance_one(dt0):
    g.advance(dt0)
    survey(false)
func survey(details):
    var model=pad.sheet
    var cam=g.lens.cam
    var extent=cam.get_viewport().get_visible_rect().size
    var active=DisplayServer.get_name()!="headless" or extent.x>250
    var limit=.99
    var top=.99
    for xy in model.sheet.corners.values():
        var e=model.node.transform*(xy*model.half)
        low=minf(low,e.y)
        var world=pad.root.to_global(e)
        near_margin=minf(near_margin,-cam.to_local(world).z-cam.near)
        if active:
            var here=cam.unproject_position(world)/extent
            top=minf(top,minf(here.y,1.-here.y))
            panel_margin=minf(panel_margin,top)
    var hero=pad.hero
    var trace=[]
    var nearest=1.
    for i in 2:
        var joints=[]
        var id="L" if i==0 else "R"
        for bone in ["IndexTip","ThumbTip","Hand","Fore","Arm"]:
            var at=pad.root.to_local(hero.to_global(hero.bone(bone+id).origin))
            joints.append(at)
            if i==1 and details:trace.append((at*1000.).round())
        for j in range(2,4):
            for s in 13:
                var p=joints[j].lerp(joints[j+1],s/12.)
                var gap=p.y-lerpf(.026,.035,s/12.)
                headroom=minf(headroom,gap)
                if p.z<.191:
                    wall=minf(wall,gap)
                    limit=minf(limit,gap)
                if i==1 and active and details:
                    for k in 4:
                        var delta=cam.unproject_position(pad.root.to_global(p))-pad.sample(k)
                        nearest=minf(nearest,delta.length()/pad.scale_at(pad.root.to_global(p)))
                if i==0:
                    safe=minf(safe,p.distance_to(Vector3(-.267,.04,.031)))
                if i==1:safe2=minf(safe2,p.distance_to(Vector3(.267,.055,.029)))
    touch_margin=minf(touch_margin,nearest)
    if "joints" in args and details:
        print("Hand ",w.mark," ",trace," free ",Vector3(limit,nearest,top))
