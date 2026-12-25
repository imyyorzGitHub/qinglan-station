extends RefCounted
## A reversible, open observation car. Tractive effort and braking follow
## distance along the centreline, with a bogie under each cab. The moving
## passenger stays in world space to preserve her hat, hair and hand props.
const MODEL=preload("res://assets/town/kite.glb")
const RADIUS=.23
const WHEELBASE=2.93
const BOARD=2.783
const EXIT=2.281
const SPEED=6.27
const RAMP=1.88
var g
var b
var h
var kit
var line
var car
var axles=[]
var rotor
var chair
var bell
var seat_yaw=PI
var distance=.0
var begin_at=.0
var end_at=.0
var signum=1.
var duration=1.
var speed=.0
var max_rate=SPEED
var ramp=RAMP
var time=.0
var wheel_turn=.0
var here=1
var dest=2
var stage="still"
var age=.0
var position_before=Vector3.ZERO
var direction_before=.0
var cat_on=false
var cat_pose=Transform3D.IDENTITY
var orbit=.0
var tilt=.0
var range_cam=5.3
var pov=false
var turn=.0
var browse=.0
var zoom=.0
var bell_delay=.0
var assisted=.0
var lift=.0
var from=Vector3.ZERO
var safe=Vector3.ZERO
var sparkle=false
var stamp=[]
var open_time=.0
var rotor_flight=Vector3.ZERO
func setup(game):
    g=game
    b=g.book
    h=g.hero.body
    kit=g.town.kit
    line=g.town.line
    kit.read(MODEL)
    car=kit.make("Kite",g.town)
    chair=kit.make("Kitechair",car,Vector3(.0,.0,.046))
    chair.scale.x=.85
    face_out(false)
    bell=kit.make("Coachbell",car,Vector3(-1.637,3.116,.0))
    for a in [-1.,1.]:
        var bogie=kit.make("Bogie",g.town)
        var wheels=[]
        for q in [-1.,1.]:
            var wheel=kit.make("Mailwheel",bogie,Vector3(.0,.0,.56*q))
            wheels.append(wheel)
        axles.append([bogie,wheels,a])
        g.town.sign_text(car,"纸鸢号",Vector3(2.451*a,2.417,.0),.183,PI*.5*a)
    kit.miniature("SmallTram",car,15.986,.0,null,[axles[0][0],axles[1][0]])
    rotor=kit.make("Windshaft",g.town)
    reset()
func face_out(sea=true):
    swivel(.0 if sea else PI)
func swivel(angle):
    seat_yaw=angle
    chair.rotation.y=angle
func chair_heading():
    return car.rotation.y+seat_yaw+PI
func clear_stamp():
    if not stamp.is_empty(): g.nav.release(stamp)
    stamp=[]
func reserve():
    clear_stamp()
    stamp=g.nav.reserve(car.position,Vector2(2.49,.92),car.rotation.y,2.65)
func reset():
    if cat_on: release_cat(here)
    stage="still"
    h.seated=false
    assisted=.0
    h.terrain=g.nav
    face_out(false)
    here=b.terminus
    dest=2 if here==0 else 0
    speed=.0
    g.sound.rolling=.0
    distance=line.stations[here]
    rotor.visible=b.wind_car
    step(.0)
    reserve()
func step(dt):
    time+=dt
    var wheels=[]
    var spin=-distance/RADIUS
    for a in axles:
        var d=distance+a[2]*WHEELBASE*.5
        var base=line.at(d)
        var angle=line.angle(d)
        a[0].position=base+Vector3.UP*RADIUS
        a[0].rotation.y=angle
        for wheel in a[1]: wheel.rotation.z=spin
        wheels.append(base)
    var f=(wheels[1]-wheels[0]).normalized()
    var right=f.cross(Vector3.UP).normalized()
    var up=right.cross(f).normalized()
    var movement=clampf(speed/SPEED,.0,1.)
    var wave=sin(time*7.37)*movement
    var rocker=.004*wave+.0019*movement*cos(17.6*time)
    car.position=(wheels[0]+wheels[1])*.5+up*(.004+rocker)
    car.basis=Basis(f,up,right)*Basis(Vector3.RIGHT,.00666*wave)
    wheel_turn=fposmod(wheel_turn+dt*(speed*2.17+1.192+.26*sin(.883*time)),TAU)
    rotor.position=car.to_global(Vector3(1.638,3.276,.177))
    rotor.basis=car.basis*Basis(Vector3.BACK,wheel_turn)
    var closeness=1.-smoothstep(4.,16.,h.position.distance_to(car.position))
    g.sound.rolling=movement*closeness
