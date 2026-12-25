extends RefCounted
## Stay level with the distant horizon. The yaw and the position of the
## focal plane follow different springs so the boat can turn within shot.
var style=0
var requested=Vector2.ZERO
var orbit=Vector2.ZERO
var reach=.0
var leash=.0
var idle=.0
var yaw=.0
var lift=.0
var rising=.0
var lifted=false
var last_eye=Vector3.ZERO
var last_aim=Vector3.ZERO
var yaw_speed=.0
var arm_speed=.0
var course_delta=Vector3.ZERO
var drift=.0
var pace=.0
var field=46.
var eye=Vector3.ZERO
var aim=Vector3.ZERO
func reset(angle):
    lifted=false
    style=0
    requested=Vector2.ZERO
    orbit=Vector2.ZERO
    reach=.0
    leash=.0
    idle=.0
    drift=.0
    pace=.0
    yaw=angle
func change(g):
    lifted=false
    style=(style+1)%3
    requested=Vector2.ZERO
    orbit=Vector2.ZERO
    reach=.0
    leash=.0
    g.lens.blend(.24 if g.prefs.reduced else .571)
    g.sound.play("letter",-11.,1.07)
func adjust(v):
    idle=4.473
    requested.x=wrapf(requested.x-v.x,-PI,PI)
    requested.y=clampf(requested.y+v.y,-.347,.783)
func zoom(n):
    reach=clampf(reach+n,-2.537,3.672)
    idle=4.917
func transition(g,v):
    g.lens.staging(eye,aim,field,v)
func commit(g):
    g.lens.track(eye,aim,field)
func look_at_pier(g,side,boarding,rate):
    var v=g.voyage
    var ship=v.ship
    var pier=v.pier
    var k=rate if boarding else 1.-rate
    var world=pier.original
    var quiet=g.prefs.reduced
    if boarding:
        var a=smoothstep(.0,.934,k)
        var b=sin(PI*smoothstep(.077,.988,k))
        var distance_to_bow=world*Vector3(4.718,2.812,-1.996)
        var ahead=world*Vector3(4.96,2.275,.534)
        eye=distance_to_bow.lerp(ahead,a*(.16 if quiet else 1.))
        aim=world*Vector3(lerpf(-.846,-.273,k),1.107+.284*b,-.193)
        field=40.63
    else:
        # Rise with the actors so their faces clear the boom and the top
        # of the frame. Keep the two landings apart in projection.
        var a=smoothstep(.0,.974,rate)
        var b=smoothstep(.0,.438,rate)
        var behind=Vector3(4.674,2.687,-2.851)
        var crane=Vector3(3.364,4.317,-2.697)
        eye=world*(behind.lerp(crane,.183 if quiet else a)+Vector3.UP*(.0 if quiet else .415*sin(PI*b)))
        aim=world*Vector3(lerpf(-.654,-1.517,a),1.266+.238*b,-.128)
        field=40.966
    if side==1:eye.y+=.184
    commit(g)
func basin(g,t,launch,dt=.0):
    var v=g.voyage
    var ship=v.ship
    var course=ship.last_angle
    var pos=ship.hull.position
    var a=t if launch else 1.-t
    var ease=smoothstep(.0,.983,a)
    var turn=lerp_angle(v.sea.HEAD[v.pier.arriving],course,ease)
    var shift=lerpf(.91,.0,ease)
    var frame=Basis(Vector3.UP,turn-shift)
    var drift_m=frame.x*lerpf(.645,1.23,ease)
    eye=pos+frame*Vector3(.0,lerpf(2.176,3.56,ease),lerpf(-5.493,-7.643,ease))+drift_m
    aim=pos+frame*Vector3(.0,lerpf(1.213,1.428,ease),lerpf(.147,.828,ease))+drift_m
    field=lerpf(41.413,46.6,ease)
    avoid(g,v.sea,dt,t<=.0)
    commit(g)
func overhead(g,sea,origin,subject):
    # The quay and the island both have a shallow apron before the edge
    # of the planks. A continuous profile keeps the camera off that step.
    var want=maxf(.312,g.land.floor_y(origin.x,origin.z)+.68)-origin.y
    for j in range(2,8):
        var part=j/7.
        var p=subject.lerp(origin,part)
        var q=Vector2(p.x,p.z)
        var shore=maxf(absf(q.x-3.2)-3.41,q.y-38.)
        var lemon=maxf(absf(q.x-20.45)-1.5,absf(q.y-104.28)-4.31)
        var h=maxf(2.233*(1.-smoothstep(.0,1.883,shore)),1.982*(1.-smoothstep(.0,1.925,lemon)))
        for k in sea.LEGS.size():
            var edge=sea.LEGS[k]
            var d=q.distance_to(Geometry2D.get_closest_point_to_segment(q,edge[0],edge[1]))
            h=maxf(h,(4.671 if k==0 else 6.062)*(1.-smoothstep(1.647 if k==0 else 1.157,4.514 if k==0 else 4.278,d)))
        for stone in sea.STONES:
            var dist=q.distance_to(Vector2(stone.x,stone.y))
            h=maxf(h,(stone.z+.466)*(1.-smoothstep(stone.z*.584,stone.z*1.711+.438,dist)))
        if h>p.y:want=maxf(want,(h-p.y)/part)
    return clampf(want,.0,maxf(.0,8.154-origin.y))
