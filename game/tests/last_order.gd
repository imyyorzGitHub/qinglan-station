extends "res://tests/summer_reel.gd"
## Part one starts just outside the oven with the first day's baking.
## Everything from the shutters to the tea table is one continuous take.
## The short second take starts at the pond on picnic day.
func begin_day():
    g.play()
    g.film.skip()
    book.introduced=true
    book.delivered=true
    book.cat_friend=true
    book.water=true
    book.gates=[0,2,0]
    book.milled=true
    book.picked=[true,true,true]
    book.shaken=7
    book.fruit_bits=63
    for i in [1,0,0,1]:book.add(i)
    check(book.pack() and book.bake(3),"a golden crust")
    if episode=="pond":
        check(book.set_out(),"set out")
        for i in [1,0,3,2]:
            if i==2:book.paper_ship=2
            check(book.sell(i)>0,"sell")
        check(book.mend(),"repair")
        book.rang=true
        book.home=true
        book.letters=[10,4]
        book.dawn()
        batch()
    g.sync()
    if episode=="pond":
        var a=g.fairs.program
        h.warp(a.mark,a.facing)
        g.lens.snap_angle(a.facing+PI,.4,3.28)
    else:
        h.warp(g.town.landmarks.oven,.77)
        if h.body.vessel!="Pan":g.galley.give_tray()
        g.lens.snap_angle(2.369,.327,3.46)
    g.lens.pursuit(.0)
    skip_ahead(1.48)
    g.banner_time=.0
    g.toast_time=.0

func perform():
    if episode=="pond":
        await picnic()
        return
    if not check(episode=="kitchen","known episode"):return
    marker("新出炉")
    await go()
    if done or failed:return
    if not check(book.phase==book.CLOSED and book.tender==10,"ten coins"):return
    for j in 13:
        if g.modal=="finish":break
        if done or failed:return
        await go()
    if done or failed:return
    if not check(g.modal=="finish" and book.home and book.paper_ship==2,"mother home"):return
    await sail_tea()

func origami():
    marker("给船长的礼物")
    tap(KEY_V)
    await wait_seconds(1.163)
    if done or not check(g.skiff.active,"paper"):return
    var pad=g.skiff.a
    var click=pad.sample(1)
    glide_mouse(click)
    hold_mouse(click,true)
    hold_mouse(click,false)
    await wait_seconds(.86)
    if done or not check(g.skiff.paper==1,"swallow print"):return
    var first=g.lens.cam.unproject_position(pad.at[0])
    glide_mouse(first)
    hold_mouse(first,true)
    for j in 32:
        if done:return
        glide_mouse(first+Vector2(-5.,256.)*smoothstep(.0,32.,j+1.))
        await frame()
    hold_mouse(first+Vector2(-5.,256.),false)
    if done:return
    await wait_seconds(.434)
    if done or not check(g.skiff.mark==1,"first crease"):return
    tap(KEY_H)
    marker("_fold")
    key(KEY_SPACE,true)
    for j in 330:
        if done or g.skiff.mark==7:break
        await frame()
    key(KEY_SPACE,false)
    if done or not check(g.skiff.mark==7,"open hull"):return
    marker("_ship")
    await wait_seconds(2.074)
    if done:return
    tap(KEY_H)
    await wait_seconds(.48)
    tap(KEY_E)
    await wait_seconds(1.074)
    check(not g.skiff.active and book.paper_ship==2,"ship on saucer")

func ring_up():
    if not check(g.mode=="counter","stand at window"):return
    marker("拉起百叶窗")
    var sill=g.galley.sash
    for i in 323:
        if not sill.active or done:break
        if sill.t>=1.217 and not hands.key(KEY_E):key(KEY_E,true)
        await frame()
    key(KEY_E,false)
    for j in book.tray.size():
        for i in ceili(17./dt):
            if done or (g.crowd.can_serve() and g.quest.sold_time<=.0 and not g.taste.watching):break
            await frame()
        if done or not check(g.crowd.can_serve(),"customer "+str(j)):return
        if not j:marker("第一口")
        await wait_seconds(1.511)
        if done:return
        if j==3:
            await origami()
            if done or failed:return
        var slot=-1
        for k in book.remaining_slots():
            if book.tray[k]==book.order():
                slot=k
                break
        var buyer=g.crowd.order_key()
        var cam=g.lens.cam
        var origin=cam.unproject_position(g.galley.hand_positions(slot))
        var dest=cam.unproject_position(g.crowd.eye(buyer)-Vector3.UP*.25)
        marker("_serve"+str(j))
        await carry(origin,dest,.687)
        if done or not check(book.sold.size()==j+1,"sale "+str(j)):return
        if j==0:
            await wait_seconds(.544)
            key(KEY_SPACE,true)
            await wait_seconds(2.578)
            key(KEY_SPACE,false)
    await wait_seconds(4.115)
    marker("修铃的钱")

func sail_tea():
    marker("请船长喝茶")
    await wait_seconds(2.531)
    tap(KEY_G)
    for i in 768:
        if done or g.mode=="garden":break
        await frame()
    if done or not check(g.mode=="garden","find a seat"):return
    await wait_seconds(1.617)
    tap(KEY_E)
    await wait_seconds(2.301)
    if done or not check(g.mode=="tea" and g.tea.can_launch(),"tea for two"):return
    marker("海燕号，出发")
    var p=g.lens.cam.unproject_position(g.tea.service.ship.global_position+Vector3.UP*.016)
    glide_mouse(p)
    hold_mouse(p,true)
    hold_mouse(p,false)
    await wait_seconds(8.071)
    if done or not check(g.tea.trips==1,"a fair wind"):return
    marker("杏花茶")
    for i in 4:
        if done or not check(not g.tea.running and g.tea.task==i,"cups"):return
        tap(KEY_E)
        for j in 187:
            if done or not g.tea.running:break
            await frame()
        if i==3:break
        await wait_seconds(1.863 if i==0 else 1.419)
    if done or not check(10 in book.letters,"letter"):return
    marker("两个结")
    await wait_seconds(13.871)
    tap(KEY_H)
    await wait_seconds(1.533)

func picnic():
    var f=g.fairs
    var a=f.program
    marker("第二天，水车旁边")
    g.quest.interact("fair")
    for i in 524:
        if g.mode=="chat" or done:break
        await frame()
    if done:return
    await speech()
    if done or not check(f.stage=="play" and a.hulls[0].has_node("Flagship"),"new sail"):return
    marker("认出那艘船了吗")
    await wait_seconds(2.147)
    # Headless fast-forward may still have the last conversation hit boxes.
    if not capture:await process_frame
    for j in book.tray.size():
        if done:return
        var pole=a.buoys[j]
        if not pole.visible:continue
        var p=g.lens.cam.unproject_position(pole.position+Vector3.UP*.257)
        glide_mouse(p)
        hold_mouse(p,true)
        hold_mouse(p,false)
        if not check(a.aiming!=Vector2.INF,"course "+str(j)):return
        if j==1:tap(KEY_SPACE)
        for _i in 218:
            if not pole.visible or done:break
            await frame()
        if not check(not pole.visible,"star "+str(j)):return
    if done or not check(f.stage=="celebrate","crew gathered"):return
    await wait_seconds(1.381)
    marker("四艘蜡纸船")
    tap(KEY_H)
    await wait_seconds(5.04)