func platform_view(secs):
    var p=line.at(line.stations[here])
    var a=line.angle(line.stations[here])
    var pos=p+Vector3(-2.43,2.719,-6.38).rotated(Vector3.UP,a)
    var to=p+Vector3(.0,1.26,.28).rotated(Vector3.UP,a)
    if not b.wind_car and here!=1:
        pos=p+Vector3(-1.17,2.427,-3.31).rotated(Vector3.UP,a)
        to=p+Vector3(1.148,1.31,1.31).rotated(Vector3.UP,a)
    g.lens.staging(pos,to,47.,secs)
func office(j):
    if g.mode!="field" or not g.hero.grounded or j not in [0,1,2]: return
    if h.desired_load:
        g.tell("手里还捧着东西。送到了再来坐车吧。")
        return
    if g.fruit.fetching>=0 or g.fruit.returning>=0:
        g.tell("等麦粒把杏子送到再出发吧。")
        return
    if b.phase not in [b.WAIT,b.CLOSED]:
        g.tell("先招呼好面包房的客人吧。")
        return
    if stage=="rolling": coast()
    here=j
    dest=0 if j==2 else 2
    g.state("depot")
    g.toast_time=.0
    g.hero.hold_still(.19)
    g.hero.focus=line.labels[j]+Vector3.UP*1.56
    safe=line.anchor[j]
    g.hero.safe=safe
    open_time=.29
    g.sound.play("stamp",-5.,.91)
    platform_view(.656)
    if b.wind_car and b.terminus!=j:
        # Skip the unobserved part of the empty car's approach. The bell
        # brings it into view for its last few metres.
        clear_stamp()
        g.fade=.93
        var delta=signf(line.stations[j]-line.stations[b.terminus])
        distance=line.stations[j]-delta*10.7
        stage="call"
        travel(line.stations[j],5.36,.64)
        g.sound.play("tinkle",.0,1.)
        step(.0)
    else: stage="choose"
    age=.0
func repair():
    if open_time>.0 or stage!="choose" or here!=1 or b.wind_car or g.mode!="depot": return
    if not b.home or b.day<2:
        g.tell("风叶还在港里。等妈妈把它带回来吧。")
        return
    if not b.restore_line():
        g.tell("风叶还差 %d 枚贝币，明天还能继续攒。"%maxi(0,b.SERVICE_COST-b.tender))
        return
    stage="fix"
    age=.0
    h.pose("cheer",2.17)
    rotor.visible=true
    rotor_flight=h.to_global(Vector3(.0,1.081,.324))
    g.sound.play("coin",.0,.96)
    sparkle=false
    g.save_game(false)
func link():
    if stage!="choose" or b.wind_car or here==1: return
    cancel()
    g.quest.cool=.0
    g.quest.seek("platform1",true)
func ring():
    if stage!="on" or bell_delay>.0: return
    bell_delay=1.37
    g.sound.play("strike",-2.,1.21)
    g.sound.play("tinkle",-2.,1.006,.31)
    g.life.fire(car.to_global(Vector3(-1.637,3.149,.0)),9,.463,Color("ffe09a"))
    if stage=="on":
        h.pose("wave",1.136)
        g.pets.chirp=.4
func choose(j):
    if j<0 or j>2 or j==here or (not b.wind_car) or stage!="choose": return
    dest=j
    g.sound.play("pat",-6.,1.06)
func book_place(j):
    choose(j)
    if dest==j: start()
