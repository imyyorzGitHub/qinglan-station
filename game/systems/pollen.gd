extends RefCounted
## A late order on Su's float. The daytime order and its current draft
## are left on the wagon, right down to the selected collar and undo list.
const Vessel=preload("res://actors/marigold.gd")
const Market=Vessel.Market
const Soda=Market.Stock
const SLOTS=Market.SEATS
const NOSPOT=-2
const PASSAGE=[
    ["阿穗","小满，你还记得小蜜号吗？"],
    ["小满","记得呀。咦？它头上那两朵花，今年怎么都不亮啦？"],
    ["阿穗","这船汽水能卖三十五枚。给两盏灯添油，还差一枚。"],
    ["阿穗","货郎还剩四罐蜜，一罐两枚。咱们买点儿试试？"]]
const AFTER=[
    ["阿穗","这下够啦。两盏灯，一盏照着前面，一盏照着回来的路。"],
    ["小满","小蜜号，去给晚归的人带路吧。"]]
const POST="punt"
var g
var hull=Vessel.new()
var market=Market.new()
var stage=""
var clock=.0
var index=0
var return_to=""
var focus=0
var hover1=-1
var held=-1
var origin=-1
var dest=NOSPOT
var picked=-1
var down_point=Vector2.ZERO
var target=Vector3.INF
var message=""
var duration=.0
var compare=0
var decision=0
var active=false
var marked=false

func available(s):
    return s.phase in ["served","dial"] and s.b.cellar.size()>=3 and not s.balance.frame.closing

func visit(s):
    if not available(s):return
    g=s.g
    return_to=s.phase
    s.release_actor()
    s.pump.clear()
    s.switch(POST,.457)
    g.hands.hidden=false
    active=true
    market.reset()
    decision=0
    index=0
    focus=0
    hover1=-1
    marked=false
    clear_touch()
    var host=s.counter
    host.stand(s,"su")
    host.sign=-1.
    host.man.pose("listen",1.436)
    host.worker.pose("wave",1.347)
    host.worker.mood="happy"
    host.man.mood="calm"
    speak(s)
    g.sound.play("bee",-7.97,1.028,.326)

func change(next):
    stage=next
    clock=.0
    duration=.0
    g.hands.tab=""
    g.hands.hovering=""

func speak(s):
    change("talk")
    var host=s.counter
    var hero=host.man
    var su=host.worker
    host.talk=PASSAGE[index][1].length()*.14+.446
    if index==1:
        hero.pose("tip",1.719)
        su.pose("listen",1.6)
    if index==2:
        su.pose("hand",1.594)
        hero.pose("listen",1.8)
    if index==3:
        s.release_actor()
        hero.hide()
        hull.open(s.art,market.places)
    if index>0:g.sound.play("letter",-9.24,1.22)
    story_view(s,true)

# The two reverse angles stay on the beach side of the line. The fourth
# line is heard over the old boat. The first close-up after the purchase
# returns to exactly those same dark flowers, now lit.
func story_view(s,cut=false):
    var push=.0 if g.prefs.reduced else smoothstep(.0,3.337,clock)
    match index:
        0:s.counter.bay_view(clock,cut)
        1:
            var child=s.art.root.to_local(g.crowd.eye("man"))
            s.art.shot(Vector3(.362+.071*push,child.y+.121,2.335-.12*push),
                    child+Vector3(.091,-.069,.0),39.26,cut)
        2:
            var su=s.art.root.to_local(g.crowd.eye("su"))
            s.art.shot(Vector3(-.441-.056*push,su.y-.096,2.396-.091*push),
                    su+Vector3(-.112,-.073,.0),39.1,cut)
        3:
            hull.shot(Vector3(-.92+.547*push,1.231+.216*push,2.274+.086*push),
                    Vector3(-.621+.31*push,.441,.041),36.762,cut)

func next_line(s):
    if stage=="talk":
        if index+1==PASSAGE.size():start(s)
        else:
            index+=1
            speak(s)
    elif stage=="after":
        if index==0:
            index=1
            clock=.0
        else:run(s)

func start(s):
    if stage!="talk":return
    s.release_actor()
    g.hero.body.hide()
    g.fade=.443
    if not hull.active:hull.open(s.art,market.places)
    else:hull.shot(hull.EYE,hull.AIM,hull.FOV,true)
    change("mix")
    g.sound.play("splash2",-9.7,.914)
    g.sound.play("china",-6.08,1.162,.394)

func reset():
    if not active:return
    flotilla.stop()
    hull.release()
    clear_touch()
    active=false
    stage=""
func close(s):
    if not active:return
    reset()
    s.drag=-1
    s.grabbed=false
    g.hands.hidden=false
    if return_to=="served":
        s.release_actor()
        s.switch("served",.437)
        s.counter.receipt(s,.0,true)
    else:s.dial(true)
    g.sound.play("drawer",-5.76,.954)

