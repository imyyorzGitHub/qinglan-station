extends "res://ui/letterbook.gd"
const Book=preload("res://systems/bakery.gd")
const Offer=preload("res://systems/offer.gd")
const Tale=preload("res://systems/tale.gd")
const ALBUM=["res://assets/souvenirs/sea.jpg","res://assets/souvenirs/pond.jpg","res://assets/souvenirs/wind.jpg"]
const CLUES=["在灯塔眺望海面","循着叫声去鸭塘","借风升到屋顶上"]
var b
var q
var candidate=Vector2i(-1,-1)
var compare=false
var ticket=0
var sample_mask=0
var sample_top=false
var flutter=-1
var hop=.0
var last_id=""
var index_page=0
var postcards={}
func photograph(i):
    if not i in postcards: postcards[i]=load(ALBUM[i])
    return postcards[i]
func field_label(x,y,w,label,small=""):
    word(label,x,y,31,PINE,SONG)
    if small!="": word(small,x+w,y+1.,19,MUD,REG,RIGHT)
    line(Vector2(x,y+31.),Vector2(x+w,y+31.),LINE,1.6)
    dot(x+w,y+31.,3.,LINE)
func leaf(w,h,cream=CARD):
    var x=cx-w*.5
    var y=cy-h*.5
    box(x-8.,y+3.,w+16.,h+13.,Color("865035"),26,DARK,4,21)
    box(x-4.,y+8.,w+8.,h+1.,Color("d9b378"),20,PARCH,2)
    box(x,y,w,h,cream,22,Color("fffbef"),3)
    box(x+11.,y+11.,w-22.,h-22.,CLEAR,16,LINE,2)
    icon_button("back","close",x+w-28.,y+26.,25.,true)
func small_price(name1,num,total,rate,x,y):
    word(name1,x,y,22+large,INK,BOLD)
    word("×  %d"%num,x+101.,y,22+large,MUD)
    word("每个 %d 枚"%rate,x+204.,y,20+large,MUD,REG)
    word("%d 枚"%total,x+424.,y,24+large,PINE,BOLD,RIGHT)