func start():
    if open_time>.0 or not b.wind_car or stage!="choose" or here==dest or g.mode!="depot": return
    g.state("tram")
    g.hands.hidden=false
    g.hands.camera_id=-1
    from=h.position
    direction_before=h.rotation.y
    g.hero.focus=Vector3.ZERO
    h.target=Vector3.ZERO
    stage="step"
    position_before=car.to_global(Vector3(.0,.531,.503))
    cat_on=b.cat_friend and g.pets.together
    if cat_on:
        var pets=g.pets
        pets.route.clear()
        pets.waiting=true
        if pets.cat.position.distance_to(from)>2.11: pets.cat.position=from+car.basis*Vector3(.68,.0,.081)
        cat_pose=pets.cat.transform
        pets.cat.visible=true
        g.sound.play("mew",-2.,.891,.59)
    age=.0
    signum=signf(line.stations[dest]-line.stations[here])
    orbit=.0
    turn=.0
    tilt=.209
    browse=tilt
    range_cam=5.186
    zoom=range_cam
    pov=false
    h.terrain=null
    assisted=.0
    open_time=.0
    g.sound.play("letter",-4.,.94)
    clear_stamp()
    g.save_game(false)
func travel(target,rate,sec):
    begin_at=distance
    end_at=target
    max_rate=rate
    var total=absf(end_at-begin_at)
    signum=signf(end_at-begin_at)
    ramp=minf(sec,total/rate*.48)
    duration=total/rate+ramp
    age=.0
    speed=.0
# Integrate a half-cosine speed ramp analytically so low fps cannot
# change the arrival position or the number of wheels touching the rails.
func run():
    var s=minf(age,duration)
    var t=minf(s,duration-s)
    var total=absf(end_at-begin_at)
    if t<ramp:
        var k=t*PI/ramp
        speed=max_rate*(.5-.5*cos(k))
        var d=.5*max_rate*(t-ramp*sin(k)/PI)
        distance=begin_at+signum*(d if s<duration*.5 else total-d)
    else:
        distance=begin_at+signum*max_rate*(s-ramp*.5)
        speed=max_rate
    if age>=duration:
        distance=end_at
        speed=.0
    return age>=duration
func seat():
    return chair.to_global(Vector3(.0,.531,-.035))
func footfall(dt,p,amount=.0):
    var pace=clampf(h.position.distance_to(p)/maxf(dt,.001)+amount,.0,4.66)
    h.position=p
    h.tick(dt,pace)
    if h.step_side!=0 and pace>.91 and not h.seated:
        g.sound.play("walk"+str(1+int(time*19.2)%4),-3.,1.14)
func board(dt):
    var t=clampf(age/BOARD,.0,1.)
    # The chair waits facing the platform. Walk to the edge, turn on
    # both feet, sit, then swing around the central brass pivot together.
    var phase=smoothstep(.643,.991,t)
    swivel(PI*(1.-phase))
    var along=position_before-from
    var walk=atan2(along.x,along.z)
    var a=lerp_angle(direction_before,walk,smoothstep(.0,.13,t))
    var turn_in=smoothstep(.319,.534,t)
    var enter=from.lerp(position_before,smoothstep(.0,.45,t))
    enter=enter.lerp(seat(),smoothstep(.471,.607,t))
    h.rotation.y=lerp_angle(a,car.rotation.y,turn_in)-phase*PI
    h.seated=t>.501
    h.target=car.to_global(Vector3(.0,1.16,.53)) if t<.28 else Vector3.ZERO
    footfall(dt,enter,sin(PI*turn_in)*.76)
    if t>=1.:
        stage="on"
        travel(line.stations[dest],SPEED,RAMP)
        b.terminus=dest
        b.rides+=1
        g.save_game(false)
        g.lens.blend(1.61)
        ring()
func release_cat(j):
    if not cat_on: return
    cat_on=false
    var p=line.local(j,.896,2.61)
    g.pets.waiting=false
    g.pets.cat.position=p
    g.pets.cat.rotation.y=line.angle(line.stations[j])+.58
    g.pets.route.clear()
    g.pets.checking=.0
    g.pets.visited=Vector3.INF
