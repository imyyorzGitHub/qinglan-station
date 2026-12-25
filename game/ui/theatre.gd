extends "res://ui/syrup.gd"
## Bevelled enamel, the small brass dial and two optional pages of
## Gu's notebook. Keep the paintbox clear when the curtains part.
const Spool=preload("res://systems/spool.gd")
const VELVET=Color("112d43df")
const INDIGO=Color("183655")
const RIM=Color("ffd77c")
const WAX=Color("fff6d2")
func lantern_play():
    var t=g.lantern
    if t.phase=="rise":
        iris_ring(t.age,t.RISE)
        return
    if t.phase=="flight":
        if not hands.hidden:night_cruise(t)
        if t.age<t.BEAMS:iris_ring(t.age,t.BEAMS,true)
        return
    if hands.hidden:return
    if t.sheet>=0:
        playbill(t)
        return
    var s=t.s
    var seated=t.phase=="turn"
    shade(.0,.0,W,144.,Color("0c14296b"),CLEAR)
    shade(.0,H-203.,W,203.,CLEAR,Color("091333ef"))
    icon_button("back","back",54.,52.,28.)
    var x=W-55.
    icon_button("winder@notes","book",x,52.,28.,false,"账本"+shortcut("B","Y"))
    icon_button("winder@hide","hide",x-74.,52.,28.,false,shortcut("H","↓").strip_edges())
    icon_button("winder@pin","pin",x-148.,52.,28.,false,"挂画"+shortcut("Q","R3"))
    icon_button("winder@photo","camera",x-222.,52.,28.,false,shortcut("P","").strip_edges())
    if seated:icon_button("winder@view","turn",x-296.,52.,28.,false,"视角"+shortcut("V","↑"))
    if not seated:
        var title="第一百扇窗" if t.phase=="invite" else "灯鲸回来了"
        spray(109.,31.,231.,47.,Color("102642c2"))
        star(129.,53.,13.,RIM,.24)
        middle(title,228.,52.,32,IVORY,PEN,4,VELVET)
        var quote=t.invited() if t.phase=="invite" else t.farewell()
        var hello=t.phase=="invite"
        var call="回到街上"
        if hello:call="一起出发" if b.lantern>=Spool.DEPART else ("接着摇" if b.lantern else "让我摇摇看")
        var y=H-73.
        var left=maxf(66.,cx-628.)
        box(left,y-89.,121.,43.,RIM,21)
        middle("顾先生",left+60.,y-68.,24+large/2,INDIGO,SONG)
        word(quote,left,y,28+large,IVORY,BOLD,LEFT,5,VELVET,W-left*2.-294.)
        button("winder@okay",call+shortcut("E","A"),W-left-116.,y,233.,65.,3,"",25+large/2)
        if b.lantern:tagged("winder@again","从头重演"+shortcut("R","L3"),W-left-116.,y-75.,20+large)
        return
    var x0=104.
    var title=Spool.CARDS[s.part]
    var span=measure(title,23+large)+94.
    box(x0,25.,span,54.,VELVET,27,colour(RIM,.71),1,5)
    var angle=.133+.037*sin(now*1.66)
    star(x0+31.,52.,16.,RIM,angle)
    star(x0+46.,44.,6.,WAX,-angle)
    word(title,x0+65.,51.,23+large,WAX)
    if b.lantern and s.part==Spool.DEPART:
        tagged("winder@again","重演"+shortcut("R","L3"),x0+span+88.,52.,19+large)
    if s.part<Spool.HAT:
        clock_face(t)
    else:
        ticket_face(t)
    curtain_cue(t)