func day_book():
    var x=cx-495.
    var y=cy-193.
    var z=cx+53.
    field_label(x,y,432.,"今天的烤盘","第 %d 天"%b.day)
    var x1=b.tray.count(Book.PIE)
    var x2=b.tray.count(Book.ROLL)
    var note="还没开炉"
    if b.phase==Book.WAIT and not b.tray.is_empty(): note="正在揉面"
    if b.phase==Book.PACKED: note="装好烤盘"
    if b.phase==Book.BAKED: note="刚出炉"
    if b.phase==Book.OPEN: note="卖出 %d 份"%b.sold.size()
    if b.phase==Book.CLOSED: note="已经售罄"
    small_price("杏派",x1,b.price(0)*x1,b.price(0),x,y+73.)
    small_price("甜卷",x2,b.price(1)*x2,b.price(1),x,y+121.)
    line(Vector2(x,y+157.),Vector2(x+427.,y+157.),LINE,1.)
    var status="今日收入" if b.phase==Book.CLOSED else "全部卖完"
    word(status,x,y+194.,22+large,INK)
    word(note,x+144.,y+193.,19,MUD,REG)
    word("%d  枚"%b.projected(),x+423.,y+191.,31,RUST,SONG,RIGHT)
    var on=Mailbag.date(b)
    var code=Mailbag.pending(b,on)
    if not code and on!=b.day:
        on=b.day
        code=Mailbag.pending(b)
    if code:
        var text1=("明日约好" if on>b.day else "今日预订")+"   "+Mailbag.TERMS[code-1]
        postage(code-1,x+19.,y+237.,35.,1.,-.148,false)
        word(text1,x+51.,y+236.,19+large/2,PINE)
        button("page@3","邮票册",x+375.,y+237.,108.,38.,1,"",18+large/2)
    field_label(x,y+277.,432.,"手边的东西")
    var bag=[["dough","面团",b.dough()],["fruit","杏子",b.fruit()],["coin","贝币",b.tender],["shell","陶贝",b.earned]]
    for j in 4:
        var xx=x+26.+j*115.
        art(bag[j][0],xx,y+360.,21.)
        word(str(bag[j][2]),xx+25.,y+358.,24,INK)
        word(bag[j][1],xx-20.,y+402.,19+large/2,MUD,REG)
    var initial=b.phase==Book.WAIT and b.tray.is_empty()
    if b.honey and b.phase==Book.CLOSED:
        var key="" if touch or pad else "  F"
        var gifts=b.Nectar.petals(b.day,b.poured)
        button("honeybook","花蜜小账  ·  收到 %d 朵绣花"%gifts+key,x+213.,y+471.,416.,53.,3,"",20+large/2)
    elif b.honey or b.morning_jar or b.rosettes:
        var msg=("明早的蜜" if b.phase==Book.CLOSED else "花蜜")+"   %d 勺     ·     绣花共 %d 朵"%[b.Nectar.jars(b.Nectar.budget(b)),b.rosettes]
        word(msg,x,y+468.,20+large/2,GREEN)
    else:
        word("备齐后有 4 份面团、6 颗杏子。" if initial else "这里记的是烤盘之外的余量。",x,y+468.,20+large/2,GREEN,REG)
    var n=b.letters.size()
    var read_key="" if touch or not n else ("Y  读信    ·    " if pad else "P  读信    ·    ")
    field_label(z,y,439.,"晴岚来信",read_key+"%d 封"%n)
    if n==0:
        art("mail",z+33.,y+94.,28.,RUST,PARCH)
        word("摆一个红邮筒",z+83.,y+79.,23+large,INK)
        word("街坊们就能写信给你。",z+83.,y+115.,20+large,MUD,REG)
    var offset=4*int(g.memo/4) if n>5 else 0
    for j in range(offset,mini(n,offset+(4 if n>5 else 5))):
        var l=Tale.MAIL[int(b.letters[j])]
        var row=y+61.+(j-offset)*46.
        var key="read@"+str(j)
        if hover(key): box(z-5.,row-21.,451.,42.,PALE,12)
        art("mail",z+16.,row,15.,RUST,PARCH)
        word(l[0],z+46.,row,20+large/2,GREEN)
        word(l[1],z+148.,row,20+large/2,INK,REG)
        arrow(z+426.,row,7.,RUST)
        register(key,Rect2(z-8.,row-22.,457.,44.))
    if n>5:
        button("stack",("更早的来信" if offset+4<n else "最近的来信")+"   %d / %d"%[offset/4+1,ceili(n/4.)],z+221.,y+252.,429.,45.,1,"mail",19)
    var next=y+320. if n>3 else y+261.
    field_label(z,next,439.,"出门的日子")
    if b.departures:
        var length=0
        for i in 5:
            if b.departures&(1<<i): length+=1
        button("tickets","小站车票   %d / 5"%length,z+338.,next-2.,206.,45.,1,"",19+large/2)
    word("走了 %d 步    ·    最远飞过 %.1f 米"%[b.steps,b.best_flight],z,next+71.,20+large/2,INK)
    word("布置 %d 件   ·   找到 %d 张明信片"%[b.purchases.size(),b.views.size()],z,next+112.,20+large/2,INK)
    if b.day>1:
        var cash=b.earnings
        for slot in b.sold:cash+=b.price(b.tray[slot])
        if b.island_income or b.bags:
            var ledger="面包 %d    轮渡 %d    餐车 %d 枚"%[cash,b.island_income,b.Vouchers.paid(b.bags)]
            word(ledger,z,next+153.,20+large/2,RUST,BOLD,LEFT,0,CLEAR,447.)
        else:word("历次开店共收入 %d 枚贝币"%cash,z,next+153.,21+large/2,RUST,BOLD)
    else:
        var end="风铃又响了，船长回家了。" if b.home else "正等着妈妈的船靠岸。"
        word(end,z,next+153.,21+large/2,RUST,BOLD)
    if n<=3 and b.day==1:
        word("点开「试配方」，可以在纸上试另一盘。",z,y+475.,19+large/2,MUD,REG)
func select_mix(num):
    if num==-1: candidate=Vector2i(-1,-1)
    else: candidate=Vector2i(num%10,num/10)
    g.sound.play("pat",-8.1,1.23)
func choice():
    return Vector2i(b.tray.count(0),b.tray.count(1)) if candidate.x<0 else candidate
