extends RefCounted
## Evening tea. The actual last pastry and the same two actors move to the
## folding table. Their world routes and the player save point stay intact.
const Service=preload("res://actors/tea_table.gd")
const BEACH=[Vector2(-9,25),Vector2(13,24),Vector2(-5,24),Vector2(-9,23),Vector2(14,25),
    Vector2(0,22),Vector2(13,23),Vector2(-2,21),Vector2(-14,24),Vector2(-8,22),Vector2(-3,20)]
const DURATIONS=[4.91,4.071,4.796,4.954,3.878]
const TAP=.304
var g
var mom
var b
var child
var lan
var return_spot
var return_angle
var old=[]
var pitch=Vector3.INF
var family=[]
var service
var task=0
var running=false
var auto=false
var brief=.0
var pointer=-1
var start
var toward
var directed=.0
var time=.0
var t=.0
var age=.0
var inclination=1.
var saying=""
var speaker=-1
var food=""
var answer=0
var saved=false
var later=false
var orbit=Vector2.ZERO
var manual=Vector2.ZERO
var closeness=.0
var range_goal=.0
var cues={}
var pouring
var seated=false
# A breath of wind at each end of the table. The two crossings are
# entirely optional and never skip a pour or the choice of a toast.
var wind_time=-1.
var trips=0
var hull=""

func can_launch():
    return seated and service.ship!=null and not running and wind_time<.0 and (task!=4 or later or age>12.311)
func launch():
    if not can_launch():return
    wind_time=.0
    trips+=1
    manual=Vector2.ZERO
    range_goal=.0
    g.sound.play("tuck",-5.126,1.284)

func cruise(dt):
    var old_t=wind_time
    wind_time+=dt
    for i in 2:
        var onset=departure(i)
        if old_t<onset and wind_time>=onset:g.sound.play("blow",-1.687,1.284 if i==0 else 1.047)
        if old_t<onset+.172 and wind_time>=onset+.172:g.sound.play("spread",-3.916,1.084 if i==0 else .936)
    if wind_time>=(7.636 if trips==1 else 5.167):wind_time=-1.

func departure(i):
    return (1.4+2.759*i) if trips==1 else (.621+2.168*i)

func setup(game):
    g=game
    mom=g.crowd.people.lan
    b=g.book
    lan=mom.actor
    child=g.hero.body
    family=[child,lan]
func by_the_sea():
    if g.modal!="finish":return
    g.panel("")
    if g.mode!="field" or not b.home:return
    if b.table_at()>=0:
        g.quest.seek("gift"+str(b.table_at()),true)
        return
    # Check both the walk and the proposed placement. A player may have
    # already planted a garden at the water's edge.
    var y=g.yard
    y.angle=PI
    y.selected=b.TABLE
    pitch=Vector3.INF
    for c in BEACH:
        var p=g.land.at(c.x,c.y)
        var stand=g.land.at(c.x,c.y-2.)
        if y.reason(p,stand)!="" or not g.nav.navigable(stand,.35):continue
        if not g.hero.go(stand,4.01):continue
        pitch=p
        g.life.route(g.hero.route)
        g.quest.auto_tag="teagarden"
        g.lens.can_drift=not g.prefs.reduced
        g.tell("外婆说，折桌上还放着一包点心。",3.55,"去海边挑个地方吧")
        return
    g.tell("想好在哪里喝茶了吗？",4.1,"找片平地，在布置里选外婆的折桌")
func unfold():
    g.hands.garden()
    if g.mode!="garden":return
    var y=g.yard
    g.lens.goal_yaw=PI
    y.aim=pitch
    y.angle=PI
    y.select(b.TABLE)
    g.toast_time=.0
func begin(j):
    if g.mode!="field" or j<0 or b.table_at()!=j or not b.home or not g.hero.grounded:return
    if g.rain.offer() or g.rain.together():
        g.tell("等这阵雨过了，再和妈妈来喝茶吧。")
        return
    if child.desired_load or b.phase not in [b.WAIT,b.CLOSED]:
        g.tell("先忙店里的事吧，折桌就在这儿等你。")
        return
    if g.pets.at_seat:g.pets.at_seat=false
    g.hero.hold_still(.2)
    g.quest.auto_tag=""
    g.hero.focus=Vector3.ZERO
    g.state("tea")
    seated=true
    g.fade=.91
    g.toast_time=.0
    g.banner_time=.0
    g.gain_time=.0
    task=0
    wind_time=-1.
    trips=0
    hull=""
    time=.0
    t=.0
    age=.0
    answer=0
    running=false
    saved=false
    later=10 in b.letters
    orbit=Vector2.ZERO
    manual=Vector2.ZERO
    closeness=.0
    range_goal=.0
    old=[lan.transform,lan.target,lan.visible,mom.strolling,lan.terrain,child.terrain,lan.seated,lan.hat_angle,lan.talk,lan.smile_override]
    return_spot=child.position
    return_angle=child.rotation.y
    mom.strolling=true
    lan.visible=true
    for v in family:
        v.terrain=null
        v.seated=true
        v.talk=false
        v.hat_angle=.0
        v.sit_blend=1.
        v.pose("",.05)
    var table=g.yard.pieces[j]
    g.fairs.clear_view(table.position+Vector3.UP*.77,1.55)
    var pie=b.tray[b.sold[-1]] if not b.sold.is_empty() else b.ROLL
    food="杏派" if pie==b.PIE else "甜卷"
    service=Service.new()
    service.prepare(self,table,b.MODELS[pie])
    if service.ship:hull=Service.Chart.COLOURS[b.paper_ship-1][0]+"号"
    tick(.001)
    g.sound.play("china",-3.1,1.03,.153)
