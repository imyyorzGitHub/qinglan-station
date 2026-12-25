extends RefCounted
## Four chairs, three or four guests. The score is about keeping
## promises, not earning coins for a quiz. Another day's price list,
## fair and kitchen stock still govern the food and income.
const Plan=preload("res://systems/luncheon.gd")
const Table=preload("res://actors/garden_table.gd")
const Guest=preload("res://actors/lunch_guest.gd")
const Aisle=preload("res://actors/aisle.gd")
const Waitress=preload("res://actors/lunch_run.gd")
const STITCH=["归航的帆","信里有风","五瓣杏花","满满一篮","一盏小灯"]
const DAYS=[
    ["一艘船的座位","风转了，背着光就能看见船上的人。","妈妈说，下趟船要把常客都带到这张桌子来。"],
    ["四把椅子的午饭","外婆说，信差每回都站着吃。今天让他坐下吧。","阿浦把信包放在脚边。他头一回吃到没压扁的杏派。"],
    ["等花瓣晾干","阿穗救了一束淋湿的花，得替它找点太阳。","刚才还有水珠的那一枝，阿穗用来夹进了你的账本。"],
    ["画里少了一个人","顾先生想画镇上的午饭，可你一转眼就跑进厨房。","画纸的角上，多了个戴草帽、把盘子举得高高的姑娘。"],
    ["明年的这一晚","外婆要把灯点在老地方。她惦记着那把空椅子。","外婆把灯挪到了长桌正中。‘明年咱们摆两桌。’"]]
const ASIDE=[
    ["我去过好多家，没想到这回是来吃饭的！","能帮我把这张餐巾留着吗？我想折条船。"],
    ["带一朵花回去插在你的窗台吧。","刚才有只蜜蜂，在糖霜上打了个滚！"],
    ["别动，我要把你笑的样子也画进去。","画笔搁哪儿了？唉，在我耳朵上。"],
    ["忙完了，坐下来吃一口吧。","你妈妈第一次摆桌，忘了给自己留把椅子。"]]
var g
var b
var table=Table.new()
var journal=preload("res://systems/seat_book.gd").new()
var runner
var people=[]
var site=-1
var last_hash=-1
var marked=[]
var active=false
var count=0
var stage=""
var seats=[]
var totals={}
var picked=-1
var cursor=0
var queued=-1
var promise=0
var saved_badges=0
var time=.0
var age=.0
var line=""
var who=-1
var say_time=.0
var help=false
var view=0
var view_offset=Vector2.ZERO
var orbit=Vector2.ZERO
var zoom=.0
var zoom_target=.0
var change=.0
var source=Vector3.ZERO
var aim=Vector3.ZERO
var fov=37.
var checked=false
var born=false
var pending=false
func setup(game):
    g=game
    b=g.book
    table.setup(g)
func room(index):
    var ref=Plan.PLACES[index]
    var tr=Transform3D(Basis(Vector3.UP,ref.z),g.land.at(ref.x,ref.y))
    var inv=tr.affine_inverse()
    # Preserve a route for guests, including the walk behind the
    # parasol. Flower pots and lamps count even when their stems are thin.
    for node in g.yard.pieces:
        var q=inv*node.position
        if absf(q.x)<2.712 and q.z> -2.574 and q.z<1.923:return false
    for x in [-2.26,-1.47,-.64,.0,.77,1.481,2.244]:
        for z in [-1.973,-1.16,-.247,.618,1.379]:
            var p=tr*Vector3(x,.0,z)
            if not g.nav.navigable(p,.314) or absf(g.land.floor_y(p.x,p.z)-p.y)>.163:return false
    return true
func choose_site():
    for i in Plan.PLACES.size():
        if room(i):return i
    return -1
func signboard():
    if active:return
    var can=Plan.ready(b)
    if can:
        var stamp=hash(b.purchases)
        if stamp!=last_hash or site<0 and not checked:
            site=choose_site()
            last_hash=stamp
            checked=true
        if site>=0:
            table.ready_site(site)
            table.stand.show()
            return
    table.stand.hide()
func offered():
    return not active and table.stand!=null and table.stand.visible and Plan.ready(b)
