extends "res://tests/curios.gd"
var craft
var q
var art
func point_at(x,y):
    return art.screen(art.stroke(Vector2(x,y)))
func controller(key):
    h.gamepad(key,true)
    h.gamepad(key,false)
func tool(i):
    return art.screen(art.block(i)+Vector3.UP*.10233) if i<12 else art.screen(Vector3(.501,.047,.2))
func paint(i):
    return art.screen(art.pad(i))
func attach():
    craft=g.seal
    q=craft.q
    art=craft.art
    h.pad="pad" in flags
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="wax"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    await enter({})
    if "day" in flags:
        a.leave()
        b.dawn()
        g.sync()
        step(1.23)
        a.inside()
        step(1.27)
    attach()
    await snap("room")
    if g.touch:tap(pos(a.place.to_global(a.stroll.LOOK.signet)))
    elif h.pad:controller(JOY_BUTTON_LEFT_STICK)
    else:h.press(KEY_I)
    step(2.427)
    check(craft.active and g.mode=="signet","open case")
    if not craft.active:
        quit(1)
        return
    await snap("desk")
    step(5.11)
    await snap("paper")
    for i in 13:check(craft.hit(tool(i))==["type",i],"block "+str(i))
    for i in 6:check(craft.hit(paint(i))==["ink",i],"dye "+str(i))
    if "busy" in flags:await burst()
    if "trace" in flags:print("PRESS ",pos(art.desk.global_position)," ",craft.hit(point_at(239,262))," ",h.keys)
    if g.touch:
        var t=tool(0)
        h.down(pointer,t,false,true)
        h.drag(pointer,point_at(222,265),point_at(222,265)-t)
        step(.348)
        await snap("drag")
        h.up(pointer,point_at(222,265))
    elif h.pad:
        controller(JOY_BUTTON_RIGHT_SHOULDER)
        check(q.block==1,"swap die")
        controller(JOY_BUTTON_LEFT_SHOULDER)
        controller(JOY_BUTTON_A)
    else:
        h.press(KEY_1)
        h.press(KEY_E)
    check(craft.action=="stamp" and not q.marks,"lift")
    var rate=.247 if g.prefs.reduced else 1.
    step(.176*rate)
    await snap("reach")
    step(.119*rate)
    await snap("pick")
    step(.253*rate)
    await snap("lift")
    step(.213*rate)
    await snap("dipped")
    step(.171*rate)
    await snap("transfer")
    step(.277*rate)
    await snap("push")
    step(.327*rate)
    await snap("take")
    step(.753*rate)
    check(q.marks.size()==1,"one cat")
    await snap("first")
    if h.pad:
        controller(JOY_BUTTON_LEFT_STICK)
        check(q.marks.is_empty(),"undo")
        controller(JOY_BUTTON_RIGHT_STICK)
    else:
        h.press(KEY_Z)
        check(q.marks.is_empty(),"undo")
        h.press(KEY_Y)
    check(q.marks.size()==1,"redo")
    tap(paint(1))
    tap(tool(3))
    h.press(KEY_MINUS)
    h.press(KEY_MINUS)
    h.press(KEY_R)
    tap(point_at(373,149))
    step(2.128)
    check(q.marks.size()==2 and q.marks[1][0]==3 and q.marks[1][1]==1,"apricot blossom")
    tap(tool(11))
    h.press(KEY_MINUS)
    tap(point_at(155,102))
    step(2.166)
    tap(paint(2))
    tap(tool(12))
    var p=point_at(135,399)
    h.down(pointer,p,false,true)
    for j in 31:
        var at=point_at(135.+j*8.,406.-14.*sin(j*.468))
        h.drag(pointer,at,at-p)
        p=at
        step(.02)
        if j==13:await snap("writing")
    h.up(pointer,p)
    step(.198)
    await snap("dry")
    step(.86)
    await snap("resting")
    check(q.marks.size()==4 and q.marks[-1].size()>40,"brush stroke")
    await snap("done")
    h.invoke("chop@wipe")
    check(q.marks.is_empty(),"clear")
    h.press(KEY_Z)
    check(q.marks.size()==4 and not b.emblem,"unchanged at home")
    h.press(KEY_ESCAPE)
    check(craft.state=="close","ask to keep")
    await snap("ask")
    h.press(KEY_ESCAPE)
    if h.pad:controller(JOY_BUTTON_Y)
    elif g.touch:h.invoke("chop@signoff")
    else:h.press(KEY_F)
    step(.723)
    check(craft.state=="proof" and art.outside and art.curtain.visible and not b.emblem,"proof")
    await snap("proof")
    h.press(KEY_R)
    step(.823)
    await snap("house")
    h.press(KEY_R)
    step(.889)
    await snap("side")
    h.press(KEY_ESCAPE)
    step(.769)
    check(craft.state=="desk" and not art.outside and a.place.visible,"second thoughts")
    await snap("redo")
    h.press(KEY_F)
    step(.523)
    h.press(KEY_E)
    step(.893)
    check(g.mode=="loft" and art.curtain.visible and b.emblem==q.marks and b.emblem.size()==4,"adopt")
    await snap("thank")
    if "resume" in flags:
        var d=JSON.parse_string(JSON.stringify(b.save_data()))
        await enter(d)
        attach()
        check(a.active and art.curtain.visible and q.marks.size()==4,"loaded in room")
    g.back()
    step(1.51)
    check(g.mode=="field" and art.curtain.is_visible_in_tree(),"walk")
    await snap("walk")
    if "newday" in flags:await shop()
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    print("SIGNET ",count," passed ",errors," failed")
    quit(1 if errors else 0)