func teardown():
    if service!=null:
        service.a=null
        service=null
func finish():
    if not seated:return
    clear_touch()
    stop_stream()
    g.fairs.clear_view()
    service.clear()
    service=null
    wind_time=-1.
    for v in family:
        v.blow=.0
        v.tea_lean=.0
        v.tea_reach=.0
        v.seated=false
        v.sit_blend=.0
        v.smile_override=.0
        v.talk=false
        v.target=Vector3.ZERO
    child.terrain=old[5]
    lan.transform=old[0]
    lan.target=old[1]
    lan.visible=old[2]
    mom.strolling=old[3]
    lan.terrain=old[4]
    lan.seated=old[6]
    lan.hat_angle=old[7]
    lan.talk=old[8]
    lan.smile_override=old[9]
    g.hero.warp(return_spot,return_angle)
    old.clear()
    seated=false
    g.field(null,.0)
    g.fade=.814
    g.quest.cool=.32
    g.toast_time=.0
    g.save_game(false)
    if saved and not later:g.tell("妈妈在桌布底下压了一张纸条。",3.5,"打开手记，读一读吧")
func adjust(angle):
    manual.x=clampf(manual.x-angle.x,-1.013,1.013)
    manual.y=clampf(manual.y+angle.y,-.161,.842)
func zoom(d):
    range_goal=clampf(range_goal+d*.237,-.37,.517)
func clear_touch():
    pointer=-1
    auto=false
    brief=TAP+1.
    directed=.0
func can_act():
    return seated and (not running or (task<2 and t<2.942 and not auto))
func grab(i,p,button):
    if pointer!=-1 or not can_act() or (g.hands.hidden and not button):return false
    var cam=g.lens.cam
    var focus=cam.unproject_position(service.focus(task))
    var target=cam.unproject_position(service.goal(task))
    var margin=g.ui.height()*.109
    if not button and can_launch():
        var here=cam.unproject_position(service.ship.global_position+Vector3.UP*.015)
        if p.distance_to(here)<minf(margin*.79,p.distance_to(focus)):
            launch()
            return true
    if not button and p.distance_to(focus)>margin and (task!=2 or p.distance_to(target)>margin):return false
    start=p
    toward=target-focus
    pointer=i
    act()
    return true
func drag(i,p):
    if i!=pointer:return
    var dir=toward.normalized()
    var span=maxf(.051*g.ui.height(),toward.length()*.78)
    directed=clampf(dir.dot(p-start)/span,.0,1.)
    if directed>.63:auto=true
func drop(i,p,cancel):
    if i!=pointer:return
    if not cancel:drag(i,p)
    pointer=-1
    if cancel:
        directed=.0
        auto=false
        brief=TAP+1.
    elif brief<=TAP or directed>.52:
        auto=true
func reply():
    if running or task!=2:return
    answer=1-answer
    g.sound.play("pat",-9.1,1.039)
func act():
    if not can_act():return
    wind_time=-1.
    brief=.0
    directed=.0
    if running:
        auto=not g.hands.fanning() and pointer<0
        return
    running=true
    auto=task>1 or not g.hands.fanning() and pointer<0
    t=.0
    inclination=1.
    cues.clear()
    manual=Vector2.ZERO
    range_goal=.0
func cue(name,when,offset=.0,speed=1.,id=""):
    if id=="":id=name
    if t>=when and not cues.has(id):
        cues[id]=1
        g.sound.play(name,offset,speed)
func stop_stream():
    if is_instance_valid(pouring) and pouring.stream==g.sound.asset("oolong"):pouring.stop()
    pouring=null
func play_stream():
    if is_instance_valid(pouring) and pouring.playing and pouring.stream==g.sound.asset("oolong"):return
    pouring=g.sound.play("oolong",-1.43,1.034 if task==0 else .929)
