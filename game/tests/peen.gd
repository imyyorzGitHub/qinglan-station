extends "res://tests/porch.gd"
## Check mobile and desktop cadence, hand-to-tool contact and the two
## currencies. The job can be cut at any moment before delivery.
const Tale=preload("res://systems/tale.gd")
var op
var tao
var book
var debt=2
var strikes=0
var high=.0
var last_height=.0
func sample(t,group):
    var n=ceili(t/step)
    for i in n:
        g.advance(t/n)
        if op.working:
            var altitude=op.mallet.position.y-op.point.y
            if op.impact:
                strikes+=1
                check(op.mallet.position.distance_to(op.point)<.0003 and absf(op.mallet.rotation.x)<.0001,"flat on the copper")
                check(op.current_gap<.0006,"tools in both hands on contact")
                await shot(group+str(strikes))
            if op.extended>.999 and (not op.close or op.age<2.22):
                check(altitude>-.0004,"above the rim")
                if altitude>high+.0003:
                    high=altitude
                if "detail" in flags and op.current_gap>last_height+.00001:
                    print("%s gap %.5f at %.3f  max "%[group,op.current_gap,op.age],op.gaps," hammer ",op.mallet.position)
                    last_height=op.current_gap
func report_group(group):
    print(group,"  ",strikes," strikes ",op.samples," tool contacts. Height %.2f m, maximum grip error %.4f mm, palms %.4f mm"%[high,op.max_gap*1000.,op.finger_miss*1000.])
    check(op.max_gap<.00061 and op.samples>9,group+" grips")
    if group=="job":check(op.child_count>20 and op.finger_miss<.00061,"fingers on the bench")
    last_height=.0
    high=.0
    strikes=0
    op.samples=0
    op.max_gap=.0
func view(key,pos,at=Vector3(.0,1.097,.21),zoom=41.3):
    await shot(key,op.root.basis*pos,op.root.to_global(at)-p.stage,zoom)
func take_to_docks():
    g.play()
    g.film.skip()
    g.hero.warp(g.land.at(3.226,28.614),.0)
    g.field(-PI,.0)
    await sample(1.79,"work")
    await shot("pier")
    await view("bench",Vector3(.893,.412,2.364))
    await view("plan",Vector3(1.003,1.483,-.826),Vector3(-.01,.921,.538))
    await view("sea",Vector3(-.92,.496,1.63),Vector3(-.14,1.211,.619))
    await sample(.201,"work")
    await view("pliers",Vector3(.232,.31,.408),op.jaw.transform*op.HANDLE)
    await view("peen",Vector3(-.314,.182,.391),op.mallet.transform*op.GRASP)
    await view("bar",Vector3(.414,.538,.823),Vector3(-.119,1.146,.413))
    await view("warm",Vector3(1.121,.419,2.47),Vector3(-.087,1.113,.447),43.8)
    await view("smith",Vector3(1.742,.17,1.706),Vector3(.0,1.059,.045))
    await sample(5.21,"work")
    check(strikes==7 and high>.229,"cadence at work")
    g.hero.warp(g.land.at(3.06,33.204),.596)
    await sample(1.269,"work")
    await shot("ready")
    check(not op.working and op.mallet.position.distance_to(op.REST)<.0001,"greets, tools away")
    report_group("work")
    g.quest.interact("dock")
    spend(1.693)
    await shot("deliver")
    f.advance(true)
    spend(.623)
    await shot("petal")
    spend(.717)
    await shot("touch")
    await view("blossom",Vector3(.157,.156,-.941),op.root.to_local(tao.item_spot.global_position),36.)
    f.advance(true)
    spend(1.328)
    await shot("price")
    f.advance(true)
    spend(.619)
    await shot("idea")
    f.skip()
    spend(1.661)
    await shot("return")
    check(book.delivered and tao.carry==null,"bread eaten")
    check(g.nav.navigable(op.shop,.283) and g.nav.navigable(g.town.landmarks.dock),"jetty accessible")
