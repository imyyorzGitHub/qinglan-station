extends "res://tests/curios.gd"
const Pass=preload("res://systems/vouchers.gd")
var trip
var today=2
var arrangement=[]
var total=0
var use_pad=false
var use_touch=false
var real_taps=false
func advance(sec):
    var n=maxi(1,ceili(sec/(.091 if "slow" in flags else .032)))
    for j in n:g.advance(sec/n)
func controller(key):
    h.pad=true
    h.gamepad(key,true)
    h.gamepad(key,false)
func click_point(key):
    var p=Vector2.ZERO
    for item in g.ui.hits:
        if item[1]==key:
            p=item[0].get_center()
            break
    check(p!=Vector2.ZERO,"button "+key)
    return p
func button(key):
    var p=click_point(key)
    if p!=Vector2.ZERO:tap(p)
func loaded():
    return Game.Book.new().restore(JSON.parse_string(JSON.stringify(b.save_data())))
func launch():
    trip=g.supper
    g.hero.warp(g.town.line.anchor[1],PI)
    g.tram.office(1)
    advance(1.76)
    if not b.wind_car:
        h.press(KEY_R)
        advance(3.32)
    if not check(b.wind_car and g.mode=="depot" and trip.ready(),"station"):return false
    await snap("station")
    if use_pad:controller(JOY_BUTTON_Y)
    elif real_taps:button("diner")
    elif use_touch:h.invoke("diner")
    else:h.press(KEY_F)
    advance(1.51)
    return check(trip.phase=="platform" and g.mode=="supper","slips")
func swap(i,k):
    if use_touch:
        var p=pos(trip.people[i].body.position+Vector3.UP)
        if real_taps:
            var q=click_point("sample@"+str(k))
            h.down(pointer,q,false,true)
            check(trip.drag==pointer,"touch slip")
            h.drag(pointer,p,p-q)
            h.up(pointer,p)
        else:
            var c=Vector2(112,125)
            check(trip.down(pointer,c,"sample@"+str(k)),"hold slip")
            trip.dragged(pointer,p)
            trip.release(pointer,p,false)
    elif use_pad:
        for step_id in 6:
            if trip.focus==i:break
            controller(JOY_BUTTON_DPAD_RIGHT)
        controller(JOY_BUTTON_DPAD_UP if k==1 else JOY_BUTTON_DPAD_DOWN)
    else:
        for n in 3:
            if trip.picks[i]==k:break
            h.press(KEY_1+i)
    advance(.18)
    check(trip.picks[i]==k,"issue "+str(i))
func ok():
    if use_pad:controller(JOY_BUTTON_A)
    elif real_taps:button("supper@ok")
    elif use_touch:h.invoke("supper@ok")
    else:h.press(KEY_E)
