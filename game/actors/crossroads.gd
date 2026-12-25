extends RefCounted
## Local steering at crossroads. An ordinary route still determines
## which lane and which bridge to take. Only the upcoming stride is
## negotiated, so a planted foot or a place in line can stay still.
const SOFT=.764
const STOP=.628
const LOOK=.744
const SWEEPS=[.14,-.14,.289,-.289,.469,-.469,.713,-.713,.987,-.987,
    1.279,-1.279,1.556,-1.556,1.93,-1.93,2.46,-2.46,PI]
var along=Vector3.ZERO
var turning=Vector3.ZERO
var history=Vector3.INF
var offsets=PackedVector3Array()
var motion=PackedVector3Array()
var clear=PackedFloat32Array()

func track(here:Vector3,step:float):
    var change=here-history
    change.y=.0
    along=Vector3.ZERO
    if step>.0001 and change.is_finite() and change.length_squared()<step*step*10.24:
        along=change/step
    history=here

func watch(c,p,dir:Vector3,pace:float):
    var v=p.actor
    var looking=false
    offsets.clear()
    motion.clear()
    clear.clear()
    for q in c.people.values():
        if q==p or not q.actor.visible:continue
        var other=q.actor.position
        var delta=other-v.position
        if absf(delta.y)>.831:continue
        delta.y=.0
        var sq=delta.length_squared()
        if sq>21.16:continue
        var travel=q.traffic.along
        if not q.pacing() or q.lead>.0:travel=Vector3.ZERO
        var margin=SOFT
        if sq<1. or sq<pow(margin+(pace+travel.length())*LOOK,2.):
            offsets.append(delta)
            motion.append(travel)
            clear.append(minf(margin,sqrt(sq)+.031))
            var front=pace*dir-travel
            var time=clampf(delta.dot(front)/maxf(.00001,front.length_squared()),.0,LOOK)
            var gap=delta-front*time
            if gap.length_squared()<margin*margin and (time>.0 or sq<.436):looking=true
    return looking

func score(plan:Vector3):
    var cost=.0
    for i in offsets.size():
        var relative=plan-motion[i]
        var t=clampf(offsets[i].dot(relative)/maxf(.0001,relative.length_squared()),.0,LOOK)
        var miss=offsets[i]-relative*t
        var sq=miss.length_squared()
        var margin=clear[i]
        if sq>=margin*margin:continue
        var gap=sqrt(sq)
        var accident=maxf(.0,STOP-gap)
        var penalty=(margin-gap)*(margin-gap)*34.+accident*accident*546.
        cost+=penalty*(1.+1.74*(1.-smoothstep(.011,.395,t)))
    return cost

func choose(c,p,aim:Vector3,dt:float):
    var nav=c.nav
    var here=p.actor.position
    var pace=aim.length()
    if pace<.0001 or dt<=.0:return aim
    var dir=aim/pace
    var approaching=watch(c,p,dir,pace)
    if not approaching and nav.navigable(here+aim*dt,.225):
        turning=aim
        return glide(nav,here,aim,dt)
    var best=Vector3.ZERO
    var least=1.18+score(best)
    for speed in [1.,.61]:
        for j in range(-1,SWEEPS.size()):
            var angle=SWEEPS[j] if j>=0 else .0
            var candidate=dir.rotated(Vector3.UP,angle)*(pace*speed)
            var cost=(candidate-aim).length_squared()/(pace*pace)
            if angle<.0:cost+=.076
            cost+=minf(.33,(candidate-turning).length_squared()*.115)
            if cost>=least:continue
            cost+=score(candidate)
            if cost>=least:continue
            if not nav.navigable(here+candidate*dt,.225):continue
            if not nav.navigable(here+candidate*maxf(dt,.181),.256):
                cost+=.591
                if cost>=least:continue
            least=cost
            best=candidate
    turning=best
    return glide(nav,here,best,dt)

