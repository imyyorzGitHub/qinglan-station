extends "res://tests/ten.gd"
## Lin's pastry mould uses this morning's flour. Arriving, browsing,
## backing out and a missed pull all leave yesterday in the book.
var iron
var wallet=0
var history=[]
var filled=[]
var peak=.0
var worst=-1.

func elapse(t):
    var n=ceili(t/dt)
    for j in n:
        g.advance(t/n)
        if not iron.active:continue
        for side in [-1.,1.]:
            var grip=pin.to_global(Vector3(.251*side,.0,.0))+Vector3.UP*.013
            var hand=h.to_global(h.bone("HandL" if side>0. else "HandR")*Vector3(-.022*side,-.051,.009))
            var err=grip.distance_to(hand)
            if err>peak:
                peak=err
                worst=iron.seconds
                if "points" in flags and err>.002:
                    print(iron.phase," ",side," ",snappedf(worst,.01)," from ",h.bone("ArmL" if side>0. else "ArmR").origin," to ",h.to_local(grip)," diff mm ",(grip-hand)*1000.)
        if not iron.pressed:confirm(b.tray.is_empty(),"preview is not a new batch")
        confirm(b.tender==wallet and b.archive==history,"only the tray changes hands")

func check_free():
    confirm(not iron.active and not iron.scene.visible,"press put away")
    confirm(not k.handmade.active and not w.placed and w.pointer<0,"hands free")
    confirm(b.tray.is_empty() and b.dough()==4 and b.fruit()==6,"no stock lost")
    for i in k.ingredients.size():
        confirm(k.ingredients[i].visible,"stock visible")
        confirm(filled[i].is_equal_approx(k.ingredients[i].transform),"same starting place")
func setup_day():
    await ready_board()
    g.saving_disabled=true
    hands=g.hands
    t=w.tally
    cam=g.lens.cam
    iron=k.mould
    if b.day==1:
        confirm(not iron.available(g),"no earlier trays")
        hands.press(KEY_Q)
        confirm(not iron.active,"can't invent a first day")
    b.day=2 if "first" in flags else 5
    b.home=true
    b.departures=30 if "bare" not in flags else 0
    b.first_bake=[0,1,0,1]
    b.archive=[[1,2,2,10,3]]
    if b.day==5:b.archive=[[4,3,0,9,2],[3,1,3,10,3],[2,0,4,8,1]]+b.archive
    if "invite" in flags:b.Promise.receive(b,2)
    wallet=b.tender
    history=b.archive.duplicate(true)
    for ingredient in k.ingredients:filled.append(ingredient.transform)
    elapse(.432)
    await next_frame()
    confirm(iron.available(g) and panel_point("mould")!=Vector2.ZERO,"recipe button")
    await shot("start")

func welcome():
    if "pad" in flags:pad_press(JOY_BUTTON_DPAD_UP)
    elif "touch" in flags:hit(panel_point("mould"))
    else:hands.press(KEY_Q)
    if not iron.active:
        print("mould button ",panel_point("mould")," available ",iron.available(g)," modal ",g.modal)
        confirm(false,"mount")
        return false
    elapse(.76)
    await next_frame()
    confirm(iron.phase=="ready" and iron.finger==-1 and iron.cards.at==0 and not t.shown,"newest tray first")
    confirm(iron.plate.global_position.distance_to(k.table_pos+Vector3.UP*1.203)<.002,"plate over pan")
    return true

func cycle(steps=1):
    var expected=posmod(iron.cards.at+steps,history.size())
    if "pad" in flags:pad_press(JOY_BUTTON_DPAD_LEFT if steps<0 else JOY_BUTTON_DPAD_RIGHT)
    elif "swipe" in flags:
        var p=iron.point(g,Vector3(.1,.061,.0))
        press(p,true)
        var dest=p+Vector2.LEFT*steps*224.
        move(dest)
        elapse(.393)
        confirm(iron.finger>=0 and iron.travel==.0,"turning is not pressing")
        press(dest,false)
    elif "touch" in flags:
        hit(iron.point(g,Vector3(.507*steps,.095,.0)))
    else:hands.press(KEY_LEFT if steps<0 else KEY_RIGHT)
    confirm(iron.cards.at==expected,"choose album row")
    elapse(.163)
    await shot("flip")
    elapse(.611)
    var old=history[expected]
    confirm(iron.cards.current().before==old[3] and iron.cards.current().day==old[0],"real past prices")
    var plate=iron.cards.current().pieces.duplicate()
    while plate.size()<4:plate.append(2)
    confirm(iron.pattern==plate,"four matching dies")
    await shot("day"+str(old[0]))

