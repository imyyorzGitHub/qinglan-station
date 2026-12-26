extends "res://tests/supper.gd"
## The 23-bag service leaves two empty colours. Invite both without
## reducing the best possible number of orders on the next run.
const Day=preload("res://systems/day_pass.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const FOUR=45
const BOTH=18
const NEW=[0,1,0,1,2,2]
const OLD=[1,0,1,2,0,1]
var expected=BOTH
var board
var spin_start=.0
var msg=""

func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    prefix="gallery/moths"
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=not headless and use_touch and "real" in flags
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    await enter(Day.record("raincheck"))
    advance(1.41)
    await session()
    print("PAPER ",flags," ",count," checks ",errors," failures")
    g.sound.stop_all()
    quit(1 if errors>0 else 0)

func turn():
    if use_pad:controller(JOY_BUTTON_BACK)
    elif use_touch:
        if real_taps:button("supper@turn")
        else:h.invoke("supper@turn")
    else:h.press(KEY_V)

func session():
    if not check(b.day==3 and b.bags==23 and b.phase==b.WAIT,"third day"):return
    if not check(g.milk.ready(),"mounted"):return
    if "allbut" in flags:
        Sheet.mark(b,5)
        Sheet.greeted(b,5)
        expected=31
    else:
        for i in 6:
            if not OLD[i]:continue
            check(Sheet.mark(b,i) and Sheet.greeted(b,i),"answer "+str(i))
    if "posy" in flags:
        b.vanes=63
        b.doorbells=63
        expected=63
    h.press(KEY_E)
    advance(3.27)
    if not check(g.mode=="field" and loaded(),"park"):return
    var gold=b.tender
    if not await launch():return
    board=trip.breeze
    if not check(board.shown and board.mask==expected,"show coloured leaves"):return
    if not check(g.rain.enabled and g.rain.rain>.61,"rainy morning"):return
    for tag in g.rain.canopies:
        if not check(not g.rain.canopies[tag].visible,"rain stops at the eaves "+tag):return
    var anchor=board.centre()
    print("Axle ",anchor," screen ",g.get_viewport().get_visible_rect().size)
    await snap("box")
    turn()
    if not check(board.out,"first gust"):return
    advance(.73)
    await snap("rise")
    advance(.78)
    await snap("float")
    advance(1.43)
    await snap("arrive")
    for i in 6:
        var m=board.fold[i]
        if expected&(1<<i):
            if not check(m and m.trunk.visible and m.progress>=1. and m.rest==.0,"visitor "+str(i)):return
            print("Wing ",i," ",pos(m.place))
        else:check(m==null,"the colour is already there")
    if "quick" in flags:return
    for i in [2,1,3,5]:swap(i,2 if i==2 or i==5 else 1)
    advance(1.55)
    if not check(trip.summary.ok and trip.summary.bags==26,"best with artist"):return
    await snap("first")
    if not check(board.fold[1].rest==1. and board.fold[4].rest==.0,"one still has no invitation"):return
    var from=pos(trip.people[2].body.to_global(Vector3(.0,.964,.344)))
    var to=pos(trip.people[4].body.to_global(Vector3(.0,.964,.344)))
    trip.down(31,from,"supper@6")
    trip.dragged(31,to)
    advance(.633)
    await snap("hover")
    trip.release(31,to,false)
    advance(.447)
    await snap("toss")
    advance(1.67)
    if not check(trip.summary.ok and trip.summary.bags==26 and trip.picks==NEW,"another best"):return
    await snap("both")
    var you=trip.people[3]
    if not check(you.mark.distance_to(you.body.position)<.007 and you.body.terrain==null,"captain on platform"):return
    if not check(you.reach>.99 and you.contact<.019,"two hands on slip"):return
    for i in [1,4]:
        var m=board.fold[i]
        check(board.held(i)!=null and m.trunk.global_position.distance_to(m.dock)<.001,"rest on the paper")
    if not check(board.fold[1].rest==1. and board.fold[4].rest==1.,"two paper butterflies on slips"):return
    check(loaded() and b.tender==gold and b.bags==23 and b.tickets[2]==NEW,"no charge for the wind")
    h.press(KEY_Z)
    advance(1.31)
    if not check(board.fold[1].rest==1. and board.fold[4].rest==.0 and trip.summary.bags==26,"undo"):return
    turn()
    advance(2.74)
    for m in board.fold:
        if m:check(not m.trunk.visible,"back in the letterbox")
    h.press(KEY_E)
    advance(1.24)
    check(not board.shown and not board.root and not board.fold,"put away the envelope")
