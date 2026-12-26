extends RefCounted
## Bread rounds and optional steering assistance. Unmarked streets stay
## open to the player at all times. Leave space for the front rack to
## sweep through a corner, and slow down *before* reaching the next bend.
const KEYS=["mill","red","windmill","quay","light","blue","shop"]
const SITES=["水磨坊","珊瑚花铺","风车画室","晴岚港","灯塔船坞","蓝屋邮局","面包房"]
const DOORS=[Vector2(-21.966,-5.517),Vector2(11.497,-.486),Vector2(3.067,-15.147),
    Vector2(2.296,27.97),Vector2(22.591,15.075),Vector2(8.686,12.408),Vector2(-.651,3.479)]
const WISH=[Vector2(-20.493,-4.656),Vector2(9.811,.47),Vector2(4.88,-13.534),Vector2(3.387,27.765),
    Vector2(21.444,16.056),Vector2(7.056,12.187),Vector2(-1.787,4.146)]
const SHOP=6
const ZONE=3.66
const BLOCK=Rect2i(-94,-92,189,184)
const DIRS=[Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1),Vector2i(-1,0),Vector2i(1,0),Vector2i(-1,1),Vector2i(0,1),Vector2i(1,1)]
var version=-1
var nav
var land
var road:AStarGrid2D
var pack
var main
var addresses=[]
var places=[]
var target=-1
var waiting=false
var trail=PackedVector3Array()
var origin=Vector3.ZERO
var index=0
var grace=.0
var snag=.0
var detour=0.
var failures=0
var struck=.0
var left=.0
var final=false
var trouble=false
var route_age=.0
var count=0
var last_gap=INF
var weight=.0
var gentle=.0
func setup(paths,physics):
    nav=paths
    pack=physics
    land=nav.land
    version=-1
    addresses.clear()
    places.clear()
    for j in DOORS.size():
        var p=DOORS[j]
        addresses.append(land.at(p.x,p.y))
        var q=WISH[j]
        places.append(land.at(q.x,q.y))
func inner(site):
    if not BLOCK.has_point(site):return false
    return not road.is_point_solid(site)
func build():
    if version==nav.revision:return
    version=nav.revision
    road=AStarGrid2D.new()
    road.region=BLOCK
    road.cell_size=nav.grid.cell_size
    road.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    road.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    road.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    road.update()
    for z in range(-92,92):
        for x in range(-94,95):
            var p=Vector2i(x,z)
            if nav.grid.is_point_solid(p):
                road.fill_solid_region(Rect2i(p-Vector2i.ONE,Vector2i(3,3)).intersection(BLOCK),true)
            else:
                road.set_point_weight_scale(p,nav.grid.get_point_weight_scale(p))
func free_turn(id):
    if not inner(id):return false
    var u=Vector2(id)*nav.CELL
    return not nav.inside(u.x,u.y,.979)
func closest(p):
    var u=Vector2(p.x,p.z)/nav.CELL
    var id=Vector2i(u.round())
    if free_turn(id):return id
    var best=id
    var least=INF
    for range_id in range(1,16):
        for k in range(-range_id,range_id+1):
            for sign in [-1,1]:
                for pt in [Vector2i(k,sign*range_id),Vector2i(sign*range_id,k)]:
                    var q=id+pt
                    if not free_turn(q):continue
                    var gap=u.distance_squared_to(Vector2(q))
                    if gap<least:
                        least=gap
                        best=q
        if least<INF:return best
    return id
func room(p0,p1):
    var a=Vector2(p0.x,p0.z)
    var b=Vector2(p1.x,p1.z)
    var n=maxi(1,ceili(a.distance_to(b)/.185))
    for j in range(1,n+1):
        var p=a.lerp(b,float(j)/n)
        if not inner(Vector2i((p/nav.CELL).round())):return false
    return true
func directions(p,goal):
    build()
    var start=closest(p)
    var end=closest(goal)
    var path=PackedVector3Array()
    if not inner(start) or not inner(end):return path
    var nodes=road.get_point_path(start,end)
    if nodes.size()==0:return path
    var prev=p
    var j=0
    while j<nodes.size():
        var k=mini(j+16,nodes.size()-1)
        var u=land.at(nodes[k].x,nodes[k].y)
        while k>j and not room(prev,u):
            k-=1
            u=land.at(nodes[k].x,nodes[k].y)
        if path.is_empty() or prev.distance_squared_to(u)>.01:path.append(u)
        prev=u
        j=k+1
    return path