func sketchbook():
    # 13 integer choices inside a polygon of continuous choices.
    var x=cx-494.
    var y=cy-199.
    var right=cx+54.
    var test=choice()
    var a=test.x
    var d=test.y
    var money=a*b.price(0)+d*b.price(1)
    var okay=a+d<=4 and 2*a+d<=6
    var optimum=b.frontier()
    var code=Mailbag.pending(b)
    var info=Mailbag.bound(b) if code else {}
    var wishes=not code or Mailbag.met(code,a,d)
    if code:optimum=[info.best,info.ways]
    field_label(x,y,426.,"我想试的一炉",("阿浦   "+Mailbag.TERMS[code-1]) if code else "点图上的圆点试配方")
    var base=Vector2(x+55.,y+378.)
    var dx=66.
    var dy=47.
    var c1=Color("388797")
    var c2=Color("ca642f")
    var col=Color("f6dfc0") if code else Color("d3e7bc")
    poly([base,base+Vector2(3.*dx,.0),base+Vector2(2.*dx,-2.*dy),base+Vector2(0.,-4.*dy)],col)
    if code:post_region(code,base,dx,dy)
    for i in 7:
        line(base-Vector2(.0,i*dy),base+Vector2(4.35*dx,-i*dy),Color("d5cfab"),1.)
        word(str(i),base.x-23.,base.y-dy*i-1.,18,MUD,REG,RIGHT)
    for i in 5:
        line(base+Vector2(dx*i,.0),base+Vector2(dx*i,-6.*dy),Color("d5cfab"),1.)
        middle(str(i),base.x+dx*i,base.y+23.,18,MUD,REG)
    line(base,base+Vector2(4.76*dx,.0),INK,2.)
    line(base,base-Vector2(.0,6.56*dy),INK,2.)
    arrow(base.x+dx*4.72,base.y,6.,INK,.0,true)
    arrow(base.x,base.y-dy*6.54,6.,INK,-PI*.5,true)
    word("杏派 x",base.x+dx*4.91,base.y,18,INK,BOLD)
    word("甜卷 y",base.x+14.,base.y-6.45*dy,18,INK,BOLD)
    line(base+Vector2(.0,-4.*dy),base+Vector2(4.*dx,.0),c1,4.)
    line(base+Vector2(.0,-6.*dy),base+Vector2(3.*dx,.0),c2,4.)
    if okay and money>0:
        var m1=b.price(0)
        var m2=b.price(1)
        var start=Vector2(.0,-float(money)/m2)
        var end=Vector2(float(money)/m1,.0)
        if end.x>4.36: end=Vector2(4.36,-(money-4.36*m1)/m2)
        if start.y< -6.: start=Vector2(float(money-6.*m2)/m1,-6.)
        draw_dashed_line(base+start*Vector2(dx,dy),base+end*Vector2(dx,dy),Color("73538b"),2.5,7.,true,true)
    for i in 5:
        for j in 7:
            var p=base+Vector2(dx*i,-dy*j)
            var possible=i+j<=4 and 2*i+j<=6
            var k="try@"+str(i+j*10)
            var active=hover(k) or Vector2i(i,j)==test
            var color=GREEN if possible else Color("cbbba3")
            if code and possible and not Mailbag.met(code,i,j):color=Color("bd845d")
            dot(p.x,p.y,8.8 if possible else 5.3,CARD)
            dot(p.x,p.y,7.4 if possible else 4.1,color)
            var star_here=compare and optimum[1].has(Vector2i(i,j))
            if active:
                dot(p.x,p.y,17. if star_here else 13.,IVORY,5.4)
                dot(p.x,p.y,17. if star_here else 13.,PINE if possible and (not code or Mailbag.met(code,i,j)) else RUST,2.64)
            if star_here:
                dot(p.x,p.y,12.,RUST)
                star(p.x,p.y,9.,SUNNY)
            register(k,Rect2(p-Vector2(24.,22.),Vector2(48.,44.)))
    word("面团    x + y ≤ 4",x+2.,y+448.,20+large/2,c1)
    word("杏子    2x + y ≤ 6",x+219.,y+448.,20+large/2,c2)
    if code:
        word("预订    "+MATH_NOTE[code-1],x+2.,y+496.,20+large/2,GREEN)
        word("绿点能守约",x+435.,y+496.,19+large/2,GREEN,BOLD,RIGHT)
    else:word("绿色范围里只做完整的点心，x、y 取非负整数。",x,y+496.,18+large/2,MUD,REG,LEFT,0,UNDER,437.)
    field_label(right,y,436.,b.fair()[0],"在手记里试配方，不动厨房的原料")
    word("杏派  %d  个"%a,right,y+77.,26+large,PINE,SONG)
    word("甜卷  %d  个"%d,right+233.,y+77.,26+large,PINE,SONG)
    for j in 2:
        var used=a+d if j==0 else 2*a+d
        var capacity=4 if j==0 else 6
        var py=y+137.+j*55.
        var count=maxi(used,capacity)
        var width1=minf(26.,179./count)
        word("面团" if j==0 else "杏子",right,py,21+large,INK)
        for i in count:
            var px=right+71.+i*width1
            var c=c1 if j==0 else c2
            if i>=used: c=PALE
            if i>=capacity: c=SCARLET
            box(px,py-13.,width1-4.,26.,c,3)
            if i>=capacity: line(Vector2(px+1.,py+8.),Vector2(px+width1-4.,py-8.),IVORY,1.4)
        var left=capacity-used
        var t1="剩 %d"%left if left>=0 else "差 %d"%(-left)
        word("用 %d，%s"%[used,t1],right+435.,py,20+large/2,INK if left>=0 else RUST,BOLD,RIGHT)
    var z="收入   %dx + %dy = %d 枚"%[b.price(0),b.price(1),money] if okay else "这盘做不了，原料不够。"
    spray(right-3.,y+232.,437.,59.,Color("dce8c8") if okay else Color("f5dfc2"))
    middle(z,right+211.,y+260.,23+large/2,GREEN if okay else RUST,BOLD)
    var words="图上每个点都是一种主意。试试换掉一个点心，看看还剩什么，能多卖多少。"
    if not okay: words="淡色的点超出了至少一种原料。纸上可以画，真要烤就得把其中几只拿下来。"
    elif code:
        if compare:words=two_prices(b,test,info,money)
        elif not wishes:words="原料够，预订还没凑齐。试试绿色的点，哪一种能照顾到阿浦，收入也高？"
        else:words="阿浦的点心够了。再给过路的客人做一些，试试看怎样既能守约，又能多卖几枚。"
    elif compare:
        var opposite=optimum[1].size()
        var combo=optimum[1][0]
        var day=posmod(b.day-1,5)
        if b.departures & (1<<day):
            var t=Offer.record(Book.FAIRS,day)
            words="小站的车票上，面团 %s 枚，杏子 %s 枚。全卖给车站得 %s 枚。做成面包也卖不过这个价。"%[Offer.price(t.flour),Offer.price(t.fruit),Offer.price(t.cost)]
            if opposite>1: words+="图里有 %d 颗星能达到。"%opposite
        elif b.day%5==1:
            words="每份面团和每颗杏子都按 1 枚算，原料最多值 4 + 6 = 10 枚。两派两卷刚好用尽两样，十枚就封顶了。"
        elif opposite>1:
            words="今天有 %d 种配法都能卖 %d 枚。图里的星号就是它们。看，最好的配法也可以不止一种。"%[opposite,optimum[0]]
        else:
            words="今天最高收入是 %d 枚。做 %d 个派、%d 个卷就能达到。明天牌价变了，再来试试。"%[optimum[0],combo.x,combo.y]
    elif a==3 and d==0 and b.day==1: words="单价最高的杏派，三只就把杏子用光了。要是拆掉一只派，手里够做几个卷？"
    elif d==4 and b.day==1: words="四个面团都分完了，篮底还有两颗杏子。能把几个甜卷换成派呢？"
    elif okay and money==optimum[0]: words="这份配法已经到顶了。点下面的「看上限」，看看还有没有别的配法能拿到同样的收入。"
    para(words,right,y+332.,427.,20+large/2,INK,REG,31.)
    button("try@-1","回到我的烤盘",right+99.,y+487.,207.,52.,1,"",20+large/2)
    var reveal=("藏起上限" if compare else "看上限")+("" if touch else "   X")
    button("compare",reveal,right+334.,y+487.,189.,52.,0,"",20+large/2)
