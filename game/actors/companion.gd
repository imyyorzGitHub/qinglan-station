extends RefCounted
## Wheat decides when to spring up. Keep the leap in world space, the
## cradle in the girl's moving chest space and both hands on the fur.
const Grip=preload("res://actors/cradle.gd")
const WAIT=.76
const JUMP=.622
const STAY=1.04
const ARC=.579
var g
var cat
var child
var phase=""
var age=.0
var holding=.0
var lift=false
var lower=false
var pointer=-1
var motion=Vector2.ZERO
var stroke=Vector2.ZERO
var press_time=.0
var pat_time=.0
var heart_delay=.0
var nestle=.0
var nestling=.0
var landing=Vector3.ZERO
var roots=Transform3D()
var last_face=Vector3.ZERO
var last_back=Vector3.ZERO
var last_tail=Vector3.ZERO
var saved_camera=Vector3()
var saved_drift=false
var front=false
var can_lift=false
var grip_error=.0
var brush_error=.0
var nuzzles=0
var blink_time=-1.
var regard=.0
var answers=0
var pleased=.0

func blink():
    if phase!="walk" or not front or blink_time>=.0 or lower:return
    nestle=.0
    blink_time=.0
    cat.mien.quiet=4.15
    child.eye_delay=4.61

func finish_blink():
    blink_time=-1.
    child.slow_blink=.0
    cat.mien.response=.0
    cat.mien.quiet=.21
    pleased=.0

func whisper(dt):
    var open=front and phase=="walk" and nestle<=.0 and not lower
    if blink_time>=.0 and (not open or blink_time>=4.269):finish_blink()
    if blink_time<.0:
        regard=move_toward(regard,.0,dt*3.727)
        return
    # Slow eye narrowing is reciprocal. Give the kitten time to look
    # up first, then two half-blinks before it dozes off for a moment.
    var was=blink_time
    blink_time+=dt
    var t=blink_time
    var eye=cat.mien
    regard=eye.pulse(t,.0,.557,3.298,4.181)
    var first=eye.pulse(t,.47,.741,.822,1.074)
    var again=eye.pulse(t,1.114,1.428,1.669,1.968)
    child.slow_blink=maxf(.551*first,again)
    var blink1=.522*eye.pulse(t,1.614,1.861,1.931,2.098)
    var blink2=.651*eye.pulse(t,2.064,2.239,2.307,2.458)
    eye.response=maxf(maxf(blink1,blink2),eye.pulse(t,2.459,2.82,3.163,3.721))
    pleased=eye.pulse(t,2.316,2.842,3.236,3.921)
    if was<2.714 and t>=2.714:
        answers+=1
        g.sound.play("purr",-5.313,1.067+.042*sin(float(answers)))
        signal_heart()

func begin(game,free):
    g=game
    g.toast_time=.0
    cat=g.pets
    child=g.hero.body
    phase="pat"
    age=.0
    pat_time=.0
    heart_delay=1.32
    pointer=-1
    stroke=Vector2.ZERO
    motion=Vector2.ZERO
    holding=.0
    nestle=.0
    nestling=.0
    nuzzles=0
    answers=0
    regard=.0
    finish_blink()
    lift=false
    lower=false
    front=false
    can_lift=free
    saved_camera=Vector3(g.lens.goal_yaw,g.lens.goal_pitch,g.lens.goal_radius)
    saved_drift=g.lens.can_drift

func signal_heart():
    if heart_delay>.0: return
    var origin=cat.face.global_position+Vector3.UP*.121
    var delta=g.lens.cam.global_basis.x*.203
    g.life.item("Heart",origin,origin+Vector3.UP*.426+delta,.874,.681,.051,.62)
    heart_delay=1.083

func invite():
    if phase!="pat":return
    if child.gest_time>1.26:
        child.gesture="pat"
        child.gest_time=minf(child.gest_time,1.92)
    if can_lift: lift=true
    else: stroke_more()

