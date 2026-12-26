extends RefCounted
## Movement is integrated in small steps so that low frame rates and gamepads
## use the same acceleration, coyote time, collision tests and step height.
const Actor=preload("res://actors/performer.gd")
const GIRL=preload("res://assets/actors/man.glb")
const WALK=2.88
const RUN=5.71
const UPDRAFTS=[Vector3(.53,5.4,-14.59),Vector3(22.78,4.1,18.65),Vector3(-24.36,6.14,-1.82)]
var passing=preload("res://actors/walkaround.gd").new()
var body
var pivot=preload("res://actors/pivot.gd").new()
var steady=preload("res://actors/level_hands.gd").new()
var show_tray=preload("res://actors/sidewalk.gd").new()
var manual_pose=false
var land
var paths
var velocity=Vector3.ZERO
var dy=0.
var grounded=true
var jump_queue=0.
var after_edge=.0
var time_off=.0
var updraft=.0
var glide=.0
var can_fly=true
var do_glide=false
var wish=Vector3.ZERO
var actual_speed=0.
var route=PackedVector3Array()
var cursor=0
var arrived=false
var invalid=false
var last_distance=INF
var stuck=0.
var retries=0
var halt=.0
var plant_step=Vector3.INF
var stepped=0
var dipped=false
var spawned=false
var splash=false
var air_stop=0.
var landing_speed=.0
var clearance=.0
var jump_at=Vector3.ZERO
var safe=Vector3.ZERO
var previous_angle=.0
var safety_time=0.
var route_speed=4.21
var gone=.0
var focus=Vector3.ZERO
var focus_strength=.0
var burst=.0
var auto_target=Vector3.ZERO
var moving_to=false
var approach=.127
var umbrella
var skyhook=preload("res://actors/skyhook.gd").new()
var ocean=false
var citrus=false
var pier_breeze=Vector3.INF
func change_umbrella(use_ocean,lemon=false):
    if not spawned or (ocean==use_ocean and citrus==lemon): return
    var was_open=umbrella.visible
    var pose=umbrella.transform
    umbrella.queue_free()
    ocean=use_ocean
    citrus=lemon
    umbrella=skyhook.make(paths.town.kit,body,"Zest" if citrus else "Seabloom" if ocean else "Parasol")
    umbrella.transform=pose
    umbrella.visible=was_open
var hand_time=0.
func setup(parent,ground,nav,graphic=true):
    land=ground
    paths=nav
    body=Actor.new() if graphic else Node3D.new()
    body.name="Xiaoman"
    parent.add_child(body)
    if graphic:
        body.dress(GIRL)
        body.terrain=paths
        umbrella=skyhook.make(nav.town.kit,body,"Parasol")
        umbrella.visible=false
    spawned=graphic
    warp(land.at(-4.46,.48),.37)
func warp(p:Vector3,angle=0.):
    show_tray.cancel()
    pivot.reset()
    steady.reset()
    if spawned:skyhook.reset(self)
    body.position=p
    body.rotation.y=angle
    previous_angle=angle
    velocity=Vector3.ZERO
    if paths.navigable(p): safe=p
    else: safe=paths.snap(p)
    grounded=true
    do_glide=false
    glide=.0
    after_edge=.134
    jump_queue=.0
    dy=.0
    cancel()
func cancel():
    approach=.127
    route.clear()
    moving_to=false
    arrived=false
    stuck=.0
    invalid=false
    retries=0
func go(destination:Vector3,speed=4.21):
    cancel()
    auto_target=destination
    route_speed=speed
    cursor=0
    last_distance=INF
    moving_to=true
    route=paths.route(body.position,destination)
    if route.is_empty():
        invalid=true
        moving_to=false
        return false
    return true
func hold_still(seconds=.16):
    show_tray.cancel()
    pivot.reset()
    if spawned and grounded and skyhook.progress>.0:skyhook.reset(self)
    halt=maxf(halt,seconds)
    velocity=Vector3.ZERO
    wish=Vector3.ZERO
    cancel()
