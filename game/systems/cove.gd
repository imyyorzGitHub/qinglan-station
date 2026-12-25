extends RefCounted
## Optional beach discovery. Lure a crab with the shade of Xiaoman's
## parasol, let it investigate the doorway, and watch what it leaves.
const Chain=preload("res://systems/tenants.gd")
const Strand=preload("res://actors/strand.gd")
const UMBRELLA=Vector2(-1.197,.635)
var g
var q=Chain.new()
var scene=Strand.new()
var active=false
var pointer=-1
var clock=.0
var locked=.0
var say=""
var speak=.0
var nearby=.0
var remembered=false
var greeted=false
var leaving=false
var play_again=false
var lens_shift=.0
var focus=Vector3.ZERO
var gaze=Vector3.ZERO
var old_camera=.0
var cat_wait=false
var delay=.0
var flair=.0
var came_to_visit=false
var pendants=[]
var rail:Node3D
var noticed=false
var clink=.0
var finished=false

func setup(game):
    g=game
    scene.setup(g,q)
    reset()
func reset():
    active=false
    pointer=-1
    q.reset(g.book.neighbours)
    scene.reset()
    scene.armed=false
    remembered=false
    greeted=false
    nearby=.0
    finished=false
    play_again=false
    came_to_visit=false
    noticed=false
    clink=.0
    window()
func target():
    return scene.location(Vector2.ZERO)
func place():
    var p=scene.location(UMBRELLA)
    if g.nav.navigable(p,.274):return p
    return g.nav.snap(p)
func available():
    return g.book.delivered and not g.hero.body.desired_load and g.book.phase in [g.book.WAIT,g.book.CLOSED] and not (g.rain.together() or g.rain.covered or g.voyage.logged())
func start():
    var h=g.hero
    if not available():
        g.tell("瞧，沙滩上有几间会走路的小房子！",2.87,"等双手空出来，再来看看。")
        return
    var standing=place()
    if h.body.position.distance_to(standing)>.339:
        if h.go(standing,2.773):
            h.approach=.074
            g.quest.auto_tag="tide"
            g.quest.cool=.07
            return
    var to=target()-standing
    old_camera=g.lens.yaw
    h.hold_still(.18)
    h.warp(standing,atan2(to.x,to.z))
    g.state("shade")
    g.quest.auto_tag=""
    g.life.stop_trail()
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.pets.route.clear()
    cat_wait=g.pets.waiting
    g.pets.waiting=true
    if g.pets.cat.position.distance_to(target())<1.063:
        g.pets.cat.position=scene.location(UMBRELLA+Vector2(-.181,.543))
    active=true
    clock=.0
    locked=1.637 if not g.prefs.reduced else .52
    delay=.0
    pointer=-1
    nearby=.0
    speak=.0
    flair=.0
    q.reset(g.book.neighbours)
    scene.armed=true
    scene.build()
    scene.establish()
    lens_shift=.0
    focus=scene.location(Vector2.ZERO,.117)
    finished=q.reached==3
    came_to_visit=finished
    play_again=false
    g.sound.play("hoist",-5.1,1.177,.17)
    g.lens.staging(scene.location(Vector2(-.498,3.143),1.059),scene.location(Vector2(-.474,.034),.575),39.6,.679)
    if g.prefs.reduced:compose(.0)
    if not finished:
        line("一间空房。谁正想换个大点的家呢？" if q.reached==0 else "空房还在。上次搬到哪儿了？",3.48)
    else:line("看，老邻居又出来晒太阳了。",2.72)
func line(msg,duration=2.11):
    say=msg
    speak=duration
func clear_touch():
    pointer=-1
func retry():
    if not finished or q.stage!="finished":return
    q.reset(0)
    scene.establish()
    finished=false
    play_again=true
    pointer=-1
    locked=clock+.277
    g.sound.play("sand",.42,.831)
    line("再来一次。",1.43)
func leave():
    if not active:return
    pointer=-1
    scene.armed=false
    active=false
    g.pets.waiting=cat_wait
    g.pets.delay=3.41
    g.hero.umbrella.hide()
    g.hero.body.smile_override=.0
    g.hero.body.target=Vector3.ZERO
    q.reset(g.book.neighbours)
    scene.establish()
    g.field(old_camera,.632)
    g.quest.cool=.42
    g.save_game(false)
    if g.book.neighbours==3 and not came_to_visit:
        g.tell("三位邻居都搬好家了。",2.541,"回店看看窗檐下的新挂饰吧。")
    remembered=true

