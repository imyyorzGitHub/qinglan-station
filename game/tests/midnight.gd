extends "res://tests/summer_reel.gd"
## Replay the ending from the chapter card. The shift before the card
## is a fixture. One live take from the quay to the print on the wall.
## The second scene in last_order.gd covers the paper-boat branch.
var room
var lane
var initial

func begin_day():
    g.play()
    g.film.skip()
    g.prefs.autoplay=false
    book.introduced=true
    book.delivered=true
    book.cat_friend=true
    book.water=true
    book.gates=[0,2,0]
    batch()
    book.mend()
    book.rang=true
    book.home=true
    book.letters=[4]
    initial=book.tender
    lane=g.homeward
    room=g.salon
    g.sync()
    g.field(.11,.0)
    g.after_film("end")
    skip_ahead(.626)
    g.banner_time=.0
    g.toast_time=.0
    g.fade=.0

func reach(where,span=22.):
    for tick in ceili(span/dt):
        if done or failed:return false
        if room.phase==where:return true
        await frame()
    return check(false,"waiting for "+where+" in "+room.phase)

func wait_room(guests=false):
    for tick in ceili(31./dt):
        if done or failed:return false
        if room.stable() and (not guests or room.count_guests()==7):return true
        await frame()
    return check(false,"clearing the aisle "+str([room.phase,room.host.task,room.count_guests()]))

func hear_dialogue():
    if not check(room.speech!=null,"at the table"):return
    while room.speech:
        if done or failed:return
        marker("_"+room.line)
        var span=maxf(1.621+.113*room.line.length(),room.speech.length+.578)
        await wait_seconds(span)
        if done or failed:return
        tap(KEY_E)

func seaside():
    marker("牵手回家")
    tap(KEY_F)
    if not check(lane.active and g.mode=="stroll","on the pier"):return
    var base=frames
    var last=""
    var event=[
        [2.101,KEY_E,"小鲸鱼，两下"],
        [2.552,KEY_E],
        [3.861,KEY_T],
        [12.983,KEY_E,"小船长和小店长"],
        [14.036,KEY_SPACE],
        [28.998,KEY_E,"回来吃面包"],
        [29.327,KEY_E],
        [29.611,KEY_E]]
    while frames-base<roundi(39.603/dt):
        if done or failed:return
        if event and frames-base>=roundi(event[0][0]/dt):
            var next=event.pop_front()
            if next.size()>2:marker(next[2])
            tap(next[1])
        if lane.words!="" and lane.words!=last:
            marker("_"+lane.words)
            last=lane.words
        await frame()
    if not check(lane.at_home and lane.blink==6 and lane.answered==6 and book.lamp_message==3,"signals"):return
    tap(KEY_G)
    await wait_seconds(.391)
    check(room.active and g.mode=="parlour","we're home")

func nostalgic(seat):
    if not check(room.story_ready(seat),"host on duty"):return
    var where=room.seat_screen(seat)
    glide_mouse(where)
    await wait_seconds(.723)
    if done or failed:return
    where=room.seat_screen(seat)
    hold_mouse(where,true)
    hold_mouse(where,false)
    if not check(room.phase=="memory" and room.chair==seat,"memory "+str(seat)):return
    marker(room.Lines.THINGS[seat])
    await hear_dialogue()
    await wait_seconds(.962)

func arranging():
    marker("等船的小客厅")
    if not await reach("welcome"):return
    await hear_dialogue()
    if not await reach("play"):return
    marker("三盏灯，八只杯子")
    await wait_seconds(1.55)
    for i in [0,3,8]:
        if done or failed:return
        glide_mouse(room.pad_screen(i))
        await wait_seconds(1.074)
        tap(KEY_1+i)
        await wait_seconds(.767)
        if not await wait_room():return
        marker("_lamp"+str(i))
        await wait_seconds(.924)
    if not check(book.tealights==[0,3,8] and room.Plan.count(room.s.hot)==7,"one short"):return
    marker("谁还没来")
    tap(KEY_F)
    await wait_seconds(1.973)
    if done or failed:return
    await carry(room.lamp_screen(2),room.pad_screen(7),1.478)
    if not await wait_room():return
    if not check(room.solved and book.tealights==[0,3,7],"every cup"):return
    glide_mouse(Vector2(12.,12.))
    marker("_all")
    await wait_seconds(2.46)
    if done or failed:return
    tap(KEY_B)
    await wait_seconds(3.373)
    tap(KEY_RIGHT)
    await wait_seconds(3.417)
    tap(KEY_B)
    if not await wait_room(true):return
    await wait_seconds(1.246)
    await nostalgic(2)
    if done or failed:return
    await nostalgic(3)
    if done or failed:return
    glide_mouse(Vector2(12.,12.))
    marker("桌旗和窗帘")
    tap(KEY_R)
    await wait_seconds(.956)
    tap(KEY_3)
    await wait_seconds(1.495)
    tap(KEY_S)
    await wait_seconds(.358)
    tap(KEY_4)
    await wait_seconds(1.393)
    tap(KEY_E)
    await wait_seconds(.846)
    if not check(book.woven==[2,3,0] and room.solved,"ready"):return

func family():
    marker("开茶啦")
    tap(KEY_F)
    if not await reach("cheers"):return
    marker("第一口茶")
    if not await reach("finish",10.):return
    await hear_dialogue()
    if not await reach("surprise"):return
    marker("再数一遍")
    if not await reach("rollcall",7.):return
    await hear_dialogue()
    if not await reach("picture"):return
    marker("九位")
    await wait_seconds(2.045)
    tap(KEY_C)
    await wait_seconds(1.477)
    tap(KEY_F)
    await wait_seconds(1.622)
    if done or failed:return
    tap(KEY_E)
    await wait_seconds(5.384)
    if done or failed:return
    check(room.recorded and book.tender==initial and book.cupful==book.day,"a portrait on the house")

func perform():
    marker("晴岚号靠岸以后")
    await wait_seconds(2.511)
    if done or failed:return
    await seaside()
    if done or failed:return
    await arranging()
    if done or failed:return
    await family()
