extends "res://ui/catering.gd"
## Place cards stay with their chairs. Show what a neighbour values and
## where the wish was met. Numeric totals can be put away until supper.
const Lunch=preload("res://systems/luncheon.gd")
const POME=Color("c84730")
const GILT=Color("da8c2b")
const MEADOW=Color("22756c")
const STRAW=Color("fff3ce")
func tiny_parasol(x,y,r):
    line(Vector2(x,y-r*.681),Vector2(x,y+r*.853),MUD,r*.162)
    for i in 5:
        var t0=i/5.
        var t1=(i+1)/5.
        var a=Vector2(x,y-.694*r)
        var z=[a]
        for j in 5:
            var t=lerpf(t0,t1,j*.25)
            z.append(Vector2(x+r*(t*2.-1.),y+r*(.038+.102*sin(j*.786)-.119*sin(t*PI))))
        poly(z,SCARLET if i%2==0 else HONEY)
    dot(x,y-r*.741,r*.121,RUST)
func tiny_cushion(x,y,r):
    box(x-r*.879,y-r*.622,r*1.77,r*1.249,HONEY,int(r*.351),RUST,1)
    box(x-r*.771,y-r*.562,r*1.542,r*1.026,SUNNY,int(r*.286))
    for j in 4:
        dot(x+(j%2-.5)*r*.788,y+(float(j>1)-.5)*r*.512,r*.093,RUST)
func tiny_setting(mask,x,y,r):
    if mask%2:tiny_cushion(x,y,r)
    else:
        flower(x,y,r,SCARLET,SUNNY)
func tiny_light(mask,x,y,r):
    if mask&2:art("sun",x,y,r,GILT,SCARLET)
    else:tiny_parasol(x,y,r)
func seal(i,x,y,lit,scale=1.):
    var u=17.*scale
    dot(x,y,u,DARK if lit else GREEN)
    middle(str(i+1),x,y-1.,int(19.*scale),IVORY)
func little_petals(n,hits,x,y,r=6.,empty=false):
    for j in n:
        var q=x+(j-(n-1)*.5)*r*2.43
        if j<hits:
            flower(q,y,r,SUNNY,RUST)
        else:
            dot(q,y,r*.519,TIDE if not empty else LINE,1.8)
func place_mark(i,mid,pos,mode):
    var a=g.patio
    var id="chair@"+str(i)
    var guest=a.seats.find(i)
    var seated=guest>=0
    var serving=mode=="serve"
    var paid=seated and a.paid(guest)
    var is_hot=hover(id) or i==a.cursor
    var select=a.picked==i
    var ready=a.queued==i
    var missing=serving and not seated
    var turn=serving and guest==a.runner.index and guest>=0
    var x=mid
    var y=pos
    if missing:return
    var w=146. if serving else 159.
    var h=52. if serving or not seated else 77.
    var y0=y-h*.5
    var shadow=Color("122d2b81")
    var bg=STRAW if not paid else Color("164639de")
    if select or ready:bg=SUNNY
    if not paid and is_hot:bg=Color("fffbdc")
    if paid:
        w=118.
        h=43.
    box(x-w*.5,y0+4.,w,h,shadow,21)
    box(x-w*.5,y0,w,h,bg,21,HONEY if is_hot or select else IVORY,3 if is_hot or select else 1,4)
    if paid:
        art("check",x-37.,y0+21.,12.,SUNNY)
        middle(Lunch.NAMES[guest],x+10.,y0+19.,19+large/2,IVORY,BOLD,0,UNDER,72.)
        return
    var row=y0+24.
    seal(i,x-w*.5+25.,row,is_hot,.94)
    if serving:
        var text="下一份" if ready else "上菜中" if turn else Lunch.NAMES[guest]
        middle(text,x+16.,row-1.,21+large/2,INK,BOLD,0,UNDER,83.)
    else:
        tiny_light(i,x-9.,row,16.)
        tiny_setting(i,x+32.,row,15.)
        if seated:
            box(x-w*.5+5.,y0+46.,w-10.,28.,PINE if not select else RUST,15)
            word(Lunch.NAMES[guest],x-w*.5+19.,y0+59.,17+large/2,IVORY,BOLD,LEFT,0,UNDER,60.)
            var wish=a.wish(guest)
            little_petals(wish[1]+wish[2],a.rank(guest,i),x+33.,y0+60.,7.)
    register(id,Rect2(x-w*.5-2.,y0-3.,w+4.,h+7.))
    if hover(id) or select or turn or is_hot and pad:
        var m=9.+1.91*sin(g.clock*4.)
        poly([Vector2(x-8.,y0+h+m),Vector2(x+8.,y0+h+m),Vector2(x,y0+h+10.+m)],SUNNY)
    if mode=="seats" and (a.help or a.picked>=0):
        if a.picked>=0 and a.picked!=i:
            var delta=a.gain(a.picked,i)
            var c=GREEN if delta>=0 else RUST
            box(x-38.,y0-34.,76.,31.,c,15,IVORY,1)
            middle("不变" if delta==0 else "%+d 朵"%delta,x,y0-19.,18,IVORY)
        elif not a.full() and not seated:
            var n=a.rank(a.current(),i)
            box(x-38.,y0-34.,76.,31.,MEADOW,15,IVORY,1)
            middle("+"+str(n)+" 朵",x,y0-19.,18,SUNNY)
