extends "res://tests/summer_reel.gd"
## Start in the street on the second morning. Bring the
## invitation all the way back into the order book on a single save.
const Promise=preload("res://systems/promises.gd")
var w
var letter=2

func begin_day():
    g.play()
    g.film.skip()
    book.introduced=true
    book.delivered=true
    book.cat_friend=true
    book.water=true
    book.gates=[0,2,0]
    batch()
    book.mend()
    book.rang=true
    book.home=true
    book.letters=[10,4]
    book.dawn()
    w=g.homing
    g.sync()
    h.warp(g.land.at(-5.41,1.78),.24)
    g.field(.13,.0)
    g.lens.snap_angle(.54,.32,3.579)
    g.lens.pursuit(.0)
    skip_ahead(1.761)
    g.fade=.0
    g.banner_time=.0
    g.toast_time=.0

func reach(which,seconds):
    for i in ceili(seconds/dt):
        if done or failed:return false
        if w.phase==which:return true
        await frame()
    return check(w.phase==which,"waiting for "+which+" in "+w.phase)

func perform():
    if not check(w.available() and book.day==2,"post office open"):return
    marker("早上好，白糖")
    await wait_seconds(.774)
    tap(KEY_M)
    await wait_seconds(2.061)
    tap(KEY_7)
    if not await reach("welcome",9.):return
    marker("_perch")
    if not await reach("choose",9.):return
    marker("小小的约定")
    await wait_seconds(1.439)
    var board=w.desk.box1
    var press=g.lens.cam.unproject_position(board.stocks[letter-1].global_position)
    var target=g.lens.cam.unproject_position(board.root.to_global(board.PIN))
    await carry(press,target,1.559)
    if not check(w.code==letter and w.phase=="stamp","boat stamp"):return
    if not await reach("write",6.):return
    await wait_seconds(.827)
    marker("小满的字")
    key(KEY_SPACE,true)
    await wait_seconds(1.37)
    key(KEY_SPACE,false)
    if not check(w.progress()>.066,"pencil moving"):return
    tap(KEY_E)
    await wait_seconds(.832)
    tap(KEY_E)
    if not await reach("written",15.):return
    await wait_seconds(1.932)
    tap(KEY_E)
    marker("_fold")
    if not await reach("hello",13.):return
    await wait_seconds(.739)
    marker("你身上也有面包香")
    tap(KEY_C)
    await wait_seconds(2.137)
    tap(KEY_E)
    if not await reach("fly",6.):return
    marker("借一阵海风")
    await wait_seconds(.86)
    tap(KEY_V)
    await wait_seconds(1.556)
    if not check(w.phase=="fly","still at sea"):return
    tap(KEY_R)
    var road=w.road
    var before=road.position
    await wait_seconds(.369)
    tap(KEY_F)
    await wait_seconds(1.945)
    if not check(before==road.position,"held in the air"):return
    tap(KEY_R)
    await wait_seconds(1.278)
    tap(KEY_F)
    await wait_seconds(1.8)
    if w.phase=="fly":tap(KEY_F)
    if not await reach("dive",28.):return
    if not check(road.stamp,"sea wind"):return
    marker("南风邮局")
    if not await reach("receive",7.):return
    if not await reach("read",7.):return
    marker("读到最后一行")
    await wait_seconds(8.523)
    if not check(w.received and Promise.pending(book,2)==letter and book.windmarks[letter-1]==2,"Pu received the invitation"):return
    tap(KEY_E)
    await wait_seconds(1.68)
    if not check(g.mode=="field" and w.phase=="","back on solid ground"):return
    tap(KEY_B)
    tap(KEY_V)
    await wait_seconds(.481)
    if not check(g.page==3 and g.ui.postage_index+1==letter,"on the ledger"):return
    await wait_seconds(3.607)
