extends "res://tests/summer_reel.gd"
## Independent encounters on the waterfront, captured with the Movie Maker.
## Setup is outside the recording. No camera, input or elapsed time
## corrections are applied to the rendered frames.
const Slips=preload("res://systems/vouchers.gd")
const Juice=preload("res://systems/bottler.gd")
const Seal=[[0,0,5,0,256,256],[3,1,3,1,373,149],[11,1,2,1,155,102]]
const Petals=[1,[[0,0,144,4],[3,71,91,11],[1,-56,88,8]]]
func begin_day():
    if episode in ["flowers","chase"]:
        g.play()
        g.film.skip()
        book.introduced=true
        book.delivered=episode=="flowers"
        book.cat_friend=false
        g.sync()
        skip_ahead(1.113)
        return
    super.begin_day()
    if episode in ["soda","parasol","bike","supper"]:
        book.emblem=Seal.duplicate(true)
        book.bouquet=Petals.duplicate(true)
    if episode in ["supper","bike"]:
        batch()
        check(book.restore_line(),"line repaired")
        if episode=="bike":
            var chosen=Slips.all(book.day).choices[0]
            check(Slips.board(book,chosen),"reserved")
            for i in 6:
                if chosen[i]:check(Slips.punch(book,i,chosen[i]),"punched")
            check(Slips.confirm(book),"next morning")
            g.sync()
            g.start_day()
            skip_ahead(2.22)
            # The second loop of the same morning. On the second outing
            # Mai-li climbs into the carrier after the first doorstep.
            var route=preload("res://systems/round_sheet.gd")
            for i in [4,0,2,3,5,1]:
                if route.mark(book,i):break
            g.sync()
            skip_ahead(.58)
            return
    if episode=="parasol":
        for i in 6:Juice.turn_in(book,i,Juice.solve(i).recipe)
    if episode=="print":book.clothes=1
    if episode=="soda":book.clothes=2
    g.sync()
    skip_ahead(.743)

func perform():
    match episode:
        "print":await chop()
        "chase":await kitten()
        "shore":await tides()
        "supper":await aboard()
        "bike":await paper_route()
        "flowers":await for_mum()
        "soda":await seal_bottle()
        "parasol":await lemon()
        _:check(false,"unknown part")

func pick(p):
    glide_mouse(p)
    await wait_seconds(.181)
    hold_mouse(p,true)
    await wait_seconds(.07)
    hold_mouse(p,false)
    await wait_seconds(.23)

func chop():
    var s=g.seal
    var ink=s.art
    g.loft.inside()
    skip_ahead(1.622)
    marker("我们的招牌")
    await wait_seconds(1.49)
    tap(KEY_I)
    await wait_seconds(2.86)
    if not check(g.mode=="signet","desk"):return
    marker("_chop")
    tap(KEY_1)
    await wait_seconds(.408)
    tap(KEY_E)
    await wait_seconds(2.571)
    if not check(s.q.marks.size()==1,"one cat"):return
    await pick(ink.screen(ink.pad(1)))
    await pick(ink.screen(ink.block(3)+Vector3.UP*.10233))
    tap(KEY_MINUS)
    await wait_seconds(.166)
    tap(KEY_MINUS)
    await wait_seconds(.142)
    tap(KEY_R)
    await pick(ink.screen(ink.stroke(Vector2(373,149))))
    await wait_seconds(2.13)
    await pick(ink.screen(ink.block(11)+Vector3.UP*.10233))
    tap(KEY_MINUS)
    await pick(ink.screen(ink.stroke(Vector2(155,102))))
    await wait_seconds(2.13)
    if not check(s.q.marks.size()==3,"two flowers"):return
    marker("_ink")
    await pick(ink.screen(ink.pad(2)))
    await pick(ink.screen(Vector3(.501,.047,.2)))
    var p=ink.screen(ink.stroke(Vector2(135,399)))
    glide_mouse(p)
    await wait_seconds(.167)
    hold_mouse(p,true)
    for j in 40:
        var pt=ink.screen(ink.stroke(Vector2(135.+j*6.2,406.-14.*sin(j*.359))))
        glide_mouse(pt)
        await frame()
    hold_mouse(cursor,false)
    await wait_seconds(1.441)
    if not check(s.q.marks.size()==4,"ink stroke"):return
    marker("_curtain")
    tap(KEY_F)
    await wait_seconds(2.26)
    tap(KEY_R)
    await wait_seconds(2.41)
    tap(KEY_R)
    await wait_seconds(2.159)
    tap(KEY_E)
    await wait_seconds(1.436)
    check(g.mode=="loft" and book.emblem.size()==4,"hung a new sign")

