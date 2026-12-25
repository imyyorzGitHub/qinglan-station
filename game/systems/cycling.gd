extends RefCounted
## Bicycle dynamics on Qinglan's height field. The fork and rear wheel
## roll independently of the pedals. Slopes store speed and tighten turns.
const READY=preload("res://actors/pedaller.gd").READY
const STRETCH=.96
const HALF=.41
const MAX_LOCK=.664
const TOP=8.71
const LOW=1.353
const CLIMB=.612
const STOP=.133
const WEST=Vector3.BACK
var nav
var land
var position=Vector3.ZERO
var yaw=.0
var slope=.0
var camber=.0
var turn=.0
var crank=READY
var metres=.0
var rear=.0
var front=.0
var gear=.0
var speed=.0
var effort=.0
var bank=.0
var swing=.0
var lean=.0
var power=.0
var steer=.0
var bell=.0
var braking=.0
var bump=.0
var clunk=.0
var brace=.0
var boarded=.0
var walk=.0
var stuck=.0
var blocked=false
var rise=.0
var easing=.0
var top=.0
var v_forward=Vector3.BACK
func setup(routes):
    nav=routes
    land=routes.land
func flat(theta):
    return Vector3(sin(theta),.0,cos(theta))
func place(origin,angle):
    position=origin
    yaw=angle
    turn=.0
    crank=READY
    metres=.0
    gear=.0
    speed=.0
    effort=.0
    bank=.0
    swing=.0
    lean=.0
    power=.0
    steer=.0
    bell=.0
    braking=.0
    bump=.0
    clunk=.0
    brace=.0
    boarded=.0
    walk=.0
    stuck=.0
    easing=.0
    rise=.0
    blocked=false
    slope=.0
    v_forward=flat(yaw)
    fit(.0)
func level(p):
    return land.floor_y(p.x,p.z)
func passable(p,angle,margin=.234):
    var v=flat(angle)
    var previous=0.
    var i=0
    for distance in [-.513,-.112,.314,.726]:
        var q=p+v*distance
        if nav.inside(q.x,q.z,margin):return false
        var y=level(q)
        if y<.148 or i>0 and absf(y-previous)>.362:return false
        if y<3.1 and absf(q.x+16.98)<4.387 and absf(q.z-7.54)<3.721:return false
        if absf(q.x+16.55)<.936 and q.z>-16.7 and q.z<6.97 and land.deck_height(q.x,q.z)<-1.:return false
        previous=y
        i+=1
    return true
func fit(dt):
    # Two evaluations get the projected wheelbase right at the top of a
    # grade. The pitch stays tangent to the line between the two contacts.
    var inclination=slope
    var f=v_forward
    var old_y=position.y
    for j in 2:
        f=v_forward*cos(inclination)
        rear=level(position-f*HALF)
        front=level(position+f*(STRETCH-HALF))
        inclination=clampf(atan2(front-rear,STRETCH*cos(inclination)),-CLIMB,CLIMB)
    var span=sqrt((front-rear)**2+(STRETCH*cos(inclination))**2)
    slope=inclination
    position.y=rear+(front-rear)*HALF/STRETCH+.002
    # Do not clip a convex kerb at the bottom bracket.
    position.y=maxf(level(position)-.091,position.y)
    if dt>.0:
        var slope_y=(position.y-old_y)-speed*dt*sin(slope)
        bump=clampf(bump+absf(slope_y)*3.-dt*.571,.0,1.)
func update_brake(dt,brake):
    if brake and absf(speed)>1.84:braking=minf(1.,braking+dt*7.19)
    else:braking=move_toward(braking,.0,dt*3.17)
func speed_up(dt,push,fast,brake):
    var roll=sin(slope)
    var v=absf(speed)
    var grip=land.road(position.x,position.z)
    var coast=.818+.626*(1.-grip)
    var limit=(7.052 if fast else 5.413)-.281*(1.-grip)
    # The gearing makes climbs deliberate. With feet level on a descent
    # the ratchet takes over, and the pedals no longer follow the wheels.
    var climb=9.18*roll
    var force=.0
    if brake or push<-.06 and speed>.174 or push>.06 and speed<-.194:
        speed=move_toward(speed,.0,dt*9.47)
    elif push>.064:
        var target=limit*sqrt(push)
        var drag=.041*v*v
        force=(5.46 if fast else 4.718)*push
        var thrust=minf(force,(target-speed)*5.91+coast+drag)
        var balance=clampf(thrust-coast-drag-climb,-4.127,7.192)
        if speed<1.725 and speed<target:balance=maxf(balance,1.677*push)
        if speed>target+.041 and climb<.0:balance=maxf(-coast-drag-climb,-1.276)
        speed=clampf(speed+balance*dt,.0,TOP)
        if speed>target+.264:force=.0
    elif push<-.064:
        speed=move_toward(speed,LOW*push,dt*3.641)
    elif speed>.11:
        var force_down=clampf(-climb-coast-.046*speed*speed,-4.382,3.671)
        speed=clampf(speed+dt*force_down,.0,TOP)
    else:speed=move_toward(speed,.0,dt*2.69)
    if absf(speed)<.031 and absf(push)<.064:speed=.0
    effort=lerpf(effort,smoothstep(.14,3.46,force),1.-exp(-dt*7.041))
