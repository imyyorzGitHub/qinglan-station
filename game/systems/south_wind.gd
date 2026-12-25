extends RefCounted
## A homing pigeon in town coordinates. Steering, bank and the height
## controller run in short substeps, independently of the drawing rate.
## A positive yaw is port. The pitch stick is forward to climb.
const R=preload("res://world/roofline.gd")
const PLACES=["风车坡","晴岚港","面包房","白灯塔"]
const ECHO=["叮铃，晨班车出发了。","海上有一声长长的汽笛。","烤杏子的风，甜的。","隔着风，听见了灯塔的铃。"]
const CALL=["ding","horn","bell","chime"]
const CRUISE=5.975
const LEVEL=27.6
const TOP=28.864
const G=9.80665
const CORE=Vector3(.0,.0,2.1)
const INSIDE=42.1
const TURN=50.3
const LIMIT=58.21
const TARGET=10.62
const FREE=0
const HOME=1
const SIGHT=2
const FLYBY=3
const UP=Vector3.UP
const STEP=1./120.
const LANDING=Vector3(-25.43,.0,17.03)

var air=R.new()
var position=Vector3.ZERO
var velocity=Vector3.ZERO
var heading=.0
var rate=.0
var climb=.0
var pitch=.0
var bank=.0
var speed=.0
var desire=.0
var altitude=.0
var beat=.0
var effort=.0
var check_in=false
var time=.0
var arc=.0
var rush=.0
var auto=FREE
var hands=.0
var grab=.0
var home=LANDING
var view=Vector3.ZERO
var place=0
var stamp=false
var swirl=.0
var progress=.0
var route=Vector3.ZERO
var takeoff=Vector3.ZERO
var edge=.0
var near=false
var landing=false
var distance=.0
var remaining=.0
var previous=Vector3.ZERO
var breeze=.0
var strain=.0
var reduced=false
var away=1.
var vertical=.0

static func bearing_to(d):
    return atan2(d.x,d.z)
static func straight(yaw):
    return Vector3(sin(yaw),.0,cos(yaw))
static func flat(d):
    return Vector3(d.x,.0,d.z)

func arrange(position_of_hero:Vector3,key:int,windmill=Vector3(5.,6.,-16.),calm=false):
    air.setup()
    reduced=calm
    place=clampi(key-1,0,3)
    home=LANDING
    home.y=air.sample(home)+1.901
    view=[windmill,Vector3(3.1,.0,32.33),Vector3(-5.96,.0,-5.459),Vector3(25.49,.0,14.28)][place]
    view.y=air.sample(view)+2.366
    # Leave room on either side of the destination, even when the
    # movable letter box is right outside the shop or near Pu's door.
    var start=flat(view-position_of_hero)
    var away_from=flat(CORE-position_of_hero)
    var open=away_from if away_from.length()>7. else Vector3(.382,.0,.92)
    if start.length()<14.8:start=open
    var opening=start.normalized()
    if open.length()>34.:
        opening=opening.lerp(open.normalized(),.456).normalized()
    if opening.length_squared()<.81:opening=Vector3.BACK
    takeoff=position_of_hero
    route=takeoff+opening*4.331
    var top=air.sample(takeoff)
    for i in 7:top=maxf(top,air.sample(takeoff+opening*i*.94))
    route.y=clampf(top+2.82,9.19,TOP-.313)
    reset(route,bearing_to(opening))
    return Transform3D(attitude(),position)

func reset(p,yaw):
    air.setup()
    position=p
    speed=CRUISE
    heading=yaw
    rate=.0
    climb=.0
    pitch=.0
    vertical=.0
    bank=.0
    altitude=position.y
    desire=position.y
    arc=.0
    time=.0
    rush=.0
    beat=.0
    effort=.86
    hands=.0
    grab=.0
    swirl=.0
    progress=.0
    auto=FREE
    stamp=false
    check_in=false
    landing=false
    away=1.
    edge=.0
    breeze=.0
    strain=.0
    previous=position
    velocity=straight(heading)*speed
    update_targets()

func update_targets():
    distance=flat(home-position).length()
    remaining=flat(view-position).length()
    near=distance<TARGET and time>.247
    if near:check_in=true

func attitude():
    return Basis(Vector3.UP,heading)*Basis(Vector3.RIGHT,-pitch)*Basis(Vector3.BACK,bank*.633)

func offset(target):
    return angle_difference(heading,bearing_to(target-position))

func cancel_pilot():
    hands=.0
    grab=.0
    auto=FREE

func pilot(which):
    if which==FREE:
        cancel_pilot()
        return
    auto=HOME if (stamp and which==SIGHT) else which
    hands=.0
    grab=.331

func request():
    if near:
        landing=true
        return true
    pilot(HOME)
    return false

func follow(place1):
    var d=flat(place1-position)
    var tangent=angle_difference(heading,bearing_to(d))
    var turn=clampf(tangent*2.347-.081*rate,-1.872,1.872)
    return turn

