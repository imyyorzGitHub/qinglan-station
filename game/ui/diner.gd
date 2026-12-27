extends "res://ui/mark.gd"
const Tickets=preload("res://systems/vouchers.gd")
const TURQUOISE=Color("126d67")
const TERRACOTTA=Color("ab3e2c")
const DINNER=Color("163831eb")
const REDINK=Color("ffe0a3")
const CORAL=Color("ff9569")
func biscuit(k,x,y,d):
    # A matching pair of pictures appears on the enamel ticket press,
    # on each real ticket and in the order book.
    var c=Vector2(x,y)
    dot(x,y+1.,d,Color("874423"))
    dot(x,y,d,Color("ffdb83"))
    dot(x,y,d*.81,Color("f1a941"))
    if k==1:
        var old=c
        for j in range(1,21):
            var q=c+Vector2.from_angle(j*.742)*(.797*d*j/20.)
            line(old,q,Color("a54121"),maxf(1.71,.17*d))
            old=q
        dot(x-2.,y-2.,.162*d,IVORY)
    else:
        dot(x,y,d*.745,TERRACOTTA)
        for h in [-1.,1.]:
            for z in [-.47,.0,.47]:
                var v=Vector2(z,h*z)*d
                var r=Vector2(1.,-h)*d*sqrt(.48-z*z)
                line(c+v-r,c+v+r,BRASS,d*.183)
func chip(x,y,k,w=148.,h=59.,words="",hi=false,big=22):
    var shade_text=TURQUOISE if k==1 else TERRACOTTA
    var border=SUNNY if hi else PARCH
    box(x-w*.5,y-h*.5,w,h,shade_text,8,border,3.06 if hi else 1.72,3)
    for d in [-1.,1.]:
        var dx=x+d*w*.5
        dot(dx,y,h*.111,border)
        if w>=110.:
            line(Vector2(dx-d*6.,y-h*.352),Vector2(dx-d*6.,y+h*.352),colour(border,.646),1.)
    biscuit(k,x-w*.5+h*.529,y,h*.322)
    middle(words,x+h*.195,y-1.,big,IVORY,BOLD,0,UNDER,w-h*1.12)
func dinertalk(trip,y):
    if trip.cue<=.0:return
    var name_tag=trip.header()
    if name_tag=="":
        toast_label(trip.caption,cx,y,22+large/2,true)
        return
    var size=22+large/2
    var w=minf(W-146.,measure(trip.caption,size)+168.)
    var x=cx-w*.5
    box(x,y-26.,w,54.,DINNER,26,Color("f7e6a586"),1.322,4)
    middle(name_tag,x+56.,y,size+1,SUNNY,SONG)
    dot(x+106.,y,2.97,TIDE)
    word(trip.caption,x+122.,y,size,IVORY,BOLD,LEFT,0,CLEAR,w-148.)
func vouchertop(trip):
    var report=trip.summary
    var f=Tickets.rules(b.day)
    var n=21+large/2
    var x=cx-395.
    box(x-13.,21.,293.,60.,DINNER,29,colour(PALE,.69),1.36,4)
    for k in [0,1]:
        var xo=x+146.*k
        var count=report.used if k else report.seats
        var cap=f[0] if k else 4
        middle("面团" if k else "车座",xo+29.,51.,n-1,REDINK,BOLD)
        var c=CORAL if count>cap else IVORY
        middle("%d / %d"%[count,cap],xo+97.,51.,n+1,c,BOLD)
    for k in [1,2]:
        var id="sample@"+str(k)
        var amount=report.rolls if k==1 else report.tarts
        var text=Tickets.PASS[k].left(2)+"  %d/%d"%[amount,f[k]]
        var mx=cx-3.+(k-1)*207.
        var high=amount>f[k] or hover(id) or trip.start_type==k
        chip(mx,50.,k,191.,56.,text,high,n)
        if amount>f[k]:dot(mx+77.,28.,8.46,CORAL)
        register(id,Rect2(mx-99.,17.,197.,68.))
    var right=cx+312.
    box(right,20.,142.,60.,DINNER,29,colour(PALE,.57),1.12,4)
    middle(str(report.bags)+" 袋",right+71.,49.,n+5,SUNNY,BOLD)
    icon_button("back","back",54.,51.,28.)
    if W>1231.:
        word("请街坊试吃",103.,49.,29,PARCH,PEN,LEFT,5,UNDER)
        button("supper@clear","撤销"+shortcut("Z","Y"),W-87.,52.,126.,51.,2,"",n)
    else:
        middle("试吃",cx-411.,49.,24,IVORY,PEN,4,UNDER)
