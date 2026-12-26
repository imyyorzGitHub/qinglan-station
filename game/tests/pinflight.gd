extends "res://tests/emboss.gd"
## A stamp for one piece, chosen by hand. Dismissing the press,
## scrubbing a partial stroke or changing pages must not spend it.
var bird

func latch():
    return iron.point(g,bird.HOME)

func choice(slot):
    return iron.point(g,Vector3(iron.panels[slot].position.x,.068,.0))

func next():
    if "pad" in flags:pad_press(JOY_BUTTON_X)
    elif "touch" in flags or "mouse" in flags:hit(latch())
    else:hands.press(KEY_F)

func guide(slot,how="keep"):
    var key=latch()
    var goal=choice(slot)
    press(key,true)
    elapse(.061)
    for j in range(1,9):
        move(key.lerp(goal,j*.125))
        elapse(.061)
    confirm(bird.aiming==slot and iron.motion=="bird","held above pastry")
    await shot("guide")
    var dest=choice(slot)
    if how=="miss":dest+=Vector2.UP*364.
    elif how=="back":dest=key
    if how=="pause":
        g.panel("pause")
        g.back()
    else:press(dest,false,how=="cancel")
    elapse(.072)
    confirm(iron.finger==-1 and iron.travel==.0,"one input only")

func run():
    await setup_day()
    for arg in flags:
        if arg.begins_with("fps="):dt=1./float(arg.substr(4))
    if not await welcome():
        await finish()
        return
    bird=iron.swallow
    confirm(g.ui.hit_at(latch())=="" and iron.hit(g,latch())=="mould_pin","the clasp can be reached")
    elapse(1.569)
    await next_frame()
    await shot("home")
    await shot("pin",Vector3(-.091,.042,.288),Vector3(.0,1.203,.164),33.)
    next()
    confirm(bird.index==0 and iron.travel==.0,"notice the pin")
    for j in 10:
        elapse(.175)
        await shot("fly"+str(j))
        if j==1:await shot("flight",Vector3(.257,.178,.645),bird.bird.global_position-k.table_pos+Vector3(.045,.023,.0),36.)
    confirm(bird.bird.position.is_equal_approx(bird.HOME) and bird.medal.visible and bird.index==0,"back home")
    await shot("named")
    await shot("seal",Vector3(.032,.081,.103),bird.medal.global_position-k.table_pos,42.)
    if "report" in flags:print("After landing • ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," primitives, ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," calls")
    for i in range(1,iron.cards.current().pieces.size()):
        next()
        confirm(bird.index==i,"choose next item")
        elapse(.099)
    next()
    elapse(.913)
    confirm(bird.index<0 and not bird.medal.visible,"wrap removes the stamp")
    if "picnic" in flags:
        await cycle(1)
        await cycle(1)
    if "swap" in flags:
        await cycle(-1)
        await guide(3)
        confirm(bird.index==3,"fourth slot")
        await cycle(1)
        confirm(bird.index==-1 and not bird.medal.visible,"no fourth slot on three pies")
        await cycle(-1)
    if "guide" in flags:
        for how in ["pause","cancel","back","miss"]:
            await guide(1,how)
            confirm(bird.index==-1,"no mark after "+how)
            elapse(.539)
        await guide(0)
        await guide(2)
        await guide(2)
        confirm(bird.index<0,"same again to take off")
        await guide(2)
    else:
        for i in 3:next()
    elapse(.349)
    confirm(bird.index==2 and not bird.MARK in b.tutorial,"preview is temporary")
    if "back" in flags:
        hands.press(KEY_ESCAPE)
        elapse(1.512)
        check_free()
        confirm(not bird.MARK in b.tutorial and not bird.medal.visible and h.delight==.0,"withdraw and put down")
        await next_frame()
        if not await welcome():
            await finish()
            return
        confirm(bird.index<0,"empty on return")
        for i in 3:next()
    await shot("gold")
    if "picnic" in flags:
        elapse(1.731)
        await shot("picnic")
    if "drag" in flags:
        await pull("short")
        confirm(bird.index==2 and b.trimmings==[0,0,0,0],"almost")
        await pull("commit")
    elif "pad" in flags:pad_press(JOY_BUTTON_A)
    else:hands.press(KEY_E)
    elapse(.87)
    await shot("pressed")
    elapse(2.076)
    await next_frame()
    await shot("marked")
    confirm(b.trimmings==[0,0,11,0] and b.flower_at(2)==3,"one real centre decoration")
    confirm(bird.MARK in b.tutorial and b.tray==iron.cards.current().pieces,"family story")
    confirm(k.slices[2].has_node("Trimming") and not k.slices[1].has_node("Trimming"),"flower on the third")
    await shot("bun",Vector3(.036,.317,.297),k.slices[2].global_position-k.table_pos,35.)
    confirm(b.tender==wallet and b.archive==history and peak<.008,"no effect on till or hands")
    q.quit_prep()
    elapse(1.72)
    confirm(b.phase==b.PACKED and b.flower_at(2)==3 and h.delight==.0,"carries stamp")
    await finish()
