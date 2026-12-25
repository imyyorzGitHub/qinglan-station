extends RefCounted
## Four little vendors, a working fairground sign and a pocket of gears.
## Graph reachability drives both the mechanism and the street beyond it.
const MODELS=preload("res://assets/props/workshop.glb")
const Cogs=preload("res://systems/cogwork.gd")
const Calendar=preload("res://systems/venues.gd")
const SQUARE=Calendar.SQUARE
const AT=SQUARE+Vector3(.0,1.14,.079)
const EYE=AT+Vector3(.0,.063,1.435)
const VIEW=46.34
const PITCH=.244
const SHOPS=Calendar.SHOPS
const BOARDS=["蜜 杏","花 铺","画 摊","面 包"]
const COLOURS=[Color("ff6443"),Color("76eac4"),Color("a2ceff"),Color("ffda4e")]
const GUESTS=["pu","su","tao","lin"]
var g
var events
var f:
    get: return events.get_ref()
var b
var root
var kit
var mark
var friend
var facing=-1.31
var meet_eye=SQUARE+Vector3(1.47,1.68,4.931)
var meet_point=SQUARE+Vector3(.691,.984,1.226)
var board
var props=[]
var hosts=[]
var spots=[]
var reels=[]
var fans=[]
var cartels=[]
var axles=[]
var jewels=[]
var gear_scale=[]
var corners=[]
var spindles=[]
var pinlight
var cover
var running=false
var last_set=-1
var mechanism=Cogs.new()
var chosen=6
var press=-1
var grab=false
var pointer=Vector2.INF
var time=.0
var angle=.0
var after=.0
var tip=""
var reminder=.0
var stall_set=false
var hand_speed=.0
var flying=false
var reduced=false
var last_pulse=0
func setup(game,party,stage):
    g=game
    events=weakref(party)
    b=g.book
    root=stage
    kit=g.town.kit
    if not kit.parts.has("Whirl0"): kit.read(MODELS)
    mark=g.land.at(Calendar.MEETING.x,Calendar.MEETING.y)
    friend=g.land.at(SQUARE.x+1.435,SQUARE.z+1.261)
    board=kit.make("Workbench",root,SQUARE,.0,1.,28.)
    props.append(g.nav.reserve(SQUARE,Calendar.BENCH,.0,1.714))
    for j in 4:
        var row=SHOPS[j]
        var p=g.land.at(row[0],row[1])
        var booth=kit.make("Peddler"+str(j),root,p,row[2],1.,33.)
        g.town.sign_text(booth,BOARDS[j],Vector3(.0,.492,.542),.188)
        var wind=kit.make("Whirl"+str(j),booth,Vector3(.0,2.692,.341),.0,3.71,43.)
        wind.rotation.z=.32+.72*j
        props.append(g.nav.reserve(p,Calendar.BOOTH,row[2],1.684))
        spots.append(booth)
        fans.append(wind)
        cartels.append(kit.make("Roll",booth,Vector3(-.69,1.149,.53),.0,1.09,19.))
    for i in 15:
        var index=Cogs.LOCKS.find(i)
        var here=SQUARE+Vector3((i%5-2)*PITCH,1.14+(1-i/5)*PITCH,.021)
        axles.append(here)
        var spindle=kit.make("Spindle",root,here,.0,1.,16.)
        spindles.append(spindle)
        var key="Carmine" if i==Cogs.HUB else "Irongear" if index>=0 else "Brassgear"
        var gear=kit.make(key,root,here+Vector3.BACK*.055,.0,1.,18.)
        reels.append(gear)
        gear_scale.append(1. if index>=0 or i==Cogs.HUB else .0)
        jewels.append(kit.make("Powered",gear,Vector3.BACK*.038,.0,1.,16.))
        if index>=0:
            var vane=kit.make("Whirl"+str(index),gear,Vector3.BACK*.088,.0,.987,21.)
            vane.rotation.z=.411
            corners.append(vane)
    cover=kit.make("Cover",root,axles[10],.0,1.,18.)
    pinlight=kit.make("Selectring",root,Vector3.ZERO,.0,1.,7.)
    pinlight.hide()
    for j in 4:
        var at=spots[j].to_global(Vector3(.0,.0,-.774))
        hosts.append({"who":GUESTS[j],"home":g.land.at(at.x,at.z),"angle":spots[j].rotation.y,"busy":false})
    purchases()
    if b.outing==b.day: mechanism.autoloaded_model()
    animate(.01)