func brass_flower(x,y,r,on):
    var c=SUNNY if on else Color("587776")
    dot(x,y,r*1.09,UNDER)
    dot(x,y,r,c)
    dot(x,y,r*.914,Color("b54a17") if on else DINNER)
    for i in 6:
        var a=i*PI/3.
        oval(x+r*.502*cos(a),y+r*.502*sin(a),r*.339,r*.19,PARCH if on else Color("638080"),a,11)
    dot(x,y,r*.268,c)

func clockwork_button(t,n):
    var text=("头班车" if t.coach.Seats.solved(t) else "拧发条")+shortcut("G","R3")
    var w=maxf(159.,measure(text,n)+81.)
    var x=28.
    var y=121.
    var id="supper@coach"
    var high=hover(id)
    box(x,y-25.,w,50.,SUNNY if high else DINNER,26,SUNNY,1.49,4.)
    var k=Vector2(x+28.,y)
    var a=1.074 if g.prefs.reduced else 1.062+.253*cos(t.clock*2.034)
    var tint=DINNER if high else SUNNY
    var bg=SUNNY if high else DINNER
    line(k-Vector2(14.,.0),k+Vector2(10.,.0),tint,4.54)
    for s in [-1.,1.]:
        var p=k+Vector2(7.,.0)+Vector2.from_angle(a)*s*8.1
        dot(p.x,p.y,9.713,tint)
        dot(p.x,p.y,5.317,bg)
    middle(text,x+w*.5+21.,y-1.,n,PINE if high else IVORY,BOLD)
    register(id,Rect2(x-5.,y-29.,w+10.,58.))
    if t.coach.fare.possible(t) and t.coach.fare.target>=0:brass_counter(t,x,192.)

func page_plate(t,n):
    var p=t.picture
    var y=H-56.
    var high=touch
    var tip="翻回去" if p.shelf else "看大家"
    icon_button("back","back",54.,54.,28.)
    icon_button("capture","camera",W-54.,54.,28.,false,"" if touch or pad else "P")
    icon_button("hide","hide",W-124.,54.,28.,false,"" if touch or pad else "H")
    var z=57. if high else 51.
    if t.cue>.0:dinertalk(t,58.)
    shade(.0,H-124.,W,124.,CLEAR,Color("142c25ac"))
    button("supper@ok",tip+shortcut("E","A"),W-142.,y,212.,z+5.,3,"",n)
    button("supper@pin","留作照片"+shortcut("Q","R3"),149.,y,217.,z+2.,2,"camera",n)
    if not p.placed:return
    if p.over!=-1 or p.yaw.length()>.019:
        button("supper@centre","看全幅"+shortcut("R","RB"),cx,y,218.,z+2.,2,"",n)
    elif g.prefs.hints:
        var hint="点画里的人，听听那天的事。"
        if not touch:hint="左右听故事　摇杆转动" if pad else "按 1–5 或点画里的人，拖动转一转。"
        middle(hint,cx,y,n,IVORY,BOLD,4,UNDER,minf(547.,W-735.))
    for side in [-1.,1.]:
        var dest="supper@left" if side<.0 else "supper@right"
        var x=cx+side*minf(344.,W*.235)
        var hi=hover(dest)
        dot(x,y,34.,UNDER)
        dot(x,y,32.,SUNNY if hi else DINNER)
        arrow(x+1.*side,y,12.4,PINE if hi else PARCH,.0 if side>0. else PI,true)
        register(dest,Rect2(x-38.,y-38.,76.,76.))

func visit_page(t,n,inside):
    if not t.picture.available(t):return
    var label="看画" if inside or t.picture.placed else "走近看"
    var words=label+shortcut("J" if inside else "G","Y")
    var x=W-287. if inside else 447.
    button("supper@showbook",words,x,54.,197.,54.,3 if not inside else 2,"book",n)

