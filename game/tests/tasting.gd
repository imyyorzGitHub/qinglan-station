extends "res://tests/sales.gd"
## The optional close-up should never obligate a second purchase, and
## choosing to cool the pastry must not change the price.
var guest=""
var hold=false
func run():
    args=OS.get_cmdline_user_args()
    for v in args:
        if v.begins_with("fps="):dt=1./float(v.substr(4))
        if v.begins_with("prefix="):prefix=v.substr(7)
        if v.begins_with("guest="):guest=v.substr(6)
        if v.begins_with("day="):d=int(v.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.play()
    g.film.skip()
    g.touch="touch" in args
    g.hands.pad="pad" in args
    g.prefs.large="large" in args
    g.prefs.reduced="reduced" in args
    b=g.book
    till=g.galley.cash_register
    b.day=d
    b.home=d>1
    b.rang=b.home
    b.repaired=b.home
    b.gates=[0,2,0]
    b.delivered=true
    b.water=true
    b.milled=true
    b.picked=[true,true,true]
    b.phase=b.BAKED
    b.warmth=1 if "low" in args else 3
    b.tray=[0,0,0] if "pies" in args else [1,1,1,1] if "rolls" in args else [1,0,0,1]
    b.tender=0
    g.sync()
    g.hero.warp(g.town.landmarks.counter)
    step(.576)
    g.quest.shop()
    step(.616)
    g.back()
    var menu=g.taste
    for row in b.tray.size():
        for i in ceili(8.17/dt):
            if g.crowd.can_serve() and g.quest.sold_time<=.0:break
            step(dt)
        check(g.crowd.can_serve(),"reach the counter")
        step(.633)
        var key=g.crowd.order_key()
        var slot=-1
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                slot=k
                break
        var reserved=d==1 and row==b.tray.size()-1
        var keep=not "away" in args and (guest=="" or key==guest) and not reserved
        check(menu.invited==(d==1 and row==0),"only Pu on first day")
        if menu.invited!=keep:
            if g.hands.pad:g.hands.gamepad(JOY_BUTTON_LEFT_STICK,true)
            else:g.hands.press(KEY_V)
        check(menu.invited==keep,"change mind")
        if guest=="" or key==guest:await snap(key+"0")
        var pastry=g.galley.bread_slots[slot]
        var angle=b.price(b.order())
        g.quest.serve(slot)
        total+=angle
        var snack=g.crowd.people[key].snack
        if reserved:
            check(snack==null and not menu.active and b.tender==total,"save this one")
            step(1.461)
            check(is_instance_valid(pastry) and pastry.visible,"untouched")
            break
        check(snack!=null and snack.item==pastry and b.tender==total,"same parcel")
        if not snack:break
        var waiting=Vector3.ZERO
        var second=null
        if row<b.tray.size()-1:
            second=g.crowd.people[g.crowd.order_key()]
            waiting=second.actor.position
        hold=not "hot" in args and (row%2==0 or "allcool" in args)
        var last=.0
        if keep:
            var times=[.668,.927,1.33,1.686,2.09,2.371,2.746,2.914,3.054,3.18,3.273,3.374,3.453,3.562,3.792,4.137,4.451,4.68,5.046,5.314]
            for j in times:
                var t=j+snack.lag if j>=1.583 else j
                step(t-last)
                last=t
                var label=key+str(roundi(j*100.))
                await snap(label)
                if j>=.927:
                    check(menu.active and snack.close and g.lens.cam.near<1.06,"show first bite")
                    if second!=null:check(second.actor.position.distance_to(waiting)<.109,"give the customer room")
                if j==.927:
                    if "skip" in args:
                        g.hands.press(KEY_E)
                        check(not menu.active and g.mode=="counter","back to serving")
                        break
                    g.hands.press(KEY_1)
                    g.hands.press(KEY_2)
                    check(b.sold.size()==row+1 and b.tender==total,"no extra sales")
                    if hold:clutch(true)
                    if "clean" in args:g.hands.press(KEY_H)
                if j==2.09 and hold:
                    check(menu.fan.visible and menu.waves>0,"moving fan")
                    g.panel("pause")
                    step(.475)
                    check(absf(snack.time-t)<.01,"frozen for pause")
                    g.back()
                    clutch(true)
                    if "clean" in args:g.hands.hidden=true
                if j==2.371:clutch(false)
                if j==3.18:
                    check(snack.tasted and snack.broken.visible and not snack.start_faces[0].visible,"break the pastry")
                    check(snack.cold==hold and snack.hot!=hold or "low" in args,"different temperatures")
                    if "close" in args:await near(snack,key+"lip")
                if j==3.453 and "close" in args:await near(snack,key+"snap")
                if j==4.137:
                    check(snack.crumbs==6 and g.prints.where().contains("第一口"),"crumbs and caption")
                    if "close" in args:await near(snack,key+"hand")
                if j==5.314:check(not menu.fan.visible,"fan down")
            if not "skip" in args:
                check(snack.touches>0 and snack.mouth_error<.0015,"lips on the edge")
                check(snack.peak<.007 and snack.wipe_gap<.005,"hands follow the paper and mouth")
            print("TASTE ",key," ",snack.portion," hold ",hold," heat ",snack.heat," relief ",snack.relief," cold ",snack.cold," hand ",snack.peak*1000.," mm lips ",snack.mouth_error*1000.," mm wipe ",snack.wipe_gap*1000.," mm n=",snack.touches," flaps ",menu.waves)
            step(.46)
            check(not menu.active and not g.hands.hidden and g.lens.cam.near>1.09,"reset view")
        else:
            step(1.453)
            check(not menu.active and not menu.watching,"take away")
        check(not g.moments.iris.lens.visible,"ordinary counter lens")
        check(b.tender==total and till.target==total,"cash registered")
    step(7.961)
    check(menu.running.is_empty() and not menu.active and not menu.watching,"clear customers")
    check(g.mode=="field" and b.phase==b.CLOSED and b.tender==b.projected(),"sold out")
    for key in g.crowd.CUSTOMERS:check(g.crowd.people[key].snack==null,"released")
    print("TASTING ",passed," checks ",errors," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.231).timeout
    quit(1 if errors>0 else 0)

func clutch(on):
    var h=g.hands
    if g.touch:
        var origin=Vector2(439,377)
        if on:
            h.down(4,origin,false,true)
            h.drag(4,origin+Vector2(43,54),Vector2(43,54))
        else:h.up(4,origin)
    elif h.pad:h.gamepad(JOY_BUTTON_X,on)
    else:
        if on:
            h.keys[KEY_SPACE]=true
            h.press(KEY_SPACE)
        else:h.keys.erase(KEY_SPACE)

func near(s,label):
    var m=s.look().lerp(s.item.global_position,.49)
    var eye=m+s.v.global_basis*Vector3(.582,.137,.223)
    await snap(label,[eye,m,32.])