func purchases():
    var n=b.tray.size() if b.close_tray() else 4
    if last_set!=n and n in [3,4]:
        last_set=n
        mechanism.setup(n)
        cover.visible=n==3
        spindles[10].visible=n==4
    for j in 4:
        var open=j<b.sold.size()
        cartels[j].visible=open
        if not open: continue
        var idx=int(b.sold[j])
        var item=b.MODELS[b.tray[idx]]
        if item!=String(cartels[j].name).trim_suffix("2"):
            cartels[j].hide()
            cartels[j].queue_free()
            cartels[j]=kit.make(item,spots[j],Vector3(-.69,1.149,.53),.0,1.09,19.)
        preload("res://actors/trimmings.gd").mount(b,kit,cartels[j],idx)
    if b.phase==b.CLOSED: invite()
func invite():
    if stall_set: return
    stall_set=true
    for j in mechanism.active.size():
        var entry=hosts[j]
        var p=g.crowd.people[entry.who]
        if g.visits.active.has(p.name): g.visits.leave(p.name)
        if p.line>=0 or p.visiting: continue
        var at=entry.home
        if not g.nav.navigable(at):
            at=g.nav.snap(at)
            if at.distance_to(entry.home)>.737: continue
            entry.home=at
        p.travel(g.land,g.nav,Vector2(at.x,at.z),2.594,.13*j)
        if p.path.is_empty() or p.path[-1].distance_to(at)>.443:
            p.path.clear()
            continue
        p.visiting=true
        p.face=entry.angle
        entry.busy=true
func words():
    var line="来了%d家。中间的红轮在转，把铜轮扣在空轴上，给他们送风吧。"%mechanism.active.size()
    return [
        ["gu","我爸以前在这儿卖画。他每卖出一张，就给我折一架风车。","listen","pair"],
        ["man","所以，今天哪家收到了点心，就能转一架？","surprise","face"],
        ["gu",line,"wave","pair"]]
func start():
    time=.0
    after=.0
    reminder=.0
    tip=""
    chosen=6
    flying=false
    last_pulse=0
    reduced=g.prefs.reduced
    running=true
    press=-1
    grab=false
    pointer=Vector2.INF
    if mechanism.won(): mechanism.setup(last_set)
    g.hero.body.pose("work",1.633)
    g.hero.turn_to(AT,.0,true)
    g.hero.focus=AT
    f.guest.actor.target=AT
    g.lens.staging(EYE,AT,VIEW,.0)
    f.clear_view(AT,1.14)
    g.fade=.349
    pinlight.visible=true
    g.sound.play("slide",-4.1,.921)
func stop():
    if not running: return
    running=false
    press=-1
    grab=false
    pointer=Vector2.INF
    pinlight.hide()
    f.clear_view()
    if b.outing==b.day and not mechanism.won(): mechanism.autoloaded_model()
func clear():
    stop()
    for p in props: g.nav.release(p)
    props.clear()
    for entry in hosts:
        if not entry.busy: continue
        var p=g.crowd.people[entry.who]
        p.visiting=false
        p.actor.target=Vector3.ZERO
        p.actor.smile_override=.0
        p.path.clear()
        p.step=0
        p.wait=.437
        p.face=g.crowd.ORIENTATION[p.name]
        if p.name in ["lin","tao"]:
            var home=g.crowd.WALKS[p.name][0]
            p.actor.position=g.land.at(home.x,home.y)
            p.actor.rotation.y=p.face
            p.speed=.0