func little_train(t):
    var c=t.coach
    var n=21+large/2
    shade(.0,.0,W,123.,Color("102c35b2"),CLEAR)
    icon_button("back","back",53.,53.,28.)
    var status=0
    for lamp in c.lit:
        if lamp:status+=1
    box(96.,26.,203.,54.,DINNER,27,Color("fbd790c2"),1.372,4.)
    brass_flower(125.,53.,16.142,status>0)
    word("头班车",151.,52.,24,PARCH,PEN)
    middle(str(status)+" / 4",258.,52.,n,SUNNY,BOLD)
    icon_button("capture","camera",W-55.,53.,28.,false,"" if touch or pad else "P")
    icon_button("hide","hide",W-126.,53.,28.,false,"" if touch or pad else "H")
    if t.cue>.0:dinertalk(t,54.)
    visit_page(t,n,true)
    var picked=c.cursor
    if not touch and not pad and not c.dragging and over.begins_with(c.CHAIR):picked=int(over.right(1))
    for i in 4:
        var bounds=c.seat_area(t,i)
        register(c.CHAIR+str(i),bounds)
        if picked==i and not (c.unveiling() or c.moving() or hands.hidden or c.solved or c.dragging):
            var height=bounds.position.y-14.
            if not g.prefs.reduced:height+=3.881*sin(now*3.476)
            if c.grasp==i:height-=bounds.size.y*.171
            var px=bounds.get_center().x
            var py=maxf(118.,height)
            if c.grasp==i:
                var j=c.order[i]
                px=g.lens.cam.unproject_position(c.toy.trays[j].global_position).x
            arrow(px,py+3.,13.74,UNDER,PI*.5,true)
            arrow(px,py+1.,11.124,SUNNY,PI*.5,true)
            if not pad and not touch:
                dot(px,py-15.,16.8,SUNNY)
                dot(px,py-15.,14.36,DINNER)
                middle(str(i+1),px,py-16.,19,SUNNY,BOLD)
    register("supper@child",c.seat_area(t,4))
    register("supper@wheel",c.crank_area(t))
    if c.fare.cat and c.fare.cat.watching:register("supper@sixth",c.fare.address(t))
    var y=H-(61. if touch else 53.)
    shade(.0,H-163.,W,163.,CLEAR,Color("122827eb"))
    var hint=""
    var verb="拿起来"
    if c.unveiling():
        verb="下一句"
    elif c.solved:
        verb="回站台"
        if t.cue<=.0:hint="点点木偶，听听那天车上的事。"
        if not touch:hint="左右听故事    X 拧发条" if pad else "数字 1–5 听故事　空格拧发条"
        if c.fare.cat and c.fare.cat.watching:
            hint="点点车头，和新来的小司机打声招呼。"
            if not touch:hint="左右听故事    X 逗纸猫" if pad else "数字 1–5 听故事　6 逗纸猫"
    elif c.moving():pass
    elif c.grasp>=0:
        verb="放回去" if c.grasp==c.cursor else "换座位"
        if c.dragging:hint="松手，两个木偶换座。"
        elif touch:hint="点另一个木偶换座，点原位放回。"
        elif pad:hint="左右选座    A 换座    B 放回"
        else:hint="点木偶或按 1–4 换座，Esc 放回。"
    else:
        hint="拿起木偶听它说话，拖给另一个换座。"
        if not touch:hint="左右选木偶    A 拿起或换座" if pad else "按 1–4 拿木偶，再按另一个号码换座。也可以拖动。"
        if c.flips>0 and t.cue<=.0 and not pad:hint="坐在喜欢的位置，木偶脚下的灯花就会亮。"
    if hint and (g.prefs.hints or c.grasp>=0):
        middle(hint,cx,y,n,IVORY,BOLD,4,UNDER,W-562.)
    if c.solved and not c.unveiling():
        button("supper@return","重新排"+shortcut("R","RB"),145.,y,219.,60.,2,"",n)
    else:
        button("supper@wheel","拧发条"+shortcut("空格","X"),144.,y,216.,60.,2,"",n)
    if not c.moving():
        button("supper@ok",verb+shortcut("E","A"),W-149.,y,223.,62.,3,"",n+1)


func brass_counter(t,left,y):
    var c=t.coach.fare
    var id="supper@total"
    var stamped=c.target>=c.Goal
    var high=stamped or hover(id)
    var paper=Color("ffedb7") if high else Color("f9d491")
    var outline=Color("ffdd83") if high else Color("9e5a23")
    var face=Color("138061") if stamped else Color("143734")
    var w=185.
    # The folded end of a cat-shaped platform ticket turns into two ears.
    for s in [-1.,1.]:
        var a=Vector2(left+26.,y-17.)
        var p=a+Vector2(18.*s,-17.)
        poly([p,a+Vector2(16.*s,13.),a+Vector2(1.*s,3.)],outline)
        poly([p+Vector2(-1.*s,3.),a+Vector2(15.*s,12.),a+Vector2(3.*s,3.)],paper)
    box(left,y-21.,w,46.,paper,10,outline,1.73,5.)
    for s in [-1.,1.]:dot(left+w-29.,y+2.+s*22.,4.,DINNER)
    for j in range(5):dot(left+w-29.,y+float(j-2)*6.7,1.,Color("9e5a23"))
    art("cat",left+26.,y+3.,18.5,face,paper)
    for i in 3:
        var drum=c.wheels[i]
        var fraction=drum-floorf(drum)
        var fold=1.-2.*minf(fraction,1.-fraction)
        var x=left+57.+i*25.
        box(x-11.,y-15.,23.,34.,face,4)
        var a=roundi(drum)
        draw_set_transform(Vector2(x,y+1.),.0,Vector2(1.,.24+.76*fold))
        middle(str(a),.0,.0,24,SUNNY if high else IVORY,BOLD)
        draw_set_transform(Vector2.ZERO)
        line(Vector2(x-11.,y+1.),Vector2(x+12.,y+1.),Color("16535353"),1.019)
    middle("/100",left+136.,y,18,face,BOLD,0,CLEAR,35.)
    middle("袋",left+171.,y,18,face,BOLD)
    register(id,Rect2(left-4.,y-23.,w+8.,54.))
