extends "res://tests/tea.gd"
## Put the working flower garden beside the sea. Exercise the standing,
## crouching and moving poses without editing the underlying honey state.
func interaction():
    if "touch" in flags:
        keys.invoke("gather_honey")
    elif "pad" in flags:
        keys.gamepad(JOY_BUTTON_A,true)
        keys.gamepad(JOY_BUTTON_A,false)
    else: keys.press(KEY_E)
func wait_for_pitch():
    for k in 42:
        step(.074)
        if g.bees.stage!="approach":break
func outing():
    var garden=g.yard
    var v=g.bees
    var sc=v.scouts
    if prefix=="tea":prefix="hive"
    if "night" not in flags and game_day==1:
        b.dawn()
        g.sync()
    for i in 6:b.shell(i)
    g.visits.retry.su=99.
    h.warp(g.land.at(-8.31,21.08),.24)
    g.lens.snap_angle(.0,.413,4.91)
    g.lens.pursuit(.0)
    step(.46)
    keys.press(KEY_G)
    var angle=.0
    for flag in flags:
        if flag.begins_with("turn="):angle=float(flag.split("=")[1])*PI*.25
    for row in [[7,-8.42,22.86,angle],[2,-6.89,22.16,0.],[1,-9.72,22.8,.0],[3,-10.91,22.65,.0]]:
        keys.press(KEY_1+row[0])
        garden.aim=g.land.at(row[1],row[2])
        garden.angle=row[3]
        step(.34)
        if row[0]==3:await photo("place")
        var n=garden.pieces.size()
        keys.plant()
        if not check(garden.pieces.size()==n+1,str(row)+" "+garden.message):return
        step(.566)
    keys.press(KEY_G)
    check(g.mode=="field","exit")
    h.warp(g.land.at(-7.41,23.96),-.8)
    g.lens.snap_angle(.16,.376,3.91)
    g.lens.pursuit(.0)
    step(1.348)
    await photo("lot")
    resume("before rain")
    for i in [1,2,3]:
        var plant=garden.pieces[i]
        if "help" in flags:
            g.visits.retry.su=.0
            for k in 418:
                step(.099)
                if i in b.watered:break
            continue
        if i in b.watered:continue
        h.warp(g.land.at(plant.position.x+.19,plant.position.z+1.18),.013)
        g.quest.gift(i)
        if not check(g.mode=="hive","water "+str(i)):return
        wait_for_pitch()
        step(1.288)
        if i==1:await photo("sprinkle")
        step(.875)
        if i==2:await photo("new")
        step(2.1)
        check(i in b.watered,"watered")
        check(g.mode=="field","return from watering")
    check(sc.bed==7 and b.watered.size()==3,"all species")
    var house=garden.pieces[0]
    var across=-.82 if "other" in flags else .9
    h.warp(g.nav.snap(house.to_global(Vector3(across,.0,1.21))),-.46)
    g.quest.gift(0)
    if not check(g.mode=="hive","watch bees"):return
    wait_for_pitch()
    step(1.3)
    await photo("guest")
    step(6.896)
    if not check(sc.have==7,"bee deliveries "+str(sc.have)):return
    check(sc.ready()==7 and v.Nectar.jars(sc.ready())==3,"ready")
    check(b.honey==0 and b.morning_jar==0,"no harvest in advance")
    print("Spigot ",house.to_local(h.body.position),"   ",v.hand,"   ",v.at_work)
    await photo("three")
    interaction()
    step(1.596)
    if "trace" in flags:
        var man=h.body
        print("SOURCE ",v.target," actual ",man.position," local goal ",man.to_local(house.to_global(v.KEY))," yaw ",man.rotation.y," scale ",man.scale)
        for joint in ["Head","Chest","ArmR","ForeR","HandR","ArmL","ForeL","HandL"]:
            var t=man.bone(joint)
            print(joint," ",t.origin,"  hive ",house.to_local(man.to_global(t.origin))," len ",man.sk.get_bone_rest(man.index[joint]).origin.length())
    await photo("tap")
    if "pause" in flags:
        interaction()
        var before=v.till
        step(1.)
        check(v.till==before and not v.line.visible,"tap stops")
        interaction()
    if "cancel" in flags:
        keys.press(KEY_ESCAPE)
        check(b.honey==0 and b.morning_jar==0 and not v.line.visible,"no spill")
        step(.71)
        g.quest.gift(0)
        wait_for_pitch()
        step(.74)
        interaction()
        step(1.596)
    step(.639)
    await photo("drip")
    step(1.068)
    if "trace" in flags:
        print("Clip ",house.to_local(v.shelf.global_position))
        for joint in ["CalfL","CalfR","FootL","FootR","HandL","HandR","Head"]:
            var p=house.to_local(h.body.to_global(h.body.bone(joint).origin))
            print("cap ",joint," at ",p)
    await photo("reach")
    step(.162)
    await photo("cork")
    step(.909)
    check(v.Nectar.budget(b)==7,"fresh jar")
    print("Max tap residual ",v.residual,"   lid ",v.cap_error)
    check(v.at_work and v.residual<.002,"hold the key")
    check(v.cap_error<.002,"lid contact")
    await photo("done")
    interaction()
    step(.651)
    check(g.mode=="field" and not v.jar.visible and not v.line.visible,"pack")
    resume("after")
    var snapshot=g.saved.duplicate(true)
    check(b.restore(JSON.parse_string(JSON.stringify(snapshot))),"reload")
    g.sync()
    step(8.7)
    check(b.watered.size()==3 and sc.ready()==0,"no duplicate claim")
    check(g.yard.pieces[2].has_meta("watered"),"grown after load")
    check(not b.place(b.HIVE,Vector3.ZERO,.0),"one hive only")
    if "remove" in flags:
        check(g.yard.remove_piece(1),"move red pot")
        step(.3)
        check(b.watered.size()==2 and 2 in b.watered and 1 in b.watered,"reindex")
        check(g.yard.remove_piece(0),"move hive")
        step(.34)
        check(sc.hive==null and b.hive_at()==-1,"bees return")
        check(v.Nectar.budget(b)==7,"no honey lost")
        resume("reclaim")
    if b.phase==b.CLOSED:
        check(b.dawn(),"dawn")
        g.sync()
        check(b.morning_jar==0 and b.honey==7,"saved for breakfast")
        resume("morning")
    print("Apiary ",b.day," day, ",v.Nectar.available(b)," spoons")
    await serve_honey()
func serve_honey():pass