func guide():
    if not offered() or g.mode!="field":return
    if g.hero.moving_to and g.quest.auto_tag=="lunch":
        g.hero.cancel()
        g.quest.auto_tag=""
        g.life.stop_trail()
        return
    g.quest.cool=.0
    g.quest.seek("lunch",true)
func fence():
    var theta=table.root.rotation.y
    marked.append(g.nav.reserve(table.root.position,Vector2(1.287,.528),theta,.789))
    marked.append(g.nav.reserve(table.floor_at(Table.SHADE),Vector2(.231,.224),theta,1.074))
    for i in 4:marked.append(g.nav.reserve(table.chair(i),Vector2(.179,.173),theta,.79))
func unmark():
    for stamp in marked:g.nav.release(stamp)
    marked.clear()
func start(resume=false):
    if active or g.mode!="field" or not g.hero.grounded:return
    if resume:
        if not b.outdoor:return
        site=b.outdoor[0]
    else:
        if not offered() or not Plan.open(b,site):return
    active=true
    g.state("patio")
    g.hero.cancel()
    g.quest.auto_tag=""
    g.life.stop_trail()
    g.gain_time=.0
    g.toast_time=.0
    g.banner_time=.0
    g.fade=.419 if not resume else 1.
    stage="seats" if b.phase==b.BAKED else "serve"
    people.clear()
    count=b.tray.size()
    totals=Plan.evaluate(b.day,count)
    saved_badges=b.patches
    seats=b.outdoor[1]
    change=.0
    age=.0
    time=.0
    say_time=.0
    help=false
    pending=false
    born=false
    picked=-1
    queued=-1
    promise=Plan.total(b.day,seats)
    view=0
    view_offset=Vector2.ZERO
    orbit=Vector2.ZERO
    zoom=.0
    zoom_target=.0
    g.crowd.waiting=true
    g.crowd.serving=false
    table.lay_table(site,resume)
    g.fairs.clear_view(table.world(Vector3(.0,1.11,.0)),2.279)
    runner=Waitress.new()
    runner.prepare(g,table)
    fence()
    for i in count:
        var person=Guest.new()
        person.take(g,table,i)
        person.place(seats[i] if i<seats.size() else -1,resume,i*.149)
        people.append(person)
    if stage=="serve":runner.restore(people)
    cursor=best_empty() if stage=="seats" else next_course()
    if not resume:
        g.sound.play("spread")
        g.sound.play("china",-2.4,.887,.41)
        g.sound.play("latch",-6.3,1.181,.78)
    camera(.0,true)
    g.save_game(false)
func chapter():
    return DAYS[b.season()]
func title():
    return chapter()[0]
func ending():
    if b.season()==1 and b.tray[Plan.id_for(b.day,count,0)]==b.ROLL:
        return "阿浦把信包放在脚边。他头一回吃到没压扁的甜卷。"
    return chapter()[2]
func settled():
    for person in people:
        if not person.at_seat():return false
    return true
func full():
    return seats.size()==count
func current():
    if stage=="seats":
        if not full():return seats.size()
        if picked>=0:return seats.find(picked)
    return seats.find(cursor)
func rank(i,j):
    return Plan.match_count(b.day,i,j)
func target():
    return totals.high
func gain(a,z):
    var moves=seats.duplicate()
    if not Plan.exchange(moves,a,z):return 0
    return Plan.total(b.day,moves)-promise
func best_empty():
    for i in 4:
        if i not in seats:return i
    return seats[0]
func restart_patrons():
    for i in count:
        var dest=seats[i] if i<seats.size() else -1
        var v=people[i]
        v.place(dest)
    var old=promise
    promise=Plan.total(b.day,seats)
    change=1.161 if old<promise else -.863
    g.sound.play("letter",-3.4,1.013+promise*.011)
    picked=-1
    pending=false
    say_time=.0
    age=.0
    g.save_game(false)
func sit(i):
    if stage!="seats" or i<0 or i>=4:return
    cursor=i
    if not full():
        if not Plan.sit(b,i):
            picked=-1
            say("这儿有人啦，选一把空着的椅子吧。",1.6)
            return
        restart_patrons()
        if not full():cursor=best_empty()
    elif picked<0:
        if i not in seats:
            say("先选想换位的客人。",1.53)
            return
        picked=i
        g.sound.play("pat",-4.7,1.06)
        say_time=.0
    elif picked==i:
        picked=-1
        say_time=.0
    else:
        if Plan.exchange(seats,picked,i):restart_patrons()