func conduct(trip):
    vouchertop(trip)
    var n=21+large/2
    var span=H-235.
    var report=trip.summary
    var trade=trip.exchange
    var swapping=trade.active()
    shade(.0,H-320.,W,320.,CLEAR,Color("092927f9"))
    for i in 6:
        var actor=trip.people[i].body
        var center=g.lens.cam.unproject_position(actor.position+Vector3.UP*1.07)
        var x=center.x
        var row=trip.picks[i]
        var who="supper@"+str(3*i)
        var pitch=clampf(W*.0673,66.,95.)
        var light=trip.focus==i or hover(who) or trip.offer==i
        var sender=trade.source==i
        var receiver=trade.target==i and not sender
        if sender:light=true
        register(who,Rect2(x-pitch,132.,pitch*2.,span-123.))
        var tag=Tickets.NAMES[i]
        if not touch and not pad:tag=str(i+1)+"  "+tag
        var bg=SUNNY if light else UNDER
        var outline=SUNNY if row>0 else Color("ffe4a587")
        if swapping and (sender or receiver):
            var exchange_name="递出" if sender else "接过"
            if receiver and row>0:exchange_name="交换"
            var ink=DINNER if sender else TURQUOISE
            if trade.choice and trade.choice.refuse==i:
                exchange_name="不收"
                ink=TERRACOTTA
            box(x-36.,span-56.,72.,38.,ink,17,SUNNY,1.71,3.)
            middle(exchange_name,x,span-38.,18+large/2,IVORY,BOLD)
        var width=2.*pitch-9.
        box(x-.5*width,span-18.,width,43.,bg,22,outline,1.52,3)
        var place="山" if i<3 else "港"
        var l=x-.5*width+22.
        dot(l,span+3.,15.66,Color("466639") if i<3 else Color("29607c"))
        middle(place,l,span+3.,17+large/2,IVORY,BOLD)
        middle(tag,x+14.,span+2.,n,PINE if light else IVORY,BOLD,0,CLEAR,width-43.)
        if not swapping and trip.coach.Seats.solved(trip) and trip.coach.Seats.anniversary(trip) and i in trip.coach.Seats.ACTORS:
            brass_flower(x+width*.5-6.,span-17.,11.3,row>0)
        for k in [1,2]:
            var id="supper@"+str(i*3+k)
            var amount=Tickets.quantity(b.day,i,k)
            var w=pitch-7.
            var dx=x+(k-1.5)*pitch
            var hot=hover(id)
            var y=span+63.-(3. if hot or row==k else .0)
            if amount>0:
                var c=TURQUOISE if k==1 else TERRACOTTA
                var bg2=c if row!=k else SUNNY
                var tint=BRASS if hot or row==k else PARCH
                box(dx-w*.5,y-25.,w,50.,bg2,14,tint,2.23 if hot or row==k else 1.16,3)
                biscuit(k,dx-w*.222,y,clampf(.169*w,11.,15.))
                middle(str(amount),dx+.192*w,y,n+3,IVORY if row!=k else PINE,BOLD)
                register(id,Rect2(dx-w*.5-2.,y-29.,w+4.,59.))
            else:
                middle("—",dx,y,n+2,Color("eee6ce9b"),BOLD,4,UNDER)
    if trip.breeze.shown and not swapping:
        var centre=trip.breeze.centre()
        var x=centre.x
        var y=centre.y+97.
        var id="supper@turn"
        var high=hover(id) or trip.breeze.spinning
        var text=("收翅" if trip.breeze.out else "拨风车")+shortcut("V","−")
        var width=maxf(97.,measure(text,n)+24.)
        box(x-width*.5,y-22.,width,43.,SUNNY if high else DINNER,21,SUNNY,1.42,3.)
        middle(text,x,y-2.,n,PINE if high else IVORY,BOLD)
        register(id,Rect2(x-74.,centre.y-76.,148.,198.))
    var msg=trip.Mail.mode(b.day)
    var label="街坊的数字是明早要订的袋数。"
    if not touch:
        label="左右选人　上下发券　X 换券　Y 撤销" if pad else "数字 1–6 换券，也能把票拖到人手里。"
    else:label="拖动上方的券，或点人名下面的袋数。"
    var label_x=cx-68.
    var y=H-69.
    if W<=1231.:button("supper@clear","撤销"+shortcut("Z","Y"),94.,y,136.,56.,2,"",n)
    else:button("supper@camera","都收回"+shortcut("R","RB"),114.,y,186.,53.,2,"",n)
    var available=W-545.
    if not report.ok and report.seats>0:label=report.why[0]
    else:
        if report.seats>0:label="这次只兜风。明早按原先的单子烤。" if trip.replay else "明早订 %d 袋，每凑齐四袋赚一枚贝币。"%report.bags
    var next=("再坐一趟" if trip.replay else "请上车")+shortcut("E","A")
    var enabled=report.ok
    if swapping:
        var first="点一位手里有券的街坊。"
        if trade.source>=0:
            first="%s的%s，递给谁？"%[Tickets.NAMES[trade.source],Tickets.PASS[trade.original]]
        if trade.choice:first=trade.changes(b.day)
        var second=trade.reason()
        if not second:
            if trade.source<0:second="再点一位想接券的街坊。"
            elif trip.drag!=-1:second="松手递券。拖回原处就放回手里。"
            elif touch:second="点接券人，再点一次确认。"
            elif pad:second="左右选人    A 递券    B 放回"
            else:second="左右选人    E 递券    Esc 放回"
        var mark=CORAL if trade.reason() else REDINK
        middle(first,label_x,y-25.,n+1,IVORY,BOLD,3,UNDER,available)
        middle(second,label_x,y+17.,n,mark,BOLD,2,UNDER,available)
        enabled=not trade.choice.is_empty() and not trade.choice.list.is_empty()
        next=("交换" if enabled and trade.choice.b else "递过去") if enabled else "放回去"
        next+=shortcut("E","A")
        if trade.source<0:next="选递券人"
    else:
        middle(msg,label_x,y-25.,n+1,IVORY,BOLD,3,UNDER,available)
        middle(label,label_x,y+17.,n,REDINK,BOLD,2,UNDER,available)
    button("supper@ok",next,W-153.,y,247.,64.,3 if enabled else 2,"",24+large/2)
    if not swapping:
        if trip.cue>.0:dinertalk(trip,117.)
        elif g.prefs.hints:
            if trade.available(trip) and not trip.replay:
                toast_label("把手里的券拖给街坊，看看明早的预订。",cx,121.,n)
            else:toast_label("一份面团做甜卷，两份做杏派。"+("再坐一趟只兜风。" if trip.replay else "数字是客人想订的袋数。"),cx,121.,n)
    else:
        var tally="%d 袋"%report.bags
        if trade.choice and trade.choice.report:tally+="   →   %d 袋"%trade.choice.report.bags
        toast_label(("试排    " if trip.replay else "预订    ")+tally,cx,123.,n+2,true)
    if not swapping and trip.coach.available(trip):
        clockwork_button(trip,n)
    if trade.available(trip):
        var action="放回" if swapping else "递券"
        button("supper@exchange",action+shortcut(("Esc" if swapping else "F"),("B" if swapping else "LB")),W-91.,121.,144.,51.,1 if swapping else 2,"",n)
    if trip.drag!=-1 and trip.moved and trip.start_type>0:
        chip(trip.cursor.x,trip.cursor.y-42.,trip.start_type,139.,55.,Tickets.PASS[trip.start_type],true,n)