func clock_face(t):
    var s=t.s
    var x=51.
    var y=H-87.
    var m=s.part in [Spool.SHORT,Spool.WICK]
    var u=Vector2(x+42.,y)
    dot(u.x,u.y,46.,VELVET)
    dot(u.x,u.y,45.5,RIM,2.)
    var duration=s.fraction()
    if s.part==Spool.PEG:duration=clampf(s.x/4.,.0,1.)
    if s.part==Spool.OIL:duration=1.-duration
    var lit=RIM if not (s.part==Spool.SHORT and s.x>=3.) else Color("ffa184")
    var start=-TAU*.25
    for j in 20:
        var v=Vector2.UP.rotated(TAU*j/20.)
        line(u+v*(24. if j%5==0 else 31.),u+v*34.,colour(IVORY,.69),2.43)
    if duration>.0:draw_arc(u,39.,start,start+TAU*duration,76,lit,4.,true)
    line(u,u+Vector2.UP.rotated(duration*TAU)*28.,lit,4.)
    dot(u.x,u.y,6.,RIM)
    var val=s.clock_text(s.x)
    var tab=x+108.
    word(val+" 分钟",tab,y-19.,30+large,WAX,BOLD,LEFT,6,VELVET,191.)
    var bottom=("%d 分钟熄灯"%int(Spool.bounds(s.part)[1])) if m else "净收 "+s.clock_text(s.net(s.part,s.x))+" 文"
    if s.part==Spool.PEG and s.x>Spool.LIMIT:
        bottom="超时 "+s.clock_text(s.x-Spool.LIMIT)+" 分钟"
        lit=Color("ffa781")
    word(bottom,tab,y+20.,21+large,lit,BOLD,LEFT,5,VELVET,202.)
func ticket_face(t):
    var p=t.s.tickets()
    var x=maxf(52.,cx-666.)
    var y=H-87.
    var here=t.s.part==Spool.DEPART
    var c=RIM if here else WAX
    art("bell",x+21.,y-19.,20.,c,INDIGO)
    word(str(p.boarded)+" / 100 扇",x+56.,y-21.,26+large,c,BOLD,LEFT,5,VELVET,204.)
    var label=str(p.lower)+" 文"
    if p.possible>0:label+="   最多再收 "+str(p.possible)
    elif t.s.paid:label+="   两张票"
    else:label+="   一枚爪印"
    word(label,x,y+23.,21+large,c,BOLD,LEFT,5,VELVET,280.)
func curtain_cue(t):
    var s=t.s
    var ready=s.reached or s.part==Spool.DEPART
    var n=25+large
    var x=cx+11.
    var y=H-75.
    var dx=minf(W-656.,821.)
    var changes=s.part==Spool.CAT
    var message=t.line()
    middle(message,x,y-31.,n,IVORY,BOLD,6,VELVET,dx)
    var line1="绕着把手转" if touch else ("左右推摇杆" if pad else "A / D  前后摇动")
    if t.drag>=0:line1="画里的船也跟着你在动"
    elif changes:line1="点金币，两面都能坐船"
    elif s.part==Spool.DEPART:line1="一百扇窗，一盏都没少。"
    elif ready:
        if s.part==Spool.LOOP:line1="还可以继续多摇几圈"
        elif s.part==Spool.SHORT:line1="还差 2 分钟"
        elif s.part==Spool.HAT:line1="每张票最多一百文"
        else:line1="刚好！"
    if changes:
        var switch1="改用爪印" if s.paid else "让她请客"
        button("winder@cat",switch1+shortcut("X","→"),x,y+26.,231.,50.,2,"cat" if s.paid else "coin",21+large)
    else:middle(line1,x,y+20.,20+large,RIM,BOLD,5,VELVET,dx)
    var right=W-182.
    if ready and t.assist<0:
        button("winder@okay",t.action()+shortcut("E","A"),right,y-7.,269.,69.,3,"",26+large)
    else:
        var wind="按住倒摇" if s.suggested()<0 else "按住摇动"
        button("winder@help",wind+shortcut("空格","X"),right,y-7.,269.,69.,3,"turn",23+large)
    if s.part<Spool.DEPART and t.index==0 and (t.idle>3.1 or t.drag>=0) and not ready:
        var joint=t.art.point(t.art.KEY+Vector3.BACK*.11)
        var guide=t.art.point(t.art.KEY+Vector3(.0,.16,.11))-joint
        var r=guide.length()
        var k=.532*now
        var dir=s.suggested()
        var v=Vector2.UP.rotated(.7*(sin(k)+1.))
        if dir<0:v.x=-v.x
        var endpoint=joint+v*r
        var tail=v.angle()
        draw_arc(joint,r,tail-1.61*dir,tail,36,RIM,3.,true)
        arrow(endpoint.x,endpoint.y,7.,RIM,tail+dir*PI*.5)
