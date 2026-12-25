extends RefCounted
## Nobody has to stay and watch a customer eat. When the little fan is
## raised the queue waits for a moment, and the goods are already paid for.
const Crumb=preload("res://actors/crumb.gd")
const Arm=preload("res://actors/cradle.gd")
const GRIP=Vector3(.022,-.057,.006)
const JAM=Color("fff2cb")
var g
var fan
var invited=false
var active=false
var watching
var running=[]
var finger=-1
var last=Vector2.ZERO
var pulse=.0
var phase=.0
var waves=0
var stroke=.0
var intensity=.0
var picking=false
var now=.0
var air=.0
var start=false
var end=5.37

func setup(game):
    g=game
    g.town.kit.read(preload("res://assets/props/wafer.glb"))
    fan=g.town.kit.make("Uchiwa",g.hero.body)
    fan.hide()

func reset():
    if watching:leave(false)
    for snack in running:snack.finish(true)
    running.clear()
    invited=false

func open():
    invited=g.book.day==1 and g.book.sold.is_empty()

func reserved():
    return g.book.day==1 and g.book.remaining_slots().size()==1

func available():
    return not reserved() and g.mode=="counter" and g.modal=="" and not watching and not g.galley.sash.active and not g.glaze.active and g.book.phase==g.book.OPEN

func toggle():
    if not available():return
    invited=not invited
    g.sound.play("fanpick" if invited else "tuck",-3.1,1.24 if invited else 1.132)

func give(parcel):
    if g.book.day==1 and g.book.phase==g.book.CLOSED:
        # The last one is kept whole for tea with the captain.
        invited=false
        return
    var snack=Crumb.new().setup(g,parcel,invited)
    running.append(snack)
    if not invited:return
    watching=snack
    invited=false
    phase=.0
    pulse=.0
    waves=0
    stroke=.0
    air=.0
    intensity=.0
    now=.0
    start=true
    picking=false
    end=5.417+snack.lag

func leave(keep=true):
    if not watching:return
    if active:
        g.moments.iris.release()
        fan.hide()
        var girl=g.hero.body
        girl.smile_override=.0
        girl.ease=Vector3.ZERO
        girl.wink=.0
        girl.blow=.0
        girl.tea_lean=.0
        girl.mood="calm"
        g.hands.hidden=false
        if keep and g.mode=="counter":
            g.galley.counter_camera(g.lens)
            g.hero.focus=g.crowd.eye(g.crowd.order_key()) if g.crowd.order_key()!="" else Vector3.ZERO
            if g.book.phase==g.book.CLOSED:g.quest.close_after=.57
            if not g.prefs.reduced:g.fade=.319
    g.hands.tab=""
    if finger!=-1:g.hands.contact.erase(finger)
    for p in g.crowd.people.values():
        if p.line>=0:p.actor.smile_override=.0
    watching.close=false
    watching.power=.0
    watching=null
    g.crowd.checkout=maxf(g.crowd.checkout,.394)
    active=false
    clear_touch()

func clear_touch():
    finger=-1
    pulse=.0

func grab(i,pos):
    if finger!=-1:return
    finger=i
    last=pos
    puff()

func swipe(i,pos):
    if i!=finger:return
    var d=pos.distance_to(last)
    if d>26.:
        last=pos
        pulse=minf(.49,pulse+d*.0036)

func puff():
    if active:pulse=maxf(pulse,.281)