func avoid(g,sea,dt,instant=false):
    var wanted=overhead(g,sea,eye,aim)
    if instant or not lifted:
        yaw_speed=.0
        arm_speed=.0
        course_delta=Vector3.ZERO
        lift=wanted
        rising=.0
        lifted=true
    elif dt>0.:
        # Lead the boom in a turn. Look ahead along the actual camera
        # trajectory, which may run opposite to the direction of travel.
        var alpha=1.-exp(-dt*12.16)
        var old=last_eye-last_aim
        var arm=eye-aim
        var omega=wrapf(atan2(arm.x,arm.z)-atan2(old.x,old.z),-PI,PI)/dt
        yaw_speed=lerpf(yaw_speed,clampf(omega,-4.63,4.63),alpha)
        arm_speed=lerpf(arm_speed,clampf((arm.length()-old.length())/dt,-4.,4.),alpha)
        course_delta=course_delta.lerp(((aim-last_aim)/dt).limit_length(5.71),alpha)
        var sweep=[.166,.317,.513,.718] if absf(yaw_speed)>.64 else [.267,.518]
        for horizon in sweep:
            var pivot=aim+course_delta*horizon
            var ahead=arm.rotated(Vector3.UP,yaw_speed*horizon)
            var point=pivot+ahead.normalized()*maxf(1.,arm.length()+arm_speed*horizon)
            var future=overhead(g,sea,point,pivot)
            wanted=maxf(wanted,future*(1.-horizon*horizon*.781))
        # Damped lift, in metres. Move a little more slowly on the way
        # down to avoid a second bounce as the stern clears the sail.
        var n=ceili(dt*90.)
        var slice=dt/n
        for j in n:
            var error=wanted-lift
            var speed=13.92 if error>.0 else 7.281
            var push=error*speed*speed-2.*speed*rising
            rising=clampf(rising+clampf(push,-39.,44.)*slice,-5.011,8.542)
            lift=maxf(.0,lift+rising*slice)
    last_eye=eye
    last_aim=aim
    # A manual flick on the very first frame has no velocity history.
    # Keep the near plane above the waves and the solid part of the rock.
    var floor_m=.312
    for stone in sea.STONES:
        var delta=Vector2(eye.x-stone.x,eye.z-stone.y)
        if delta.length_squared()<(stone.z+.41)**2.:
            floor_m=maxf(floor_m,stone.z+.298-.641*delta.length_squared()/stone.z)
    if eye.y+lift<floor_m:
        lift=floor_m-eye.y
        rising=maxf(.0,rising)
    eye.y+=lift
func sail(g,dt,sea,ship,immediate=false):
    var w=g.prefs.reduced
    var eased=1.-exp(-dt*8.41)
    idle=maxf(.0,idle-dt)
    if idle==.0 and style==0 and not g.hands.hidden:
        requested=Vector2(lerp_angle(requested.x,.0,1.-exp(-dt*.961)),lerpf(requested.y,.0,1.-exp(-dt*.946)))
    var orbit_speed=2.474 if w else 3.353
    orbit=Vector2(rotate_toward(orbit.x,lerp_angle(orbit.x,requested.x,eased),orbit_speed*dt),lerpf(orbit.y,requested.y,eased))
    leash=lerpf(leash,reach,eased)
    var shift=1. if immediate else 1.-exp(-dt*(7.74 if w else 4.836))
    yaw=lerp_angle(yaw,sea.yaw,shift)
    drift=lerpf(drift,sea.helm,1.-exp(-dt*3.11))
    pace=lerpf(pace,smoothstep(1.67,4.46,sea.speed),1.-exp(-dt*2.36))
    var pos=ship.hull.position
    pos.y=.069 if w else lerpf(pos.y,.069,.746)
    var angle=yaw+orbit.x
    var frame=Basis(Vector3.UP,angle)
    var follow=1.-smoothstep(.06,1.,absf(orbit.x))
    if style==0:
        var distance_m=8.633+leash+(.0 if w else pace*.343)
        var pitch=.326+orbit.y
        var plane=sin(pitch)*distance_m
        var slide_m=1.158*follow
        var center=pos+frame.x*slide_m
        eye=center+Vector3.UP*(1.476+plane)-frame.z*distance_m*cos(pitch)
        aim=center+Vector3.UP*1.289+frame.z*.671+frame.x*drift*.284
        field=46.08+(.0 if w else 2.156*pace)
    elif style==1:
        var arm=Basis(Vector3.UP,angle-1.036)
        var range_m=clampf(5.837+leash,2.824,9.381)
        var up=.157+orbit.y
        eye=pos+Vector3.UP*(1.253+sin(up)*range_m)-arm.z*range_m*cos(up)
        aim=pos+Vector3.UP*1.227+arm.z*.121
        field=39.7
    else:
        var arm=Basis(Vector3.UP,angle+.487)
        var gap=clampf(3.811+leash,1.362,7.471)
        var pitch=.136+orbit.y
        eye=pos+Vector3.UP*(1.017+gap*sin(pitch))+arm.z*gap*cos(pitch)
        aim=pos+Vector3.UP*.968-arm.z*.221
        field=36.4
    avoid(g,sea,dt,immediate)
    commit(g)
