extends "res://tests/after.gd"
## Optional seaside tea after the first crossing. Survey also shows the
## candidate pitches with a clear path from the pier.
var wrists=preload("res://tests/wrist.gd").new()
func survey():
    var y=g.yard
    y.selected=b.TABLE
    for j in range(32,14,-1):
        var line=""
        for i in range(-23,27,1):
            var at=g.land.at(i,j)
            h.warp(g.land.at(i,j-2.))
            y.angle=PI
            var msg=y.reason(at)
            line+=(" " if at.y<.24 else "." if msg!="" else "x" if not g.nav.navigable(h.body.position,.353) else "o" if g.nav.route(g.land.at(2.61,33.21),h.body.position).is_empty() else "*")
        print(j," : ",line)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="tea"
    game_day=1
    for option in flags:
        if option.begins_with("day="): game_day=int(option.split("=")[1])
        if option.begins_with("prefix="): prefix=option.split("=")[1]
    if "slow" in flags: dt=.114
    if "fine" in flags: dt=.01672
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    keys=g.hands
    h=g.hero
    g.play()
    g.film.skip()
    if "touch" in flags: g.touch=true
    if "large" in flags: g.prefs.large=true
    if "reduced" in flags: g.prefs.reduced=true
    if "pad" in flags: keys.pad=true
    b.delivered=true
    b.cat_friend=true
    b.water=true
    b.gates=[0,2,0]
    sell([1,1,1,1] if "roll" in flags else [0,0,0] if "pie" in flags else [0,1,0,1])
    if b.short_by():
        for i in b.short_by():b.shell(i)
        b.trade(b.short_by())
    check(b.mend(),"payday")
    b.rang=true
    b.home=true
    b.letters=[4]
    if "apron" in flags: b.clothes=1
    if "sailor" in flags: b.clothes=2
    while b.day<game_day:
        b.dawn()
        if b.day<game_day or "morning" not in flags:sell([0,0,1,1])
    g.sync()
    g.banner_time=.0
    h.warp(g.land.at(2.61,33.21),.27)
    g.lens.snap_angle(2.16,.21,3.347)
    g.lens.pursuit(.0)
    step(2.)
    if "survey" in flags:
        survey()
        quit(0)
        return
    await outing()
    print("Tea: ",checks," checks, ",failures," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.24).timeout
    quit(1 if failures else 0)
func outing():
    var q=g.tea
    var cash=b.tender
    var y=g.yard
    g.panel("finish")
    step(.677)
    await photo("end")
    if "touch" in flags:keys.invoke("teagarden")
    else:keys.press(KEY_G)
    check(g.mode=="field" and h.moving_to and g.quest.auto_tag=="teagarden","guide")
    var elapsed=.0
    while h.moving_to and elapsed<20.:
        step(.105)
        elapsed+=.105
    step(1.93)
    if not check(g.mode=="garden","garden"):return
    print("Offer ",y.pin," ",y.message," from ",h.body.position,"   ",elapsed,"s")
    if "place" in flags:
        for s in flags:
            if s.begins_with("at="):
                var z=s.substr(3).split(",")
                var where=g.land.at(float(z[0]),float(z[1]))
                var rotation=PI*.25*float(z[2])
                h.warp(where+Vector3(.0,0.,2.).rotated(Vector3.UP,rotation),rotation)
                y.aim=where
                y.angle=rotation
                y.last_pt=Vector3.INF
                y.point_to()
    await photo("place")
    check(y.selected==b.TABLE and y.valid,"spot "+y.message)
    var ground=h.body.position
    var pos=q.lan.position
    var came=q.mom.strolling
    if "touch" in flags:keys.invoke("plant")
    else:keys.press(KEY_E)
    if "rain" in flags:
        check(g.mode=="field" and q.mom.strolling and not q.seated and b.table_at()>=0,"wet table")
        return
    if not check(g.mode=="tea" and b.table_at()>=0 and b.tender==cash,"seat"):return
    var service=q.service
    var home=q.return_spot
    if "bones" in flags:
        for actor in q.family:
            print("Rig ",actor.name)
            for hand in ["Lip","Head","Pelvis","ArmR","ForeR","HandR","ArmL","ForeL","HandL"]:
                print(hand," ",service.root.to_local(actor.to_global(actor.bone(hand).origin))," length ",actor.sk.get_bone_rest(actor.index[hand]).origin.length())
    step(1.24)
    await photo("start")
    check((service.ship!=null)==(b.day==1 and "boat" in flags),"captain's ship")
    if service.ship:
        var begin=service.ship.position
        var aim=g.lens.cam.unproject_position(service.ship.global_position+Vector3.UP*.015)
        if "touch" in flags:
            keys.down(16,aim,false,true)
            keys.up(16,aim)
        elif "pad" in flags:keys.gamepad(JOY_BUTTON_LEFT_SHOULDER,true)
        else:keys.press(KEY_F)
        var wind=.0
        if check(q.wind_time>=.0,"puff"):
            for n in [64,159,205,276,324,400,443,489,521,555,623]:
                var now=n/100.
                step(now-wind)
                wind=now
                await photo("gust"+str(n))
                check(q.task==0 and not q.running,"still waiting for tea")
                check(Vector2(service.ship.position.x,service.ship.position.z).length()<=.37,"above the waterline")
                if n==159:check(q.child.blow>.71,"outward")
                if n==276:check(service.ship.position.x>.096,"at mum")
                if n==443:check(q.lan.blow>.7,"inward")
            step(1.513)
            check(q.wind_time<.0 and service.ship.position.distance_to(begin)<.0001 and q.trips==1,"homeward")
            check(q.lan.blow==.0 and q.child.blow==.0,"rest")
            if "again" in flags:
                keys.invoke("teasail")
                step(.76)
                check(q.child.blow>.47,"another crossing")
                step(5.37)
    check(q.service.dish==b.MODELS[b.tray[b.sold[-1]] if b.sold else 1],"same bread")
    resume("while seated")
    check(Vector3(b.player_pos[0],b.player_pos[6],b.player_pos[1]).distance_to(home)<.031,"do not save on stool")
    if "turn" in flags:
        for i in range(-4,5):
            q.manual=Vector2(float(i)*.24,.212)
            step(.59)
            await photo("angle"+str(i))
    if "play" not in flags and "all" not in flags and DisplayServer.get_name()!="headless":
        g.back()
        return
    for i in 5:
        check(q.task==i and not q.running,"choose "+str(i))
        await photo("wait"+str(i))
        if i==2:
            keys.press(KEY_R)
            check(q.answer==1,"toast")
            await photo("words")
        if "hold" in flags and i<2:
            keys.keys[KEY_E]=true
            keys.press(KEY_E)
            step(1.51)
            keys.keys.erase(KEY_E)
            step(.581)
            var half=q.t
            step(.437)
            check(half>1.4 and half<2.53 and is_equal_approx(q.t,half) and q.service.flow<.01,"pour breaks")
            await photo("pause"+str(i))
            keys.press(KEY_E)
        elif "touch" in flags:
            var p=g.lens.cam.unproject_position(service.focus(i))
            var target=g.lens.cam.unproject_position(service.goal(i))
            keys.down(12,p,false,true)
            step(.188)
            keys.drag(12,target,target-p)
            keys.up(12,target)
        elif "pad" in flags:
            keys.gamepad(JOY_BUTTON_A,true)
            step(.09)
            keys.gamepad(JOY_BUTTON_A,false)
        else:keys.press(KEY_E)
        if not check(q.running,"start "+str(i)):return
        var next=.13
        var over=[.0,.0]
        var owing=[.0,.0]
        var slept=.0
        while q.running and slept<6.2:
            step(dt)
            slept+=dt
            var tag=str(i)+"f"+str(roundi(q.t*100))
            if "trace" in flags:
                print(tag," ",service.by_hand)
            for j in 2:
                if q.running:wrists.watch(q.family[j],i,q.t)
                if service.distance_to_grip[j]>over[j]:
                    over[j]=service.distance_to_grip[j]
                    owing[j]=q.t
            if q.t>=next:
                await photo(str(i)+"t"+str(roundi(next*100.)))
                next+=.26
            if i==2 and absf(q.t-1.346)<.079:check(absf(service.cups[0].position.distance_to(service.cups[1].position)-.11)<.002,"rims")
        print("Motion ",i,"   wrist errors ",over," at ",owing," total ",slept,"s")
        check(over[0]<.011 and over[1]<.011,"wrist contact "+str(i))
        check(not q.running,"end "+str(i))
        step(.937)
        if i==3:
            check(10 in b.letters,"letter")
            await photo("note")
    wrists.summary()
    check(wrists.count>30 and wrists.bend<65.,"teacup and saucer")
    resume("later")
    step(5.22)
    await photo("evening")
    keys.press(KEY_H)
    step(.241)
    await photo("quiet")
    if "shore" in flags:
        var pal=g.sands.friend
        var centre=service.root.global_position
        check(pal.tea_lane.size()==2,"down the beach")
        var path=.0
        var last=pal.ground
        var closest=100.
        for i in 193:
            q.manual.x=.739*sin(i*.073)
            step(.107)
            var d=pal.ground.distance_to(centre)
            path+=last.distance_to(pal.ground)
            last=pal.ground
            closest=minf(closest,d)
            check(d>3.705 and pal.z.visible and pal.kite.fish.visible,"no crossing")
            if i==101:await photo("shore")
        print("On the beach ",path," m from end to end, closest approach ",closest)
        check(path>4.6,"still flying")
    keys.press(KEY_ESCAPE)
    check(g.mode=="field" and h.body.position.distance_to(home)<.004 and is_equal_approx(h.body.tea_lean,.0),"home")
    check(not q.seated and not q.lan.seated and q.lan.position.distance_to(pos)<.011 and came==q.mom.strolling,"mom")
    step(.624)
    await photo("back")
    if "shore" in flags:
        check(not g.sands.friend.tea_lane and g.sands.kid.visible and g.sands.friend.kite.fish.visible and g.sands.rack.visible,"route restored")
    g.quest.interact("gift"+str(b.table_at()))
    step(.616)
    check(g.mode=="tea" and q.later and q.task==0,"return")
    keys.press(KEY_E)
    step(1.33)
    g.back()
    step(.31)
    check(g.mode=="field" and not q.seated and b.letters.count(10)==1,"early away")
    keys.press(KEY_G)
    step(.21)
    check(not b.place(b.TABLE,ground,PI),"unique")
    keys.press(KEY_X)
    check(b.table_at()<0 and b.tender==cash,"free")
    g.back()
    check(g.mode=="field","field again")
    resume("packed")