func album():
    field_label(cx-504.,cy-194.,1008.,"风景明信片","收集 %d / 3"%b.views.size())
    for j in 3:
        var x=cx+(j-1)*345.
        var y=cy+14.
        var active=j in b.views
        var c=Color("ffedbc") if hover("card@"+str(j)) else IVORY
        box(x-158.,y-123.,316.,251.,c,7,LINE,2,6)
        var rect=Rect2(x-144.,y-109.,288.,162.)
        if active: draw_texture_rect(photograph(j),rect,false)
        else:
            box(rect.position.x,rect.position.y,288.,162.,PALE,5)
            art(["bell","sprout","wind"][j],x,y-37.,35.,LINE)
        middle(Tale.LABELS[j] if active else "尚未寄出",x,y+88.,23+large/2,PINE if active else MUD,SONG)
        if active: register("card@"+str(j),Rect2(x-159.,y-124.,318.,251.))
        middle("翻到背面" if active else CLUES[j],x,y+175.,21+large/2,RUST if active else MUD)
    if b.cellar.size()==7:
        art("wind",cx-411.,cy+271.,26.,GREEN)
        var ticket_name="柠檬伞" if b.wing else "雏菊晴空伞" if b.ocean else "红白伞"
        word("穿过海风   ·   "+ticket_name,cx-367.,cy+272.,22+large/2,PINE)
        if b.wind_mail()==3:
            button("sail","换红白伞" if b.ocean else "换雏菊伞",cx+84.,cy+270.,191.,56.,1,"",21+large/2)
        else:
            word("风里的信   %d / 3"%b.wind_mail(),cx+4.,cy+272.,20+large/2,MUD)
        button("peel","收起柠檬伞" if b.wing else "换上柠檬伞",cx+323.,cy+270.,226.,61.,0,"",22+large/2)
    elif b.wind_mail()==3:
        art("wind",cx-382.,cy+271.,26.,GREEN)
        word("风里的信　3 / 3",cx-336.,cy+271.,23+large/2,PINE)
        button("sail","换上红白伞" if b.ocean else "换上雏菊晴空伞",cx+202.,cy+270.,334.,63.,0,"",23)
    else:
        var txt="风里的信　%d / 3　　借一股上升气流，飞到屋顶找找看。"%b.wind_mail()
        if not b.delivered: txt="走到岛上的不同地方，会有值得记下的风景。"
        middle(txt,cx,cy+272.,22+large/2,GREEN,REG)
