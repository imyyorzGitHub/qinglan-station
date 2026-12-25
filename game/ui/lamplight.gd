extends "res://ui/airletter.gd"
## Brass circles are picked on the table. The optional ledger can be
## opened after any move, including the very first.
const LampPlan=preload("res://systems/lamps.gd")
const Playroom=preload("res://actors/reading_room.gd")
const Ferry=preload("res://systems/last_ferry.gd")
const LAMP_DYE=[Color("ce4931"),Color("ee9839"),Color("268f90")]
const LAMP_COAT=["朱红","蜜糖","湖蓝"]
const TEAK=Color("412b28ed")
const FELT_MAT=Color("253b36ea")
const HEM=Color("ffe9b18e")

func lamplight():
    var a=g.salon
    if not a.active or hands.hidden:return
    if a.speech:
        lamp_dialogue(a)
        return
    match a.phase:
        "play":lamp_game(a)
        "decor":drape(a)
        "notes":cup_ledger(a)
        "picture":portrait(a)
        "frame":
            button("parlour@ok","看好了"+shortcut("E","A"),cx,H-49.,204.,57.,1,"",22+large/2)
            if a.timer>0.:toast_label(a.optional,cx,59.,22+large/2,true)
        _:
            if touch or hover("parlour@hide"):
                icon_button("parlour@hide","hide",W-52.,54.,25.)

func lamp_dialogue(a):
    var tone=Color("26161b")
    shade(.0,H-218.,W,218.,colour(tone,.0),colour(tone,.921))
    var size1=31+large
    var name1=LampPlan.NAMES[a.speaker]
    var head=cx-488.
    var baseline=H-71.
    var words=rows(a.line,919.,size1,BOLD)
    var y=baseline-(words.size()-1)*44.
    var lw=measure(name1,23)+71.
    spray(head-9.,y-82.,lw,42.,Color("ffdf8a"))
    flower(head+11.,y-61.,10.,SCARLET,CARD)
    word(name1,head+31.,y-62.,23,DARK)
    var remaining=a.visible_chars()
    for row in words:
        if remaining>0:
            word(row.left(remaining),head,y,size1,IVORY,BOLD,LEFT,6,colour(tone,.617))
        y+=44.
        remaining-=row.length()
    if remaining>=0:
        arrow(cx+463.,baseline+4.21*(.0 if g.prefs.reduced else sin(now*4.4)),13.6,SUNNY,PI*.5,true)
    button("setting@autoplay","自动播放中" if g.prefs.autoplay else "自动",W-249.,56.,147.,45.,0 if g.prefs.autoplay else 2,"",19)
    button("parlour@skip","跳过"+shortcut("T","Y"),W-92.,56.,136.,45.,2,"",19)

func blossom_meter(a):
    var mask=a.prediction_base()
    var will=a.s.anticipated
    var count1=LampPlan.count(mask)
    var added=LampPlan.count(will&(~mask))
    var bg=TEAK
    var mx=cx-117.
    var y=51.
    var power=1.-smoothstep(.273,1.173,1.391-a.newest) if a.most_recent>=0 else .0
    box(cx-196.,22.,392.,59.,bg,28,HEM,1,5)
    for i in 8:
        var x=mx+30.7*i
        var lit=mask&(1<<i)
        var test=will&(1<<i)
        var flash=.0
        if power>0. and LampPlan.mask(a.most_recent)&(1<<i) and not g.prefs.reduced:
            flash=power*(.613+.387*cos(7.83*now))
        if lit:
            flower(x,y,11.37+2.11*flash,SUNNY,TERRA)
        elif test:
            flower(x,y,10.4,IVORY,HONEY)
        else:
            dot(x,y,7.28,Color("8d6550"))
            dot(x,y,8.63,Color("e9c88d"),1.3)
            dot(x,y,2.113,HEM)
        if sighted(a,i):dot(x,y,14.23,IVORY,1.6)
    var now1="%d / 8"%count1
    var x1=cx+132.
    if added and count1<8:
        now1="%d +%d"%[count1,added]
    word(now1,x1,y-1.,20+large/2,SUNNY if count1==8 else IVORY,BOLD,LEFT,0,UNDER,53.)
    art("bell",cx-163.,y,15.,SUNNY,RUST)

