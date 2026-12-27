extends "res://tests/biker.gd"
## Two real days after the return whistle. Build later mornings with
## legal orders and actual sales, then follow the street, not a camera rig.
const Day=preload("res://systems/day_pass.gd")
const Paper=preload("res://actors/bread_cat.gd")
const FOUR=[0,1,1,0,2,1]
const THREE=[0,1,0,0,2,2]
const FAMILY=[1,0,2,1,2,0]
const LATER=[[1,1,0,2,0,2],[0,1,1,2,0,2],[0,0,1,2,2,0],[0,1,0,2,2,1],[0,1,0,1,2,2],[0,1,0,1,0,2]]
var person=4

static func book_and_bake(q,picks):
    if not Pass.board(q,picks.duplicate()):return false
    for i in 6:
        if picks[i] and not Pass.punch(q,i,picks[i]):return false
    if not Pass.confirm(q):return false
    q.rides+=1
    q.milled=true
    for i in 3:
        q.shake(i)
        q.gather(2*i)
        q.gather(2*i+1)
    var menu=[0,0,0] if q.day==5 else [0,1,0,1]
    for item in menu:
        if not q.add(item):return false
    if not q.pack() or not q.bake(3) or not q.set_out():return false
    for n in q.tray.size():
        for i in q.remaining_slots():
            if q.tray[i]==q.order():
                if not q.sell(i):return false
                break
    return q.dawn() and Game.Book.new().restore(q.save_data())

static func edition(i,later=false):
    var q=Game.Book.new()
    if not q.restore(Day.record("echo")) or q.bags!=49:return {}
    q.wheels[3]=false
    if not book_and_bake(q,FOUR if later or i<0 else THREE):return {}
    if q.bags!=(72 if later or i<0 else 73) or q.tender!=42 or Paper.address(q)!=-1:return {}
    if not book_and_bake(q,[1,0,2,0,2,0] if later and i>=3 else FAMILY):return {}
    if later:
        if not book_and_bake(q,LATER[i]):return {}
    elif q.tender!=(63 if i<0 else 64) or q.bags!=(99 if i<0 else 100):return {}
    if Paper.address(q)!=i:return {}
    return q.save_data()

func study():
    var rows=Pass.all(4).all
    var summer=Pass.all(5).all
    var wins=0
    var family_wins=0
    var best_full=0
    var row_count=0
    for v in rows:
        for w in summer:
            row_count+=1
            var n=49+v[1]+w[1]
            if n>=100:wins+=1
            if w[0][0] and w[0][2] and w[0][3] and w[0][4]:
                if v[3]==4:best_full=maxi(best_full,n)
                if n>=100:
                    family_wins+=1
                    check(v[0]==THREE and w[1]==27 and n==100,"family plan")
    check(row_count==7332 and wins==34 and family_wins==2 and best_full==99,"both objectives")
    check(not edition(-1).is_empty(),"99 at breakfast")
    for i in 6:
        check(not edition(i,true).is_empty(),"crossing for address "+str(i))

func snap(id):
    # The map and the parcel controls must have been drawn before
    # testing a tap, even if no screenshot of this moment was requested.
    if real_taps and id in ["map","buttons","station"] and not ("all" in flags or id in flags):
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
    else:await super.snap(id)

func close_book():
    if use_pad:controller(JOY_BUTTON_B)
    elif use_touch:h.invoke("rider@back")
    else:h.press(KEY_ESCAPE)

