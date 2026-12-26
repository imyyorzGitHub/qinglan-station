extends "res://tests/solstice_reel.gd"
## The visitor brings an old receipt to the bench, clears the tray,
## flips back four days, then tries the little bird and presses.
func perform():
    marker("长夏节")
    for i in ceili(12./dt):
        if g.mode=="prep":break
        await frame()
        if done:return
    if not check(g.mode=="prep","guest No.15"):return
    await wait_seconds(2.685)
    if done:return
    var old=book.archive.duplicate(true)
    var funds=book.tender
    if not check(book.tray==book.first_bake and book.projected()==14 and book.day==5,"same four pastries"):return
    marker("收回盘里的点心")
    for i in 4:
        tap(KEY_BACKSPACE)
        await wait_seconds(.411)
        if done:return
    await wait_seconds(.626)
    if done:return
    var iron=k.mould
    if not check(book.tray.is_empty() and iron.available(g),"stock back on the bench"):return
    marker("外婆的花模")
    tap(KEY_Q)
    await wait_seconds(2.154)
    if done or not check(iron.phase=="ready" and iron.cards.at==0,"browse"):return
    marker("归航日")
    tap(KEY_LEFT)
    await wait_seconds(1.721)
    if done:return
    var rec=iron.cards.current()
    if not check(rec.before==10 and rec.today==14 and rec.pieces==book.first_bake,"four more today"):return
    var bird=iron.swallow
    marker("飞起来")
    if "guide" in opt:
        var keypoint=iron.point(g,bird.HOME)
        var target=iron.point(g,Vector3(iron.panels[2].position.x,.069,.0))
        await carry(keypoint,target,1.13)
        if done or not check(bird.index==2,"guiding the bird"):return
    else:
        tap(KEY_F)
        if not check(bird.index==0,"swallow chose the first pie"):return
    await wait_seconds(2.479)
    if done:return
    var slice=bird.index
    if not check(bird.medal.visible and bird.bird.position.is_equal_approx(bird.HOME),"returned"):return
    marker("用擀面杖压一炉")
    var pin=iron.point(g,Vector3(.015,.046,-.413))
    glide_mouse(pin)
    hold_mouse(pin,true)
    var n=maxi(2,roundi(1.167/dt))
    var drag=Vector2(.0,minf(root.get_visible_rect().size.y,root.get_visible_rect().size.x*9./16.)*.191)
    for i in n:
        var u=smoothstep(.0,float(n),i+1.)
        glide_mouse(pin+drag*u)
        await frame()
        if done:return
    if not check(iron.finger>=0 and iron.motion=="stamp" and not book.tray,"hold before committing"):return
    hold_mouse(pin+drag,false)
    await wait_seconds(.303)
    if done:return
    marker("松开")
    await wait_seconds(2.617)
    if done:return
    if not check(book.tray==book.first_bake and book.projected()==14,"ready to bake"):return
    if not check(book.flower_at(slice)==3 and bird.MARK in book.tutorial,"one swallow among the lattice strips"):return
    if not check(book.archive==old and book.tender==funds and not iron.active,"no free sales"):return
    if not clean(4):return
    marker("案板又空出来了")
    await wait_seconds(1.144)