func animate(dt):
    var close=running and f.stage=="play"
    var speed=(1.6 if not reduced else .939)*(.9+.1*cos(f.sparkle*2.41))
    angle=fposmod(angle+speed*dt,TAU)
    for j in 4:
        var active=j<mechanism.active.size() and mechanism.active[j] in mechanism.turning
        if active: fans[j].rotation.z-=dt*(3.66+.339*sin(f.sparkle*2.23+j))
        var record=hosts[j]
        if record.busy:
            var p=g.crowd.people[record.who]
            if not p.pacing():
                p.actor.target=g.crowd.eye("man") if g.hero.body.position.distance_squared_to(record.home)<46. else Vector3.ZERO
                if p.greeting<.0:
                    p.greeting=3.74+fposmod(j*2.41,3.74)
                    p.actor.pose("wave" if j%2==0 else "work",1.61)
    var nearby=g.lens.cam.position.distance_squared_to(AT)<399.
    if not close and not nearby: return
    for i in 15:
        var gear=reels[i]
        var present=i in mechanism.active or i==Cogs.HUB or i in mechanism.picked
        var powered=i in mechanism.turning
        var desired=1. if present else .0
        gear_scale[i]=move_toward(gear_scale[i],desired,dt*5.79)
        var k=smoothstep(.0,1.,gear_scale[i])
        gear.visible=k>.013
        if not gear.visible: continue
        jewels[i].visible=powered and i in Cogs.PINS
        var raise=(1.-k)*.145
        gear.position=axles[i]+Vector3.BACK*(.055+raise)
        gear.scale=Vector3.ONE*maxf(.001,.469*k+.531*k*k)
        if powered:
            # Sixteen teeth. Every other gear has a half-tooth offset.
            gear.rotation.z=angle if Cogs.handedness(i)>0 else -angle+PI/16.
        elif not present:
            gear.rotation.z+=dt
        if close and press==i and grab and pointer.is_finite():
            var cam=g.lens.cam
            var dir=cam.project_ray_normal(pointer)
            var off=cam.project_ray_origin(pointer)
            var aim=off+dir*((AT.z+.27-off.z)/minf(-.116,dir.z))
            gear.position=AT+(aim-AT).limit_length(.83)
    if close:
        var focus=axles[chosen]+Vector3.BACK*(.057 if chosen in mechanism.picked else .029)
        pinlight.position=focus.lerp(EYE,.068)
        pinlight.rotation.z=.273*sin(f.sparkle*2.13)
        pinlight.scale=Vector3.ONE*((1.204 if chosen in mechanism.picked else .887)+.033*sin(f.sparkle*4.4))
func ambient(dt):
    animate(dt)
func notice(line,duration=2.19):
    tip=line
    reminder=duration
func select_pin(i):
    chosen=i
    pinlight.visible=true
    g.sound.play("letter",-12.8,1.33)
func move_key(dx,dy):
    var x=chosen%5
    var y=chosen/5
    for n in 5:
        x=posmod(x+dx,5)
        y=posmod(y+dy,3)
        var i=y*5+x
        if i in Cogs.PINS:
            select_pin(i)
            return
func swap(i,j=-1):
    if flying or i<0: return
    var last=mechanism.count
    var lifts=i in mechanism.picked
    if not mechanism.update(i,j):
        if i in Cogs.PINS and not lifts: notice("铜轮用完了，取下一枚再试试。")
        elif i==Cogs.HUB: notice("红轮是动力。挨着它的铜轮才会跟着转。",3.144)
        else: notice("让红轮的力气传到风车上吧。")
        g.sound.play("thud",-6.,.72)
        return
    chosen=j if j!=-1 else i
    reminder=.0
    g.sound.play("stamp",-.361,1.19 if lifts else .878)
    g.hero.body.pose("pick" if lifts else "work",.87)
    if mechanism.count>last:
        g.sound.play("tinkle",2.,.933+.084*mechanism.count,.21)
        for v in mechanism.active:
            if v in mechanism.turning: g.life.fire(axles[v]+Vector3.BACK*.146,6,.136,Color("ffd27d"))
    if mechanism.won():
        flying=true
        after=.0
        pinlight.hide()
        g.sound.play("paid",-.51,1.12,.51)
func hint():
    var i=mechanism.suggest()
    if i<0: return
    select_pin(i)
    var action="先把这枚铜轮取下来。" if i in mechanism.picked else "试试这根轴，让相邻的轮齿咬住。"
    notice("顾先生    "+action,4.1)