func keep_cat():
    if not cat_on: return
    var board_t=smoothstep(.188,.569,age/BOARD) if stage=="step" else 1.
    var leave_t=smoothstep(.411,.917,age/EXIT) if stage=="down" else .0
    var p=chair.to_global(Vector3(-.586,.954,.026))
    var a=cat_pose.origin.lerp(p,board_t)
    if leave_t>.0: a=a.lerp(line.local(dest,.896,2.61),leave_t)
    var z=sin(PI*board_t)*.539 if stage=="step" else sin(PI*leave_t)*.638
    g.pets.cat.position=a+Vector3.UP*z
    var yaw=chair_heading()+(.19+.26*sin(time*1.77))*(1.-leave_t)
    if board_t<1.:
        var diff=p-cat_pose.origin
        yaw=lerp_angle(atan2(diff.x,diff.z),yaw,smoothstep(.64,1.,board_t))
    g.pets.cat.rotation.y=yaw
func coast():
    face_out(false)
    distance=line.stations[b.terminus]
    speed=.0
    step(.0)
    reserve()
    stage="still"
    if cat_on: release_cat(b.terminus)
func stop_by():
    stage="down"
    age=.0
    speed=.0
    h.target=Vector3.ZERO
    here=dest
    platform_view(.746)
    g.sound.play("tinkle",.0,.84)
func dismount(dt):
    var t=clampf(age/EXIT,.0,1.)
    swivel(PI*smoothstep(.02,.412,t))
    h.rotation.y=chair_heading()
    h.seated=t<.417
    var deck=car.to_global(Vector3(.0,.531,.526))
    var p=seat().lerp(deck,smoothstep(.409,.536,t))
    p=p.lerp(line.anchor[dest],smoothstep(.51,1.,t))
    footfall(dt,p)
    if t>=1.: arrive()
func arrive():
    if g.mode!="tram": return
    b.terminus=dest
    coast()
    var a=line.angle(line.stations[dest])
    h.terrain=g.nav
    g.hero.warp(line.anchor[dest],a)
    h.seated=false
    h.target=Vector3.ZERO
    g.hero.safe=h.position
    g.field(a+PI,.83)
    g.quest.cool=.536
    g.reward(line.STOPS[dest]+"   ·   到站了")
    g.save_game()
func cancel():
    if g.mode=="depot":
        if stage=="fix":
            g.life.fire(rotor.global_position,9,.53)
            restore_rotor()
        if stage=="call": b.terminus=here
        coast()
        g.field(null,.53)
        h.target=Vector3.ZERO
        g.quest.cool=.271
        g.save_game(false)
    elif g.mode=="tram" and stage!="leap":
        if stage=="step": b.rides+=1
        g.fade=.886
        arrive()
func restore_rotor():
    rotor.visible=b.wind_car
    rotor.scale=Vector3.ONE
    stage="choose"
    step(.0)
    open_time=.391
    age=.0
func adjust(v):
    if stage!="on": return
    pov=false
    turn=wrapf(turn-v.x,-PI,PI)
    browse=clampf(browse+v.y,-.197,1.264)
func enlarge(v):
    zoom=clampf(zoom+v,2.136,8.351)
func change_view():
    if stage!="on": return
    pov=not pov
    g.fade=.34
func view(dt):
    orbit=lerp_angle(orbit,turn,1.-exp(-dt*12.))
    tilt=lerpf(tilt,browse,1.-exp(-dt*12.))
    range_cam=lerpf(range_cam,zoom,1.-exp(-dt*12.))
    var dist=range_cam
    var k=distance
    var rate=speed/max_rate
    var targetdir=(line.at(k+signum*3.)-line.at(k-signum*3.)).normalized()
    var u=targetdir.cross(Vector3.UP)*signum
    var pos=car.position+Vector3.UP*1.317
    var sway=.0 if g.prefs.reduced else .111*sin(time*.339)*rate
    var yaw=orbit+.301*signum+sway
    var dir=-u*cos(yaw)-targetdir*signum*sin(yaw)
    # A passenger can ask for a close shot from either open side. Ease
    # around a cab roof when the view swings towards the ends of the car.
    var along=absf(dir.dot(car.basis.x))
    var limit=smoothstep(.57,.86,along)*(1.-smoothstep(.48,1.07,tilt))
    dist=maxf(dist,2.136+1.383*limit)
    var aim=pos+rate*targetdir*(dist*.194)
    var eye=pos+dir*dist*cos(tilt)+Vector3.UP*(dist*sin(tilt))
    eye.y=maxf(eye.y,g.land.height(eye.x,eye.z)+.54)
    var cam_angle=42.3
    if pov:
        eye=car.to_global(Vector3(signum*2.647,1.987,.0))
        var ahead=line.at(k+signum*7.16)
        aim=ahead+Vector3.UP*1.544
        cam_angle=66.
    g.lens.track(eye,aim,cam_angle)