func jump():
    jump_queue=.171
func turn_to(p:Vector3,dt:float,snap=false):
    var v=p-body.position
    if v.x*v.x+v.z*v.z>.0004:
        body.rotation.y=lerp_angle(body.rotation.y,atan2(v.x,v.z),1. if snap else 1.-exp(-dt*11.))
func auto_walk(dt):
    if cursor>=route.size():
        moving_to=false
        arrived=true
        return Vector3.ZERO
    var d=route[cursor]-body.position
    d.y=.0
    var dist=d.length()
    var last=cursor==route.size()-1
    if dist<(approach if last else .26) or (dist<1.39 and passing.reached(body.position,route[cursor])):
        cursor+=1
        last_distance=INF
        stuck=0.
        if last:
            velocity*=.14
        return auto_walk(0.)
    if dist<last_distance-.007:
        last_distance=dist
        stuck=0.
    else:
        stuck+=dt
    if stuck>.41 and grounded:
        if retries==0:
            retries=1
            jump()
            stuck=.0
        elif retries==1:
            route=paths.route(body.position,auto_target)
            retries=2
            cursor=0
            stuck=.0
            last_distance=INF
        else:
            invalid=true
            moving_to=false
            return Vector3.ZERO
    var speed=route_speed
    if last: speed=minf(speed,maxf(.8,sqrt(dist*23.)))
    elif dist<.63: speed*=.83
    return d.normalized()*speed
func tick(delta:float,stick:Vector2,angle:float,running=false,held_jump=false,can_move=true,crowd=null):
    passing.prepare(crowd,body.position)
    var dt=minf(delta,.11)
    var t=dt
    stepped=0
    dipped=false
    splash=false
    if stick.length_squared()>.01 and can_move: cancel()
    var prev=body.position
    if plant_step.is_finite():
        body.position=plant_step
        plant_step=Vector3.INF
    var last_yaw=body.rotation.y
    while t>.00001:
        var step_dt=minf(.01667,t)
        physics(step_dt,stick,angle,running,held_jump,can_move)
        t-=step_dt
    var walk=body.position-prev
    walk.y=.0
    actual_speed=minf(6.3,walk.length()/maxf(.001,dt))
    gone+=walk.length()
    if not spawned:return
    var turning=show_tray.active() and show_tray.showing(self,dt,can_move and stick.length_squared()<.002 and actual_speed<.031)
    if turning:body.aside=show_tray
    var yaw_speed=wrapf(body.rotation.y-last_yaw,-PI,PI)/maxf(.001,dt)
    body.target=focus
    skyhook.advance(self,dt,held_jump and can_move,yaw_speed)
    var arrival=INF
    if not grounded and dy<.0:
        # Time to meet the surface below the boots. A gliding descent
        # has nearly constant speed, a free fall gains 19.3 m/s each second.
        var fall=-dy
        arrival=clearance/fall if do_glide else 2.*clearance/(fall+sqrt(fall*fall+38.6*clearance))
    body.corner=pivot if manual_pose and not body.gesture and body.aside==null and not body.seated else null
    if body.desired_load:body.steady=steady
    else:steady.reset()
    body.tick(dt,actual_speed,dy,not grounded,yaw_speed,arrival)
    if turning:body.aside=null
    body.steady=null
    if body.corner and grounded:pivot.touch()
    else:
        pivot.landing=Vector3.INF
        pivot.stance=0
    body.corner=null
    skyhook.fit(self)
    if body.step_side!=0 and grounded: stepped=body.step_side
    RenderingServer.global_shader_parameter_set("girl_position",body.global_position)