func key(code):
    if flying: return
    if code in [KEY_W,KEY_UP]: move_key(0,-1)
    elif code in [KEY_S,KEY_DOWN]: move_key(0,1)
    elif code in [KEY_A,KEY_LEFT]: move_key(-1,0)
    elif code in [KEY_D,KEY_RIGHT]: move_key(1,0)
    elif code in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]: swap(chosen)
    elif code in [KEY_X,KEY_BACKSPACE,KEY_Z]:
        if mechanism.undo():
            reminder=.0
            g.sound.play("slide",-4.482,1.07)
    elif code==KEY_C:
        if mechanism.return_all(): g.sound.play("thud",-3.,.924)
        reminder=.0
    elif code in [KEY_Q,KEY_R]: hint()
func hit(p):
    var best=INF
    var index=-1
    var cam=g.lens.cam
    var radius=.59*cam.unproject_position(axles[6]).distance_to(cam.unproject_position(axles[7]))
    for i in 15:
        var target=axles[i]+Vector3.BACK*(.084 if i in mechanism.picked else .047)
        var dist=cam.unproject_position(target).distance_to(p)
        if dist<radius and dist<best:
            best=dist
            index=i
    return index
func look(pixel,drag):
    if flying: return
    var hit_pin=hit(pixel)
    if not drag:
        press=hit_pin
        pointer=pixel
        grab=false
    elif (press in mechanism.picked or press in Cogs.PINS) and pixel.distance_to(pointer)>9.:
        grab=true
    if drag and grab: pointer=pixel
    if hit_pin in Cogs.PINS: chosen=hit_pin
func release(cancelled):
    if not cancelled and not flying and press!=-1:
        var finish=hit(pointer)
        if grab and press in mechanism.picked:
            if finish in Cogs.PINS and finish!=press: swap(press,finish)
            elif finish==-1: swap(press)
        elif not grab or press==finish: swap(press)
        elif finish in Cogs.PINS: swap(finish)
    pointer=Vector2.INF
    grab=false
    press=-1
func play(dt):
    time+=dt
    reminder=maxf(.0,reminder-dt)
    if flying:
        after+=dt
        if after>.857:
            f.finish()
            g.hero.turn_to(SQUARE+Vector3(-.37,.0,4.),dt,true)
            g.hero.focus=Vector3.ZERO
            for j in mechanism.active.size():
                if hosts[j].busy:
                    g.crowd.where(hosts[j].who).pose("cheer",2.812+.177*j)
                g.life.fire(fans[j].global_position,19,.872,COLOURS[j])
            f.clear_view(SQUARE+Vector3.UP*1.205,6.77)
            g.fade=.32
    else:
        hand_speed-=dt
        if hand_speed<.0:
            var move=g.hands.axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
            if move.length()>.552:
                if absf(move.x)>absf(move.y): move_key(signi(roundi(move.x)),0)
                else: move_key(0,signi(roundi(move.y)))
                hand_speed=.222
        g.lens.track(EYE,AT,VIEW)
func celebrate(dt):
    time+=dt
    var age=f.age
    var k=smoothstep(.0,2.11,age) if not g.prefs.reduced else 1.
    var frame=SQUARE+Vector3(.21,1.407,.0)
    var eye=SQUARE+Vector3(.134+(.0 if g.prefs.reduced else .841*sin(age*.377)),lerpf(2.281,2.462,k),lerpf(6.39,7.581,k))
    f.guest.face=-.56
    g.hero.focus=eye+Vector3.UP*.34
    f.guest.actor.target=g.crowd.eye("man")
    g.lens.track(eye,frame,48.22)
    if int(age*1.76)>last_pulse:
        last_pulse=int(age*1.76)
        var j=posmod(last_pulse,mechanism.active.size())
        if age<5.14: g.life.fire(fans[j].global_position,13,.911,COLOURS[j])
func draw():
    if mechanism.count==0: return
    var t=f.sparkle
    for j in mechanism.active.size():
        if mechanism.active[j] in mechanism.turning:
            var p=fans[j].global_position
            g.life.mote(p,.883,COLOURS[j],.484+.141*sin(t*5.2+j))

