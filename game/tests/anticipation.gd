extends "res://tests/warm_loaf.gd"
## Queue one morning using the ledger's real baking and sales functions.
## Compare the customer's eyes and index with the pastry actually sold.
var b
var crew
var pu
var look
var checked=[]
var selected=-1
var seen=0
var peak_hand=0.
var widest=0.
var quickest=0.
var old_tip=Vector3.INF
var huff=0.
var old_word=""
var old_time=.0
var draws=0
var smells={}
var credit=0
var pre_roll=.0
var reached=false
var front

func shot1(tag,locus,offset,fov=34.,ui=false):
    if prefix=="" or DisplayServer.get_name()=="headless" or (tag not in flags and "all" not in flags):return
    var keep=cam.global_transform
    var zoom=cam.fov
    if not ui:g.ui.hide()
    if offset!=null:
        cam.position=locus+offset
        cam.fov=fov
        cam.look_at(locus)
    g.crowd.draw_crowd(g.lens)
    g.contacts.tick(g)
    g.town.read_signs(cam.position,locus,.0)
    g.town.kit.distance_models(cam.position,g.prefs.quality)
    await process_frame
    await RenderingServer.frame_post_draw
    var file="res://../build/"+prefix+"-"+tag+".png"
    check(root.get_texture().get_image().save_png(file)==OK,"write image")
    cam.global_transform=keep
    cam.fov=zoom
    g.ui.show()

func sample():
    if g.visits.talk_time>old_time and g.visits.speaker=="pu":
        seen+=1
        old_word=g.visits.small_line
        pre_roll=t
    old_time=g.visits.talk_time
    peak_hand=maxf(peak_hand,look.pointing)
    huff=maxf(huff,look.breathe)
    for k in crew.people:
        var v=crew.people[k]
        if v.scent.attention>.31:smells[k]=v.scent.choice
    var air=g.life.oven_air
    draws+=air.strokes
    if air.strokes>0:check(not air.cloud.is_empty(),"warm air")
    if "raw" in flags:
        check(air.strokes==0 and look.age<.0,"unbaked dough is scentless")
    if look.age>=.0:
        check(look.slot==selected,"looked at the reserved place")
        check(look.choice==b.tray[selected],"flavour unchanged")
    if look.asked and look.pointing>.0:
        var side=look.handed
        var suffix="L" if side>.0 else "R"
        var knuckle=pu.to_global(pu.bone("Index"+suffix).origin)
        var tip=pu.to_global(pu.bone("IndexTip"+suffix)*(look.TIP*Vector3(-side,1.,1.)))
        if old_tip.is_finite():quickest=maxf(quickest,tip.distance_to(old_tip)/step)
        old_tip=tip
        if look.pointing>.968:
            var centre=x.carry.to_global(g.galley.SLOTS[selected]+Vector3.UP*.085)
            var u=(tip-knuckle).normalized()
            var d=centre-tip
            var angle=rad_to_deg(u.angle_to(d))
            widest=maxf(widest,angle)
            check(d.length()>.25 and d.dot(u)>.0,"no contact")
            checked.append(angle)
    if "report" in flags and fmod(t,.131)<step:
        print("TIME %.2f %.3f %.3f %s uid %d hand %.3f speech %.3f ori %.3f head %.3f d %.2f cam %s steam %d"%[t,look.age,look.close,look.asked,look.uid,look.pointing,look.voice,pu.rotation.y,pu.head_y,x.position.distance_to(pu.position),cam.position,air.strokes])
    check(b.sold.is_empty() and b.tender==credit and b.order()==-1,"no sale before opening")
    check(not g.prefs.reduced or air.strokes<19,"reduced steam")

