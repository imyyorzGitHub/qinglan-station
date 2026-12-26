extends RefCounted
## Seven boats will take a mixed order of soda by the litre. Moving the
## collars only sets up the machine. Charge the head before you serve.
const Model=preload("res://systems/bottler.gd")
const Works=preload("res://actors/spritz.gd")
const BUYERS=["lan","pu","su","tao","gu","lin","lan"]
const TITLES=["水手的欢迎会","酸溜溜的信","花船巡游","新到的蜜桶","露天画展","磨坊的午休","最后一班船"]
const HELLO=[
    "我小时候也踩着这张矮凳。今天船上来了新水手，你调多少，我们就买多少。",
    "信袋里都是新口味的订单。双柠蜜，一升能卖六枚半！",
    "听说邮班订了双柠蜜。花船愿意每升再添一枚，你肯做吗？",
    "多亏你把水车修好。河岸边的花开了，今天多匀一勺蜜给你。",
    "写生的孩子跑了一上午，都吵着喝蜜露。我出三枚一升！",
    "磨坊忙着赶面粉呢。给大家送点清凉的，蜜露涨到三枚二了。",
    "清柠涨一角，蜜露涨两角。这班船上，还有个给你的包裹。"]
const AFTER=[
    "瞧，瓶盖上还有个小太阳。这一枚就归我啦。",
    "哎，信封上沾到蜜啦。送信的要换成小蜜蜂咯。",
    "杯子一举起来，水面上就多了一朵花。",
    "天一热，船钉都拿不住了。冰一下手，舒坦！",
    "那群小画家啊，一人画了一只冒泡的太阳。",
    "给你留了一小瓶。在井水里凉着呢。",
    "第一瓶的小太阳，我照着缝在伞上了。飞起来试试？"]
var g
var b
var art=Works.new()
var pump=preload("res://actors/press_bar.gd").new()
var balance=preload("res://systems/return_valve.gd").new()
var pollen=preload("res://systems/pollen.gd").new()
var phase=""
var route=0
var q=[0,0,0,0]
var base=[0,0,0,0]
var past=[]
# Pencil marks on the other tickets survive leafing through this visit.
# Only a sealed order is permanent or contributes to the till.
var drafts={}
var focus=0
var age=.0
var time=.0
var cursor=-1
var drag=-1
var start=Vector2.ZERO
var initial=[]
var on_handle=false
var grabbed=false
var aimed=0
var wake=.0
var hint=""
var cooldown=.0
var certificate
var index=0
var what
var engaged=false
var rubbed=false
var pressure=.0
var paid=0
var updated=false
var improvement=0
var first=false
var reveal=false
var last_stage=""
var book_page=0
var old_position
var old_rotation
var counter=preload("res://actors/proprietor.gd").new()
var souvenir=false
func setup(game):
    g=game
    b=game.book
    art.setup(g,g.town.pushcart)
    reset()
func attached():
    return phase!=""
func available():
    return b.home and b.phase in [b.WAIT,b.CLOSED] and not b.outdoor and not b.delivery and b.promenade!=1
func sign():
    if not b.home:return "看看海风汽水车"
    return "打开汽水车" if b.cellar.size()==Model.TRIPS else "接一单海风汽水"
func guide():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if not available():
        g.tell("妈妈回来后，咱们一起卖汽水。" if not b.home else "忙完手里的事再去码头吧。",2.69)
        return
    g.quest.seek("fountain",true)
func reset():
    if not is_instance_valid(art.root):return
    if attached():restore()
    phase=""
    var at=mini(b.cellar.size(),Model.TRIPS-1)
    art.selling=false
    art.change(at,Model.EMPTY)
    art.set_air(g.clock)
func reset_input():
    balance.reset_input()
    if pollen.active:pollen.clear_touch()
    rubbed=false
    if drag>=0 and phase=="dial" and initial:
        q=initial.duplicate()
        art.update_display(q)
    drag=-1
    engaged=false
    cursor=-1
    grabbed=false
func prompt(what,seconds=2.17):
    hint=what
    wake=seconds
