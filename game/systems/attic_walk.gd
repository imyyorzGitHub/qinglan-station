extends RefCounted
## The furniture footprints include the girl's own radius. Route candidates
## are the corners of those footprints and the start and goal, in room metres.
const AREA=Rect2(-3.585,-1.977,7.535,4.379)
const SOLIDS=[
    Rect2(-4.,-3.,2.115,3.368),     # quilt
    Rect2(-4.08,.686,1.487,1.14),   # sea chest
    Rect2(-1.96,-1.78,1.093,1.109), # Mum
    Rect2(-2.23,-2.9,1.173,1.466),  # lamp
    Rect2(-1.381,-2.832,2.234,1.486),
    Rect2(.924,-2.72,3.66,1.913),   # worktable
    Rect2(1.48,.405,1.41,1.17)]     # basket
const HERE={
    "bed":Vector2(-2.384,.458),
    "album":Vector2(-1.688,-.312),
    "trunk":Vector2(-2.314,1.16),
    "mother":Vector2(-.531,-.816),
    "window":Vector2(-.201,-1.051),
    "signet":Vector2(.318,-.929),
    "station":Vector2(2.31,-.541),
    "shelf":Vector2(3.481,-.526),
    "basket":Vector2(1.466,1.008),
    "door":Vector2(3.712,.833)}
const LOOK={
    "bed":Vector3(-3.12,.673,-.651),
    "album":Vector3(-3.27,2.052,-2.389),
    "trunk":Vector3(-3.32,.514,1.22),
    "mother":Vector3(-1.41,1.411,-1.193),
    "window":Vector3(-.189,1.993,-2.413),
    "signet":Vector3(-.188,.906,-1.613),
    "station":Vector3(2.291,1.296,-1.582),
    "shelf":Vector3(3.414,1.453,-2.409),
    "basket":Vector3(2.12,.654,1.06),
    "door":Vector3(4.241,1.331,.78)}
const RANGE={"signet":.77,"album":.603,"bed":.888,"mother":1.046,"window":.913,"station":1.36,"basket":1.03,"door":1.21,"trunk":1.,"shelf":1.12}
const START=Vector2(.66,1.137)
const D=Vector2(.071,.071)
var corners=[]
var path=[]
var action=""
var velocity=Vector2.ZERO
var facing=.0
var closest=""
var speed=.0
func _init():
    for box in SOLIDS:
        var broad=box.grow(.066)
        for p in [broad.position,broad.end,Vector2(broad.end.x,broad.position.y),Vector2(broad.position.x,broad.end.y)]:
            if can_stand(p): corners.append(p)
func coord(h):
    return Vector2(h.position.x,h.position.z)
func can_stand(v):
    if not AREA.has_point(v): return false
    for box in SOLIDS:
        if box.has_point(v): return false
    return true
func clear_segment(a,b):
    # A line that just clips the corner of the worktable can have
    # clear endpoints and even clear samples every 3 cm. Intersect
    # the two coordinate intervals for the whole segment instead.
    var d=b-a
    for box in SOLIDS:
        var enter=.0
        var leave=1.
        for j in 2:
            if absf(d[j])<.000001:
                if a[j]<box.position[j] or a[j]>=box.end[j]:
                    enter=2.
                    break
            else:
                var u=(box.position[j]-a[j])/d[j]
                var v=(box.end[j]-a[j])/d[j]
                enter=maxf(enter,minf(u,v))
                leave=minf(leave,maxf(u,v))
        if enter<leave:return false
    return true
func route(start,end):
    if not can_stand(end): return []
    if clear_segment(start,end): return [end]
    var coords=[start,end]+corners
    var cost=[]
    var previous=[]
    var seen=[]
    for k in coords.size():
        cost.append(.0 if k==0 else INF)
        previous.append(-1)
        seen.append(false)
    for _round in coords.size():
        var pick=-1
        var distance=INF
        for j in coords.size():
            if not seen[j] and cost[j]<distance:
                distance=cost[j]
                pick=j
        if pick==-1: break
        if pick==1:
            var list=[]
            while pick>0:
                list.push_front(coords[pick])
                pick=previous[pick]
            return list
        seen[pick]=true
        for j in coords.size():
            if seen[j]: continue
            var score=distance+coords[pick].distance_to(coords[j])
            if score>=cost[j] or not clear_segment(coords[pick],coords[j]): continue
            previous[j]=pick
            cost[j]=score
    return []
func stop():
    action=""
    path.clear()
    velocity=Vector2.ZERO
    speed=.0
func go(v,where,key=""):
    path=route(v,where)
    action=key if not path.is_empty() else ""
    velocity=Vector2.ZERO
    return not path.is_empty()
func nearby(p):
    var mincost=INF
    var best=""
    for key in HERE:
        var target=HERE[key]
        var d=p.distance_to(target)
        if key=="basket": d=maxf(.0,p.distance_to(Vector2(2.18,.99))-.66)
        if key=="bed": d=p.distance_to(Vector2(clampf(p.x,-3.35,-2.41),.457))
        if key=="station": d=p.distance_to(Vector2(clampf(p.x,1.416,2.632),-.634))
        if d<RANGE[key] and d<mincost:
            mincost=d
            best=key
    return best
func step(h,stick,dt,run=false):
    var old=coord(h)
    var next=old
    var finish=""
    if stick.length_squared()>.01:
        path.clear()
        action=""
    if path.is_empty():
        velocity=velocity.move_toward(stick*(3.76 if run else 2.304),dt*17.3)
        var vec=velocity*dt
        var count=maxi(1,ceili(vec.length()/.063))
        for i in count:
            var x=next+Vector2(vec.x/count,.0)
            if can_stand(x): next=x
            var y=next+Vector2(.0,vec.y/count)
            if can_stand(y): next=y
    else:
        var gap=path[0]-old
        var pace=move_toward(velocity.length(),minf(2.93,sqrt(29.*gap.length())) if path.size()==1 else 2.93,dt*17.72)
        velocity=gap.normalized()*pace
        next=old.move_toward(path[0],pace*dt)
        if gap.length()<=pace*dt+.001:
            next=path.pop_front()
            if path.is_empty():
                finish=action
                stop()
    if not can_stand(next):
        stop()
        next=old
    h.position=Vector3(next.x,.014,next.y)
    var dx=next-old
    speed=dx.length()/maxf(.0001,dt)
    if speed>.14: facing=atan2(dx.x,dx.y)
    h.rotation.y=lerp_angle(h.rotation.y,facing,1.-exp(-dt*15.49))
    closest=nearby(next)
    return finish
