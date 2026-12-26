extends RefCounted
## The town pays for one lamp per coin in the till. A dimmer pier can
## still watch the whole show. No money leaves the shop in this scene.
const SKY=preload("res://systems/asterism.gd")
const NIGHT="res://assets/props/twilight.glb"
const PAPER=preload("res://shaders/lantern.gdshader")
const WARM=[Color("ff7141"),Color("ffc263"),Color("ff8e66"),Color("82f5cb"),Color("ffdb79")]
const EYE=Vector3(3.994,2.47,33.658)
const AIM=EYE+Vector3(-30.63,11.466,19.385)
const FOV=51.36
const FORWARD=Vector3(-.845,.0,.535)
const ACROSS=Vector3(.535,.0,.845)
const Calendar=preload("res://systems/venues.gd")
const MASTS=Calendar.MASTS
const TOWN_LIGHTS=Calendar.AVENUES
var g
var events
var f:
    get: return events.get_ref()
var b
var kit
var hero
var root
var mark
var friend
var facing=-1.09
var meet_eye=Vector3(4.046,2.667,33.892)
var meet_point=Vector3(2.161,2.069,35.92)
var lamps=[]
var strings=[]
var swarm=[]
var shared
var bright
var finder
var caster=SKY.new()
var time=.0
var running=false
var lit=0
var count=0
var stage=-1
var night=.0
var scene_time=.0
var aim=Vector2.INF
var evening=.0
var lit_last=-1
var lanterns_on=false
var ending=.0
var cup=false
var lookout=false
var wooden=[]
var bases=[]
func material(active):
    var mat=ShaderMaterial.new()
    mat.shader=PAPER
    mat.set_shader_parameter("strength",active)
    return mat
func colour(prop,mat):
    for n in prop.get_children():
        if String(n.name)=="Silk":
            n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            n.material_override=mat
func setup(game,party,node):
    g=game
    events=weakref(party)
    b=g.book
    kit=g.town.kit
    hero=g.hero
    root=node
    mark=g.land.at(1.712,35.427)
    friend=g.land.at(2.538,36.561)
    if not kit.parts.has("Starlight"): kit.read(NIGHT)
    bright=material(1.)
    bright.set_shader_parameter("night",1.)
    shared=material(.0)
    for i in 3:
        var z=MASTS[i]
        var pos=Vector3(3.2,1.073,z)
        var rig=kit.make("Dockrig" if i<2 else "Goldrig",node,pos,.0,1.,51.)
        colour(rig,shared)
        wooden.append(rig)
        var width=1.51 if i<2 else 2.92
        for j in 5:
            var slot=(j-2)*.394
            var height=(3.44 if i<2 else 3.69)-(.39 if i<2 else .52)*(1.-slot*slot)
            var lamp=kit.make("Lantern"+str((j+2*i)%5),rig,Vector3(width*slot,height,.0),.27*j,1.013 if i<2 else 1.413,39.)
            var mat=material(.0)
            colour(lamp,mat)
            lamps.append([lamp,mat,i*5+j])
    for k in TOWN_LIGHTS.size():
        var entry=TOWN_LIGHTS[k]
        var p=g.land.at(entry[0],entry[1])
        var span=kit.make("Avenue",node,p,entry[2],1.,37.)
        colour(span,shared)
        wooden.append(span)
        for flank in [-1.,1.]:
            var foot=span.to_global(Vector3(3.33*flank,.0,.0))
            bases.append(g.nav.reserve(g.land.at(foot.x,foot.z),Vector2(.077,.077),entry[2],3.698))
        for j in 7:
            var x=(j-3)*.278
            var v=Vector3(x*3.33,3.54-.44*(1.-x*x),.0)
            var lamp=kit.make("Lantern"+str((j+2*k)%5),span,v,1.51*j,.924,27.)
            colour(lamp,shared)
            strings.append(lamp)
    for j in 49:
        var fly=kit.make("Float"+str(j%4),node)
        colour(fly,bright)
        fly.hide()
        swarm.append(fly)
    caster.setup(g,node,EYE,AIM,FOV)
    purchases()
    if b.outing==b.day: lanterns_on=true