func shop():
    a.inside()
    step(.82)
    a.leave()
    if b.day==1:b.dawn()
    g.sync()
    step(1.1)
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(i*2)
        b.gather(i*2+1)
    for j in [0,1,0,1]:b.add(j)
    b.pack()
    b.bake(3)
    g.sync()
    g.hero.warp(g.town.landmarks.counter,.04)
    step(.763)
    g.quest.shop()
    h.press(KEY_ESCAPE)
    var start=b.tender
    for i in b.tray.size():
        for j in 166:
            if not g.galley.sash.active and g.crowd.can_serve() and g.quest.sold_time<=.0:break
            step(.083)
        if not check(g.crowd.can_serve() and g.mode=="counter","shop ready"):return
        step(.503)
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                g.quest.serve(k)
                break
        step(.607)
        if not check(g.crowd.transfer.size()>0,"folded and handed off"):return
        var sale=g.crowd.transfer[-1]
        for fold in sale.leaves:
            var seal=fold.get_node_or_null("WaxSeal")
            check(seal and seal.is_visible_in_tree() and seal.material_override==art.wrapping,"same impression")
        if i==0:
            await snap("client")
            if not headless:
                var l=g.lens
                var paper=sale.paper
                var present=paper.global_position+Vector3.UP*.027
                var nearest=0
                var dist=100.
                for j in sale.leaves.size():
                    var here=sale.leaves[j].global_position.distance_to(l.cam.position)
                    if here<dist:
                        nearest=j
                        dist=here
                var front=sale.leaves[nearest].get_node("WaxSeal")
                var position=front.global_position
                var normal=front.global_basis.z.normalized()
                var view=position+normal*.321+Vector3.UP*.119
                var last=l.cam.global_transform
                var prev=l.cam.fov
                var clip=l.cam.near
                l.cam.near=.014
                l.cam.look_at_from_position(view,present,Vector3.UP)
                l.cam.fov=28.6
                g.ui.visible=false
                await snap("wax")
                g.ui.visible=true
                l.cam.global_transform=last
                l.cam.fov=prev
                l.cam.near=clip
        step(.721)
    step(2.07)
    check(b.tender-start==b.projected() and b.phase==b.CLOSED,"sales without a surcharge")

func burst():
    tap(tool(12))
    h.down(pointer,point_at(240,211),false,true)
    h.drag(pointer,point_at(306,220),Vector2(66.,9.))
    step(.11)
    check(craft.action=="write","brush down")
    g.panel("pause")
    step(.39)
    g.back()
    step(.421)
    check(craft.action=="" and craft.pointer==-1 and q.marks.is_empty(),"pause cancels loose ink")
    if g.modal!="":g.panel("")
    var pt=point_at(214,209)
    h.down(pointer,pt,false,true)
    h.drag(pointer,point_at(270,217),Vector2(56,8))
    h.drag(pointer,point_at(564,202),Vector2(294,-15))
    h.up(pointer,point_at(564,202))
    step(.162)
    check(q.marks.size()==1 and craft.pointer==-1 and craft.action=="","stays on sheet")
    h.press(KEY_Z)
    tap(tool(1))
    tap(paint(3))
    tap(point_at(269,247))
    step(.063)
    tap(tool(11))
    tap(paint(2))
    tap(point_at(132,143))
    tap(paint(4))
    tap(point_at(397,164))
    check(craft.pending.size()==2 and not q.marks,"three locations accepted")
    h.press(KEY_Z)
    check(craft.pending.size()==1,"undo in flight")
    tap(point_at(393,164))
    h.press(KEY_F)
    step(4.633)
    check(q.marks.size()==3 and craft.state=="proof","print before proof")
    if q.marks.size()==3:
        for i in 3:
            check(q.marks[i][0]==[1,11,11][i] and q.marks[i][1]==[3,2,4][i],"each impression keeps its colour")
    h.press(KEY_H)
    h.press(KEY_ESCAPE)
    step(.597)
    check(not h.hidden and craft.active and g.mode=="signet" and craft.state=="desk","clear view and redraw")
    h.press(KEY_ESCAPE)
    check(craft.state=="close","last chance")
    h.press(KEY_X)
    step(.721)
    check(g.mode=="loft" and not b.emblem and not art.curtain.visible,"discard")
    h.press(KEY_I)
    step(1.31)
    check(g.mode=="signet","open again")
    step(.73)