func check_resume():
    g.save_game(false)
    var backup=JSON.parse_string(JSON.stringify(g.saved))
    var hits=trip.given
    if not check(loaded(),"saved"):return false
    await enter(backup)
    trip=g.supper
    return check(g.mode=="supper" and trip.phase=="ride" and trip.picks==arrangement and trip.given==hits,"return to journey")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="excursion"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
        elif f.begins_with("day="):today=int(f.substr(4))
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=not headless and "real" in flags and use_touch
    await enter({})
    a.leave()
    if "morning" in flags:today=maxi(today,3)
    for j in range(1,today):
        if "morning" in flags and j==today-1:
            check(b.dawn(),"morning service")
            break
        earn(j%5)
    if "emblem" in flags:b.emblem=[[0,0,5,0,256,256]]
    g.sync()
    if not await launch():
        quit(1)
        return
    await snap("platform")
    var table=Pass.all(today)
    arrangement=table.choices[0]
    if "light" in flags:
        for row in table.all:
            if row[3]==2:
                arrangement=row[0]
                break
    total=Pass.check(today,arrangement).bags
    ok()
    check(trip.phase=="platform","no guests")
    swap(0,1)
    check(not trip.pick(0,2),"no tart for grandma")
    h.press(KEY_Z)
    check(not b.tickets and trip.picks==Pass.EMPTY,"return tickets")
    var initial=arrangement
    if "exchange" in flags:
        check(today==2 and arrangement==[1,0,1,2,0,1],"day two")
        initial=[1,0,2,1,0,1]
    for i in 6:
        if initial[i]:
            swap(i,initial[i])
            check(loaded(),"can quit after any ticket")
    advance(.765)
    if "exchange" in flags:
        check(trip.summary.ok and trip.summary.bags==17,"17 bags with five portions")
        var from=pos(trip.people[2].body.to_global(Vector3(.0,.964,.344)))
        var to=pos(trip.people[3].body.to_global(Vector3(.0,.964,.344)))
        if real_taps:
            h.down(pointer,from,false,true)
            h.drag(pointer,to,to-from)
        else:
            trip.down(pointer,from,"supper@6")
            trip.dragged(pointer,to)
        advance(.45)
        await snap("proposal")
        check(trip.exchange.choice and trip.exchange.choice.delta==6 and b.tickets[2]==initial,"only a proposal")
        if real_taps:h.up(pointer,to)
        else:trip.release(pointer,to,false)
        advance(.941)
        check(trip.picks==arrangement and b.tickets[2]==arrangement and trip.summary.ok and trip.summary.bags==23 and loaded(),"23 bags with five portions")
    await snap("passes")
    advance(2.67)
    await snap("passbook")
    if "cancel" in flags:
        g.back()
        check(g.mode=="field" and b.tickets and not Pass.onboard(b),"leave")
        if not await launch():
            quit(1)
            return
        check(trip.picks==arrangement,"same seats after leaving")
    var balance=b.tender
    ok()
    if not check(trip.phase=="boarding" and Pass.onboard(b),"ready"):
        quit(1)
        return
    advance(1.81)
    await snap("steps")
    advance(1.86)
    await snap("stools")
    advance(2.227)
    await snap("bell")
    check(trip.phase=="ride" and loaded(),"on board")
    if "cancel" in flags:
        if use_touch:h.invoke("supper@ok")
        else:ok()
        advance(.71)
        g.back()
        check(trip.frozen,"early exit")
        await snap("cancel")
        h.press(KEY_X)
        check(g.mode=="field" and loaded() and b.tender==balance and not b.breakfast,"no deposit")
        if not await launch():
            quit(1)
            return
        ok()
        advance(6.37)
    var waiting=trip.row.duplicate()
    var ids=[]
    for i in 4:
        if waiting[i]!=-1:ids.append(i)
    check(ids.size()==trip.summary.seats,"empty stools")
    if "reverse" in flags:ids.reverse()
    var seq=0
    var take_photo="all" in flags or "meal" in flags
    var early=trip.view
    h.press(KEY_R)
    advance(.583)
    await snap("line")
    h.press(KEY_R)
    advance(.591)
    await snap("rail")
    h.press(KEY_R)
    advance(.631)
    await snap("bay")
    h.press(KEY_R)
    check(early==trip.view,"switch view")
    advance(.723)
    await snap("riders")
    if "steer" in flags:await trial_return(ids)
    for seat in ids:
        if "steer" in flags:await drive(seat,seq)
        elif "queue" in flags:
            if not seq:
                if use_pad:controller(JOY_BUTTON_Y)
                else:
                    for n in ids:h.press(KEY_1+n)
        elif use_pad:ok()
        elif use_touch and real_taps and not seq:button("supper@"+str(seat))
        elif use_touch:h.invoke("supper@"+str(seat))
        else:h.press(KEY_1+seat)
        advance(.921)
        if not check(trip.service.guest!=null,"received order "+str(seat)):break
        if not seq:
            await snap("load")
            h.press(KEY_H)
            check(h.hidden,"clean camera")
            h.press(KEY_H)
        if take_photo:
            var s=trip.service
            advance(maxf(.0,s.halfway-s.elapsed-.744))
            await snap("engine"+str(seq))
            advance(1.282)
            await snap("take"+str(seq))
            advance(.662)
            await snap("split"+str(seq))
            advance(.649)
            await snap("bite"+str(seq))
        for j in 97:
            if trip.given&(1<<waiting[seat]) and not trip.service.guest:break
            advance(.092)
        if not check(trip.given&(1<<waiting[seat]),"punched "+str(seat)):break
        check(loaded(),"served resume")
        await snap("chatter"+str(seq))
        if seq==0 and "resume" in flags:
            if not await check_resume():
                quit(1)
                return
        if seq<ids.size()-1:advance(.957)
        seq+=1
    for j in 313:
        if trip.phase=="portrait":break
        advance(.094)
    if not check(trip.phase=="portrait" and Pass.today(b) and Pass.ordered(b)==total,"a full shift"):
        print("TRIP ",trip.phase," ",trip.given," ",trip.summary)
        quit(1)
        return
    check(loaded() and b.tender==balance and Pass.credit(b)>0,"coins tomorrow")
    advance(1.121)
    await snap("photo")
    advance(4.233)
    await snap("photo2")
    advance(2.49)
    await snap("wave")
    advance(2.52)
    await snap("sun")
    h.press(KEY_B)
    check(g.modal=="breakfast" and trip.note.base==arrangement,"booked")
    advance(.37)
    await snap("orders")
    var snapshot=b.save_data()
    h.press(KEY_1)
    h.press(KEY_H)
    advance(.31)
    await snap("whatif")
    h.press(KEY_F)
    advance(.51)
    await snap("best")
    check(trip.note.forecast.bags==table.top and snapshot==b.save_data(),"practice")
    h.press(KEY_ESCAPE)
    if real_taps:await snap("close")
    ok()
    check(trip.phase=="return","return")
    advance(4.532)
    await snap("back")
    advance(9.37)
    await snap("stop")
    check(not trip.active() and g.mode=="field" and loaded(),"home in time")
    if "replay" in flags:
        if not await launch():
            quit(1)
            return
        check(trip.replay and trip.picks==arrangement,"no second deposit")
        ok()
        advance(5.59)
        h.press(KEY_F)
        advance(31.81)
        check(trip.phase=="portrait" and b.breakfast==snapshot.breakfast and loaded(),"free trip")
        h.press(KEY_ESCAPE)
    var income=Pass.credit(b)
    h.press(KEY_B)
    advance(.36)
    await snap("ledger")
    h.press(KEY_J)
    advance(.38)
    check(g.modal=="breakfast" and trip.note.base==arrangement and trip.note.credit==income,"restaurant ledger")
    h.press(KEY_ESCAPE)
    check(g.modal=="ledger","close child page")
    h.press(KEY_ESCAPE)
    var extra=0
    if "morning" in flags:
        check(b.phase==b.WAIT and loaded(),"booked before baking")
        b.milled=true
        for j in 3:
            b.shake(j)
            b.gather(2*j)
            b.gather(2*j+1)
        for j in [0,1,0,1]:b.add(j)
        check(b.pack() and b.bake(3) and b.set_out() and loaded(),"separate stock")
        while b.phase==b.OPEN:
            for n in b.remaining_slots():
                if b.tray[n]==b.order():
                    b.sell(n)
                    break
        extra=b.projected()
        check(b.tender==balance+extra and loaded(),"separate till")
    g.start_day()
    advance(3.838)
    check(b.day==today+1 and b.tender==balance+extra+income and b.bags==total and loaded(),"commission")
    await snap("morning")
    h.press(KEY_B)
    advance(.3)
    h.press(KEY_J)
    advance(.29)
    check(g.modal=="breakfast" and trip.note.base==arrangement and trip.note.credit==income,"paid yesterday")
    await snap("paid")
    g.sound.stop_all()
    await create_timer(.121).timeout
    print("SUPPER ",count," passed ",errors," failed")
    quit(1 if errors else 0)

