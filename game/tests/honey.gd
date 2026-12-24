extends "res://tests/bee.gd"
## Price, physical gesture, individual batch identity and atomic handoff.
func outing():
    if prefix=="tea":prefix="icing"
    if "from_garden" in flags:
        await super.outing()
        return
    if b.phase==b.CLOSED:b.dawn()
    check(b.place(b.HIVE,Vector3(5.,0.,4.),PI),"setup")
    b.Nectar.admit(b,1 if "little" in flags else 7)
    check(b.take_back(0),"move hive")
    await serve_honey()
func on_plate():
    var x=g.glaze
    if "drag" in flags:
        var slots=b.remaining_slots()
        var n=-1
        for i in slots:
            if b.tray[i]==b.order():n=i;break
        var p=g.lens.cam.unproject_position(g.galley.hand_positions(n))
        var q=g.craft.projected(x.vessel)
        keys.down(7,p,false,true)
        keys.drag(7,q,q-p)
        keys.up(7,q)
    elif "pad" in flags:
        keys.gamepad(JOY_BUTTON_Y,true)
        keys.gamepad(JOY_BUTTON_Y,false)
    elif "touch" in flags:keys.invoke("glaze")
    else:keys.press(KEY_F)
func go_on():
    if "pad" in flags:
        keys.gamepad(JOY_BUTTON_A,true)
        keys.gamepad(JOY_BUTTON_A,false)
    elif "touch" in flags:keys.invoke("swirl")
    else:keys.press(KEY_SPACE)
func scribble():
    var x=g.glaze
    var cam=g.lens.cam
    var p=cam.unproject_position(x.paint.contact(Vector2(-.57,-.5)))
    keys.down(3,p,false,true)
    if not check(x.pointer==3,"drag pastry"):return
    for j in 22:
        var point=Vector2(j/19.-.55,.66*sin(j*.346))
        var dest=cam.unproject_position(x.paint.contact(point))
        keys.drag(3,dest,dest-p)
        p=dest
        step(.043)
    keys.up(3,p)
    check(not x.drawing and x.pointer==-1,"release icing")
func decorate(i):
    var x=g.glaze
    var number=str(i)
    var before=b.save_data()
    var customer=g.crowd.order_key()
    var who=g.crowd.where(customer)
    var prize=b.Nectar.orders(b.day)[i][1]
    var cost=b.Nectar.orders(b.day)[i][0]
    var left=b.Nectar.available(b)
    var count=b.sold.size()
    on_plate()
    if cost>left:
        check(not x.active and b.sold.size()==count,"not enough")
        return
    if not check(x.active and x.need==cost,"iced"):return
    var bun=x.item
    step(.691)
    await photo("dip"+number)
    step(.617)
    check(x.stage=="ready","ready to draw")
    await photo("ready"+number)
    if "cancel" in flags:
        go_on()
        step(1.38)
        check(g.glaze.syrup.visible,"flowing")
        g.quest.serve(x.index)
        resume("mid stroke")
        check(b.sold.size()==count and b.poured==before.poured and b.rosettes==before.rosettes,"no commitment")
        keys.press(KEY_ESCAPE)
        step(.51)
        check(not x.active and g.mode=="counter" and g.lens.cam.near>1.95,"back to counter")
        check(b.sold.size()==count and x.item==null and not x.syrup.visible,"cancel")
        on_plate()
        step(1.363)
        if not check(x.active,"can retry"):return
    for option in flags:
        if option.begins_with("mark="):keys.press(KEY_1+int(option.split("=")[1]))
    if "manual" in flags:
        scribble()
        step(.427)
    if "redo" in flags:
        if "manual" not in flags:
            go_on()
            step(1.331)
        keys.press(KEY_R)
        step(1.289)
        check(x.stage=="ready" and x.count==0,"fresh ink")
    if x.stage in ["ready","dip"]:
        if x.stage=="dip":step(.758)
        go_on()
        step(.867)
        await photo("pour"+number)
        step(.756)
        await photo("end"+number)
    for k in 173:
        if x.stage=="done":break
        step(.087)
    if not check(x.stage=="done" and x.count==cost,"finished topping "+x.stage):return
    step(.783)
    await photo("glazed"+number)
    var loc=x.counter
    for k in range(0,101):
        var unit=x.caddy_at(k*.01)
        for dish in g.galley.saucers:
            if dish.global_position.distance_to(unit)<.299:
                check(false,"table clearance at "+str(k))
                break
        if absf(unit.y-loc.y)>.0001:check(false,"casters on wooden surface")
    print("slot ",x.index," for ",customer,"   shape ",x.pattern,"   grip ",x.error,"   spoons ",x.count,"   surface points ",x.paint.centres.size())
    if "trace" in flags:print("grip ",x.where)
    check(x.clearance>=.299,"tableware "+str(x.clearance))
    check(x.error<.002,"spoon grip "+str(x.error))
    check(x.strokes.size()==cost+1,"all spoons plus flowers")
    check(b.sold.size()==count and b.poured==before.poured and b.rosettes==before.rosettes and b.tender==before.tender,"nothing spent too soon")
    go_on()
    step(.382)
    await photo("lift"+number)
    step(.758)
    check(not x.active and b.rosettes==before.rosettes+prize and b.tender==before.tender+b.price(x.recipe),"real exchange")
    check(b.Nectar.available(b)==left-cost,"stock")
    check(b.sold.size()==count+1 and (b.poured&(1<<count)),"one sale")
    check(is_instance_valid(bun) and who.is_ancestor_of(bun) and bun.get_child_count()>=cost+2,"same pastry")
    await photo("given"+number)
    resume("glaze")