func purchases():
    lit=0
    for slot in b.sold: lit+=b.price(b.tray[slot])
    if b.phase==b.CLOSED and not lookout:
        # Uncle Tao walks over to tend the lights. He stays on the pier,
        # visible on the way in but clear of the family two-shot.
        lookout=true
        var hand=g.crowd.people.tao
        hand.visiting=true
        hand.travel(g.land,g.nav,Vector2(4.046,29.342),1.96)
        hand.face=2.337
    if lit!=lit_last:
        RenderingServer.global_shader_parameter_set("lamp_count",float(lit))
        lit_last=lit
func words():
    var cheer="十五盏，正好从桥头亮到海上！" if lit==15 else "今天点了%d盏。站到这儿，连水里也有一排。"%lit
    return [
        ["lan","我头一回值夜班，你外婆在码头挂了一盏灯。","listen","pair"],
        ["man","一盏？照得见航道吗？","surprise","face"],
        ["lan","船有灯塔。她只是想告诉我，岸上还有个人，醒着呢。","laugh","face"],
        ["man",cheer,"cheer","pair"],
        ["lan","来，掌心托着这个星盘。把金星和蓝星转到一起。","hand","pair"]]
func start():
    time=.0
    count=0
    stage=-1
    cup=false
    running=true
    lanterns_on=false
    starset(false)
    hero.turn_to(AIM,.0,true)
    f.guest.face=facing
    hero.focus=AIM
    f.guest.actor.target=AIM
    hero.body.hat_angle=-.182
    hero.body.pose("listen",1.21)
    finder=kit.make("Planisphere",null,Vector3.ZERO,.0,.714)
    hero.body.carry_object(finder)
    g.goal_hour=1.
    g.sound.play("letter",-3.,.86)
    g.sound.play("tinkle",-.473,.799,.38)
    g.sound.music("coda")
    var intro=hero.body.position+FORWARD*1.531+ACROSS*.891+Vector3.UP*1.316
    g.lens.staging(intro,hero.body.position+FORWARD*.218+Vector3.UP*1.141,39.12,.37)
    f.clear_view(EYE+FORWARD*5.,2.381)
    g.fade=.314
func starset(on):
    if not on: caster.close()
    for j in swarm.size(): swarm[j].visible=on
func stop():
    if not running: return
    running=false
    caster.close()
    if is_instance_valid(hero.body.carry) and hero.body.carry==finder:
        hero.body.carry_object()
    finder=null
    hero.body.hand_in_hand=.0
    if f.guest!=null:
        f.guest.actor.hand_in_hand=.0
        f.guest.actor.talk=false
        if f.guest.joining:
            f.guest.joining=false
            f.guest.travel(g.land,g.nav,Vector2(friend.x,friend.z),1.67)
        f.guest.face=facing
    hero.body.talk=false
    lanterns_on=b.outing==b.day
    if not lanterns_on: starset(false)
    g.update_hour()
    g.sound.music(g.track_for_shift())
    f.clear_view()
func clear():
    stop()
    for stamp in bases: g.nav.release(stamp)
    bases.clear()
    if lookout:
        var hand=g.crowd.people.tao
        hand.visiting=false
        hand.actor.target=Vector3.ZERO
        hand.face=g.crowd.ORIENTATION.tao
        var home=g.crowd.WALKS.tao[0]
        hand.actor.position=g.land.at(home.x,home.y)
        hand.actor.rotation.y=hand.face
        hand.step=0
        hand.path.clear()
        hand.speed=.0
        lookout=false
    RenderingServer.global_shader_parameter_set("lamp_count",.0)
func key(code):
    if stage<0 or caster.solved: return
    if code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_R]:
        caster.align_stars()
    elif code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT] and g.hands.pad:
        var d={KEY_UP:Vector2.UP,KEY_DOWN:Vector2.DOWN,KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT}[code]
        caster.wheel=caster.limit(caster.wheel+d*.182)
