extends "res://tests/porch.gd"
## Stand in front of Su or brush through a roadside clock. A tuft that
## made it into the hat survives a save, a jump, and a new morning.
var r
var meadow
var v
var b
var game_day=1
var palm=.0
var lip=100.
var focus=100.
var pail=100.
var reach=.0
var saved_moments={}
func take(label,who,where,eye,fov=29.):
    if saved_moments.has(label):return
    saved_moments[label]=true
    p.stage=who.global_position if who!=null else Vector3.ZERO
    if who!=null:
        where=who.to_global(where)-p.stage
        eye=who.global_basis*eye
    await shot(label,eye,where,fov)

func resume(label):
    g.save_game(false)
    var other=Game.Book.new()
    var save=JSON.parse_string(JSON.stringify(g.saved))
    check(other.restore(save),"parse "+label)
    check(other.nursery==b.nursery and b.windseed==other.windseed,"garden "+label)
    check(other.tender==b.tender and other.got_fruit()==b.got_fruit(),"hands "+label)
    var data=other.save_data()
    for q in [[1,110,0,0],[0,0,0],[1,3530,11],[1,"?",-5],[1,52,.71]]:
        data.nursery=[q]
        check(not other.restore(data),"corrupt coordinates "+str(q))
        check(other.nursery==b.nursery,"no half-applied garden")
    data.erase("nursery")
    data.erase("windseed")
    check(other.restore(data) and not other.windseed and other.nursery.is_empty(),"old save")
func end_day():
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    for j in 3:
        b.shake(j)
        b.gather(j*2)
        b.gather(j*2+1)
    for item in [0,0,1,1]:b.add(item)
    check(b.pack() and b.bake(2) and b.set_out(),"one tray")
    while b.remaining_slots().size()>0:
        var n=b.sold.size()
        for j in b.remaining_slots():
            if b.tray[j]==b.order():
                b.sell(j)
                break
        if b.sold.size()==n:break
    if b.day==1:
        check(b.mend(),"the little bell")
        b.home=true
        b.rang=true
        b.letters=[4]
    check(b.dawn(),"new day")

func measure():
    var toward=v.to_global(v.bone("HandL")*r.PAIL)
    palm=maxf(palm,r.can.global_position.distance_to(toward))
    var wait=v.to_global(v.bone("HandR")*r.PINCH)
    if r.clock.visible:palm=maxf(palm,wait.distance_to(r.clock.global_position))
    var head=v.bone("Head")
    var mouth=v.to_global(head*Vector3(.0,.031,.142))
    lip=minf(lip,mouth.distance_to(r.focus))
    var cheek=v.to_global(head*Vector3(.0,.074,.0))
    focus=minf(focus,cheek.distance_to(r.focus))
    for s in ["L","R"]:
        var ankle=v.to_global(v.bone("Thigh"+s)*Vector3(.0,-.166,.0))
        var gap=r.can.to_local(ankle)
        gap.y=.0
        pail=minf(pail,gap.length())
    check(meadow.flight.size()<=meadow.LIMIT,"particle limit")
    if r.lift>.87:reach=maxf(reach,r.focus.distance_to(mouth))
func find_su():
    var q=g.crowd.people.su
    var pose=Vector3.BACK.rotated(Vector3.UP,q.face)
    var pos=v.position+pose*1.713
    g.hero.warp(g.land.at(pos.x,pos.z),q.face-PI)
    if "wait" in flags:
        g.lens.snap_angle(q.face-PI,.169,3.146)
        g.lens.pursuit(.0)
        spend(2.13)
        check(r.count==0 and r.age<.0,"keep the seed until she turns")
    g.lens.snap_angle(q.face-.393,.17,3.146)
    g.lens.pursuit(.0)
    var last=-1.
    var delight=.0
    for i in ceili(6./step):
        g.advance(step)
        if not r.working:continue
        measure()
        if b.windseed:delight=maxf(delight,x.joy)
        if i==ceili(.3/step):
            await take("pail",v,Vector3(.077,.89,.0),Vector3(-1.184,.047,2.313),39.)
            await take("pot",v,Vector3(.227,.632,.0),Vector3(.621,.141,1.373),34.)
        var t=r.age
        if t>1.2 and t<2.:check(r.rack.is_visible_in_tree(),"in frame")
        if t>-1.:
            for n in [.42,.862,1.234,1.41,1.61,1.998,2.341,2.69,3.36,3.767]:
                if last<n and t>=n:
                    if "trace" in flags:
                        var mouth=v.to_global(v.bone("Head")*Vector3(.0,.028,.129))
                        print("Su ",n," gap ",mouth.distance_to(r.focus)," hand ",v.to_local(r.clock.global_position)," bud ",v.to_local(r.focus)," flight ",meadow.flight.size()," ",b.windseed)
                    var label="blow"+str(roundi(n*100))
                    if n>1.22:await shot("live"+str(roundi(n*100)))
                    await take(label,v,Vector3(-.091,1.224,.141),Vector3(-.736,.01,1.491),30.7)
                    if n>2.33:
                        await take("face"+str(roundi(n*100)),x,Vector3(.0,1.239,.0),Vector3(1.166,.354,1.436),26.4)
                    if n>1.38:
                        await take("two"+str(roundi(n*100)),v,Vector3(-.016,1.069,.811),Vector3(-2.857,.281,.177),33.7)
        last=t
    print("Round ",r.count,"  hands ",palm," lip ",lip," cheek ",focus,"  folded ",reach," can ",pail,"  seeds ",meadow.done,"  hat ",b.windseed)
    if game_day==3:
        check(not r.clock.visible and r.can.visible and g.rain.rain>.57,"rain cover")
        await take("rain",v,Vector3(.02,1.,.0),Vector3(-1.218,.31,2.921),41.)
        return
    check(r.count==1 and meadow.done==meadow.COUNT,"one breath")
    check(palm<.0031,"hand contact")
    check(lip>.064 and lip<.283 and focus>.204,"space in front of lips")
    check(pail>.197,"pail and apron")
    check(b.windseed and meadow.brim.is_visible_in_tree(),"take one along")
    check(meadow.taken==1 and meadow.done==54,"count")
    check(delight>.71,"smiles after the tuft lands")
    check(g.prints.where()=="帽檐上的小伞","seed caption")
    await take("brim",x,Vector3(.0,1.361,.0),Vector3(1.117,.571,1.216),28.73)
    resume("silk")