func serve_honey():
    var menu=[1,0,0,1]
    if "pies" in flags:menu=[0,0,0]
    elif "rolls" in flags:menu=[1,1,1,1]
    elif "invert" in flags:menu=[0,1,1,0]
    cook(menu)
    g.sync()
    h.warp(g.town.landmarks.counter,.04)
    step(.89)
    var cash=b.tender
    var planned=cash+b.projected()
    g.quest.shop()
    if "open" not in flags:keys.press(KEY_ESCAPE)
    var policy="0101"
    for flag in flags:
        if flag.begins_with("plan="):policy=flag.split("=")[1]
    for i in b.tray.size():
        for j in 127:
            if not g.galley.sash.active and g.crowd.can_serve() and g.quest.sold_time<=.0:break
            step(.089)
        if not check(g.crowd.can_serve() and g.mode=="counter","start sale"):return
        step(.686)
        await photo("wanted"+str(i))
        if policy[i]=="1":await decorate(i)
        if b.sold.size()==i:
            for k in b.remaining_slots():
                if b.tray[k]==b.order():g.quest.serve(k);break
        if not check(b.sold.size()==i+1,"served "+str(i)):return
    step(1.982)
    check(g.mode=="field" and b.phase==b.CLOSED,"close")
    check(b.tender==planned,"unchanged revenue")
    check(b.Nectar.valid(b),"valid day")
    resume("close")
    await photo("close")
    print("Close ",b.day," tender ",b.tender,"  badges ",b.rosettes,"   best ",b.Nectar.best(b.day,menu.size(),b.Nectar.jars(b.honey)))
    var held=b.save_data()
    if b.honey:
        keys.press(KEY_B)
        check(g.modal=="ledger","ledger")
        step(.97)
        await photo("ledger")
        if "touch" in flags:keys.invoke("honeybook")
        else:keys.press(KEY_F)
        check(g.modal=="honeybook" and g.ui.sample_mask==b.poured,"today")
        step(.51)
        await photo("today")
        for j in b.tray.size():
            if not (g.ui.sample_mask&(1<<j)):keys.press(KEY_1+j)
        step(.38)
        check(g.ui.sample_mask==(1<<b.tray.size())-1,"over budget")
        await photo("limit")
        keys.invoke("maximum")
        var optimal=b.Nectar.best(b.day,b.tray.size(),b.Nectar.jars(b.honey))
        for k in 1<<b.tray.size():
            if b.Nectar.used(b.day,k)>b.Nectar.jars(b.honey) or b.Nectar.petals(b.day,k)<optimal:continue
            for i in b.tray.size():
                if (k^g.ui.sample_mask)&(1<<i):keys.invoke("taste@"+str(i))
            break
        step(.83)
        check(g.ui.sample_top and b.Nectar.petals(b.day,g.ui.sample_mask)==optimal,"maximum")
        await photo("bound")
        keys.press(KEY_R)
        check(g.ui.sample_mask==b.poured,"restore")
        keys.press(KEY_ESCAPE)
        check(g.modal=="ledger","back to journal")
        keys.press(KEY_ESCAPE)
        check(g.modal=="" and b.poured==held.poured and b.rosettes==held.rosettes and b.tender==held.tender,"unchanged")
    await dressing()
func dressing():pass