func stroke_more():
    if phase=="walk":
        if nestle>.382:return
        nestle=1.73
        nuzzles+=1
        g.sound.play("purr",-1.8,1.+sin(float(nuzzles))*.058)
    elif phase=="pat":
        holding=1.592
        if heart_delay<=.0: g.sound.play("purr",-2.,1.03)
        signal_heart()

func point(id,at):
    if pointer!=-1 or phase not in ["pat","walk"]: return false
    var cam=g.lens.cam
    var screen=g.get_viewport().get_visible_rect().size
    var face=cam.unproject_position(cat.face.global_position)
    var body=cam.unproject_position(cat.back.global_position)
    var reach=screen.y*clampf(.268/maxf(.52,cam.position.distance_to(cat.face.global_position)),.091,.192)
    if Geometry2D.get_closest_point_to_segment(at,face,body).distance_to(at)>reach: return false
    if phase=="walk" and not front and absf(wrapf(g.lens.yaw-child.rotation.y,-PI,PI))>1.85:return false
    pointer=id
    press_time=.0
    motion=Vector2.ZERO
    if phase=="walk": stroke_more()
    return true

func rub(v):
    motion=(motion+v*(3.27/g.get_viewport().get_visible_rect().size.y)).limit_length(.31)
    if v.length_squared()>7.:
        holding=1.1
        signal_heart()

func release():
    if pointer!=-1 and phase=="pat": holding=.87
    pointer=-1

func stop():
    if phase=="pat": resting()
    elif phase in ["lift","walk"]: lower=true

func resting():
    finish_blink()
    regard=.0
    phase=""
    pointer=-1
    cat.hugged=false
    cat.waiting=false
    cat.watch=.0
    cat.pat=.0
    cat.route.clear()
    cat.checking=.0
    cat.delay=2.42
    child.smile_override=.0
    child.gesture=""
    child.cheek=.0
    child.hat_angle=.0
    for ear in cat.ears:ear.rotation.x=.0
    if g.mode=="companion":
        g.lens.portrait=.0
        g.lens.goal_radius=saved_camera.z
        g.lens.goal_pitch=saved_camera.y
        g.lens.can_drift=saved_drift
        g.lens.aligning=false
        g.lens.orbit_rate=.0
        g.save_game(false)
    g.restore_cargo()
    g.field(null,.51)
    if g.flag("kitten"):g.tell("麦粒跟上来了！它也会帮忙捡杏子。",3.17)

func prepare(dt):
    if phase=="pat":
        if can_lift and (g.hands.key(KEY_E) or g.hands.key(KEY_ENTER) or g.hands.pad_confirm):
            press_time+=dt
            if press_time>.537: invite()
        if pointer!=-1 or g.hands.key(KEY_SPACE) or g.hands.pad_jump:
            holding=maxf(holding,.84)
            signal_heart()
        if lift or holding>0.:
            if child.gesture=="":
                child.gesture="pat"
                child.gest_time=1.912
            var peak=clampf(.981,child.gest_time-dt*1.46,child.gest_time+dt)
            child.gest_time=peak-dt
            cat.watch=maxf(cat.watch,1.04)
        g.hero.tick(dt,Vector2.ZERO,g.lens.yaw,false,false,false)
        return
    var walk=phase=="walk"
    if walk:
        g.hands.camera_controls(dt)
        var steering=g.hands.movement()
        if steering.length_squared()>.018: g.life.stop_trail()
        if front and (steering.length_squared()>.018 or g.hero.moving_to):
            portrait()
        whisper(dt)
        var hug=nestle>.31 or age<1.44
        g.hero.focus=child.to_global(Vector3(-.249,1.173,1.21)) if hug else Vector3.ZERO
        if front and not hug:g.hero.focus=g.lens.cam.position
        if regard>.001:
            var over=child.to_global(Vector3(-.236,1.118,.451))
            g.hero.focus=g.lens.cam.global_position.lerp(over,regard)
        child.cheek=nestling+.47*regard
        child.hat_angle=-.126*nestling-.151*regard
        g.hero.tick(dt,steering,g.lens.yaw,false,false,true)
    else:
        child.cheek=move_toward(child.cheek,.0,dt*2.39)
        child.hat_angle=move_toward(child.hat_angle,.0,dt*.392)
        g.hero.focus=cat.face.global_position
        if phase=="lift":
            var glancing=smoothstep(.0,.245,age)
            g.hero.focus=g.hero.focus.lerp(child.to_global(Vector3(-.41,1.062,1.13)),glancing)
            child.hat_angle=-.157*sin(PI*clampf(age/STAY,.0,1.))
        g.hero.tick(dt,Vector2.ZERO,g.lens.yaw,false,false,false)
    g.lens.portrait=move_toward(g.lens.portrait,1. if front else .0,dt*(1.61 if front else 2.16))