func sighted(a,i):
    return a.sight==i and a.phase=="play" and a.stable()

func amber_lights(a):
    var focus1=a.chosen()
    var row=b.tealights
    var offset=Vector2(.0,-1.)
    var pulse=.5 if g.prefs.reduced else .5+.5*cos(4.917*now)
    for i in 9:
        var at=a.pad_screen(i)
        var x=at.x
        var y=at.y
        if y<94. or y>H-61.:continue
        var index=row.find(i)
        var lit=index>=0 and index!=a.host.hand
        var here=i==focus1 or pad and a.pad_focus and a.focused and a.focus==i and a.sight<0
        var later=a.pending.find(i)
        if lit:
            var p=a.lamp_screen(index)
            x=p.x
            y=p.y-43.
        var pen=SUNNY if here else IVORY
        var ink=FELT_MAT
        if here or later>=0:
            ink=SUNNY if here else PARCH
            pen=RUST
            dot(x,y,22.3+pulse*3.1,HEM,1.8)
        elif lit:
            ink=LAMP_DYE[index]
        if here or later>=0 or not touch and not pad:
            var radius=18. if here else 14.5
            dot(x,y+1.8,radius+1.81,colour(TEAK,.46))
            dot(x,y,radius,ink)
            dot(x,y,radius,pen,1.5)
            middle(str(i+1),x,y-1.,20 if here else 17,pen)
        elif not lit:
            star(x,y-3.4,5.194+1.771*pulse,Color("fff6b6dc"),.436*now if not g.prefs.reduced else .0)
        if later>=0:
            dot(x+17.,y-14.,10.8,TERRA)
            middle(str(later+1),x+17.,y-14.,14,PARCH)
    var extra=a.s.anticipated&(~a.s.hot)
    var dim=a.shadowed()
    for i in 8:
        var active=extra&(1<<i)
        var unlit=dim&(1<<i)
        if not active and not unlit and not sighted(a,i):continue
        var p=a.seat_screen(i)+offset*(29.+4.*pulse)
        if active:
            dot(p.x,p.y,15.1,TEAK)
            flower(p.x,p.y,11.61,IVORY,HONEY)
        elif unlit:
            dot(p.x,p.y,14.6,TEAK)
            dot(p.x,p.y,14.6,SUNNY,1.46)
            line(p+Vector2.LEFT*6.914,p+Vector2.RIGHT*6.914,SUNNY,3.173)
        elif sighted(a,i):
            var label=Ferry.THINGS[i]+(shortcut("E","A") if a.story_ready(i) else "")
            var w=measure(label,19)+31.
            var x=clampf(p.x,w*.5+18.,W-w*.5-18.)
            box(x-w*.5,p.y-25.,w,39.,SUNNY,17,IVORY,1,4)
            middle(label,x,p.y-7.,19,TEAK)
    if a.dragging:
        var id=a.key_from(a.source) if a.host.hand<0 else a.host.hand
        if id>=0:
            var p=a.hand_at-Vector2(.0,37.)
            dot(p.x,p.y,24.,LAMP_DYE[id])
            dot(p.x,p.y,25.,IVORY,2.)
            badge("lamp",p)
    if a.solved and not a.loaded():
        var p=a.bell_screen()
        var x=p.x
        var y=p.y-39.-4.*pulse
        dot(x,y,22.,HONEY)
        dot(x,y,22.,IVORY,2.)
        art("bell",x,y,14.,TEAK,IVORY)