func play_turn(dt):
    brief+=dt
    var held=pointer>=0 or g.hands.fanning()
    if not auto and not held and brief<=TAP+dt:auto=true
    if task<2:
        var serving=t>=1.08 and t<2.834
        var up=auto or held or not serving
        inclination=move_toward(inclination,1. if up else .0,dt*3.89)
        if not up and inclination<.21:stop_stream()
        if up or inclination>.62:
            t+=dt*(1.283 if directed>.73 and held and serving else 1.)*(.48+.52*inclination)
        if t>.976 and t<2.81 and inclination>.672:play_stream()
        cue("ceramic",.216,-4.2,1.16 if task==0 else .992)
        cue("china",3.719,-3.91,1.021)
        if task==0:cue("ceramic",4.532,-5.31,.863,"pass")
    else:
        t+=dt
        if task==2:
            cue("ceramic",.293,-5.4,1.16)
            cue("toast",1.057,-1.77,1.052)
            cue("china",4.177,-4.,1.02)
        elif task==3:
            cue("pat",1.083,-5.3,.853)
            cue("letter",1.173,-7.816,1.279)
            if not saved and t>3.921:
                saved=true
                if not later:
                    b.letters.push_front(10)
                    g.save_game(false)
        elif task==4:
            cue("ceramic",.283,-4.2,1.13)
            cue("china",3.364,-6.9,.956)
    if t>=DURATIONS[task]:
        clear_touch()
        running=false
        stop_stream()
        t=.0
        age=.0
        task=mini(4,task+1)
func line(who,words):
    speaker=who
    saying=words
func words():
    saying=""
    speaker=-1
    if wind_time>=.0:
        if trips==1:
            if wind_time<1.137:line(0,hull+"，出发！")
            elif wind_time>=2.517 and wind_time<3.91:line(1,"船长收到了！")
            elif wind_time>5.722:line(1,"明天也给阿浦瞧瞧吧。")
        return
    var bread="这个"+food
    match task:
        0:
            if running:
                if t>2.57:line(1,"好香。你在茶里放了什么？" if not later else "这壶，也还是杏花味的。")
            elif age<5.86:
                if b.phase==b.WAIT:line(1,"外婆把早饭放在篮底了，还热呢。")
                elif later:line(1,"我记得这个位置。红杯子那边，是小满。")
                elif b.day>1:line(1,"收店了？来，陪我坐一会儿。")
                elif service.ship:
                    if not trips:line(1,"给船长留了"+food+"，还留了艘船？")
                elif b.sold.size()==4:line(1,"原来给船长留的，是"+bread+"呀。")
                else:line(1,"顾先生追到码头，说"+bread+"得分给船长。")
        1:
            if running:
                if t>2.16:line(1,"我的杯子在船上就没这么满过。")
            elif age<5.12:
                if later:line(1,"轮到我给小满倒了。")
                else:line(0,"晒干的杏花。春天我给你留了一罐。")
        2:
            if running:
                if t<1.46:line(0,wish()+"！")
                elif t>3.392:line(1,"嗯，明早还要排第一。" if answer==1 else "我回来了，小满。")
            elif age<4.99:line(1,"船一晃，茶就洒啦。来，碰一下。")
        3:
            if running:
                if t<1.83:line(0,"这半边是你的。")
                elif t>3.16:line(1,"咦，你怎么把果酱都分给我了？")
            elif age<4.96:
                var motif=b.flower_at(b.sold[-1]) if b.sold else 0
                line(1,["外婆只给了一只盘子。怎么分呢？","麦粒的爪子，咱俩一人两颗豆豆？","舍不得掰开了。杏花还开着呢。","这只小燕子，也从海上飞回来了。","这条小鲸鱼，跟你书包上那条是姐妹吧？"][motif])
        4:
            if running:return
            if not later:
                if age<2.261:line(0,"妈妈，我还以为你明早就走。")
                elif age<5.98:line(1,"我把船拴了两道结。明早我和你一起开窗。")
                elif age<8.61:line(0,"那……后天呢？")
                elif age<12.287:line(1,"后天，我再给它打一个结。")
            elif age<4.65:
                line(1,["风铃今天又是你先听见的。","纸船要是漂到天边，我去接它们。","小满，帽檐里还藏着一片花瓣。","你听，集市还没散。","海上的灯也一盏一盏亮了。"][b.season()])
func wish():
    return "敬明早的第一位客人" if answer==1 else "船长，欢迎回家"
func label():
    return ["给妈妈倒茶","把杯子递过去",wish(),"分一半"+food,"再喝一口"][task]
func tick(dt):
    time+=dt
    if wind_time>=.0:cruise(dt)
    else:age+=dt
    if running:play_turn(dt)
    g.hands.camera_controls(dt)
    orbit=orbit.lerp(manual,1.-exp(-dt*10.3))
    closeness=lerpf(closeness,range_goal,1.-exp(-dt*10.3))
    words()
    service.step(dt)
func draw():
    service.mist()