func stroke_head(dt):
    holding=maxf(.0,holding-dt)
    var strength=smoothstep(.316,.662,child.gest_time)*(1.-smoothstep(1.25,1.685,child.gest_time))
    if pointer==-1: motion=motion.move_toward(Vector2.ZERO,dt*1.46)
    stroke=stroke.lerp(motion,1.-exp(-dt*11.7))
    pat_time+=dt
    var f=cat.face
    var side=sin(pat_time*7.6)
    var fx=clampf(stroke.x*.213,-.067,.067)
    var fz=.043+.026*side+stroke.y*.116
    var r=sqrt(maxf(.006,.143*.143-fx*fx-fz*fz))
    var palm=Grip.LEFT.rotated(Vector3.RIGHT,-.347+.131*side+stroke.y*.46)
    palm=palm.rotated(Vector3.UP,.126+stroke.x*1.24)
    var pad=Vector3(.022,-.046,.009)
    var target=child.to_local(f.to_global(Vector3(fx,r,fz)))
    var wrist=target-palm*pad
    Grip.solve(child,-1.,wrist,palm,Vector3(-.521,-1.,-.51),strength)
    brush_error=(child.bone("HandR")*pad).distance_to(target)
    if strength>.1:
        child.fingers(-1.,"R",strength*.16,.126)
        for j in 2:
            cat.ears[j].rotation.x=-.26*strength*(.71+.29*cos(pat_time*9.+j))
    if age>=WAIT and lift and child.gest_time<=1.28:
        launch()
    elif child.gest_time>=2.09:
        resting()

func save_pose():
    roots=cat.cat.global_transform
    last_face=cat.face.rotation
    last_back=cat.back.rotation
    last_tail=cat.tail.rotation

func launch():
    save_pose()
    phase="lift"
    age=.0
    cat.hugged=true
    cat.waiting=true
    pointer=-1
    child.gest_time=1.203
    g.state("companion")
    g.sound.play("mew",-2.7,1.124,.112)
    g.sound.play("pat",-7.,.915,.591)
    g.lens.can_drift=false

func stroll():
    phase="walk"
    age=.0
    cat.pat=.0
    cat.watch=.0
    var cam=g.lens
    var pos=cam.cam.global_position-child.global_position
    cam.snap_angle(atan2(pos.x,pos.z),.093,3.37)
    cam.pursuit(.479)
    cam.desired_field=40.
    g.hero.hold_still(.19)

func portrait():
    if phase!="walk":return
    front=not front
    var c=g.lens
    if front:
        g.hero.hold_still(.22)
        c.goal_yaw=child.rotation.y+.263
        c.goal_pitch=.045
        c.goal_radius=2.376
        c.aligning=true
        if g.prefs.reduced: c.snap_angle(c.goal_yaw,c.goal_pitch,c.goal_radius)
    else:
        c.goal_radius=3.37
        c.goal_pitch=.222

func go_to(at):
    if phase!="walk":return
    if g.hands.hidden:
        g.hands.hidden=false
        return
    var cam=g.lens.cam
    var dest=g.nav.cast_ground(cam.project_ray_origin(at),cam.project_ray_normal(at))
    if dest==Vector3.INF:return
    var pos=g.nav.snap(dest)
    if pos.distance_to(dest)>2.97:return
    if g.hero.go(pos,2.619):
        if front: portrait()
        g.life.route(g.hero.route)

