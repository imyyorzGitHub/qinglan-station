extends Control
## Notebook view; app owns travel, saves and the application-level navigation.
const U=preload("res://ui/paper.gd")
const L=preload("res://core/linear.gd")
const Book=preload("res://lessons/book.gd")
const Attempt=preload("res://lessons/attempt.gd")
const Pier=preload("res://ui/pier.gd")
const Desk=preload("res://ui/desk.gd")
var app
var m:int
var s:int
var task:Dictionary
var step:Dictionary
var a:Attempt
var desk:Desk
var page:Control
var cover:Control
var message:Label
var strip:Panel
var submit:Button
var hint_btn:Button
var explanation:Control
var explained:=false
var previous:Button
var timer:Timer
var stage_started:=false
var pier:Pier
var hint_visible:=false
var parts:Array=[]
var ribbon:Control

func build(game,index:int,part:int):
    app=game
    m=index
    task=app.book[index]
    U.panel(self,34,32,1372,746,Color("#143e3a"),27,Color("#e6c585"),2,13)
    U.panel(self,42,40,1356,730,U.PAPER,21)
    U.panel(self,42,40,441,730,Color("#174f45"),19)
    U.fill(self,452,40,30,730,Color("#174f45"))
    U.fill(self,479,40,5,730,Color("#c79b5b"))
    U.fill(self,486,47,2,716,Color("#cdaf75"))
    U.fade(self,489,43,17,725,Color("#72451f1c"),U.CLEAR,true)
    U.line(self,75,122,370,Color("#c9c99058"))
    U.button(self,Book.STOPS[task.site],67,60,164,47,leave,"dark",18,"back",22)
    U.text(self,"委托  %02d / %02d"%[index+1,app.book.size()],254,63,192,39,17,U.PAPER,U.BOLD,U.RIGHT)
    U.text(self,task.name,76,141,374,55,34,U.PAPER,U.SERIF)
    U.text(self,task.id+"     "+task.topic,77,205,361,34,18,U.SUN,U.BOLD)
    U.note(self,task.intro,77,254,365,125,19,Color("#edf5e7"))
    U.circle(self,"close",1320,57,48,leave,"soft","返回站点  Esc")
    cover=U.node(self,70,360,388,387)
    page=U.node(self,523,60,841,695)
    timer=Timer.new()
    timer.one_shot=true
    timer.wait_time=.35
    add_child(timer)
    timer.timeout.connect(app.journal.write)
    open_step(part)

func open_step(index:int,clean:=false):
    close_pier()
    s=index
    step=task.steps[s]
    U.clear(page)
    U.clear(cover)
    if is_instance_valid(explanation):explanation.queue_free()
    explanation=null
    explained=false
    hint_visible=false
    app.journal.track(m,s)
    a=Attempt.new()
    var k=app.journal.key(m,s)
    var restored:Dictionary={} if clean else app.journal.draft.get(k,{})
    a.setup(step,restored)
    case_card()
    parts=[]
    var n:int=task.steps.size()
    for i in n:
        var d:=U.panel(page,3+47*i,15,38,7,U.MOSS if i<=s else Color("#ddd5bb"),5)
        parts.append(d)
    U.text(page,"第 %d / %d 步"%[s+1,n],n*47+13,0,173,34,16,U.MOSS,U.BOLD)
    if step.kind in ["ledger","tickets"]:
        U.button(page,"立体试排",396,-7,174,47,open_pier,"soft",17,"train",21)
    if s>0:previous=U.button(page,"上一步",649,-3,129,41,func():open_step(s-1),"ghost",16,"back")
    U.text(page,step.q,2,45,827,71,23,U.INK,U.BOLD,U.LEFT,true)
    desk=Desk.new()
    U.place(page,desk,0,129,830,410)
    desk.message.connect(feedback)
    desk.changed.connect(changed)
    desk.setup(a)
    strip=U.panel(page,0,547,830,70,Color("#f4eedc"),12)
    message=U.text(strip,"",16,0,798,69,17,U.BODY,U.FACE,U.LEFT,true)
    small_tip()
    U.button(page,"重置",0,633,133,54,reset,"soft",18,"reset")
    hint_btn=U.button(page,"提示",146,633,130,54,hint,"soft",18,"tip")
    U.button(page,"查手记",289,633,151,54,func():app.reference(m),"ghost",18,"book")
    submit=U.button(page,"核对方案" if step.kind in ["tickets","plot","ledger","range"] else "核对答案",567,629,263,60,validate,"primary",21,"tick",16)
    if restored.size()>0:feedback("已恢复这一步的草稿。左页是本轮题设，可以接着修改。",true)
    if stage_started and not app.journal.prefs.reduced:U.animate(page,.19,6)
    stage_started=true
    if step.kind in ["ledger","tickets"] and not app.test_mode:
        open_pier()

