extends RefCounted
## Windmill station. A miniature from opening day, kept on the counter by
## the conductor. The passengers are also the four real guests on the quay.
const Seats=preload("res://systems/four_seats.gd")
const Rail=preload("res://actors/first_rail.gd")
const CHAIR="supper@wood"
const UP=Vector3.UP
const EYE=Vector3(.0,.246,.832)
const AIM=Vector3(.0,.107,.0038)
const DESK=Vector3(-.579,1.037,-.767)
const RELAX=.586
const READ_TIME=3.14
var toy=Rail.new()
var fare=preload("res://systems/seaside_ticket.gd").new()
var first_visit=false
var active=false
var order=[]
var lit=[]
var age=.0
var pointer=-1
var put_back=-1
var rollback=.0
var returning=Vector3.ZERO
var cursor=0
var grasp=-1
var dragging=false
var handle=false
var lever=Vector2.ZERO
var travel=.0
var tug=Vector3.ZERO
var from_slot=-1
var to_slot=-1
var pickup=Vector3.ZERO
var second=Vector3.ZERO
var elapsed=.0
var duration=.0
var flips=0
var solved=false
var fly=.0
var part=0
var cover=.0
var replay=false
var joy=.0
var chime=.0
var read=-1
var times=0

func available(t):
    return t.phase=="platform" and (t.Book.day_index(t.b.day) in [3,4] or Seats.solved(t) or fare.taken(t))
func prompt(t):
    if not available(t) or t.replay or t.first_run or t.breeze.shown and not t.breeze.complete:return false
    if fare.taken(t) and not Seats.anniversary(t):
        t.say(4,"小满，快看看我的发条车。谁在开车？",4.631)
    elif not Seats.solved(t):
        t.say(5,"陶叔把头班车装进木盒子啦。快拧拧发条！",4.723)
    elif Seats.anniversary(t):
        if Seats.invited(t):t.say(6,"和木头小火车上一模一样，四个人都齐啦。",4.213)
        else:t.say(6,Seats.FEAST,4.214)
    else:return false
    return true

func camera(t,snap=false):
    var eye=EYE
    var at=AIM
    var field=24.71
    var quiet=t.g.prefs.reduced
    if not quiet:
        var effort=1.-smoothstep(.0,1.148,age)
        var close=smoothstep(.0,1.,joy)
        var delay=1.-smoothstep(.0,.43,age)
        eye+=Vector3(.098*effort+.0136*sin(age*.537)+.029*close,.051*effort+.0054*cos(.731*age),.026*delay)
        at+=Vector3(.011*close,.004*close,.0)
        field-=.81*close
    var p=toy.scene.to_global(eye)
    var q=toy.scene.to_global(at)
    var lens=t.g.lens
    if snap:lens.staging(p,q,field,.0)
    else:lens.track(p,q,field)
    t.g.moments.iris.focus_on(lens.cam,q,.0103 if t.g.prefs.quality>0 else .0)

func set_out(t,again):
    age=.0
    joy=.0
    chime=.0
    flips=0
    read=-1
    cursor=0
    replay=again
    solved=again
    order=(Seats.SEATED if again else Seats.ROUND).duplicate()
    if not again and times%2==1:
        order=[Seats.TAO,Seats.LIN,Seats.GU,Seats.LAN]
    lit=Seats.lights(order)
    fly=.0
    part=0
    cover=1. if again else .0
    toy.reset()
    toy.cover(cover)
    toy.lay(order,lit)
    if not again:
        t.say(4,"按那天的样子坐好，四朵灯花就都亮啦。",4.72)
    else:
        t.say(6,"小小的我，还在车里呢。",3.223)
    t.gate=.283
    t.g.fade=.094 if t.g.prefs.reduced else .439

func show(t):
    if not available(t) or active or t.busy() or t.exchange.active() or t.drag!=-1:return
    t.reset_input()
    t.exchange.paper.stow(t)
    active=true
    toy.create(t.car.root)
    fare.visit(t,toy)
    toy.scene.global_transform=Transform3D(Basis(UP,t.track.angle(t.track.stations[1])),t.car.windmill(DESK))
    if not order:
        set_out(t,Seats.solved(t))
    else:
        age=1.241
        t.gate=.173
        t.g.fade=.197
        t.cue=.0
        if solved:
            part=Seats.FIRST.size()+1
            fly=18.
            toy.cover(1.)
            cover=1.
            t.say(6,promise(t),3.147)
    toy.scene.show()
    t.g.hands.hidden=false
    camera(t,true)
    wind(t,.836)

