extends "res://tests/day_on_film.gd"
## Start at stop 18 and leave the third chair empty on Market Day.
## The player need only use the title, brake, map, tickets and serving keys.
const Invitations=preload("res://systems/vouchers.gd")
const FULL=[0,1,1,0,2,1]
const SHORT=[0,1,1,0,2,2]
const OPEN=[0,1,0,0,2,2]
func run():
    opt=OS.get_cmdline_user_args()
    capture="movie" in opt
    for arg in opt:
        if arg.begins_with("from="):start=int(arg.substr(5))
        if arg.begins_with("to="):finish=int(arg.substr(3))
        if arg.begins_with("step="):stride=int(arg.substr(5))
        if arg.begins_with("folder="):directory=arg.substr(7)
        if arg.begins_with("data="):data=arg.substr(5)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    if DisplayServer.get_name()=="headless":root.size=Vector2i(1440,810)
    book=g.book
    h=g.hero
    hands=g.hands
    marker("town")
    await wait_seconds(1.076)
    tap(KEY_T)
    await wait_seconds(.646)
    tap(KEY_V)
    await wait_seconds(.781)
    tap(KEY_9)
    marker("bell")
    await wait_seconds(2.278)
    tap(KEY_E)
    if not check(g.trips.live==17 and book.day==4 and book.vanes==63 and book.bags==49 and g.mode=="cycle","market morning"):return
    var cash=book.tender
    if not check(cash==24,"yesterday's pay"):return
    marker("roof")
    await wait_seconds(2.81)
    if "horn" in opt:
        marker("chorus")
        tap(KEY_SPACE)
        await wait_seconds(8.737)
        if not check(not g.milk.chorus.active,"breeze"):return
    tap(KEY_E)
    marker("park")
    await wait_seconds(3.736)
    if not check(g.mode=="field","on foot"):return
    tap(KEY_M)
    marker("map")
    await wait_seconds(1.787)
    tap(KEY_R)
    marker("walk")
    for i in 1300:
        await frame()
        if done or failed:return
        if g.mode=="depot":break
    if not check(g.mode=="depot" and g.tram.here==1,"station on foot"):return
    marker("station")
    await wait_seconds(2.647)
    tap(KEY_F)
    await wait_seconds(1.831)
    var t=g.supper
    if not check(g.mode=="supper" and t.phase=="platform" and t.picks==Invitations.EMPTY,"empty invitation book"):return
    marker("look")
    await wait_seconds(2.557)
    for n in [2,3,5,6]:
        tap(KEY_1+n-1)
        marker("invite"+str(n))
        await wait_seconds(1.673 if n!=6 else 2.61)
        if failed or done:return
    if not check(t.picks==FULL and t.summary.ok and t.summary.seats==4 and t.summary.used==5 and t.summary.bags==23,"full car"):return
    print("FOUR ",t.summary)
    marker("full")
    await wait_seconds(1.64)
    tap(KEY_DOWN)
    marker("extra")
    await wait_seconds(1.817)
    tap(KEY_E)
    marker("miss")
    if not check(t.phase=="platform" and t.picks==SHORT and t.summary.errors==["flour"] and t.summary.used==6 and t.summary.bags==30,"one short for 30 bags"):return
    print("SHORT ",t.summary)
    await wait_seconds(2.731)
    for k in 3:
        tap(KEY_LEFT)
        await wait_seconds(.38)
    marker("artist")
    await wait_seconds(.98)
    tap(KEY_UP)
    marker("empty")
    if not check(t.picks==OPEN and t.summary.ok and t.summary.seats==3 and t.summary.used==5 and t.summary.bags==24,"one extra bag"):return
    print("THREE ",t.summary)
    await wait_seconds(3.33)
    tap(KEY_E)
    marker("train")
    await wait_seconds(6.21)
    if not check(t.phase=="ride" and t.row==[1,4,-1,5],"three guests and a free seat"):return
    marker("check")
    tap(KEY_3)
    await wait_seconds(2.1)
    if not check(t.given==0 and not t.service.guest,"chair is really empty"):return
    for seat in [0,1,3]:
        var name=["florist","tao","","post"][seat]
        marker(name)
        tap(KEY_1+seat)
        var thanked=false
        for tick in 560:
            await frame()
            if done or failed:return
            if t.given & (1<<t.row[seat]):
                if not thanked:
                    marker(name+"-bite")
                    print(name," • ",t.now," bags, rider ",seat)
                    thanked=true
                if not t.service.guest:break
        if not check(thanked and t.given & (1<<t.row[seat]),"passenger "+name):return
        await wait_seconds(1.287)
    marker("coast")
    for i in 950:
        if t.phase=="portrait":break
        await frame()
        if done or failed:return
    if not check(t.phase=="portrait" and Invitations.ordered(book)==24 and book.tender==cash and Invitations.credit(book)==6,"six tomorrow"):return
    marker("together")
    print("PORTRAIT ",t.wishes)
    await wait_seconds(8.317)
    marker("wave")
    await wait_seconds(2.17)
    tap(KEY_B)
    marker("receipt")
    await wait_seconds(3.86)
    if not check(g.modal=="breakfast" and t.note.base==OPEN,"three signatures"):return
    tap(KEY_ESCAPE)
    await wait_seconds(1.)
    tap(KEY_E)
    marker("return")
    await wait_seconds(3.745)
    if done or failed:return
    print("PASS ",book.day," • ",book.bags," + ",Invitations.ordered(book)," • tomorrow ",Invitations.credit(book)," • first day ",g.trips.live)
    stop()
