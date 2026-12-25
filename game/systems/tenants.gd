extends RefCounted
## One open shell can serve three crabs, provided each moves into the
## next size up. Coordinates here are metres on the patch of sand seen
## by the player. Body positions and shells stay distinct while turning.
const NEST=[Vector2(-.744,.167),Vector2(-.261,.226),Vector2(.281,.241)]
const PORCH=[Vector2(-.264,.175),Vector2(.225,.217),Vector2(.735,.21)]
const BEACH=[Vector2(-.704,-.22),Vector2(-.31,-.235),Vector2(.141,-.258),Vector2(.643,-.278)]
const RADIUS=[.141,.176,.218]
const BOUNDS=Vector2(.942,.431)
var points=[]
var angles=[]
var reached=0
var actor=-1
var stage="idle"
var t=.0
var goal=Vector2.ZERO
var shade=Vector2.ZERO
var focus=Vector2.ZERO
var shade_on=false
var station=Vector2.ZERO
var gaze=.0
var velocity=.0
var take=.0
var wrong=0
var quiet=.0
var drift=.0
func reset(number):
    reached=clampi(int(number),0,3)
    points=NEST.duplicate()
    angles=[.31,.061,-.251]
    for i in 3:
        if i>=3-reached:
            points[i]=PORCH[i]
            angles[i]=.1-.18*i
    actor=-1
    shade=Vector2(-.563,.427)
    goal=shade
    shade_on=false
    focus=Vector2.ZERO
    t=.0
    velocity=.0
    stage="finished" if reached==3 else "idle"
    wrong=0
    take=.0
    quiet=.0
    drift=.0
func space():
    return BEACH[3-reached]
func eligible(i):
    return i>=0 and i<3-reached
func available():
    return stage in ["idle","curious","follow"]
func affected(p,free=true):
    var score=1.
    var who=-1
    for i in 3:
        if free and not eligible(i):continue
        var delta=p-(points[i]+Vector2(.0,.036))
        var d=delta.length()/(RADIUS[i]+.084)
        if d<score:
            score=d
            who=i
    return who
func go(next):
    stage=next
    t=.0
    quiet=.0
func choose(i):
    if not available() or not eligible(i):return
    if actor==i:
        invite()
        return
    if actor!=-1:return
    actor=i
    velocity=.0
    shade_on=true
    goal=points[i]
    take=.0
    go("curious")
func invite():
    if actor<0 or not available():return
    station=BEACH[2-reached]
    goal=space()
    velocity=.0
    go("along")
func steer(p):
    shade_on=true
    goal=p.clamp(-BOUNDS,BOUNDS)
    quiet=.0
    if stage=="idle":drift=0.
    if not available():return
    if actor>=0 and goal.distance_to(space())<.218:invite()
func touch(p):
    if not available():return
    if actor<0:
        var i=affected(p)
        if i>=0:
            choose(i)
            return
    steer(p)
func next():
    if not available():return
    if actor>=0:
        invite()
        return
    var i=affected(shade)
    if i<0:
        var dist=INF
        for j in 3-reached:
            var d=points[j].distance_squared_to(shade)
            if d<dist:
                i=j
                dist=d
    if i>=0:choose(i)
func release():
    if actor<0 or not available():return
    returning()
func returning():
    var here=points[actor]
    station=Vector2(NEST[actor].x,-.272)
    # In its own gap a crab can back up directly. A curious crab who
    # followed the shade round a neighbour must first retrace the clear
    # strip by the water, then turn inland into its original gap.
    if absf(here.x-station.x)<.163:
        go("rest")
    elif here.y>-.238:go("shorewards")
    else:go("retreat")
func any_distance():
    var d=INF
    for i in 3:
        for j in i:d=minf(d,points[i].distance_to(points[j])-RADIUS[i]-RADIUS[j])
    return d
func angle_to(i,d):
    return atan2(d.x,d.y) if d.length_squared()>.00001 else angles[i]
func rotate(dt,angle):
    angles[actor]=lerp_angle(angles[actor],angle,1.-exp(-dt*12.61))
func walk(delta,where,auto=true):
    var p=points[actor]
    var d=where-p
    var length=d.length()
    var desired=minf(.803 if auto else .743,length*7.411+.092)
    var steps=ceili(minf(.131,delta)/.01667)
    var dt=delta/maxi(steps,1)
    if length>.025:rotate(delta,angle_to(actor,d))
    for j in steps:
        velocity=move_toward(velocity,desired,dt*3.946)
        p=p.move_toward(where,velocity*dt)
        for i in 3:
            if i==actor:continue
            var dist=RADIUS[i]+RADIUS[actor]+.017
            var away=p-points[i]
            if away.length()<dist:
                if away.length_squared()<.00001:away=Vector2.UP
                p=points[i]+away.normalized()*dist
        p=p.clamp(-BOUNDS,BOUNDS)
    points[actor]=p
    return p.distance_to(where)<.008
func settle():
    actor=-1
    velocity=.0
    goal=Vector2(-.719,.413)
    shade_on=false
    go("idle" if reached<3 else "finished")
func tick(dt):
    quiet+=dt
    t+=dt
    if stage=="finished":
        shade_on=false
        return
    if shade_on:shade=shade.move_toward(goal,dt*2.631)
    match stage:
        "idle":
            if shade_on:
                var i=affected(shade)
                if i>=0:
                    drift+=dt
                    if drift>=.131:
                        var p=goal
                        choose(i)
                        if p.distance_to(points[i])>.122:steer(p)
                else:drift=.0
        "curious":
            if t>.217 and (shade.distance_to(points[actor])<.326 or t>.447):go("follow")
        "follow":
            var aim=shade
            if shade.distance_to(space())<.238:
                invite()
                return
            if aim.distance_to(points[actor])>.033:walk(dt,aim,false)
            else:velocity=.0
        "along":
            var via=Vector2(points[actor].x,station.y)
            if points[actor].y<=station.y+.027 or walk(dt,via):
                station=BEACH[2-reached]
                go("approach")
        "approach":
            if walk(dt,station):
                velocity=.0
                go("inspect")
        "inspect":
            rotate(dt,angle_to(actor,space()-points[actor]))
            if t>.881:
                if actor+1==3-reached:
                    focus=points[actor]
                    gaze=angles[actor]
                    go("change")
                else:
                    wrong+=1
                    go("refuse")
        "change":
            # Let go of the old shell, turn, then back into the larger one.
            take=smoothstep(.165,1.173,t)
            var p=focus.lerp(space(),take)
            p.y+=sin(take*PI)*.063
            points[actor]=p
            angles[actor]=lerpf(gaze,-PI*.5,smoothstep(.322,.986,t))
            if t>1.291:
                points[actor]=space()
                reached+=1
                velocity=.0
                go("welcome")
        "welcome":
            rotate(dt,-.14)
            if t>.619:go("leave")
        "leave":
            goal=PORCH[actor]
            if walk(dt,goal):
                angles[actor]=-.067
                settle()
        "refuse":
            rotate(dt,.013+.343*sin(t*13.612))
            if t>.896:
                goal=NEST[actor]
                returning()
        "shorewards":
            if walk(dt,Vector2(points[actor].x,station.y)):go("retreat")
        "retreat":
            if walk(dt,station):go("rest")
        "rest":
            if walk(dt,NEST[actor]):
                angles[actor]=.091
                settle()