func delivery_address(trip,index,x,y,w):
    var who=trip.row[index]
    var t=trip.picks[who] if who>=0 else 0
    var focus=trip.focus==index or hover("supper@"+str(index))
    var shade_text=DINNER
    var served=who>=0 and (trip.given&(1<<who))!=0
    var driving=trip.driver.active()
    var waiting=(trip.service.slot==index and not driving and not trip.service.parking and not served) or index in trip.hopper
    if driving:focus=trip.driver.mark==index
    var bright=served or waiting or focus
    if t==0:
        middle("空座",x,y,21,PALE,BOLD,4,UNDER)
        return
    var text=Tickets.NAMES[who]
    if not pad and not touch:text=str(index+1)+"  "+text
    if waiting:shade_text=TURQUOISE if t==1 else TERRACOTTA
    if served:shade_text=GREEN
    box(x-w*.5,y-28.,w,56.,shade_text,27,SUNNY if bright else Color("fff2b591"),2.4 if bright else 1.5,3)
    if served:art("check",x-w*.5+33.,y,15.,SUNNY)
    else:biscuit(t,x-w*.5+31.,y,15.)
    middle(text,x+15.,y,21+large/2,SUNNY if bright else IVORY,BOLD,0,CLEAR,w-57.)
    if focus and not served and not waiting:star(x,y-36.,8.,SUNNY,now*.76)
    if waiting:
        var id=trip.hopper.find(index)
        var name_tag="送餐中" if id<0 else "接着送" if id==0 else "等一等"
        middle(name_tag,x,y-47.,18+large/2,IVORY,BOLD,3,UNDER)
    register("supper@"+str(index),Rect2(x-w*.5,y-33.,w,66.))