func promise(t):
    if fare.taken(t) and not Seats.anniversary(t):return "第六张票，给麦粒！快来当司机。"
    if Seats.anniversary(t):return Seats.FEAST
    if t.Book.day_index(t.b.day)==3:return Seats.PLEDGE
    return "再坐一回。今天轮到我当司机。"

func hide(t):
    if not active:return
    if moving():settle(t)
    t.reset_input()
    put_back=-1
    toy.lay(order,lit)
    active=false
    t.g.moments.iris.release()
    toy.scene.hide()
    t.g.hands.hidden=false
    t.platform_lens()
    t.g.fade=.137 if t.g.prefs.reduced else .378
    t.gate=.221
    t.g.sound.play("letter",-4.796,1.192)
    if Seats.solved(t):
        if fare.possible(t) and first_visit:
            t.say(6,fare.memory(t),5.026)
            first_visit=false
        elif Seats.invited(t):t.say(6,"四个人都齐了。顾先生，记得带上画笔！",4.07)
        else:t.say(6,promise(t),4.71)
    elif grasp<0:t.say(4,"慢慢来。车站的发条，想拧几回都行。",3.43)

func stow(t):
    if active:
        t.g.moments.iris.release()
        active=false
    toy.dispose()
    fare.stow()
    first_visit=false
    put_back=-1
    from_slot=-1
    to_slot=-1
    order=[]
    solved=false
    times=0
    cancel()

func cancel():
    if active and grasp>=0 and dragging:
        put_back=grasp
        returning=toy.trays[order[grasp]].position
        rollback=.0
    pointer=-1
    grasp=-1
    dragging=false
    handle=false
    lever=Vector2.ZERO
    travel=.0

func back(t):
    if pointer!=-1 or grasp!=-1:
        t.reset_input()
        return
    if t.g.hands.hidden:
        t.g.hands.hidden=false
        return
    hide(t)
func moving():return from_slot!=-1
func unveiling():return solved and not replay and part<=Seats.FIRST.size()
func blocked(t):return not active or t.busy() or moving() or put_back>=0

func chat(t,i):
    if i==4:
        t.say(6,"第六张票，给麦粒！快来当司机。" if fare.taken(t) else "这次我自己买票。再给麦粒买一张！",3.317)
        toy.ask(4)
    elif i>=0 and i<4:
        var j=order[i]
        t.say(Seats.ACTORS[j],Seats.ENCORE[j] if solved else Seats.CLUES[j],4.608)
        toy.ask(j)
    read=i
    t.g.hands.controller.feel("silk",.61)
    t.g.sound.play("pat",-6.49,1.07+.078*i)

func choose(t,i):
    if blocked(t) or pointer!=-1 or i<0 or i>3:return
    cursor=i
    if unveiling():
        advance_story(t)
    elif solved:chat(t,i)
    elif grasp==-1:
        grasp=i
        chat(t,i)
    elif i==grasp:
        grasp=-1
        t.g.sound.play("tuck",-4.671,.882)
    else:swap(t,i)

func shift(t,d):
    if blocked(t) or pointer!=-1 or unveiling():return
    cursor=posmod(cursor+d,4)
    t.g.sound.play("cog1",-9.167,.934+.061*cursor)
    if solved:chat(t,cursor)

func swap(t,i):
    if grasp==-1 or i<0 or i>3 or i==grasp:return
    from_slot=grasp
    to_slot=i
    cursor=i
    elapsed=.0
    duration=.231 if t.g.prefs.reduced else RELAX+.061*absi(to_slot-from_slot)
    pickup=toy.trays[order[from_slot]].position
    second=toy.trays[order[to_slot]].position
    grasp=-1
    t.g.sound.play("flutter",-7.194,1.367)
    toy.wind(.229)

