extends "res://tests/ten.gd"
## One counter, changing prices. Run after tariffs.gd to exercise the
## actual shutters, roll handles, input, cancellations and quick handoff.
const Offer=preload("res://systems/offer.gd")
const Promises=preload("res://systems/promises.gd")
var wallet=0
func verify(amount):
    confirm(t.count==amount and t.count==b.projected(),"turnover")
    confirm(b.tender==wallet,"no real money while preparing")
    for i in 10:
        var latch=t.tokens[i]
        var kind=t.rate.cap(i)
        confirm(latch.finish==kind,"right face")
        if kind!="":confirm(latch.stamp.visible and latch.stamp.get_child_count()==1,"enamel back")

func market(day,row):
    b.day=day
    w.reset()
    b.tray=[]
    b.postbook=[]
    k.refresh()
    spend(.13)
    confirm(not t.shown,"no ticket yet")
    var offer=Offer.new()
    offer.set_day(b)
    var stamp=Offer.record(b.FAIRS,b.season())
    offer.flour=stamp.flour
    offer.fruit=stamp.fruit
    confirm(offer.stamp_ticket(b),"stamp "+str(day))
    spend(.22)
    await next_frame()
    confirm(t.ready_to_use(g) and t.rate.ticketed,"today's shutters")
    for i in 10:confirm(t.at(cam,mark(i))==i and g.ui.hit_at(mark(i))=="","touchable "+str(i))
    await shot("empty"+str(day))
    if "invite" in flags and day==5:
        confirm(Promises.receive(b,2),"one of each")
    for item in row:
        q.mixing(item)
        spend(.449)
    spend(2.47)
    await next_frame()
    await shot("day"+str(day))
    await shot("detail"+str(day),Vector3(.001,.634,.692),Vector3(.0,.943,.407),39.)

func drag_half(to,abandon):
    var start=mark(8)
    press(start,true)
    spend(.061)
    for n in 9:
        move(start.lerp(to,(n+1.)/9.)+Vector2.UP*27.*sin(PI*(n+1.)/9.))
        spend(.044)
        if n==5:await shot("hand")
    confirm(w.moving and w.type=="crescent" and w.target==3 and w.plan.get("amount")==15,"matching halves")
    confirm(w.tally.halves.holding!=g.prefs.reduced,"physical preview")
    if "invite" in flags:confirm(w.plan.get("order","")=="预订会缺 1 只卷","warning before release")
    await shot("drag")
    press(to,false,abandon)
    if abandon:
        spend(.487)
        confirm(not w.tally.halves.holding and w.tally.halves.joined<.0,"clear cancelled drag")
        confirm(w.plan.is_empty() and b.tray==[0,0,1,1],"keep both rolls")
        verify(14)

func run():
    await ready_board()
    g.saving_disabled=true
    b.home=true
    wallet=b.tender
    t=w.tally
    hands=g.hands
    cam=g.lens.cam
    if "late" not in flags:
        await market(2,[1,1,1,1])
        verify(8)
        confirm(t.mask!=t.WHOLE and not t.rate.gap(),"two apricots left")
        hands.press(KEY_F)
        confirm(t.study>0. and t.arm<0,"spare is free")
        await shot("idle")
        spend(2.323)
        hit(mark(8))
        hit(plate(0))
        spend(.91)
        confirm(b.tray==[0,1,1,1],"change an order at no cost")
        verify(8)
        await market(3,[0,0,0])
        verify(12)
        confirm(t.mask!=t.WHOLE and not t.rate.gap(),"one dough left")
        hands.press(KEY_R)
        spend(1.051)
        verify(12)
        confirm(t.mask==t.WHOLE and not t.rate.gap(),"both arrangements work")
        await market(4,[0,0,0])
        verify(9)
        confirm(t.rate.idle==6 and not t.rate.difference,"unused flour worth three coins")
        hands.press(KEY_F)
        confirm(t.arm==3,"pricey dough")
        hands.press(KEY_ENTER)
        spend(1.081)
        verify(12)
    await market(5,[0,0,1,1])
    verify(14)
    confirm(t.mask==t.WHOLE and t.rate.idle==0 and t.rate.difference==2,"no spares, two halves")
    confirm(t.split_sun(8) and t.split_sun(9) and not t.split_sun(7),"exact pair")
    if "invite" in flags:
        confirm(t.rate.promised and t.rate.complete and t.rate.best==14 and Promises.fit(b),"promised roll")
        hands.press(KEY_F)
        spend(.22)
        confirm(t.arm<0,"do not suggest breaking a promise")
        spend(2.41)
    if "drag" in flags:
        await drag_half(mark(9),true)
        await drag_half(mark(9),false)
    elif "pad" in flags:
        pad_press(JOY_BUTTON_DPAD_DOWN)
        await next_frame()
        confirm(t.arm==8 and t.cursor==3,"pad selects spare half")
        await shot("armed")
        pad_press(JOY_BUTTON_A)
    elif "keys" in flags:
        hands.press(KEY_F)
        await next_frame()
        confirm(t.arm==8 and t.cursor==3,"keyboard selects spare half")
        await shot("armed")
        hands.press(KEY_4)
    else:
        hit(mark(8))
        await next_frame()
        confirm(t.first_roll()==2 and t.cursor==3,"choose one half")
        if "invite" in flags:confirm(t.warning(b)=="预订会缺 1 只卷","warning on the selected roll")
        await shot("armed")
        hit(plate(3) if "pastry" in flags else mark(9))
    confirm(b.tray==[0,0,0],"one pie from two rolls")
    var joint=t.halves
    spend(.154)
    await shot("taking")
    spend(.231)
    if not g.prefs.reduced:
        confirm(joint.joined>=.334 and joint.sun[0].visible and joint.sun[1].visible,"two physical halves")
        confirm(joint.sun[0].global_position.distance_to(joint.sun[1].global_position)<.0001,"star lined up")
    else:confirm(joint.joined<.0,"reduced motion")
    await shot("whole")
    await shot("sun",Vector3(.001,.614,.691),Vector3(.0,.968,.394),36.)
    verify(15)
    if "early" in flags:hands.press(KEY_R)
    spend(2.44)
    confirm(not joint.holding and joint.joined<.0 and joint.sun.all(func(x):return not x.visible),"no coin left behind")
    if "early" in flags:
        verify(14)
        hands.press(KEY_R)
        spend(2.44)
    await next_frame()
    await shot("full")
    confirm(not t.rate.gap() and t.mask!=t.WHOLE,"spare dough is free")
    verify(15)
    if "invite" in flags:
        confirm(not Promises.fit(b) and not t.rate.complete and t.reaction<0.,"no applause for a broken promise")
        hands.press(KEY_R)
        spend(1.32)
        confirm(Promises.fit(b) and t.rate.complete and h.delight>.45,"restore one of each")
        verify(14)
    q.quit_prep()
    spend(1.19)
    confirm(b.phase==b.PACKED and b.tender==wallet,"pack with no income")
    await finish()
