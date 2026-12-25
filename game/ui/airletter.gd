extends "res://ui/studio.gd"
## Physical stamps, a spoken line and just two bearings in flight.
## The first number is an invitation, the second a clock-free detour.
const BIRD_INK=Color("153f43e8")
const HAZEL=Color("76402bf3")
const AIR_BG=Color("133c43d9")

func posted(w):
    if w.spoken=="":return
    var size1=25+large
    var text1=w.spoken
    var height1=H-63.
    var left=w.phase in ["hello","read"]
    var width1=minf(W-(497. if left else 86.),measure(text1,size1)+171.)
    var x=46. if left else cx-width1*.5
    var y=height1
    if w.phase=="read" and w.t<3.978:y=H-47.
    if left and W>1637.:x=cx-671.
    box(x,y-31.,width1,62.,BIRD_INK,29,Color("ffe3ad9a"),1,4)
    word(w.told_by,x+26.,y-1.,size1+1,SUNNY,SONG)
    line(Vector2(x+105.,y-13.),Vector2(x+105.,y+13.),Color("ffedbf7e"),1.84)
    word(text1,x+125.,y-1.,size1,IVORY,BOLD,LEFT,0,UNDER,width1-141.)

func photo_buttons(air=false):
    var n=24.
    icon_button("postal@hide","hide",W-51.,51.,n)
    icon_button("postal@photo","camera",W-123.,51.,n,false,"留影"+shortcut("P","↓"))
    icon_button("postal@keep","home",W-195.,51.,n,false,"阁楼"+shortcut("Q","↑" if air else "RB"))

func to_pu():
    var w=g.homing
    if w.phase=="" or hands.hidden:return
    if w.alarm:
        box(.0,.0,W,H,Color("0925295a"))
        toast_label("收起信纸？这封信还没送到。",cx,cy-41.,27+large)
        button("postal@quit","收起来"+shortcut("X","X"),cx-128.,cy+42.,228.,61.,2)
        button("postal@resume","接着送"+shortcut("E","A"),cx+128.,cy+42.,228.,61.,3)
        return
    if w.phase in ["wall","welcome","choose","stamp","write","written","fold","hello","fly","read","receive"]:
        edge_buttons()
    if w.phase in ["choose","written","hello","fly","wall"] or w.phase=="read" and w.received:
        photo_buttons(w.phase=="fly")
    match w.phase:
        "wall":wind_shelf(w)
        "welcome":
            toast_label("收件人，阿浦",cx,54.,24+large,true)
            if w.t>.59:tagged("postal@start","写信"+shortcut("E","A"),W-124.,54.,21+large)
        "choose":pick_stamp(w)
        "stamp","fold":
            if w.speed<1.3:tagged("postal@auto","加快"+shortcut("E","A"),W-112.,53.,20+large)
        "write":
            if w.part<5.:
                var name1="按住空格写字" if not pad else "按住 X 写字"
                if touch:name1="在纸上按住或轻划"
                if w.hands_free:name1="给阿浦的信"
                box(cx-198.,H-89.,396.,64.,UNDER,28,Color("fff9cb80"),1,3)
                middle(name1,cx,H-65.,21+large,IVORY)
                box(cx-155.,H-44.,310.,5.,Color("fff1c949"),3)
                box(cx-155.,H-44.,maxf(2.,w.progress()*310.),5.,SUNNY,3)
                if w.speed<1.3:
                    button("postal@auto",("加快" if w.hands_free else "帮我写完")+shortcut("E","A"),W-156.,H-58.,236.,55.,2,"",21+large)
        "written":
            tagged("postal@undo","重新写"+shortcut("Z","Y"),149.,H-52.,20+large)
            button("postal@start","卷好信"+shortcut("E","A"),W-164.,H-58.,246.,62.,3,"mail",23+large)
        "hello":
            button("postal@cat","逗逗白糖"+shortcut("C","LB"),W-354.,H-62.,194.,56.,2,"",20+large)
            button("postal@start","扣好，出发"+shortcut("E","A"),W-143.,H-62.,206.,62.,3,"",22+large)
        "fly":journey_home(w)
        "read":
            if w.received:
                if not w.spoken:
                    var hold1=Mailbag.TERMS[w.code-1]
                    var when="明早" if w.tomorrow else "今天"
                    toast_label(when+"   ·   "+hold1,cx,54.,23+large,true)
                if w.waiting_for_input:
                    button("postal@book","邮票册"+shortcut("V","Y"),W-335.,H-61.,165.,53.,2,"",20+large)
                button("postal@start","回小店"+shortcut("E","A"),W-139.,H-61.,204.,60.,3,"",22+large)
                if w.new_pin and w.t<9.4:
                    var txt1=w.Route.PLACES[w.code-1]+"的风"
                    box(cx-148.,27.,296.,63.,BIRD_INK,29,Color("ffd57ac7"),1,5)
                    wingpin(cx-108.,58.,25.)
                    word(txt1,cx-68.,57.,25+large,IVORY,SONG)
    posted(w)

