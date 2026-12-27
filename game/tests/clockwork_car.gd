extends "res://tests/supper.gd"
const Seats=preload("res://systems/four_seats.gd")
var coach
var player
var snapshots=[]
var wallet=0

func focus_case():
    if use_pad:controller(JOY_BUTTON_RIGHT_STICK)
    elif real_taps:button("supper@coach")
    elif use_touch:h.invoke("supper@coach")
    else:h.press(KEY_G)
    advance(.594)
    return check(coach.active and g.mode=="supper" and g.lens.style=="frame","held at the counter")

func press_figure(i):
    if use_pad:
        for j in 4:
            if coach.cursor==i:break
            controller(JOY_BUTTON_DPAD_RIGHT)
        controller(JOY_BUTTON_A)
    elif real_taps:tap(coach.centre(trip,i))
    elif use_touch:h.invoke("supper@wood"+str(i))
    else:h.press(KEY_1+i)

func solve():
    for j in 3:
        if coach.order[j]==j:continue
        var src=coach.order.find(j)
        var old=coach.order.duplicate()
        press_figure(src)
        advance(.362)
        if not check(coach.grasp==src and trip.speaker==Seats.ACTORS[j],"who is in hand"):return false
        await snap("hold"+str(j))
        press_figure(j)
        advance(.307)
        await snap("flying"+str(j))
        advance(.827)
        if not check(coach.order==Seats.exchange(old,j,src) and not coach.moving(),"pair exchanged"):return false
        await snap("pass"+str(j))
    return check(coach.solved and Seats.solved(trip) and loaded(),"restored opening day")

func play():
    await enter({})
    if "math" in flags:constellation()
    a.leave()
    var start=today-1 if "morning" in flags else today
    for j in range(1,start):earn(j%5)
    if "morning" in flags:check(b.dawn(),"morning")
    g.flag("supper")
    if "emblem" in flags:b.emblem=[[0,0,5,0,256,256],[0,3,2,5,352,375]]
    g.sync()
    if not await launch():return
    coach=trip.coach
    wallet=b.tender
    await snap("stationbox")
    if "unavailable" in flags:
        h.press(KEY_G)
        h.invoke("supper@coach")
        check(not coach.active and not coach.available(trip) and not is_instance_valid(coach.toy.scene),"still wrapped")
        return
    if "family" in flags:
        if not await crossing():return
    else:
        if not focus_case():return
        player=coach.toy
    print("COACH ",coach.order," lens ",g.lens.cam.position," centre ",coach.centre(trip,1)," scale ",coach.seat_area(trip,1)," crank ",coach.crank_area(trip))
    await snap("box")
    advance(3.893)
    await snap("laid")
    if "drag" in flags:
        if not await fingers():return
    if not await solve():return
    advance(.816)
    await snap("unroll")
    advance(1.341)
    await snap("memory")
    advance(2.436)
    await snap("mum")
    advance(8.615)
    await snap("invite")
    ok()
    advance(.813)
    if not check(not coach.active and not g.moments.iris.lens.visible and b.tender==wallet,"back in station"):return
    await snap("platform")
    if "again" in flags:await again()
    if "family" in flags:await actual()

func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="car"
    today=5
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
        elif f.begins_with("day="):today=int(f.substr(4))
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=not headless and "real" in flags and use_touch
    await play()
    if is_instance_valid(g):g.sound.stop_all()
    print("CARRIAGE ",count," passed ",errors," failed")
    quit(1 if errors else 0)
func constellation():
    var counts=[0,0,0,0,0]
    var changed=[0,0,0,0,0]
    var total_states=0
    for lin in 4:
        for gu in 4:
            for lan in 4:
                for tao in 4:
                    var seats={lin:true}
                    seats[gu]=true
                    seats[lan]=true
                    seats[tao]=true
                    if seats.size()!=4:continue
                    total_states+=1
                    var order=[-1,-1,-1,-1]
                    var indices=[lin,gu,lan,tao]
                    for i in 4:order[indices[i]]=i
                    var lights=Seats.lights(order)
                    var between=(lin+1==gu and gu+1==lan) or (lan+1==gu and gu+1==lin)
                    var valid=[lin==0,between,tao+1==lan or lan+1==tao,tao==3]
                    check(lights==valid,"four passengers' wishes")
                    counts[lights.count(true)]+=1
                    for i in 4:
                        for j in range(i+1,4):
                            var other=Seats.exchange(order,i,j)
                            var after=Seats.lights(other)
                            var n=0
                            for who in 4:
                                if lights[who]!=after[who]:n+=1
                            changed[n]+=1
                            check(other[i]==order[j] and other[j]==order[i] and Seats.exchange(other,i,j)==order,"swap is reversible")
    check(total_states==24 and counts==[6,10,7,0,1] and Seats.lights([0,1,2,3]).count(true)==4,"only one train")
    check(changed==[26,70,42,2,4],"even a swap can affect all four")
    print("MATCHES ",counts," SWAPS ",changed)

