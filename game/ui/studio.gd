extends "res://ui/shore.gd"
## The watercolour box is its own palette. Paint in the centre, dip
## into an enamel pan at the right, lift colour with a damp cloth.
func sitting():
    var s=g.study
    if hands.hidden or s.phase=="":return
    match s.phase:
        "pose","catch":sitting_pose(s)
        "pencil","finish":
            if s.phase=="pencil" and s.t<1.07:return
            tagged("aqua@accept","跳过"+shortcut("E","A"),W-102.,59.,21+large)
        "paint":pigment(s)
        "offer":
            edge_buttons()
            var question="换掉店前那张画？" if s.frame.visible else "把画挂到小店门前？"
            toast_label(question,cx,53.,25+large,true)
            button("back","再画两笔"+shortcut("Esc","B"),cx-141.,H-57.,236.,57.,2,"",23+large)
            button("aqua@accept","挂上去"+shortcut("E","A"),cx+141.,H-57.,236.,57.,3,"",23+large)
        "shop":
            if s.t<.671:return
            toast_label("第 %d 天　·　小满和顾先生"%b.day,cx,54.,23+large,true)
            tagged("aqua@accept","回去"+shortcut("E","A"),cx,H-61.,22+large)
            icon_button("capture","camera",W-69.,H-67.,28.,false,"拍照"+shortcut("P","↓"))
    if s.note>.0 and s.phase in ["paint","pose"] and not s.loading:
        toast_label(s.toast,cx,55.,22+large)
    if s.loading:toast_label("让纸晾一会儿……",cx,56.,23+large)

func sitting_pose(s):
    if s.loading:return
    var bounds=s.sight()
    var left=bounds.position.x
    var top=bounds.position.y
    var right=bounds.end.x
    var bottom=bounds.end.y
    var mist=Color("132d2b7b")
    box(.0,.0,W,top,mist)
    box(.0,bottom,W,H-bottom,mist)
    box(.0,top,left,bounds.size.y,mist)
    box(right,top,W-right,bounds.size.y,mist)
    for side in [-1.,1.]:
        var u=left if side==1. else right
        for high in [-1.,1.]:
            var corner=Vector2(u,top if high==1. else bottom)
            line(corner-Vector2(side*1.45,.0),corner+Vector2(side*32.,.0),IVORY,3.)
            line(corner,corner+Vector2(.0,high*32.),IVORY,3.)
    edge_buttons()
    if s.note<=.0:
        var text="拖动画面挪一挪，点「就这样」留住这一刻"
        if not touch:text="WASD  挪一挪　·　滚轮拉近或推远"
        if pad:text="左摇杆挪一挪　·　上下键调远近"
        middle(text,cx,minf(51.,top*.526),22+large,IVORY,BOLD,3,UNDER)
    var across=minf(211.,(W-78.)/5.)
    var y=H-clampf(top*.506,42.,61.)
    for i in 5:
        var key=["rag","tint","leap","size","accept"][i]
        var hint=["麦粒来了" if s.requesting else "叫麦粒","换姿势","跳一下","换边","就这样"][i]
        var cmd=shortcut(["C","F","空格","R","E"][i],["LB","Y","X","RB","A"][i])
        if i==0 and s.requesting and not s.arrived:hint="在路上"
        button("aqua@"+key,hint+cmd,cx+across*(i-2),y,across-14.,56.,3 if i==4 else 2,"",21+large)
    var side_x=maxf(W-62.,(W+right)*.5)
    icon_button("aqua@in","plus",minf(W-48.,side_x),cy-42.,27.)
    icon_button("aqua@out","minus",minf(W-48.,side_x),cy+42.,27.)
    if s.finger>=0:
        var base=s.finger_at
        dot(base.x,base.y,58.,Color("f9edc641"))
        dot(base.x,base.y,57.,Color("fff6df9c"),2.1)
        dot(base.x+s.move.x*41.,base.y+s.move.y*41.,19.,PARCH)

func pigment(s):
    var ink=s.ink
    var painting=ink.touched
    if not painting:
        edge_buttons()
        var recall=shortcut("Q","→")
        var printing=shortcut("P","↓")
        icon_button("aqua@frame","home",W-148.,49.,26.,false,"阁楼"+recall)
        icon_button("aqua@save","camera",W-60.,49.,26.,false,"存画"+printing)
        # A light rim identifies the actual half pan on the box.
        if ink.paint in range(1,13):
            var centre=s.screen(s.a.palette(ink.paint-1),.0053)
            var radius=absf(s.screen(s.a.palette(ink.paint-1)+Vector2(.041,.0),.0053).x-centre.x)
            dot(centre.x,centre.y,radius+2.,PINE,5.)
            dot(centre.x,centre.y,radius+2.,IVORY,2.61)
            dot(centre.x+radius*.8,centre.y-radius*.73,4.,SUNNY)
        if s.note<=.0 and not s.loading:
            var lab=ink.NAMES[ink.paint]+shortcut("F","RB")
            var zone=Rect2(105.,25.,171.,52.)
            box(zone.position.x,zone.position.y,zone.size.x,zone.size.y,UNDER,26,LINE,1.2)
            var col=Color(ink.TINTS[ink.paint]) if ink.paint<ink.RAG else Color("be9064")
            dot(zone.position.x+29.,51.,14.,col)
            dot(zone.position.x+29.,51.,14.,IVORY,1.71)
            middle(lab,zone.get_center().x+15.,51.,21+large,IVORY,BOLD,.0,UNDER,110.)
            register("aqua@tint",zone)
            var label="点右边的颜料，在画纸上拖动"
            if pad:label="左摇杆移笔　按住 X 画　LB / RB 蘸色"
            elif not touch:label="拖动画笔　·　点颜料蘸色　·　0 清水"
            if W>936.:middle(label,cx+26.,52.,20+large,IVORY,BOLD,3,UNDER,W-593.)
        var y=H-51.
        var w=minf(194.,(W-47.)/6.)
        for i in 6:
            var title=[["中笔","细笔","大笔"][ink.stain_size],"换回笔" if ink.paint==ink.RAG else "吸水布","清水","撤一笔","帮我画完","挂到店前"][i]
            var key=["size","rag","clean","undo","fill","accept"][i]
            var tag=shortcut(["R","C","0","Z","T","E"][i],["↑","L3","","←","Y","A"][i])
            var skin=3 if i==5 else 1 if i==4 and ink.filled<.5 else 2
            button("aqua@"+key,title+tag,cx+(i-2.5)*w,y,w-13.,54.,skin,"",21+large)
    if s.show_cursor>.0 or painting:
        var marker=s.screen(s.last)
        var dx=float(ink.RADII[ink.stain_size])/ink.MASK.x
        var here=s.screen(s.last+Vector2(dx,.0))
        var size1=maxf(7.,marker.distance_to(here)*.791)
        dot(marker.x,marker.y,size1,Color("4c4e4388"),2.91)
        dot(marker.x,marker.y,size1,Color("fffdebca"),1.513)