func journal():
    leaf(1148.,706.)
    var y=cy-299.
    art("book",cx-484.,y,24.,PINE,HONEY)
    word("小满手记",cx-438.,y-2.,35,PINE,PEN)
    if b.breakfast:
        if b.dining:button("banquet","座次"+("" if touch or pad else " L"),cx-235.,y,97.,42.,1,"",18+large/2)
        button("breakfast","餐车"+("" if touch or pad else " J"),cx+393.,y,91.,42.,1,"",18+large/2)
    elif b.dining:button("banquet","座次"+("" if touch or pad else " L"),cx-254.,y,102.,42.,1,"",18+large/2)
    if b.last_run:
        var xo=493. if b.breakfast else 463.
        button("freightbook","装船"+("" if touch or pad else " O"),cx+xo,y,95. if b.breakfast else 114.,43.,1,"",18+large/2)
    var amount=4 if b.home else 3
    for j in amount:
        var px=cx-93.+j*(172. if b.breakfast else 208.)
        if amount==4:px=cx-116.+j*128.
        var id="page@"+str(j)
        var active=g.page==j
        var label=["日常","试配方","明信片","邮票册"][j]
        var size1=121. if amount==4 else 164.
        if active:spray(px-size1*.5,y-21.,size1,45.,GREEN)
        middle(label,px,y-1.,23+large,IVORY if active else RUST if hover(id) else MUD)
        register(id,Rect2(px-size1*.5,y-27.,size1,54.))
    line(Vector2(cx-538.,y+46.),Vector2(cx+538.,y+46.),LINE,1.7)
    if g.page!=2:
        shade(cx-13.,cy-245.,13.,564.,Color("e0c98300"),Color("caad6c38"),true)
        shade(cx,cy-245.,13.,564.,Color("ba944025"),Color("e0c98300"),true)
        line(Vector2(cx,cy-245.),Vector2(cx,cy+318.),Color("d5b57b"),1.45)
    match g.page:
        0: day_book()
        1: sketchbook()
        2: album()
        3: air_album()
func air_album():
    var x=cx-495.
    var y=cy-193.
    var z=cx+53.
    var k=postage_index
    var date=b.postmarks[k]
    var on=Mailbag.date(b)
    field_label(x,y,433.,"南风邮局","已盖戳   %d  /  4"%Mailbag.count(b))
    postmark_grid(b,x,y)
    var label=Mailbag.NAMES[k]
    var delivered="第 %d 天"%date if date else "还没有邮戳"
    field_label(z,y,439.,label,delivered)
    for j in 6:
        line(Vector2(z,y+113.+j*45.),Vector2(z+438.,y+113.+j*45.),Color("dccd9c96"),1.3)
    if date:
        var lines1=("小满，\n"+Mailbag.REPLIES[k]).split("\n")
        for j in lines1.size():word(lines1[j],z+(23. if j else .0),y+91.+45.*j,28+large/2,INK,PEN,LEFT,0,UNDER,421.)
        word("阿浦",z+419.,y+315.,33,RUST,PEN,RIGHT)
        cancellation(z+297.,y+315.,37.,date)
    else:
        var text1="白糖是一只信鸽。去面包房门口的路牌，托它给阿浦捎封信吧。\n把红邮筒放在花旁边，它也会来院里找你。"
        if b.first_letter:text1="这枚邮票还空着。写信时选「"+label+"」，答应给街坊"+Mailbag.LITTLE[k]+"。\n做完约好的点心，再卖完这一炉，阿浦就会捎来回信。"
        if Mailbag.pending(b,on)==k+1:text1="我答应给阿浦"+Mailbag.LITTLE[k]+"。先把他们那份留起来。\n烤好后，可以在窗口等客人，或是把长桌搬到树下。"
        para(text1,z,y+65.,439.,22+large/2,INK,REG,45.)
    if b.windmarks[k]:
        var where=preload("res://systems/south_wind.gd").PLACES[k]
        wingpin(z+19.,y+319.,20.)
        word("第 %d 天 · %s的风"%[b.windmarks[k],where],z+51.,y+319.,18,GREEN,BOLD,LEFT,0,UNDER,202.)
    elif not date:
        word("跟燕子捎一阵风，就能别上燕子徽章。",z,y+316.,20,GREEN,REG,LEFT,0,UNDER,433.)
    var title=Mailbag.TERMS[k]
    word("预订",z,y+389.,22+large/2,MUD)
    word(title,z+83.,y+389.,22+large/2,PINE)
    var code=Mailbag.pending(b,on)
    if code:
        var status="明天" if on>b.day else "今天"
        word(status+"   ·   "+Mailbag.NAMES[code-1],z,y+460.,20+large/2,GREEN)
        if on==b.day:button("page@1","试配方",z+340.,y+463.,163.,52.,0,"",20+large/2)
        else:word(Mailbag.TERMS[code-1],z+435.,y+460.,20+large/2,PINE,BOLD,RIGHT)
    else:word("写信选票，开店赴约。",z,y+466.,21+large/2,RUST,SONG)