func switch(stage,transition=.0):
    if phase=="balance" and stage=="dial":balance.frame.withdraw()
    elif stage!="dial" and stage!="balance":balance.frame.close()
    phase=stage
    cursor=-1
    age=.0
    wake=.0
    engaged=false
    grabbed=false
    g.hands.tab=""
    art.selling=stage=="dial"
    if transition>.0:g.fade=transition
func bill():
    return Model.pay(route,q)
func example():
    if route>0:return b.cellar[route-1].duplicate()
    return Model.EMPTY.duplicate()
func begin(flower_fair=false):
    if g.mode!="field":return
    if not available():
        guide()
        return
    g.state("fountain")
    drafts.clear()
    souvenir=false
    var h=g.hero
    old_position=h.body.position
    old_rotation=h.body.rotation.y
    g.hero.hold_still(.104)
    g.lens.aligning=false
    g.pets.waiting=true
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.crowd.anchored=true
    g.crowd.stand_back=true
    time=.0
    g.save_game(false)
    var s=mini(b.cellar.size(),Model.TRIPS-1)
    if flower_fair and s>=3:
        offer(2,false)
        pollen.visit(self)
    else:offer(s,b.cellar.size()<Model.TRIPS)
func offer(s,intro):
    pump.clear()
    release_actor()
    route=s
    q=example() if route>=b.cellar.size() else b.cellar[route].duplicate()
    if not Model.possible(route,q):q=Model.EMPTY.duplicate()
    base=q.duplicate()
    past=[]
    focus=0
    if drafts.has(route):
        var pencilled=drafts[route]
        q=pencilled[0].duplicate()
        past=pencilled[1].duplicate(true)
        focus=pencilled[2]
        drafts.erase(route)
    art.focus=focus
    paid=0
    improvement=0
    book_page=0
    reveal=false
    updated=false
    first=route>=b.cellar.size()
    art.change(route,q)
    certificate=Model.solve(route)
    if intro:
        switch("hello",.44)
        welcome()
    else:dial(true)
func welcome():
    counter.meet(self)
    g.sound.play("letter",-3.,1.133)
func restore():
    pollen.reset()
    balance.frame.close()
    reset_input()
    pump.clear()
    release_actor()
    g.crowd.stand_back=false
    g.crowd.anchored=false
    g.pets.waiting=false
    g.hero.body.show()
    g.hero.body.target=Vector3.ZERO
    g.hero.focus=Vector3.ZERO
    g.hero.body.pose("",.061)
    g.hero.body.smile_override=.0
    g.hero.body.talk=false
    g.hero.warp(old_position,old_rotation)
    art.selling=false
    art.change(mini(b.cellar.size(),Model.TRIPS-1),Model.EMPTY)
func leave():
    restore()
    drafts.clear()
    phase=""
    g.quest.cool=.42
    g.field(Works.ANGLE,.0)
    g.fade=.57
    g.quest.focus_targets()
    if souvenir:
        var key="长按跳跃" if g.touch else "按住 X" if g.hands.pad else "按住空格"
        g.tell("小太阳落在伞面上啦！" if b.wing else "码头上也起风了。",5.43,"站进气泡里，"+key+"试试新风口")
        souvenir=false
    g.save_game(false)
func dial(fade):
    pump.clear()
    release_actor()
    g.hero.body.hide()
    g.hero.body.talk=false
    g.hero.body.target=Vector3.ZERO
    switch("dial",.364 if fade else .0)
    book_page=0
    art.focus=focus
    art.update_display(q)
    art.flow(.0,true)
    art.front(true,balance.frame.RETRACT if balance.frame.closing else .0)
    if fade:g.sound.play("drawer",-5.,1.063)
    if fade and q!=base:prompt("刚才调的几杯，还替你留着呢。")
    elif fade and first and route>0 and q==b.cellar[route-1]:prompt("沿用上一船的调法，看看这次能卖多少。",3.983)
