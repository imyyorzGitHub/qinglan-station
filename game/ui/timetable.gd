extends "res://ui/boarding.gd"
## The punched stops run down a single brass rail. The facing leaf is
## a photo made with the game camera at the chosen stop.
func timetable():
    var passbook=g.trips
    var progress=passbook.progress()
    var rail=cx+146.
    var left=cx-535.
    var mid=left+294.
    var north=cy-266.
    var low=cy+279.
    var list_x=rail-33.
    var second=passbook.open_page()==1
    var tint=Color("1b5261") if second else PINE
    var accent=Color("bd582d") if second else HONEY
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
    ear(mid-179.,north-27.,.92,accent,-1.)
    ear(mid+179.,north-27.,.92,accent,1.)
    middle("晴岚一日试乘",mid,north-36.,46,tint,PEN)
    snapshot_page(passbook,mid,north,progress)
    var rule="试乘不改自己的旅程。想保留进度，可另存回程票。"
    if passbook.live>=0:rule="换站会结束这次试乘。想保留进度，先回去取票。"
    box(left-5.,low-23.,598.,49.,Color("f0e2bb"),23)
    middle(rule,mid,low,19+large/2,tint,BOLD,0,UNDER,568.)
    var prompt="左右滑动" if touch else "十字键选站" if pad else "数字键选站" if second else "1 – 9   选站"
    word(prompt,list_x+12.,north-28.,23+large/2,tint,SONG,LEFT,0,UNDER,155.)
    var target="回到前九站" if second else ("翻到 10 – 18 站" if touch else "翻页    10 – 18")
    var mark=ticket_key(target,"V","RB")
    var tab_x=list_x+298.
    var tab_y=north-27.
    var hot=hover("nextleaf")
    box(tab_x-124.,tab_y-24.,249.,50.,SUNNY if hot else Color("f7e5ac"),20,Color("dfb068"),2,2)
    if second:
        arrow(tab_x-99.,tab_y,10.,RUST,PI,true)
    else:
        arrow(tab_x+99.,tab_y,10.,RUST,.0,true)
    middle(mark,tab_x+(13. if second else -13.),tab_y-1.,22+large/2,DARK,BOLD,0,UNDER,187.)
    register("nextleaf",Rect2(tab_x-126.,tab_y-30.,253.,61.))
    var top=north+34.
    var gap=54.
    line(Vector2(rail,top),Vector2(rail,top+8.*gap),Color("a27b47"),4.)
    for k in passbook.PER_PAGE:
        stop_strip(passbook,k,rail,top+gap*k,progress)
    var next="再来一次" if passbook.pick==passbook.live else "从这里出发"
    button("depart",ticket_key(next,"E","A"),list_x+214.5,low+1.,403.,69.,0,"play",25+large/2)

func snapshot_page(booklet,mid,north,t):
    var turn=smoothstep(.0,.972,t)
    var dip=sin(PI*turn)
    var n=booklet.pick if turn>=.5 else booklet.previous
    var trip=booklet.STOPS[n]
    var tint=PINE if n<booklet.PER_PAGE else Color("1b5261")
    var tilt=-.015+.034*dip
    var dy=4.2*pow(1.-appear,2.)
    if g.prefs.reduced:
        dy=.0
        tilt=.0
    elif booklet.last_pick>=.0:
        var since=g.clock-booklet.last_pick
        dy-=4.*sin(since*21.)*exp(-12.*since)
    if dip>.002:
        box(mid-304.,north+9.,608.,371.,Color("e2cfa3"),8,LINE,2,4)
        box(mid-304.,north+6.,608.,371.,IVORY,8,LINE,1,2)
        for side in [-1.,1.]:
            ear(mid+71.*side,north+191.,.84,LINE,side)
        art("mail",mid,north+188.,22.,LINE,IVORY)
        var span=174.*absf(cos(PI*turn))
        box(mid-299.,north+208.-span,598.,12.+2.*span,Color("58381535"),6,CLEAR,1,12)
    var axis=Vector2(1.+.016*dip,maxf(.019,absf(cos(PI*turn))))
    draw_set_transform(Vector2(mid,north+181.+dy-15.*dip),tilt,axis)
    box(-303.,-176.,606.,382.,Color("eee0bb"),8,LINE,1,6)
    box(-302.,-180.,604.,381.,IVORY,6,Color("e7cd9f"),1)
    box(-290.,-168.,580.,327.,tint)
    var picture=booklet.view(n)
    if picture:
        draw_texture_rect(picture,Rect2(-290.,-168.,580.,327.),false)
    else:art(trip[4],.0,.0,44.,PARCH,SUNNY)
    for side in [-1.,1.]:
        for k in 4:
            var p=Vector2(256.*side,-188.+k*12.)
            line(p,p+Vector2(46.*side,44.),Color("d1ab6088"),15.)
    var label="第 %d 天    /    %s"%[booklet.DAYS[n],trip[1]]
    word(label,-275.,177.,19+large/2,RUST,SONG)
    word(trip[0],274.,176.,23+large/2,tint,SONG,RIGHT)
    if dip>.002:
        var shade_ink=colour(Color("4b3118"),.29*dip)
        shade(-302.,-180.,604.,381.,CLEAR if turn<.5 else shade_ink,shade_ink if turn<.5 else CLEAR)
    canvas_reset()
    middle(trip[2],mid,cy+166.,26+large/2,INK,SONG,0,UNDER,597.)
    middle(trip[3],mid,cy+215.,22+large/2,MUD,REG,0,UNDER,594.)