func explain(msg,seconds=2.83):
    message=msg
    duration=seconds

func purse():
    if stage=="compare":
        change("mix")
        g.sound.play("letter",-7.8,1.019)
    elif stage=="mix":
        compare=market.count(market.places)
        change("compare")
        g.sound.play("letter",-6.134,1.187)

func receipt(n):
    compare=clampi(n,0,Market.JARS)
    g.sound.play("tap_shell",-7.16,.996+.079*compare)

func more(jar,seat):
    if jar<0:
        explain("四罐都用上啦。把一杯拖回木盘，能退掉那罐蜜。")
        return
    if not market.choose(jar,seat):return
    decision+=1
    if seat>=0:focus=seat
    after_move(false)
func after_move(undo):
    hull.animate(market,target.is_finite())
    hover1=-1
    held=-1
    var n=market.count(market.places)
    var change1=Market.difference(market.places)-Market.difference(market.before)
    var spot=market.aim
    var old=market.before[market.picked]
    var words="多剩 "+Soda.total(change1)+" 枚" if change1>=0 else "少剩 "+Soda.total(-change1)+" 枚"
    var how="花蜜退回小木盘。"
    if spot>=Market.SPLIT:how="多一杯蜜露，卖 1.5 枚。"
    if spot in [0,1]:how="一壶双柠蜜改成两瓶柠檬蜜。"
    if spot>=0 and old>=0:how="换个地方用，不多买蜜。"
    if spot<0 and n==0:how="又回到阿穗备的那一船。"
    if undo:how="退回上一步。"
    explain(how+"  "+words+"。",2.66)
    if market.lights(market.places)==2:
        g.sound.play("bell",-8.83,1.438,.91)
        explain("灯油够了！把小蜜号推离岸边吧。",3.001)
    if n>2 and spot>=Market.SPLIT and change1<0 and market.places.has(0) and market.places.has(1):
        explain("两壶都换完了。这罐只能做蜜露，倒少剩半枚。",3.443)
func undo():
    if market.undo():after_move(true)
    else:explain("木盘上还有四罐蜜。",1.316)
func reset_places():
    hull.clear_palm()
    clear_touch()
    market.reset()
    hull.settled(market.places)
    g.sound.play("tuck",-6.217,.842)
    explain("四罐都送回原处啦。",1.88)

func select_slot(k):
    if k<0 or k>=SLOTS:return
    focus=k
    hover1=-1
    marked=true
    var j=market.places.find(k)
    if j!=-1:
        more(j,-1)
        return
    j=held if held>=0 and market.places[held]==-1 else market.places.find(-1)
    more(j,k)

func state_hint():
    if duration>.0:return message
    if stage=="mix" and not g.prefs.hints:return ""
    if held>=0:return "想拿这罐蜜做什么？点一把红壶或一只空杯。"
    var n=market.count(market.places)
    if dest in [0,1]:return "双柠蜜   7.5 枚      加一罐蜜     柠檬蜜   5 枚 × 2"
    if dest>=2:return "一罐花蜜    调一杯蜜露     能卖 1.5 枚"
    if dest==-1:return "放回木盘就能退这罐蜜。"
    if market.lights(market.places)==2:return "两盏灯都亮啦。多剩的一枚，正好够灯油。"
    if n>=3:return "试试把一杯拖回木盘。"
    if n and not (market.places.has(0) or market.places.has(1)):return "空杯只能装蜜露。把这杯拖到红壶试试。"
    if decision>1:return "还差半枚就够灯油啦。" if market.lights(market.places)==1 else "点调好的汽水，可以退这罐蜜。"
    if g.hands.pad:return "左右选壶或杯，按 A 添蜜，再按一次退回。"
    if not g.touch:return "把蜜罐拖到红壶或空杯里，也可以按 1 到 6。"
    return "把蜜罐拖到红壶或空杯里，点一下也可以。"

func spot_at(p,dragging):
    var nearest=INF
    var where=-1
    for k in SLOTS:
        var c=hull.point(Vessel.cap(k))
        var right=hull.point(Vessel.cap(k)+Vector3.RIGHT*.10)
        var step1=right.distance_to(c)
        var tolerance=Vector2((1.849 if k<2 else 1.027)*step1,1.711*step1)
        if dragging:tolerance+=Vector2(12.,21.)
        var d=((p-c)/tolerance).length()
        if d<1.034 and d<nearest:
            where=k
            nearest=d
    return where

func pot_at(p):
    var nearest=INF
    var where=-1
    for i in 4:
        var center=Vessel.pot(i)+Vector3.UP*.108
        var c=hull.point(center)
        var w=c.distance_to(hull.point(center+Vector3.RIGHT*.144))
        var d=((p-c)/Vector2(w,w*1.246)).length()
        if d<=1. and d<nearest:
            where=i
            nearest=d
    return where
