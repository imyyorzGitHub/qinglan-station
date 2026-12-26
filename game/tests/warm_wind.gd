extends "res://tests/summer_reel.gd"
## Two playable moments recorded at the same rate as day_on_film.
## In the cove only the lens is staged. In town keep the player's camera
## and interface throughout, including the walk to the serving hatch.
func begin_day():
    if episode in ["morning","picnic"]:
        g.saved=g.trips.record("goodmorning" if episode=="morning" else "picnic")
        g.play(true)
        skip_ahead(1.196)
        return
    g.play()
    g.film.skip()
    if "foley" in opt:g.sound.settings(.0,.9)
    if episode=="cat":
        h.warp(g.land.at(-14.,23.914),atan2(1.074,.002)+PI)
        h.halt=.0
        var pets=g.pets
        pets.cat.position=g.land.at(-12.926,23.916)
        pets.cat.rotation.y=h.body.rotation.y-TAU
        pets.watch=.0
        pets.route.clear()
        pets.delay=11.
        book.cat_friend=true
        book.pet_today=true
        pets.together=true
        g.ui.hide()
    else:
        book.delivered=true
        book.water=true
        book.gates=[0,2,0]
        book.milled=true
        book.shaken=7
        book.picked=[true,true,true]
        book.fruit_bits=63
        for i in [1,0,0,1]:book.add(i)
        book.pack()
        g.sync()
        skip_ahead(1.19)
        h.warp(g.town.landmarks.oven)
        g.quest.oven()
        skip_ahead(2.119)
    g.banner_time=.0
    g.toast_time=.0
    g.fade=.0

func perform():
    if episode=="cat":await shore()
    elif episode in ["tray","morning","picnic"]:await scents()
    else:check(false,"missing subject")

func shore():
    var pets=g.pets
    var cat=pets.cat
    var smell=pets.bakery
    var stage=0
    var smile=false
    var chirp=false
    marker("跟去海边")
    for i in roundi(9.89/dt):
        if failed or done:return
        var t=frames*dt
        hands.stick=Vector2.LEFT.rotated(g.lens.yaw) if t<.78 else Vector2.ZERO
        var move=smoothstep(.0,1.461,t)
        var reach=smoothstep(2.348,5.883,t)
        var zoom=smoothstep(.211,6.138,t)
        var step_by=smoothstep(2.55,3.94,t)*(1.-smoothstep(4.09,4.89,t))
        var at=Vector3(-13.812-1.986*move-1.092*reach,1.146-.053*reach-.079*step_by,23.978+.282*reach+.31*step_by)
        var eye=at+Vector3(-1.754+1.401*zoom,1.003-.619*zoom-.263*step_by,4.543-1.412*zoom+.377*step_by)
        var field=36.1
        if t>=4.83 and t<6.988:
            if stage==0:
                stage=1
                marker("仰头")
            var rise=smoothstep(6.121,6.785,t)
            at=cat.to_global(Vector3(.0,.324+.048*rise,.103))
            eye=at+cat.basis*Vector3(.979+.317*rise,.127-.091*rise,.641+.139*rise)
            field=35.76
        if t>=6.988:
            if stage==1:
                stage=2
                marker("好香呀")
            var doll=smoothstep(6.88,10.49,t)
            at=cat.to_global(Vector3(.0,.802+.031*doll,.56))
            eye=at+cat.basis*Vector3(2.827+doll*.154,.393+.039*doll,-.362+.551*doll)
            field=37.3
        g.lens.staging(eye,at,field,.0)
        await frame()
        if smell.gesture:
            chirp=true
            marker("伸爪")
        if h.body.oven_glance.w>.621:smile=true
    check(chirp and smile and not smell.active and h.body.vessel=="Saltbread","mew and smile")

func scents():
    var k=g.galley
    var q=g.quest
    var pu=g.crowd.people.pu
    if g.mode=="bake":marker("看炉火")
    for i in ceili(19./dt):
        if done or failed:return
        if g.mode!="bake":break
        if k.temp<.464 and not hands.key(KEY_SPACE):key(KEY_SPACE,true)
        if k.temp>.684 and hands.key(KEY_SPACE):key(KEY_SPACE,false)
        if k.transfer.returning and "端出来" not in marks:marker("端出来")
        await frame()
    key(KEY_SPACE,false)
    if not check(g.mode=="field" and book.phase==book.BAKED,"from rack"):return
    marker("往右走")
    key(KEY_D,true)
    for i in ceili(3.3/dt):
        await frame()
        if failed or done:return
        if q.current=="counter" and h.body.position.x> -2.681:break
    key(KEY_D,false)
    marker("停步")
    if not check(q.current=="counter","at window"):return
    for i in ceili(2.28/dt):
        await frame()
        if failed or done:return
        if pu.scent.pointing>.639:break
    if not check(pu.scent.asked and pu.scent.pointing>.377 and book.sold.is_empty(),"point"):return
    marker("指尖")
    var slot=pu.scent.slot
    await wait_seconds(1.361)
    if done:return
    tap(KEY_E)
    if not check(g.mode=="counter","unlatch"):return
    marker("开窗")
    for i in ceili(12./dt):
        if done:return
        if g.crowd.can_serve():break
        await frame()
    if not check(g.crowd.can_serve() and book.tray[slot]==book.order(),"same pastry"):return
    await wait_seconds(.768)
    if done:return
    var cam=g.lens.cam
    var origin=cam.unproject_position(k.hand_positions(slot))
    var dest=cam.unproject_position(g.crowd.eye("pu")-Vector3.UP*.25)
    marker("递过去")
    await carry(origin,dest,.587)
    if done or not check(book.sold.size()==1,"first customer"):return
    await wait_seconds(3.178)