func stop_strip(booklet,k,rail,y,t):
    # The little enamel names turn one by one, with a brass pivot at each
    # end. Hit testing always refers to the selected side of the book.
    var current=booklet.offset()+k
    var title="stop@"+str(current)
    var gap=.053*k
    var u=smoothstep(gap,gap+.572,t)
    var pivot=cos(PI*u)
    var height_scale=maxf(.056,absf(pivot))
    var j=current if u>=.5 else booklet.previous-booklet.previous%booklet.PER_PAGE+k
    var n=booklet.pick if u>=.5 else booklet.previous
    var entry=booklet.STOPS[j]
    var old=j<booklet.PER_PAGE
    var dark=PINE if old else Color("1b5261")
    var act=j==n
    var x=rail-33.
    var tint=PARCH if act else INK
    if height_scale<.998:
        box(x,y-22.,429.,44.,Color("efdfbd"),19)
        box(x+6.,y+19.*height_scale,418.,6.,Color("633e1836"),3)
        draw_set_transform(Vector2(.0,y*(1.-height_scale)),.0,Vector2(1.,height_scale))
    if act:box(x,y-26.,429.,51.,dark,25,dark)
    elif hover(title):box(x,y-25.,429.,50.,Color("fae09f"),25)
    elif height_scale<.998:box(x,y-25.,429.,50.,CARD,22,LINE)
    dot(rail,y,18.5,SUNNY if act else CARD)
    dot(rail,y,18.5,HONEY if act else Color("b89459"),2.)
    middle(j+1,rail,y-1.,20+large/2,dark)
    word(entry[0],rail+40.,y-1.,23+large/2,tint,BOLD,LEFT,0,UNDER,270.)
    departure_mark(entry[4],cx+499.,y-1.,SUNNY if act else GREEN,PARCH if act else HONEY,act)
    if not old and not pad and not touch:
        box(cx+424.,y-16.,34.,31.,CLEAR,7,colour(tint,.43),1)
        middle(k+1,cx+441.,y-2.,19,tint,REG)
    if height_scale<.998:
        shade(x+19.,y-24.,391.,48.,CLEAR,colour(Color("55371c"),.24*(1.-height_scale)))
        canvas_reset()
    register(title,Rect2(x,y-26.5,429.,53.))

func departure_mark(shape,x,y,c,light,selected):
    var p=Vector2(x,y)
    match shape:
        "paperwing":
            for s in [-1.,1.]:
                poly([p,p+Vector2(9.*s,-10.),p+Vector2(16.*s,-11.),p+Vector2(13.*s,-1.),p+Vector2(7.*s,3.)],c)
                poly([p,p+Vector2(9.*s,2.),p+Vector2(10.*s,10.),p+Vector2(4.*s,8.)],c)
                line(p,p+Vector2(15.*s,-10.),light,1.6)
                line(p,p+Vector2(4.*s,-10.),c,1.5)
                dot(x+s*4.,y-10.,1.51,light)
            oval(x,y+1.,1.61,7.,c)
        "boatlamp":
            poly([p+Vector2(-17.,1.),p+Vector2(-9.,9.),p+Vector2(9.,9.),p+Vector2(17.,1.)],c)
            box(x-8.,y-8.,16.,8.,light,2)
            line(p+Vector2(-11.,-9.),p+Vector2(11.,-9.),c,2.2)
            line(p+Vector2(-2.,-8.),p+Vector2(-2.,.0),c,1.5)
            line(p+Vector2(3.,-8.),p+Vector2(3.,.0),c,1.5)
            star(x,y-14.,4.3,c)
            oval(x,y+12.,13.,1.33,light)
        "palmprint":
            oval(x+2.,y+5.,9.,8.,c)
            for i in 4:
                var high=[7.,8.,7.,6.][i]
                oval(x+5.*i-5.,y+1.-high,2.04,high,c,(i-1.5)*.13)
            oval(x-8.,y+3.,2.74,7.6,c,-.96)
            star(x+1.,y+5.,3.84,light)
        "halves":
            for s in [-1.,1.]:
                var mid=p+Vector2(2.1*s,.0)
                var a=.0 if s==1. else PI
                var points=[]
                for j in 16:points.append(mid+Vector2.RIGHT.rotated(a+(j/15.-.5)*PI)*11.84)
                poly(points,light if selected else BLUE)
                draw_arc(mid,9.1,a-1.313,a+1.313,17,Color("e19034") if selected else PARCH,1.54,true)
        "bicycle":
            var back=p+Vector2(-10.,5.)
            var front=p+Vector2(10.,5.)
            var head=p+Vector2(6.,-4.)
            var seat=p+Vector2(-5.,-3.)
            var pedal=p+Vector2(-1.,5.)
            for z in [back,front]:dot(z.x,z.y,6.36,c,1.95)
            stem([back,seat,head,pedal,back],c,1.81)
            stem([front,head,p+Vector2(6.,-9.),p+Vector2(10.,-9.)],c,2.2)
            line(seat,pedal,c,1.84)
            dot(pedal.x,pedal.y,2.31,light)
            oval(x-6.,y-6.,4.88,1.91,c)
            star(x+14.,y-11.,4.13,light)
        _:art(shape,x,y,14.3,c,light)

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