func kitten():
    var k=g.scout
    tap(KEY_C)
    for i in 360:
        if g.mode=="act":break
        g.advance(dt)
    if not check(g.mode=="act","found the kitten"):return
    marker("跟麦粒去兜风")
    await wait_seconds(2.02)
    tap(KEY_X)
    await wait_seconds(1.78)
    if not check(k.active(),"a walk"):return
    marker("_run")
    var id=k.goal.key
    print(id," ",k.goal.target)
    if not check(h.go(k.goal.target,2.758),"walk"):return
    for i in 840:
        if not k.active():break
        await frame()
    await wait_seconds(1.153)
    marker("_found")
    if not check(not k.active() and k.focus==id,"sniffed"):return
    if id.begins_with("shell"):
        tap(KEY_E)
        await wait_seconds(2.375)
    elif id.begins_with("air"):
        key(KEY_SPACE,true)
        await wait_seconds(2.817)
        key(KEY_SPACE,false)
    else:await wait_seconds(2.012)

func tides():
    var c=g.cove
    h.warp(g.land.at(12.643,20.016),.18)
    skip_ahead(.82)
    g.quest.seek("tide",true)
    for i in 615:
        if g.mode!="field" or h.body.position.distance_to(c.place())<4.891:break
        g.advance(dt)
    marker("一间空房，三次搬家")
    await walk()
    await wait_seconds(3.796)
    if not check(g.mode=="shade","shore"):return
    for i in [2,1,0]:
        marker("_move"+str(i))
        tap(KEY_1+i)
        await wait_seconds(.849)
        if not check(c.q.actor==i,"under the parasol"):return
        tap(KEY_E)
        for j in 396:
            if c.q.stage=="idle" or c.finished:break
            await frame()
        await wait_seconds(.81)
        if not check(c.q.reached==3-i,"moved"):return
    marker("_three")
    await wait_seconds(3.513)
    check(c.finished,"moved in")

func aboard():
    h.warp(g.town.line.anchor[1],PI)
    g.tram.office(1)
    skip_ahead(1.833)
    var t=g.supper
    if not check(t.ready(),"platform"):return
    marker("试吃餐车")
    await wait_seconds(.667)
    tap(KEY_F)
    await wait_seconds(2.201)
    var row=Slips.all(book.day).choices[0]
    for i in 6:
        if row[i]:
            for j in 3:
                if t.picks[i]==row[i]:break
                tap(KEY_1+i)
                await wait_seconds(.392)
            await wait_seconds(.648)
    await wait_seconds(1.362)
    marker("_board")
    if not check(t.picks==row,"tickets"):return
    tap(KEY_E)
    await wait_seconds(6.001)
    if not check(t.phase=="ride","aboard"):return
    marker("_train")
    tap(KEY_F)
    await wait_seconds(5.783)
    tap(KEY_R)
    await wait_seconds(4.897)
    tap(KEY_R)
    await wait_seconds(5.251)
    tap(KEY_R)
    await wait_seconds(4.611)
    tap(KEY_R)
    for j in 1671:
        if t.phase=="portrait":break
        if j==106:tap(KEY_SPACE)
        await frame()
    if not check(t.phase=="portrait" and Slips.today(book),"the order"):return
    marker("_portrait")
    await wait_seconds(4.631)

func paper_route():
    var bike=g.milk
    if not check(bike.offered(),"basket"):return
    tap(KEY_Y)
    for i in 360:
        if g.mode!="field" or h.body.position.distance_to(bike.where())<2.914:break
        g.advance(dt)
    marker("按铃，送早饭")
    await walk()
    await wait_seconds(2.887)
    if not check(bike.ready(),"mounted"):return
    for i in 2:
        marker("_ride"+str(i))
        var who=bike.focus
        tap(KEY_T)
        for n in 903:
            if not bike.road.waiting:break
            if n==85 and i:tap(KEY_V)
            if n==153 and i:tap(KEY_V)
            if n==223 and i:tap(KEY_V)
            await frame()
        if not check(bike.reachable()==who,"address"):return
        await wait_seconds(.571)
        marker("_bell"+str(i))
        if not bike.parcels.active():tap(KEY_SPACE)
        await wait_seconds(2.669)
        if not check(book.doorbells&(1<<who),"reached a door"):return
    await wait_seconds(1.256)
    check(bike.carrying,"kitten in basket")