func jump():
    if stage!="on" or not g.hero.can_fly or g.mode!="tram": return
    # Let the passenger step to the open side before she jumps. On the
    # viaduct the default heading aims for the nearest piece of dry land.
    stage="leap"
    lift=.0
    h.target=Vector3.ZERO
    g.sound.play("slide",-5.,1.16)
func leave_car(dt):
    lift+=dt
    var t=clampf(lift/1.071,.0,1.)
    var a=car.rotation.y
    swivel(PI*smoothstep(.0,.64,t))
    h.seated=t<.533
    var r=seat().lerp(car.to_global(Vector3(.0,.563,1.317)),smoothstep(.541,1.,t))
    h.rotation.y=chair_heading()
    h.position=r
    h.tick(dt,3.463*smoothstep(.57,.93,t))
    if t<1.: return
    var p=h.position
    stage="rolling"
    h.terrain=g.nav
    g.hero.warp(p,a)
    g.hero.safe=safe
    assisted=1.37
    g.hero.dy=6.76
    g.hero.grounded=false
    g.hero.jump_at=p
    g.hero.time_off=.011
    g.hero.after_edge=-.1
    g.field(a+PI,.44)
    g.hero.halt=.0
    g.hero.velocity=car.basis.z*4.47+car.basis.x*signum*minf(speed*.46,2.21)
    g.quest.cool=.7
    g.hero.can_fly=true
    g.save_game(false)
    if g.flag("leap"): g.tell("按住跳跃，借风飞回岛上。",2.3)
func tick(dt):
    assisted=maxf(.0,assisted-dt) if not g.hero.grounded else .0
    age+=dt
    bell_delay=maxf(.0,bell_delay-dt)
    var bell_time=1.37-bell_delay
    bell.rotation.z=.637*sin(bell_time*17.1)*exp(-bell_time*3.96)*smoothstep(.0,.22,bell_delay)
    open_time=maxf(.0,open_time-dt)
    if stage=="excursion":return
    if stage=="fix":
        step(dt)
        var t=clampf(age/2.37,.0,1.)
        var destpos=rotor.position
        rotor.position=rotor_flight.lerp(destpos,smoothstep(.09,.68,t))+Vector3.UP*.72*sin(PI*smoothstep(.09,.68,t))
        rotor.scale=Vector3.ONE*maxf(.001,smoothstep(.0,.24,t))
        if t>.672 and not sparkle:
            sparkle=true
            g.life.fire(destpos,31,1.04)
            g.sound.play("stamp",1.1,.81)
            g.sound.play("chime",-2.,1.076,.16)
        if t>=1.:
            restore_rotor()
            g.tell("纸鸢号  ·  海岸线重新通车了",2.36)
    elif stage=="step": board(dt)
    elif stage in ["on","rolling","call","leap"]:
        var done=run()
        step(dt)
        if stage=="call":
            if done:
                b.terminus=here
                stage="choose"
                open_time=.21
                reserve()
                g.save_game(false)
            return
        if stage=="rolling":
            if done: coast()
            return
        if stage=="leap":
            leave_car(dt)
            return
        h.position=seat()
        h.rotation.y=chair_heading()
        h.target=car.to_global(Vector3(signum*1.634*cos(time*.381),1.66+.519*sin(time*.821),-2.616))
        h.tick(dt,.0)
        g.hands.camera_controls(dt)
        view(dt)
        if done: stop_by()
    elif stage=="down": dismount(dt)
    else:
        if rotor.visible:
            wheel_turn=fposmod(wheel_turn+dt*(1.641+.44*sin(time*2.)),TAU)
            rotor.basis=car.basis*Basis(Vector3.BACK,wheel_turn)
        time+=dt