func cap_focus():
    if dest>=0:return dest
    if picked>=0 and target.is_finite():return -1
    if hover1>=0:return hover1
    return focus if marked or g.hands.pad else -1
func clear_touch():
    held=-1
    clear_finger()
func clear_finger():
    target=Vector3.INF
    origin=-1
    dest=NOSPOT
    picked=-1
    hull.clear_palm()
func take(s,i,p,other):
    if stage=="float":
        flotilla.cast(p)
        return
    if stage!="mix":
        if stage in ["talk","after"]:next_line(s)
        return
    if other:
        undo()
        return
    var j=pot_at(p)
    var k=spot_at(p,false)
    if j<0 and k<0:
        held=-1
        clear_finger()
        return
    s.drag=i
    s.grabbed=false
    down_point=p
    origin=k
    if k>=0:
        picked=market.places.find(k)
        if picked<0:picked=held if held>=0 else market.places.find(-1)
    elif market.places[j]==Market.FREE:picked=j
    else:picked=-1
    dest=NOSPOT
    target=Vector3.INF
func drag(p):
    if picked<0:return
    var where=spot_at(p,true)
    if where>=0 and market.movable(picked,where):
        if dest!=where:
            g.sound.play("tap_shell",-10.634,.94+.042*where)
            g.hands.controller.feel("glass",.291)
        dest=where
    elif market.places[picked]!=-1 and pot_at(p)>=0:dest=Market.FREE
    else:dest=NOSPOT
    target=hull.at_cursor(p)
    if target.is_finite():hull.carry(picked,target,dest)
    duration=.0
func drop(s,p,cancel):
    if not cancel:
        if s.grabbed and picked>=0:
            drag(p)
            if dest!=NOSPOT:more(picked,dest)
            elif spot_at(p,true)>=0:explain("一处用一罐就够啦。",1.682)
        elif not s.grabbed:
            if origin>=0:
                if spot_at(p,false)==origin:select_slot(origin)
            elif picked>=0:
                held=picked if held!=picked else -1
                g.sound.play("ceramic",-6.83,1.038)
                duration=.0
            elif pot_at(p)>=0:
                var j=pot_at(p)
                if market.places[j]>=0:more(j,-1)
    s.grabbed=false
    clear_finger()

func hover(p):
    if stage=="mix" and picked<0:hover1=spot_at(p,false)

func advance_focus(by):
    marked=true
    held=-1
    hover1=-1
    focus=posmod(focus+by,SLOTS)
    g.sound.play("tap_shell",-8.,.938+.047*focus)

func enter(s):
    if stage=="talk" or stage=="after":next_line(s)
    elif stage=="mix":select_slot(focus)
    elif stage=="compare":purse()
    elif stage=="float":scatter()

func back(s):
    if s.drag>=0:
        clear_touch()
        s.grabbed=false
        s.drag=-1
    elif stage=="compare":purse()
    elif stage=="mix" and held>=0:held=-1
    elif stage=="after":
        run(s)
    else:close(s)

func trigger(s,action):
    if action=="okay":enter(s)
    elif action=="back":back(s)
    elif action=="desk":close(s)
    elif action=="skip":
        if stage=="talk":start(s)
        elif stage=="after":run(s)
    elif action=="notes":purse()
    elif stage=="float":
        if action=="again":start_again(s)
        elif action=="cast":scatter()
        elif action in ["prev","next"]:watch(1 if action=="next" else -1)
    elif stage=="mix":
        match action:
            "prev","next":advance_focus(1 if action=="next" else -1)
            "undo":undo()
            "clear":reset_places()
            "cast":launch(s)
            "again":
                if g.book.flowerboat:run(s,true)
    elif stage=="compare":
        if action in ["prev","next"]:receipt(compare+(1 if action=="next" else -1))
        if action.begins_with("fee"):receipt(int(action.right(1)))

func press(s,code,n):
    if code in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:enter(s)
    elif code in [KEY_H,KEY_P,KEY_Q]:
        if code==KEY_H:g.hands.hidden=not g.hands.hidden
        else:g.picture(code==KEY_Q)
    elif code==KEY_SPACE:
        if stage=="mix":launch(s)
        else:enter(s)
    elif code==KEY_B:purse()
    elif code in [KEY_LEFT,KEY_A,KEY_UP,KEY_W]:trigger(s,"prev")
    elif code in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S]:trigger(s,"next")
    elif code in [KEY_BACKSPACE,KEY_Z]:trigger(s,"undo")
    elif code==KEY_R:trigger(s,"again" if stage=="float" else "clear")
    elif code==KEY_F:trigger(s,"again" if stage=="mix" else "skip")
    elif stage=="compare":
        if code in [KEY_0,KEY_KP_0]:receipt(0)
        elif n>=0 and n<Market.JARS:receipt(n+1)
    elif stage=="mix" and n>=0:select_slot(n)
