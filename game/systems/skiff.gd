extends RefCounted
## A promise folded into the last order. Taking time to make a gift
## changes the evening and the picnic. It never changes the till.
const Desk=preload("res://actors/folding_pad.gd")
const Chart=Desk.Chart
const LAST=7
const LINGER=2.401
const STEPS=["向下对折","两角折向中间","翻起两条纸边","撑开，转个身","下角折到上角","再撑开一次","拉开船头和船尾"]
const TIMES=[.871,1.038,1.16,1.303,1.03,1.244,1.207]
const CUES=["letter","tuck","fold","spread","notepaper","draw2","fold"]
const AXES=[Vector2.DOWN,Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.UP,Vector2.RIGHT,Vector2.RIGHT]
const LABEL="给船长的纸船"
var g
var b
var a=Desk.new()
var active=false
var viewer
var paper=0
var mark=0
var pos=.0
var aim=.0
var rate=.0
var auto=false
var back=false
var finger=-1
var initial=.0
var press_at=Vector2.ZERO
var direction=Vector2.UP
var finish_time=.0
var pause=.0
var flipped=false
var pulled=false
var echo=false
var last_order=-1
var parcel
var time=.0

func setup(game):
    g=game
    b=g.book
    g.town.kit.read(preload("res://assets/props/marquetry.glb"))
    a.setup(g)

func offered():
    return g.taste.reserved() and b.phase==b.OPEN and g.mode=="counter" and g.modal=="" and g.crowd.can_serve() and not active and not g.glaze.active and not g.galley.sash.active and not g.taste.watching and g.quest.sold_time<=.0

func enter():
    if not offered() or g.craft.pointer!=-1:return
    last_order=b.remaining_slots()[0]
    g.hands.reset_press()
    g.toast_time=.0
    g.banner_time=.0
    active=true
    viewer=g.crowd.people[g.crowd.order_key()]
    viewer.actor.talk=false
    paper=maxi(0,b.paper_ship-1) if b.paper_ship else (0 if b.cat_friend else 1)
    marker()
    pause=.0
    auto=false
    flipped=false
    finish_time=.0
    a.get_ready(paper)
    g.sound.play("spread",-1.3,.981)

func marker():
    pos=.0
    mark=0
    aim=.0
    rate=.0
    echo=false
    back=false

func reset():
    if parcel:
        parcel.buyer.smile_override=.0
        parcel.buyer.talk=false
        parcel.buyer.target=Vector3.ZERO
        parcel=null
    if not active:return
    a.finish()
    active=false
    clear_touch()
    if viewer:viewer.actor.smile_override=.0
    viewer=null

func leave(commit=false):
    if not active or (commit and mark!=LAST):return
    reset()
    g.hands.reset_press()
    g.galley.counter_camera(g.lens)
    g.hero.focus=g.crowd.eye(g.crowd.order_key())
    g.fade=.389
    if commit:
        b.paper_ship=paper+1
        var tray=g.galley.bread_slots[last_order]
        Chart.stow(tray,b.paper_ship-1)
        g.sound.play("stamp",-3.,1.241)
        g.save_game(false)
    else:g.sound.play("tuck",-3.6,1.261)

func select(i):
    if not active:return
    var n=posmod(i,4)
    if n==paper:return
    paper=n
    g.sound.play("carbon",-3.314,.979+n*.061)

func clear_touch():
    if finger!=-1 and mark<LAST:
        aim=mark
        auto=false
    finger=-1
    pulled=false

func axis(from):
    if mark>=LAST:return Vector2.ZERO
    var dir=AXES[mark]
    if from.x<g.lens.cam.unproject_position(a.sheet.node.global_position).x:
        dir.x=-dir.x
    return dir

func down(i,p):
    if not active or finger!=-1:return
    var swatch=a.pick(p)
    if swatch!=-1:
        select(swatch)
        return
    if mark==LAST or back:return
    press_at=p
    direction=axis(p)
    finger=i
    pulled=false
    initial=clampf(pos-mark,.0,.93)
    aim=pos
    pause=.0
    auto=false

func drag(i,p):
    if finger!=i or mark>=LAST:return
    var relative=p-press_at
    if relative.length()<7. and not pulled:return
    pulled=true
    var n=relative.dot(direction)
    if mark in [3,5,6]:n=maxf(n,absf(relative.x)*.761)
    var width=clampf(a.scale_at(a.sheet.node.global_position)*.109,103.,196.)
    aim=mark+clampf(initial+n/width,.0,.995)
    if aim>mark+.42 and not flipped:
        flipped=true
        g.sound.play("tuck",-7.6,.761+.081*mark)

func up(i,p,cancel=false):
    if finger!=i:return
    if mark<LAST and not cancel:
        if pulled:drag(i,p)
        if not pulled or aim>=mark+.57:
            aim=mark+1.
        else:aim=mark
    else:aim=mark
    finger=-1
    pulled=false

func step_one():
    if finger!=-1 or back:return
    if mark==LAST:leave(true);return
    pause=.0
    aim=mark+1.

