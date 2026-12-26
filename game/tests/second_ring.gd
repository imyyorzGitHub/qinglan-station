extends "res://tests/summer_reel.gd"
## Start from the same guest PNG as the player. One continuous shot
## through the first delivery. No staged camera and no world changes.
func begin_day():
    g.saved=g.trips.record("raincheck")
    g.play(true)
    skip_ahead(1.145)
    if "foley" in opt:g.sound.settings(.0,.92)

func perform():
    var rider=g.milk
    if not check(rider.ready() and book.bags==23 and book.doorbells==0,"morning"):return
    marker("出发")
    await wait_seconds(.943)
    tap(KEY_T)
    for j in 500:
        if not rider.road.waiting:break
        await frame()
    if not check(rider.reachable()==5,"blue house"):return
    marker("邮局")
    await wait_seconds(1.21)
    tap(KEY_SPACE)
    marker("第一声")
    await wait_seconds(.81)
    tap(KEY_SPACE)
    marker("第二声")
    for j in 155:
        if book.vanes==32:break
        await frame()
    if not check(book.doorbells==32 and book.vanes==32,"returned leaf"):return
    marker("紫色的叶子")
    await wait_seconds(1.603)
    marker("纸风车")
    await wait_seconds(2.361)
    tap(KEY_T)
    await wait_seconds(1.493)
    check(rider.road.waiting and rider.focus==3 and book.tender==5,"next household")