func pick_stamp(w):
    var k=w.code-1
    var title=Mailbag.NAMES[k]
    var terms=Mailbag.TERMS[k]
    var verb="明早" if w.tomorrow else "今天"
    var change=w.ordered and w.ordered!=w.code
    var label=verb+("改留" if change else "留好")
    var mode1="点邮票，或把它拖到信上" if touch else "方向键选邮票" if pad else "选邮票　1 – 4"
    if w.carrying:
        var on=w.letter_hit(w.last)
        mode1="松开，贴上邮票" if on else "把邮票移到信纸上"
        var pad1=w.desk.box1
        var cam=g.lens.cam
        var mark=pad1.PIN+pad1.page.PRINT
        var ink=GREEN if on else RUST
        for u in ([-1.,1.] if not on else []):
            for v in [-1.,1.]:
                var at=mark+Vector3(.0133*u,.0139*v,.0)
                var a=cam.unproject_position(pad1.root.to_global(at))
                var x1=cam.unproject_position(pad1.root.to_global(at-Vector3(.006*u,.0,.0)))
                var y1=cam.unproject_position(pad1.root.to_global(at-Vector3(.0,.006*v,.0)))
                stem([x1,a,y1],IVORY,5.)
                stem([x1,a,y1],ink,2.89)
    toast_label(mode1,cx,51.,23+large,true)
    var s=minf(773.,W-427.)
    var x=cx-s*.5
    var y=H-56.
    box(x,y-38.,s,76.,BIRD_INK,35,Color("ffe7b6a6"),1,4)
    postage(k,x+44.,y,48.,1.,-.082,false)
    word(title,x+86.,y-2.,26+large,SUNNY,SONG)
    line(Vector2(x+197.,y-14.),Vector2(x+197.,y+14.),Color("ffffff80"))
    word(label+"   "+terms,x+216.,y-2.,23+large,IVORY,BOLD,LEFT,0,UNDER,s-455.)
    button("postal@start","贴票写信"+shortcut("E","A"),x+s-111.,y,201.,56.,3,"",22+large/2)
    if w.carrying:return
    for j in 4:
        var stamp1=w.desk.box1.stocks[j]
        var pos=g.lens.cam.unproject_position(stamp1.global_position)
        var rim=g.lens.cam.unproject_position(stamp1.to_global(Vector3(-.46,.486,.0)))
        var col=SUNNY if j==k else PARCH
        dot(rim.x,rim.y+1.,15.,HAZEL)
        dot(rim.x,rim.y,13.6,col)
        middle(str(j+1),rim.x,rim.y,18,INK)
        if b.windmarks[j]:wingpin(pos.x+(pos.x-rim.x),rim.y,16.)

func wind_shelf(w):
    var k=w.wall_index
    var full=w.survey
    var title="南 风 邮 局" if full else Mailbag.NAMES[k]
    toast_label(title,cx,55.,24+large,true)
    if not full:
        var text1="第 %d 天，阿浦收到了点心。"%b.postmarks[k] if b.postmarks[k] else "约好给阿浦"+Mailbag.LITTLE[k]+"，再卖完这一炉。"
        if b.windmarks[k]:text1+="   ·   "+w.Route.PLACES[k]+"的风"
        toast_label(text1,cx,H-135.,19+large)
    else:
        var title1="点邮票放大" if touch else "方向键看邮票" if pad else "1 – 4   看邮票"
        middle(title1,cx,H-122.,20+large,IVORY,BOLD,4,UNDER)
    button("postal@all",("放大" if full else "看全部")+shortcut("R","L3"),cx-228.,H-59.,198.,54.,2,"",21+large)
    button("postal@book","读回信"+shortcut("V","Y"),cx,H-59.,218.,54.,3,"book",21+large)
    button("postal@start","回街上"+shortcut("E","A"),cx+228.,H-59.,198.,54.,2,"",21+large)