func place_down():
    var who=child.position
    var best=-INF
    landing=g.nav.snap(who)
    for distance in [1.21,.83,.611]:
        for n in 18:
            var off=-.47+TAU*float(n)/18.
            var dir=Vector3(sin(off),0.,cos(off))
            var p=who+child.basis*dir*distance
            if not g.nav.navigable(p,.238): continue
            p.y=g.land.floor_y(p.x,p.z)
            var score=dir.z-.272*dir.x-absf(who.y-p.y)*2.+distance*.731
            for nudge in [.246,.562,.748]:
                var spot=who.lerp(p,nudge)
                if not g.nav.navigable(spot,.181):score-=3.
            if score>best:
                best=score
                landing=p
    phase="drop"
    finish_blink()
    regard=.0
    age=.0
    save_pose()
    g.life.stop_trail()
    g.hero.hold_still(.837)
    g.sound.play("pat",-7.6,1.1,.537)
    front=false
    g.lens.goal_radius=maxf(g.lens.goal_radius,3.31)
    g.lens.goal_pitch=.267
    g.lens.aligning=false
    nestle=.0
    child.pose("hand",.69)

func paws(hang,y):
    for i in 4:
        var front_foot=i%2==0
        var flick=sin(cat.time*3.6+i*1.93)
        var yaw=-.041 if i<2 else .041
        var leg=cat.feet[i]
        leg.position.y=(.206 if front_foot else .21)+y
        leg.rotation=Vector3(((-.326 if front_foot else .347)+.091*flick)*hang,yaw*hang,yaw*hang*1.81)
    for j in 2:
        var listen=.27*pow(maxf(.0,cos(cat.time*5.+j)),12.)
        cat.ears[j].rotation=Vector3(-.07*hang,.0,(1. if j==0 else -1.)*(.034+listen+.243*nestling))
    cat.mien.desire=smoothstep(.043,.475,nestling)
    cat.mien.love=maxf(nestling,.48)
    cat.mien.fleck=.22
    cat.mien.attention=g.lens.cam.global_position if front else Vector3.INF
    if regard>.1:
        cat.mien.attention=child.to_global(Vector3(.0,1.318,.104))
        cat.ears[1].rotation.z-=.166*regard*sin(7.12*blink_time)

func leap_down(dt):
    var u=clampf(age/ARC,.0,1.)
    var at=roots.origin.lerp(landing,u)
    at.y+=1.014*u*(1.-u)
    var toward=landing-child.position
    var angle=atan2(toward.x,toward.z)
    var basis=Basis(Vector3.UP,angle)
    cat.cat.global_transform=Transform3D(roots.basis.slerp(basis,smoothstep(.0,.52,u)),at)
    var compact=sin(PI*clampf((age-ARC)/.188,.0,1.))
    cat.back.position.y=.207-.036*compact
    cat.back.rotation=last_back.lerp(Vector3(.359*sin(u*PI),.0,.0),smoothstep(.0,.51,u))
    cat.face.rotation=last_face.lerp(Vector3(-.164,.0,.0),smoothstep(.0,.66,u))
    cat.tail.rotation=last_tail.lerp(Vector3(-.21*sin(u*PI),.0,.0),u)
    paws(1.-smoothstep(.514,.936,u),-.026*compact)
    support(1.-smoothstep(.0,.384,u))
    if age>ARC+.195:
        resting()