func snap(id):
    if real_taps and not ("all" in flags or id in flags):
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw
    else:await super.snap(id)

func hold_box(i,knob=false):
    var p=coach.crank_area(trip).get_center() if knob else coach.centre(trip,i)
    var key="supper@wheel" if knob else "supper@wood"+str(i)
    if real_taps:
        if not check(g.ui.hit_at(p)==key,"registered "+key):return false
        h.down(pointer,p,false,true)
    else:
        if not check(trip.down(pointer,p,key),"begin "+key):return false
    return check(coach.pointer==pointer and trip.drag==pointer,"owned touch")

func drag_to(q):
    if real_taps:h.drag(pointer,q,q-h.contact[pointer][1])
    else:trip.dragged(pointer,q)

func let_go(q,cancelled=false):
    if real_taps:h.up(pointer,q,cancelled)
    else:trip.release(pointer,q,cancelled)

func fingers():
    var q=coach.crank_area(trip).get_center()
    if not hold_box(-1,true):return false
    var turn=player.turn
    var back=q-Vector2(1.,63.)
    drag_to(back)
    advance(.224)
    let_go(back)
    if not check(absf(turn-player.turn)>.013 and trip.drag==-1,"wound it by hand"):return false
    advance(.361)
    await snap("crank")
    var start=coach.order.duplicate()
    if not hold_box(0):return false
    if real_taps:
        var p2=coach.centre(trip,3)
        h.down(pointer+1,p2,false,true)
        h.up(pointer+1,p2)
        check(coach.grasp==0 and trip.drag==pointer,"second touch ignored")
    advance(.364)
    var end=coach.centre(trip,3)
    drag_to(end)
    advance(.226)
    if not check(coach.cursor==3 and coach.grasp==0,"across the compartment"):return false
    var p=pos(player.trays[coach.order[0]].global_position)
    if not check(absf(p.x-end.x)<14.,"perspective"):return false
    await snap("edge")
    let_go(end,true)
    advance(.756)
    check(coach.order==start and coach.grasp==-1 and coach.put_back==-1 and player.trays[coach.order[0]].position.distance_to(player.seat(0))<.001,"touch cancelled")
    if not hold_box(3):return false
    drag_to(coach.centre(trip,0))
    advance(.369)
    var f=coach.age
    g.panel("pause")
    advance(.61)
    if not check(coach.age==f and trip.drag==-1,"pause cancels pointer"):return false
    g.panel("")
    advance(.643)
    if real_taps:h.up(pointer,coach.centre(trip,0))
    if not check(coach.order==start and coach.grasp==-1,"pause did not exchange"):return false
    await snap("before")
    if not hold_box(0):return false
    drag_to(Vector2(-113.,473.))
    let_go(Vector2(-113.,473.))
    advance(.614)
    if not check(coach.order==start and trip.drag==-1,"outside the box"):return false
    if not hold_box(1):return false
    var dest=coach.centre(trip,0)
    var origin=coach.centre(trip,1)
    for j in range(1,9):
        var point=origin.lerp(dest,j*.125)
        drag_to(point-Vector2(.0,41.*sin(j*PI/8.)))
        advance(.061)
        if j==4:await snap("held")
    let_go(dest)
    advance(.272)
    await snap("carrying")
    advance(.931)
    if not check(coach.order==Seats.exchange(start,0,1) and coach.lit.count(true)==2,"drop at the centre"):return false
    var store=coach.order.duplicate()
    press_figure(2)
    advance(.331)
    h.press(KEY_ESCAPE)
    if not check(coach.active and coach.grasp==-1 and coach.order==store,"hand back"):return false
    h.press(KEY_H)
    h.press(KEY_ESCAPE)
    if not check(not h.hidden and coach.active,"back restores HUD"):return false
    h.press(KEY_ESCAPE)
    advance(.524)
    await snap("still")
    if not check(not coach.active and trip.phase=="platform","return to tickets"):return false
    if not focus_case():return false
    await snap("resumed")
    return check(coach.order==store and coach.lit.count(true)==2,"resume at the counter")

func crossing():
    # Keep a day's actual tickets half-issued while trying the little train.
    h.press(KEY_1)
    advance(.474)
    snapshots=trip.picks.duplicate()
    if not check(snapshots==[1,0,0,0,0,0] and loaded(),"first ticket"):return false
    await snap("issued")
    if not focus_case():return false
    player=coach.toy
    h.invoke("sample@1")
    trip.command("clear")
    trip.command("turn")
    trip.command("exchange")
    trip.depart()
    trip.rewind(true)
    advance(.437)
    if not check(not trip.exchange.active() and trip.picks==snapshots and trip.phase=="platform" and not trip.breeze.out,"no spill"):return false
    return true

