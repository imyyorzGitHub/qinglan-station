extends "res://tests/after.gd"
## A round trip through the normal input layer. Includes a manual
## change of tack, a handful of salt and a re-packed hold.
const Cargo=preload("res://systems/freight.gd")
var v
var sea
var a
var debug=false
var guard=.0
var watch=false
var history=[]
var menu=""
func photograph(tag):
    if "report" in flags:
        print(tag,"  ",v.stage," ",a.action," ",h.body.position," elapsed %.2f"%g.elapsed," boat ",sea.center," ",g.mode," ",a.current," ",b.freight)
    await photo(tag)
func to_stage(name,timeout=13.):
    for j in ceili(timeout/dt):
        if v.stage==name:break
        step(dt)
    return check(v.stage==name,"reach "+name+" from "+v.stage)
func restore_check(tag):
    resume(tag)
    var record=g.saved
    check(record.deck.size()==6,"deck state")
    check(record.freight==b.freight,"freight")
func to_action(code,action,label):
    keys.press(code)
    for j in ceili(24./dt):
        if a.action==action:break
        step(dt)
    return check(a.action==action,"action "+label+" "+a.action+" "+a.destination)
func inspect(code,label):
    if not to_action(code,"pick",label):return
    step(.67)
    await photograph(label+"s")
    step(.076)
    await photograph(label+"0")
    step(.546)
    await photograph(label+"1")
    step(.526)
    await photograph(label+"2")
    step(.398)
    await photograph(label+"b")
    step(.288)
    await photograph(label+"c")
    step(.684)
    if "report" in flags:print("hand error ",label," ",a.forage.records)
    await photograph(label+"3")
    restore_check(label)
func trip(home):
    var folder="home" if home else "over"
    if not to_stage("helm"):return
    keys.press(KEY_T)
    check(sea.traveling,"taken helm")
    step(.667)
    await photograph(folder+"1")
    step(4.01)
    await photograph(folder+"2")
    if not home:
        keys.press(KEY_R)
        step(.821)
        await photograph("threequarter")
        keys.press(KEY_R)
        step(1.347)
        await photograph("bow")
        keys.press(KEY_R)
        step(.951)
    restore_check(folder)
    step(5.11)
    await photograph(folder+"3")
    if not to_stage("furl",88.):return
    step(1.37)
    await photograph(folder+"4")
    step(2.16)
    await photograph(folder+"5")
    if not to_stage("land"):return
    step(1.023)
    await photograph(folder+"6")
    step(1.537)
    await photograph(folder+"7")
    step(.971)
func run():
    flags=OS.get_cmdline_user_args()
    game_day=1
    dt=.0723
    prefix="tack"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("day="):game_day=int(opt.substr(4))
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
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
    v=g.voyage
    sea=v.sea
    a=v.walk
    g.play()
    g.film.skip()
    if "touch" in flags:g.touch=true
    if "large" in flags:g.prefs.large=true
    if "reduced" in flags:g.prefs.reduced=true
    if "pad" in flags:keys.pad=true
    b.delivered=true
    b.cat_friend="nocat" not in flags
    b.water=true
    b.gates=[0,2,0]
    sell([0,1,0,1])
    check(b.mend(),"payday")
    b.rang=true
    b.home=true
    b.letters=[4]
    if "apron" in flags:b.clothes=1
    if "sailor" in flags:b.clothes=2
    for d in range(1,game_day):
        b.dawn()
        if d<game_day-1 or "sunset" in flags:sell([0,0,1,1])
    g.sync()
    step(.71)
    h.warp(g.town.landmarks.dock,.26)
    g.lens.snap_angle(-2.136,.274,4.286)
    g.lens.pursuit(.0)
    step(1.123)
    g.banner_time=.0
    await photograph("start")
    keys.press(KEY_M)
    step(.576)
    await photograph("ports")
    keys.press(KEY_O)
    if not to_stage("board"):
        end_trip()
        return
    restore_check("boarding")
    for j in 7:
        step(.362)
        await photograph("jump"+str(j))
    step(.916)
    await photograph("out0")
    step(1.794)
    await photograph("out1")
    if not to_stage("helm"):
        end_trip()
        return
    await photograph("out2")
    step(1.57)
    keys.press(KEY_E)
    step(1.318)
    check(not sea.hoist,"reef")
    keys.keys[KEY_SPACE]=true
    keys.keys[KEY_A]=true
    step(.226)
    keys.keys.erase(KEY_A)
    await photograph("pull")
    step(.512)
    await photograph("rest")
    keys.keys.clear()
    check(sea.strokes>0,"pull")
    keys.press(KEY_E)
    await trip(false)
    if not check(g.mode=="isle","visit"):
        end_trip()
        return
    await photograph("jetty")
    restore_check("arrival")
    keys.press(KEY_M)
    step(.51)
    await photograph("hold")
    keys.press(KEY_M)
    if to_action(KEY_F,"counter","lemons"):
        for j in 5:
            step(1.096)
            await photograph("soda"+str(j))
        check(a.soda.waiting,"cups filled")
        keys.press(KEY_SPACE)
        step(.641)
        check(a.soda.selected(1),"extra lemon")
        keys.press(KEY_E)
        for j in 6:
            step(1.197)
            await photograph("soda"+str(j+5))
    check(b.soda and a.action=="","kiosk")
    await inspect(KEY_N,"brine")
    await inspect(KEY_N,"extra")
    check(Cargo.weight(b.freight)==6,"both jars")
    keys.press(KEY_BACKSPACE)
    step(.434)
    check(Cargo.weight(b.freight)==3,"return jar")
    await inspect(KEY_2 if "middle" in flags else KEY_1,"fruit")
    await inspect(KEY_3,"more")
    check(Cargo.weight(b.freight)==7 and Cargo.quantity(b.freight)==Vector2i(2,1),"capacity")
    keys.press(KEY_M)
    step(.482)
    await photograph("chosen")
    keys.press(KEY_M)
    keys.press(KEY_R)
    if not to_stage("board",26.):
        end_trip()
        return
    step(1.3)
    await photograph("return")
    await trip(true)
    check(g.mode=="field","returned")
    check(b.crates.size()==3 and b.deck.is_empty(),"order intact")
    check(h.body.position.distance_to(g.town.landmarks.sail)<.2,"our pier")
    check(not v.ship.aboard and not g.pets.hugged,"unloaded")
    resume("done")
    step(1.19)
    await photograph("harbor")
    if g.mode=="field" and b.crates.size()==3:await delivery()
    end_trip()
func delivery():pass
func end_trip():
    print("Journey complete ",checks," checks ",failures," errors")
    g.sound.stop_all()
    await create_timer(.137).timeout
    quit(0 if failures==0 else 1)