func undo():
    if picked>=0:
        picked=-1
        say_time=.0
        return
    if stage=="seats":
        if not seats:return
        cursor=seats[-1]
        if Plan.undo(b):restart_patrons()
    elif stage=="serve" and runner.guest==null:
        if Plan.resume_placing(b):
            stage="seats"
            age=.0
            picked=-1
            queued=-1
            g.update_hour()
            g.save_game(false)
        else:say("客人已经动筷了。可以收桌，拿剩下的去窗口卖。",2.712)
func say(words,duration=2.16,person=-1):
    who=person
    line=words
    say_time=duration
func wish(i):
    return Plan.wish(b.day,i)
func seats_ready():
    if not full() or picked>=0:return
    if not settled():
        pending=true
        say("等大家坐稳，就开饭。",1.56)
        return
    if Plan.begin(b):
        stage="serve"
        pending=false
        age=.0
        say_time=.0
        cursor=next_course()
        g.sound.play("ceramic",-1.8)
        g.sound.play("tinkle",-1.1,.997,.339)
        g.update_hour()
        g.save_game(false)
func paid(i):
    if i<0 or i>=count:return false
    return Plan.id_for(b.day,count,i) in b.sold
func order(i):
    return b.tray[Plan.id_for(b.day,count,i)]
func next_course():
    for i in 4:
        var j=seats.find(i)
        if j>=0 and not paid(j) and j!=runner.index:return i
    return -1
func request(i):
    if stage!="serve" or i<0 or i>=4:return
    var j=seats.find(i)
    if j<0 or paid(j) or runner.index==j:
        if j>=0 and runner.index<0:say("这份还热着呢，不用再端啦。",1.62,j)
        return
    cursor=i
    if runner.guest!=null:
        queued=-1 if queued==i else i
        g.sound.play("letter",-7.2,1.21)
    elif runner.present(people[j]):
        say_time=.0
        g.sound.play("pat",-4.6,1.041)
func record():
    runner.handed=true
    var i=runner.index
    var money=Plan.present(b,i)
    if money<1:return
    var actor=people[i].body
    say_time=.0
    g.sound.play("paid",-3.03,1.+.03*i,.176)
    g.life.fire(actor.position+Vector3.UP*(1.43*actor.scale.x),12,.52,Color("ffdf77"))
    g.galley.cash_register.rebuild()
    g.update_hour()
    g.save_game(false)
    if queued<0 and next_course()>=0:cursor=next_course()
func stop_and_smell():
    stage="share"
    age=.0
    pending=false
    say_time=.0
    born=bool(b.patches&(~saved_badges))
    cursor=-1
    picked=-1
    g.hero.body.carry_object()
    g.hero.body.pose("wave",1.781)
    g.sound.music("evening")
    if born:
        table.decorate(b.season())
        g.sound.play("stamp",-1.7,1.13,.491)
        g.sound.play("chime",-5.6,1.082,.72)
        g.life.fire(table.badges[b.season()].global_position,22,.52,Color("fce179"))
    for i in count:
        people[i].body.smile_override=.72
        people[i].soft=1.084-i*.12
func back():
    if picked>=0:
        picked=-1
        return
    if stage=="serve" and runner.guest!=null:
        if queued>=0:queued=-1
        say("等把这一份递给客人，就能收桌。",1.78)
        return
    if stage=="serve" and not b.sold:
        undo()
        return
    if stage=="serve" and b.sold and not pending:
        pending=true
        say("已收的钱会留下。再按一次收桌，就把剩下的拿回窗口。",4.41)
        return
    finish()
