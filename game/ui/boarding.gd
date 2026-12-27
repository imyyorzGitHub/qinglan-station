extends "res://ui/atlas.gd"
## Keep the same composition as the file. A second action is always
## required to leave the station for a trip read from another device.
func ticket_key(title,code,joy):
    if touch:return title
    if pad:return title if not joy else joy+"    "+title
    return code+"    "+title
func ticket_desk():
    var f=g.passage
    if not f.active or not is_instance_valid(f.printer):return
    var waiting=f.pending.is_empty()
    var left=g.mode=="title"
    var actual=f.printable()
    shade(.0,.0,W,H,Color("102a27d7"),Color("112727e0"))
    var width_card=minf(W-320.,minf(496.,H-314.)*1920./912.)
    var height_card=width_card*912./1920.
    var angle=0. if g.prefs.reduced else .016*pow(1.-f.ink,2)
    var dy=.0 if g.prefs.reduced else 19.*pow(1.-f.ink,2)
    var origin=Vector2(cx,cy-58.+dy)
    var top=cy-58.-height_card*.5
    var head="小满的回程票" if waiting else "取回上一份进度" if f.recall else "收到了这张票"
    icon_button("back","back",55.,54.,28.)
    middle(head,cx,top-52.,42,PARCH,PEN)
    for s in [-1.,1.]:
        ear(cx+s*(measure(head,42,PEN)*.5+23.),top-42.,.87,HONEY,s)
    draw_set_transform(origin,angle,Vector2.ONE)
    f.leaf.draw(self,f,width_card,height_card)
    canvas_reset()
    if waiting and f.photo.possible(f):
        register("passage@over",Rect2(origin-Vector2(width_card,height_card)*.5,Vector2(width_card,height_card)))
    if waiting:
        for s in [-1.,1.]:
            var id="passage@left" if s<.0 else "passage@right"
            var a=origin+Vector2(s*(width_card*.5+73.),.0)
            var hot=hover(id)
            dot(a.x,a.y,34.,SUNNY if hot else UNDER)
            dot(a.x,a.y,33.,IVORY,2.)
            arrow(a.x,a.y,14.,DARK if hot else IVORY,PI if s<.0 else .0)
            register(id,Rect2(a-Vector2(42.,48.),Vector2(84.,96.)))
        var msg="点箭头换风景" if touch else "LB / RB    换风景" if pad else "A / D    换风景"
        middle(msg,cx,top+height_card+24.,18+large/2,TIDE)
    if f.stamp>=.0 and f.stamp<.78 and not g.prefs.reduced:
        var at=origin+Vector2(177.,279.)*(width_card/1920.)
        var prop=clampf(f.stamp/.78,.0,1.)
        for i in 7:
            var a=Vector2.from_angle(TAU*(i+.128)/7.)
            var t=at+a*(62.+64.*prop)
            star(t.x,t.y,10.27*(1.-prop*prop),SUNNY,1.342*prop)
    var info=f.text
    if not waiting:
        if f.invitation>=0:
            if not info:
                info="试乘不改自己的旅程。选「留作进度」会先备份当前旅程，再从票上的地方开始。" if f.before else "试乘不会自动保存。选「留作进度」，这趟旅程会保存在本机。"
            middle(info,cx,top+height_card+48.,22+large,SUNNY if f.error else IVORY,BOLD,0,UNDER,W-145.)
            button("passage@cancel","先不坐",cx-330.,cy+314.,267.,63.,1,"back",23+large)
            button("passage@visit",ticket_key("试乘这站","E","A"),cx,cy+314.,341.,63.,3,"play",23+large)
            button("passage@adopt",ticket_key("留作进度","O","X"),cx+348.,cy+314.,306.,63.,1,"book",23+large)
            return
        if f.can_borrow():
            if not info:
                info="临时试乘不改本机进度。选「继续并保存」会把原有旅程备份，再换成这张票。" if f.before else "临时试乘不会自动保存。选「继续并保存」，就能在这台设备上接着玩。"
            middle(info,cx,top+height_card+48.,22+large,SUNNY if f.error else IVORY,BOLD,0,UNDER,W-145.)
            button("passage@cancel","先不换",cx-342.,cy+314.,247.,63.,1,"back",23+large)
            button("passage@borrow",ticket_key("临时试乘","V","X"),cx-29.,cy+314.,323.,63.,3,"play",23+large)
            button("passage@adopt",ticket_key("继续并保存","E","A"),cx+328.,cy+314.,339.,63.,1,"book",23+large)
            return
        if not info:
            if f.before:
                var other=f.before
                info="将保留当前的第 %d 天（%d 枚贝币），可在标题的「回程票」里换回来。"%[other.day,other.tender]
            else:info="确认后从这趟旅程继续，今后会在本机自动保存。"
        middle(info,cx,top+height_card+48.,22+large,SUNNY if f.error else IVORY,BOLD,0,UNDER,W-138.)
        button("passage@cancel","先不换",cx-188.,cy+314.,305.,63.,1,"back",23+large)
        button("passage@adopt",ticket_key("从这张票继续","E","A"),cx+172.,cy+314.,351.,63.,3,"check",23+large)
        return
    if not info:
        if f.leaf.letter:info="导出的是票面和旅程。读票时，小满会从账本里找出这几句话。"
        elif actual and f.photo.showing:info="票面会印上这张留影。读票时只取回旅程，照片留在 PNG 原图里。"
        elif actual:info="把进度和手刻的店章带走。相框照片与设置留在本机。"
        else:info="有回程票吗？选一张 PNG 原图，或拖到这里，就能接着玩。"
    middle(info,cx,top+height_card+58.,22+large,SUNNY if f.text or f.error else IVORY,BOLD,0,UNDER,W-80.)
    var options=[]
    if actual and f.photo.possible(f):
        var action="看票面" if f.leaf.letter else "看票背"
        options.append(["over",ticket_key(action,"R","R3"),"turn",1])
        options.append(["shot",ticket_key(f.photo.title(),"C","X"),"camera",1])
    if actual:options.append(["issue",ticket_key("导出回程票","P","Y"),"mail",3])
    if left:
        options.append(["load",ticket_key("读入回程票","O","X"),"book",1 if actual else 3])
        if not f.previous.is_empty():options.append(["recall",ticket_key("上一份进度","R",""),"turn",1])
    var x=cx-(options.size()-1)*170.
    for item in options:
        button("passage@"+item[0],item[1],x,cy+309.,318.,65.,item[3],item[2],23+large)
        x+=340.
    if actual:
        middle("在另一台设备的标题画面选择「回程票」，读入原图。",cx,cy+372.,18+large/2,TIDE,REG)
