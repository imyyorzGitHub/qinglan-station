extends "res://tests/supper.gd"
## Exercise the printed slips themselves, empty hands, an incompatible
## flavour, a new district violation, simultaneous undo and a real ride.
const Swap=preload("res://systems/slip_swap.gd")
const BEFORE=[1,0,2,1,0,1]
const AFTER=[1,0,1,2,0,1]
var trade
var sheet
var dt=1./30.
var spread=100.
var speed=.0
var submitted=0
var cases=0

func enumerate():
    for day in range(1,6):
        for value in range(729):
            var line=[]
            var mask=value
            var able=true
            for i in 6:
                var k=mask%3
                mask=mask/3
                if k and Pass.DEMAND[day-1][i][k-1]==0:able=false
                line.append(k)
            if not able:continue
            var before=Pass.check(day,line)
            for i in 6:
                if not line[i]:continue
                for j in 6:
                    if i==j:continue
                    var res=Swap.compare(day,line,i,j)
                    var trial=line.duplicate()
                    trial[i]=line[j]
                    trial[j]=line[i]
                    var can=true
                    var n=0
                    for index in 6:
                        if not trial[index]:continue
                        var order=Pass.DEMAND[day-1][index][trial[index]-1]
                        if not order:can=false
                        n+=order
                    var correct=true
                    if res.same:correct=line[i]==line[j] and not res.list
                    elif res.refuse>=0:correct=not can and not res.list
                    elif can:
                        var expected=Pass.check(day,trial)
                        correct=res.report==expected and res.list==trial and trial!=line
                        correct=correct and expected.used==before.used and expected.seats==before.seats and expected.rolls==before.rolls and expected.tarts==before.tarts
                        correct=correct and expected.bags==n and res.delta==n-before.bags
                        var back=Swap.compare(day,trial,j,i)
                        correct=correct and back.delta==-res.delta and back.list==line
                    else:correct=false
                    if not correct:
                        printerr("FAIL ",day," ",line," ",i," ",j," ",res)
                        quit(1)
                        return
                    cases+=1
    print("CHECKED ",cases," pairs across five market days")
    quit(0 if cases==29700 else 1)

func run():
    flags=OS.get_cmdline_user_args()
    if "all_lists" in flags:
        enumerate()
        return
    headless=DisplayServer.get_name()=="headless"
    prefix="slip"
    for arg in flags:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
        if arg.begins_with("fps="):dt=1./float(arg.substr(4))
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=not headless and "real" in flags and use_touch
    await enter({})
    a.leave()
    earn(1)
    g.sync()
    if real_taps and not "all" in flags:flags.append_array(["platform","station","start","arrived","onlytwo","consider"])
    if not await launch():
        quit(1)
        return
    trade=trip.exchange
    sheet=trade.paper
    await exercise()
    print("SLIPS ",flags," ",count," checks ",errors," failures; clearance %.3f m speed %.3f m/s; used "%[spread,speed],submitted," pairs")
    quit(1 if errors else 0)

func travel_time(seconds):
    var n=maxi(1,ceili(seconds/dt))
    var previous=[Vector3.INF,Vector3.INF]
    for i in n:
        g.advance(seconds/n)
        if trip.phase!="platform":continue
        for j in 2:
            var card=sheet.cards[j]
            if not card.visible:
                previous[j]=Vector3.INF
                continue
            if previous[j].is_finite():speed=maxf(speed,card.global_position.distance_to(previous[j])*n/seconds)
            previous[j]=card.global_position
        if sheet.cards[0].visible and sheet.cards[1].visible:
            spread=minf(spread,sheet.cards[0].position.distance_to(sheet.cards[1].position))

func inspect(id):
    print(id," ",trade.source," ",trade.target," ",trip.picks," ",trip.summary.bags," ",trade.verdict()," ",trip.caption)
    await snap(id)

func aim_at(i):
    var w=trip.people[i]
    return pos(w.body.to_global(Vector3(.0,.964,.344)))

