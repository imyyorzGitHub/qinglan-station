extends "res://ui/home.gd"
## Paint a route over the actual visible hills and bridges. Each pin is a
## station that the van can visit, in the player's choice of order.
func postroad():
    var v=g.courier
    if hands.hidden: return
    var f=22+large
    var tap="" if touch else ("  A" if pad else "  E")
    var bump="" if touch else ("  X" if pad else "  空格")
    var reset="" if touch else ("  Y" if pad else "  R")
    match v.stage:
        "locked":
            edge_buttons()
            shade(.0,H-247.,W,247.,Color("16363200"),Color("153331ee"))
            middle("外婆的发条鸭",cx,66.,46,PARCH,PEN,6,UNDER)
            middle("背上刻着一行字。要叫醒蛋黄，先让阁楼那辆小火车开一趟。",cx,H-147.,26+large,IVORY,BOLD,5,UNDER)
            button("windturn","去阁楼看看"+tap,cx+138.,H-65.,279.,64.,3,"wind",f)
            button("back","等会儿再来",cx-143.,H-65.,231.,60.,2,"",f)
        "plan":
            post_route(v,tap,reset)
        "key":
            edge_buttons()
            shade(.0,.0,W,137.,Color("123732b1"),Color("112b2100"))
            middle("给蛋黄上发条",cx,57.,42,IVORY,PEN,6,UNDER)
            var p=v.centre()
            var plan=v.map
            var share=v.spring/float(plan.turns())
            var radius=minf(168.,H*.172)
            var u=TAU*.75
            draw_arc(p,radius,u,u+TAU,78,UNDER,9.81,true)
            draw_arc(p,radius,u,u+TAU*maxf(.001,share),78,Color("ffcb4e"),6.5,true)
            for k in plan.turns():
                var j=p+Vector2.from_angle(u+TAU*k/plan.turns())*radius
                dot(j.x,j.y,7.78,UNDER)
                dot(j.x,j.y,5.51,SUNNY if k<=v.spring else PARCH)
            var a=Vector2.from_angle(u+TAU*share)*radius+p
            star(a.x,a.y,15.,IVORY,now*1.73)
            var text="拖着钥匙转动，或点一下拧一圈"
            if not touch: text="转动钥匙，或按 A 拧一圈" if pad else "转动钥匙，或按空格拧一圈"
            shade(.0,H-184.,W,184.,Color("16363200"),Color("153331dc"))
            middle(text,cx,H-129.,24+large,IVORY,BOLD,4,UNDER)
            button("windturn","上发条    %d / %d"%[floori(v.aim+.069),plan.turns()],cx,H-61.,305.,64.,3,"turn",f)
        "follow":
            edge_buttons()
            icon_button("capture","camera",W-54.,52.,30.)
            var dest="回面包房" if v.destination==0 else "去"+v.map.LABELS[v.destination]
            var text=v.last_text if v.signal_time>.0 else "蛋黄出发！   "+dest
            toast_label(text,cx,56.,f,v.signal_time>.0)
            box(104.,25.,225.,53.,UNDER,27,LINE)
            art("dough",138.,51.,16.,PARCH,LINE)
            word("%d / 4"%b.bases(),161.,50.,20,IVORY)
            art("fruit",246.,51.,16.,PARCH,LINE)
            word("%d / 6"%b.got_fruit(),269.,50.,20,IVORY)
            button("windturn","让它自己跑"+tap,158.,H-58.,254.,55.,2,"back",f)
            button("peek","换视角"+reset,W-402.,H-58.,206.,56.,2,"turn",f)
            button("chirp","飞扑"+bump,W-156.,H-58.,229.,60.,3 if v.boost<.23 else 1,"jump",f)
        "home":
            icon_button("capture","camera",W-54.,52.,30.)
            shade(.0,.0,W,157.,Color("123732b4"),Color("112b2100"))
            middle("给店长送货来啦",cx,62.,47,PARCH,PEN,7,UNDER)
            middle("篮子都空啦，帽檐上还留着两片花瓣。",cx,H-137.,24+large,IVORY,BOLD,5,UNDER)
            button("windturn","回店开工"+tap,cx,H-62.,271.,62.,3,"check",f)
func post_route(v,tap,reset):
    var plan=v.map
    var lens=g.lens.cam
    shade(.0,.0,W,143.,Color("11372ed9"),Color("112b2100"))
    shade(.0,H-146.,W,146.,Color("112b2100"),Color("11372ee8"))
    edge_buttons()
    middle("蛋黄的早班路",cx,44.,39,IVORY,PEN,6,UNDER)
    var help_text="点选地点排先后，没点的留到最后。少绕路，少拧发条。"
    if not touch: help_text="选地点排先后，没选的留到最后。少绕路，少拧发条。" if pad else "点地点排先后    ·    1 磨坊   2 桥东   3 桥西   4 鸭塘"
    middle(help_text,cx,92.,21+large,IVORY,BOLD,4,UNDER)
    var line2=PackedVector2Array()
    for node in plan.itinerary:
        var pt=lens.unproject_position(node+Vector3.UP*.09)
        if line2.is_empty() or line2[-1].distance_squared_to(pt)>1.: line2.append(pt)
    draw_polyline(line2,UNDER,10.3,true)
    draw_polyline(line2,SUNNY,5.4,true)
    var travel=fmod(now*38.,39.)
    for i in range(1,line2.size()):
        var d=line2[i].distance_to(line2[i-1])
        for j in range(ceili((d-travel)/39.)):
            var p=line2[i-1].lerp(line2[i],float(travel+39.*j)/d)
            dot(p.x,p.y,3.36,IVORY)
        travel=fposmod(travel-d,39.)
    for i in plan.active+[0]:
        var tip=lens.unproject_position(plan.sites[i]+Vector3.UP*.09)
        var t=tip+Vector2(.0,-42.)
        if i==4: t.y=tip.y+39.
        var sel=i in plan.choice
        var key="visit@"+str(i) if i>0 else ""
        var name=plan.LABELS[i]
        line(tip,t,INK,4.87)
        dot(tip.x,tip.y,10.11,INK)
        dot(tip.x,tip.y,6.1,PARCH)
        var bg=SUNNY if sel or (key!="" and hover(key)) else IVORY if i>0 else PINE
        var n=21+large
        var width=measure(name,n)+80.
        var x=t.x-width*.5
        box(x,t.y-26.,width,52.,bg,26,LINE,1.57,6.)
        if i==0:
            art("bell",x+28.,t.y,16.,SUNNY,INK)
        else:
            dot(x+28.,t.y,20.,RUST if sel else GREEN)
            middle(str(plan.order.find(i)+1),x+28.,t.y-1.,n,IVORY)
        middle(name,t.x+14.,t.y-1.,n,INK if i else IVORY)
        register(key,Rect2(x-11.,t.y-37.,width+22.,82.))
    var words="全程 %.1f 米   ·   拧 %d 圈"%[plan.total,plan.turns()]
    if plan.matches() and plan.candidates>2: words="最短！    "+words
    toast_label(words,cx,H-62.,23+large,true)
    var clue="" if touch else ("  L3" if pad else "  Q")
    button("visit@0","重排"+reset,118.,H-61.,182.,54.,2,"turn",20+large)
    button("visit@-1","试试近路"+clue,325.,H-61.,200.,54.,1,"",20+large)
    button("windturn","去上发条"+tap,W-172.,H-61.,275.,64.,3,"wind",23+large)