func lamp_say(a):
    var msg=a.optional if a.timer>0. else ""
    var bright=false
    if a.dragging:
        var dim=a.shadowed()
        if a.preview>=0 and a.preview in LampPlan.occupied(b.tealights,a.desired_lamp):
            msg="那儿已经有灯了。换个空着的铜圈吧。"
        elif a.preview<0:msg="挑个空铜圈，松手放灯。"
        elif dim:msg="松手后，"+LampPlan.together(dim)+"的杯子会暗下来。"
        elif b.tealights[a.desired_lamp]<0:msg="灯照到哪里，花就开在哪里。"
        else:msg="原来亮着的杯子，仍然亮着。"
    elif a.sight>=0 and a.stable() and a.story_ready(a.sight):
        msg="听听"+LampPlan.NAMES[a.sight]+"的故事"+shortcut("E","A")
        bright=true
    elif a.host.hand>=0 and not a.in_transit():
        msg=LAMP_COAT[a.host.hand]+"灯   "+("点铜圈放下，点小车送回去。" if touch else "方向键挑铜圈   A 放下   LB 放回" if pad else "选铜圈放下   Z 放回原处   0 送回小车")
    elif pad and not a.solved and a.stable() and a.now<16. and g.prefs.hints and not a.history:
        msg="方向键选铜圈   A 摆灯   看哪几朵花会开"
    elif a.solved and not msg:
        msg="都亮了。点一只杯子听故事，或摇铃入席。"
        if pad:msg="按 L3 挑一位客人，按 A 听故事，按 X 摇铃。"
    elif not msg and g.prefs.hints:
        if pad:msg="方向键选铜圈    A 拿放    挪灯不会把客人赶走"
        elif touch:msg="点铜圈摆灯，也可以把灯拖到新位置。"
        else:msg="点铜圈或按 1 至 9 搬灯    亮满八杯就能摇铃"
    if not msg:return
    var width1=minf(W-697.,measure(msg,22+large/2)+57.)
    var x=cx-width1*.5
    var y=H-55.
    box(x,y-24.,width1,48.,TEAK,23,HEM,1,4)
    middle(msg,cx,y-1.,22+large/2,SUNNY if bright else IVORY,BOLD,0,UNDER,width1-31.)
    if bright:register("parlour@ok",Rect2(x,y-26.,width1,52.))

func lamp_game(a):
    amber_lights(a)
    blossom_meter(a)
    button("parlour@leave","出门"+shortcut("Esc","B"),104.,51.,154.,52.,2,"back",20)
    button("parlour@loft","上阁楼"+shortcut("G"),272.,51.,154.,52.,2,"home",20)
    icon_button("parlour@hide","hide",W-52.,51.,24.)
    icon_button("parlour@book","book",W-123.,51.,24.,false,"灯图"+shortcut("B","视图"))
    icon_button("parlour@view","turn",W-202.,51.,24.,false,"视角"+shortcut("V","R3"))
    icon_button("parlour@cloth","flower",W-282.,51.,24.,false,"布置"+shortcut("R","RB"))
    if a.history or a.loaded():
        button("parlour@undo",("放回" if a.loaded() else "撤一步")+shortcut("Z","LB"),121.,H-53.,177.,53.,2,"back",20+large/2)
    if touch:
        var p=Vector2(134.,H-167.)
        dot(p.x,p.y,75.,colour(TEAK,.32))
        dot(p.x,p.y,73.,HEM,2.17)
        var grab=p+a.aim*48.
        dot(grab.x,grab.y,27.,colour(IVORY,.732))
        dot(grab.x,grab.y,26.,colour(TEAK,.63),1.81)
    if a.solved:
        button("parlour@ring","摇铃入席"+shortcut("F","X"),W-162.,H-56.,248.,64.,3,"bell",23+large/2)
    elif not a.in_transit():
        button("parlour@hint","帮我摆一盏"+shortcut("T","Y"),W-162.,H-53.,241.,55.,2,"",21+large/2)
    if a.stable() and not a.dragging and a.count_guests()>0 and not a.solved:
        tagged("parlour@talk","选位客人"+shortcut("C","L3"),W-137.,H-118.,19+large/2)
    lamp_say(a)

