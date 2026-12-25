extends "res://ui/rider.gd"
func flower_label(scene):
    var art3=scene.art
    var bowl=scene.shelf if pad else scene.cursor
    for j in 6:
        var p=art3.photo(art3.piece(j))
        var side=1 if j>=3 else -1
        var radius=art3.photo(art3.piece(j)+Vector3.RIGHT*.0641).distance_to(p)
        if bowl==j and (not touch or pad):
            dot(p.x,p.y,radius+2.,UNDER,4.)
            dot(p.x,p.y,radius+1.1,SUNNY,3.2)
        if not touch and not pad:
            var x=p.x-radius*side*.796
            var y=p.y-radius*.773
            dot(x,y,15.3,UNDER)
            dot(x,y,14.4,IVORY,1.83)
            middle(str(j+1),x,y-1.,18,IVORY)
    var thread=scene.active_spool if scene.active_spool>=0 else scene.q.colour
    var needle=art3.photo(art3.spool(thread))
    var span=needle.distance_to(art3.photo(art3.spool(thread)-Vector3.RIGHT*.044))
    if needle.x<W-span:
        dot(needle.x,needle.y,span+.5,UNDER,4.2)
        dot(needle.x,needle.y,span,IVORY,2.3)
    if scene.q.active>=0 and scene.shown>.0 and scene.pointer<0 and art3.slot<0:
        var p=art3.screen(scene.q.active)
        var phase=smoothstep(.0,.35,scene.shown)
        var r=art3.photo(art3.piece(0)).distance_to(art3.photo(art3.piece(0)+Vector3.RIGHT*.052))
        for j in 3:
            draw_arc(p,r,j*TAU/3+.45,j*TAU/3+1.59,13,colour(IVORY,phase*.872),2.5,true)
func arrange_flowers():
    if hands.hidden:return
    var scene=g.blooms
    var q1=scene.q
    var font=22+large/2
    var y=H-52.
    if scene.visit<scene.entry:
        if scene.first:
            var memory="去年等船时，花还没送出去，就被我攥蔫了。"
            if b.home:memory="要是能把这些颜色都戴在身上就好了。"
            toast_label(memory,cx,H-103.,font)
        return
    if scene.phase=="leave":
        shade(.0,H-277.,W,277.,CLEAR,Color("152c29ee"))
        toast_label("还差一个结。" if q1.flowers else "把胸花收起来吗？",cx,H-147.,font)
        button("back","再看看"+shortcut("C","B"),cx-261.,y,211.,58.,2,"",font)
        button("florist@out","放弃改动"+shortcut("X","X"),cx-16.,y,233.,58.,1,"",font)
        button("florist@tie",("系上丝带" if q1.flowers else "收起来")+shortcut("E","A"),cx+246.,y,245.,62.,3,"",font)
        return
    if scene.phase=="tying":
        if scene.age>.723:button("florist@tie","系好啦"+shortcut("E","A"),W-122.,y,189.,54.,2,"",font-1)
        return
    if scene.phase=="keep":
        var gift="别在帽檐上" if scene.self_pin else "给妈妈" if b.home else "装进口袋"
        var speech="麦粒，这回够不着了吧？" if scene.self_pin else "该给船长换朵新花啦。" if b.home else "这回，等多久都不会蔫了。"
        if g.prefs.hints and scene.age<5.4:toast_label(speech,cx,57.,font)
        button("florist@memory","挂在阁楼"+shortcut("Q",""),139.,55.,218.,56.,2,"",font-1)
        icon_button("capture","camera",W-53.,55.,30.)
        button("florist@again","再摆摆"+shortcut("R","B"),cx-148.,y,219.,57.,2,"",font)
        button("florist@tie",gift+shortcut("E","A"),cx+119.,y,269.,62.,3,"check",font+1)
        return
    if scene.pointer<0:flower_label(scene)
    icon_button("back","back",54.,53.,30.)
    var sign="给小满" if scene.self_pin else "给妈妈"
    if b.home:button("florist@who",sign+shortcut("X","L3"),186.,54.,171.,54.,2,"",font)
    else:toast_label("给船长的花",198.,52.,font)
    button("florist@undo","撤销"+shortcut("Z","LB"),W-246.,52.,144.,53.,2,"",font-1)
    button("florist@redo","重做"+shortcut("Y"),W-92.,52.,139.,53.,2,"",font-1)
    var note=""
    if scene.cue_time>.0:note=scene.cue
    elif scene.pressing=="drag":note="放进绿垫子里" if scene.grabbing<0 else "拖出绿垫子，就能把花放回去。"
    elif scene.active_spool>=0:note=q1.DYES[scene.active_spool]
    elif not q1.flowers and scene.visit<6.74 and scene.first and g.prefs.hints:
        note="阿穗留了六种蜡纸花。挑一朵试试。"
    elif scene.cursor>=0:note=q1.NAMES[scene.cursor]
    elif pad:note=q1.NAMES[scene.shelf]
    elif q1.flowers and scene.shown>.0:note=q1.NAMES[q1.flowers[q1.active][0]]+"    "+str(q1.flowers.size())+" / 5"
    if note:toast_label(note,cx,53.,font)
    if q1.flowers:
        button("florist@spin","转一转"+shortcut("R","RB"),113.,y,177.,55.,2,"",font-1)
        button("florist@remove","拿掉"+shortcut("Del"),292.,y,157.,55.,2,"",font-1)
    if not q1.flowers.is_empty() or scene.old:
        button("florist@tie",("系丝带" if q1.flowers else "收起来")+shortcut("空格","Y"),W-137.,y,223.,63.,3,"",font+2)
    var pos=W-371. if q1.flowers or scene.old else W-158.
    button("florist@colour",q1.DYES[q1.colour]+shortcut("C","X"),pos,y,199.,55.,2,"",font-1)
    if g.prefs.hints:
        var hint="点选纸花，或拖到绿垫子上"
        if not touch:hint="拖动纸花，或按 1–6 选花"
        if q1.flowers and not touch:hint="拖动或用方向键摆放   Tab 换一枝"
        if q1.flowers and touch:hint="拖动花朵，试试不同的摆法"
        if pad:hint="十字键选花    A 放下    摇杆移动"
        middle(hint,cx-38.,y-1.,font,IVORY,BOLD,4,UNDER,W-895.)