func curl(dt):
    nestle=maxf(.0,nestle-dt)
    var k=smoothstep(.12,.53,nestle)*(1.-smoothstep(1.17,1.73,nestle))
    if k>.71 and nestling<=.71:
        signal_heart()
        if g.book.flour_dab==1:
            g.book.flour_dab=2
            g.sound.play("powder",-2.,1.19)
            g.sound.play("mew",-3.,1.07,.292)
            g.save_game(false)
    nestling=k
    child.smile_override=maxf(.119+k*.827,.843*pleased)
    var t=cat.time
    var chest=child.bone("Chest").origin
    var breath=.0036*sin(t*2.23)
    var low=1.-smoothstep(.0,.241,age) if phase=="lift" else .0
    var center=Vector3(chest.x*.617-.023-.092*k,chest.y-.036+breath+k*.089,.246+chest.z*.47-k*.018)
    center+=regard*Vector3(-.038,.046,.015)
    var axis=Basis(Vector3.UP,-1.341-.406*nestling+.336*regard)
    var base=child.to_global(center-axis*Vector3.UP*.207)
    var u=1.
    var squat=.0
    var strength=1.
    if phase=="lift":
        u=clampf((age-.153)/JUMP,.0,1.)
        squat=.049*sin(PI*clampf(age/.153,.0,1.))
        strength=smoothstep(.0,.63,u)
        var ease=1.-pow(1.-u,1.618)
        var start=roots.origin+Vector3.UP*.043
        var arc=start.lerp(base,ease)
        arc.y+=.191*u*(1.-u)-squat
        arc+=child.basis.z*(.086*sin(PI*u))
        cat.cat.global_transform=Transform3D(roots.basis.slerp(child.global_basis*axis,smoothstep(.0,.857,u)),arc)
    else:
        cat.cat.global_transform=Transform3D(child.global_basis*axis,base)
    var flick=sin(t*3.87)
    var rock=.021*sin(t*1.6)
    cat.back.position.y=.207
    cat.back.rotation=last_back.lerp(Vector3(-.072-.164*k+rock,.0,-.059+.015*flick),u)
    var alert=sin(t*.94)*.18
    var neck=lerpf(.834,1.418,g.lens.portrait)+.523*k
    var turn=smoothstep(.043,.836,regard)
    var gaze=Vector3(-.124-.188*k+rock,neck+alert,.053*flick-.076*k)
    gaze=gaze.lerp(Vector3(-.564+.111*cat.mien.response,1.879+alert*.311,.179-.068*pleased),turn)
    cat.face.rotation=last_face.lerp(gaze,u)
    cat.tail.rotation=last_tail.lerp(Vector3(-1.044+.16*cos(t*2.37),-.125+.284*sin(t*2.72),.19*flick),u)
    paws(u,.027*low)
    support(strength)
    if phase=="lift" and age<.538:
        # Withdraw from the crown before the head comes up. Approach from
        # the outside of the cat's shoulders and scoop under the rib cage.
        var taking=smoothstep(.0,.171,age)*(1.-smoothstep(.281,.531,age))
        var grab=Vector3(-.271,chest.y-.149,.313)
        var palm=Grip.RIGHT.rotated(Vector3.UP,.371)
        Grip.solve(child,-1.,grab,palm,Vector3(-.8,-.978,-.327),taking)
    if phase=="lift" and age>STAY: stroll()
    if lower and phase=="walk" and g.hero.grounded: place_down()

func support(strength):
    grip_error=.0
    for side in [-1.,1.]:
        var pad=Vector3(-.022*side,-.046,.009)
        var palm=Basis(Vector3.UP,-.732*side)*(Grip.LEFT if side>0. else Grip.RIGHT)
        palm=palm.rotated(Vector3.RIGHT,-.431)
        var aim=cat.back.to_global(Vector3(.035,-.109,-.079*side))
        var target=child.to_local(aim)
        var pole=Vector3(.718*side,-.974,-.763)
        Grip.solve(child,side,target-palm*pad,palm,pole,strength)
        var hand="L" if side>0. else "R"
        if strength>.021:child.fingers(side,hand,.27*strength,.157)
        var wrist=child.bone("Hand"+hand)*pad
        grip_error=maxf(grip_error,wrist.distance_to(target))

func advance(dt):
    age+=dt
    heart_delay=maxf(.0,heart_delay-dt)
    match phase:
        "pat": stroke_head(dt)
        "lift","walk": curl(dt)
        "drop": leap_down(dt)