func lunch_cards():
    var a=g.patio
    var cam=g.lens.cam
    var markers=[]
    for i in 4:
        var p=a.table.chair(i)+Vector3.UP*(.534 if i in [0,3] else .417)
        var pt=cam.unproject_position(p)
        var s=1. if i>=2 else -1.
        pt.x+=s*(39. if i in [0,3] else 47.)
        pt.y+=31. if i in [0,3] else 68.
        pt.x=clampf(pt.x,96.,W-96.)
        pt.y=clampf(pt.y,172.,H-208.)
        markers.append(pt)
    for j in 3:
        for i in 3:
            var dx=markers[i+1].x-markers[i].x
            if dx<172. and absf(markers[i+1].y-markers[i].y)<88.:
                markers[i].x=maxf(94.,markers[i].x-(172.-dx)*.5)
                markers[i+1].x=minf(W-94.,markers[i].x+172.)
    for i in 4:place_mark(i,markers[i].x,markers[i].y,a.stage)
func wish_charm(wish,x,y,kind):
    var label=Lunch.LIGHT[wish[0]>>1] if kind==0 else Lunch.SETTING[wish[0]%2]
    var n=wish[1+kind]
    box(x-65.,y-27.,130.,54.,STRAW,23,Color("d5ab67"),1)
    if kind==0:tiny_light(wish[0],x-39.,y,16.)
    else:tiny_setting(wish[0],x-39.,y,16.)
    middle(label,x-1.,y-1.,19+large/2,PINE)
    for j in n:flower(x+38.+(j-(n-1)*.5)*14.,y,6.9,SCARLET,GILT)
func place_wishes(a,j):
    var wish=a.wish(j)
    var y=H-79.
    var x=cx-396.
    var w=796.
    box(x,y-56.,w,110.,Color("0e3834ef"),33,Color("ffe8ad"),2,8)
    box(x+16.,y-41.,108.,37.,SUNNY,18)
    middle(Lunch.NAMES[j],x+70.,y-24.,20+large/2,DARK)
    word(wish[3],x+141.,y-24.,23+large,IVORY,BOLD,LEFT,0,UNDER,621.)
    wish_charm(wish,x+98.,y+17.,0)
    wish_charm(wish,x+237.,y+17.,1)
    var label="点两把椅子换座" if a.full() else "请他选个座位"
    if not a.full():
        label="想坐哪儿？点一把椅子" if touch else "选一把椅子   方向键 / A" if pad else "选椅子   1  2  3  4   或点椅子"
    else:label="想换到哪里？再选一把椅子"
    word(label,x+339.,y+16.,20+large/2,SUNNY,BOLD,LEFT,0,UNDER,429.)
func lunch_heading(a):
    icon_button("back","back",54.,51.,29.)
    word(a.title(),106.,49.,34+large,IVORY,PEN,LEFT,5,UNDER)
    if a.stage!="share":
        box(W-340.,22.,162.,56.,UNDER,26,colour(IVORY,.51),1,4)
        flower(W-309.,50.,17.+sin(a.change*PI)*2.,SUNNY,SCARLET)
        middle("%d / %d 朵"%[a.promise,a.target()],W-245.,48.,22+large/2,SUNNY if a.promise==a.target() else IVORY)
    icon_button("group","turn",W-123.,51.,27.)
    icon_button("hide","hide",W-52.,51.,27.)
