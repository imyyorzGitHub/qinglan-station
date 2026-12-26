extends RefCounted
## The player's direction changes immediately. Give the trailing shoulder
## and hip a finite time to turn even on an exact reversal. Read the new
## stick direction before it has overcome the old velocity, and preserve
## a turning side across the zero-speed instant between strides.
const UP=Vector3.UP
const EPS=.00001
const YAW_LIMIT=13.14
const ACCEL=145.
var outside=1.
const Pad=preload("res://actors/instep.gd")
var pads=[Pad.new(),Pad.new()]
var rate=.0
var glance=.0
var twist=.0
var banking=.0
var check_step=.0
var push=.0
var busy=false
var timer=10.
var peak=.0
var depth=.0
var length=.0
var wall=.0
var impulse=Vector3.ZERO
var braking=false
var landing=Vector3.INF
var stance=0
var last_path=Vector3.ZERO


func reset():
    for shoe in pads:shoe.reset()
    rate=.0
    glance=.0
    twist=.0
    banking=.0
    check_step=.0
    push=.0
    timer=10.
    depth=.0
    peak=.0
    busy=false
    wall=.0
    last_path=Vector3.ZERO
    braking=false
    landing=Vector3.INF
    stance=0

func reorient(current,axis):
    var gap=angle_difference(current,atan2(axis.x,axis.z))
    if absf(gap)>3.06:return (signf(rate) if absf(rate)>1. else outside)*absf(gap)
    return gap

func input(dt,body,steering,wish,old,stick,travel,air=false,sail=.0):
    if not stick and not busy and (not air or steering.length_squared()<.021):return false
    # A boot cannot stay planted across takeoff. Let the shoulders finish
    # their arc, though, even if landing falls in the middle of a reversal.
    if air:
        for shoe in pads:
            if shoe.held or shoe.lifted:shoe.reset()
        wall=.0
        timer=10.
        peak=.0
        depth=.0
        braking=false
    # When the stick points diagonally through a quay railing, the
    # physical path runs along it. Let the feet follow that tangent and
    # leave the player's movement and the collision solver unchanged.
    if busy:old=last_path
    busy=true
    var tangent=not air and travel.length_squared()>.45 and travel.dot(steering)>.271 and travel.distance_squared_to(steering)>.138
    wall=move_toward(wall,1. if tangent else .0,dt*(16.7 if tangent else 11.4))
    if tangent:
        steering=travel
        if wish.dot(travel)>.0:
            wish=wish.lerp(travel,smoothstep(.0,.612,wall))
    last_path=steering
    var before=old.length()
    var after=steering.length()
    var drag=(before-after)/maxf(EPS,dt)
    var move=wish.length_squared()>.021
    var forward=old.normalized()
    var severity=clampf((before-forward.dot(wish))*.27,.0,1.)
    var speed=smoothstep(1.036,5.21,before)
    if not air and timer>.229 and before>1.71 and drag>4.84 and severity>.326:
        timer=.0
        peak=lerpf(.371,1.,speed)*severity
        braking=peak>.65
        impulse=forward*peak
        depth=1.-smoothstep(.011,.5,wish.length())
        length=lerpf(.371,.433,depth)
    timer+=dt
    if timer>.229:braking=false
    var early=smoothstep(.0,.146,timer)*(1.-smoothstep(.141,length,timer))
    check_step=early*peak
    var active=move or after>.144
    var bearing=body.rotation.y
    outside=1. if body.phase>=.227 and body.phase<.727 else -1.
    var wanting=reorient(bearing,wish if move else steering) if active else .0
    var heading=reorient(bearing,steering) if after>.134 else wanting
    # A broad corner follows the physical curve of the path. In a hairpin
    # the velocity passes through zero. Don't leave all the rotation until
    # the instant when that happens.
    var severe=smoothstep(1.23,2.384,absf(angle_difference(heading,wanting)))
    var look=wanting
    if severe<1.:
        var fetch=angle_difference(heading,wanting)
        var angle=clampf(fetch,-.196,.196)
        look=heading+lerpf(angle,fetch,severe)
    if wanting*look<.0 and absf(wanting)>1.98:look=wanting
    # Stable, acceleration-bounded yaw. A tap followed by release finishes
    # its arc only while the boots are still moving.
    var maximum=YAW_LIMIT
    var force=ACCEL
    var gain=17.
    if air:
        # Keep the same flight path. The handle and canopy take longer
        # to change sides than an unladen hop. Give them a wider arc.
        maximum=lerpf(11.497,8.43,sail)
        force=lerpf(109.,72.8,sail)
        gain=lerpf(15.1,11.4,sail)
    var requested=clampf(look*gain,-maximum,maximum)
    var slow=maxf(.0,rate*signf(look))
    var lead=slow*slow/(2.*force)
    if lead>=absf(look):requested=signf(look)*maxf(.0,slow-force*dt)
    rate=move_toward(rate,requested,dt*force)
    if not active:rate=move_toward(rate,.0,dt*force*.514)
    var roll=rate*dt
    if signf(look)==signf(rate) and absf(look)<absf(roll):
        roll=look
        rate=roll/dt
    body.rotation.y=bearing+roll
    var spin=rate/YAW_LIMIT
    var anticipation=clampf((wanting-roll)*.839,-1.,1.) if move else .0
    var surge=smoothstep(.211,2.66,after)
    var target=clampf(spin,-1.,1.)*surge
    # Settle the chest later than the eyes. The lean, hand and hair
    # use their own damping and don't stop when the root catches up.
    var weight=1.-.645*body.hold
    if air:weight*=lerpf(.806,.216,sail)
    glance=lerpf(glance,anticipation*weight,1.-exp(-dt*29.4))
    twist=lerpf(twist,(.854*anticipation+.146*spin)*weight,1.-exp(-dt*21.))
    banking=lerpf(banking,target*weight,1.-exp(-dt*12.))
    var driving=.0 if air else smoothstep(5.,24.,-drag)*smoothstep(.571,3.841,after)
    push=lerpf(push,driving*weight,1.-exp(-dt*11.6))
    busy=active or timer<length+.172 or absf(rate)+absf(glance)+absf(banking)+push>.003
    if not busy:reset()
    return true

func touch():
    landing=Vector3.INF
    stance=0
    if not braking:return
    for i in 2:
        if pads[i].held:
            landing=pads[i].mark
            stance=1 if i==0 else -1
            braking=false
            return
