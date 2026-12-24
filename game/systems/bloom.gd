extends RefCounted
## The flowers have been pressed in Su's book since spring. Paper-thin,
## they turn in the wind. A missed blossom waits, snagged on the long grass.
const ORIGIN=Vector3(-22.23,3.16,2.74)
const RADIUS=Vector2(2.587,1.779)
const DROPS=[Vector2(-1.69,.28),Vector2(.71,-1.04),Vector2(1.61,.627),
    Vector2(-.6,1.304),Vector2(-1.22,-.937),Vector2(1.12,-.194)]
const PLAY_EYE=ORIGIN+Vector3(.237,4.318,6.172)
const LOOK=ORIGIN+Vector3(.0,1.214,.0)
var g
var events
var f:
    get: return events.get_ref()
var h
var b
var kit
var root
var mark
var friend
var facing=-.714
var meet_eye=ORIGIN+Vector3(-1.27,1.458,3.81)
var meet_point=ORIGIN+Vector3(.671,.969,.0)
var running=false
var trug
var bower
var flecks=[]
var drops=[]
var beads=[]
var cords=[]
var time=.0
var pulse=.0
var gathered=0
var total=0
var started=0
var caught_in_air=0
var twirl=.0
var goal=Vector2.INF
var catch_caption=""
var reward_at
var cine_pos
var pause_until=.0
var cloud_time=.0
var basket_back=false
var order=0
var reserves=[]
func setup(game,party,site):
    g=game
    events=weakref(party)
    h=g.hero
    b=g.book
    root=site
    kit=g.town.kit
    if not kit.parts.has("Circlet"): kit.read(f.PRESSED)
    mark=ground(Vector2(.196,.181))
    friend=ground(Vector2(2.142,-1.121))
    var edge=ground(Vector2(.0,-1.943))
    bower=kit.make("Bower",site,edge,.0,1.,21.)
    for s in [-1.,1.]:
        var post=ground(Vector2(s*2.49,-1.943))
        reserves.append(g.nav.reserve(post,Vector2(.252,.252),.0,1.06))
    for j in 6:
        var bud=kit.make("Catch"+str(j%3),site)
        var halo=kit.make("Circle",site)
        var pit=kit.make("Catch"+str(j%3),site,edge+Vector3((j-2.5)*.49,1.8+.126*sin(j*2.47),.08),.0,1.53,20.)
        var cord=kit.make("Pinstring",site,pit.position,.0,1.,20.)
        var x=(j-2.5)*.49
        cord.scale.y=(edge.y+2.379+.082*x*x-pit.position.y)/.72
        cords.append(cord)
        pit.rotation.x=1.291
        pit.rotation.z=.2*cos(j*2.43)
        pit.hide()
        beads.append(pit)
        bud.hide()
        halo.hide()
        drops.append({"bud":bud,"halo":halo,"phase":0,"clock":.0,"spot":Vector3.ZERO,"from":Vector3.ZERO,"pace":.0})
    for j in 64:
        var piece=kit.make("Sigh",root)
        piece.visible=false
        flecks.append(piece)
    purchases()
func ground(p):
    return g.land.at(p.x+ORIGIN.x,p.y+ORIGIN.z)
func purchases():
    total=b.tray.size()+b.tray.count(b.PIE)
    for j in 6:
        beads[j].visible=(j<total)
        cords[j].visible=(j<total)
func words():
    var line="六颗核，正够串一圈。风把花吹起来了，拿篮子接呀！"
    if total<6: line="今天有%d颗核，不够的我用彩绳补。快接，别让花飞走啦！"%total
    return [
        ["su","春天你跑来问我，能不能把杏花留到暑假。","wave","pair"],
        ["man","那是我一年级的事了……你还记得呀？","surprise","face"],
        ["su","我把花夹在了书里。你留下的杏核呢，磨成了珠子。","listen","face"],
        ["su",line,"cheer","pair"]]