func abort():
    target=-1
    waiting=false
    final=false
    trouble=false
    trail.clear()
    index=0
func guide(who):
    abort()
    route_age=.0
    grace=.0
    if who<0 or who>=places.size():return false
    origin=pack.position
    trail=directions(origin,places[who])
    if trail.is_empty():
        trouble=true
        return false
    target=who
    waiting=true
    detour=.0
    if absf(pack.speed)<.195:
        var vec=flat(trail[0]-pack.position)
        for q in trail:
            vec=flat(q-pack.position)
            if vec.length()>=.693:break
        var bend=turn(vec)
        if absf(bend)>2.414 and not swivel(bend):
            var alternate=bend-TAU*signf(bend)
            if swivel(alternate):detour=signf(alternate)
    count=0
    snag=.0
    failures=0
    last_gap=INF
    return true
static func flat(p):return Vector2(p.x,p.z)
func distance(i):
    return flat(pack.position).distance_to(flat(addresses[i]))
func far():
    if index>=trail.size():return .0
    var meters=pack.position.distance_to(trail[index])
    for i in range(index,trail.size()-1):meters+=trail[i].distance_to(trail[i+1])
    return meters
func arrive():
    final=true
    waiting=false
    trail.clear()
    index=0
func turn(v):
    return wrapf(atan2(v.x,v.y)-pack.yaw,-PI,PI)
# A U-turn at the end of the bridge can sweep a wheel into the railing.
# Check the whole bicycle on both arcs before taking the longer one.
func swivel(angle):
    var steps=ceili(absf(angle)*15.)
    for j in range(1,steps+1):
        if not pack.passable(pack.position,pack.yaw+angle*j/steps):return false
    return true
func steering(dt):
    if not waiting:return Vector3.ZERO
    route_age+=dt
    if index>=trail.size():
        arrive()
        return Vector3(.0,.0,1.)
    var point=flat(pack.position)
    var direct=point.distance_to(flat(addresses[target]))
    if direct<=ZONE-.46 and point.distance_to(flat(trail[-1]))<.61:
        if absf(pack.speed)<.38:arrive()
        return Vector3(.0,.0,1.)
    var v=flat(trail[index])-point
    var d=v.length()
    while d<.693 and index+1<trail.size():
        index+=1
        last_gap=INF
        snag=.0
        v=flat(trail[index])-point
        d=v.length()
    if d<.502 and index==trail.size()-1:
        if direct<ZONE:
            if absf(pack.speed)<.38:arrive()
            return Vector3(.0,.0,1.)
        trouble=true
        waiting=false
        return Vector3(.0,.0,1.)
    if d<last_gap-.041:
        last_gap=d
        snag=.0
    else:snag+=dt
    if snag>3.47:
        waiting=false
        trouble=true
        return Vector3(.0,.0,1.)
    var angle=turn(v)
    if detour!=.0:
        if absf(angle)>1.138:return Vector3(.0,detour,1.)
        detour=.0
    var bend=.0
    if index+1<trail.size():
        var ahead=flat(trail[index+1]-trail[index])
        bend=absf(v.angle_to(ahead))
    var gap=d-(.31 if index==trail.size()-1 else .64)
    var near=clampf((.47-bend)*5.,.0,1.)
    var cap=lerpf(.587,4.982,near)
    if index==trail.size()-1:cap=.287
    var limit=clampf(sqrt(maxf(.0,12.91*gap)+cap*cap),.64,5.43)
    limit=minf(limit,lerpf(5.43,.0,smoothstep(.133,1.083,absf(angle))))
    var push=1. if pack.speed<limit-.136 else .33 if pack.speed<limit else .0
    var brake=pack.speed>limit+.021 or limit<.21
    var steering=clampf(angle*(2.014+1.47*smoothstep(.2,3.736,pack.speed)),-1.,1.)
    return Vector3(push,steering,1. if brake else .0)
