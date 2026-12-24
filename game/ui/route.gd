extends Control
const U=preload("res://ui/paper.gd")
const Book=preload("res://lessons/book.gd")
const Ornament=preload("res://ui/ornament.gd")
var app
var station:=-1
var showing_log:=false
var group:=0
var list:Control

func map_view(game):
    app=game
    var outer=U.panel(self,69,51,1302,709,U.PAPER,24,Color("#bf9d6b"),3,15)
    U.panel(outer,11,11,1280,687,U.CLEAR,16,U.EDGE)
    U.icon(outer,"map",50,43,39,U.MOSS,1.9)
    U.text(outer,"海风集市",107,24,380,71,37,U.INK,U.SERIF)
    U.text(outer,"选一处地标，查看当地的委托。",52,94,580,37,19,U.SOFT)
    U.text(outer,"已收集   %d / %d   枚邮戳"%[app.journal.total(),app.book.size()],746,43,405,42,20,U.MOSS,U.BOLD,U.RIGHT)
    U.circle(outer,"close",1199,38,54,app.return_main,"soft","关闭地图  Esc")
    U.line(outer,47,144,1207)
    var map=Ornament.new()
    map.mode="map"
    map.mouse_filter=Control.MOUSE_FILTER_IGNORE
    U.place(outer,map,31,157,1240,411)
    for i in 4:
        var pt:Vector2=map.anchors[i]
        var box=U.button(map,"",pt.x-143,pt.y-164,286,284,func():app.at_stop(i),"invisible",18,"",24)
        var count:int=app.journal.count(Book.RANGES[i])
        var full:bool=count==Book.RANGES[i].size()
        U.stamp(box,i,54,-4,178,178)
        var signboard=U.panel(box,28,167,230,49,U.PINE if not full else Color("#ae512e"),23,U.PAPER,2,3)
        U.text(signboard,"%02d   %s"%[i+1,Book.STOPS[i]],0,0,230,48,21,U.PAPER,U.BOLD,U.MID)
        U.text(box,Book.FIELDS[i],5,223,276,31,18,U.INK,U.BOLD,U.MID)
        U.text(box,"%d / %d    封委托"%[count,Book.RANGES[i].size()],3,256,280,28,16,U.SOFT,U.FACE,U.MID)
        if full:U.mark(box,207,95,"达",U.RED,20)
        elif app.journal.next_open(app.book) in Book.RANGES[i]:
            U.panel(box,194,19,60,31,Color("#f5c160"),14,U.PAPER)
            U.text(box,"下一站",193,18,62,32,15,U.DEEP,U.BOLD,U.MID)
    U.line(outer,47,582,1207)
    U.button(outer,"回到小镇",50,609,191,56,func():app.travel(),"soft",19,"pin")
    U.button(outer,"学习手记",260,609,192,56,func():app.log_screen(),"soft",19,"book")
    U.button(outer,"课程大纲",471,609,192,56,func():app.popup().syllabus(),"soft",19,"flag")
    U.button(outer,"待答信  3.S3",954,605,291,60,func():app.next_letter(),"primary",19,"mail")

func stop_view(game,i:int):
    app=game
    station=i
    var done:int=app.journal.count(Book.RANGES[i])
    var bg=U.panel(self,578,42,799,727,U.PAPER,23,U.EDGE,3,14)
    U.panel(bg,10,11,778,703,U.CLEAR,16,U.EDGE)
    U.stamp(bg,i,31,26,138,135)
    U.text(bg,"第 %d 站     %s"%[i+1,Book.FIELDS[i]],194,40,464,40,19,U.MOSS,U.BOLD)
    U.text(bg,Book.STOPS[i],191,78,462,61,36,U.INK,U.SERIF)
    U.circle(bg,"close",701,39,52,func():app.travel(),"soft","返回小镇  Esc")
    U.note(bg,Book.LETTERS[i],46,175,698,70,20,U.BODY)
    U.line(bg,44,250,709)
    var y:=269.
    var n:int=Book.RANGES[i].size()
    var rh:=81 if n==4 else 102
    for idx in Book.RANGES[i]:
        var task:Dictionary=app.book[idx]
        var earned:bool=app.journal.done(idx)
        var progress:int=app.journal.current(idx)
        var row=U.button(bg,"",43,y,711,rh-10,func():app.study(idx),"chosen" if idx==app.journal.next_open(app.book) else "paper",20,"",13)
        var h:float=row.size.y
        U.text(row,"%02d"%(idx+1),8,0,75,h,24,U.MOSS,U.SERIF,U.MID)
        U.fill(row,86,15,1,h-30,U.EDGE)
        U.text(row,task.name,111,0,220,h,21,U.INK,U.BOLD)
        U.text(row,task.topic,333,0,212,h,16,U.SOFT)
        if earned:
            U.mark(row,592,(h-41)*.5,"达",U.RED,18)
        else:
            U.text(row,"第 %d 步"%(progress+1) if progress>0 else "%d 步"%task.steps.size(),548,0,99,h,16,U.MOSS,U.BOLD,U.MID)
        U.icon(row,"go",660,(h-25)*.5,25,U.MOSS)
        y+=rh
    U.line(bg,44,604,709)
    U.button(bg,"选关地图",42,629,186,55,app.map_screen,"soft",18,"map")
    U.text(bg,"本 站",337,626,70,58,17,U.SOFT,U.BOLD)
    U.text(bg,"%d / %d"%[done,n],402,626,83,58,22,U.MOSS,U.BOLD,U.MID)
    if i<3:
        U.button(bg,"去下一站",553,628,200,57,func():app.travel(i+1,true),"primary",19,"arrow")
    else:
        U.button(bg,"待答信",553,628,200,57,app.next_letter,"primary",19,"mail")
    U.button(self,"海风小径",56,48,198,59,func():app.travel(),"glass",19,"back",30)
    if not app.journal.prefs.reduced:U.animate(bg,.224,11)