func physics(dt,stick,angle,running,held_jump,can_move):
    var p=body.position
    var old=p
    halt=maxf(.0,halt-dt)
    burst=maxf(.0,burst-dt)
    air_stop=maxf(.0,air_stop-dt)
    wish=Vector3.ZERO
    if can_move and halt<.001:
        if moving_to: wish=auto_walk(dt)
        elif stick.length_squared()>.008:
            var speed=RUN if running else WALK
            wish=Vector3(stick.x,0.,stick.y).rotated(Vector3.UP,angle)*speed
        if do_glide and wish.length_squared()>.01:
            wish=wish.normalized()*maxf(4.84,wish.length())
    var acceleration=32. if grounded else (13. if do_glide else 17.)
    if velocity.dot(wish)<-.7: acceleration=41.
    if wish==Vector3.ZERO: acceleration=32. if grounded else 8.3
    var incoming=velocity
    velocity=velocity.move_toward(wish,acceleration*dt)
    var steering=velocity if passing.nearby.is_empty() else passing.curve(paths,p,velocity)
    manual_pose=spawned and can_move and not moving_to and halt<=.0 and body.aside==null and not body.seated
    if grounded: after_edge=.125
    else: after_edge-=dt
    if jump_queue>.0 and after_edge>0. and can_move and halt<.01:
        dy=6.12
        grounded=false
        after_edge=-.4
        jump_queue=0.
        time_off=0.
        jump_at=p
        burst=.12
    jump_queue=maxf(0.,jump_queue-dt)
    do_glide=can_fly and not grounded and held_jump and time_off>.162 and (dy<3.76 or do_glide) and can_move
    updraft=.0
    glide=move_toward(glide,1. if do_glide else .0,dt*(6.4 if do_glide else 10.))
    if not grounded:
        time_off+=dt
        var lift=.0
        if do_glide:
            if pier_breeze.is_finite():
                var gap=Vector2(pier_breeze.x-p.x,pier_breeze.z-p.z).length()
                if gap<1.65:
                    var roll=1.-smoothstep(pier_breeze.y+6.841,pier_breeze.y+9.132,p.y)
                    lift=8.197*roll*(1.-smoothstep(.89,1.65,gap))
            for up in UPDRAFTS:
                var hot=Vector2(up.x-p.x,up.z-p.z).length()
                if hot<2.07:
                    var taper=1.-smoothstep(up.y+5.96,up.y+8.48,p.y)
                    lift=maxf(lift,7.28*taper*(1.-smoothstep(1.31,2.07,hot)))
            updraft=lift
            dy=move_toward(dy,(-1.39+lift) if held_jump else -12.,dt*12.3)
        else:
            dy-=dt*(16.6 if dy>0. and held_jump else 19.3)
    else: time_off=0.
    p=paths.move(p,steering*dt,not grounded)
    if manual_pose:manual_pose=pivot.input(dt,body,steering,wish,incoming,stick.length_squared()>.008,(p-old)/dt,not grounded,glide)
    elif pivot.busy:pivot.reset()
    if not manual_pose and steering.length_squared()>.021:
        var target=atan2(steering.x,steering.z)
        var turn=minf(1.,1.-exp(-dt*(10. if do_glide else 19.)))
        body.rotation.y=lerp_angle(body.rotation.y,target,turn)
    var ground=paths.support(p)
    p.y+=dy*dt
    if p.y<-.083 or (p.y<.055 and ground<-.066) or absf(p.x)>45. or (absf(p.z)>45. and (p.z<99. or p.z>134.)):
        # A wave puts her back on the last dry footing. Cargo stays with her.
        p=safe
        p.y=land.floor_y(p.x,p.z)
        ground=p.y
        dy=0.
        velocity=Vector3.ZERO
        splash=true
        do_glide=false
        glide=.0
        grounded=true
        time_off=0.
        cancel()
    elif (grounded and p.y-ground<.249) or (p.y<=ground and dy<=.0):
        if not grounded:
            landing_speed=absf(dy)
            dipped=time_off>.19
        p.y=ground
        dy=.0
        grounded=true
        do_glide=false
        glide=move_toward(glide,.0,dt*19.)
    else:
        grounded=false
    if grounded and ground>.25 and not paths.inside(p.x,p.z,.265) and absf(ground-land.floor_y(p.x,p.z))<.25:
        safety_time+=dt
        if safety_time>.17:
            safe=p
            safety_time=0.
    clearance=maxf(.0,p.y-ground)
    body.position=p