func pull(how):
    var p=iron.point(g,Vector3(.02,.061,.0))
    var dest=p+Vector2.DOWN*minf(root.get_visible_rect().size.y,root.get_visible_rect().size.x*9./16.)*(.108 if how=="short" else .19)
    press(p,true)
    elapse(.091)
    for i in 13:
        move(p.lerp(dest,float(i+1)/13.))
        elapse(.053)
        if i==6:await shot("inside")
    confirm(iron.finger>=0,"captured finger")
    if how=="pause":
        g.panel("pause")
        elapse(.29)
        confirm(iron.finger<0 and b.tray.is_empty(),"release while paused")
        g.back()
    else:press(dest,false,how=="cancel")
    if how!="commit":
        elapse(.928)
        confirm(not iron.latched and not iron.pressed and b.tray.is_empty() and iron.travel==.0,"no accidental stamp")
    else:confirm(iron.latched or iron.pressed,"deliberate pull")

func run():
    await setup_day()
    for item in flags:
        if item.begins_with("fps="):dt=1./float(item.substr(4))
    if not await welcome():
        await finish()
        return
    await shot("newest")
    await shot("face",Vector3(-.283,.591,.427),Vector3(.03,1.243,.0),38.)
    await shot("side",Vector3(1.153,.37,.795),Vector3(.0,1.138,-.254),39.)
    if "invite" in flags and b.day==5:confirm(iron.cards.current().warning!="","remind before pressing")
    if "cancel" in flags:
        for how in ["short","cancel","pause"]:await pull(how)
        hands.press(KEY_ESCAPE)
        elapse(1.617)
        check_free()
        await next_frame()
        if not await welcome():
            await finish()
            return
    if "first" not in flags and "same" not in flags:
        await cycle(-1)
        if "allrows" in flags:
            await cycle(-1)
            await cycle(-1)
            await cycle(-1)
            await cycle(-1)
    if "same" in flags:confirm(iron.cards.current().x==3,"repeat three pies")
    var rec=iron.cards.current()
    if "drag" in flags:await pull("commit")
    elif "pad" in flags:pad_press(JOY_BUTTON_A)
    elif "touch" in flags:hit(panel_point("mould_go"))
    else:hands.press(KEY_E)
    if not g.prefs.reduced:
        elapse(.073 if "drag" in flags else .571)
        await shot("pull")
        elapse(.137 if "drag" in flags else .293)
        await shot("pressed")
        await shot("outside",Vector3(.573,.448,.64),Vector3(.072,1.048,-.016),43.)
        elapse(.401)
        await shot("lift")
        elapse(.539)
        await shot("release")
    elapse(1.723)
    await next_frame()
    await shot("made")
    confirm(not iron.active and iron.pressed and b.tray==rec.pieces and b.projected()==rec.today,"now at today's prices")
    confirm(b.tender==wallet and b.archive==history and b.phase==b.WAIT,"not yet baked")
    confirm(not iron.available(g) and k.slices.size()==rec.pieces.size() and b.close_tray(),"can't stamp twice")
    for i in k.slices.size():confirm(k.slices[i].scale.is_equal_approx(Vector3(.89,.69,.89)),"pastry stands up")
    hands.press(KEY_Q)
    confirm(not iron.active and b.tray==rec.pieces,"no overwrite")
    if b.day==5 and "same" not in flags and "bare" not in flags:
        hands.press(KEY_F)
        elapse(.357)
        if "invite" in flags:hands.press(KEY_R)
        else:hands.press(KEY_E)
        elapse(1.818)
        confirm(b.tray==[0,0,0] and b.projected()==15,"join two rolls")
        await shot("join")
    print("Handle gap %.3f mm at %.3f s"%[peak*1000.,worst])
    if "points" not in flags:confirm(peak<.008,"pin stays in both hands")
    q.quit_prep()
    elapse(1.34)
    confirm(g.mode=="field" and b.phase==b.PACKED and b.tender==wallet,"return to work")
    await finish()