func down(i):
    var p=aim_at(i)
    if real_taps:
        h.down(pointer,p,false,true)
    else:
        trip.down(pointer,p,"supper@"+str(3*i))
    return check(trip.drag==pointer,"take from "+str(i)+" "+str(p))

func move(i):
    var p=aim_at(i)
    if real_taps:h.drag(pointer,p,p-trip.cursor)
    else:trip.dragged(pointer,p)

func let_go(i,cancel=false):
    var p=aim_at(i)
    if real_taps:h.up(pointer,p,cancel)
    else:trip.release(pointer,p,cancel)

func once(i):
    down(i)
    let_go(i)

func rewind_once():
    if use_pad:controller(JOY_BUTTON_Y)
    elif real_taps:button("supper@clear")
    else:h.press(KEY_Z)

func exchange(i,j):
    # Use the keyboard and gamepad only on the first successful swap.
    if "point" in flags:
        if real_taps:button("supper@exchange")
        else:trip.command("exchange")
        once(i)
        once(j)
    elif "drag" in flags:
        if not down(i):return
        move(j)
    elif use_pad:
        for step_id in 6:
            if trip.focus==i:break
            controller(JOY_BUTTON_DPAD_RIGHT)
        controller(JOY_BUTTON_LEFT_SHOULDER)
        controller(JOY_BUTTON_DPAD_RIGHT)
    else:
        for step_id in 6:
            if trip.focus==i:break
            h.press(KEY_RIGHT)
        h.press(KEY_F)
        h.press(KEY_1+j)
    travel_time(.358)
    await inspect("consider")
    if not check(trade.source==i and trade.target==j,"focus"):return
    check(trip.summary.bags==17 and trip.picks==BEFORE and b.tickets[2]==BEFORE,"still a proposal")
    check(trade.choice.delta==6 and trade.choice.report.bags==23 and trade.choice.report.ok,"compare")
    if "point" in flags:once(j)
    elif "drag" in flags:let_go(j)
    elif use_pad:controller(JOY_BUTTON_A)
    else:h.press(KEY_ENTER)
    submitted+=1

func hit_bounds():
    var targets=[]
    for hit in g.ui.hits:
        if hit[1].begins_with("supper@") and hit[1].get_slice("@",1).is_valid_int():targets.append(hit)
    var width=g.ui.W
    var height=g.ui.H
    check(targets.size()==16,"six passengers and ten options")
    for i in targets.size():
        var rect=targets[i][0]
        var label=targets[i][1]
        check(rect.position.x>=.0 and rect.end.x<=width and rect.position.y>=.0 and rect.end.y<=height,"on screen "+label)
        var number=int(label.get_slice("@",1))
        var person=number/3
        var hand=aim_at(person)
        if not number%3:check(g.ui.hit_at(hand)==label,"hit palm "+label)
        else:
            var center=rect.get_center()
            check(g.ui.hit_at(center)==label and trip.hit_person(center)==person,"hit number "+label)
        for j in i:
            check(not targets[j][0].intersects(rect),"hit overlap "+label+" / "+targets[j][1])