func locator(w,at_home,x):
    var r=w.road
    var side=1 if at_home else -1
    var goal=r.home if at_home else r.view
    var gap=r.distance if at_home else r.remaining
    var chosen=(r.auto in [r.HOME,r.FLYBY]) if at_home else (r.auto==r.SIGHT)
    var close=at_home and r.near
    var joined=r.stamp and not at_home
    var waiting=chosen and not close
    var tone=SUNNY if chosen or joined else IVORY
    var name1="南风邮局" if at_home else r.PLACES[r.place]
    var k="postal@"+("home" if at_home else "wind")
    if joined:k=""
    var bg=UNDER if joined else Color("18455ade") if hover(k) else BIRD_INK
    var key=shortcut("T","Y") if at_home else shortcut("V","LB")
    var title1=("认路中" if waiting else "飞回去" if at_home else "捎阵风")+key
    if joined:title1="捎到了"
    if close:
        k="postal@start"
        title1="落到手上"+shortcut("E","A")
    box(x-156.,22.,312.,75.,bg,35,tone,1 if not chosen else 2,5)
    if at_home:art("mail",x-116.,60.,21.,IVORY,SUNNY)
    elif joined:wingpin(x-116.,60.,24.)
    else:postage(r.place,x-116.,60.,43.,1.,-.106,false)
    var label=name1+("   %d m"%roundi(gap) if not joined else "")
    word(label,x-79.,45.,19+large/2,IVORY,BOLD,LEFT,0,UNDER,170.)
    word(title1,x-79.,73.,19+large/2,SUNNY if not joined else IVORY,BOLD,LEFT,0,UNDER,192.)
    if joined:
        art("check",x+113.,59.,16.,SUNNY)
    else:
        var face=-r.offset(goal)
        var pivot=Vector2(x+116.,59.)
        dot(pivot.x,pivot.y,25.,BIRD_INK)
        dot(pivot.x,pivot.y,24.,Color("ffebb995"),1.3)
        var mark=[]
        for v in [Vector2(0.,-19.),Vector2(-11.,12.),Vector2(0.,7.),Vector2(11.,12.)]:
            mark.append(pivot+v.rotated(face))
        poly(mark,tone)
    if k:register(k,Rect2(x-156.,21.,312.,77.))

func journey_home(w):
    var r=w.road
    var paused=w.spin.pause
    if paused:
        toast_label("停在风里",cx,54.,21+large)
    else:
        locator(w,false,cx-171.)
        locator(w,true,cx+171.)
    if w.toast>.0:
        toast_label(w.alert,cx,139.,21+large,true)
    elif w.spin.fading>.0:
        toast_label("海风把白糖轻轻送回岸边。",cx,139.,19+large)
    if touch:
        if not paused:
            var base=w.origin if w.finger>=0 else Vector2(144.,H-142.)
            dot(base.x,base.y,75.,Color("18393739"))
            dot(base.x,base.y,73.,Color("fff7dd9a"),2.4)
            dot(base.x+w.steer.x*49.,base.y+w.steer.y*49.,24.,Color("fff6dccc"))
            for s in [-1.,1.]:
                middle("升" if s<.0 else "降",base.x,base.y+50.*s,18,IVORY,BOLD,3,UNDER)
            button("postal@brake","慢飞",W-282.,H-62.,139.,59.,2)
            button("postal@boost","拍翅",W-119.,H-73.,157.,82.,3,"wind",23+large)
    elif g.prefs.hints and (r.time<8.7 or paused):
        var walk="W 抬升   S 俯冲   A D 转向   空格拍翅   Shift 慢飞"
        if pad:walk="左摇杆转向、升降    X 拍翅    RB 慢飞"
        if paused:walk="拖动转镜头   滚轮拉近" if not pad else "右摇杆转镜头    左右键调距离"
        middle(walk,cx,H-51.,20+large/2,IVORY,BOLD,4,UNDER)
    var bottom=H-(181. if touch and not paused else 63.)
    var name1="postal@still"
    icon_button(name1,"play" if paused else "pause",W-69.,bottom,26.,false,("继续" if paused else "定格")+shortcut("R","L3"))
    icon_button("postal@camera","turn",W-185.,bottom,26.,false,"换镜头"+shortcut("F","R3"))