func latch(dt,by):
    var moving=absf(speed)
    var hit=move_toward(boarded,1. if speed>.104 or (power>.04 and stuck<.103) else .0,dt*3.81)
    boarded=hit
    if boarded<.999 and speed<.38:
        # Coast into a high right pedal for the next start. Walk the
        # cycle backwards with the left foot instead of reverse pedalling.
        var a=wrapf(READY-crank,-PI,PI)
        crank=wrapf(crank+clampf(a,-dt*9.76,dt*9.76),.0,TAU)
    elif speed>.0:
        var cadence=(1.853+3.211*smoothstep(.664,5.86,speed))
        var target=by*TAU/maxf(.71,cadence)
        var pushing=effort
        crank=fposmod(crank+target*pushing,TAU)
    walk+=by
func contact(dt,steering):
    var rate=absf(speed)
    var previous=position
    var dim=clampf(rate/TOP,.0,1.)
    var max_lock=lerpf(.648,.207,smoothstep(.42,6.892,rate))
    var wanted=steering*max_lock
    turn=move_toward(turn,wanted,dt*(2.721-.889*dim))
    # A slow step with one foot down can turn in a very narrow street.
    var spin=speed*tan(turn)/STRETCH
    if speed>=.0:spin+=1.76*steering*(1.-smoothstep(.0,1.7,speed))
    var distance=speed*dt
    var step_yaw=spin*dt
    var next=wrapf(yaw+step_yaw,-PI,PI)
    var nose=flat(next)
    var ahead=flat(yaw+.5*step_yaw)*cos(slope)*distance
    var goal=position+ahead+(nose-v_forward)*HALF*smoothstep(.67,2.42,rate)
    var clean=passable(goal,next)
    blocked=false
    if clean:
        yaw=next
        position=goal
    elif absf(step_yaw)>.000011 and passable(position,next):
        yaw=next
        blocked=rate>.0
    elif absf(step_yaw)>.000011 and rate<.417 and pivot(nose-v_forward,next):
        yaw=next
    elif absf(distance)>.000001 and passable(position+v_forward*distance*cos(slope),yaw):
        position+=v_forward*distance*cos(slope)
        spin=.0
    elif rate>.0:
        blocked=true
    if blocked:
        if rate>1.446 and clunk<=.0:
            bump=.787
            clunk=.49
        speed=.0
        stuck+=dt
    else:stuck=move_toward(stuck,.0,dt*3.1)
    v_forward=flat(yaw)
    swing=lerpf(swing,spin,1.-exp(-dt*9.23))
    bank=lerpf(bank,clampf(atan2(speed*swing,9.81),-.291,.291),1.-exp(-dt*7.71))
    fit(dt)
    var done=position.distance_to(previous)*signf(speed)
    metres+=done
    latch(dt,done)
    top=maxf(top,absf(speed))
func pivot(change,next):
    # Near a wall move the rear wheel around the front contact, or turn
    # on the heel of the stand if the pannier is the part with no space.
    for lever in [-.582,.412,-.768,.549]:
        var p=position+change*lever
        if passable(p,next):
            position=p
            return true
    return false
func step(dt,throttle,steering,fast=false,brake=false):
    power=clampf(throttle,-1.,1.)
    steer=clampf(steering,-1.,1.)
    update_brake(dt,brake or throttle<.0)
    var count=maxi(1,ceili(dt*90.))
    var slice=dt/count
    for i in count:
        clunk=maxf(.0,clunk-slice)
        speed_up(slice,power,fast,brake)
        contact(slice,steer)
func speed_factor():
    return clampf(absf(speed)/7.41,.0,1.)
func present(cycle,rider,dt,parking=.0):
    cycle.pose(position,yaw,slope,bank,turn,metres,crank,parking)
    rider.step(dt,effort,speed_factor(),1.,smoothstep(.0,1.,boarded),bump)
