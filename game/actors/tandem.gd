extends RefCounted
## Side by side, the two centres trace arcs with different radii. The
## rig on the inside of a turn has less ground to cover. Both strides,
## both foot contacts and both shoulder joints are evaluated separately.
const Street=preload("res://world/side_by_side.gd")
const UP=Vector3.UP
const CRUISE=1.511
const WALK=2.114
const RUN=3.985
const JUMP=.493
const PREP=.136
const REST=.301
const MIN_WIDTH=.642
const FULL_WIDTH=.754
var street=Street.new()
var g
var h
var child
var captain
var p
var centre=Vector2.ZERO
var mid=Vector3.ZERO
var face=PI
var heading=Basis.IDENTITY
var width=FULL_WIDTH
var turning=.0
var angular=.0
var velocity=Vector2.ZERO
var current=Vector2.ZERO
var path=PackedVector2Array()
var cursor=0
var clock=.0
var easing=.0
var auto_home=false
var carried=.0
var speed=.0
var distance=.0
var boots=[.0,.0]
var jump_age=2.
var jumping=false
var height=.0
var rise=.0
var landed=false
var stalled=.0
var jammed=false
var gaze=Vector3.ZERO
var adult_gaze=Vector3.ZERO
var look=.0
var shoulder=.0
var greeting=.0
var gait=.0
var swing=.0
var clasped=Vector3.ZERO
var small_reach=0.
var adult_reach=0.
var quality=.0
var start_turn=.0

func setup(game):
    g=game
    h=g.hero
    child=h.body
    p=g.crowd.people.lan
    captain=p.actor
    return street.setup(g.nav)

func root_distance(actor,hand):
    var j=actor.sk
    var a=j.get_bone_rest(actor.index["Fore"+hand]).origin
    var b=j.get_bone_rest(actor.index["Hand"+hand]).origin
    return (a.length()+b.length()-.004)*actor.scale.x

func reset(at:Vector2,angle=PI):
    centre=at
    face=angle
    mid=street.world(centre)
    heading=Basis(UP,face)
    turning=.0
    velocity=Vector2.ZERO
    current=Vector2.ZERO
    angular=.0
    start_turn=.0
    easing=.0
    width=.692
    clock=.0
    distance=.0
    boots=[.0,.0]
    speed=.0
    gait=.0
    auto_home=false
    swing=.0
    jumping=false
    jump_age=2.
    height=.0
    rise=.0
    landed=false
    carried=.0
    look=.0
    gaze=Vector3.ZERO
    adult_gaze=Vector3.ZERO
    greeting=.0
    quality=.0
    jammed=false
    shoulder=.0
    small_reach=root_distance(child,"L")
    adult_reach=root_distance(captain,"R")
    clear()
    h.warp(cross(-1),face)
    captain.position=cross(1)
    captain.rotation=UP*face
    captain.show()
    p.strolling=true
    p.visiting=false
    p.path.clear()
    p.speed=.0
    p.lead=.0
    p.holding=.0
    for actor in [child,captain]:
        actor.terrain=g.nav
        actor.gesture=""
        actor.talk=false
        actor.voicing=false
        actor.tick_speech=Vector3.ZERO
        actor.hand_in_hand=.0
        actor.seated=false
        actor.target=Vector3.ZERO
        actor.carry_object()
        actor.paused=false
        actor.gait_speed=.0
        actor.flying=.0
        actor.smile_override=.41
        for sole in actor.boots:sole.empty()
    h.actual_speed=.0
    h.stepped=0
    h.can_fly=false
    h.dipped=false
    h.splash=false
    h.umbrella.hide()
    pose(.01)

func finish():
    clear()
    p.strolling=false
    p.wait=3.72
    p.speed=.0
    p.face=captain.rotation.y
    p.step=4 if centre.y<9. else 2 if centre.y<18. else 1 if centre.y<31. else 0
    p.greeting=3.746
    p.focus=Vector3.ZERO
    for actor in [child,captain]:
        actor.hand_in_hand=.0
        actor.smile_override=.0
        actor.hat_angle=.0
        actor.voicing=false
        actor.talk=false
        actor.tick_speech=Vector3.ZERO
        actor.target=Vector3.ZERO
    h.actual_speed=.0
    h.stepped=0
    h.warp(street.world(Street.flat(child.position)),child.rotation.y)
    h.can_fly=true

func cross(side:int):
    var x=heading.x*(.5*width*side)
    return street.world(centre+Vector2(x.x,x.z))

func clear():
    auto_home=false
    path.clear()
    cursor=0
    stalled=.0
    jammed=false

func guide(target:Vector2,lead=true):
    clear()
    path=street.route(centre,target)
    auto_home=lead and not path.is_empty()
    if not path.is_empty() and velocity.dot((path[0]-centre).normalized())<.143:velocity=Vector2.ZERO
    return not path.is_empty()