func toy_tracks(t,n):
    var d=t.driver
    if not d.active() and not d.allowed():return
    if not d.active():
        var pos=d.center()
        var shade_text=Color("ffdf94")
        var y=pos.y+56.+4.*cos(now*4.2)
        # An enamel handle under the miniature engine.
        oval(pos.x,y,22.,11.,UNDER)
        line(Vector2(pos.x-11.,y),Vector2(pos.x+11.,y),shade_text,3.14)
        for j in [-1.,1.]:
            line(Vector2(pos.x+j*12.,y),Vector2(pos.x+j*7.,y+4.),shade_text,2.6)
            line(Vector2(pos.x+j*12.,y),Vector2(pos.x+j*7.,y-4.),shade_text,2.6)
        return
    for i in 4:
        if not d.vacant(i):continue
        var p=d.point(t.car.SEATS[i])
        var ok=d.match_seat(i)
        var bright=d.mark==i
        if not ok and not bright:continue
        var border=SUNNY if ok else CORAL
        var size=24. if bright else 19.
        var y=p.y+64.
        line(Vector2(p.x,y-25.),Vector2(p.x,y-34.),border,3.5)
        dot(p.x,y,size+2.31,border)
        dot(p.x,y,size,DINNER)
        if bright and ok:art("check",p.x,y,16.,SUNNY)
        else:biscuit(t.picks[t.row[i]],p.x,y,size*.772)
    var p=d.point(t.service.steering)
    var c=SUNNY if d.match_seat(d.mark) else CORAL if d.mark!=-1 else PARCH
    for j in [-1.,1.]:
        line(p+Vector2(j*9.,-33.),p+Vector2(.0,-23.),UNDER,7.8)
        line(p+Vector2(j*9.,-34.),p+Vector2(.0,-24.),c,4.42)
    var name_tag=Tickets.PASS[t.service.kind].left(2)
    var caption=name_tag+"　·　送到举起"+Tickets.PASS[t.service.kind]+"的人面前"
    if d.mark!=-1:
        var who=t.row[d.mark]
        caption="松手，送给"+Tickets.NAMES[who] if d.match_seat(d.mark) else Tickets.NAMES[who]+"想吃"+Tickets.PASS[t.picks[who]].left(2)+"，再往前找找。"
    toast_label(caption,cx,H-153.,n)
func dining_car():
    var t=g.supper
    if hands.hidden or not t.active():return
    var n=21+large/2
    if t.frozen:
        shade(.0,H-269.,W,269.,CLEAR,Color("142c25fe"))
        toast_label("先下车吗？留着今天的券，下次可以重新试吃。",cx,H-144.,n+1)
        button("supper@abort","回站台"+shortcut("X","X"),cx-146.,H-63.,235.,58.,1,"",n+1)
        button("supper@ok","继续坐车"+shortcut("E","A"),cx+132.,H-63.,255.,63.,3,"",n+2)
        return
    if t.picture.close:
        page_plate(t,n)
        return
    if t.coach.active:
        little_train(t)
        return
    if t.phase=="platform":
        conduct(t)
        return
    if t.phase=="boarding":
        if t.age<3.347:
            shade(.0,H-142.,W,142.,CLEAR,Color("122f298f"))
            middle("纸鸢号   ·   第 7 车厢",cx,H-67.,31,IVORY,SONG,4,UNDER)
        return
    var y=H-61.
    var ride=t.phase=="ride"
    icon_button("back","back",55.,54.,29.)
    var top_text=""
    if ride:
        top_text="收到  %d / %d 袋"%( [t.now,t.summary.bags] )
    elif t.phase=="return":top_text="向风车坡出发"
    elif t.replay:top_text="风铃号   ·   再游"
    else:top_text="明早   ·   %d 袋"%t.now
    toast_label(top_text,209.,54.,n+1,true)
    if not ride:visit_page(t,n,false)
    if t.till>.0 and t.late_seat>=0:
        var i=t.row[t.late_seat]
        var amount=Tickets.quantity(b.day,i,t.picks[i])
        middle("+ %d 袋"%amount,379.,40.+t.till*6.,n+2,SUNNY,BOLD,4,UNDER)
    icon_button("capture","camera",W-53.,54.,29.)
    icon_button("hide","hide",W-124.,54.,29.)
    button("supper@camera","换视角"+shortcut("R","RB"),W-265.,54.,182.,52.,2,"",n)
    if ride:
        if t.view in [0,1] and t.crop<.09:
            for j in 4:
                if t.row[j]<0:continue
                var who=t.people[t.row[j]].body
                var q=t.g.lens.cam.unproject_position(who.position+Vector3.UP*1.021)
                var k=H*.102
                register("supper@"+str(j),Rect2(q.x-k,q.y-1.73*k,2.*k,3.23*k))
        shade(.0,H-166.,W,166.,CLEAR,Color("142c25a3"))
        var f=minf(1.,W/1369.)
        var step=196.*f
        var w=181.*f
        for j in 4:delivery_address(t,j,cx+(j-1.5)*step-6.,y,w)
        button("supper@wave","摇铃"+shortcut("空格","X"),133.*f,y,181.*f,56.,2,"bell",n)
        button("supper@all",("停下连送" if t.all_orders else "依次送"+shortcut("F","Y")),W-137.*f,y,207.*f,59.,3,"",n)
        if t.driver.active() or g.prefs.hints:toy_tracks(t,n)
        if t.driver.active():return
        if t.cue>.0:dinertalk(t,H-167.)
        elif not t.service.guest and t.waiting<=.0 and g.prefs.hints:
            var info="点一点客人，送出一份面包。" if touch else "按客人的号码送餐，也能连点排好先后。"
            if pad:info="左右选客人，按 A 送一份。"
            if t.driver.allowed():
                info="拖小火车到客人面前松开，或点人送餐。" if touch else "拖小火车送餐，或按客人的号码。"
                if pad:info="向左推摇杆开小火车，松手送餐。按 A 可直送。"
            elif t.trip_time>=t.FORWARD:info="车在海湾停一会儿。大家慢慢吃。"
            toast_label(info,cx,H-149.,n)
    else:
        shade(.0,H-143.,W,143.,CLEAR,Color("0b2a2a91"))
        if t.cue>.0:dinertalk(t,H-143.)
        elif t.phase=="portrait" and g.prefs.hints:
            toast_label("再摇一摇铃，请大家往镜头这边看。",cx,H-143.,n)
        var end_text="回站台" if t.phase=="portrait" else "到站" if t.phase=="return" else "到海湾"
        var factor=minf(1.,W/1152.)
        button("supper@wave","摇铃"+shortcut("空格","X"),cx-375.*factor,y,207.*factor,58.,2,"bell",n)
        button("supper@pin","留合影"+shortcut("Q","R3"),cx-149.*factor,y,216.*factor,58.,2,"camera",n)
        button("supper@book","看订单"+shortcut("B","LB"),cx+91.*factor,y,226.*factor,60.,1,"book",n)
        button("supper@ok",end_text+shortcut("E","A"),cx+348.*factor,y,228.*factor,62.,3,"",n+1)