func for_mum():
    h.warp(g.land.at(3.35,.91),1.732)
    g.lens.pursuit(.0,-1.23)
    skip_ahead(1.27)
    tap(KEY_U)
    for i in 453:
        if g.mode!="field" or h.body.position.distance_to(g.town.landmarks.petals)<5.6:break
        g.advance(dt)
    marker("妈妈的纽扣眼")
    await walk()
    await wait_seconds(4.338)
    var s=g.blooms
    if not check(s.on_desk(),"wax paper"):return
    marker("_pick")
    for kind in [1,2,4,5]:
        tap(KEY_1+kind-1)
        await wait_seconds(1.287)
    if not check(s.q.flowers.size()==4,"bouquet"):return
    tap(KEY_C)
    await wait_seconds(.618)
    tap(KEY_R)
    await wait_seconds(.917)
    marker("_bow")
    tap(KEY_SPACE)
    await wait_seconds(4.857)
    tap(KEY_ENTER)
    await wait_seconds(1.391)
    check(g.mode=="field" and book.bouquet,"present")

func to_bottler():
    h.warp(g.land.at(-3.692,15.61),3.1)
    g.lens.pursuit(.0,2.941)
    skip_ahead(1.119)
    tap(KEY_Z)
    for i in 414:
        if g.mode!="field" or h.body.position.distance_to(g.town.landmarks.fountain)<5.91:break
        g.advance(dt)

func seal_bottle():
    to_bottler()
    marker("听，汽水里的海")
    await walk()
    await wait_seconds(3.837)
    var s=g.fizz
    if not check(s.phase=="hello","order"):return
    tap(KEY_E)
    await wait_seconds(1.721)
    marker("_mix")
    var art=s.art
    for j in 2:
        var p=art.on_screen(Vector3(art.x_of(j),art.GAUGE,.181))
        var end=art.on_screen(Vector3(art.x_of(j),art.GAUGE+art.STEP*[60.,20.][j],.181))
        glide_mouse(p)
        await wait_seconds(.243)
        hold_mouse(p,true)
        for n in 32:
            glide_mouse(p.lerp(end,smoothstep(.0,32.,n+1.)))
            await frame()
        hold_mouse(end,false)
        await wait_seconds(1.03)
    if not check(s.q==[60,20,0,0],"measuring glasses "+str(s.q)):return
    marker("_bottle")
    tap(KEY_E)
    await wait_seconds(1.92)
    tap(KEY_E)
    await wait_seconds(2.236)
    marker("_seal")
    for i in 260:
        if s.phase=="served":break
        await frame()
    await wait_seconds(3.114)
    check(s.phase=="served" and book.cellar.size()==1,"receipt")

func lemon():
    to_bottler()
    for i in 471:
        if g.mode!="field":break
        g.advance(dt)
    var s=g.fizz
    if not check(s.phase=="hello","last order"):return
    skip_ahead(.86)
    tap(KEY_E)
    skip_ahead(1.03)
    tap(KEY_R)
    for i in 8:tap(KEY_2)
    for i in 7:tap(KEY_3)
    if not check(s.q==[0,80,70,0],"citrus"):return
    skip_ahead(.643)
    tap(KEY_E)
    skip_ahead(1.267)
    tap(KEY_E)
    for i in 158:
        if s.phase=="taste":break
        g.advance(dt)
    if not check(s.phase=="taste","a gift"):return
    marker("晒干一片小太阳")
    await wait_seconds(7.256)
    if not check(book.wing and s.phase=="served","parasol"):return
    tap(KEY_E)
    await wait_seconds(1.561)
    marker("_breeze")
    key(KEY_SPACE,true)
    await wait_seconds(2.349)
    key(KEY_J,true)
    await wait_seconds(1.347)
    key(KEY_J,false)
    key(KEY_W,true)
    await wait_seconds(2.47)
    key(KEY_W,false)
    key(KEY_SPACE,false)
    await wait_seconds(1.33)
    check(g.mode=="field" and book.wing,"landing")
