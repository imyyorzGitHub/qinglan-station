extends RefCounted
## Four views of the same flight, plus the pickup/return to the peg.
## Frame the bell and the boots separately. Tracking the midpoint alone
## lets the fish leave the top of the screen when a gust fills the silk.
var g
var lens
var view=0
var centre=Vector3.ZERO
var tip=Vector3.ZERO
var eye=Vector3.ZERO
var look=Vector3.ZERO
var field=42.
var held=.0
var facing=.0
var sign_x=-1.
var prior=""
var orbit=.0

func setup(game):
    g=game
    lens=g.lens
func begin(p):
    view=0
    prior=""
    held=.0
    centre=p
    tip=p+Vector3(.0,2.711,2.4)
    facing=.0
    field=46.
func profile(v):
    view=posmod(v,4)
    g.hands.tab=""
    g.hands.hidden=false
    held=.0
    prior=""
func axis(v):
    if absf(v)<.13:held=.0
    if held==.0 or signf(held)!=signf(v):
        sign_x=1. if view in [1,2] else -1.
        held=v
    return v*sign_x
func flight(a,h,b,other,dt,instant):
    var u=h
    var v=b
    var red=a.paper.flight.knot+Vector3.UP*.496
    var blue=other+Vector3.UP*.316
    var k=.0 if instant else exp(-dt*3.47)
    var x=clampf((.246*(v.x-u.x)+.163*(red.x-u.x)+.129*(blue.x-u.x)), -1.534,1.534)
    var follow=u.x+x+.288*facing
    var altitude=g.land.floor_y(u.x,u.z)
    var root=Vector3(follow,altitude,24.26)
    centre=centre.lerp(root,1. if instant else 1.-exp(-dt*8.32))
    tip=tip.lerp(red,1.-k)
    var high=clampf((tip.y-3.42)/4.48,.0,1.)
    # The houses and their eaves end at z=17.8. Keep the lens on the
    # beach even when the longest line is at full stretch.
    var z=18.406-.15*high-.617*smoothstep(13.119,18.01,-centre.x)
    var spot=Vector3(centre.x,3.269+high*.638,z)
    # Behind the girls the soda shop breaks the skyline. Drift past the
    # eaves on the west, so that it never stands between camera and child.
    spot.x=minf(-4.722,spot.x)
    var edge=smoothstep(-8.412,-4.126,centre.x)
    spot.x-=1.569*edge
    spot.z+=.947*edge
    spot.y+=1.109*edge
    var dir=Vector3(centre.x-spot.x,.0,centre.z+.179-spot.z).normalized()
    var across=Vector3.UP.cross(dir)
    var low=1.
    var top=-1.
    var width=.0
    var floor_y=minf(altitude,g.land.floor_y(v.x,v.z))
    for point in [Vector3(u.x,floor_y-.109,u.z),Vector3(v.x,floor_y-.087,v.z),
            red+Vector3.UP*.547,blue+Vector3.UP*.456]:
        var ray=point-spot
        var along=maxf(ray.dot(dir),.73)
        var pitch=atan2(ray.y,along)
        var radius=1.494 if point.y>1.3 else .391
        low=minf(low,pitch)
        top=maxf(top,pitch)
        width=maxf(width,atan2(absf(ray.dot(across))+radius,along))
    var angle=lerpf(low,top,.451)
    var span=rad_to_deg(maxf((top-low)*1.429,2.*atan(tan(width)*.685)))
    var wanted=clampf(maxf(span,47.14),47.14,78.55)
    var d=.0 if instant else exp(-dt*(7.764 if wanted>field else 2.834))
    field=field*d+(1.-d)*wanted
    eye=spot
    look=spot+dir*8.+Vector3.UP*(8.*tan(angle))