func look(p,drag):
    if stage<0: return
    aim=p
    caster.touch(p,drag)
func release(cancelled):
    caster.release(aim,cancelled)
func ambient(dt):
    scene_time+=dt
    var night_now=g.land.time_color.z
    var lights=smoothstep(.61,.901,g.hour)
    if absf(evening-lights)>.001 or absf(night-night_now)>.001:
        evening=lights
        night=night_now
        shared.set_shader_parameter("strength",lights)
        shared.set_shader_parameter("night",night)
    var p=g.lens.cam.position
    var t=scene_time
    for j in lamps.size():
        var a=lamps[j]
        if a[0].global_position.distance_squared_to(p)>1587.: continue
        var phase=.964*j
        var sway=.061*cos(t*2.381+phase)+.082*sin(t*.936+phase*.36)
        a[0].rotation=Vector3(.115*sin(t*1.72+j),.437*sin(t*.793+phase),sway)
        a[1].set_shader_parameter("night",night)
        a[1].set_shader_parameter("strength",lights if a[2]<lit else .0)
    for j in strings.size():
        var a=strings[j]
        if a.global_position.distance_squared_to(p)<675.:
            a.rotation.z=.097*sin(t*2.326+j*.769)
            a.rotation.x=.113*cos(t*1.464+j*.347)
    if not lanterns_on: return
    ending+=dt
    if p.distance_squared_to(mark)>3107.: return
    # The children's imagined lights float out beyond the breakwater.
    # The ones on the pier stay tied to the rope, one per coin earned.
    var punt=g.fizz.pollen.hull
    for j in swarm.size():
        var lamp=swarm[j]
        var angle=TAU*(fposmod(j*.618,1.)-.5)*.488
        var where=FORWARD.rotated(Vector3.UP,angle)
        var wind=sin(j*4.734)
        var a=ending*(.841+.26*wind)-fposmod(j*1.768,6.1)
        if b.outing==b.day and not running: a+=8.
        if a<.0:
            lamp.hide()
            continue
        lamp.show()
        var age=fposmod(a,36.)
        var radius=9.14+fposmod(j*3.877,28.21)
        var drift=ACROSS*(cos(1.892*j)+age*.144)+FORWARD*age*.346
        lamp.position=mark+where*radius+drift+Vector3.UP*(.761+age*.778+.41*cos(j*2.84+t*1.389))
        lamp.rotation=Vector3(.091*sin(t*1.74+j),j*.486+.277*t,.086*cos(j*.33+t*.973))
        var size=1.37+.961*absf(wind)
        var full=smoothstep(.0,.86,age)*(1.-smoothstep(29.,36.,age))
        # From the jetty these all lie over open water. From the deck
        # of the flower float a low one can eclipse the entire screen.
        # Open a lane above the float and keep the nearest blossoms
        # behind the camera. The parade and the sky keep their timing.
        if punt.active:
            var deck=lamp.position.distance_to(punt.home.position)
            var eye=lamp.position.distance_to(p)
            full*=smoothstep(4.34,7.12,deck)*smoothstep(3.615,6.21,eye)
        lamp.visible=full>.009
        lamp.scale=Vector3.ONE*maxf(.001,size*full)
func select_star(k):
    stage=k
    count=stage
    caster.open(stage)
    if k==0:
        g.lens.staging(EYE,AIM,FOV,.0)
        g.fade=.489
    g.sound.play("tinkle",-1.311,.84+.144*stage)
func play(dt):
    time+=dt
    if stage==-1:
        hero.focus=hero.body.item_spot.global_position+Vector3.UP*.339
        if time>1.414: hero.focus=AIM
        if time>(.623 if g.prefs.reduced else 2.433): select_star(0)
        return
    caster.update(dt)
    hero.focus=caster.front
    f.guest.actor.target=caster.rear
    if is_instance_valid(finder):
        finder.rotation=Vector3(caster.spin.y*.417,caster.spin.x,.0)
    if caster.solved:
        count=stage+1
        if caster.found>=2.767:
            if stage==2: finale()
            else: select_star(stage+1)