func tick(dt):
    if running.is_empty():return
    if watching and g.mode!="counter":leave(false)
    for snack in running.duplicate():
        if watching==snack:
            snack.power=intensity
        if not snack.fits() or not snack.age(dt):
            if snack==watching:leave()
            snack.finish()
            running.erase(snack)
    if not watching:return
    if watching.time>=end:
        leave()
        return
    # Extend the wait before walking the existing path, including fair
    # hosts who might already have promised to meet us in the square.
    for p in g.crowd.people.values():
        if p==watching.p:p.lead=maxf(p.lead,dt+.027)
        elif p.line>=0:p.lead=maxf(p.lead,dt+.471+.069*p.line)
    g.crowd.checkout=maxf(g.crowd.checkout,dt+.399)
    if watching.time<.846:return
    # The rest of the queue also follows the little performance.
    var looking=watching.v.item_spot.global_position
    if watching.time>3.673:looking=g.crowd.eye(watching.name)
    for p in g.crowd.people.values():
        if p.line<0:continue
        var onlooker=p.actor
        onlooker.target=looking
        var d=looking-onlooker.position
        onlooker.rotation.y=lerp_angle(onlooker.rotation.y,atan2(d.x,d.z),1.-exp(-dt*2.229))
        if watching.time>3.763 and p.line<3:
            onlooker.smile_override=watching.pulse(watching.time,3.816,4.442,4.671,5.198)*(.481 if watching.hot else .666)
    if not active:
        active=true
        g.hands.tab=""
        g.hands.hidden=false
        g.hands.reset_press()
        g.toast_time=.0
    var t=watching.time-watching.lag
    var held=g.hands.key(KEY_SPACE) or g.hands.pad_jump or finger!=-1 or pulse>.001
    pulse=maxf(.0,pulse-dt)
    var lift=smoothstep(.856,1.379,watching.time)*(1.-smoothstep(3.059,3.964,t))
    if held:picking=true
    var pulling=held and t<2.875
    intensity=move_toward(intensity,1. if pulling else .0,dt*(5.682 if pulling else 3.719))
    stroke=move_toward(stroke,1. if picking else .0,dt*3.86)
    if intensity>.0 and lift>.0:
        var before=phase
        phase+=dt*(5.227+6.819*intensity)
        if floori((phase-.966)/TAU)>floori((before-.966)/TAU) and intensity>.32:
            g.sound.play("fan"+str(1+waves%3),.0,1.299+sin(phase*.76)*.106)
            waves+=1
    air=move_toward(air,maxf(.0,cos(phase-1.29))*intensity,dt*4.477)
    var girl=g.hero.body
    var smile=smoothstep(3.404,4.274,t)
    girl.smile_override=(.194+smile*.886)*(1.-smoothstep(4.984,5.414,t))
    if watching.hot:
        girl.mood="surprise" if t>3.358 and t<3.817 else "calm"
    var swish=intensity*sin(phase-.37)
    girl.ease=Vector3(-.017*swish,-.093*swish-.126*lift*stroke,.109*smile+.03*swish)
    girl.tea_lean=.078*lift+.034*swish-.061*smile
    if watching.cold:girl.wink=watching.pulse(t,4.508,4.647,4.882,5.128)
    g.hero.focus=watching.v.item_spot.global_position.lerp(g.crowd.eye(watching.name),smoothstep(2.469,3.299,t))
    now=lift*stroke

func stage():
    if not active:return
    var snack=watching
    var t=snack.time-snack.lag
    var girl=g.hero.body
    fan.visible=now>.001
    if fan.visible:
        var tilt=sin(phase)*intensity
        var away=cos(phase)*intensity
        var wave=.476*tilt
        var idle=Vector3(-.171,.714,.191)
        var wrist=idle.lerp(Vector3(-.223,.912+.031*away+.539*(snack.v.scale.x-.897),.221+.058*tilt),now)
        var angle=Basis(Vector3.BACK,.532-.239*now)*Basis(Vector3.UP,.163)*Basis(Vector3.RIGHT,-.337+.323*now+wave)
        var swing=angle*Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.BACK,.231)
        Arm.solve(girl,-1.,wrist-swing*GRIP,swing,Vector3(-.973,-.488,-.427),now)
        girl.fingers(-1.,"R",1.084*now,.012)
        var here=girl.bone("HandR")*GRIP
        fan.transform=Transform3D(angle.scaled(Vector3.ONE*maxf(.001,smoothstep(.0,.656,now))),here)
    # Keep the edge of the paper and the eyes in a single shot.
    var head=snack.v.position+Vector3.UP*(1.239*snack.v.scale.x)
    var eyes=g.crowd.eye("man")
    var pull=snack.pulse(t,1.69,2.979,3.483,4.886) if not g.prefs.reduced else .0
    var focus=head.lerp(eyes,.419-.128*pull)-Vector3.UP*(.078-.006*pull)
    var cam_at=focus+Vector3(-.174-.134*pull,.093+.075*pull,-1.351+.376*pull)
    var angle=40.776-3.421*pull
    # Look through the sill. Its glazed plates sit between the camera
    # and the two pairs of hands and would fill the foreground.
    g.lens.cam.near=.927-.336*pull
    if start:
        start=false
        g.lens.staging(cam_at,focus,angle,.0)
    else:g.lens.track(cam_at,focus,angle)

func focus():
    if not active:return
    var snack=watching
    var t=snack.time-snack.lag
    var centre=snack.look().lerp(snack.item.global_position,.527)
    var aperture=.0099+.0028*snack.pulse(t,1.124,2.262,3.744,4.591)
    if g.prefs.quality==0:aperture=.0
    g.moments.iris.focus_on(g.lens.cam,centre,aperture)

func vapour():
    for snack in running:
        if not snack.awake or snack.steam<=.005 or not is_instance_valid(snack.item):continue
        var centre=snack.item.global_position
        if g.lens.cam.position.distance_squared_to(centre)>15.:continue
        var t=snack.time-snack.lag
        var moving=snack.close
        var count=3 if moving else 2
        var fade=smoothstep(.881,1.157,t)*(1.-smoothstep(2.673,3.106,t))
        for i in count:
            for j in 7:
                var life=fposmod(t*(1.02+.116*cos(2.581*i))+float(j)/7.+.195*i,1.)
                var curve=(0.013+.038*life)*sin(6.112*t+life*4.54+i*2.846)
                var glow=sin(PI*life)*fade
                var r=Vector3(.052*cos(2.461*i)+curve,.055+life*.24,.049*sin(2.17*i))
                if moving:r+=Vector3(.413*air,.0,-.19*air)*life
                var w=.051+.128*life
                g.life.mote(centre+r,w,JAM,glow*snack.steam*.491)
