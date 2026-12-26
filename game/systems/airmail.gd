extends RefCounted
## Collect lost letters on a glide or by running along the roof ridge.
## No separate level or timer. Taking the high path is always optional.
const MAIL=["Scarletmail","Indigomail","Dandelionmail"]
const NAMES=["风车坡","灯塔岬","杏树坡"]
const SITES=[Vector3(-4.83,10.87,-5.52),Vector3(11.11,9.22,17.32),Vector3(-21.23,13.22,-9.74)]
const BRIGHT=[Color("ffe57d"),Color("d4ffff"),Color("ffef93")]
const RIND="res://assets/props/sunveil.glb"
var g
var shimmer=[]
var wake=.0
var was_buoyant=false
var has_lift=false
var time=0.
var boxes=[]
var stamp_time=.0
var unwrapped=false
var steer=false
var lift=-1
var nearest=-1
var on_tiles=false
var unlocked=false
func setup(game):
    g=game
    var kit=g.town.kit
    for i in MAIL.size():
        var note=kit.make(MAIL[i],g.town,SITES[i],.0,1.04,40.)
        var l=kit.make("MailL",note,Vector3(.315,.042,.0))
        var r=kit.make("MailR",note,Vector3(-.315,.042,.0))
        boxes.append([note,l,r])
        note.visible=false
func set_sail():
    var target=g.book.wind_mail()==3 and g.book.ocean
    var kit=g.town.kit
    var own=g.book.cellar.size()==7
    var citrus=own and g.book.wing==1
    if own and not kit.parts.has("Zest"):kit.read(RIND)
    g.hero.change_umbrella(target,citrus)
    has_lift=own
    g.hero.pier_breeze=g.town.landmarks.fountain if own else Vector3.INF
    shimmer.clear()
    was_buoyant=false
    wake=.0
func swap_peel():
    if g.book.cellar.size()!=7:return
    g.book.wing=1-g.book.wing
    set_sail()
    g.sound.play("fizz",-6.,1.32)
    g.save_game(false)
func toggle():
    if g.book.wind_mail()!=3: return
    g.book.ocean=not g.book.ocean
    g.book.wing=0
    set_sail()
    g.sound.play("pat",-3.,1.12)
    g.save_game(false)
func source(i):
    var p=g.hero.UPDRAFTS[i]
    return g.land.at(p.x,p.z)
func path_yaw(i):
    var u=source(i)-SITES[i]
    return atan2(u.x,u.z)
func choose(i):
    if g.mode!="field" or i<0 or i>=MAIL.size(): return
    var where=source(i)
    if not g.hero.can_fly:
        g.tell("手里还捧着东西呢。先送到，再去乘风吧。")
        return
    g.quest.auto_tag="air"+str(i)
    g.life.route(g.nav.route(g.hero.body.position,where))
    g.lens.can_drift=not g.prefs.reduced
    if not g.hero.go(where): g.tell("这里过不去，试试从另一边绕。")
func arrive(i):
    if g.hero.body.position.distance_to(source(i))>1.86: return
    g.hero.turn_to(SITES[i],.0,true)
    if not g.prefs.reduced:
        g.lens.goal_yaw=path_yaw(i)
        g.lens.goal_pitch=.035
    g.tell("长按跳跃，让风把伞托起来。",3.55,"高过屋顶，再向前飞")
func claim(i):
    if i+5 in g.book.letters: return
    g.book.letters.push_front(i+5)
    var pos=boxes[i][0].position
    boxes[i][0].visible=false
    g.life.fire(pos,21,1.31,BRIGHT[i])
    g.life.item(MAIL[i],pos,g.hero.body.position+Vector3.UP,.51,.0,.41,.89)
    g.sound.play("letter",.0,1.17)
    g.sound.play("tinkle",.0,1.06,.16)
    var n=g.book.wind_mail()
    if n==3:
        g.book.ocean=true
        g.book.wing=0
        set_sail()
        unlocked=true
    g.reward("风里的信   %d / 3"%n)
    stamp_time=2.25
    g.moments.post.wind=path_yaw(i)
    g.moments.post.memory=i
    unwrapped=true
    g.save_game(false)