func iris_ring(t,s,reverse=false):
    var intro=smoothstep(.487,s*.977,t)
    var c=1.-smoothstep(.011,s,t) if reverse else intro
    if c<.001:return
    var paper=Color("fff1c6")
    if g.prefs.reduced:
        box(.0,.0,W,H,colour(paper,c))
        return
    var radius=Vector2(W,H).length()
    var centre=Vector2(cx,cy)
    var reach=radius*(1.-c)*.553
    var pen=Color("f9c662")
    if reach<2.:
        box(.0,.0,W,H,paper)
        return
    # Expanding paper aperture around the lantern.
    var first=Vector2.RIGHT
    for j in range(1,97):
        var next=Vector2.from_angle(j*TAU/96.)
        poly([centre+first*reach,centre+next*reach,centre+next*radius,centre+first*radius],paper)
        first=next
    dot(cx,cy,reach+4.,pen,5.)
    dot(cx,cy,reach+12.,pen,1.5)
    for j in 16:
        var at=centre+Vector2.from_angle(j*TAU/16.+.027*now)*(reach+32.)
        star(at.x,at.y,9.,GILT)
func night_cruise(t):
    var f=t.flight
    var road=f.road
    var play=road.at>=0 and not (road.lit&(1<<road.at))
    if t.age<2.967 and not touch and not play and f.remaining<=.01:
        middle("第一百扇窗",cx,H-104.,52,IVORY,PEN,4,VELVET)
        line(Vector2(cx-87.,H-61.),Vector2(cx-19.,H-61.),RIM,1.75)
        line(Vector2(cx+19.,H-61.),Vector2(cx+87.,H-61.),RIM,1.75)
        star(cx,H-60.,11.,RIM)
        return
    shade(.0,.0,W,139.,Color("08172780"),CLEAR)
    shade(.0,H-165.,W,165.,CLEAR,Color("071831bc"))
    icon_button("pause","pause",W-54.,54.,27.)
    icon_button("winder@hide","hide",W-125.,54.,27.,false,shortcut("H","↓").strip_edges())
    icon_button("winder@pin","pin",W-196.,54.,27.,false,"挂画"+shortcut("Q","R3"))
    icon_button("winder@photo","camera",W-267.,54.,27.,false,shortcut("P").strip_edges())
    icon_button("winder@view","turn",W-338.,54.,27.,false,"视角"+shortcut("V","↑"))
    tagged("winder@leave","回到街上"+shortcut("E","B"),W-152.,H-49.,20+large)
    var left=Vector2(77.,71.)
    var head=road.who
    var near=road.at if play else head
    dot(left.x,left.y,41.5,VELVET)
    dot(left.x,left.y,40.5,RIM,1.7)
    dot(left.x,left.y,33.,colour(RIM,.68),1.2)
    if near>=0:
        var off=road.CANDELABRA[near]-road.point
        var angle1=road.yaw-atan2(off.x,off.z)
        var dir=Vector2.UP.rotated(angle1)
        var tangent=dir.orthogonal()
        if play:
            star(left.x,left.y,19.5+3.7*sin(6.34*now),RIM)
            star(left.x,left.y,9.,IVORY)
        else:
            poly([left+dir*28.,left-tangent*9.-dir*13.,left-dir*6.,left+dir*13.*-1.+tangent*9.],RIM)
            dot(left.x,left.y,3.64,IVORY)
        var label=road.PLACES[near]
        if not play:label+="   %d m"%roundi(off.length())
        word(label,left.x+58.,left.y-16.,22+large,IVORY,BOLD,LEFT,4,VELVET)
    else:
        art("bell",left.x,left.y,23.,RIM,INDIGO)
        word("五盏回灯",left.x+58.,left.y-16.,21+large,WAX,BOLD,LEFT,4,VELVET)
    for i in 5:
        var x=left.x+68.+i*30.
        var lit=road.lit & (1<<i)
        star(x,left.y+21.,12.4,VELVET)
        star(x,left.y+21.,10.,RIM if lit else Color("fbf6e672"))
        if near==i:dot(x,left.y+21.,13.,WAX,1.4)
    var text1=""
    if f.remaining>.0:text1=f.say
    elif road.note>.0:text1=road.REPLY[road.last]
    elif play:text1=road.PLACES[road.at]+"在下面，摇铃打个招呼吧！"
    elif road.on_boundary:text1="再往外风大，咱们顺风拐个弯。"
    elif road.laps==0 and t.age<12. and road.auto:
        text1="它会带路。"+("左手掌舵，右手转动视角。" if touch else ("左摇杆试着掌舵。" if pad else "按 W A S D 就能自己飞。"))
    var y=H-65.
    var title="自己掌舵" if road.auto else "让它带路"
    if touch:
        var base=hands.base if hands.moving_id!=-1 else Vector2(151.,H-147.)
        dot(base.x,base.y,83.,Color("11385445"))
        dot(base.x,base.y,79.,Color("fff9dcb2"),2.4)
        var stick=base+hands.stick*54.
        dot(stick.x,stick.y,31.,Color("fff7d9bb"))
        if hands.moving_id==-1:
            for side in [-1,1]:arrow(base.x+side*54.,base.y,11.,IVORY,PI if side<0 else .0)
            middle("升",base.x,base.y-52.,18.,IVORY,BOLD,4,VELVET)
            middle("降",base.x,base.y+52.,18.,IVORY,BOLD,4,VELVET)
        button("winder@stop","继续" if f.brake else "悬停",W-91.,H-214.,134.,56.,3 if f.brake else 2,"",22+large)
        button("winder@rush","慢点" if f.rush else "加速",W-255.,H-214.,134.,56.,3 if f.rush else 2,"",22+large)
        button("winder@ring","摇铃",W-159.,H-128.,243.,71.,3 if play else 0,"bell",26+large)
        button("winder@cat","摸摸麦粒",cx+118.,y,218.,58.,2,"cat",22+large)
        button("winder@guide",title,cx-118.,y,218.,58.,2,"wind",22+large)
    else:
        button("winder@guide",title+shortcut("T","Y"),146.,y,218.,53.,2,"",22+large)
        word("加速"+shortcut("空格","X")+"     悬停"+shortcut("Shift","RB"),289.,y,20+large,IVORY,BOLD,LEFT,4,VELVET,264.)
        button("winder@cat","摸摸麦粒"+shortcut("C","→"),W-446.,y,211.,55.,2,"cat",20+large)
        button("winder@ring","摇铃"+shortcut("F","A"),cx,y,222.,65.,3 if play else 0,"bell",23+large)
    if text1!="":
        middle(text1,cx,y-83.,25+large,WAX,BOLD,5,VELVET,689.)