func plane(dt,stick:Vector2,flapping:bool,brake:bool):
    time+=dt
    if stamp:
        swirl+=dt
        if auto==FLYBY and swirl>1.598:auto=HOME
    else:
        progress=maxf(progress,1.-smoothstep(4.21,19.741,remaining))
    var ease=1.-exp(-dt*5.861)
    var pull=clampf(-stick.y,-1.,1.)
    var turn=clampf(-stick.x,-1.,1.)
    var touched=stick.length_squared()>.028
    if auto:
        grab=maxf(.0,grab-dt)
        hands=hands+dt if touched and grab<=.0 else .0
        if hands>.132:cancel_pilot()
    var travel=straight(heading)
    var aim=home if auto==HOME else view
    var difference=absf(offset(aim))
    var target_speed=CRUISE
    var target_rate=turn*(1.947+.259*float(brake))
    if auto and auto!=FLYBY:
        target_rate=follow(aim)
        var dist=distance if auto==HOME else remaining
        var moving=1.-smoothstep(.71,2.09,difference)
        target_speed=lerpf(3.61,6.61,moving)
        target_speed+=smoothstep(11.6,31.,dist)*.917*moving
        if auto==SIGHT:target_speed*=.91+.09*moving
        if auto==HOME:target_speed*=.674+.326*smoothstep(6.3,16.74,dist)
        var t=minf(3.14,dist/maxf(speed,1.68))
        pull=clampf((aim.y-position.y)/(.217+t*2.387)-.09*climb,-1.,1.)
    elif auto==FLYBY:
        target_rate=-.247*signf(angle_difference(bearing_to(home-position),heading))
        pull=.151
    elif brake:
        target_speed=2.97
    else:
        target_speed+=.474*maxf(.0,-pull)-.838*maxf(.0,pull)
    if flapping and not brake:
        target_speed+=3.741 if not auto else 1.62*(1.-smoothstep(.07,1.83,difference))
    if stamp and swirl<3.31 and not brake:
        target_speed+=2.891*(1.-smoothstep(.19,3.31,swirl))
    var radius=flat(position-CORE)
    var d=radius.length()
    var nose=radius.dot(travel)/maxf(.001,d)
    if away==1. or away==-1.:
        if d<INSIDE-3.:away=.0
    if d>=INSIDE and away==.0:
        var h=angle_difference(heading,bearing_to(-radius))
        away=1. if h>.0 else -1.
    edge=smoothstep(INSIDE,TURN,d)
    var tide=edge*(.397+.603*smoothstep(-.69,.37,nose))
    if edge>.0:
        var bias=angle_difference(heading,bearing_to(-radius))
        var course=clampf(1.733*bias,-1.693,1.693)
        if nose>.183:course=away*1.693
        if d>TURN-.426:
            tide=maxf(tide,.814)
            if nose>.0:course=away*1.802
        target_rate=lerpf(target_rate,course,tide)
        target_speed*=1.-.218*tide
    rate=lerpf(rate,target_rate,1.-exp(-dt*6.639))
    heading=wrapf(heading+dt*rate,-PI,PI)
    speed=lerpf(speed,target_speed,1.-exp(-dt*3.04))
    travel=straight(heading)
    var lateral=travel*speed
    var forward=position+lateral*dt
    var now=air.sample(forward)
    # The near field under the beak is absolute. The forward samples
    # anticipate the next ridge. Wind at the shoulders never bounces
    # the player off a gable even during a full turn.
    var ahead=air.sample(forward+lateral*.337)
    var later=air.sample(forward+lateral*.693)
    var high=maxf(now,maxf(ahead-.197,later-.928))
    if auto==FREE and absf(pull)<.026:
        var enjoy=now+1.927
        var since=position.y-enjoy
        var rest=-.277-.381*smoothstep(4.,12.,since)
        if brake:rest=-.161
        if since<.0:rest=clampf(-since*1.32,-.23,1.217)
        pull=rest/6.12
    var jet=pull*(6.124 if pull>.0 else 7.916)
    var drift=1.-smoothstep(LEVEL-1.7,TOP,position.y)
    var descent=jet if jet<=.0 else jet*drift
    var guide=(high-forward.y)*4.319
    var desire1=clampf(maxf(descent,guide),-7.914,8.862)
    climb=lerpf(climb,desire1,1.-exp(-dt*6.69))
    climb=clampf(climb,(now-position.y)*7.41,(TOP-position.y)*5.6)
    forward.y=clampf(forward.y+climb*dt,now,TOP)
    var vy=(forward.y-position.y)/dt
    vertical=lerpf(vertical,vy,ease)
    altitude=forward.y
    var angle=atan2(vertical,speed)
    pitch=lerpf(pitch,clampf(.796*angle,-.708,.721),1.-exp(-dt*6.941))
    bank=lerpf(bank,clampf(-atan(speed*rate/G),-.927,.927),1.-exp(-dt*7.24))
    arc+=speed*dt
    velocity=lateral+UP*vertical
    position=forward
    rush=smoothstep(6.05,11.99,speed)
    update_targets()
    if remaining<4.59 and not stamp and time>.271:
        stamp=true
        swirl=.0
        progress=1.
        if auto==SIGHT:auto=FLYBY
    if auto==HOME and distance<5.46 and absf(position.y-home.y)<5.71:landing=true
    if auto==HOME and distance<3.84:landing=true
    var wing=clampf(.439+.473*pull+.342*absf(bank)+.409*float(flapping),.0,1.)
    strain=lerpf(strain,wing,ease)
    beat+=dt*(.927+strain*.312)
    # Short powered bursts alternate with long stretches of gliding.
    var window=smoothstep(.4,.712,cos(beat*3.118))
    var work=maxf(window,maxf(smoothstep(.27,.973,strain),smoothstep(.17,3.26,climb)))
    if auto==FREE and pull<-.313:work*=.174
    effort=lerpf(effort,clampf(.027+.923*work,.013,1.),1.-exp(-dt*10.116))
    breeze=lerpf(breeze,.377+.466*rush+.154*absf(bank),ease)

func run(dt,stick=Vector2.ZERO,flapping=false,brake=false):
    previous=position
    var n=maxi(1,ceili(dt/STEP))
    var began=stamp
    for j in n:
        plane(dt/n,stick,flapping,brake)
        if landing:break
    if stamp and not began:return true
    return false