func one_letter():
    var ix=clampi(g.memo,0,maxi(0,b.letters.size()-1))
    if b.letters.is_empty(): return
    var content=Tale.MAIL[int(b.letters[ix])]
    leaf(838.,584.)
    var x=cx-331.
    word(content[1],x,cy-196.,38,PINE,PEN)
    for j in 7:
        var y=cy-94.+44*j
        line(Vector2(x-7.,y),Vector2(cx+342.,y),Color("dccd9c96"),1.3)
    para(content[2],x,cy-121.,661.,25+large,INK,REG,44.)
    word(content[0],cx+314.,cy+153.,33,RUST,PEN,RIGHT)
    if g.moments.can_read():
        var key="" if touch else ("  Y" if pad else "  P")
        button("stamp_view","看邮票"+key,cx+248.,cy-206.,201.,56.,2,"camera",21+large/2)
    elif int(b.letters[ix]) in [5,6,7]:
        word("到街上看邮票",cx+328.,cy-203.,20+large/2,GREEN,REG,RIGHT)
    else:art("mail",cx+321.,cy-207.,29.,RUST,IVORY)
    middle("第 %d 封  /  %d"%( [ix+1,b.letters.size()] ),cx,cy+222.,19,MUD)
    if b.letters.size()>1:
        button("mail@-1","上一封",cx-228.,cy+217.,149.,49.,1,"",20)
        button("mail@1","下一封",cx+228.,cy+217.,149.,49.,1,"",20)
func postcard():
    leaf(1106.,622.)
    var picture=Rect2(cx-500.,cy-208.,596.,335.)
    draw_texture_rect(photograph(g.card),picture,false)
    var sx=cx+153.
    line(Vector2(sx-29.,cy-252.),Vector2(sx-29.,cy+243.),LINE,2.)
    var title=Tale.LABELS[g.card]
    word("从 晴 岚 岛 寄 出",sx,cy-193.,21,PINE,SONG)
    draw_set_transform(Vector2(cx+426.,cy-184.),-.136,Vector2.ONE)
    dot(0.,0.,52.,RUST,3.)
    dot(0.,0.,45.,RUST,1.5)
    art("bell",0.,-7.,22.,RUST,CARD)
    middle("晴 岚",.0,24.,14,RUST)
    canvas_reset()
    for j in 5: line(Vector2(sx,cy-53.+j*44.),Vector2(cx+472.,cy-53.+j*44.),LINE,1.)
    para(Tale.VIEW_LINES[g.card],sx,cy-78.,314.,24+large/2,INK,SONG,44.)
    word("小满",cx+459.,cy+185.,36,PINE,PEN,RIGHT)
    middle(title,cx-204.,cy+192.,39,GREEN,PEN)
    if b.views.size()>1:
        icon_button("turn@-1","back",cx-467.,cy+195.,24.,true)
        button("turn@1","下一张",cx+22.,cy+195.,117.,45.,1,"",19)