func receipt_cell(x,y,index,k,picked):
    var price=Tickets.quantity(g.supper.note.day,index,k)
    var active=k==picked
    var cmd="orderbook@"+str(index*3+k)
    var c=TURQUOISE if k==1 else TERRACOTTA
    if k==0:c=MUD
    if not price and k:
        middle("—",x,y,21,MUD)
        return
    var tint=c if active else Color("efe0ba") if hover(cmd) else Color("faefd0")
    box(x-39.,y-21.,78.,42.,tint,12,c if active or hover(cmd) else LINE,1.31)
    middle("不请" if not k else str(price),x,y,(19 if k==0 else 23)+large/2,IVORY if active else PINE)
    register(cmd,Rect2(x-41.,y-25.,82.,50.))
func receipt_stats(day,q):
    var d=Tickets.rules(day)
    var x=cx+48.
    var y=cy-144.
    var n=20+large/2
    var detail=g.supper.note.detail
    if detail:
        word("发给这位，就记 1。没给，就记 0。",x,y,n,PINE,BOLD)
        word("每人只能选一列，横杠表示不能选。",x,y+31.,n,MUD,REG)
        word("把每列选中的人数相加，得卷数和派数。",x,y+64.,n,MUD,REG)
        word("袋数 = 各格订量分别乘 0 或 1，再相加。",x,y+97.,n,INK,BOLD)
        var lines=[
            "卷数 + 派数 ≤ 4　　共约了 %d 人"%q.seats,
            "卷数 + 2 × 派数 ≤ %d　　用了 %d 份"%[d[0],q.used],
            "卷数 ≤ %d　　派数 ≤ %d"%[d[1],d[2]],
            "山坡 ≥ 1 人　　港口 ≥ 1 人"]
        if d[3]:lines.append("2 × "+("港口" if d[3]>0 else "山坡")+"人数 ≥ 全部乘客人数")
        if d[4]:lines.append("阿浦的两列之和 ≤ 阿穗的两列之和")
        for i in lines.size():word(lines[i],x,y+151.+i*34.,n,GREEN,REG)
        return
    var block=g.supper.note.census
    word("有多少人上车，最多能订几袋？",x,y,n+2,INK,SONG)
    for i in range(2,5):
        var dy=y+48.+(i-2)*42.
        var bags=block.by_size[i]
        var cap=float(bags)/block.top
        var c=RUST if q.seats==i else PINE
        word("%d 人"%i,x,dy,n,c)
        box(x+62.,dy-10.,314.,21.,PALE,10)
        box(x+62.,dy-10.,314.*cap,21.,SCARLET if q.seats==i else MINT,10)
        word("%d 袋"%bags,x+396.,dy,n,c)
    var best=block.choices.size()
    var line_1="共有 %d 种发车名单，能订到 %d 袋的有 %d 种。"%[block.all.size(),block.top,best]
    word(line_1,x,y+187.,n,MUD,REG,LEFT,0,CLEAR,488.)
    var reason=""
    if q.ok:
        if block.by_size[3]>block.by_size[4]:
            reason="三位客人能订得更多。两份杏派已经要用\n四份面团，坐满反倒只能发出一张杏派券。"
        elif q.bags==block.top:
            reason="把每个人来或不来、选哪种都试过一遍。\n这张名单合规，袋数也到了最多。"
        elif q.bags<block.by_size[q.seats]:
            reason="同样是 %d 个人，还能多订 %d 袋。\n试着把券换给另一家，看看空下哪张椅子。"%[q.seats,block.by_size[q.seats]-q.bags]
        else:reason="在这个人数下，袋数已经到了最多。\n试着改变乘车人数，看看还差多少。"
        for i in 2:word(reason.get_slice("\n",i),x,y+247.+35.*i,n,GREEN,REG,LEFT,0,CLEAR,485.)
    else:
        for i in mini(3,q.why.size()):word(q.why[i],x,y+237.+34.*i,n,RUST,REG,LEFT,0,CLEAR,488.)