func pad(s,key):
    if key==JOY_BUTTON_B:
        back(s)
        return
    if s.drag>=0:return
    match key:
        JOY_BUTTON_A:enter(s)
        JOY_BUTTON_X:trigger(s,"again" if stage=="float" else "undo")
        JOY_BUTTON_Y:trigger(s,"cast" if stage=="mix" else "skip")
        JOY_BUTTON_LEFT_STICK:trigger(s,"clear")
        JOY_BUTTON_RIGHT_STICK:trigger(s,"notes")
        JOY_BUTTON_BACK:g.hands.hidden=not g.hands.hidden
        JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_LEFT_SHOULDER:trigger(s,"prev")
        JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_RIGHT_SHOULDER:trigger(s,"next")

func chat(s,dt):
    var host=s.counter
    var h=host.man
    var a=host.worker
    if index==3:
        hull.update(dt)
        story_view(s)
        if g.prefs.autoplay and clock>=maxf(2.35,host.talk+.982):next_line(s)
        return
    story_view(s)
    var main=index==1
    var talking=clock>.129 and clock<host.talk
    h.talk=main and talking
    a.talk=(not main) and talking
    h.mood="consider" if index>=2 else "surprise" if main else "happy"
    a.mood="concern" if index==2 else "hope" if index>=3 else "happy"
    h.smile_override=.12 if index>=2 else .291
    a.smile_override=.243 if index<2 else .076
    var lean=.0
    if index in [1,2]:lean=smoothstep(.893,1.317,clock)*(1.-smoothstep(2.328,2.929,clock))
    var first=g.crowd.eye("su")
    var other=g.crowd.eye("man")
    var spot=s.art.where(Vector3(.031,.96,.584))
    h.target=first.lerp(spot,lean*.802)
    a.target=other.lerp(spot,lean*.644)
    h.tick(dt,.0)
    a.tick(dt,.0)
    if g.prefs.autoplay and clock>=maxf(2.35,host.talk+.982):next_line(s)

func launch(s):
    if stage!="mix":return
    if Market.lights(market.places)<2:
        if g.book.flowerboat:run(s,true)
        else:
            var n=3600-Market.sales(market.places)+Market.expense(market.places)
            explain("灯油还差 "+Soda.total(n)+" 枚。换一罐试试，阿穗还没收钱。",2.771)
            g.sound.play("pat",-6.83,.962)
        return
    clear_touch()
    if not g.book.flowerboat:
        g.book.flowerboat=true
        g.save_game(false)
    index=0
    change("after")
    g.sound.play("chime",-6.01,1.187,.174)
    g.hands.controller.feel("gold",.78)
    hull.settled(market.places)
    hull.update(.0)
    hull.shot(Vector3(-.92,.941,1.231),Vector3(-1.103,.612,.0),39.466,true)
    g.fade=.346
func start_again(s):
    flotilla.stop()
    change("mix")
    clear_touch()
    hull.open(s.art,market.places)
    g.fade=.423
    g.sound.play("letter",-4.167,.862)
func tick(s,dt):
    clock+=dt
    duration=maxf(.0,duration-dt)
    match stage:
        "talk":chat(s,dt)
        "after":
            hull.update(dt)
            var ease1=.0 if g.prefs.reduced else smoothstep(.0,3.63,clock)
            if index==0:
                hull.shot(Vector3(-.92+.061*ease1,.941,1.231),Vector3(-1.103,.612,.0),39.466)
            else:
                if clock<dt+.001:hull.shot(Vector3(1.731,.917,2.491),Vector3(.0,.361,.063),32.111,true)
                else:hull.shot(Vector3(1.731,.917+.166*ease1,2.491),Vector3(.0,.361,.063),32.111)
            if g.prefs.autoplay and clock>=3.981:next_line(s)
        "mix","compare":
            var lifted=target
            if stage=="mix" and not target.is_finite() and held>=0 and picked<0:
                lifted=hull.pot(held)+Vector3.UP*.041
                hull.carry(held,lifted,-1)
            elif not target.is_finite() and hull.grab>=0:hull.clear_palm()
            hull.update(dt,cap_focus() if stage=="mix" else -1,lifted)
            hull.shot(hull.EYE,hull.AIM,hull.FOV)
        "float":flotilla.every(dt)

var flotilla=preload("res://actors/pollen_drift.gd").new()
func run(s,repeat=false):
    if repeat and not g.book.flowerboat:return
    clear_touch()
    if repeat:hull.settled([0,1,-1,-1])
    change("float")
    flotilla.start(hull)
    g.fade=.379

func scatter():
    flotilla.cast()
func watch(by):
    flotilla.set_camera(by)