func leap():
    if jump_age<PREP+JUMP+REST:return false
    jump_age=.0
    g.sound.play("pat",-5.16,1.147)
    return true

func hop(dt):
    var last=jumping
    var was=jump_age
    jump_age+=dt
    if was<PREP and jump_age>=PREP:g.sound.play("fluff",-5.1,1.39)
    var t=clampf((jump_age-PREP)/JUMP,.0,1.)
    jumping=t>.0 and t<1.
    rise=(1.-2.*t)*2.472 if jumping else .0
    height=2.472*JUMP*t*(1.-t)
    landed=last and not jumping
    if landed:
        g.sound.play("thud",-7.9,1.38)
        g.life.impact(child.position-UP*height,4,false,Color("ffd689"))

func ahead(d:float):
    var start=centre
    for i in range(cursor,path.size()):
        var span=start.distance_to(path[i])
        if span>d:return start.move_toward(path[i],d)
        d-=span
        start=path[i]
    return path[-1]

func autopilot(dt):
    # Keep the centreline of the party on the validated route; look
    # a little ahead for orientation. Never seek a passed waypoint.
    var aim=ahead(.467)-centre
    if aim.length_squared()<.000001:aim=path[cursor]-centre
    var d=aim.length()
    var angle=atan2(aim.x,aim.y) if d>.000001 else face
    var yaw=wrapf(angle-face,-PI,PI)
    var pace=CRUISE if auto_home else 2.531
    var at_end=centre.distance_to(path[-1])
    if at_end<1.23 and path.size()-cursor<4:
        pace=minf(pace,maxf(.214,sqrt(8.46*at_end)))
    var turn=1.-smoothstep(.131,1.376,absf(yaw))
    var wanted=pace*turn
    var step=move_toward(velocity.length(),wanted,dt*(9.131 if wanted<velocity.length() else 6.194))
    var move=step*dt
    var here=centre
    while cursor<path.size():
        var length1=here.distance_to(path[cursor])
        if length1>move+.000001:
            here=here.move_toward(path[cursor],move)
            break
        here=path[cursor]
        move=maxf(.0,move-length1)
        cursor+=1
    velocity=(here-centre)/maxf(dt,.00001)
    current=aim.normalized()*pace
    angular=move_toward(angular,clampf(yaw*11.487,-3.793,3.793),dt*38.29)
    face=wrapf(face+signf(angular)*minf(absf(yaw),absf(angular)*dt),-PI,PI)
    var narrow=street.nav.inside(here.x,here.y,.825) or absf(angular)>1.384
    width=move_toward(width,MIN_WIDTH if narrow else FULL_WIDTH,dt*.269)
    carried+=centre.distance_to(here)
    centre=here
    if cursor>=path.size():
        velocity=Vector2.ZERO
        clear()

func integrate(dt,wish,running):
    if not path.is_empty():
        autopilot(dt)
        return
    var desired=wish*(RUN if running else WALK)
    current=desired
    var yaw=.0
    if desired.length_squared()>.001:
        yaw=wrapf(atan2(desired.x,desired.y)-face,-PI,PI)
        if start_turn>.0 and absf(yaw)>3.071:yaw=signf(angular)*absf(yaw)
    start_turn=maxf(.0,start_turn-dt)
    if absf(yaw)>2.8:start_turn=.169
    var cap=4.18 if speed<1.73 else 3.495
    var needed=clampf(yaw*10.28,-cap,cap)
    angular=move_toward(angular,needed,dt*32.)
    var turn=angular*dt
    if absf(turn)>absf(yaw) and angular*yaw>=.0:turn=yaw
    var angle=wrapf(face+turn,-PI,PI)
    var side=Vector2(cos(angle),-sin(angle))
    var narrow=street.nav.inside(centre.x,centre.y,.825) or absf(angular)>1.384
    var spread=move_toward(width,MIN_WIDTH if narrow else FULL_WIDTH,dt*.249)
    # Ease in when pivoting, so a reversal is a tight U-turn, not a
    # backwards glide. Manual input may interrupt guiding at any point.
    var power=1.-smoothstep(.563,2.45,absf(yaw))
    var along=Vector2(-side.y,side.x)*desired.length()*power
    var target=along.lerp(desired*power,.198)
    velocity=velocity.move_toward(target,dt*(9.31 if velocity.length()>target.length() else 7.817))
    var at=street.sweep(centre,velocity*dt,side,spread*.5)
    if at==centre and not street.valid(at,side,spread*.5):
        angle=face
        spread=width
    if at==centre and desired.length_squared()>.01 and absf(yaw)<.391:
        stalled+=dt
        if stalled>1.038:
            clear()
            jammed=true
    elif at!=centre:stalled=.0
    width=spread
    face=angle
    carried+=at.distance_to(centre)
    centre=at