func exercise():
    await snap("platform")
    if real_taps:hit_bounds()
    for i in 6:
        if BEFORE[i]:swap(i,BEFORE[i])
    travel_time(.669)
    await inspect("start")
    if not check(trip.summary.ok and trip.summary.bags==17 and loaded(),"17 bags"):return
    var undo_steps=trip.prior.size()
    if real_taps:
        down(2)
        h.down(pointer+1,aim_at(3),false,true)
        h.up(pointer+1,aim_at(3))
        check(not h.contact.has(pointer+1) and trip.drag==pointer,"second finger ignored")
        h.press(KEY_ESCAPE)
        h.up(pointer,aim_at(2))
        check(trip.picks==BEFORE and not trade.active() and trip.prior.size()==undo_steps,"escape before first movement")
        down(2)
        let_go(3)
        check(trip.picks==BEFORE and not trade.active() and trip.prior.size()==undo_steps,"stray release")
    if not down(3):return
    move(2)
    travel_time(.467)
    let_go(3,true)
    travel_time(.56)
    check(trip.picks==BEFORE and not trade.active() and trip.prior.size()==undo_steps,"cancel")
    await exchange(2,3)
    if not check(trip.summary.ok and trip.summary.bags==23 and trip.picks==AFTER and loaded(),"23 bags"):return
    check(trip.prior.size()==undo_steps+1 and b.tickets[2]==AFTER,"one commit")
    var span=sheet.span
    for j in range(1,6):
        travel_time(span*.187)
        for i in [2,3]:check(trip.people[i].reach>.999,"keep waiting hands up")
        await inspect("flit"+str(j))
        if j<5:check(sheet.cards[0].visible and sheet.cards[1].visible,"two in flight")
    travel_time(.67)
    await inspect("arrived")
    if not g.prefs.reduced:
        check(spread>.131,"independent paths")
        check(speed<13.6,"smooth pull")
    for i in 6:
        for j in 2:
            check(trip.people[i].slips[j].visible==(AFTER[i]==j+1),"held once")
    if "ride" in flags:
        ok()
        check(trip.phase=="boarding" and b.tickets[2]==AFTER and Pass.onboard(b),"board")
        travel_time(5.)
        check(trip.phase=="ride" and loaded() and trip.picks==AFTER,"serve")
        await inspect("riders")
        return
    rewind_once()
    travel_time(.744)
    check(trip.picks==BEFORE and loaded(),"rewind both passengers")
    if not down(2):return
    move(0)
    travel_time(.42)
    await inspect("refuses")
    check(trade.choice.refuse==0,"grandma only wants a roll")
    let_go(0)
    travel_time(.59)
    check(not trade.active() and trip.picks==BEFORE and trip.prior.size()==undo_steps,"refuse")
    await inspect("declines")
    down(3)
    move(5)
    travel_time(.36)
    let_go(5)
    check(trip.picks==BEFORE and trip.prior.size()==undo_steps,"identical flavours")
    travel_time(.54)
    down(5)
    move(1)
    travel_time(.37)
    await inspect("instead")
    if not check(trade.choice and trade.choice.delta==-2,"one way"):return
    let_go(1)
    travel_time(.817)
    check(trip.picks==[1,1,2,1,0,0] and trip.summary.bags==15 and loaded(),"substitute")
    rewind_once()
    travel_time(.67)
    check(trip.picks==BEFORE,"undo substitution")
    down(2)
    move(3)
    travel_time(.23)
    h.press(KEY_ESCAPE)
    if real_taps:h.up(pointer,aim_at(3))
    travel_time(.65)
    check(trip.picks==BEFORE and trip.phase=="platform" and not trade.active(),"escape keeps sheet")
    trip.rewind(true)
    trip.pick(0,1)
    trip.pick(3,2)
    travel_time(.68)
    await inspect("onlytwo")
    down(3)
    move(1)
    travel_time(.52)
    await inspect("hill")
    if not check(trade.choice and trade.reason().contains("港口"),"explain missing street"):return
    let_go(1)
    travel_time(.72)
    check(not trip.summary.ok and loaded(),"legal draft")
    ok()
    check(trip.phase=="platform" and not Pass.onboard(b),"cannot depart")
    rewind_once()
    travel_time(.55)
    check(trip.summary.ok and trip.picks==[1,0,0,2,0,0] and loaded(),"restore route")
    down(0)
    move(1)
    travel_time(.41)
    let_go(1)
    travel_time(.163)
    trip.rewind()
    travel_time(.482)
    check(trip.summary.ok and not sheet.trips and trip.picks==[1,0,0,2,0,0],"undo mid-air")
    h.press(KEY_ESCAPE)
    check(trip.phase=="" and loaded(),"valid departure")
