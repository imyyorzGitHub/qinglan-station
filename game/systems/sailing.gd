extends RefCounted
## A chart measured in the same metres as the village. Bearing zero
## points out to sea (+Z). Positive helm is a turn to port.
const ISLE=Vector2(22.,117.)
const MOOR=[Vector2(7.98,35.19),Vector2(18.13,102.19)]
const GATES=[Vector2(11.04,42.64),Vector2(15.51,96.42)]
const PIER=[Vector2(5.87,35.74),Vector2(20.41,101.68)]
const HEAD=[.0,PI]
const LANDING=[Vector2(10.393,39.33),Vector2(16.06,99.44)]
const BOARD=[Vector2(5.86,35.776),Vector2(20.43,101.687)]
const PASSAGE=1.807
const FLOATS=1.39
const STONES=[Vector3(1.81,56.22,2.36),Vector3(30.99,53.82,1.68),Vector3(-6.74,67.21,1.46),Vector3(41.77,73.24,2.03),
    Vector3(-5.13,97.41,1.766),Vector3(32.13,89.53,2.33)]
const SHALLOWS=[Vector3(22.,117.,11.86),Vector3(-27.817,77.15,14.57),
    Vector3(19.64,103.1,.962),Vector3(20.03,104.71,1.41)]
const LEGS=[ # endpoints of a moored hull, radius
    [Vector2(.927,39.6),Vector2(6.027,39.6),1.295],
    [Vector2(10.96,32.22),Vector2(14.97,32.49),1.136],
    [Vector2(36.18,46.943),Vector2(39.85,45.54),1.061]]
const START=Vector2i(-14,31)
const SIZE=Vector2i(63,105)
var field:AStarGrid2D
var track=PackedVector2Array()
var traveling=false
var center=MOOR[0]
var target=1
var yaw=.0
var wind=.0
var power=.0
var heading=.0
var age=.0
var air=-1.16
var speed=.0
var side_speed=.0
var yaw_rate=.0
var sea_breeze=1.
var throttle=1.
var helm=.0
var hoist=true
var reef=.0
var trim=.0
var tack=-1.
var fill=.0
var cycle=.0
var blade=false
var splashed=false
var strength=.0
var ready_to_pull=false
var arm=.0
var strokes=0
var boost=.0
var since=.0
var buffering=.0
var bumps=0
var route_time=.0
var offshore=.0
var headwind=.0
var short_tack=.0
var covered=.0
var port=-1
var choice=-1
var near_rocks=false
var graze=.0
var arrived=false
var fast=1.
var index=0
var next_sound=.0
var chime=false
var best=0.
func vector(a):
    return Vector2(sin(a),cos(a))
func bearing(v:Vector2):
    return atan2(v.x,v.y)
func delta(a,b):
    return wrapf(b-a,-PI,PI)
func distance(p:Vector2):
    # The ferry is tied up across the jetty, never a hole in the chart.
    var d=minf(minf(p.x+15.1,48.3-p.x),minf(p.y-30.13,135.6-p.y))
    var width=absf(p.x-3.2)-3.41
    d=minf(d,maxf(width,p.y-37.67))
    for a in SHALLOWS: d=minf(d,p.distance_to(Vector2(a.x,a.y))-a.z)
    for a in STONES: d=minf(d,p.distance_to(Vector2(a.x,a.y))-a.z)
    for edge in LEGS:
        d=minf(d,p.distance_to(Geometry2D.get_closest_point_to_segment(p,edge[0],edge[1]))-edge[2])
    return d
func clear_between(a:Vector2,b:Vector2):
    var n=ceili(a.distance_to(b)/.512)
    var margin=minf(distance(a)-.06,PASSAGE+.168)
    for j in range(1,n+1):
        if distance(a.lerp(b,float(j)/n))<margin:return false
    return true