func paper_train(x,y):
    var tyre=Color("243d44")
    var rail=Color("b98b51")
    for j in 22:
        box(x-170.+j*16.,y+45.,12.,9.,rail,1)
    box(x-172.,y+38.,356.,5.,DARK,2)
    box(x-30.,y-64.,72.,91.,PINE,5)
    box(x-38.,y-73.,87.,16.,RUST,4)
    box(x-18.,y-49.,23.,36.,SUNNY,3)
    box(x+14.,y-49.,19.,36.,SUNNY,3)
    box(x+38.,y-33.,79.,57.,BLUE,11)
    box(x+86.,y-64.,16.,32.,tyre,3)
    box(x+78.,y-70.,32.,11.,tyre,3)
    for j in 3:
        box(x+49.+j*24.,y-32.,6.,52.,HONEY,3)
    box(x+105.,y-21.,21.,28.,tyre,4)
    dot(x+128.,y-13.,9.,SUNNY)
    box(x-36.,y+11.,176.,16.,RUST,4)
    box(x-125.,y+12.,94.,9.,RUST,4)
    box(x-150.,y-12.,101.,34.,LEAF,4)
    art("fruit",x-120.,y-21.,18.)
    art("dough",x-82.,y-21.,19.)
    box(x-156.,y-16.,113.,8.,RUST,4)
    for pos in [-132.,-73.,-11.,41.,93.]:
        dot(x+pos,y+22.,18.2,tyre)
        dot(x+pos,y+22.,13.,RUST)
        dot(x+pos,y+22.,7.,SUNNY)
    for j in range(7):
        var u=fposmod(now*.41+j*.157,1.)
        dot(x+94.-156.*u,y-82.-32.*u-4.*sin(u*5.381),(.74+.322*sin(j))*(5.+13.*u),colour(Color("fff9e6"),sin(PI*u)))
func tickets():
    var v=Book.FAIRS[ticket]
    var on=(b.departures & (1<<ticket))!=0
    var x=cx-524.
    var y=cy-232.
    box(x+1.,y+12.,1048.,465.,Color("553120"),18,DARK,3,18)
    box(x,y,1048.,466.,PARCH,18,Color("febf75"),3)
    box(x+9.,y+9.,1030.,448.,CLEAR,14,LINE,1.5)
    box(x+17.,y+17.,399.,432.,Color("d1e1cf"),9,Color("739983"),1.5)
    for j in 22:
        box(x+438.,y+17.+20.*j,1.5,11.,LINE,1)
    for offset in [0.,466.]:
        dot(x+439.,y+offset,10.5,DARK)
    for k in [-1,1]: flower(x+215.+153.*k,y+67.,10.5,RUST,PARCH)
    middle("晴 岚 货 运 站",x+217.,y+61.,27,PINE,SONG)
    middle("第 0%d 班    ·    %s"%[ticket+1,v[0]],x+217.,y+117.,32,INK,PEN)
    paper_train(x+218.,y+262.)
    line(Vector2(x+47.,y+334.),Vector2(x+386.,y+334.),Color("71957a"),1.5)
    middle("杏派 %d 枚    ·    甜卷 %d 枚"%[v[1],v[2]],x+217.,y+381.,24+large/2,PINE,BOLD)
    var origin=x+477.
    if on:
        var t=Offer.record(Book.FAIRS,ticket)
        var value=Offer.price(t.cost)
        word("收货存根",origin,y+61.,31,PINE,SONG)
        word("贝币",x+984.,y+63.,21,MUD,REG,RIGHT)
        for j in 2:
            var line_y=y+129.+j*52.
            art("fruit" if j else "dough",origin+21.,line_y,20.)
            word("杏子" if j else "面团",origin+55.,line_y,23+large/2,INK)
            var n=t.fruit if j else t.flour
            var amount=6 if j else 4
            word("%d × %s"%[amount,Offer.price(n)],origin+208.,line_y,23+large/2,INK)
            word(Offer.price(amount*n),x+983.,line_y,26,PINE,BOLD,RIGHT)
        draw_dashed_line(Vector2(origin,y+216.),Vector2(x+988.,y+216.),LINE,1.5,7.)
        word("全车货款",origin,y+253.,25+large/2,INK,SONG)
        word(value+" 枚",x+983.,y+253.,31,RUST,BOLD,RIGHT)
        var formula="一只派的原料值 %s 枚，一只卷的原料值 %s 枚。"%( [Offer.price(t.pie),Offer.price(t.roll)] )
        formula+="两样原料价都不低于面包价。把它们烤成面包，最多收 %s 枚。"%value
        para(formula,origin,y+313.,522.,21+large/2,INK,REG,33.)
    else:
        middle("等一趟小火车",x+737.,y+168.,33,PINE,SONG)
        middle("到了%s，去阁楼给原料标价吧。"%v[0],x+737.,y+261.,22+large/2,MUD)
        middle("火车一开，这里就有一张新车票。",x+737.,y+313.,22+large/2,MUD)
    icon_button("back","close",x+1021.,y+27.,24.,true)
    for j in 5:
        var flag=(b.departures&(1<<j))!=0
        button("ticket@"+str(j),Book.FAIRS[j][0],cx+(j-2)*192.,y+534.,174.,56.,3 if ticket==j else 1 if flag else 2,"check" if flag else "",21+large/2)