func start():
    h.can_fly=false
    time=.0
    started=0
    gathered=0
    caught_in_air=0
    pulse=.0
    twirl=.0
    running=true
    catch_caption=""
    basket_back=false
    goal=Vector2.INF
    h.body.pose("listen",.934)
    h.body.petal_catch=.0
    h.turn_to(ORIGIN+Vector3(-.42,1.,3.),.0,true)
    f.guest.face=-1.14
    h.focus=Vector3.ZERO
    if is_instance_valid(h.body.garland): h.body.garland.hide()
    trug=kit.make("Trug",null)
    h.body.carry_object(trug)
    for row in drops:
        row.phase=0
        row.clock=.0
        row.bud.hide()
        row.halo.hide()
    pause_until=.69
    g.lens.staging(PLAY_EYE,LOOK,43.71,.0 if g.prefs.reduced else .616)
    f.clear_view(ORIGIN+Vector3.UP,3.83)
    g.sound.play("letter",-.76,1.24)
    g.sound.play("tinkle",-4.,.86,.257)
func stop():
    if not running: return
    running=false
    h.can_fly=true
    h.body.petal_catch=.0
    if is_instance_valid(trug) and h.body.carry==trug: h.body.carry_object()
    trug=null
    for row in drops:
        row.bud.hide()
        row.halo.hide()
    h.body.smile_override=.0
    f.dress()
    f.clear_view()
func clear():
    stop()
    for stamp in reserves: g.nav.release(stamp)
    reserves.clear()
func key(code):
    if code in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]:
        h.jump()
func look(pixel,_drag):
    if time<.418: return
    var cam=g.lens.cam
    var dir=cam.project_ray_normal(pixel)
    if dir.y>-.04: return
    var from=cam.project_ray_origin(pixel)
    var pt=from+dir*((ORIGIN.y-from.y)/dir.y)-ORIGIN
    goal=(Vector2(pt.x,pt.z)/RADIUS).limit_length(.96)*RADIUS
    var near=89.
    for rec in drops:
        if rec.phase!=1: continue
        var p=rec.spot-ORIGIN
        for target in [rec.spot,rec.bud.position]:
            var dist=cam.unproject_position(target).distance_to(pixel)
            if dist<near:
                near=dist
                goal=Vector2(p.x,p.z)
func release(cancelled):
    if cancelled: goal=Vector2.INF
func run(dt):
    var p=h.body.position-ORIGIN
    var xz=Vector2(p.x,p.z)
    var stick=g.hands.movement()
    if stick.length_squared()>.017:
        goal=Vector2.INF
    elif goal.is_finite():
        var delta=goal-xz
        stick=(delta*3.05).limit_length()
        if delta.length()<.041:
            stick=Vector2.ZERO
            goal=Vector2.INF
    var slow=g.prefs.reduced
    var angle=atan2(PLAY_EYE.x-LOOK.x,PLAY_EYE.z-LOOK.z) if not goal.is_finite() else .0
    var speed=.646 if slow else .701
    h.tick(dt,stick*speed,angle,true,false,true)
    var v=h.body.position-ORIGIN
    var uv=Vector2(v.x,v.z)/RADIUS
    if uv.length_squared()>1.:
        var clamped=uv.normalized()*RADIUS
        var spot=ground(clamped)
        h.body.position=Vector3(spot.x,maxf(spot.y,h.body.position.y),spot.z)
        var n=Vector3(uv.x/RADIUS.x,.0,uv.y/RADIUS.y).normalized()
        h.velocity-=n*maxf(.0,n.dot(h.velocity))
    g.sound.step()
    if h.stepped!=0: b.steps+=1
    if h.dipped: g.sound.play("thud",-9.,.821)
