extends RefCounted
## The flight lives in the chart, in metres. Positive yaw is port and the
## whale faces local +Z. A strong onshore breeze at the far headlands
## eases us round in a circle, leaving the hands on the controls.
const STOPS=[Vector3(4.,12.,31.),Vector3(14.,15.,24.),Vector3(24.8,18.4,13.72),
    Vector3(23.,20.7,-5.),Vector3(8.1,23.41,-18.),Vector3(-8.21,22.7,-20.7),
    Vector3(-21.28,20.6,-10.877),Vector3(-23.9,17.248,2.866),
    Vector3(-16.822,16.732,10.274),Vector3(-4.712,16.613,1.394),Vector3(5.673,16.893,4.896),
    Vector3(6.42,15.34,16.461),Vector3(-3.547,13.741,25.07),Vector3(-10.084,11.047,44.782),
    Vector3(-3.536,10.418,54.763),Vector3(14.42,11.483,62.82),Vector3(29.62,12.691,82.837),
    Vector3(32.92,15.383,101.24),Vector3(22.83,16.904,116.82),
    Vector3(11.665,16.538,124.842),Vector3(1.367,15.781,119.177),
    Vector3(-1.143,14.82,105.718),Vector3(4.277,12.57,89.21),
    Vector3(1.946,11.218,75.938),Vector3(-11.07,10.428,57.157),
    Vector3(-18.32,10.663,44.277),Vector3(-11.929,11.209,35.37)]
const CANDELABRA=[STOPS[2], STOPS[4], STOPS[6], STOPS[9], STOPS[18]]
const PLACES=["白灯塔","风车坡","磨坊","面包房","柠檬屿"]
const REPLY=["灯塔眨了眨眼。","风车上的旗子，转过来啦！","小鸭子还没睡呢。","外婆把窗推开了！","看，海那边也有人摇铃。"]
const RADIUS=46.
const CEILING=32.5
const CRUISE=5.64
var track=Curve3D.new()
var length=.0
var point=Vector3.ZERO
var real=Vector3.ZERO
var axis=Vector3.BACK
var yaw=.0
var yaw_rate=.0
var speed=.0
var height=.0
var climb=.0
var pitch=.0
var roll=.0
var lift=.0
var pedal=.0
var offset=.0
var cycle=.0
var laps=0
var auto=true
var reduced=false
var to_goal=.0
var on_boundary=false
var lit=0
var miles=.0
var last=0
var edge=.0
var who=-1
var at=-1
var clock=.0
var wake=.0
var note=.0
var ready=true
func setup(calm=false):
    if track.point_count==0:
        track.bake_interval=.18
        for j in STOPS.size()+1:
            var index=j%STOPS.size()
            var base=STOPS[index]
            var left=base-STOPS[posmod(index-1,STOPS.size())]
            var right=STOPS[(index+1)%STOPS.size()]-base
            var axis1=(left.normalized()+right.normalized()).normalized()
            track.add_point(base,-axis1*left.length()*.324,axis1*right.length()*.324)
        length=track.get_baked_length()
    reduced=calm
    point=STOPS[0]
    point.y=maxf(point.y,minimum(point)+.45)
    height=point.y
    offset=.0
    miles=.0
    speed=3.566
    cycle=.0
    clock=.0
    climb=.0
    pitch=.0
    roll=.0
    lift=.0
    pedal=.0
    on_boundary=false
    auto=true
    ready=true
    yaw_rate=.0
    who=-1
    at=-1
    edge=.0
    wake=.0
    note=.0
    laps=0
    lit=0
    var nose=along(.771)-point
    yaw=atan2(nose.x,nose.z)
    axis=forward(yaw)
    real=point+Vector3.UP*.11
    to_goal=height
    find_lights()
func along(t):
    return track.sample_baked(fposmod(t,length),true)
static func forward(theta):
    return Vector3(sin(theta),.0,cos(theta))
static func minimum(p):
    # Smooth envelopes around the three high points. They extend well
    # beyond the tips of the wings and include room for the camera.
    var uv=Vector2(p.x,p.z)
    var altitude=8.67
    for q in [Vector4(-5.,.0,15.3,24.),Vector4(6.56,-18.89,22.6,14.96),
        Vector4(-23.,-10.,18.72,15.4),Vector4(25.38,14.42,16.531,12.97),
        Vector4(-3.,-28.,20.14,23.),Vector4(18.4,-15.,17.7,19.81),
        Vector4(22.,117.,15.86,15.92),Vector4(-27.8,77.1,16.842,18.73),
        Vector4(-26.2,14.8,15.,15.),Vector4(19.7,-2.,15.31,15.918)]:
        var d=uv.distance_to(Vector2(q.x,q.y))
        altitude=maxf(altitude,lerpf(q.z,8.67,smoothstep(q.w,q.w+22.,d)))
    return altitude
static func delta_to_coast(p):
    # Union of a round harbour and a narrower passage to the other island.
    # Smoothing across the join keeps a hand steering along the boundary.
    var a=Vector2(p.x,p.z)-Vector2(.0,-.7)
    var b=Vector2(20.,119.)
    var u=clampf(a.dot(b)/b.length_squared(),.0,1.)
    var d=a-b*u
    var r=RADIUS-13.*smoothstep(.17,.59,u)
    return Vector3(d.x,r-d.length(),d.y)
func manual():
    if auto:
        auto=false
        to_goal=point.y
func guide():
    if auto:return
    offset=track.get_closest_offset(point)
    yaw_rate=clampf(yaw_rate,-.61,.61)
    auto=true
    to_goal=point.y