func run():
    flags=OS.get_cmdline_user_args()
    prefix=""
    var day=1
    var plan=[0,1,1,0]
    var code=0
    for key in flags:
        if key.begins_with("prefix="):prefix=key.substr(7)
        if key.begins_with("fps="):step=1./float(key.substr(4))
        if key.begins_with("day="):day=int(key.substr(4))
        if key.begins_with("letter="):code=int(key.substr(7))
        if key.begins_with("tray="):
            plan=[]
            for n in key.substr(5):plan.append(int(n))
    Engine.time_scale=.00001
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.preview_quality=0 if "--software" in flags else 2
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hero
    x=h.body
    f=g.film
    p=f.porch
    cam=g.lens.cam
    b=g.book
    crew=g.crowd
    g.play()
    f.skip()
    g.prefs.reduced="reduced" in flags
    g.lens.stop_motion=g.prefs.reduced
    g.banner_time=.0
    g.toast_time=.0
    g.fade=.0
    b.delivered=true
    b.milled=true
    b.water=true
    b.shaken=7
    b.fruit_bits=63
    b.picked=[true,true,true]
    b.gates=[0,2,0]
    b.day=day
    if day>1:
        b.home=true
        b.rang=true
        b.repaired=true
        if code>0:check(b.Promise.receive(b,code),"keep letter")
    for kind in plan:check(b.add(kind),"recipe")
    check(b.pack(),"pack")
    if "raw" not in flags:check(b.bake(3),"oven")
    credit=b.tender
    selected=b.Promise.slot(b,0)
    g.restore_cargo()
    crew.invite(true)
    pu=crew.where("pu")
    look=crew.people.pu.scent
    var at=pu.position+Vector3(-1.63,.0,-.413)
    if "opposite" in flags:at=pu.position+Vector3(1.557,.0,-.472)
    if "close" in flags:at=pu.position+Vector3(-.817,.0,-.674)
    if "walk" in flags or "rush" in flags:at=g.town.landmarks.oven
    at=g.land.at(at.x,at.z)
    var towards=pu.position-at
    h.warp(at,atan2(towards.x,towards.z))
    h.halt=.0
    g.lens.yaw=.271
    g.lens.goal_yaw=.271
    print("SET ",x.position," pu ",pu.position," recipe ",plan," pu #",selected," hint ",code," path ",g.nav.clear_line(Vector2(at.x,at.z),Vector2(pu.position.x,pu.position.z)), " at ",g.nav.navigable(x.position))
    var first=pu.position
    var duration=6.7
    if "walk" in flags or "rush" in flags:duration=9.
    for i in ceili(duration/step):
        if "walk" in flags or "rush" in flags:
            var heading=Vector2(1.,-.038)
            if "rush" in flags:g.hands.sprint_touch=true
            if x.position.x>=pu.position.x-1.891:reached=true
            g.hands.stick=heading.rotated(g.lens.yaw) if not reached else Vector2.ZERO
        if "leave" in flags and (look.asked and look.voice<1.086):
            g.hands.stick=Vector2.LEFT.rotated(g.lens.yaw) if x.position.x>-7.4 else Vector2.ZERO
        g.advance(step)
        t+=step
        sample()
        var centre=x.position.lerp(pu.position,.517)+Vector3.UP*.871
        var face=pu.position+Vector3.UP*1.088
        var palm=pu.position+Vector3.UP*.96
        if look.age>=.42 and look.age<.42+step:
            await shot1("nose",face,Vector3(-.859,.081,-1.471),31.)
            await shot1("breeze",centre,Vector3(-.817,.631,3.501),32.)
        if look.asked and look.voice>1.876 and look.voice<=1.876+step:await shot1("start",face,Vector3(-.521,.181,-1.873))
        if look.pointing>.93 and not front:
            front=true
            await shot1("order",centre,null,34.,true)
            await shot1("street",centre,Vector3(.143,.527,3.46),35.,true)
            await shot1("both",centre,Vector3(.318,.636,-3.032))
            await shot1("tell",face,Vector3(-1.063,.377,-1.831))
            await shot1("window",centre,Vector3(-1.57,.382,-2.997),37.)
            await shot1("pick",palm+Vector3(-.297,.017,.0),Vector3(-.116,.291,1.016),31.)
            await shot1("index",palm,Vector3(-1.01,-.013,-1.261),31.)
            await shot1("side",centre,Vector3(-2.587,.797,-.536),41.)
        if look.voice>.837 and look.voice<.837+step:
            await shot1("smile",face,Vector3(-1.141,.027,-1.442))
            await shot1("glance",centre,Vector3(-.413,.98,2.916))
    print("SCENT age %.2f, %s, line %s said %d at %.2f s, peak %.3f, samples %d max angle %.2f speed %.3f joy %.3f strokes %d paid %d"%[t,smells,old_word,seen,pre_roll,peak_hand,checked.size(),widest,quickest,huff,draws,b.tender])
    if "raw" in flags:
        check(peak_hand==.0 and seen==0 and not smells and draws==0,"raw tray")
    else:
        check(draws>0 and huff>.34,"noticed")
        check(seen==1 and b.GOODS[b.tray[selected]] in old_word,"ordered once")
        check(("信上" in old_word)==(code>0),"memory of invitation")
        check("pu" in smells,"buyer reacted")
        check(peak_hand>.86 and checked and widest<13.2,"points at correct bun")
        check(quickest<7.64,"index speed")
        check(b.set_out() and b.order()==b.tray[selected],"same order at first sale")
        check(b.sell(selected)>0 and b.tender==credit+b.price(b.tray[selected]),"purchased the same bun")
    var offset=pu.position-first
    check(g.mode=="field" and crew.people.pu.line==0 and not crew.people.pu.aside.active(),"stays first in line")
    if "close" in flags:
        check(look.stepped and offset.length()>.234 and offset.length()<1.366,"one short step")
        check(absf(offset.dot(cam.global_basis.x))>.99*offset.length(),"sidestep along the window")
        check(absf((pu.position-x.position).dot(cam.global_basis.x))>.81 and not crew.people.pu.screened,"revealed the speaker")
    else:check(offset.length()<.133,"stationary")
    print("ANTICIPATION ",calls," checks ",bad," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if bad else 0)