func playbill(t):
    box(.0,.0,W,H,Color("06183190"))
    var x=cx-527.
    var y=cy-313.
    var n=24+large
    var money=t.sheet==1
    box(x-26.,y-22.,1106.,677.,INDIGO,28,RIM,3,20)
    box(x-19.,y-15.,1092.,663.,PARCH,24,INDIGO,3)
    for k in [-1,1]:
        for m in [-1,1]:star(cx+k*509.,cy+11.+m*301.,10.68,GILT,.23)
    icon_button("winder@notes","close",cx+502.,y+38.,24.)
    word("顾先生的账本",x+37.,y+43.,36,INDIGO,SONG)
    word("试演的钱只在戏里算。",x+317.,y+45.,21+large,MUD)
    button("winder@times","场次  1",x+714.,y+42.,143.,46.,1 if money else 0,"",20+large)
    button("winder@money","船票  2",x+874.,y+42.,143.,46.,0 if money else 1,"",20+large)
    line(Vector2(x+36.,y+88.),Vector2(x+1018.,y+88.),LINE,2.)
    if money:fare_book(t,x,y,n)
    else:wind_book(t,x,y,n)
    button("winder@notes","收起账本"+shortcut("B","Y"),cx+367.,y+576.,231.,59.,0,"book",20+large)
    word("票价和上座率都要看。重演时，试试把硬币翻过来。" if money else "灯芯多撑两分钟，灯鲸就能在熄灯前赶到。",x+38.,y+577.,20+large,MUD,REG)