func ambient(dt):
    cloud_time+=dt
    var near=g.lens.cam.position.distance_squared_to(ORIGIN)<179.
    var count=14 if not running else (58 if f.stage=="celebrate" else 34)
    if g.prefs.reduced or g.prefs.quality==0: count=int(count*.53)
    if not near: count=0
    for j in flecks.size():
        var n=flecks[j]
        n.visible=j<count
        if not n.visible: continue
        var t=cloud_time*(.158+.077*abs(sin(1.45*j)))+j*.6187
        var a=fposmod(t,1.)
        var side=sin(.78*floorf(t)+j*2.398)
        var u=3.71*side+.72*sin(t*4.32)+.783*a-.58
        var depth=1.879*cos(floorf(t)*5.48+j*.461)+.614*sin(3.731*t)
        n.position=ORIGIN+Vector3(u,3.83*(1.-a)+.022,depth)
        var s=(1.39+.811*sin(j*3.19))*smoothstep(.0,.086,a)*(1.-smoothstep(.92,1.,a))
        n.scale=Vector3.ONE*maxf(.001,s)
        n.rotation=Vector3(1.23*sin(13.78*t),t*9.726,1.143*sin(t*14.7))
    if not near: return
    for j in 6: beads[j].rotation.x=1.21+.131*sin(cloud_time*2.128+j*1.437)
    if f.guest!=null and not f.guest.pacing() and running:
        f.guest.actor.target=h.body.position+Vector3.UP*1.23
        var delta=h.body.position-friend
        f.guest.face=atan2(delta.x,delta.z)
func dispatch():
    var i=started
    var a=drops[i]
    a.phase=1
    a.bud.show()
    a.halo.show()
    a.spot=ground(DROPS[(i+order)%6])
    a.clock=.0
    a.pace=2.633+.31*sin(i*2.76)
    a.halo.position=a.spot+Vector3.UP*.041
    a.bud.position=a.spot+Vector3.UP*2.88
    a.bud.scale=Vector3.ONE*.01
    g.sound.play("flutter",-8.94,1.08+i*.026)
    started+=1
    pause_until=time+1.961+.224*sin(1.27*i)
func land(row,idx):
    row.phase=2
    row.clock=.0
    row.from=row.bud.position
    row.halo.hide()
    gathered+=1
    var early=not h.grounded and h.body.position.y-row.spot.y>.2
    if early: caught_in_air+=1
    pulse=1.
    catch_caption="跳起来接住啦" if early else "好香呀" if gathered==1 else ""
    twirl=1.
    if gathered%2==1: f.guest.actor.pose("cheer",1.49)
    g.sound.play("coin",-4.06,1.+.044*gathered)
    g.life.fire(row.from,14,.536,Color("ffb294") if idx%2==0 else Color("ffeb81"))
    row.pace=gathered