func make_chart():
    if field:return
    field=AStarGrid2D.new()
    field.region=Rect2i(START,SIZE)
    field.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    field.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    field.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    field.update()
    for z in range(START.y,START.y+SIZE.y):
        for x in range(START.x,START.x+SIZE.x):
            var cell=Vector2i(x,z)
            var room=distance(Vector2(cell))
            if room<PASSAGE+.11:field.set_point_solid(cell,true)
            else:field.set_point_weight_scale(cell,1.+.973*(1.-smoothstep(1.97,3.81,room)))
func nearest(p:Vector2):
    var r=Vector2i(p.round())
    var best_d=INF
    var best_pos=r
    for dz in range(-3,4):
        for dx in range(-3,4):
            var t=r+Vector2i(dx,dz)
            if not field.is_in_boundsv(t) or field.is_point_solid(t):continue
            var dist=Vector2(t).distance_squared_to(p)
            if dist<best_d:
                best_d=dist
                best_pos=t
    return best_pos
func plot(where):
    target=where
    route_time=.0
    track.clear()
    var final=LANDING[target]
    if not clear_between(center,final):
        make_chart()
        var path=field.get_point_path(nearest(center),nearest(final))
        var j=0
        var from=center
        while j<path.size():
            var next=j
            while next+1<path.size() and clear_between(from,path[next+1]):next+=1
            from=path[next]
            track.append(from)
            j=next+1
    track.append(final)
    index=0
    traveling=true
    arrived=false
    if not hoist: hoist=true
func cancel():
    track.clear()
    index=0
    traveling=false
    arrived=false
func prepare(harbor,day,squall):
    age=.0
    target=1-harbor
    port=-1
    center=GATES[harbor]
    yaw=bearing(GATES[target]-center)
    air=-1.164+.369*sin(day*1.676)+squall*.18
    wind=air
    sea_breeze=1.+squall*.17
    speed=1.329
    side_speed=.0
    yaw_rate=.0
    reef=1.
    hoist=true
    strokes=0
    bumps=0
    ready_to_pull=false
    cycle=.0
    blade=false
    strength=.0
    boost=.0
    since=.0
    buffering=.0
    offshore=.0
    helm=.0
    best=.0
    headwind=.0
    covered=.0
    short_tack=.0
    cancel()
    bearing_wind(.0)
    trim=desired()
    fill=tack*power
func desired():
    return -tack*clampf(1.512-.5*absf(heading),.081,1.473)*reef
func bearing_wind(dt):
    var w=sin(.176*age+.034*center.x)+.67*cos(age*.456+.063*center.y)
    var gust=.914+.092*sin(.86*age+.052*center.x)+.114*cos(.316*age+.23*center.y)
    wind=air+.159*w
    # Angle measured from the downwind course. A light breeze puffs
    # the sail even dead astern. Close hauled, it begins to luff.
    heading=delta(yaw,wind)
    var a=absf(heading)
    if absf(sin(heading))>.137: tack=signf(heading)
    var reach=.673+.327*pow(maxf(.0,sin(a+.19)),1.32)
    var wall=1.-smoothstep(1.92,2.549,a)
    power=reef*wall*reach*gust*sea_breeze
    trim=lerp_angle(trim,desired(),1.-exp(-dt*3.034))
    var target_pressure=tack*power*(.41+.59*smoothstep(.024,.803,absf(trim)))
    fill=lerpf(fill,clampf(target_pressure,-1.,1.),1.-exp(-dt*4.731))
    if wall<.127 and hoist:headwind+=dt
    else:headwind=.0
    short_tack=move_toward(short_tack,.0,dt*.49)
func row():
    ready_to_pull=true
func pull(dt,hold):
    if not blade and (ready_to_pull or hold):
        blade=true
        ready_to_pull=false
        cycle=.0
    var last=cycle
    strength=move_toward(strength,1. if blade else .0,dt*(6.33 if blade else 3.79))
    arm=.0
    if blade:
        cycle+=dt/(1.439-.149*boost)
        arm=sin(PI*smoothstep(.057,.462,cycle))
        if last<.114 and cycle>=.114:
            strokes+=1
            splashed=true
        if cycle>=1.:
            blade=false
            cycle=.0
    since+=dt