func deal():
    book.water=true
    book.gates=[0,2,0]
    book.milled=true
    book.picked=[true,true,true]
    book.shaken=7
    book.fruit_bits=63
    for i in 4:check(book.add(book.PIE if i<2-debt else book.ROLL),"make bread")
    check(book.pack() and book.bake(3) and book.set_out(),"go to market")
    while book.phase==book.OPEN:
        for j in book.remaining_slots():
            if book.tray[j]==book.order():
                check(book.sell(j)>0,"sell")
                break
    check(book.tender==10-debt,"today's till")
    for j in debt:check(book.shell(5+j),"fired clay")
    check(Game.Book.new().restore(book.save_data()),"valid before paying")
    g.sync()
    g.update_hour(true)
    g.hero.warp(g.land.at(3.031,32.714),.232)
    spend(.79)
    g.quest.interact("dock")
    spend(.882)
    await shot("ask")
    check(f.id=="repair" and not book.repaired,"returning customer")
    f.advance(true)
    check(op.close and tao.carry!=null,"smith at the bench")
    if "cut" in flags:
        spend(.436)
        f.skip()
    else:
        await sample(.372,"hit")
        await shot("coins")
        await sample(.13,"hit")
        await shot("shoulder")
        await view("raise",Vector3(-.514,.106,-.117),op.mallet.transform*op.GRASP,42.7)
        await view("hold",Vector3(.578,.125,-.012),op.jaw.transform*op.HANDLE,42.7)
        await view("up",Vector3(-.62,.467,.622),Vector3(-.146,1.194,.431))
        await view("right",Vector3(-.837,.113,.314),Vector3(-.146,1.244,.371))
        await sample(.309,"hit")
        await shot("turn")
        var paid=0
        var clay=0
        for c in op.coins:
            if c.visible:paid+=1
        for q in op.shells:
            if q.visible:clay+=1
        check(paid==10-debt and clay==debt and book.earned==debt and book.tender==10-debt,"exact tender")
        await sample(.314,"hit")
        await shot("wrist")
        await sample(.214,"hit")
        await shot("release")
        await view("above",Vector3(-.39,.977,.091),Vector3(.0,1.064,.478))
        await sample(.352,"hit")
        await shot("swing")
        await sample(.58,"hit")
        await shot("seal")
        check(strikes==3 and op.count==3 and high>.23,"finished")
        await sample(.213,"hit")
        await shot("listen")
        await sample(.518,"hit")
        await shot("leave")
        await sample(.45,"hit")
        await shot("look")
        await sample(.65,"hit")
        await shot("done")
        for j in 2:check(op.hook[j].visible==(j<debt),"threaded shell "+str(j))
        check(strikes==3 and book.trades==0,"no repeat charge")
        report_group("job")
        f.advance(true)
        check(not op.close and f.sender==tao and tao.carry.visible,"ready for collection")
        for j in 80:
            g.advance(1./60.)
            if j in [4,13,26,35,46,58,76]:await shot("pass"+str(j))
        f.advance(true)
    spend(.946)
    await shot("basket")
    await view("pendant",Vector3(.594,.141,.651),Vector3(-.255,1.46,.741))
    await view("carry",Vector3(.073,.21,-.736),op.root.to_local(x.item_spot.global_position),37.)
    check(g.mode=="field" and book.repaired and book.tender==0 and book.earned==0 and book.trades==debt,"paid once")
    check(x.desired_load and x.carry!=null and tao.carry==null,"bell in her hands")
    for j in 2:check(op.hook[j].visible==(j<debt),"returned shells")
    check(not op.close and not op.flower.visible,"shot cleared")
    g.save_game()
    var reloaded=Game.Book.new()
    check(reloaded.restore(g.saved) and reloaded.repaired and reloaded.trades==debt,"saved trade")
    g.sync()
    spend(.771)
    check(x.vessel=="Copper","loaded with tongue")
    for j in 2:check(op.hook[j].visible==(j<debt),"permanent shells")
    check(g.quest.seek("bell",true),"can leave the bench")
    for n in 440:
        if g.mode!="field":break
        g.advance(.061)
    check(g.mode=="chime","all the way to the bell")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="peen"
    for opt in flags:
        if opt.begins_with("prefix="): prefix=opt.substr(7)
        if opt.begins_with("fps="): step=1./float(opt.substr(4))
        if opt.begins_with("debt="): debt=int(opt.substr(5))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    book=g.book
    f=g.film
    x=g.hero.body
    tao=g.crowd.where("tao")
    p=f.porch
    op=g.smith
    if "reduced" in flags:g.prefs.reduced=true
    if "large" in flags:g.prefs.large=true
    await take_to_docks()
    await deal()
    print("Quay: ",calls," checks, ",bad," failed")
    g.sound.stop_all()
    await create_timer(.19).timeout
    quit(1 if bad else 0)
