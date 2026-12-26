extends "res://ui/boarding.gd"
## The punched stops run down a single brass rail. The facing leaf is
## a photo made with the game camera at the chosen stop.
func timetable():
    var passbook=g.trips
    var n=passbook.pick
    var trip=passbook.STOPS[n]
    var rail=cx+146.
    var left=cx-535.
    var mid=left+294.
    var north=cy-266.
    var low=cy+279.
    var list_x=rail-33.
    var sizes=22+large/2
    shade(.0,.0,W,H,Color("112a285a"),Color("081f2099"))
    leaf(1190.,712.,Color("fff6db"))
    var edge=cx+89.
    for k in 48:
        var y=cy-283.+12.*k
        line(Vector2(edge,y),Vector2(edge,y+5.),LINE,2.)
    for side in [-1.,1.]:
        var x=cy+side*321.
        dot(edge,x,13.2,Color("af7235"))
        dot(edge,x-1.,12.,Color("f7db88"))
        dot(edge,x,8.7,Color("684f30"))
        dot(edge,x+1.,6.,Color("223832"))
        line(Vector2(edge-1.,x+side*5.),Vector2(edge-1.,x+side*33.),Color("b37945"),3.)
    ear(mid-179.,north-27.,.92,HONEY,-1.)
    ear(mid+179.,north-27.,.92,HONEY,1.)
    middle("晴岚一日试乘",mid,north-36.,46,PINE,PEN)
    var dy=4.2*pow(1.-appear,2.) if not g.prefs.reduced else .0
    draw_set_transform(Vector2(mid,north+181.+dy),.0 if g.prefs.reduced else -.015,Vector2.ONE)
    box(-303.,-176.,606.,382.,Color("eee0bb"),8,LINE,1,6)
    box(-302.,-180.,604.,381.,IVORY,6,Color("e7cd9f"),1)
    box(-290.,-168.,580.,327.,PINE)
    var picture=passbook.view(n)
    if picture:
        draw_texture_rect(picture,Rect2(-290.,-168.,580.,327.),false)
    else:art(trip[4],.0,.0,44.,PARCH,SUNNY)
    for side in [-1.,1.]:
        for k in 4:
            var p=Vector2(256.*side,-188.+k*12.)
            line(p,p+Vector2(46.*side,44.),Color("d1ab6088"),15.)
    var label="第 %d 天    /    %s"%[1 if n<5 else 2,trip[1]]
    word(label,-275.,177.,19+large/2,RUST,SONG)
    word(trip[0],274.,176.,23+large/2,PINE,SONG,RIGHT)
    canvas_reset()
    middle(trip[2],mid,cy+166.,26+large/2,INK,SONG,0,UNDER,597.)
    middle(trip[3],mid,cy+215.,22+large/2,MUD,REG,0,UNDER,594.)
    var rule="试乘不改自己的旅程。想保留进度，可另存回程票。"
    if passbook.live>=0:rule="换站会结束这次试乘。想保留进度，先回去取票。"
    box(left-5.,low-23.,598.,49.,Color("f0e2bb"),23)
    middle(rule,mid,low,19+large/2,PINE,BOLD,0,UNDER,568.)
    word("选一站",rail-17.,north-27.,29,PINE,SONG)
    var step_text="点站名看风景" if touch else "十字键  换站" if pad else "1 – 9   或   ↑ ↓   选站"
    word(step_text,cx+527.,north-26.,19+large/2,MUD,REG,RIGHT)
    var top=north+34.
    var gap=54.
    line(Vector2(rail,top),Vector2(rail,top+8.*gap),Color("a27b47"),4.)
    for k in passbook.STOPS.size():
        var entry=passbook.STOPS[k]
        var title="stop@"+str(k)
        var act=k==n
        var y=top+gap*k
        var d=hover(title)
        if act:box(list_x,y-26.,429.,51.,PINE,25,PINE)
        elif d:box(list_x,y-25.,429.,50.,Color("fae09f"),25)
        var ink=PARCH if act else INK
        dot(rail,y,17.8,SUNNY if act else CARD)
        dot(rail,y,17.8,HONEY if act else Color("b89459"),2.)
        middle(k+1,rail,y-1.,20+large/2,PINE)
        word(entry[0],rail+40.,y-1.,sizes+1,ink,BOLD,LEFT,0,UNDER,303.)
        art(entry[4],cx+499.,y-1.,14.3,SUNNY if act else GREEN,PARCH if act else HONEY)
        register(title,Rect2(list_x,y-26.5,429.,53.))
    var next="再来一次" if n==passbook.live else "从这里出发"
    button("depart",ticket_key(next,"E","A"),list_x+214.5,low+1.,403.,69.,0,"play",25+large/2)
func trip_tab():
    if g.mode in ["title","chat","film","photo","garden","field"] or hands.hidden:return
    # Keep a way off the train even while the current activity has its own
    # Back button. Let all real controls have first refusal of the margin.
    var w=64. if touch else 52.
    var r=Rect2(W-w,0.,w,122.)
    for fraction in [.282,.407,.528,.646,.716,.846]:
        r.position.y=roundf(H*fraction)-61.
        var ok=true
        for entry in hits:
            if entry[0].intersects(r.grow(5.)):
                ok=false
                break
        if not ok:continue
        var hot=hover("guestpause")
        var x=W-w*.477
        var y=r.position.y
        var ink=DARK if hot else PARCH
        var paper_tab=SUNNY if hot else Color("103e38e9")
        box(W-w,y,w+23.,122.,paper_tab,17,Color("e7bb73"),2,5)
        art("pause",x,y+25.,12.1,ink,paper_tab)
        middle("试",x,y+60.,22+large/2,ink,SONG)
        middle("乘",x,y+88.,22+large/2,ink,SONG)
        for step in 3:dot(x-10.+10.*step,y+109.,1.55,ink)
        register("guestpause",r)
        break