func drape(a):
    var x=W-378.
    var y=cy-227.
    box(x-8.,y-24.,354.,456.,TEAK,32,HEM,2,7)
    middle("给小店换件衣裳",x+166.,y+22.,29+large,IVORY,SONG)
    for i in 3:
        var on=a.fabric==i
        var name1=Playroom.TEXTILES[i]
        var j=b.woven[i]
        var yy=y+86.+i*111.
        if on:box(x+4.,yy-29.,328.,101.,colour(IVORY,.102),21)
        word(name1,x+25.,yy-4.,21+large/2,SUNNY if on else IVORY)
        word(Playroom.SAMPLES[i][j],x+301.,yy-4.,21+large/2,PARCH,SONG,RIGHT)
        register("parlour@fabric"+str(i),Rect2(x+11.,yy-26.,318.,46.))
        for k in 4:
            var xx=x+55.+74.*k
            var id="parlour@colour"+str(i)+str(k)
            var color=Color.from_string(Playroom.PALETTES[i][k],IVORY)
            dot(xx,yy+39.,24.,color)
            dot(xx,yy+39.,24.,SUNNY if hover(id) or j==k else HEM,3. if j==k else 1.71)
            if j==k:art("check",xx,yy+39.,14.,PARCH if i!=1 else MUD)
            register(id,Rect2(xx-31.,yy+11.,62.,58.))
    button("parlour@ok","就这样"+shortcut("E","A"),x+164.,y+487.,250.,59.,3,"check",22+large/2)
    if not touch:toast_label("上下选织物，左右换颜色",244.,H-61.,21+large/2)

func portrait(a):
    button("parlour@leave","出门"+shortcut("Esc","B"),108.,51.,157.,52.,2,"back",20)
    button("parlour@loft","上阁楼"+shortcut("G"),284.,51.,169.,52.,2,"home",20)
    icon_button("parlour@hide","hide",W-52.,52.,25.)
    icon_button("parlour@photo","camera",W-130.,52.,25.,false,"保存"+shortcut("P"))
    icon_button("parlour@keep","home",W-214.,52.,25.,false,"阁楼"+shortcut("Q","RB"))
    icon_button("parlour@book","book",W-299.,52.,25.,false,"灯图"+shortcut("B","L3"))
    if a.timer>.0:
        toast_label(a.optional,cx,62.,21+large/2,a.held_picture)
    elif a.recorded:
        tagged("parlour@look","看看相框"+shortcut("X"),cx,60.,21+large/2)
    button("parlour@view","换镜头"+shortcut("V","R3"),cx-400.,H-55.,196.,57.,2,"turn",21)
    button("parlour@pose","换姿势"+shortcut("F","X"),cx-183.,H-55.,198.,57.,2,"flower",21)
    button("parlour@talk","叫麦粒"+shortcut("C","Y"),cx+34.,H-55.,194.,57.,2,"cat",21)
    var label="确认替换" if a.held_picture else "挂在客厅"
    button("parlour@ok",label+shortcut("E","A"),cx+290.,H-55.,279.,65.,3,"camera",24+large/2)

func cup_ledger(a):
    box(.0,.0,W,H,Color("17140fa4"))
    leaf(1112.,718.)
    var left=cx-488.
    var top=cy-297.
    word("等船的小客厅",left,top,36+large,PINE,SONG)
    word("小满的灯图    %d / 2"%(a.sheet+1),cx+487.,top,23+large/2,MUD,SONG,RIGHT)
    line(Vector2(left,top+36.),Vector2(cx+487.,top+36.),LINE,2.)
    if a.sheet==0:lamp_plan(a,left)
    else:lamp_proof(a,left)
    button("parlour@flip",("两盏灯够吗？" if a.sheet==0 else "看铜圈")+shortcut("→","→"),cx-154.,cy+289.,307.,55.,1,"",21+large/2)
    button("parlour@ok","收起来"+shortcut("E","A"),cx+142.,cy+289.,222.,55.,0,"check",21+large/2)