func set_cursor(k,say=false):
    if k<0 or k>=Model.number(route):return
    focus=k
    art.focus=k
    if say:g.sound.play("tap_shell",-9.21,.96+.045*k)
func remember(h):
    if h==q:return
    past.append(h.duplicate())
    if past.size()>42:past.pop_front()
func undo():
    if not past:return
    q=past.pop_back()
    art.update_display(q)
    g.sound.play("tuck",-4.,1.25)
    wake=.0
func replace(recipe):
    if not Model.possible(route,recipe) or recipe==q:return
    var copy=q.duplicate()
    q=recipe.duplicate()
    remember(copy)
    art.update_display(q)
    g.sound.play("tuck",-4.,.812)
    wake=.0
func select(k,goal,record=true):
    if phase!="dial" or k<0:return false
    if k>=Model.number(route):
        prompt("下一班船才送来双柠蜜的配方。")
        return false
    set_cursor(k)
    var cap=Model.maximum(route,q,k)
    var value=clampi(goal,0,cap)
    if goal>cap:
        var left=Model.spare(route,q)
        var need=Model.BLENDS[k]*(goal-q[k])
        var dry="柠檬和花蜜" if left.x<need.x and left.y<need.y else "柠檬" if left.x<need.x else "花蜜"
        prompt(dry+"不够了，调低另一杯，或试试「换一换」。",2.563)
    else:wake=.0
    if q[k]==value:
        if cooldown<=.0 and record:
            g.sound.play("cog2",-7.74,.941)
            cooldown=.217
        return false
    var was=q.duplicate()
    q[k]=value
    if record:remember(was)
    art.update_display(q)
    if cooldown<=.0 or record:
        var raising=value>was[k]
        g.sound.play("cog1" if raising else "cog2",-7.681,.964+.0026*value)
        if abs(value-was[k])>=5:g.sound.play("drop",-8.19,1.17+.1*k,.058)
        cooldown=.088
    return true
func nudge(by):
    select(focus,q[focus]+by)
func next_ticket(delta):
    var high=mini(b.cellar.size(),Model.TRIPS-1)
    if high==0:
        prompt("接完这单，下一班船就到了。")
        return
    if phase=="dial" and (past or q!=base):
        drafts[route]=[q.duplicate(),past.duplicate(true),focus]
    offer(posmod(route+delta,high+1),false)
func reopen():
    if phase in ["notes","served"]:dial(true)
func paper():
    if phase=="notes":
        if last_stage=="served":
            switch("served")
            return
        dial(false)
    elif phase in ["dial","served"]:
        last_stage=phase
        switch("notes")
        book_page=0
        choice(2)
        if route in [1,2]:choice(3)
        if route==3:choice(5)
        if route==6:choice(1)
        reveal=last_stage=="served"
        g.sound.play("letter",-4.,1.173)
func choice(which):
    index=which
    what=Model.what_if(certificate,index,0)
func change_sample(step_by):
    if phase!="notes":return
    if book_page!=2:return
    what=Model.what_if(certificate,index,what.moves+step_by if step_by else 0)
    g.sound.play("cog1" if step_by>=0 else "cog2",-5.,1.36)
func back():
    if phase==pollen.POST:
        pollen.back(self)
        return
    if drag>=0:
        reset_input()
        return
    match phase:
        "notes":paper()
        "balance":balance.finish(self)
        "charge":dial(true)
        "taste","release":collect()
        "dial":
            if q!=base:
                switch("back")
            else:leave()
        "back":dial(false)
        _:leave()