func open_pier():
    if is_instance_valid(pier) or explained or is_instance_valid(desk.editor):return
    if step.kind not in ["ledger","tickets"]:return
    pier=Pier.new()
    U.place(self,pier,0,0,1440,810)
    pier.build(self)
    page.visible=false
    app.sfx("letter")

func close_pier():
    if not is_instance_valid(pier):return
    if is_instance_valid(desk) and is_instance_valid(desk.editor):desk.close_number()
    remove_child(pier)
    pier.queue_free()
    pier=null
    page.visible=true
    desk.refresh()

func case_card():
    if a.model.is_empty():
        U.panel(cover,0,0,384,371,Color("#103f38"),15,Color("#669483"))
        U.icon(cover,"mail",19,17,27,U.SUN)
        U.text(cover,"来信摘录",57,11,236,39,18,U.SUN,U.BOLD)
        U.note(cover,step.ref,22,68,343,282,18,Color("#fff9de"))
        U.line(cover,21,56,341,Color("#75a79670"))
    else:
        var d:=a.model
        U.panel(cover,0,0,384,372,Color("#103e39"),15,Color("#739983"))
        U.text(cover,d.tag,17,7,354,32,18,U.SUN,U.BOLD)
        U.text(cover,"补贴上限  %s      曝光上限  %s"%[L.fmt(d.b[0]),L.fmt(d.b[1])],18,40,350,32,18,U.CREAM,U.BOLD)
        U.line(cover,17,79,350,Color("#7193859b"))
        for i in 4:
            U.text(cover,["动作","补贴","曝光","收益"][i],11+i*89,82,87,31,16,Color("#b3d7c7"),U.FACE,U.MID)
        for j in d.c.size():
            var e=[L.LABELS[j],str(L.COST[j][0]),str(L.COST[j][1]),L.fmt(d.c[j])]
            for i in 4:
                U.text(cover,e[i],11+i*89,113+26*j,87,26,17,U.PAPER,U.BOLD if i==3 else U.FACE,U.MID)
        U.line(cover,17,221,350,Color("#7193859b"))
        U.text(cover,"最大化收益，份数非负连续，无额外上限。",16,226,353,32,16,Color("#dbeddb"))
        U.text(cover,"初始 "+L.vec(d.x)+"    报价 "+L.vec(d.p),16,255,359,33,16,Color("#fbde99"),U.BOLD)
        U.note(cover,d.ref,16,296,353,72,16,U.CREAM)

func small_tip():
    var text_map={
        "choice":"选择一条结论，再核对答案。依据不足时，先检查比较的基准。",
        "rows":"每行选一项。可以反复修改，核对时会指出需要再想一想的行。",
        "tickets":"选择券卡后，底部会即时更新预算、覆盖和收益。负担过高时可以改为不发。",
        "plot":"绿色区域同时满足两条约束。先看右侧余量，再比较收益。点击网格也能选点。",
        "transpose":"点填空格，输入数字。不要把约束右端的资源上限和单份收益混淆。",
        "ledger":"用 ＋ 或 − 微调，点数字可直接输入小数。RC = 单份收益 − 资源估值。",
        "range":"固定 3D、4N。只要所有动作都被覆盖，且正投入动作恰好取等号，就能达界。",
        "report":"表内给出允许变化量，需从原收益系数出发。每行假设其余数据不变。",
        "resource":"两项上限都用满，余量为 0。此表只讨论改变资源上限、保持收益不变的情形。"
    }
    message.text=text_map.get(step.kind,"")
    tone_message(Color("#f4eedc"),U.BODY)

func tone_message(bg:Color,col:Color):
    strip.add_theme_stylebox_override("panel",U.box(bg,12))
    message.add_theme_color_override("font_color",col)
func feedback(t:String,good:bool=false):
    message.text=t
    if good:tone_message(Color("#e4efde"),U.DEEP)
    else:tone_message(Color("#fbe4d8"),U.RED)