func play():
    var orig=edition(person,"later" in flags)
    if not orig:
        printerr("FAIL no edition ",person)
        errors+=1
        return
    if "print" in flags:orig.emblem=[[0,0,5,0,256,256],[0,3,2,5,352,375]]
    if "sixth" in flags:orig.tutorial.append("first_coach")
    if "unmet" in flags:orig.vanes&=~(1<<person)
    await enter(orig)
    if "study" in flags:study()
    bike=g.milk
    advance(1.839)
    if not check(bike.offered() and b.bags>=100 and loaded(),"morning"):return
    purse=b.tender
    var sold=b.bags
    var n=Sheet.remaining(b)
    if not await seat():return
    var cat=bike.parcels.cat
    check(cat.target==person and cat.parcel==bike.vehicle.bags[bike.vehicle.numbers.find(person)],"bag assigned")
    await snap("assigned")
    if "entrust" in flags:
        h.press(KEY_X)
        h.press(KEY_E)
        advance(.41)
        check(b.run_sheet[2] and cat.target==-1 and cat.face==null and b.bags==sold and b.tender==purse and loaded(),"Pu protects the till")
        return
    h.press(KEY_1+person)
    advance(.41)
    if not check(bike.focus==person,"pick street"):return
    if not await deliver(0):return
    cat=bike.parcels.cat
    if not check(cat.target==person and cat.parcel==bike.parcels.lots[person],"delivery switch"):return
    if "unmet" in flags:
        if not check(not cat.present(bike) and bike.call_at()==person and not Sheet.answered(b,person) and loaded(),"ask the neighbour first"):return
        await ring()
        advance(.247)
        if not check(not cat.present(bike) and bike.fan.who==person and not cat.watching,"paper windmill"):return
        await snap("reply")
        for k in 190:
            advance(.074)
            if bike.fan.who<0 and bike.fan.gleam<0:break
        if not check(Sheet.answered(b,person) and g.saved.vanes==b.vanes and loaded(),"a petal before a cat"):return
    if not check(cat.present(bike),"paper cat ready"):return
    await ring()
    advance(.857)
    if not check(cat.watching and g.lens.style=="frame" and cat.turns==1,"look"):return
    check(g.moments.iris.lens.visible==(g.prefs.quality>0),"iris")
    check(cat.showing==1. and cat.flap.min()>.76,"two open ears")
    print("PAPER ",person," angle ",cat.offset," pos ",pos(cat.tap())," at ",bike.where()," #",sold," cash ",purse)
    await snap("look")
    if "minimal" in flags:return
    for i in [2,0,1,3]:
        var key=["paw0","paw1","kitten","chime"][i]
        if use_touch and real_taps:
            advance(.344)
            g.ui.queue_redraw()
            await process_frame
            await RenderingServer.frame_post_draw
            var at=pos(cat.tap(i))
            if not check(g.ui.hit_at(at)=="rider@"+key,"registered "+key):return
            tap(at)
        elif i==2:await ring()
        else:h.invoke("rider@"+key)
        if not check(cat.action==i,"play "+key):return
        advance(.368)
        if i<2:check(cat.reach[i]>.56 and cat.reach[1-i]<.23 and cat.smiling[i].visible and cat.eyes[1-i].visible,"wink "+key)
        if i==2:check(cat.smiling[0].visible and cat.smiling[1].visible,"nose")
        await snap(key)
        advance(.326)
    if not check(cat.watching and cat.turns==5 and loaded() and b.tutorial.count(Paper.KEEPSAKE)==1,"repeat"):return
    g.panel("pause")
    var t=cat.age
    advance(1.364)
    check(cat.watching and t==cat.age,"hold")
    g.panel("")
    advance(.411)
    close_book()
    advance(.608)
    if not check(bike.ready() and not cat.watching and g.lens.style=="follow" and not g.moments.iris.lens.visible,"back"):return
    check(cat.showing==.0,"folded")
    await ring()
    advance(.635)
    if "timeout" in flags:
        advance(9.864)
        check(not cat.watching and g.lens.style=="follow","expiry")
        await ring()
        advance(.719)
    if "leave" in flags:
        if real_taps:
            await snap("buttons")
            button("rider@back")
            advance(.44)
        if not await park_here():return
        check(not cat.watching and not g.moments.iris.lens.visible,"parked iris")
        if "sixth" in flags:await reunion()
        return
    if "guide" in flags:
        await guide()
        advance(.352)
        check(bike.road.waiting and not cat.watching and not g.moments.iris.lens.visible,"ride away")
        while bike.road.waiting and ticks<710:
            g.advance(.078)
            ticks+=1
        advance(.735)
        await ring()
        advance(3.924)
        check(Sheet.remaining(b)==n-2 and not cat.present(bike),"other kerb")
    else:
        h.keys[KEY_W]=true
        advance(.746)
        h.keys.clear()
        check(not cat.watching and not g.moments.iris.lens.visible and not cat.present(bike),"pedal")
    check(b.bags==sold and b.tender==purse and loaded(),"one settlement")

func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=use_touch and not headless and "real" in flags
    prefix="hundred"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
        if f.begins_with("guest="):person=int(f.substr(6))
        if f.begins_with("fps="):delta=1./int(f.substr(4))
    await play()
    if is_instance_valid(g):g.sound.stop_all()
    print("HUNDRED ",count," passed ",errors," failed")
    quit(1 if errors else 0)

func reunion():
    # A second day is not required. From a completed delivery save, walk
    # over to the station again and look behind the little funnel.
    g.save_game(false)
    var save=JSON.parse_string(JSON.stringify(g.saved))
    var cash=b.tender
    var bags=b.bags
    await enter(save)
    if not check(Paper.KEEPSAKE in b.tutorial,"paper stamp kept"):return
    if not await launch():return
    advance(.73)
    var c=trip.coach
    check(c.available(trip) and c.fare.taken(trip),"new driver")
    if use_pad:controller(JOY_BUTTON_RIGHT_STICK)
    elif use_touch:h.invoke("supper@coach")
    else:h.press(KEY_G)
    advance(1.181)
    if not check(c.active and c.solved and c.fare.cat and c.fare.cat.watching,"perched on the funnel"):return
    var cat=c.fare.cat
    check(cat.showing==1. and cat.eyes[0].visible and cat.flap[1]>.91,"awake on the engine")
    await snap("driver")
    advance(.633)
    check(cat.smiling[0].visible and not cat.eyes[0].visible and cat.smiling[1].visible,"driver beams")
    advance(.703)
    check(cat.eyes[0].visible and cat.eyes[1].visible,"opens eyes again")
    for i in 4:
        if real_taps:
            g.ui.queue_redraw()
            await process_frame
            await RenderingServer.frame_post_draw
            var p=c.fare.address(trip).get_center()
            if not check(g.ui.hit_at(p)=="supper@sixth","sixth button"):return
            tap(p)
        elif use_touch:h.invoke("supper@sixth")
        elif use_pad:controller(JOY_BUTTON_X)
        else:h.press(KEY_6)
        advance(.346)
        if not check(cat.action==i and c.fare.visits==i+1,"responsive engineer"):return
        await snap("song"+str(i))
        advance(.482)
    h.press(KEY_ESCAPE)
    advance(.572)
    h.press(KEY_ESCAPE)
    advance(.381)
    check(b.bags==bags and cash==b.tender and g.mode=="field" and not g.moments.iris.lens.visible and loaded(),"keepsake only")