func command(action):
    if drag>=0:return
    if phase==pollen.POST and action not in ["hide","photo","keep"]:
        pollen.trigger(self,action)
        return
    if phase=="balance" and action not in ["hide","photo","keep","back"]:
        balance.action(self,action)
        return
    match action:
        "hide":g.hands.hidden=not g.hands.hidden
        "photo":g.picture()
        "keep":g.picture(true)
        "flowerboat":pollen.visit(self)
        "sail":
            if phase in ["dial","served"]:g.air.swap_peel()
        "back":back()
        "desk":
            if phase=="back":dial(false)
            elif phase=="charge":dial(true)
            else:reopen()
        "leave":leave()
        "old":
            if phase=="dial" and route>0:replace(example())
        "undo":
            if phase=="dial":undo()
        "clear":
            if phase=="dial":replace(Model.EMPTY)
        "less":
            if phase=="dial":nudge(-10)
        "more":
            if phase=="dial":nudge(10)
        "minus":
            if phase=="dial":nudge(-1)
        "plus":
            if phase=="dial":nudge(1)
        "balance":
            if phase=="dial":balance.begin(self)
        "notes":paper()
        "prev","next":
            var d=1 if action=="next" else -1
            if phase=="notes":
                book_page=posmod(book_page+d,3)
                reveal=true
                g.sound.play("notepaper",-5.,1.122)
            elif phase in ["dial","served"]:next_ticket(d)
        "compare":
            if phase!="notes":return
            reveal=true
            g.sound.play("tinkle",-5.,1.277)
        "adopt":
            if phase!="notes" or not reveal:return
            dial(false)
            replace(certificate.recipe)
        "cost","supply":
            if phase!="notes":return
            var choices=certificate.columns
            var step_by=1 if action=="supply" else -1
            choice(choices[posmod(choices.find(index)+step_by,choices.size())])
            g.sound.play("tap_shell",-5.,1.25)
        "less_sample":change_sample(-1)
        "more_sample":change_sample(1)
        "zero_sample":change_sample(0)
        "sample0","sample1","sample2","sample3","sample4","sample5":
            var j=int(action.right(1))
            if phase=="notes" and j in certificate.columns:
                choice(j)
                g.sound.play("tap_shell",-5.,1.25)
        "okay":
            match phase:
                "hello":dial(true)
                "back":dial(false)
                "dial":charge()
                "charge":engaged=true
                "taste","release":collect()
                "served":
                    if route<Model.TRIPS-1:offer(route+1,true)
                    else:leave()
                "notes":paper()
func press(code,n,shift=false):
    if drag>=0:return
    if phase==pollen.POST:pollen.press(self,code,n)
    elif code==KEY_G and pollen.available(self):pollen.visit(self)
    elif code in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]:command("okay")
    elif code==KEY_B:paper()
    elif code==KEY_H:g.hands.hidden=not g.hands.hidden
    elif code==KEY_V:command("sail")
    elif code in [KEY_P,KEY_Q]:g.picture(code==KEY_Q)
    elif phase=="balance":balance.press(self,code)
    elif code==KEY_X and phase=="back":leave()
    elif phase=="notes":
        if code in [KEY_A,KEY_LEFT]:command("prev")
        elif code in [KEY_D,KEY_RIGHT]:command("next")
        elif code==KEY_R:command("adopt")
        elif code==KEY_F:command("compare")
        elif code in [KEY_S,KEY_DOWN]:command("supply")
        elif code in [KEY_W,KEY_UP]:command("cost")
        elif code in [KEY_EQUAL,KEY_KP_ADD]:command("more_sample")
        elif code in [KEY_MINUS,KEY_KP_SUBTRACT]:command("less_sample")
        elif code==KEY_C:command("zero_sample")
        elif n>=0 and n<6:command("sample"+str(n))
    elif phase=="served":
        if code==KEY_R:reopen()
        elif code==KEY_LEFT:command("prev")
        elif code==KEY_RIGHT:command("next")
    elif phase=="dial":
        if n>=0 and n<4:select(n,q[n]+(-10 if shift else 10))
        elif code in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
            var delta=1 if code in [KEY_D,KEY_RIGHT] else -1
            set_cursor(posmod(focus+delta,Model.number(route)),true)
        elif code in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
            nudge((1 if code in [KEY_W,KEY_UP] else -1)*(1 if shift else 10))
        elif code in [KEY_EQUAL,KEY_KP_ADD]:nudge(1)
        elif code in [KEY_MINUS,KEY_KP_SUBTRACT]:nudge(-1)
        elif code in [KEY_Z,KEY_BACKSPACE]:undo()
        elif code==KEY_F:command("balance")
        elif code==KEY_C:command("old")
        elif code==KEY_R:command("clear")
        elif code==KEY_BRACKETLEFT:command("prev")
        elif code==KEY_BRACKETRIGHT:command("next")