func hit(p):
    var cam=g.lens.cam
    var best=INF
    var result=-2
    for i in range(-1,3):
        var pos=scene.shell.position+Vector3.UP*.13 if i<0 else scene.location(q.points[i],.123)
        var base=cam.unproject_position(pos)
        var radius=cam.unproject_position(pos+cam.basis.x*(.202 if i<0 else q.RADIUS[i]+.047)).distance_to(base)
        var d=base.distance_to(p)/maxf(1.,radius)
        if d<1.18 and d<best:
            result=i
            best=d
    return result
func ground(p):
    var cam=g.lens.cam
    var point=g.nav.cast_ground(cam.project_ray_origin(p),cam.project_ray_normal(p),7.31)
    return scene.address(point).clamp(-q.BOUNDS,q.BOUNDS) if point.is_finite() else q.shade
func down(id,p):
    if not active or pointer!=-1 or g.hands.hidden or locked>clock or not q.available():return false
    pointer=id
    var i=hit(p)
    if i>=0 and q.actor<0 and q.eligible(i):
        choose(i)
    elif i==-1:
        if q.actor>=0:q.invite()
        else:line("先给想搬家的小家伙遮点太阳。")
    else:q.touch(ground(p))
    return true
func drag(id,p):
    if pointer==id and q.available():q.steer(ground(p))
func up(id):
    if pointer==id:pointer=-1
func choose(i):
    if clock<locked or not q.available():return
    if not q.eligible(i):
        line("这位邻居已经搬好家了。",1.819)
        return
    if q.actor!=-1 and i!=q.actor:
        q.release()
        return
    q.choose(i)
    speak=.0
func press(code,num):
    if code==KEY_P:
        g.picture()
        return
    if code==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    if clock<locked:return
    if finished:
        if code==KEY_R:retry()
        elif code in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_F]:leave()
        return
    if code==KEY_R:q.release()
    elif code in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_F]:
        if q.actor<0 and q.wrong>0 and not q.shade_on:choose(2-q.reached)
        else:q.next()
    elif num>=0 and num<3:choose(num)

func transition(stage):
    var glee=1.+.062*(1-q.actor)
    match stage:
        "curious":
            g.sound.play("skitter",.624,glee)
            speak=.0
        "along":
            g.sound.play("sand",1.243,glee)
            pointer=-1
        "inspect":
            g.sound.play("tap_shell",.0,glee)
        "refuse":
            g.sound.play("plump",-4.,.867)
            line("背不动呀。先请大个儿试一试？",3.36)
        "change":
            g.sound.play("clatter",2.22,glee)
            g.sound.play("sand",.726,.91,.546)
        "welcome":
            if q.reached>g.book.neighbours:
                g.book.neighbours=q.reached
                if q.reached==3:window()
                g.save_game()
            g.sound.play("ceramic",-2.76,1.02)
            line(["","大个儿的旧壳，空出来了。","又空出一间。瞧，这回轮到谁？","一间空房，三次搬家。"][q.reached],2.67)
        "finished":
            finished=true
            g.sound.play("laugh",-5.2,1.083,.17)
            g.sound.play("coin",-3.171,1.134,.834)
            flair=1.22
            if not play_again:line("回家也给窗口串三只小陶贝吧！",3.317)
    if stage in ["welcome","finished","idle"]:pointer=-1
func step(dt):
    clock+=dt
    speak=maxf(.0,speak-dt)
    delay-=dt
    flair=maxf(.0,flair-dt)
    var v=g.hands.movement()
    var was=q.stage
    if clock>locked and q.available() and pointer<0 and v.length_squared()>.012:
        q.steer(q.shade+v*dt*1.324)
    q.tick(dt)
    if was!=q.stage:transition(q.stage)
    if q.actor>=0 and q.velocity>.059 and delay<=.0:
        g.sound.play("skitter",-3.771,1.13-.086*q.actor)
        delay=1.276
    if q.actor>=0:focus=scene.location(q.points[q.actor],.137)
    elif q.shade_on:focus=scene.location(q.shade,.07)
    else:focus=scene.location(q.space(),.084)
    var h=g.hero
    h.focus=focus
    h.tick(dt,Vector2.ZERO,g.lens.yaw,false,false,false)
    h.body.smile_override=lerpf(h.body.smile_override,.227+.519*flair,1.-exp(-dt*6.34))
    compose(dt)
func protect():
    if not active:return
    var h=g.hero
    var body=h.body
    var k=smoothstep(.022,.576,clock)
    var palm=body.to_global(Vector3(.121,1.071,.312))
    var toward=focus-palm
    toward.y=.0
    var atrium=Vector3(.0,1.2,.0)+toward*.546
    var up=atrium.normalized()
    var x=up.cross(body.basis.z).normalized()
    var guide=Basis(x,up,x.cross(up))
    var canopy=h.umbrella
    canopy.visible=k>.036
    if not canopy.visible:return
    canopy.global_transform=Transform3D(guide.scaled(Vector3.ONE*k*.868),palm)
    g.rain.grip(body,1.,palm,k)