func actual():
    check(trip.picks==snapshots and b.tickets[2]==snapshots and not Pass.onboard(b),"tickets intact")
    for num in [KEY_3,KEY_3,KEY_4,KEY_5]:h.press(num)
    advance(1.246)
    var visitors=Seats.ACTORS
    if not check(Seats.invited(trip) and trip.summary.ok and trip.summary.bags==27 and loaded(),"family"):return
    await snap("family")
    ok()
    if not check(trip.phase=="boarding" and trip.wishes==Seats.REUNION and trip.row==visitors and not is_instance_valid(player.scene),"real seats"):return
    advance(6.274)
    if not check(trip.phase=="ride","left windmill"):return
    h.press(KEY_F)
    for i in 102:
        advance(.743)
        if trip.phase=="portrait":break
    if not check(trip.phase=="portrait" and trip.now==27 and trip.caption==Seats.REUNION[0][1] and loaded(),"old portrait"):return
    advance(.491)
    var page=trip.picture
    if not check(page.active and page.KEEP in b.tutorial and not page.placed and page.KEEP in g.saved.tutorial,"picture packed"):return
    await snap("portrait")
    if "short" in flags:
        h.press(KEY_ESCAPE)
        if not check(not page.active and g.mode=="field","left early"):return
        await remember_page()
        return
    if "early" in flags:
        read_key()
        advance(.71)
        if not check(page.close and not page.placed,"watch painter"):return
        await snap("drawing")
    for i in range(1,4):
        var limit=0
        while trip.farewell<i+1 and limit<25:
            advance(.274)
            limit+=1
        if not check(trip.caption==Seats.REUNION[i][1] and trip.speaker==Seats.REUNION[i][0],"line "+str(i)):return
        advance(.471)
        await snap("portrait"+str(i))
    advance(3.471)
    if not check(page.placed and page.contact<.0001 and page.holding<.0001 and page.bristles<.0007,"writer contact"):return
    if not check(page.margin>.02 and page.extension.x<89. and page.extension.y<86.,"room to turn"):return
    await snap("present")
    if not page.close:
        read_key()
        advance(1.146)
    if not await share_page(false):return
    h.press(KEY_SPACE)
    advance(1.097)
    if not check(not page.close and page.active and page.contact<.0001,"pose after bell"):return
    await snap("party")
    if "ride" in flags:
        ok()
        advance(14.371)
    else:h.press(KEY_ESCAPE)
    advance(.971)
    check(g.mode=="field" and Pass.today(b) and b.tender==wallet and loaded() and not page.active,"same ledger")
    print("REUNION ",b.breakfast," ",b.tender," brush ",page.contact," palm ",page.holding," tip ",page.bristles," free ",page.margin," angles ",page.extension)
    if "again" in flags or "remember" in flags:await remember_page()

func again():
    if not focus_case():return
    if not check(coach.solved and coach.cover==1. and coach.order==Seats.SEATED,"completed train"):return
    await snap("open")
    if real_taps:button("supper@child")
    elif use_touch:h.invoke("supper@child")
    else:h.press(KEY_5)
    check(trip.speaker==6 and trip.caption.contains("麦粒"),"fifth ticket")
    if use_pad:controller(JOY_BUTTON_RIGHT_SHOULDER)
    elif real_taps:button("supper@return")
    elif use_touch:h.invoke("supper@return")
    else:h.press(KEY_R)
    advance(.679)
    if not check(not coach.solved and Seats.solved(trip) and coach.order!=Seats.ROUND and player.trays[4].visible==false,"shuffle without forgetting"):return
    await snap("more")
    if not await solve():return
    for j in 6:
        advance(.528)
        if not coach.unveiling():break
        ok()
    advance(1.957)
    h.press(KEY_ESCAPE)
    advance(.733)
    check(not coach.active and b.tutorial.count(Seats.MEMORY)==1 and loaded(),"appears only once")

func read_key():
    if use_pad:controller(JOY_BUTTON_Y)
    elif real_taps:button("supper@showbook")
    elif use_touch:h.invoke("supper@showbook")
    else:h.press(KEY_J if coach.active else KEY_G)

func aim_face(page,k):
    var point=page.FACES[k]
    return pos(page.mount.to_global(Vector3(point.x,point.y,.0)))