func pad(button):
    if g.hands.tab!="" and button==JOY_BUTTON_A:
        g.hands.invoke(g.hands.tab)
        return
    if phase==pollen.POST:
        pollen.pad(self,button)
        return
    if phase=="served" and button==JOY_BUTTON_DPAD_UP and pollen.available(self):
        pollen.visit(self)
        return
    if phase=="balance":
        balance.pad(self,button)
        return
    match button:
        JOY_BUTTON_B:back()
        JOY_BUTTON_RIGHT_STICK:command("balance" if phase=="dial" else "keep")
        JOY_BUTTON_A:command("okay")
        JOY_BUTTON_X:
            if phase=="served":reopen()
            elif phase=="back":leave()
            elif phase=="notes":command("compare")
            elif phase=="dial":undo()
        JOY_BUTTON_Y:
            if phase=="notes" and reveal:command("adopt")
            else:paper()
        JOY_BUTTON_DPAD_RIGHT:press(KEY_RIGHT,-1)
        JOY_BUTTON_DPAD_LEFT:press(KEY_LEFT,-1)
        JOY_BUTTON_DPAD_UP:press(KEY_UP,-1)
        JOY_BUTTON_DPAD_DOWN:press(KEY_DOWN,-1)
        JOY_BUTTON_BACK:g.hands.hidden=not g.hands.hidden
        JOY_BUTTON_LEFT_SHOULDER:command("minus" if phase=="dial" else "less_sample" if phase=="notes" and book_page==2 else "prev")
        JOY_BUTTON_RIGHT_SHOULDER:command("plus" if phase=="dial" else "more_sample" if phase=="notes" and book_page==2 else "next")
        JOY_BUTTON_LEFT_STICK:command("zero_sample" if phase=="notes" else "sail" if phase=="served" else "clear")
func at(p):
    var lo=art.on_screen(Vector3(Works.x_of(0),.886,.183))
    var hi=art.on_screen(Vector3(Works.x_of(3),1.68,.183))
    if p.y>lo.y or p.y<hi.y:return -1
    var stride=(hi.x-lo.x)/3.
    var pos=roundi((p.x-lo.x)/stride)
    return pos if pos>=0 and pos<4 else -1
func roll(p,d,small=false):
    if phase==pollen.POST:
        if drag<0:pollen.trigger(self,"prev" if d>0 else "next")
        return
    if phase=="balance":
        command("rewind" if d>0 else "forward")
        return
    if phase!="dial" or drag>=0:return
    var k=at(p)
    if k<0:k=focus
    select(k,q[k]+d*(1 if small else 10))
func hover(p):
    if phase==pollen.POST:pollen.hover(p)
    cursor=at(p) if phase=="dial" else -1
func read_point(k,p):
    var from=art.on_screen(Vector3(Works.x_of(k),Works.GAUGE,.181))
    var up=art.on_screen(Vector3(Works.x_of(k),Works.GAUGE+80.*Works.STEP,.181))
    return 80.*(from.y-p.y)/(from.y-up.y)
func down(i,p,right_click):
    if drag>=0:return
    if phase==pollen.POST:
        pollen.take(self,i,p,right_click)
        return
    if phase=="balance":
        balance.take(self,i,p)
        return
    if phase=="hello":
        dial(true)
        return
    if phase=="charge":
        drag=i
        start=p
        return
    if phase!="dial":return
    var k=at(p)
    if k<0:return
    if k>=Model.number(route):
        prompt("双柠蜜的配方，阿浦搭下一班船送来。")
        return
    if right_click:
        select(k,q[k]-10)
        return
    set_cursor(k)
    start=p
    initial=q.duplicate()
    drag=i
    grabbed=false
    var mark=read_point(k,p)
    on_handle=absf(mark-q[k])<8.2
    aimed=roundi(mark)