func scatter():
    var first=meadow.flowers[0]
    var target=first.perch.position
    g.hero.warp(target+Vector3(.04,.0,.157),-1.167)
    g.lens.snap_angle(.21,.265,3.317)
    g.lens.pursuit(.0)
    spend(.72)
    await take("stem",null,target+Vector3.UP*.233,Vector3(-.676,.161,-.633),31.)
    h.press(KEY_SPACE)
    spend(.392)
    check(meadow.meet>=1 and meadow.pushed>0,"send up a cloud")
    await take("gust",null,target+Vector3.UP*1.083,Vector3(.83,.127,3.612),43.)
    spend(1.57)
    print("Gust ",meadow.meet," seeds ",meadow.done," breeze ",meadow.pushed," caught ",b.windseed)
    if game_day==3:
        check(not b.windseed and meadow.done<=16,"only a few in rain")
        return
    check(b.windseed and meadow.brim.visible,"a seed on the hat")

func jump():
    var spot=Vector3.INF
    for root in meadow.roots:
        spot=meadow.sod(root,.89)
        if spot.is_finite():break
    check(spot.is_finite(),"grass")
    if not spot.is_finite():return
    g.hero.warp(spot,-.483)
    g.lens.snap_angle(.84,.29,3.214)
    g.lens.pursuit(.0)
    spend(.144)
    if g.touch and DisplayServer.get_name()!="headless":
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
        var point=Vector2(g.ui.W-87.,g.ui.H-101.)
        h.down(37,point,false,true)
        check(h.jump_id==37,"touch jump")
        h.up(37,point)
    elif "pad" in flags:
        h.gamepad(JOY_BUTTON_X,true)
        h.gamepad(JOY_BUTTON_X,false)
    else:h.press(KEY_SPACE)
    spend(.296)
    check(not g.hero.grounded and b.windseed and meadow.jumping,"rise")
    spend(.627)
    check(g.hero.grounded and not b.windseed and b.nursery.size()==1,"land a seed")
    var money=b.tender
    await take("fall",null,spot+Vector3.UP*1.063,Vector3(.641,.416,2.893),39.)
    spend(3.)
    check(b.nursery.size()==1 and b.tender==money,"free")
    if not b.nursery:return
    var plant=meadow.flowers[-1]
    var anchor=plant.perch.position
    check(not plant.mature and b.nursery[0][0]==b.day,"a new sprout")
    var base=g.land.at(anchor.x+.36,anchor.z+.69)
    g.hero.warp(base,-2.83)
    spend(.24)
    await take("first",null,anchor+Vector3.UP*.161,Vector3(.73,.219,-.787),24.)
    resume("first day")
    if game_day==1:check(x.desired_load and x.vessel=="Saltbread","still a bread errand")
    end_day()
    g.sync()
    spend(.721)
    check(meadow.flowers[-1].mature and meadow.flowers[-1].perch.position.distance_to(anchor)<.018,"overnight")
    await take("next",null,anchor+Vector3.UP*.212,Vector3(.73,.219,-.787),28.)
    resume("new morning")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="seed"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
        if opt.begins_with("day="):game_day=int(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    f=g.film
    p=f.porch
    x=g.hero.body
    h=g.hands
    g.touch="touch" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    g.play()
    f.skip()
    b=g.book
    while b.day<game_day:end_day()
    if "apron" in flags:b.clothes=1
    if "sailor" in flags:b.clothes=2
    if game_day>1:g.sync()
    r=g.flower_round
    v=r.florist
    meadow=r.field
    print("Clocks ",meadow.roots)
    check(meadow.roots.size()>=7,"grass verge")
    if "road" in flags:await scatter()
    else:await find_su()
    if game_day!=3:await jump()
    print("Dandelions ",calls," checks, ",bad," errors")
    g.sound.stop_all()
    await create_timer(.171).timeout
    quit(1 if bad else 0)