func fare_book(t,x,y,n):
    var k=maxi(t.s.part,Spool.HAT)
    var till=Spool.till(k,t.s.paid)
    var paid=t.s.paid
    var final1=k==Spool.DEPART
    var slots=["98 张票","草帽姑娘上船","请客" if paid else "盖爪印"]
    var info=["已收", "最多能收", "至多再收"]
    word("一扇窗一个座，票价至多一百文。",x+38.,y+131.,n,INDIGO)
    for j in 3:middle(info[j],x+464.+j*218.,y+198.,n-1,BLUE)
    for j in range(3):
        var row=Spool.HAT+j
        var data=Spool.till(row,paid)
        var result=[data.lower,data.upper,data.possible]
        var y0=y+251.+j*65.
        var current=k==row
        if current:box(x+31.,y0-30.,993.,61.,PALE,14)
        if current:star(x+64.,y0,15.,RUST)
        word(slots[j] if row<=k else "待开票",x+98.,y0,n,INDIGO if row<=k else MUD)
        for i in 3:
            var value=str(result[i]) if row<=k else "?"
            middle(value,x+464.+i*218.,y0,n+4,GREEN if i!=2 else RUST)
    var first="现有船票收了 %d 文，这是可行方案给出的下界。"%till.lower
    var second="上界是 100 × 100 文。差额 %d 文，实际可能一文也多收不到。"%till.possible
    if final1:
        first="每扇窗都有人付钱，收到 100 × 100 文，正好碰到上界。" if paid else "爪印占一个座，只有 99 个能卖。把上界收紧到 99 × 100 文。"
        second="按这次定的规则，上下界都是 %d 文。这一场已不可能多收。"%till.lower
    word(first,x+43.,y+459.,n-1,INDIGO,REG,LEFT,0,UNDER,961.)
    word(second,x+43.,y+503.,n-1,RUST,BOLD,LEFT,0,UNDER,965.)
func wind_book(t,x,y,n):
    word("把演出的分钟数记作 x。每一幕单独算。",x+38.,y+132.,n,INDIGO)
    var d=[
        ["灯灭得太早","至少 5，至多 3","不可行","找不到同时满足两条限制的 x。"],
        ["面包旗","x ≥ 0，净收 2x","目标无界","无论演到第几分钟，再多演一分钟都能多赚两文。"],
        ["四分钟开船","0 ≤ x ≤ 4，净收 2x","最优值 8","每分钟都有赚头，摇满 4 分钟正好。"],
        ["空场","x ≥ 0，净收 −2x","最优值 0","不加演就不赔。即使 x 没有上限，净收也有上限。"]]
    var k=[0,0,1,2,3,3,3,3][t.s.part]
    for j in 4:
        var info=d[j]
        var p=y+196.+j*90.
        if j==k:
            box(x+28.,p-28.,999.,82.,PALE,12)
            star(x+54.,p-4.,11.73,GILT)
        word(info[0],x+77.,p,n-1,INDIGO)
        word(info[1],x+318.,p,n-1,BLUE)
        word(info[2],x+1002.,p,n-1,RUST,BOLD,RIGHT)
        word(info[3],x+77.,p+33.,n-4,MUD,REG,LEFT,0,UNDER,849.)
