extends "res://tests/warm_wind.gd"
## Raise the real camera in the middle of a gesture. The girl, her
## companion and the tray must all stay put while the lens moves.
var cat
var post
var finder
var written=""
var held=[]
var floor_margin=1.
var ceiling_margin=1.
var best_width=1.
var before=.0
var moment=1.302
var until=-2.681

func begin_day():
    super.begin_day()
    g.ui.show()
    g.touch="touch" in opt
    if "reduced" in opt:g.prefs.reduced=true
    if "large" in opt:g.prefs.large=true
    if "pad" in opt:hands.pad=true
    cat=g.pets
    post=g.crowd.people.pu
    finder=g.moments.finder
    for arg in opt:
        if arg.begins_with("prefix="):written=arg.substr(7)
        if arg.begins_with("when="):moment=float(arg.substr(5))
        if arg.begins_with("x="):until=float(arg.substr(2))
        if arg.begins_with("angle="):
            var a=float(arg.substr(6))
            var spot=g.land.at(6.71,12.6) if "slope" in opt else g.land.at(-14.,22.8)
            if "lane" in opt:spot=g.land.at(-4.29,3.21)
            h.warp(spot,a)
            var pt=h.body.to_global(Vector3(.0,.0,1.17))
            cat.cat.position=g.land.at(pt.x,pt.z)
            cat.cat.rotation.y=a+PI
            cat.together=false
    if "bread" in opt:
        book.delivered=true
        book.tray=[1,0,1,0]
        book.phase=book.BAKED
        g.restore_cargo()

func shoot(tag):
    if written=="" or DisplayServer.get_name()=="headless":return
    for i in 2:await process_frame
    await RenderingServer.frame_post_draw
    var path="res://../build/"+written+"-"+tag+".png"
    check(root.get_texture().get_image().save_png(path)==OK,"write image")
    await process_frame

func action(keycode,bid,id):
    if g.touch:
        if DisplayServer.get_name()=="headless":
            hands.invoke(id)
            return
        var at=Vector2.ZERO
        for button in g.ui.hits:
            if button[1]==id:at=button[0].get_center()
        if not check(at!=Vector2.ZERO,"touch "+id):return
        hands.down(3,at,false,true)
        hands.up(3,at)
    elif "pad" in opt:
        hands.gamepad(bid,true)
        hands.gamepad(bid,false)
    else:tap(keycode)

func click_time():
    if episode=="cat":return cat.bakery.clock
    return post.scent.voice

func gesture():
    var x=h.body
    var loaf=x.item_spot.global_transform
    var fixed=[loaf,x.global_transform,x.bone("Head"),x.bone("HandR"),x.bone("FootL")]
    if episode=="cat":
        fixed.append(cat.face.global_transform)
        for f in cat.soles.limbs:fixed.append(f.floor_at)
    else:
        fixed.append(post.actor.bone("HandR"))
        fixed.append(post.actor.bone("HandL"))
        fixed.append(post.scent.pointing_at)
        fixed.append(post.actor.bone("Head"))
    return fixed

func measured(tag):
    var cam=g.lens.cam
    var distance=INF
    var worst=Vector2.ZERO
    for pt in finder.pair.points(finder):
        var q=cam.unproject_position(pt)/root.get_visible_rect().size
        var gap=minf(minf(q.x,1.-q.x),minf(q.y,1.-q.y))
        if distance>gap:
            distance=gap
            worst=q
        best_width=minf(best_width,minf(q.x,1.-q.x))
        ceiling_margin=minf(ceiling_margin,q.y)
        floor_margin=minf(floor_margin,1.-q.y)
    print(tag," margins ",snappedf(distance,.001)," ",worst," camera ",cam.position," fov ",snappedf(cam.fov,.01)," zoom ",finder.zoom," caption ",finder.caption())
    return check(distance>.061,"feet, paws and hat")