# A choice of lane is not an instantaneous change of velocity. Steer
# into it over more than one footfall when there is room. The last
# bit of braking still belongs to the approach to a route vertex.
func glide(nav,at,choice,dt):
    if along.distance_squared_to(choice)<dt*dt*95.:return choice
    var eased=along.move_toward(choice,dt*10.93)
    if not nav.navigable(at+eased*dt,.225):return choice
    for i in offsets.size():
        var diff=eased-motion[i]
        var t=clampf(offsets[i].dot(diff)/maxf(.0001,diff.length_squared()),.0,maxf(.117,dt))
        if (offsets[i]-diff*t).length_squared()<.351:
            if along.dot(choice)<-.34 and offsets[i].length_squared()>.311:
                return Vector3.ZERO
            return choice
    return eased

# A neighbour earlier in this frame may already have taken their
# step. Respect that actual displacement even when they braked a lot
# faster than expected. Project only the closing component of ours.
# The separation along this axis stays positive between frames too.
func stride(c,p,step:Vector3):
    var from=p.actor.position
    var changed=false
    var reach=.597+step.length()
    for q in c.people.values():
        if q==p or not q.actor.visible or q.strolling:continue
        var other=q.actor.position
        if absf(other.y-from.y)>.836:continue
        var relative=q.traffic.history-from
        relative.y=.0
        var at=other-from
        at.y=.0
        if at.length_squared()>reach*reach:continue
        var initial=relative.length()
        if initial<.03:continue
        var axis=relative/initial
        var room=maxf(.0,axis.dot(at)-minf(initial,.583))
        var inward=step.dot(axis)
        if inward<=room:continue
        step-=axis*(inward-room)
        changed=true
    if changed and not c.nav.navigable(from+step,.225):return Vector3.ZERO
    return step

# The short way to the front of the queue can close after a customer
# leaves home. If the next vertex is still blocked after a stride,
# plan around the waiting people. Local steering alone cannot get to
# the far side of a line. Restore only cells that were free beforehand.
var marker=Vector3.INF
var best_distance=INF
var wait=.0

func reset():
    marker=Vector3.INF
    wait=.0

func bypass(c,p,dt):
    var spot=p.actor.position
    var dest=p.path[p.cursor]
    var dist=Vector2(dest.x-spot.x,dest.z-spot.z).length()
    # A knot in the A* polyline isn't a destination. Two neighbours
    # approaching the same corner can see past it before they collide.
    if p.cursor+1<p.path.size() and dist<.816:
        var next=p.path[p.cursor+1]
        if c.nav.clear_line(Vector2(spot.x,spot.z),Vector2(next.x,next.z)):
            p.cursor+=1
            reset()
            return
    if dest!=marker or dist<best_distance-.044:
        wait=.0
        best_distance=dist
        marker=dest
        return
    wait+=dt
    if wait<.412:return
    reset()
    plan(c,p)

func plan(c,p,lining=false):
    if not p.pacing():return
    var spot=p.actor.position
    var nav=c.nav
    var grid=nav.grid
    var cells=[]
    var goal=p.path[-1]
    var here=Vector2(spot.x,spot.z)
    var end=Vector2(goal.x,goal.z)
    var obstacles=[]
    if lining:
        for j in range(p.line+1,c.book.tray.size()-c.book.sold.size()):
            obstacles.append(c.LINE[j])
    for other in c.people.values():
        if p==other or not other.actor.visible:continue
        var at=other.actor.position
        if at.distance_squared_to(spot)>86.:continue
        if lining and other.line>=0:continue
        obstacles.append(Vector2(at.x,at.z))
    for point in obstacles:
        var radius=minf(.849,point.distance_to(end)-.204)
        if radius<.39:continue
        var tile=Vector2i((point/nav.CELL).round())
        for row in range(-2,3):
            for col in range(-2,3):
                var id=tile+Vector2i(col,row)
                if not grid.is_in_boundsv(id) or grid.is_point_solid(id):continue
                var pt=Vector2(id)*nav.CELL
                if pt.distance_squared_to(point)>radius*radius or pt.distance_squared_to(here)<.083:continue
                cells.append(id)
                grid.set_point_solid(id,true)
    var route=nav.route(spot,goal)
    for id in cells:grid.set_point_solid(id,false)
    if not route.is_empty() and route[-1].distance_squared_to(goal)<.163:
        p.path=route
        p.cursor=0
        if route[-1].distance_squared_to(goal)>.001:p.path.append(goal)