func receipts():
    var d=g.supper.note
    var report=d.forecast
    if d.base.is_empty():return
    leaf(1148.,706.)
    var y=cy-301.
    var x=cx-515.
    var n=21+large/2
    art("book",x+12.,y,23.,PINE,HONEY)
    word("明早的订单" if d.day==b.day else "餐车的订单",x+54.,y,34,PINE,PEN)
    word("第 %d 天    ·    %s"%( [d.day,b.FAIRS[Tickets.day_index(d.day)][0]] ),x+264.,y,22+large/2,RUST,SONG)
    var cash="订单入账   %d 枚"%d.credit if d.day<b.day else "明早入账   %d 枚"%d.credit
    if g.supper.active() and g.supper.replay:cash="兜风不再记账"
    word(cash,cx+48.,y,n,GREEN,BOLD)
    word("每四袋赚一枚，余数顺延",cx+254.,y,18+large/2,MUD,REG)
    line(Vector2(cx-531.,y+42.),Vector2(cx+531.,y+42.),LINE,1.7)
    shade(cx-11.,y+42.,12.,566.,Color("e0c98300"),Color("caad6c38"),true)
    shade(cx,y+42.,11.,566.,Color("ba944025"),Color("e0c98300"),true)
    word("发券试算",x,y+83.,27,INK,SONG)
    word("改动不会影响实际订单",x+152.,y+86.,19+large/2,MUD,REG)
    for k in 3:
        var dx=x+228.+102.*k
        if k:biscuit(k,dx-28.,cy-159.,13.6)
        middle(["不请","甜卷","杏派"][k],dx+(14. if k else .0),cy-159.,n-1,PINE)
    for j in 6:
        var dy=cy-106.+j*54.
        var current=d.index==j
        if current:box(x-18.,dy-25.,173.,50.,PALE,18)
        word(str(j+1),x-4.,dy,n,RUST if current else MUD)
        word(Tickets.NAMES[j],x+24.,dy,n,PINE)
        word("山坡" if j<3 else "港口",x+104.,dy,n-3,GREEN if j<3 else BLUE)
        for k in 3:receipt_cell(x+228.+102.*k,dy,j,k,d.show[j])
        if d.show[j]!=d.base[j]:star(x+490.,dy,7.,HONEY)
    var sums=Tickets.rules(d.day)
    word("椅子 %d/4   面团 %d/%d   甜卷 %d/%d   杏派 %d/%d"%[report.seats,report.used,sums[0],report.rolls,sums[1],report.tarts,sums[2]],x,cy+225.,n-1,PINE if report.ok else RUST,BOLD,LEFT,0,CLEAR,489.)
    word("实订  %d 袋"%d.paid.bags,cx+48.,cy-215.,25+large/2,PINE)
    var title="试算  %d 袋"%report.bags if report.ok else "尚不能发车"
    word(title,cx+282.,cy-215.,25+large/2,RUST)
    receipt_stats(d.day,report)
    button("orderbook@clear","还原"+shortcut("R","RB"),cx-423.,cy+293.,183.,54.,1,"",n)
    var pick="看最高" if d.better<0 or d.census.choices.size()==1 else "同样多"
    button("orderbook@best",pick+shortcut("F","Y"),cx-186.,cy+293.,227.,55.,3,"",n)
    button("orderbook@chart",("看比较" if d.detail else "零一模型")+shortcut("H","X"),cx+137.,cy+293.,234.,55.,1,"",n)
    button("back","合上"+shortcut("Esc","B"),cx+421.,cy+293.,194.,56.,0,"",n)