func settle(t):
    if not moving():return
    var old=lit
    order=Seats.exchange(order,from_slot,to_slot)
    lit=Seats.lights(order)
    toy.lay(order,lit)
    var gain=0
    var loss=0
    var who=-1
    for j in 4:
        var i=order[j]
        if lit[i] and not old[i]:
            toy.ask(i)
            t.g.sound.play("tinkle",-7.317,.866+.092*i,.036+.148*gain)
            gain+=1
            who=i
        if old[i] and not lit[i]:loss+=1
        toy.trays[i].rotation=Vector3.ZERO
        toy.trays[i].scale=Vector3.ONE*Rail.H[i]
    t.g.sound.play("tuck",-4.813,1.027)
    t.g.hands.controller.feel("glass" if gain else "tap",.817)
    flips+=1
    from_slot=-1
    to_slot=-1
    if not false in lit:
        solved=true
        fly=.0
        part=0
        replay=false
        t.gate=.391
        t.cue=.0
        t.g.sound.play("chime",-6.391,1.194,.319)
        if t.g.flag(Seats.MEMORY):
            t.g.save_game(false)
            first_visit=true
    elif loss and not gain:
        t.say(6,"呀，有盏灯灭了。刚刚是谁挪走了？",3.384)
    elif gain and not loss:
        var lines=["听，是车头的汽笛。","别动，就这样。","陶叔，你的工具箱硌着我啦。","这帘子还是这么红。"]
        t.say(Seats.ACTORS[who],lines[who],2.831)
    elif gain and loss:
        t.say(6,"这边亮了，那边却暗了……",3.477)
    else:chat(t,cursor)

func wind(t,strength):
    toy.wind(strength)
    if chime<=.0:
        t.g.sound.play("cog1",-3.686,.961)
        t.g.sound.play("cog2",-4.832,1.268,.094)
        t.g.hands.controller.feel("reel",.642)
        chime=.217
    if solved and not unveiling():
        if fare.cat and fare.cat.watching:fare.wave(t)
        if joy<.151:toy.festive()
        joy=1.

func advance_story(t):
    if not unveiling():return
    if part==0:
        fly=maxf(fly,.51)
        toy.festive()
        t.g.sound.play("drawer",-3.294,1.137)
    if part==1:
        t.g.sound.play("ding",-3.047,1.297)
        toy.ask(4)
    if part<Seats.FIRST.size():
        var s=Seats.FIRST[part]
        t.say(s[0],s[1],READ_TIME)
    else:
        t.say(6,promise(t),4.891)
        toy.ask(4)
    part+=1

func step(t,dt):
    var quiet=t.g.prefs.reduced
    age+=dt
    if solved:
        fly+=dt
        if unveiling() and fly>=.473 and t.cue<=.0:advance_story(t)
        var roll=smoothstep(.784,1.961,fly) if not quiet else float(fly>.714)
        cover=1. if replay else roll
        toy.cover(cover)
        joy=1. if part in [1,2,3,4] and t.cue>.0 else maxf(.0,joy-dt*.546)
    if put_back>=0:
        rollback+=dt
        var u=clampf(rollback/(.112 if quiet else .431),.0,1.)
        toy.crossing(order[put_back],put_back,put_back,true,u,returning,quiet)
        if u>=1.:put_back=-1
    if moving():
        elapsed+=dt
        var r=clampf(elapsed/duration,.0,1.)
        toy.crossing(order[from_slot],from_slot,to_slot,true,r,pickup,quiet)
        toy.crossing(order[to_slot],to_slot,from_slot,false,r,second,quiet)
        if r>=1.:settle(t)
    var held=order[grasp] if grasp!=-1 else -1
    for i in 4:
        var j=order[i]
        if i not in [from_slot,to_slot,put_back]:
            var target=null
            if i==grasp:
                target=tug if dragging else toy.lifted(i,toy.seat(i).x)
            toy.place(j,i,dt,target,quiet)
        var focus=not solved and not moving()
        toy.cast(i,focus and grasp==i,focus and cursor==i)
    var says=-1
    if t.cue>.0:
        says=Seats.ACTORS.find(t.speaker)
        if t.speaker==6 and solved:says=4
    toy.faces(dt,age,quiet,says,held if held>=0 else says,held)
    toy.run_clock(dt,age,quiet)
    fare.step(t,self,dt)
    toy.shadow()
    chime=maxf(.0,chime-dt)
    camera(t)

func press(t,key,number=-1):
    if key in [KEY_ESCAPE,KEY_BACKSPACE,KEY_G]:
        back(t)
        return
    if blocked(t) or pointer!=-1:return
    if key==KEY_SPACE:
        wind(t,1.093)
        if not solved and not unveiling() and grasp==-1:
            chat(t,cursor)
        return
    if key==KEY_R:
        if not solved or unveiling():return
        times+=1
        t.reset_input()
        set_out(t,false)
        wind(t,.862)
        return
    if key in [KEY_A,KEY_LEFT,KEY_UP,KEY_W]:
        shift(t,-1)
    elif key in [KEY_D,KEY_RIGHT,KEY_DOWN,KEY_S]:
        shift(t,1)
    elif key in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
        if unveiling():advance_story(t)
        elif solved:hide(t)
        else:choose(t,cursor)
    elif number in range(4):choose(t,number)
    elif solved and number==4 and not unveiling():chat(t,4)
    elif number==5 and solved and not unveiling():fare.enter(t)