func changed():
    if is_instance_valid(pier):pier.repaint()
    if not hint_visible:small_tip()
    app.journal.draft[app.journal.key(m,s)]=a.values.duplicate(true)
    app.journal.dirty=true
    timer.start()

func hint():
    hint_visible=not hint_visible
    if not hint_visible:
        small_tip()
        return
    app.journal.hint(m,s)
    app.sfx("letter")
    message.text=step.hint
    tone_message(Color("#fae6b2"),Color("#69431c"))

func reset():
    hint_visible=false
    a.reset()
    desk.setup(a)
    app.journal.draft.erase(app.journal.key(m,s))
    app.journal.write()
    small_tip()

func leave():
    if app.journal.dirty:app.journal.write()
    app.at_stop(task.site)

func validate():
    if explained or is_instance_valid(desk.editor):return
    hint_visible=false
    var problem:=a.evaluate()
    if not problem.is_empty():
        app.journal.failed(m,s)
        desk.refresh()
        feedback(problem)
        if is_instance_valid(pier):
            pier.advice=false
            pier.display(problem)
            return
        if not app.journal.prefs.reduced:
            var t:=strip.create_tween()
            for x in [5.,-4.,2.,0.]:t.tween_property(strip,"position:x",x,.046)
        return
    var first:bool=not app.journal.done(m)
    var final_step:bool=s==task.steps.size()-1
    app.journal.pass_step(app.book,m,s,a.values)
    if first and final_step:app.reflect()
    app.sfx("stamp" if final_step else "letter")
    explanation=U.node(self)
    explained=true
    var shade=U.fill(explanation,-1600,-1500,4600,3800,Color("#0a2428a6"))
    shade.mouse_filter=Control.MOUSE_FILTER_STOP
    var card=U.panel(explanation,305,171,830,466,U.PAPER,23,Color("#ebcd90"),3,14)
    U.panel(card,12,12,806,442,U.CLEAR,17,U.EDGE)
    U.stamp(card,task.site,43,36,125,125)
    U.text(card,"已收集邮戳   %02d / %d"%[app.journal.total(),app.book.size()] if final_step else "核对通过   %d / %d"%[s+1,task.steps.size()],192,38,457,37,18,U.MOSS,U.BOLD)
    U.text(card,task.name if final_step else "这一步成立",191,78,510,65,36,U.INK,U.SERIF)
    if final_step:
        var seal=U.mark(card,705,62,"达",U.RED,32)
        if not app.journal.prefs.reduced:
            seal.scale=Vector2.ONE*1.71
            seal.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(seal,"scale",Vector2.ONE,.31)
    else:U.icon(card,"ring",703,60,66,U.MOSS)
    U.line(card,51,169,728)
    U.text(card,step.why,53,181,725,144,21,U.BODY,U.FACE,U.LEFT,true)
    U.line(card,51,337,728)
    U.button(card,"回到站点",50,365,191,57,leave,"soft",19,"back")
    var cap:="下一步"
    if final_step:
        if app.journal.total()==app.book.size():cap="查看旅程回执"
        elif m+1>=app.book.size():cap="查看待答信"
        elif app.book[m+1].site!=task.site:cap="前往"+Book.STOPS[task.site+1]
        else:cap="下一封委托"
    U.button(card,cap,497,363,282,61,advance,"primary",20,"arrow")
    if not app.journal.prefs.reduced:U.animate(card,.23,19.)

func advance():
    if not explained:return
    if s+1<task.steps.size():
        app.sfx("letter")
        open_step(s+1)
    elif app.journal.total()==app.book.size():
        app.finish_postcard()
    elif m==app.book.size()-1:
        app.next_letter()
    elif app.book[m+1].site!=task.site:
        app.travel(task.site+1,true)
    else:
        app.study(m+1)

func handle(event:InputEventKey)->bool:
    if not event.pressed or event.echo:return false
    if desk.key_event(event):return true
    if is_instance_valid(pier) and not explained:return pier.handle(event)
    if event.keycode==KEY_ESCAPE:
        leave()
        return true
    if explained:
        if event.keycode==KEY_ENTER or event.keycode==KEY_KP_ENTER:advance()
        return true
    if event.keycode==KEY_V:
        open_pier()
        return true
    if event.keycode==KEY_H:
        hint()
        return true
    return false