func tick(dt):
    time+=dt
    var hero=g.hero
    var p=hero.body.position
    var flying=hero.glide>.09
    var field=g.mode=="field"
    if has_lift:bubbles(hero,dt)
    on_tiles=field and hero.grounded and g.nav.rooftop(p)>.0
    var near_lift=g.quest.wind_spot if field else -1
    if lift!=near_lift:
        lift=near_lift
        steer=false
    if lift>=0 and not g.prefs.reduced and flying and hero.dy>1.68 and g.hands.stick.length_squared()<.041 and not steer:
        steer=true
        if not g.hands.looking() and hero.velocity.length_squared()<.29 and not (lift+5) in g.book.letters:
            g.lens.goal_yaw=path_yaw(lift)
            g.lens.goal_pitch=.33
    if on_tiles and g.flag("roofs"):
        g.tell("屋瓦还是热的。",2.64,"再跳一下，撑伞就能飞下去")
    nearest=-1
    var best=400.
    for j in boxes.size():
        var row=boxes[j]
        var note=row[0]
        var enabled=g.book.delivered and not j+5 in g.book.letters
        note.visible=enabled
        if not enabled: continue
        var t=time+j*3.12
        var yaw=path_yaw(j)
        note.position=SITES[j]+Vector3(.37*sin(t*.98),.202*sin(2.63*t),.25*cos(t*1.32))
        note.rotation=Vector3(.163*sin(t*1.62),yaw+.17*sin(2.64*t),.121*sin(t*2.58))
        var flap=.25+.59*sin(t*6.17+j)
        row[1].rotation.z=flap
        row[2].rotation.z=-flap
        var d=note.position-p-Vector3.UP
        var gap=d.x*d.x+d.z*d.z
        if field and (flying or on_tiles) and gap<3.72 and absf(d.y)<(3.25 if on_tiles else 2.64):
            claim(j)
            continue
        if gap<best and (flying or on_tiles or j==lift):
            best=gap
            nearest=j
    if unwrapped and field:
        stamp_time-=dt
        if stamp_time<=0. and hero.grounded:
            unwrapped=false
            g.moments.post.arrive()
            if unlocked:
                unlocked=false
                g.banner("雏菊晴空伞","在手记的明信片页，可以换回红白伞。",3.18)
            else:
                var controls="手记读信  ·  相机留影"
                if not g.touch:controls="↑ 手记读信  ·  → 拍照" if g.hands.pad else "B 读信  ·  P 拍照"
                g.tell("信封上是妈妈的字！",4.42,controls)
func bubbles(hero,dt):
    var floaty=hero.glide>.41 and g.mode=="field"
    var p=hero.body.position
    var near=Vector2(p.x-hero.pier_breeze.x,p.z-hero.pier_breeze.z).length()<1.63
    if not was_buoyant and floaty and near:g.sound.play("fizz",-4.,.743)
    was_buoyant=floaty
    if not floaty or not hero.citrus or hero.skyhook.spread<.74 or g.prefs.reduced:
        wake=.0
    else:
        wake-=dt
        if wake<=.0:
            wake=.029+fposmod(time*3.79,.047)
            var s=1. if fposmod(time,.17)<.097 else -1.
            var hem=hero.skyhook.tip
            var rim=Vector3((hem.x-.013)*s,hem.y-.014,.0).rotated(Vector3.UP,.32*sin(time*2.32))
            var v=hero.umbrella.to_global(rim)
            var wind=Vector3(.241*s,.289+.174*sin(time*7.5),.21*sin(time*15.6))-.286*hero.velocity
            shimmer.append([v,wind,.0,.974+.325*cos(4.372*time),.116+.0336*sin(time*40.1),time])
    for j in range(shimmer.size()-1,-1,-1):
        var bubble=shimmer[j]
        bubble[2]+=dt
        if bubble[2]>bubble[3]:
            shimmer.remove_at(j)
            continue
        bubble[0]+=bubble[1]*dt
        bubble[1].y+=.54*dt
func draw_bubbles():
    if g.prefs.reduced or g.mode not in ["field","photo","cycle"]:return
    var well=g.hero.pier_breeze
    var fx=g.life
    if g.lens.cam.position.distance_squared_to(well)<375.:
        for j in 42:
            var t=time*(.311+.113*cos(j*2.371))+j*.381
            var v=fposmod(t,1.)
            var angle=j*2.34+v*5.715
            var ring=.871+.326*cos(j*5.161)+.096*sin(t*8.94)
            var lift=well+Vector3(sin(angle)*ring,.086+v*8.741,cos(angle)*ring)
            var size=.121+.044*sin(j*3.+time*3.8)
            var k=sin(v*PI)*.814+.197
            fx.mote(lift,size*1.189,Color("e2fffb"),k,8.,.326*cos(2.*angle))
            if j%4==0:fx.mote(lift+Vector3(.117,.067,.071),size*.563,Color("fff7a2"),k,1.,v*6.)
    for bubble in shimmer:
        var t=bubble[2]/bubble[3]
        var p=bubble[0]+Vector3.RIGHT*.063*sin(3.14*t+bubble[5]*3.)
        var size=bubble[4]*(.681+t*.51)
        var visible=smoothstep(.0,.136,t)*(1.-smoothstep(.73,1.,t))
        fx.mote(p,size,Color("fffddd"),visible,8.,.372*sin(3.*t))
        if t>.732:fx.mote(p,size*1.26,Color("fff4af"),visible,1.,TAU*t)
func draw():
    if not g.book.delivered: return
    if has_lift:draw_bubbles()
    for j in boxes.size():
        var to=boxes[j][0]
        if not to.visible or to.position.distance_squared_to(g.lens.cam.position)>961.: continue
        var fx=g.life
        for i in 7:
            var a=time*1.34+(i/7.)*TAU
            var pos=to.position+Vector3(.921*sin(a),.433*cos(a*1.52),.629*cos(a))
            fx.mote(pos,.168,BRIGHT[j],.52+.46*sin(a*4.+time),1.,a)
        if j!=lift or not g.hero.can_fly: continue
        var u=g.hero.UPDRAFTS[j]
        var top=Vector3(u.x,u.y+8.03,u.z)
        for k in 18:
            var v=fposmod(time*.403+k/18.,1.)
            var p=top.lerp(to.position,v)
            p+=Vector3(.27*sin(v*14.+time*.49),sin(v*PI)*.372,.24*cos(v*13.42))
            fx.mote(p,.134,BRIGHT[j],.94*sin(v*PI),4.,.5)
    g.life.pool.visible_instance_count=g.life.used