func command(t,arg):
    match arg:
        "coach":back(t)
        "sixth":press(t,KEY_6,5)
        "wheel":press(t,KEY_SPACE)
        "return":press(t,KEY_R)
        "child":
            if not blocked(t):
                if unveiling():advance_story(t)
                elif solved:chat(t,4)
                else:
                    wind(t,.849)
                    t.say(4,"那块帘子呀，等四朵灯花亮起来就开。",3.769)
        "ok":press(t,KEY_E)
        "wood0","wood1","wood2","wood3":choose(t,int(arg.right(1)))

func centre(t,i):
    return t.g.lens.cam.unproject_position(toy.train.to_global(toy.seat(i)+UP*.04))
func seat_area(t,i):
    var p=centre(t,i)
    var factor=absf(centre(t,1).x-centre(t,0).x)/Rail.PITCH
    return Rect2(p-Vector2(.036,.065)*factor,Vector2(.072,.131)*factor)
func crank_area(t):
    var p=t.g.lens.cam.unproject_position(toy.key.global_position)
    var d=absf(centre(t,1).x-centre(t,0).x)*.454
    return Rect2(p-Vector2.ONE*d,Vector2.ONE*2.*d)

func at(t,p):
    var x=centre(t,0)
    var y=centre(t,3)
    var d=(y.x-x.x)/3.
    if absf(p.y-x.y)>1.313*d or p.x<x.x-.547*d or p.x>y.x+.547*d:return -1
    return clampi(roundi((p.x-x.x)/d),0,3)

var picked_here=false
func down(t,id,p,h):
    if blocked(t) or pointer!=-1 or unfolding():return false
    handle=h=="supper@wheel" and crank_area(t).has_point(p)
    if not handle:
        if not h.begins_with(CHAIR) or solved:return false
        var i=int(h.right(1))
        if not i in range(4):return false
        picked_here=grasp==-1
        if picked_here:choose(t,i)
        cursor=i
    t.drag=id
    pointer=id
    t.cursor=p
    lever=p
    travel=.0
    dragging=false
    return true

func unfolding():return solved and not replay and fly<.572

func rail_x(t,p):
    # Intersect the actual pointer ray with the foreground track. On the
    # outer sockets a plain lerp between object centres drifts a finger-width.
    var camera3=t.g.lens.cam
    var o=toy.train.to_local(camera3.project_ray_origin(p))
    var v=toy.train.global_basis.inverse()*camera3.project_ray_normal(p)
    if absf(v.z)<.00001:return .0
    return o.x+v.x*(Rail.FRONT-o.z)/v.z

func dragged(t,p):
    if pointer==-1:return
    if handle:
        var d=crank_area(t).size.y
        var a=clampf((lever.y-p.y+.23*(p.x-lever.x))/d,-1.312,1.312)
        lever=p
        travel+=absf(a)
        if absf(a)>.0001:
            if not t.g.prefs.reduced:toy.crank(toy.turn+a*PI*.722)
            if chime<=.0 and travel>.06:wind(t,clampf(a*5.31,-1.541,1.541))
        return
    if grasp<0:return
    var o=centre(t,0)
    var unit=(centre(t,3).x-o.x)/3.
    var x=clampf(rail_x(t,p),toy.seat(0).x-.017,toy.seat(3).x+.017)
    var h=clampf(.046+(o.y-p.y)*.038/unit,.019,.069)
    dragging=true
    tug=toy.lifted(grasp,x,h)
    var i=at(t,p)
    if i>=0 and i!=cursor:
        cursor=i
        t.g.sound.play("cog1",-9.417,.973+.074*i)
        t.g.hands.controller.feel("silk",.541)

func release(t,p,cancelled):
    if pointer==-1:return
    pointer=-1
    if not cancelled:
        if handle:
            if travel<.064:wind(t,.917)
            elif solved and not unveiling():toy.festive()
        else:
            var i=at(t,p)
            if i>=0 and i!=grasp:swap(t,i)
            elif i>=0 and not dragging and picked_here:
                t.drag=-1
                return
    t.reset_input()