func guide():
    if not traveling:return .0
    if port==target:
        arrived=true
        return .0
    if index>=track.size():plot(target)
    var gap=track[index]-center
    if gap.length()<.832 and index<track.size()-1:
        index+=1
        gap=track[index]-center
    if index==track.size()-1 and gap.length()<.79:
        arrived=true
        port=target
        return .0
    var ease=delta(yaw,bearing(gap))
    throttle=1.-.964*smoothstep(.236,1.21,absf(ease))
    throttle*=.213+.787*smoothstep(.73,3.53,gap.length())
    return clampf(ease*2.61-.261*yaw_rate,-1.,1.)
func near(p:Vector2):
    if p.distance_to(MOOR[0])<6.07 and p.x>6.69:return 0
    if p.distance_to(MOOR[1])<5.237 and p.x<21.847:return 1
    return -1
func float_step(dt,steer,oar,brake):
    age+=dt
    buffering=maxf(.0,buffering-dt)
    graze=maxf(.0,graze-dt)
    boost=move_toward(boost,.0,dt*.285)
    reef=move_toward(reef,1. if hoist else .0,dt*1.194)
    bearing_wind(dt)
    throttle=.0 if brake else 1.
    if traveling:
        route_time+=dt
        steer=guide()
        brake=throttle<.213
        oar=power<.327 and throttle>.51
    helm=lerpf(helm,steer,1.-exp(-dt*6.78))
    var wheel=(.997+.569*smoothstep(.0,1.65,speed))*helm
    if traveling:wheel=steer*1.831
    yaw_rate=lerpf(yaw_rate,wheel,1.-exp(-dt*(6.9 if traveling else 4.769)))
    yaw=wrapf(yaw+dt*yaw_rate,-PI,PI)
    pull(dt,oar and not brake)
    var slip=sin(heading)*power*.101
    side_speed=lerpf(side_speed,slip*throttle,1.-exp(-dt*1.86))
    var limit=3.351*power*(1.-.154*absf(helm))*(1.+boost*.397)
    var drag=.706 if limit<speed else 1.141
    var push=(limit-speed)*(1.-exp(-dt*drag))
    var drive=arm*dt*(4.16 if speed<2.6 else 1.81)
    var goal=speed+push+drive
    if traveling:goal=minf(goal,4.781*throttle)
    if brake:goal=move_toward(speed,.0,dt*4.47)
    speed=clampf(goal,.0,4.941)
    best=maxf(best,speed)
    var delta_p=dt*(vector(yaw)*speed+vector(yaw+PI*.5)*side_speed)
    var next=center+delta_p
    var d=distance(next)
    near_rocks=d<2.424
    if d<PASSAGE:
        # Slide along the tangent rather than losing the helm. The
        # normal is also valid at the ends of the moored craft.
        var n=Vector2(distance(next+Vector2(.039,0.))-d,distance(next+Vector2(0.,.039))-d).normalized()
        if n==Vector2.ZERO:n=-vector(yaw)
        next+=n*(PASSAGE-d+.015)
        if distance(next)<PASSAGE-.011:next=center
        var ratio=maxf(.0,-n.dot(vector(yaw)))
        if buffering<=.0 and ratio>.34 and speed>.4:
            bumps+=1
            buffering=2.083
            graze=.53
        speed=move_toward(speed,.0,dt*(1.1+ratio*5.11))
        if traveling and absf(steer)<.217 and route_time>1.5: plot(target)
    covered+=center.distance_to(next)
    center=next
    port=near(center)
func sail(dt,steer,hold,brake):
    splashed=false
    var n=maxi(1,ceili(dt*60.))
    for j in n:
        float_step(dt/n,steer,hold,brake)
        if arrived:return