func log_view(game,initial:int):
    app=game
    showing_log=true
    group=initial
    var bg=U.panel(self,80,48,1280,714,U.PAPER,23,U.EDGE,3,14)
    U.panel(bg,10,10,1260,694,U.CLEAR,15,U.EDGE)
    U.icon(bg,"book",54,45,37,U.MOSS)
    U.text(bg,"学习手记",108,30,375,63,35,U.INK,U.SERIF)
    U.text(bg,"本地邮戳    %d / %d     ·     猫咪来信    %d / 3"%[app.journal.total(),app.book.size(),app.journal.cats.size()],527,41,589,44,19,U.MOSS,U.BOLD,U.RIGHT)
    U.circle(bg,"close",1178,35,54,app.return_main,"soft","返回  Esc")
    U.line(bg,50,109,1182)
    list=U.node(bg,49,126,1183,467)
    U.line(bg,49,599,1183)
    U.button(bg,"选关地图",49,623,193,55,app.map_screen,"soft",19,"map")
    U.button(bg,"随身存档",258,623,192,55,func():app.popup().archives(),"soft",19,"save")
    U.text(bg,"邮戳只记录本地复习，原课程进度保持不变。",475,619,475,60,17,U.SOFT)
    if app.journal.total()==app.book.size():
        U.button(bg,"旅程回执",963,619,267,61,app.finish_postcard,"primary",20,"mail")
    else:
        U.button(bg,"查看 3.S3 待答信",963,619,267,61,app.next_letter,"primary",20,"mail")
    draw_log()

func draw_log():
    U.clear(list)
    for i in 4:
        U.button(list,Book.STOPS[i],i*300,0,281,53,func():group=i;draw_log(),"primary" if group==i else "soft",19)
    U.stamp(list,group,8,66,271,244)
    U.text(list,Book.FIELDS[group],0,312,284,48,24,U.DEEP,U.SERIF,U.MID)
    U.text(list,Book.BRIEF[group],0,366,285,98,17,U.SOFT,U.FACE,U.MID,true)
    U.text(list,"委托",328,75,270,38,16,U.SOFT,U.BOLD)
    for i in 3:U.text(list,["提示步数","重试次数","复习状态"][i],693+i*125,75,145,38,16,U.SOFT,U.BOLD,U.MID)
    var y:=124.
    for idx in Book.RANGES[group]:
        var m=app.book[idx]
        var stats=app.journal.stats(app.book,idx)
        var row=U.button(list,"",303,y,880,72,func():app.study(idx),"paper",18)
        U.text(row,"%02d    %s"%[idx+1,m.name],24,0,233,71,21,U.INK,U.BOLD)
        for s in m.steps.size():
            if app.journal.solved.has(app.journal.key(idx,s)):
                U.button(row,"复盘",253,13,122,46,func():app.popup().review(idx),"soft",17,"book")
                break
        for j in 2:U.text(row,str(stats[j]),390+j*125,0,145,70,20,U.MOSS,U.BOLD,U.MID)
        var status:="未开始"
        if app.journal.done(idx):status="已盖章"
        elif app.journal.current(idx)>0 or stats[0]>0 or stats[1]>0 or app.journal.draft.has(app.journal.key(idx,0)):status="进行中"
        U.text(row,status,640,0,145,71,18,U.RUST if status=="已盖章" else U.MOSS,U.BOLD,U.MID)
        U.icon(row,"go",819,23,25,U.MOSS)
        y+=86
    if Book.RANGES[group].size()<4:
        U.text(list,"点委托可以重做，点「复盘」查看自己通过时的方案。",318,395,822,49,17,U.SOFT)

func key_event(e:InputEventKey)->bool:
    if e.keycode==KEY_ESCAPE:
        app.return_main()
        return true
    if e.keycode>=KEY_1 and e.keycode<=KEY_4:
        var i=e.keycode-KEY_1
        if showing_log:
            group=i
            draw_log()
        elif station<0:app.at_stop(i)
        elif i<Book.RANGES[station].size():app.study(Book.RANGES[station][i])
        return true
    return false