func dragged(i,p):
    if drag!=i:return
    grabbed=true
    if phase==pollen.POST:
        pollen.drag(p)
        return
    if phase=="balance":
        balance.frame.drag(p.x-start.x)
        return
    if phase=="charge":
        rubbed=true
        pressure=clampf((p.y-start.y)/(.275*g.ui.height()),.0,1.)
        return
    if phase!="dial":return
    var goal=read_point(focus,p)
    if on_handle:goal+=initial[focus]-aimed
    goal=clampf(goal,.0,80.)
    if absf(goal-snappedf(goal,10.))<1.39:goal=snappedf(goal,10.)
    select(focus,roundi(goal),false)
func up(i,p,cancelled=false):
    if i!=drag:return
    drag=-1
    if phase==pollen.POST:
        pollen.drop(self,p,cancelled)
        return
    if phase=="balance":
        grabbed=false
        balance.release(self,p,cancelled)
        return
    if phase=="charge":
        engaged=not cancelled and (not grabbed or pressure>.636)
        rubbed=false
        grabbed=false
        return
    if phase!="dial":return
    if cancelled:
        q=initial.duplicate()
        art.update_display(q)
    elif grabbed:
        remember(initial)
    elif aimed>83 or aimed< -4 or on_handle:
        if aimed< -4:select(focus,q[focus]-10)
        else:select(focus,q[focus]+10)
    else:select(focus,roundi(aimed/10.)*10)
    grabbed=false
func charge():
    if bill()==0:
        prompt("先选一种口味，推起量筒上的铜环。")
        g.sound.play("pat",-3.8,.847)
        return
    if b.cellar.size()>route:
        var old=Model.pay(route,b.cellar[route])
        if old>=bill():
            updated=false
            paid=0
            improvement=0
            collect()
            return
    switch("charge",.339)
    pump.mount(art,q)
    pressure=.0
    rubbed=false
    g.sound.play("chain",-6.1,.916)
func seal():
    var was=Model.sales(b.cellar)
    first=route>=b.cellar.size()
    var credit=Model.turn_in(b,route,q)
    if credit<0:
        dial(false)
        return
    paid=credit
    if first and b.cellar.size()==Model.TRIPS:
        g.air.set_sail()
        souvenir=true
    improvement=Model.sales(b.cellar)-was
    updated=true
    base=q.duplicate()
    g.save_game(false)
    g.sound.play("pop",-2.,1.187)
    g.hands.controller.feel("glass")
    g.sound.play("fizz",-3.3,1.19,.104)
    switch("release",.0)
func collect():
    switch("served",.441)
    counter.receipt(self,.0,true)
    g.sound.play("impress",-3.63,1.239)
    if updated:g.sound.play("paid",-3.,1.,.324)
func release_actor():
    counter.away()
func step(dt):
    age+=dt
    time+=dt
    wake=maxf(.0,wake-dt)
    cooldown=maxf(.0,cooldown-dt)
    match phase:
        "hello":
            counter.greet(age,dt)
        "dial","back":
            if balance.frame.closing:balance.frame.return_to_bank(dt)
            art.front()
        "balance":balance.advance(self,dt)
        "punt":pollen.tick(self,dt)
        "charge":
            if engaged:pressure=minf(1.,pressure+dt/pump.DOWNSWING)
            elif not rubbed:pressure=move_toward(pressure,.0,dt*3.7)
            pump.pose(dt,pressure,.0)
            pump.zoom(.633*pressure)
            if engaged and pressure>=1.:seal()
        "release":
            pump.pose(dt,1.,age)
            pump.zoom(.633+.367*age/pump.RELEASE)
            if age>=pump.RELEASE:
                switch("taste",.31)
                counter.load_sale(self)
        "taste":
            counter.near(age,dt)
            if age>counter.SERVE:collect()
        "served":counter.receipt(self,dt)
        "notes":
            if counter.guest:counter.receipt(self,dt)
    art.flow(dt)
