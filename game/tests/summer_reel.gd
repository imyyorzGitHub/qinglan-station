extends "res://tests/day_on_film.gd"
## Independent playable snapshots for a short after-hours reel. Each
## segment starts from a deliberately prepared point in the chapter.
## Once the clap is marked the same inputs run in the headless test and
## the Godot Movie Maker capture.
var episode="car"
func run():
    opt=OS.get_cmdline_user_args()
    capture="movie" in opt
    for arg in opt:
        if arg.begins_with("fps="):dt=1./float(arg.substr(4))
        if arg.begins_with("from="):start=int(arg.substr(5))
        if arg.begins_with("to="):finish=int(arg.substr(3))
        if arg.begins_with("part="):episode=arg.substr(5)
        if arg.begins_with("data="):data=arg.substr(5)
        if arg.begins_with("boards="):directory=arg.substr(7)
        if arg.begins_with("every="):stride=int(arg.substr(6))
    if directory!="":DirAccess.make_dir_recursive_absolute(directory)
    g=Game.new()
    g.test_mode=true
    g.saving_disabled=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    hands=g.hands
    h=g.hero
    book=g.book
    begin_day()
    await perform()
    if not failed and not done:stop()

func perform():
    match episode:
        "car":await electric()
        "lunch":await sunny()
        "rain":await shower()
        "tea":await on_the_cliff()
        "boat":await silver()
        "birds":await sparrow()
        "ducks","lights":await fair()
        _:check(false,"unknown part")

func batch(close=true):
    book.milled=true
    book.picked=[true,true,true]
    book.shaken=7
    book.fruit_bits=63
    for i in [0,1,1,0]:book.add(i)
    book.pack()
    book.bake(3)
    if not close:return
    book.set_out()
    for _i in book.tray.size():
        for slot in book.remaining_slots():
            if book.tray[slot]==book.order():
                book.sell(slot)
                break

func skip_ahead(sec):
    for i in roundi(sec/dt):g.advance(dt)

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
    book.letters=[4]
    book.clothes=2 if episode in ["rain","boat"] else 1 if episode in ["lunch","tea"] else 0
    book.dawn()
    if episode in ["ducks","lights"]:
        while book.day<(2 if episode=="ducks" else 5):
            batch()
            book.dawn()
        batch()
    elif episode=="rain":
        batch()
        g.start_day()
        g.film.skip()
    elif episode=="lunch":batch(false)
    elif episode in ["car","tea","birds"]:batch()
    if episode=="birds":
        for i in 9:book.shell(i)
    g.sync()
    skip_ahead(1.413)
    g.banner_time=.0
    g.toast_time=.0

func electric():
    var car=g.tram
    var anchor=g.town.line.anchor[1]
    g.hour=.379
    g.goal_hour=g.hour
    g.land.daylight(g.hour)
    h.warp(anchor)
    skip_ahead(.52)
    g.quest.interact("platform1")
    skip_ahead(1.14)
    if not check(g.mode=="depot","station"):return
    marker("纸鸢号")
    await wait_seconds(1.693)
    tap(KEY_R)
    await wait_seconds(4.78)
    if not check(book.wind_car and car.stage=="choose","mill blades"):return
    tap(KEY_3)
    await wait_seconds(.639)
    tap(KEY_E)
    for i in 180:
        await frame()
        if car.stage=="on":break
    if not check(car.stage=="on","turn to the sea"):return
    marker("_aboard")
    await wait_seconds(1.76)
    tap(KEY_E)
    await wait_seconds(.888)
    tap(KEY_H)
    car.enlarge(-1.98)
    await wait_seconds(1.846)
    car.enlarge(2.23)
    tap(KEY_R)
    await wait_seconds(2.95)
    tap(KEY_R)
    await wait_seconds(1.623)
    for i in 60:
        hands.mouse_look(Vector2(-6.1,.74))
        await frame()
    await wait_seconds(.816)
    for i in 49:
        hands.mouse_look(Vector2(7.47,-.96))
        await frame()
    if not check(car.cat_on,"kitten rides too"):return
    await wait_seconds(.913)

func sunny():
    var a=g.patio
    h.warp(g.land.at(-4.32,1.66))
    skip_ahead(.43)
    tap(KEY_F)
    for j in 345:
        if g.mode=="patio":break
        g.advance(dt)
    if not check(g.mode=="patio","patio"):return
    marker("四把椅子的午饭")
    await wait_seconds(3.773)
    var seats=a.totals.best[0].duplicate()
    for i in 4:
        tap(KEY_1+seats[i])
        await wait_seconds(1.458)
    for _j in 160:
        if a.settled():break
        await frame()
    await wait_seconds(.946)
    if not check(a.full() and a.settled(),"four seats"):return
    tap(KEY_E)
    for _j in 270:
        if a.stage=="serve":break
        await frame()
    if not check(a.stage=="serve","have tray"):return
    await wait_seconds(.653)
    marker("_serving")
    for guest in [1,2,0,3]:
        tap(KEY_1+seats[guest])
        for i in 227:
            if a.runner.tempo>.0:break
            await frame()
        await wait_seconds(4.177)
    if not check(book.phase==book.CLOSED,"shared meal"):return
    marker("_table")
    await wait_seconds(2.356)