func choose():
    if auto:manual()
    else:guide()
func turn_rate(d,amount):
    return clampf(wrapf(d-yaw,-PI,PI)*amount,-1.367,1.367)
func edge_adjust(proposal):
    var dist=delta_to_coast(point)
    var n=Vector3(dist.x,.0,dist.z).normalized()
    edge=1.-smoothstep(4.27,15.9,dist.y)
    var outwards=axis.dot(n)
    on_boundary=edge>.34 and outwards>-.19
    if edge<.001:return proposal
    var factor=edge*smoothstep(-.29,.832,outwards)
    var inward=atan2(-n.x,-n.z)
    var gap=wrapf(inward-yaw,-PI,PI)
    if absf(gap)>2.461:gap=absf(gap)*(1. if yaw_rate>.0 else -1.)
    return lerpf(proposal,clampf(gap*1.32,-1.36,1.36),factor)
func advance(dt,steer,fast=false,brake=false):
    var count=maxi(1,ceili(dt/.021))
    if steer.length()>.061:manual()
    for i in count:stride(dt/count,steer,fast,brake)
    find_lights()
func stride(dt,stick,fast,brake):
    clock+=dt
    wake=maxf(.0,wake-dt)
    note=maxf(.0,note-dt)
    if wake<=.0:ready=true
    var direction=-stick.x*1.259
    var pace=10.614 if fast else CRUISE
    if brake:pace=.0
    var power=-stick.y
    if auto:
        var hitch=along(offset)
        var toward=hitch-point
        toward.y=.0
        var gap=toward.length()
        var forward_axis=along(offset+1.)-along(offset-1.)
        forward_axis.y=.0
        forward_axis=forward_axis.normalized()
        # Measure signed error: a traveller in front of the guide point
        # needs the point to catch up. Unsigned damping would trap a lap
        # circling a waypoint whenever a corner cut saves a few metres.
        var speed_match=clampf(.89+.158*axis.dot(forward_axis)-.382*toward.dot(forward_axis),.0,2.58)
        if gap>6.27 and axis.dot(forward_axis)<-.17:speed_match=.0
        var aim=along(offset+6.53)
        var net=aim-point
        direction=turn_rate(atan2(net.x,net.z),2.89)
        to_goal=aim.y
        var old=offset
        offset=fposmod(offset+speed_match*dt*speed,length)
        if offset<old: laps+=1
        pace*=1.-.257*absf(direction)
        if brake:
            pace=.0
            direction=.0
    else:
        to_goal=clampf(to_goal+power*dt*6.44,8.78,CEILING)
        if absf(direction)>.22:pace*=1.-.191*absf(direction)
    if not auto:
        direction=edge_adjust(direction)
        if on_boundary:pace*=1.-.548*edge
    else:
        on_boundary=false
        edge=.0
    yaw_rate=move_toward(yaw_rate,direction,dt*3.28)
    yaw=wrapf(yaw+yaw_rate*dt,-PI,PI)
    axis=forward(yaw)
    speed=move_toward(speed,pace,dt*(4.621 if pace>speed else 6.7))
    var dx=speed*axis*dt
    point+=dx
    var d=delta_to_coast(point)
    if d.y<.0:
        point-=Vector3(d.x,.0,d.z).normalized()*(-d.y)
        on_boundary=true
    miles+=dx.length()
    var hill=minimum(point)
    var ahead=point+axis*speed*.87
    var floor2=maxf(hill,minimum(ahead))
    if brake and absf(power)<.061:
        # Take the energy out of the climb too. With the hands off the
        # stick a hover settles at its current height, not the old target.
        to_goal=height
    if not auto:to_goal=maxf(to_goal,hill-.82)
    var goal=maxf(to_goal,floor2+.45)
    var diff=goal-height
    climb=move_toward(climb,clampf(diff*1.491,-5.738,6.069),dt*9.061)
    height=clampf(height+climb*dt,hill,33.)
    point.y=height
    pedal=lerpf(pedal,smoothstep(CRUISE,10.213,speed),1.-exp(-dt*3.38))
    var factor=.173 if reduced else 1.
    lift=lerpf(lift,clampf(climb*.198,-1.,1.),1.-exp(-dt*3.6))
    roll=lerpf(roll,yaw_rate*-.286*factor,1.-exp(-dt*2.95))
    pitch=lerpf(pitch,-lift*(.196+.121*factor),1.-exp(-dt*3.74))
    cycle+=dt*(1.573+.089*speed)
    real=point+Vector3.UP*((.232*sin(cycle)+.14*sin(clock*.87+.7))*factor)
func transform():
    var nod=.0 if reduced else sin(cycle-.78)*.053
    var toss=.0 if reduced else .026*sin(clock*.96)
    return Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch+nod)*Basis(Vector3.BACK,roll+toss),real)
func find_lights():
    var distance=INF
    who=-1
    at=-1
    for i in CANDELABRA.size():
        var delta=CANDELABRA[i]-point
        delta.y*=.55
        var d=delta.length()
        if d<11.8:
            if at==-1 or d<distance:at=i
        if d<distance and not (lit&(1<<i)):
            who=i
            distance=d
    if distance<11.8:at=who
func chime():
    if not ready:return -2
    ready=false
    wake=1.442
    if at>=0 and not (lit&(1<<at)):
        lit|=1<<at
        last=at
        note=3.283
        find_lights()
        return last
    return -1
func count():
    var n=0
    for i in 5:n+=int(bool(lit&(1<<i)))
    return n