func perform():
    var keytag="cat" if episode=="cat" else "pu"
    if episode=="cat":
        print("BEACH ",h.body.position," cat ",cat.cat.position)
        for u in ceili(10.8/dt):
            hands.stick=Vector2.LEFT.rotated(g.lens.yaw) if u*dt<.78 and cat.together else Vector2.ZERO
            g.advance(dt)
            if cat.bakery.clock>=moment:break
    else:
        key(KEY_D,true)
        for t in ceili(4./dt):
            g.advance(dt)
            if g.quest.current=="counter" and h.body.position.x>until:break
        key(KEY_D,false)
        var at=Vector3.ZERO
        var peak_spin=.0
        var peak_tilt=.0
        var yaw=h.body.rotation.y
        var arc=.0
        var labels=0
        var stamps=0
        var slip=.0
        var footprint=[Vector3.INF,Vector3.INF]
        for t in ceili(4.327/dt):
            g.advance(dt)
            var spin=absf(angle_difference(yaw,h.body.rotation.y))
            yaw=h.body.rotation.y
            var step=h.show_tray
            if step.active():
                if at==Vector3.ZERO:at=h.body.position
                if not check(h.body.position==at,"turn on the spot"):return
                peak_spin=maxf(peak_spin,spin/dt)
                arc+=spin
                var normal=h.body.carry.global_basis.y.normalized()
                peak_tilt=maxf(peak_tilt,rad_to_deg(normal.angle_to(Vector3.UP)))
                if step.elapsed>.0:
                    for j in 2:
                        var suffix="L" if j==0 else "R"
                        var spot=h.body.to_global(h.body.bone("Foot"+suffix).origin)
                        if step.lifted[j]>.003:
                            footprint[j]=Vector3.INF
                            continue
                        if footprint[j].is_finite():
                            slip=maxf(slip,spot.distance_to(footprint[j]))
                            stamps+=1
                        else:footprint[j]=spot
                if "pivot" in opt and labels<5 and step.elapsed>=labels*step.duration*.246:
                    await shoot("offer"+str(labels))
                    labels+=1
                if "break" in opt and step.elapsed>.231:
                    var start=h.body.position
                    key(KEY_S,true)
                    g.advance(dt)
                    if not check(not h.show_tray.active() and h.body.aside==null and h.body.position.distance_to(start)>.001,"return control"):return
                    skip_ahead(.22)
                    key(KEY_S,false)
                    check(g.mode=="field" and h.body.desired_load and book.sold.is_empty(),"kept the tray")
                    print("PASS interrupt chef")
                    return
            if "details" in opt and fmod(t*dt,.103)<dt:
                print("STOP %.3f pos %s speed %.2f pu %s pace %.2f stepped %s cover %s age %.3f turn %.3f voice %.3f point %.3f / cat %.2f "%[t*dt,h.body.position,h.actual_speed,post.actor.position,post.speed,post.scent.stepped,post.screened,post.scent.age,post.scent.turn,post.scent.voice,post.scent.pointing,cat.bakery.clock])
            if post.scent.pointing>.41 and post.scent.voice<=moment:break
        if "break" in opt:
            check(false,"never turned")
            return
        if at!=Vector3.ZERO:
            var aim=(post.actor.position-h.body.position).normalized().dot(h.body.basis.z)
            print("PIVOT at ",at," through ",snappedf(rad_to_deg(arc),.01)," spin ",snappedf(peak_spin,.01)," tilt ",snappedf(peak_tilt,.01)," stamps ",stamps," slip ",slip," aim ",aim)
            if not check(aim>.868 and arc>1.031 and peak_spin<7.46 and peak_tilt<7.832,"face the customer"):return
            if not check(stamps>3 and slip<.021,"steady heel"):return
        elif "pivot" in opt:
            check(false,"missed the turn")
            return
        print("Kitten at ",cat.cat.position," kitten distance ",cat.cat.position.distance_to(post.actor.position))
        print("Queue ",h.body.position," Pu ",post.actor.position," side step ",post.scent.stepped," age ",post.scent.age," voice ",post.scent.voice," screen ",post.screened)
        if not check(not post.screened and post.actor.item_spot.visible,"speaker on screen"):return
    if "ordinary" in opt:
        if not check(finder.pair.opportunity(g)=="" and cat.bakery.clock<.0,"unsafe footing"):return
        await shoot("ordinary")
        action(KEY_P,JOY_BUTTON_DPAD_RIGHT,"photo")
        skip_ahead(.54)
        if not check(g.mode=="photo" and not finder.active and not finder.frozen and finder.pair.key=="","ordinary camera"):return
        await shoot("free")
        action(KEY_P,JOY_BUTTON_B,"back")
        if not check(g.mode=="field" and not finder.active,"free return"):return
        print("PASS ordinary on the slope ",opt)
        return
    if not check(finder.pair.opportunity(g)==keytag,"see gesture"):return
    if keytag=="pu" and not check(post.actor.position.distance_to(cat.cat.position)>.473,"room for the kitten"):return
    var original=Vector3(g.lens.goal_yaw,g.lens.goal_pitch,g.lens.goal_radius)
    var same=book.tender
    held=gesture()
    before=click_time()
    await shoot("scent")
    action(KEY_P,JOY_BUTTON_DPAD_RIGHT,"photo")
    if not check(g.mode=="photo" and finder.frozen and finder.pair.framed and finder.focus.key==keytag,"first exposure"):return
    skip_ahead(.497)
    if not check(gesture()==held and before==click_time(),"kept gesture"):return
    if not measured("first"):return
    await shoot("pair")
    if "picture" in opt:
        g.ui.hide()
        await shoot("first")
        g.ui.show()
    var side=finder.pair.side
    action(KEY_R,JOY_BUTTON_Y,"portrait")
    skip_ahead(.514)
    print("Side ",side," -> ",finder.pair.side)
    if not measured("other"):return
    await shoot("reverse")
    if "picture" in opt:
        g.ui.hide()
        await shoot("second")
        g.ui.show()
    if not check(g.prints.where()==finder.caption() and gesture()==held,"same pair"):return
    var last=g.lens.cam.position
    finder.adjust(Vector2(.366,.189))
    finder.magnify(-.323)
    skip_ahead(.584)
    if not check(g.lens.cam.position.distance_to(last)>.06 and finder.zoom<.957 and gesture()==held,"orbit"):return
    if "other" in opt:
        action(KEY_V,JOY_BUTTON_RIGHT_STICK,"subject")
        skip_ahead(.311)
        if not check(not finder.active and finder.frozen and gesture()==held,"back"):return
    if "resume" in opt:
        action(KEY_C,JOY_BUTTON_LEFT_SHOULDER,"still")
        if not check(not finder.frozen,"free"):return
        g.advance(dt)
        if not check(absf(click_time()-before)<dt*1.4 and click_time()!=before,"resumed at that frame"):return
        skip_ahead(.536)
    if "touch" in opt and DisplayServer.get_name()!="headless":await shoot("still")
    action(KEY_P,JOY_BUTTON_B,"back")
    if not check(g.mode=="field" and not finder.active and not finder.frozen and not finder.pair.timing,"leave"):return
    if not check(original.distance_to(Vector3(g.lens.goal_yaw,g.lens.goal_pitch,g.lens.goal_radius))<.001,"return to original camera"):return
    skip_ahead(3.19)
    if not check(book.tender==same and book.sold.is_empty() and h.body.desired_load,"ledger"):return
    if "details" in opt:print("RELEASE ",cat.bakery.clock," voice ",post.scent.voice," hand ",post.scent.pointing)
    # The other companion can still approach on their own.
    if not check(cat.bakery.clock<.0 if keytag=="cat" else post.scent.voice<=.0 and post.scent.pointing<.1,"finished"):return
    print("PASS shutter ",opt," t ",before," ceiling ",ceiling_margin," floor ",floor_margin," side ",best_width)