func shower():
    if not check(g.rain.offer(),"sunshower"):return
    g.quest.seek("say_lan",true)
    for _i in 463:
        if g.mode=="chat":break
        g.advance(dt)
    if not check(g.mode=="chat","Lan"):return
    marker("一把伞")
    await speech()
    for _i in 193:
        if g.mode=="field" and g.rain.together():break
        await frame()
    if not check(g.rain.together(),"umbrella"):return
    await wait_seconds(.871)
    tap(KEY_H)
    var spot=g.land.at(-18.71,4.37)
    if not check(h.go(spot,2.646),"walk in the rain"):return
    marker("_rain")
    await wait_seconds(1.344)
    tap(KEY_SPACE)
    await wait_seconds(1.15)
    if not h.moving_to:h.go(spot,2.421)
    for i in 393:
        if not h.moving_to:break
        await frame()
    for i in 44:
        hands.mouse_look(Vector2(12.9,.48))
        await frame()
    await wait_seconds(1.616)

func on_the_cliff():
    h.warp(g.land.at(2.61,33.21),.27)
    skip_ahead(.506)
    g.panel("finish")
    skip_ahead(.691)
    tap(KEY_G)
    for _i in 640:
        if g.mode=="garden":break
        g.advance(dt)
    skip_ahead(1.43)
    if not check(g.mode=="garden","picnic place"):return
    marker("外婆的花桌布")
    await wait_seconds(1.766)
    tap(KEY_E)
    await wait_seconds(1.544)
    var q=g.tea
    if not check(q.seated and g.mode=="tea","a table for two"):return
    for i in 5:
        if i==2:
            tap(KEY_R)
            marker("_thewish")
            await wait_seconds(1.433)
        if not check(not q.running and q.task==i,"cups"):return
        tap(KEY_E)
        for j in 201:
            if not q.running:break
            await frame()
        await wait_seconds(.856)
    tap(KEY_H)
    await wait_seconds(2.832)

func silver():
    var v=g.voyage
    h.warp(g.town.landmarks.dock,.26)
    g.lens.snap_angle(-2.136,.274,4.286)
    g.lens.pursuit(.0)
    v.board(0)
    if not check(v.stage in ["cast","board"],"boarding at dawn"):return
    marker("追一群银翅")
    for _i in 301:
        if v.stage=="helm":break
        await frame()
    if not check(v.stage=="helm","helm"):return
    await wait_seconds(.92)
    tap(KEY_T)
    marker("_sail")
    for j in ceili(37./dt):
        if v.shoal.focus>=0 or v.stage!="helm":break
        await frame()
    if not check(v.shoal.focus>=0,"a silverwing on the water"):return
    await wait_seconds(.412)
    tap(KEY_F)
    marker("_sea")
    await wait_seconds(.942)
    tap(KEY_H)
    await wait_seconds(4.237)
    await wait_seconds(1.85)

func sparrow():
    h.warp(g.land.at(-8.31,21.08),.24)
    hands.garden()
    var positions=[[0,-8.42,22.86,.0],[2,-7.03,21.87,.0]]
    for row in positions:
        g.yard.select(row[0])
        g.yard.aim=g.land.at(row[1],row[2])
        g.yard.angle=row[3]
        hands.plant()
    g.back()
    g.quest.gift(0)
    skip_ahead(.679)
    if not check(g.mode=="sit","a bench on the coast"):return
    marker("掌心的客人")
    await wait_seconds(1.197)
    tap(KEY_F)
    await wait_seconds(3.11)
    if not check(g.birds.stage=="palm","sparrow"):return
    tap(KEY_H)
    await wait_seconds(4.744)
    await wait_seconds(.924)

func fair():
    var f=g.fairs
    var a=f.program
    if not check(a!=null and f.after_close(),"after closing"):return
    h.warp(a.mark)
    skip_ahead(1.44)
    g.quest.interact("fair")
    for i in 517:
        if f.stage in ["greeting","play"] or g.mode=="chat":break
        g.advance(dt)
    print("FAIR START ",f.stage)
    if f.stage!="play":
        tap(KEY_ENTER)
        skip_ahead(1.718)
    for i in 11:
        if g.mode!="chat":break
        g.film.advance(true)
        skip_ahead(.277)
    if not check(f.stage=="play","fair ready "+f.stage):return
    if episode=="ducks":
        marker("水车边的纸船")
        await wait_seconds(2.343)
        for j in book.tray.size():
            var buoy=a.buoys[j]
            if not buoy.visible:continue
            var p=g.lens.cam.unproject_position(buoy.position+Vector3.UP*.262)
            hands.down(12,p,false,true)
            hands.up(12,p)
            for i in 218:
                if not buoy.visible:break
                await frame()
        if not check(f.stage=="celebrate","paper boat"):return
        await wait_seconds(3.64)
    else:
        marker("灯火照回家")
        var sky=a.caster
        await wait_seconds(3.317)
        for i in 3:
            var cam=g.lens.cam
            var origin=cam.unproject_position(sky.front)
            hands.down(6,origin,false,true)
            var before=origin
            var motion=-sky.spin*cam.get_viewport().get_visible_rect().size.y/2.882
            for j in 29:
                var to=origin+motion*smoothstep(.0,1.,(j+1.)/29.)
                hands.drag(6,to,to-before)
                before=to
                await frame()
            hands.up(6,before)
            for j in 114:
                if sky.solved:break
                await frame()
            if not check(sky.solved,"light "+str(i)):return
            await wait_seconds(3.866)
        await wait_seconds(3.871)