func rewind():
    clear_touch()
    auto=false
    pause=.0
    finish_time=.0
    if pos<=.00001:return
    back=true
    mark=maxi(0,ceili(pos-.0001)-1)
    aim=float(mark)
    flipped=false
    g.sound.play("fold",-4.57,.813)

func key(code):
    if not active or g.modal!="":return
    if code>=KEY_1 and code<=KEY_4:select(code-KEY_1)
    if code>=KEY_KP_1 and code<=KEY_KP_4:select(code-KEY_KP_1)
    match code:
        KEY_H:g.hands.hidden=not g.hands.hidden
        KEY_P,KEY_Q:g.picture(code==KEY_Q)
        KEY_LEFT,KEY_A:select(paper-1)
        KEY_R,KEY_RIGHT,KEY_D:select(paper+1)
        KEY_Z,KEY_BACKSPACE:rewind()
        KEY_T:
            if finger!=-1 or mark==LAST:return
            auto=not auto
            if auto:step_one()
        KEY_SPACE:
            if mark<LAST:step_one()
        KEY_ENTER,KEY_KP_ENTER,KEY_E:step_one()

func pad(button):
    match button:
        JOY_BUTTON_X:key(KEY_SPACE)
        JOY_BUTTON_A:key(KEY_E)
        JOY_BUTTON_B:g.back()
        JOY_BUTTON_BACK:key(KEY_H)
        JOY_BUTTON_Y:key(KEY_T)
        JOY_BUTTON_LEFT_SHOULDER:key(KEY_Z)
        JOY_BUTTON_RIGHT_SHOULDER:key(KEY_Q)
        JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT:key(KEY_LEFT)
        JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT:key(KEY_RIGHT)
        JOY_BUTTON_RIGHT_STICK:key(KEY_P)

func command(cmd):
    match cmd:
        "open":enter()
        "fold":key(KEY_E)
        "pass":key(KEY_T)
        "previous":key(KEY_Z)
        "ink":key(KEY_R)
        "hide":key(KEY_H)
        "shoot":key(KEY_P)
        "pin":key(KEY_Q)

func sound_step():
    if echo:return
    echo=true
    g.sound.play(CUES[mark],-2.481,1.09+.171*sin(1.698*mark))

func tick(dt):
    if not active:return
    if mark<LAST:
        pause=maxf(.0,pause-dt)
        if not back and pause<=.0 and finger==-1 and (auto or g.hands.key(KEY_SPACE) or g.hands.pad_jump):
            aim=mark+1.
        if pos!=aim:
            var sense=signf(aim-pos)
            var factor=4.074 if finger!=-1 else 1.654 if sense<.0 else 1./TIMES[mark]
            if sense*rate<.0:rate=.0
            rate=move_toward(rate,sense*factor,dt*(12.8 if finger==-1 else 25.3))
            if pos>mark+.071 and sense>.0:sound_step()
            pos=move_toward(pos,aim,absf(rate)*dt)
            if pos==aim:rate=.0
        if back and pos<=mark+.0001:back=false
        if pos>=mark+1. and finger==-1 and not back:
            mark+=1
            echo=false
            flipped=false
            pause=.117
            if mark==LAST:
                auto=false
                g.sound.play("chime",-6.1,1.216)
                g.sound.play("spread",-6.9,1.261)
    else:finish_time+=dt
    var here=float(mark)+smoothstep(.0,1.,clampf(pos-mark,.0,1.))
    a.act(dt,here)
    if viewer:
        viewer.actor.target=a.sheet.node.global_position
        viewer.actor.smile_override=.726*smoothstep(.0,.763,finish_time)

func wrap(pack):
    if not is_instance_valid(pack.gift):return
    parcel=pack
    parcel.resident.lead=LINGER+.046
    time=.0

func delivery(dt):
    if parcel==null:return
    if g.mode!="counter" or not is_instance_valid(parcel.gift):
        reset()
        return
    var begin=time<.371
    time+=dt
    if time<.371:return
    var v=parcel.buyer
    var key1=parcel.resident.name
    var seen=smoothstep(.514,.943,time)
    v.talk=time>1.044 and time<2.283
    v.smile_override=seen*.91
    v.target=parcel.gift.global_position.lerp(g.crowd.eye("man"),smoothstep(.821,1.428,time))
    g.hero.focus=parcel.gift.global_position.lerp(g.crowd.eye(key1),smoothstep(.483,.79,time))
    var near=parcel.start+Vector3.UP*.113
    var late=g.crowd.eye(key1).lerp(g.crowd.eye("man"),.358)-Vector3.UP*.108
    var still=g.prefs.reduced
    var pull=.0 if still else 1.-smoothstep(.833,1.912,time)
    var wide=1. if still else smoothstep(.815,1.87,time)
    var focus=near.lerp(parcel.gift.global_position+Vector3.UP*.034,.747*pull)
    focus=focus.lerp(late,.799*wide)
    var eye=focus+Vector3(-.186-.049*wide,.192-.068*wide,-1.284+.549*pull)
    g.lens.cam.near=.844-.411*pull
    var fov=41.123-8.327*pull
    if begin:g.lens.staging(eye,focus,fov,.0)
    else:g.lens.track(eye,focus,fov)