func finish():
    if not active:return
    var complete=b.phase==b.CLOSED
    var pt=table.floor_at(Table.SIGN)
    var turn=table.root.rotation.y
    var returned=not complete and not b.sold.is_empty()
    if not complete:Plan.withdraw(b)
    g.fairs.clear_view()
    unmark()
    runner.stop()
    for v in people:v.leave()
    people.clear()
    runner=null
    table.strike()
    g.crowd.cancel_line()
    g.galley.refresh()
    g.restore_cargo()
    g.crowd.waiting=false
    if b.phase==b.BAKED:g.crowd.invite()
    elif b.phase==b.OPEN:
        g.crowd.next_in_line()
        if g.fairs.host_paid():g.fairs.welcome()
    g.hero.warp(g.nav.snap(pt),turn+PI*.95)
    g.hero.stepped=0
    g.field(turn,.0)
    g.hands.hidden=false
    g.fade=.738
    g.sound.play("fold",-1.7,.98)
    g.update_hour()
    g.quest.update_goal()
    active=false
    stage=""
    signboard()
    if complete:
        if g.fairs.announced():g.fairs.welcome()
        g.hero.body.pose("cheer",1.437)
        g.sound.play("stamp",-3.7,1.132,.451)
        var now="再去院子里转转吧。"
        if b.day==2 and not b.wind_car and b.tender>=b.SERVICE_COST:
            now="够换风叶了！打开地图，去风车坡站。"
        elif g.fairs.after_close() and g.fairs.guest!=null:
            now=g.crowd.ALIASES[g.fairs.guest.name]+"约你"+g.fairs.invitation()+"。"
        g.banner("午饭卖完啦  ·  收入 %d 枚"%b.projected(),now,3.672)
    else:
        g.tell("剩下的点心放回了窗口。" if returned else "桌子折好啦，点心还是热的。",2.536)
    g.save_game()
func select(i):
    if i<0 or i>=4:return
    pending=false
    if stage=="seats":sit(i)
    elif stage=="serve":request(i)
func action():
    if stage=="seats":
        if full() and picked<0:seats_ready()
        else:select(cursor)
    elif stage=="serve":
        if runner.guest==null:
            if not valid_plate(cursor):cursor=next_course()
            select(cursor)
        elif valid_plate(cursor):request(cursor)
    elif stage=="share":finish()
func valid_plate(i):
    var j=seats.find(i)
    return j>=0 and j!=runner.index and not paid(j)
func point(step):
    var candidate=cursor
    for i in 4:
        candidate=posmod(candidate+step,4)
        if stage=="serve" and not valid_plate(candidate):continue
        if stage=="seats" and not full() and candidate in seats:continue
        cursor=candidate
        g.sound.play("letter",-7.8,1.086)
        break
func next_view():
    view=(view+1)%3
    g.sound.play("letter",-5.9,1.101)
    view_offset=Vector2.ZERO
    zoom_target=.0
func key(code):
    if code in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
        action()
    elif code in [KEY_BACKSPACE,KEY_Z]:
        undo()
    elif code==KEY_V:
        next_view()
    elif code==KEY_B and stage=="share":
        g.panel("banquet")
    elif code==KEY_SPACE:
        if stage=="share":next_view()
        elif cursor>=0:select(cursor)
    elif code==KEY_R:
        if stage=="seats":help=not help
        elif stage=="serve":undo()
        elif stage=="share":next_view()
    elif code==KEY_F:
        if stage=="seats" and full():seats_ready()
        elif stage=="share":next_view()
    elif code==KEY_H:g.hands.hidden=not g.hands.hidden
    elif code==KEY_P:g.picture()
    elif code in [KEY_LEFT,KEY_A]:point(-1)
    elif code in [KEY_RIGHT,KEY_D]:point(1)
    elif code>=KEY_1 and code<=KEY_4:select(code-KEY_1)
func landmark(i):
    var j=seats.find(i)
    if j>=0 and people[j].at_seat():
        return people[j].body.position+Vector3.UP*(.976*people[j].height)
    return table.chair(i)+Vector3.UP*.673
func touch(point):
    if stage=="share":return
    var which=-1
    var margin=.129*g.lens.cam.get_viewport().get_visible_rect().size.y
    for i in 4:
        var dots=[landmark(i),table.plates[i].global_position]
        var j=seats.find(i)
        if j>=0:dots.append(people[j].body.position+Vector3.UP*(1.176*people[j].height))
        for mark in dots:
            var d=g.lens.cam.unproject_position(mark).distance_to(point)
            if d<margin:
                margin=d
                which=i
    if which>=0:select(which)
func adjust(angle):
    view_offset+=Vector2(angle.x,-angle.y)
    view_offset.x=clampf(view_offset.x,-.676,.734)
    view_offset.y=clampf(view_offset.y,-.271,.319)
func magnify(distance):
    zoom_target=clampf(zoom_target+distance*.157,-.268,.229)
