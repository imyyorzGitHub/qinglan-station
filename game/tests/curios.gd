extends "res://tests/epilogue.gd"
## Dusk, morning, touch and controller routes. A saved outfit and case remain
## independent of which souvenirs have been taken down or are being held.
var prefix="toys"
func snap(id):
    if headless or not ("all" in flags or id in flags): return
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+id+".png")
func earn(j):
    check(b.dawn(),"new day")
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(2*i)
        b.gather(2*i+1)
    var menus=[[0,1,0,1],[1,1,1,1],[0,0,0],[0,1,1,0],[0,0,0]]
    var tray=menus[j]
    if "less" in flags and j%2==0: tray=[1,1,1,1]
    for bun in tray: b.add(bun)
    b.pack()
    b.bake(3)
    b.set_out()
    for _i in b.tray.size():
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                b.sell(k)
                break
    check(b.mark_outing(),"outing")
    if j==2: b.circlet=true
    if j==3: b.clothes=2
func walk():
    if "touch" in flags: h.invoke("attic@shelf")
    elif "pad" in flags:
        h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
        h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,false)
        h.pad=true
    else: h.press(KEY_V)
    for _j in 100:
        step(.082)
        if g.mode=="shelf": break
    step(.636)
    return check(g.mode=="shelf" and a.active and a.gifts.active,"examining shelf")
func again():
    g.save_game(false)
    var data=JSON.parse_string(JSON.stringify(g.saved))
    var m=g.book.keepsakes
    var x=g.book.golden
    await enter(data)
    check(g.mode=="loft" and b.keepsakes==m and b.golden==x,"reload")
    check(a.rail.desk.visible and not a.gifts.active,"restore scales")
    for j in 4:
        check(a.gifts.keeps[j].visible==a.gifts.exists(j) and a.gifts.ribbons[j].visible==a.gifts.gold(j),"solidity")
func run():
    flags=OS.get_cmdline_user_args()
    for s in flags:
        if s.begins_with("prefix="): prefix=s.split("=")[1]
    headless=DisplayServer.get_name()=="headless"
    await enter({})
    if not check(a.active,"enter room"): quit(1);return
    step(4.796)
    await snap("room")
    if not walk(): quit(1);return
    check(a.gifts.keeps.all(func(n): return not n.visible),"unfilled")
    h.press(KEY_3)
    step(.34)
    check(not a.gifts.held and a.gifts.choice==2,"can't pick missing")
    await snap("empty")
    g.back()
    check(g.mode=="loft" and not a.gifts.active,"back to room")
    a.leave()
    for j in range(1,5):
        earn(j)
        g.sync()
        a.inside()
        step(1.297)
        if j==1 or j==4: await snap("in"+str(j))
        check(a.gifts.keeps.filter(func(n): return n.visible).size()==j,"count "+str(j))
        if j==1 or j==4:
            if not walk(): quit(1);return
            check(a.gifts.choice==j-1,"latest memory")
            await snap("full"+str(j))
            if j==1: await again()
        if j!=4: a.leave()
    var box=a.gifts
    for j in 4:
        if not headless:
            await process_frame
            await RenderingServer.frame_post_draw
        if "touch" in flags:
            var p=pos(box.keeps[j].global_position)
            tap(p)
        elif "pad" in flags:
            h.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
            h.gamepad(JOY_BUTTON_DPAD_RIGHT,false)
            h.gamepad(JOY_BUTTON_A,true)
            h.gamepad(JOY_BUTTON_A,false)
        else: h.press(KEY_1+j)
        step(.576)
        check(box.choice==j and box.held and box.lift==1.,"hold "+str(j))
        await snap("hold"+str(j))
        if "touch" in flags: h.invoke("fiddle")
        else: h.press(KEY_ENTER)
        step(.681)
        check(box.fx>.0 and box.repeats==1,"effects "+str(j))
        await snap("play"+str(j))
        if not headless:
            await process_frame
            await RenderingServer.frame_post_draw
        var v=pos(box.keeps[j].global_position)
        h.down(11,v,false,true)
        h.drag(11,v+Vector2(173.,27.),Vector2(173.,27.))
        h.up(11,v+Vector2(173.,27.))
        step(.217)
        check(box.yaw>1.,"let me see "+str(j))
        await snap("turn"+str(j))
        if j<3:
            g.back()
            step(.47)
            check(not box.held and box.lift==.0 and g.mode=="shelf","put back")
            check(box.keeps[j].position.distance_to(box.pedestal(j))<.001,"still fits")
    await again()
    step(1.57)
    await snap("again")
    h.press(KEY_R)
    step(3.52)
    check(g.mode=="station" and r.desk.visible,"train still works")
    await snap("scales")
    g.back()
    step(.73)
    a.go("mother")
    step(3.048)
    await snap("tell")
    check(a.name=="妈妈" and a.still>.0,"mum")
    a.leave()
    step(1.11)
    check(g.mode=="field" and not a.place.visible,"away")
    print("Curios: ",count," checks, ",errors," failures")
    g.sound.stop_all()
    g.queue_free()
    # Let the audio driver consume the queued stop requests even under
    # an uncapped headless SceneTree, before destroying the driver.
    await process_frame
    await create_timer(.24).timeout
    quit(1 if errors else 0)