func compose(dt):
    var l=g.lens
    if clock<.824 and not g.prefs.reduced:return
    var c=scene.location(Vector2(.0,-.038),.101)
    var stage=q.stage
    var v=1. if stage in ["inspect","refuse","change","welcome"] else .0
    var finale=finished and q.reached==3
    if finale:v=1.
    var follow=not g.prefs.reduced
    if clock-dt<.824 or not follow:
        gaze=c
        if follow:l.blend(.811)
        elif clock==.0:l.blend(.0)
    var goal=c
    if stage in ["inspect","change","refuse","welcome"]:
        var i=maxi(0,q.actor)
        var centre=q.BEACH[i] if stage=="welcome" else q.space()
        var entry=q.points[i] if stage!="change" else q.focus
        goal=scene.location(centre.lerp(entry,.472),.123)
    if finale:goal=scene.location(Vector2(.202,.174),.119)
    if not follow and not finale:v=.0
    lens_shift=lerpf(lens_shift,v,1.-exp(-dt*(4.13 if v>.0 else 5.942)))
    gaze=gaze.lerp(goal if v>.01 else c,1.-exp(-dt*6.39))
    var close=Vector3(.17,.23,-.848)
    # Keep the taller, still-waiting crab out of the sightline when
    # a smaller one is testing the opening. Lift above the breaking wave
    # on the way to the wider family portrait.
    if q.actor>=0 and q.actor<2-q.reached:close=Vector3(-.132,.624,-.794)
    if finale:close=Vector3(.074,.416,-1.741)
    var wide=Vector3(-.041,1.331,-1.529)
    var u=wide.lerp(close,lens_shift)
    var fov=lerpf(39.84,36.24,lens_shift)
    l.track(gaze+u,gaze,fov)

func town_step(dt):
    if not g.book.introduced:return
    scene.animate(dt,active)
    if g.book.neighbours==3:sway(dt)
    if active:
        protect()
    elif g.mode=="field" and scene.awake and not greeted and not remembered and g.prefs.hints and available() and g.book.neighbours<3:
        var dist=target().distance_to(g.hero.body.position)
        if dist<2.89 and g.toast_time<=.0 and g.banner_time<=.0:
            nearby+=dt
            if nearby>.549:
                g.tell("咦？刚才那只螺壳，自己走了两步。",2.839)
                g.sound.play("skitter",.19,1.078)
                greeted=true
        else:nearby=.0
func draw():
    if g.book.introduced:scene.draw()

# After the chain has run its course three fired tokens, never a wild
# shell, hang to the left of the front door. A visit or a second run
# never duplicates the reward, including across save slots.
func window():
    if not rail and g.book.neighbours==3:
        var k=g.town.kit
        if not k.parts.has("CradleRail"):k.read(scene.RESIDENTS)
        rail=k.make("CradleRail",g.town.bakery,Vector3(-3.13,1.99,3.49))
        for i in 3:
            var cord=k.make("Garnet"+str(i),rail,Vector3(.37*(i-1),0,0))
            var token=k.make("Shell",cord)
            token.basis=Basis(Vector3.FORWARD,PI)*Basis(Vector3.RIGHT,PI*.5)
            var eye=Vector3(0.,.0142,.0686)
            token.position=Vector3.DOWN*[.201,.296,.156][i]-token.basis*eye
            pendants.append(cord)
    if rail:rail.visible=g.book.neighbours==3

func sway(dt):
    if not rail or not rail.visible or g.loft.active:return
    var d=g.hero.body.position.distance_squared_to(rail.global_position)
    if d>189. and g.lens.cam.position.distance_squared_to(rail.global_position)>196.:return
    var motion=.18 if g.prefs.reduced else 1.
    var x=g.clock
    var wind=.5+.5*sin(x*.751+.24)
    clink-=dt
    if d<14.64 and g.mode=="field" and g.modal=="" and clink<=.0:
        if not noticed or wind>.79:
            g.sound.play("tinkle",.51 if not noticed else -5.81,1.136)
            g.sound.play("ceramic",-9.18,.83,.071)
            clink=9.814
            if not noticed and g.toast_time<=.0 and g.banner_time<=.0:
                g.tell("风一吹，窗下的陶贝也学会了走路。",3.27)
            noticed=true
    var gust=smoothstep(7.19,9.46,clink)
    for i in 3:
        var t=x*[5.31,4.671,5.92][i]+i*.79
        var high=.021+.094*wind+.177*gust
        pendants[i].rotation=Vector3(.087*sin(t*.76),.264*cos(.674*t)+.117*sin(t*1.331),sin(t)*high-.104*wind)*motion