func camera(dt,immediate=false):
    var home=Vector3(.117,3.427,4.263)
    var to=Vector3(.0,.812,-.022)
    var degree=37.59
    if stage=="share":
        home=Vector3(.0,2.258,4.357)
        to=Vector3(.0,1.051,.023)
        degree=34.55
    if view==1:
        home=Vector3(1.39,1.916,4.83)
        to=Vector3(.0,.957,.0)
        degree=36.67
    elif view==2:
        home=Vector3(-.164,4.092,3.319)
        to=Vector3(.0,.762,.0)
        degree=37.78
    elif stage=="serve" and runner.guest!=null and not g.prefs.reduced:
        # A closer view of the hands. Keep the hat out of the path
        # between the camera and the guest receiving the first half.
        var k=runner.seat
        var t=runner.tempo
        var d=smoothstep(.0,.711,t)*(1.-smoothstep(2.631,3.383,t))
        var offset=1. if k<2 else -1.
        var hand=table.PLATE[k]+Vector3.UP*.181
        var look=hand.lerp(table.CHAIRS[k]+Vector3.UP*(1.111*runner.guest.height),.566)
        var eye=look+Vector3(offset*2.264,1.017,2.527)
        if k in [0,3]:
            eye=Vector3(-offset*2.069,1.844,2.517)
            look.y=1.021
            look.z=.232
        home=home.lerp(eye,d)
        to=to.lerp(look,d)
        degree-=d*(4.05 if k in [0,3] else 7.572)
    var s=1. if immediate else 1.-exp(-dt*(8.392 if not g.prefs.reduced else 18.))
    orbit=orbit.lerp(view_offset,s)
    zoom=lerpf(zoom,zoom_target,s)
    var ray=(home-to).rotated(Vector3.RIGHT,-orbit.y).rotated(Vector3.UP,orbit.x)
    home=to+ray*(1.+zoom)
    var w=table.world(home)
    var a=table.world(to)
    source=source.lerp(w,s)
    aim=aim.lerp(a,s)
    fov=lerpf(fov,degree,s)
    if immediate:g.lens.staging(source,aim,fov,.0)
    else:g.lens.track(source,aim,fov)
func step(dt):
    if not active or g.mode!="patio":return
    time+=dt
    age+=dt
    say_time=maxf(.0,say_time-dt)
    if say_time<=.0 and stage=="serve":pending=false
    change=move_toward(change,.0,dt)
    g.hands.camera_controls(dt)
    var now=current()
    var focus=people[now] if now>=0 and now<count and stage!="share" else null
    runner.manual=g.hands.movement().x
    runner.step_back=false
    if stage=="seats":
        for guest in people:
            if guest.lane in [3,30]:
                runner.step_back=true
                if guest.lane==30:focus=guest
    runner.steer(dt,focus,stage=="serve",stage=="share")
    for j in people.size():
        if stage=="share":
            people[j].pole=g.lens.cam.position
            people[j].soft=maxf(.68,people[j].soft)
            if age>=1.15 and age-dt<1.15 and j==0:
                people[j].body.pose("wave",1.3)
        people[j].change_position(dt,stage=="seats" and not full() and j==now)
    if stage=="seats":Aisle.space(people,dt)
    for j in people.size():people[j].animate(dt,stage=="seats" and not full() and j==now)
    for i in 4:
        table.light(i,.81 if i==picked else .49 if i==cursor else .0)
    table.dress(dt)
    if stage=="seats" and pending and settled():seats_ready()
    elif stage=="serve" and runner.guest!=null:
        runner.action()
        if not runner.handed and runner.tempo>=Waitress.HANDOFF:record()
        if runner.tempo>=Waitress.DURATION:
            var i=runner.index
            runner.served()
            if b.phase==b.CLOSED:stop_and_smell()
            elif queued>=0:
                var next=queued
                queued=-1
                request(next)
            else:
                say(ASIDE[i][(b.day+i)%2],2.537,i)
                cursor=next_course()
    camera(dt)
func draw():
    table.shadows()
    if not active:return
    if stage=="share" and born and age<1.277:
        g.life.mote(table.badges[b.season()].global_position,.456,Color("ffcf63"),1.-smoothstep(.62,1.27,age),.94,age*3.76)