func lamp_plan(a,x):
    var inspect=a.inspect_slot
    var first=LampPlan.mask(inspect)
    var present=LampPlan.cover(b.tealights)
    word("每个铜圈，能照到谁？",x,cy-210.,29+large,PINE,SONG)
    word("点一行试试"+shortcut("↑ ↓","↑ ↓"),cx+482.,cy-210.,21+large/2,MUD,BOLD,RIGHT)
    var y=cy-146.
    for i in 8:
        var xx=x+193.+104.*i
        var ink=RUST if first&(1<<i) else INK
        middle(LampPlan.NAMES[i],xx,y-8.,21+large/2,ink,BOLD)
    for k in 9:
        var choice=b.tealights.find(k)
        var key="parlour@lookat"+str(k)
        var tint=Color("ffe4a5") if inspect==k else Color("f9e7be") if hover(key) else Color("f3ebd6") if k%2==0 else CLEAR
        var yy=y+33.+35.1*k
        box(x-7.,yy-16.,983.,33.,tint,8)
        if choice>=0:dot(x+19.,yy,10.,LAMP_DYE[choice])
        word("%d 号圈"%(k+1),x+42.,yy,19+large/2,RUST if inspect==k else MUD)
        var makes=LampPlan.mask(k)
        for i in 8:
            var xx=x+193.+104.*i
            if makes&(1<<i):
                var c=LAMP_DYE[choice] if choice>=0 else HONEY
                flower(xx,yy,12.3 if inspect==k else 10.23,c,IVORY)
            else:dot(xx,yy,2.29,Color("d8c8aa"))
        register(key,Rect2(x-7.,yy-17.,983.,34.))
    var gain=LampPlan.count(first&(~present))
    var here=inspect in b.tealights
    var name1=LampPlan.together(first)
    var label="%d 号圈照到%s。"%[inspect+1,name1]
    if here:
        var rest=LampPlan.cover(LampPlan.occupied(b.tealights,b.tealights.find(inspect)))
        var missing=LampPlan.together(first,rest)
        label+="拿走这盏灯，"+missing+"的杯子就暗了。" if missing!="" else "这些杯子还有别的灯照着。"
    elif gain>0:label+=("其中 %d 只杯子现在还没亮。"%gain)
    else:label+="这些杯子已经亮了。"
    middle(label,cx,cy+211.,22+large/2,PINE,BOLD,0,UNDER,978.)

func lamp_proof(a,left):
    var found=LampPlan.count(b.lightbook)
    word("三盏灯，能不能省下一盏？",left,cy-207.,29+large,RUST,SONG)
    word("一盏灯最多照到 3 只杯子。就算两盏灯的光一点也不重叠，",left,cy-151.,24+large/2,INK,REG)
    word("也只能照到 6 只。8 只都要亮，至少要 3 盏。",left,cy-110.,24+large/2,INK,REG)
    if found:
        var first=-1
        for k in 5:
            if b.lightbook&(1<<k):
                first=k
                break
        var plan=LampPlan.all_plans()[first]
        var phrase="你摆过的 %d、%d、%d 号圈让 8 只杯子都亮了，三盏就够。"%[plan[0]+1,plan[1]+1,plan[2]+1]
        word(phrase,left,cy-63.,23+large/2,GREEN)
    else:
        word("下限是三盏。找到能让八只杯子全亮的摆法，就能证明三盏够用。",left,cy-63.,22+large/2,GREEN)
    box(left-1.,cy-21.,976.,182.,Color("f4e9cc"),18)
    word("集合覆盖",left+22.,cy+12.,24+large/2,GREEN,SONG)
    word("把每个铜圈当成一个选择，记作 x(j)。放灯取 1，空着取 0。",left+168.,cy+12.,21+large/2,INK,REG)
    word("目标",left+22.,cy+58.,20+large/2,MUD)
    word("让 x(1) + x(2) + … + x(9) 尽量小。每只杯子至少被照到一次。",left+168.,cy+58.,21+large/2,INK,REG)
    word("以阿珠为例",left+22.,cy+105.,20+large/2,MUD)
    word("只有 1、2 号灯位照得到她，所以 x(1) + x(2) ≥ 1。其余七只同理。",left+168.,cy+105.,21+large/2,INK,REG,LEFT,0,UNDER,792.)
    word("只记灯位，不分颜色",left,cy+207.,21+large/2,MUD)
    var plans=LampPlan.all_plans()
    for i in plans.size():
        var x=cx-168.+147.*i
        if b.lightbook&(1<<i):
            var p=plans[i]
            box(x-61.,cy+186.,122.,43.,GREEN,14)
            middle("%d  %d  %d"%[p[0]+1,p[1]+1,p[2]+1],x,cy+206.,20,IVORY)
        else:
            box(x-61.,cy+186.,122.,43.,PALE,14)
            for j in 3:dot(x+23.*(j-1),cy+207.,3.13,MUD)