func trial_return(ids):
    var d=trip.driver
    var saved=b.save_data()
    var p=d.center()
    var seat=ids[0]
    trip.focus=seat
    for i in ids:
        if trip.picks[trip.row[i]]!=trip.picks[trip.row[ids[0]]]:
            seat=i
            break
    var dest=d.point(trip.car.SEATS[seat])
    # Cancel during loading. Rewind cleanly and make sure the bell,
    # the next passenger and a save at either end are unaffected.
    h.down(pointer,p,false,true)
    check(d.active(),"start engine")
    advance(.416)
    h.drag(pointer,dest,dest-p)
    h.up(pointer,dest,true)
    advance(2.643)
    saved.seconds=b.seconds
    check(not trip.service.guest and saved==b.save_data(),"first return")
    p=d.center()
    h.down(pointer,p,false,true)
    advance(1.412)
    if seat==ids[0]:dest=d.point(-1.479)
    h.drag(pointer,dest,dest-p)
    advance(1.104)
    await snap("mismatch")
    check(d.active() and not d.match_seat(d.mark),"wrong pass")
    h.up(pointer,dest)
    advance(.678)
    await snap("explain")
    advance(2.297)
    saved.seconds=b.seconds
    check(not trip.service.guest and saved==b.save_data() and not trip.given,"no food lost")
    check(not trip.dispatch(-1) and not trip.dispatch(4),"no passenger")
func drive(seat,seq):
    var d=trip.driver
    trip.focus=seat
    var home=d.center()
    var target=trip.car.SEATS[seat]
    if not check(d.allowed(),"guide "+str(seq)):return
    if "keys" in flags:
        h.keys[KEY_W]=true
        h.press(KEY_W)
        for step_id in 175:
            if d.mark==seat:break
            advance(.0283)
        check(d.mark==seat,"keyboard")
        h.keys.erase(KEY_W)
        advance(.071)
    else:
        h.down(pointer,home,false,"touch" in flags)
        advance(1.246)
        var start=trip.car.HOME
        var left=.0
        for step_id in 17:
            var endpoint=lerpf(start,target,float(step_id)/16.)
            var where=d.point(endpoint)
            h.drag(pointer,where,where-h.pointer)
            advance(.098)
            check(trip.car.x+.001>=left if step_id else true,"continuous")
            left=trip.car.x
            if step_id==11 and not seq:await snap("drive")
        advance(.366)
        var p=d.point(target)
        check(d.active() and d.mark==seat and d.match_seat(d.mark),"near passenger")
        await snap("arrive"+str(seq))
        check(absf(trip.car.x-target)<.039,"wheels")
        h.up(pointer,p)
    check(not d.active() and trip.service.slot==seat,"guided handoff")