func taste(i):
    if i<0 or i>=g.book.tray.size():return
    sample_mask^=1<<i
    flutter=i
    hop=now
    g.sound.play("pop",-5.3,1.13 if sample_mask&(1<<i) else .837)
func honey_book():
    var n=Book.Nectar
    var x=cx-493.
    var y=cy-231.
    var stock=n.jars(b.honey)
    var actual=n.petals(b.day,b.poured)
    var used=n.used(b.day,sample_mask)
    var score=n.petals(b.day,sample_mask)
    var top=n.best(b.day,b.tray.size(),stock)
    var ok=used<=stock
    var visitors=b.tray.size()
    var pitch=240.
    var open_amount=score-actual
    leaf(1094.,611.)
    word("花蜜小账",x,y,41,PINE,PEN)
    word("第 %d 天    ·    %d 份点心   /   %d 勺蜜"%[b.day,visitors,stock],x+210.,y+4.,22+large/2,MUD)
    word("实收   %d 朵绣花"%actual,x+961.,y+4.,24+large/2,RUST,BOLD,RIGHT)
    line(Vector2(x,y+48.),Vector2(x+982.,y+48.),LINE,1.6)
    var left=cx-pitch*(visitors-1)*.5
    for i in visitors:
        var p=left+pitch*i
        var now_on=(sample_mask&(1<<i))!=0
        var was=(b.poured&(1<<i))!=0
        var row=n.orders(b.day)[i]
        var id="taste@"+str(i)
        var time=clampf((now-hop)/.321,.0,1.)
        var lift=-7.*sin(time*PI) if i==flutter else .0
        if hover(id):lift-=3.
        var q1=y+82.+lift
        var col=PINE if now_on else PARCH
        var pen=PARCH if now_on else MUD
        var gold=SUNNY if now_on else RUST
        box(p-105.,q1,210.,214.,col,20,HONEY if hover(id) or now_on else LINE,2,6)
        var label=n.CLIENTS[i] if pad or touch else str(i+1)+"   "+n.CLIENTS[i]
        middle(label,p,q1+36.,24+large,pen,SONG)
        for k in row[0]:treacle(p+33.*(k-(row[0]-1.)*.5),q1+85.,17.7,HONEY)
        line(Vector2(p-73.,q1+116.),Vector2(p+73.,q1+116.),LINE,1.3)
        for k in row[1]:rosette(p+32.*(k-(row[1]-1.)*.5),q1+151.,13.61)
        middle("添蜜" if now_on else "原味",p,q1+190.,20+large/2,gold)
        register(id,Rect2(p-105.,q1,210.,214.))
        var tag="今天淋了蜜" if was else "今天吃原味"
        middle(tag,p,y+326.,18+large/2,GREEN if was else MUD,REG)
    var pen=RUST if not ok else GREEN
    treacle(x+28.,y+385.,19.)
    word("%d / %d 勺"%[used,stock],x+56.,y+384.,25+large,pen)
    rosette(x+221.,y+383.,17.)
    word("%d 朵"%score if ok else "暂不计",x+253.,y+384.,24+large,pen)
    var note="点选街坊，试试把蜜分给不同的人。"
    if not ok:note="还差 %d 勺，试着换一份原味吧。"%(used-stock)
    elif sample_top:note="最多能收 %d 朵。每个人要的蜜都得给足。"%top
    elif open_amount>0: note="同一炉面包，换个分法多收了 %d 朵。"%open_amount
    elif open_amount<0: note="这回少了 %d 朵。要多留点蜜给后面的人吗？"%(-open_amount)
    elif sample_mask!=b.poured: note="换了一份心意，绣花还是一样多！"
    word(note,x+407.,y+385.,21+large/2,pen,REG,LEFT,0,UNDER,581.)
    button("memento","今天的分法",cx-254.,y+468.,218.,57.,1,"",21+large/2)
    button("maximum","再想一想" if sample_top else "看上限",cx,y+468.,207.,57.,0,"",21+large/2)
    button("back","合上小账",cx+254.,y+468.,218.,57.,3,"",21+large/2)