func play(dt):
    time+=dt
    pulse=move_toward(pulse,.0,dt*.991)
    twirl=move_toward(twirl,.0,dt*2.3)
    if started<total and time>pause_until and started-gathered<2: dispatch()
    var nearest=INF
    var wish=Vector3.ZERO
    var lift=.0
    var done=true
    for i in started:
        var row=drops[i]
        var bud=row.bud
        row.clock+=dt
        var t=row.clock
        if row.phase==1:
            done=false
            var a=clampf(t/row.pace,.0,1.)
            var near=1.-smoothstep(.755,1.,a)
            var drift=Vector3(.366*sin(3.437*t+i+.836),.0,.182*cos(4.918*t+i))*near
            var height=.51+2.53*pow(1.-a,1.32)+.111*cos(t*3.47+i)
            bud.position=row.spot+drift+Vector3.UP*height
            bud.rotation=Vector3(.792+.33*cos(t*4.51+i),.28*sin(4.37*t),t*1.532+i)
            bud.scale=Vector3.ONE*maxf(.001,4.27*smoothstep(.0,.436,t))
            row.halo.rotation.y=1.76*t
            row.halo.scale=Vector3.ONE*maxf(.001,(1.17+.083*cos(4.813*t))*smoothstep(.0,.19,t))
            var d=bud.position-h.body.position
            var gap=Vector2(d.x,d.z).length()
            var reach=smoothstep(1.11,.41,gap)*smoothstep(2.2,1.3,d.y)
            lift=maxf(lift,reach)
            var priority=gap+maxf(.0,d.y-1.33)*.626
            if priority<nearest:
                wish=bud.position
                nearest=priority
            if gap<.636 and d.y<1.43 and d.y>-.22:
                land(row,i)
        elif row.phase==2:
            if t<.478: done=false
            var k=smoothstep(.0,.423,t)
            var nx=(row.pace-1)%3
            var ny=floorf((row.pace-1)/3.)
            var local=Vector3((nx-1)*.081,.051+.015*cos(i*3.),-.051+.093*ny)
            var aim=trug.to_global(local)
            bud.position=row.from.lerp(aim,k)+Vector3.UP*.158*sin(k*PI)
            bud.scale=Vector3.ONE*lerpf(4.19,1.182,k)
            bud.rotation=Vector3(.31+.423*(1.-k),i+1.123*k,.284*sin(i*4.73))
    h.focus=wish
    lift=maxf(lift,twirl*.732)
    h.body.petal_catch=lerpf(h.body.petal_catch,lift,1.-exp(-dt*12.))
    h.body.smile_override=pulse*.63
    if gathered>=total and done and h.grounded:
        h.hold_still(.42)
        var pivot=h.body.position
        var aim=pivot+Vector3(.0,1.317,.0)
        cine_pos=aim+Vector3(-.528,.29,2.21)
        var check=g.nav.camera_space(aim,(cine_pos-aim).normalized(),2.373)
        if check<1.98: cine_pos=aim+Vector3(1.05,.27,1.784)
        reward_at=aim
        order=(order+2)%6
        h.body.petal_catch=.0
        trug.scale=Vector3.ONE
        f.finish()
        f.guest.actor.pose("wave",2.82)
        f.guest.actor.smile_override=.91
        g.life.fire(pivot+Vector3.UP*1.596,25,.91,Color("ffcec1"))
        g.sound.play("tinkle",-1.77,1.08,.13)
func celebrate(dt):
    time+=dt
    var t=f.age
    var k=smoothstep(.0,1.38,t)
    if g.prefs.reduced: k=1.
    var view=cine_pos+Vector3(.2*sin(t*.692),.07*sin(t*1.22),.0)
    h.turn_to(cine_pos,dt)
    h.focus=cinematic_eye()
    f.guest.actor.smile_override=.761*(1.-smoothstep(1.87,2.36,t))
    h.body.smile_override=.943*smoothstep(.67,1.11,t)*(1.-smoothstep(1.833,2.27,t))+.32*pow(maxf(.0,sin(.93*t)),2.)
    if not basket_back:
        var fade=1.-smoothstep(.0,.374,t)
        if is_instance_valid(trug): trug.scale=Vector3.ONE*maxf(fade,.001)
        for row in drops:
            if row.phase==2: row.bud.scale=Vector3.ONE*maxf(.001,fade)
        if t>.39:
            basket_back=true
            h.body.carry_object()
            trug=null
            for row in drops: row.bud.hide()
    g.lens.track(PLAY_EYE.lerp(view,k),LOOK.lerp(reward_at,k),lerpf(43.71,36.61,k))
    f.clear_view(reward_at,lerpf(3.83,1.371,k))
func cinematic_eye():
    return cine_pos+Vector3.UP*.151
func draw():
    if not running: return
    for row in drops:
        if row.phase==1:
            g.life.mote(row.bud.position,.694,Color("ff856d"),.734)
            g.life.mote(row.halo.position,1.069,Color("ffcf77"),.441,5.,.0)
    if goal.is_finite() and f.stage=="play":
        g.life.mote(ground(goal)+Vector3.UP*.123,.396,Color("ffe4aa"),.861,5.)