func picnic():
    if hands.hidden:return
    var a=g.patio
    if not a.active:return
    var overlay=a.stage=="serve" and a.runner.guest!=null
    shade(.0,.0,W,H*.191,Color("15271b61"),CLEAR)
    lunch_heading(a)
    if a.stage=="share":
        lunch_together(a)
        return
    if not overlay:
        lunch_cards()
    if a.stage=="seats":
        var j=a.current()
        if a.time<3.914 and a.seats.is_empty() and not a.say_time>.0:
            word(a.chapter()[1],44.,111.,21+large,IVORY,BOLD,LEFT,5,UNDER,873.)
        if not a.full() or a.picked>=0:
            place_wishes(a,j)
        else:
            var choice="已经尽量照顾到大家了。" if a.promise==a.target() else "还可以对调两把椅子，看看谁更喜欢。"
            var line1="点两位客人换座" if touch else "按两次 X 换座" if pad else "连按两个座号换座"
            box(cx-384.,H-118.,768.,86.,Color("113832eb"),33,colour(IVORY,.77),2,7)
            word(line1,cx-351.,H-95.,21+large/2,SUNNY)
            word(choice,cx-351.,H-60.,21+large/2,IVORY,BOLD,LEFT,0,UNDER,458.)
            button("lunchact","等大家落座" if a.pending else "开饭"+shortcut("E","A"),cx+248.,H-75.,216.,58.,3,"",24+large/2)
        if a.seats:
            button("unsit","撤一步"+shortcut("Z","LB"),124.,H-64.,188.,56.,2,"",21)
        button("seathelp",("收起提示" if a.help else "看差几朵")+shortcut("R","Y"),W-126.,H-64.,196.,56.,2,"",21)
        if a.help:
            var words="每一朵花都算一分。给最在意的人留个位子。"
            if a.full():words="选中一个人，其他座位就会标出换座后的变化。"
            toast_label(words,cx,164.,20,true)
    elif overlay:
        var who=a.runner.index
        var nom=Lunch.NAMES[who]
        var quote="给"+nom+"的"+b.name_of(a.order(who))
        var reserved=Mailbag.invited(b,Lunch.GUESTS[who])
        if a.runner.handed:
            quote=nom+"    "+b.name_of(a.order(who))+"   + %d 枚"%b.price(a.order(who))
        if reserved:quote="预订   ·   "+quote
        var suffix=""
        if a.queued>=0:suffix="   ·   接着是"+Lunch.NAMES[a.seats.find(a.queued)]
        toast_label(quote+suffix,cx,H-63.,23+large/2,a.runner.handed)
    else:
        var how="点一位客人，小满就会送过去" if touch else "方向键选人    A 送餐" if pad else "按座号送餐，或点一位客人"
        if not b.sold:button("unsit","再换座"+shortcut("R","LB"),124.,H-61.,188.,58.,2,"",21)
        var j=a.current()
        if a.valid_plate(a.cursor):
            var name=Lunch.NAMES[j]
            var who=name+"  ·  "+b.name_of(a.order(j))
            button("lunchact","送给"+who+shortcut("E","A"),cx,H-76.,401.,63.,3,"",23+large/2)
        word(how,W-32.,H-64.,21+large/2,IVORY,BOLD,RIGHT,4,UNDER,343.)
    if a.say_time>.0:
        var voice=Lunch.NAMES[a.who]+"   " if a.who>=0 else ""
        toast_label(voice+a.line,cx,103.,21+large/2,true)
func lunch_together(a):
    icon_button("capture","camera",W-274.,51.,27.)
    icon_button("hang","pin",W-197.,51.,27.)
    if a.age<.916:return
    shade(.0,H-197.,W,197.,CLEAR,Color("0e251dee"))
    var text="这一桌  ·  %d 朵花    +%d 枚贝币"%[a.promise,b.projected()]
    if a.born:text="外婆缝上了「"+a.STITCH[b.season()]+"」   +%d 枚贝币"%b.projected()
    word(text,52.,H-122.,26+large,SUNNY,SONG,LEFT,4,UNDER,W-548.)
    word(a.ending(),52.,H-64.,22+large/2,IVORY,REG,LEFT,3,UNDER,W-536.)
    button("banquet","看座次"+shortcut("B",""),W-363.,H-76.,198.,58.,1,"",22+large/2)
    button("lunchact","收桌"+shortcut("E","A"),W-143.,H-76.,195.,62.,3,"",23+large/2)