func share_page(later):
    var page=trip.picture
    var label="desk" if later else "book"
    if not check(page.placed and page.close and (is_instance_valid(page.shelf)==later) and (g.moments.iris.lens.visible==(g.prefs.quality>0)),"close "+label):return false
    if later:
        var own=page.shelf.get_node_or_null("BakerSeal")
        if not check(is_instance_valid(own)==(b.emblem.size()>0),"own mark"):return false
    await snap(label)
    var start=aim_face(page,2)
    var dest=start+Vector2(.177,-.146)*g.ui.H
    if real_taps:
        h.down(pointer,start,false,true)
        var second=click_point("supper@ok")
        h.down(pointer+1,second,false,true)
        h.up(pointer+1,second)
    else:
        trip.down(pointer,start,"")
    if not check(trip.drag==pointer and page.finger==pointer and page.close,"turn by hand"):return false
    drag_to(dest)
    advance(.473)
    if not check(page.yaw.length()>.062,"moving viewpoint"):return false
    await snap(label+"turn")
    let_go(dest,true)
    advance(.581)
    if not check(page.yaw.length()<.001 and page.angles.length()<.009 and trip.drag==-1,"cancel turn"):return false
    if real_taps:h.down(pointer,start,false,true)
    else:trip.down(pointer,start,"")
    drag_to(dest)
    let_go(dest)
    advance(.703)
    if not check(page.yaw.length()>.061 and page.over==-1,"leave tilted"):return false
    for k in 5:
        var loc=aim_face(page,k)
        if not check(page.at(trip,loc)==k,"point on paper "+str(k)):return false
        if use_pad:controller(JOY_BUTTON_DPAD_RIGHT)
        elif real_taps:
            if not check(g.ui.hit_at(loc)=="" and g.get_viewport().get_visible_rect().has_point(loc),"uncovered face "+str(k)):return false
            tap(loc)
        elif use_touch:
            trip.down(pointer,loc,"")
            trip.release(pointer,loc,false)
        else:h.press(KEY_1+k)
        advance(.723)
        if not check(page.over==k and trip.speaker==page.VOICES[k] and trip.caption==page.NOTES[k],"voice "+str(k)):return false
        await snap(label+str(k))
    if real_taps:button("supper@left")
    else:controller(JOY_BUTTON_DPAD_LEFT)
    advance(.513)
    if not check(page.over==3,"another story"):return false
    await snap(label+"arrows")
    if real_taps:button("supper@centre")
    elif use_pad:controller(JOY_BUTTON_RIGHT_SHOULDER)
    else:h.press(KEY_R)
    advance(1.026)
    if not check(page.over==-1 and page.yaw.length()<.000001,"whole page"):return false
    h.press(KEY_H)
    advance(.62)
    await snap(label+"plain")
    h.press(KEY_ESCAPE)
    if not check(not h.hidden and page.close,"first back"):return false
    await snap(label+"before")
    start=aim_face(page,0)
    if real_taps:h.down(pointer,start,false,true)
    else:trip.down(pointer,start,"")
    var clock0=page.clock
    g.panel("pause")
    advance(.618)
    if not check(page.clock==clock0 and not pointer in h.contact and page.finger==-1 and trip.drag==-1,"let go on pause"):return false
    g.back()
    advance(.41)
    if real_taps:h.up(pointer,start)
    if not check(page.over==-1 and page.close,"release after pause"):return false
    if not headless and "pin" in flags:
        h.press(KEY_Q)
        for j in 5:
            await process_frame
            await RenderingServer.frame_post_draw
            if g.modal=="printing":break
        advance(.46)
        if not check(g.modal=="printing" and g.prints.pending.place=="把海往旁边挪一点","offer picture"):return false
        await snap(label+"pin")
        g.back()
        advance(.613)
    await snap(label+"after")
    if use_pad:controller(JOY_BUTTON_B)
    else:ok()
    advance(.687)
    return check(not page.close and page.active!=later and loaded() and ((g.prefs.quality>0 and later)==g.moments.iris.lens.visible),"leave "+label)

func remember_page():
    g.save_game(false)
    var saved=JSON.parse_string(JSON.stringify(g.saved))
    await enter(saved)
    if not check(trip.picture.KEEP in b.tutorial,"new day picture"):return
    if not await launch():return
    coach=trip.coach
    await snap("meets")
    if not focus_case():return
    advance(1.094)
    await snap("recalled")
    var title=trip.caption
    var number=coach.order.duplicate()
    read_key()
    advance(.732)
    if not await share_page(true):return
    check(trip.caption==title and coach.active and coach.order==number and not is_instance_valid(trip.picture.shelf),"back with five")
    await snap("toys")
    read_key()
    advance(.327)
    if not check(trip.picture.close,"second visit"):return
    h.press(KEY_ESCAPE)
    advance(.413)
    h.press(KEY_ESCAPE)
    advance(.372)
    h.press(KEY_ESCAPE)
    advance(.494)
    check(g.mode=="field" and not g.moments.iris.lens.visible and loaded(),"left station")