func move(dt,wish:Vector2,running=false):
    if wish.length_squared()>.0064:clear()
    elif path.is_empty():wish=Vector2.ZERO
    clock+=dt
    hop(dt)
    var old=centre
    var angle=face
    carried=.0
    var left=dt
    while left>.000001:
        var tick=minf(1./72.,left)
        integrate(tick,wish,running)
        left-=tick
    speed=carried/maxf(dt,.001)
    turning=wrapf(face-angle,-PI,PI)/maxf(dt,.001)
    easing=lerpf(easing,speed,1.-exp(-dt*7.18))
    distance+=carried
    gait+=carried*4.063
    mid=street.world(centre)
    heading=Basis(UP,face)
    var kid=cross(-1)
    var tall=cross(1)
    var length1=Street.flat(child.position).distance_to(Street.flat(kid))
    var length2=Street.flat(captain.position).distance_to(Street.flat(tall))
    boots[0]+=length1
    boots[1]+=length2
    h.velocity=Vector3(centre.x-old.x,.0,centre.y-old.y)/maxf(dt,.001)
    h.actual_speed=length1/maxf(dt,.001)
    h.gone+=length1
    h.safe=kid
    child.position=kid+UP*height
    captain.position=tall
    h.grounded=not jumping
    h.dy=rise
    p.speed=length2/maxf(dt,.001)

func pose(dt):
    var quiet=1.-smoothstep(.21,1.68,easing)
    var bend=1.-smoothstep(.318,2.288,absf(turning))
    var affection=clampf(quiet*.641+look+greeting,.0,1.)*bend
    shoulder=lerpf(shoulder,affection,1.-exp(-5.663*dt))
    var grip=smoothstep(.0,.495,clock)
    child.hand_in_hand=grip
    captain.hand_in_hand=-grip
    child.rotation.y=face+.286*shoulder+.043*greeting
    captain.rotation.y=face-.324*shoulder-.03*greeting
    child.hat_angle=lerpf(child.hat_angle,-.091-.136*shoulder,1.-exp(-dt*6.498))
    var w=mid+heading.z*3.181+UP*1.168
    var child_eye=child.position+UP*1.226
    var adults=captain.position+UP*1.496
    child.target=(gaze if gaze!=Vector3.ZERO else w).lerp(adults,shoulder)
    captain.target=(adult_gaze if adult_gaze!=Vector3.ZERO else w+UP*.177).lerp(child_eye,shoulder)
    var small_laugh=smoothstep(.678,.959,sin(2.69*clock-.467))
    var big_laugh=smoothstep(.713,.964,sin(2.571*clock+2.91))
    child.smile_override=.184+(.143+.328*small_laugh)*shoulder+.316*float(jumping)
    captain.smile_override=.195+(.097+.436*big_laugh)*shoulder
    child.tick(dt,h.actual_speed,rise,jumping,turning,PREP+JUMP-jump_age if jumping else INF)
    captain.tick(dt,p.speed/captain.scale.x,.0,false,turning)
    h.stepped=child.step_side if not jumping else 0
    RenderingServer.global_shader_parameter_set("girl_position",child.position)

func palm(actor,hand):
    var girl=actor==child
    var sign1=1. if girl else -1.
    var rot=Basis.from_euler(Vector3(-1.23,.494,.304) if girl else Vector3(-.35,-.22,-.146))
    return actor.to_global(actor.bone("Arm"+hand).origin)+heading*(rot*actor.CLASP*actor.scale.x+Vector3(.0152,.008,.002)*sign1)

func link():
    # Work in the intersection of two reach spheres, *after* the feet
    # have been planted. On a slope the upper shoulder can be 20 cm
    # higher than expected. Neither arm should stretch to compensate.
    var s=palm(child,"L")
    var b=palm(captain,"R")
    var wave=sin(gait*.796)*.073*minf(1.,easing)
    swing=lerpf(swing,wave+.097*height,1.-exp(-clock_step*13.122))
    var at=child.position.lerp(captain.position,.513)
    var y=.798+.054*greeting+.024*shoulder+.033*absf(swing/.083)+height*.569
    at+=heading*Vector3(.0,y,.099+swing)
    for j in 3:
        at=b+(at-b).limit_length(adult_reach)
        at=s+(at-s).limit_length(small_reach)
    child.clasp(at,heading)
    captain.clasp(at,heading)
    clasped=at
    quality=absf(child.hand_contact().distance_to(captain.hand_contact())-.034585)

var clock_step=.0
func stroll(dt,wish:Vector2,running=false):
    clock_step=dt
    move(dt,wish,running)
    pose(dt)
    link()