func seating_chart():
    var model=g.patio.journal
    var day=model.day
    var x=cx-521.
    var y=cy-305.
    var total=model.total()
    var best=model.best.high
    leaf(1158.,710.)
    art("book",x+24.,y+18.,24.,PINE,HONEY)
    word("长桌手记",x+68.,y+16.,36,PINE,PEN)
    word("第 %d 天    ·    %d 位客人的午饭"%[day,model.n],x+282.,y+18.,22+large/2,MUD,REG)
    button("models",("看分布" if model.view else "这叫什么？")+shortcut("H",""),x+912.,y+16.,196.,46.,1,"",19+large/2)
    line(Vector2(x,y+62.),Vector2(x+1038.,y+62.),LINE,1.7)
    line(Vector2(x+593.,y+93.),Vector2(x+593.,y+523.),LINE,1.4)
    word("一人一座",x+7.,y+113.,26+large,PINE,SONG)
    for i in 4:
        var h=x+232.+i*94.
        middle(str(i+1)+" 号",h,y+99.,19+large/2,MUD)
        tiny_light(i,h-18.,y+132.,15.)
        tiny_setting(i,h+18.,y+132.,15.)
    var stride=78. if model.n==4 else 94.
    var selected=Vector2i(model.row,model.col)
    for i in model.n:
        var wish=Lunch.wish(day,i)
        var u=y+196.+stride*i
        var choice=model.draft[i]
        word(Lunch.NAMES[i],x+7.,u-16.,20+large,INK)
        var hit=Lunch.match_count(day,i,choice)
        little_petals(wish[1]+wish[2],hit,x+115.,u-15.,8.8,true)
        var text=Lunch.LIGHT[wish[0]>>1]+str(wish[1])+"  "+Lunch.SETTING[wish[0]%2]+str(wish[2])
        word(text,x+7.,u+16.,18+large/2,MUD)
        for j in 4:
            var id="swap@"+str(i*4+j)
            var picked=choice==j
            var over_now=hover(id)
            var mark=over_now or selected==Vector2i(i,j) and not touch
            if over_now:selected=Vector2i(i,j)
            var weight=Lunch.match_count(day,i,j)
            var c=PINE if picked else Color("f5ead1")
            var h=x+232.+j*94.
            box(h-42.,u-31.,84.,62.,c,13,HONEY if mark else LINE,3 if mark else 1)
            if picked:
                dot(h-23.,u,10.,SUNNY)
                art("check",h-23.,u,6.,PINE)
            middle(str(weight),h+10. if picked else h,u-1.,25+large,IVORY if picked else INK)
            register(id,Rect2(h-44.,u-33.,88.,66.))
    var diff=model.predict(selected.x,selected.y)
    var result="已坐在这里" if model.draft[selected.x]==selected.y else ("花数不变" if diff==0 else "%+d 朵花"%diff)
    var label="%s坐 %d 号     %s"%[Lunch.NAMES[selected.x],selected.y+1,result]
    box(x+2.,y+478.,540.,47.,PALE,19)
    middle(label,x+273.,y+500.,20+large/2,GREEN if diff>=0 else RUST)
    var z=x+630.
    if model.view:
        word("指派问题",z,y+111.,30+large,PINE,SONG)
        para("每格是这个人坐在这里能得到的花。选一格给一位客人，目标是让全桌的花尽量多。",z,y+165.,393.,20+large/2,INK,REG,32.)
        word("每行只选一个，每列最多一个。",z,y+296.,21+large/2,RUST)
        var text="四位客人分别有 4、3、2、1 种选择。" if model.n==4 else "三位客人有 4、3、2 种选择。空椅子也算在安排里。"
        para(text,z,y+352.,396.,20+large/2,INK,REG,31.)
        word("一共有 24 种排法。",z,y+456.,24+large/2,PINE,SONG)
        word("试换座位，不会改掉当时的记录。",z,y+502.,19+large/2,MUD,REG)
    else:
        word("哪种排法最合心意？",z,y+108.,28+large/2,PINE,SONG)
        for i in 3:
            var m=z+55.+141.*i
            middle(["当时","试排","最多"][i],m,y+176.,19+large/2,MUD)
            middle(str([model.actual,total,best][i]),m-9.,y+228.,41+large,PINE if i!=1 else RUST,SONG)
            flower(m+28.,y+230.,10.,GILT if i!=1 else POME,RUST)
        var width=395./model.count.size()
        var peak=float(model.count.max())
        var y0=y+407.
        for i in model.count.size():
            var id="shapes@"+str(i+model.best.low)
            var n=model.count[i]
            var height=99.*n/peak
            var px=z+(i+.5)*width
            var value=i+model.best.low
            var active=value==total
            var hot=hover(id) or active
            if n>0:
                box(px-width*.307,y0-height,width*.614,height,HONEY if hot else MEADOW,5)
                middle(str(n),px,y0-height-17.,17,RUST if hot else PINE)
                register(id,Rect2(px-width*.5,y0-height-33.,width,height+66.))
            middle(str(value),px,y0+21.,18,RUST if hot else MUD)
        line(Vector2(z,y0),Vector2(z+396.,y0),LINE,1.6)
        word("花朵数   ·   柱子越高，排法越多",z,y0+56.,18+large/2,MUD,REG)
        var count=model.best.best.size()
        word("24 种里有 %d 种能得 %d 朵花。"%[count,best],z,y0+102.,21+large/2,GREEN)
    word("点格子换座位"+("" if touch else "    方向键移动，E 试排" if not pad else "    A 试排"),x+7.,y+589.,19+large/2,MUD,REG)
    if model.history:button("quiet","撤回"+shortcut("Z",""),x+497.,y+589.,131.,53.,1,"",20+large/2)
    button("seatback","还原"+shortcut("R","Y"),x+660.,y+589.,145.,53.,1,"",20+large/2)
    var label_best="看最好的一桌"
    if model.index>=0 and model.best.best.size()>1:label_best="另一种好排法"
    button("peak",label_best+shortcut("F",""),x+904.,y+589.,242.,56.,3,"",20+large/2)