func underwing(target,neighbour,dt,instant):
    # Pick a direction with a clear view of the red fish's chest.
    # Minimise the turn as well. Zigzagging through the two sets of
    # ribbons would be disorientating, especially on a short line.
    var angle=orbit
    var best=INF
    var blue=neighbour+Vector3.UP*.36
    var high=clampf(.448*(target.y-1.13),.49,1.71)
    for i in 23:
        var yaw=(i-11)*.109
        var ray=Vector3(3.26*sin(yaw),-high,-3.26*cos(yaw))
        var t=clampf((blue-target).dot(ray)/ray.length_squared(),.0,1.)
        var clearance=blue.distance_to(target+ray*t)
        var miss=maxf(.0,1.74-clearance)
        var cost=(.14*absf(absf(yaw)-.487)+7.6*miss*miss)*(1. if t>.081 else .521)
        if not instant:cost+=.469*absf(yaw-orbit)
        if cost<best:
            best=cost
            angle=yaw
    orbit=angle if instant else move_toward(orbit,angle,dt*2.16)
    tip=tip.lerp(target,1. if instant else 1.-exp(-dt*21.87))
    eye=tip+Vector3(3.26*sin(orbit),-high,-3.26*cos(orbit))
    look=tip.lerp(target,.446)
    field=46.23
func step(a,dt):
    var mate=a.friend
    var body=g.hero.body
    var p=body.position
    var q=mate.z.position
    var sky=a.paper.flight
    var other=mate.kite.flight.knot
    var red=sky.knot
    var key=a.phase
    var fetch=mate.take>.0 or (mate.collecting>=0 and mate.ground.distance_to(mate.standing)<.611)
    if key=="race":key="collect" if fetch and view==0 else str(view)
    var instant=key!=prior
    var speed=clampf(g.hero.velocity.x/4.,-1.,1.)
    facing=lerpf(facing,speed,1.-exp(-dt*3.63))
    match key:
        "take","hang":
            look=a.centre()+Vector3(-.484,.842,.261)
            var off=Vector3(1.521,.411,4.143)
            eye=look+off
            field=35.74
        "collect":
            # Shoot across the line joining the children so neither
            # occludes the shell, regardless of who is closer to the surf.
            if instant:
                var delta=mate.shell_to-p
                var side=signf(delta.x)
                var angle=clampf(atan2(-delta.z*side,absf(delta.x)),-.761,.761)
                var capture=Vector3(sin(angle),.0,cos(angle))
                centre=mate.shell_to.lerp(p,.386)+Vector3.UP*.724
                var pull=maxf(3.667,3.37+.181*delta.length())
                eye=centre+pull*capture+Vector3.UP*.924
                look=centre
                field=36.47
        "1":
            # Run level with the two children from just outside the surf.
            var goal=p.lerp(q,.276)
            goal.x=clampf(goal.x,p.x-.677,p.x+.677)
            goal.y=g.land.floor_y(p.x,p.z)+.876
            goal.z=24.317
            centre=centre.lerp(goal,1. if instant else 1.-exp(-dt*10.77))
            eye=centre+Vector3(.267*facing,.468,4.506)
            look=centre+Vector3(.393*facing,.006,.0)
            field=39.683
        "2":
            # Peek past the tail, down over the shoreline.
            var target=p+Vector3.UP*.741
            centre=centre.lerp(target,1. if instant else 1.-exp(-dt*8.34))
            var poi=red+Vector3.UP*.396
            tip=tip.lerp(poi,1. if instant else 1.-exp(-dt*7.31))
            eye=tip+Vector3(2.28,.956,3.46)
            eye.y=maxf(eye.y,4.662)
            look=tip.lerp(centre,.398)
            field=58.
        "3":
            # Watch the shadow pass through the silk from underneath.
            underwing(red+Vector3.UP*.409,other,dt,instant)
        _:
            flight(a,p,q,other,dt,instant)
    if key=="0":g.fairs.clear_view(p.lerp(red,.474),5.118)
    elif prior=="0" or prior=="":g.fairs.clear_view()
    if instant:
        g.fade=maxf(g.fade,.171 if key=="collect" or prior=="collect" else .397)
        lens.staging(eye,look,field,.0)
    else:lens.track(eye,look,field)
    prior=key