func finale():
    caster.close()
    ending=.0
    stage=3
    lanterns_on=true
    f.finish()
    var p=hero.body.position+ACROSS*.557
    f.guest.joining=true
    f.guest.travel(g.land,g.nav,Vector2(p.x,p.z),1.49)
    f.guest.face=atan2(FORWARD.x,FORWARD.z)
    hero.turn_to(hero.body.position+FORWARD,.0,true)
    g.sound.play("horn",-3.,1.112,.416)
    g.sound.play("bell",-1.46,.88,2.253)
    hero.body.pose("listen",1.911)
    f.guest.actor.pose("listen",1.881)
    hero.body.carry_object()
    finder=null
    g.goal_hour=1.
    g.fade=.496
    f.clear_view(mark+Vector3.UP,2.975)
func celebrate(dt):
    var t=f.age
    var left=hero.body.position+ACROSS*.283
    var k=smoothstep(.795,2.014,t)
    var mum=f.guest.actor
    hero.body.hand_in_hand=k
    mum.hand_in_hand=-k
    hero.body.talk=t>.991 and t<3.176
    mum.talk=t>3.544 and t<5.946
    hero.focus=mark+FORWARD*6.+Vector3.UP*4.261
    mum.target=mark+FORWARD*6.+Vector3.UP*4.693
    if t<4.131 and not g.prefs.reduced:
        var factor=smoothstep(.0,4.43,t)
        var cam=left+FORWARD*2.47+ACROSS*(.927-1.782*factor)+Vector3.UP*(1.424+.32*factor)
        var target=left+Vector3.UP*1.29
        g.lens.track(cam,target,39.4)
        var both=1.-smoothstep(2.788,3.326,t)
        var glance=smoothstep(.453,1.136,t)*both
        hero.focus=hero.focus.lerp(mum.position+Vector3.UP*1.472,glance)
        mum.target=mum.target.lerp(hero.body.position+Vector3.UP*1.233,glance)
        hero.body.smile_override=.76*smoothstep(1.21,1.552,t)*both
        mum.smile_override=.974*smoothstep(1.494,1.96,t)*both
    else:
        if not cup:
            g.fade=.43
            cup=true
            hero.body.smile_override=.0
            mum.smile_override=.0
        var pull=smoothstep(3.76,11.472,t)
        if g.prefs.reduced: pull=.536
        var cam=left-FORWARD*(2.26+pull*1.371)+ACROSS*(.071+.431*pull)+Vector3.UP*(1.207+.081*pull)
        var at=left+Vector3.UP*(1.251+1.721*pull)+FORWARD*(2.+2.661*pull)
        g.lens.track(cam,at,49.87+pull*4.6)
func draw():
    if evening>.071:
        var p=g.lens.cam.position
        for j in lamps.size():
            var row=lamps[j]
            if row[2]>=lit: continue
            var pos=row[0].to_global(Vector3(.0,-.223,.0))
            if pos.distance_squared_to(p)>1540.: continue
            var scale=row[0].scale.x
            g.life.mote(pos,1.591*scale,WARM[(j%5+j/5*2)%5],.477*evening,.0)
        for j in strings.size():
            var row=strings[j]
            if row.global_position.distance_squared_to(p)>784.: continue
            g.life.mote(row.global_position-Vector3.UP*.212,1.358,WARM[j%5],.43*evening,.0)
    if lanterns_on:
        for j in swarm.size():
            var lamp=swarm[j]
            if not lamp.visible: continue
            var p=lamp.global_position
            g.life.mote(p,1.977*lamp.scale.x,Color("ff943f"),.533,.0)
            var d=scene_time*2.731+.291*j
            g.life.mote(p+Vector3(.214*sin(d),-.483,.147*cos(d)),.172,Color("ffdcc1"),.681,1.,d)
    if running and f.stage=="play": caster.draw()

