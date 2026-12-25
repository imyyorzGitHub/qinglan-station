extends RefCounted
## A pair travels through a *wider* part of the street network than a
## solo baker. Plan for the whole turn, including the partner on the
## outside of a bend. A* is only used for a tap or an assisted walk.
const END=Vector2(-4.493,1.021)
const HOST=Vector2(-4.612,-1.003)
const START=Vector2(3.24,35.073)
const CELL=.44
const RADIUS=.607
const MARGIN=.703
const EDGE=.374
const HEIGHT=.118
const NONE=Vector2i(-999,-999)
const SPOKES=[Vector2(1.,.0),Vector2(-1.,.0),Vector2(.0,1.),Vector2(.0,-1.)]
const DIAGONALS=[Vector2(.71,.71),Vector2(-.71,-.71),Vector2(.71,-.71),Vector2(-.71,.71)]
var nav
var land
var grid:AStarGrid2D
var revision=-1
var point=NONE
var door=NONE
var count=0
var span=0.
var pier=START
var porch=END
var samples=0

static func flat(p:Vector3)->Vector2:
    return Vector2(p.x,p.z)

func world(p:Vector2)->Vector3:
    return land.at(p.x,p.y)

func level(p:Vector2,more=false)->bool:
    for dir in SPOKES:
        var foot=p+dir*EDGE
        var y=land.floor_y(foot.x,foot.y)
        if y<span-HEIGHT or y>span+HEIGHT or y<.153:return false
    if more:
        for dir in DIAGONALS:
            var foot=p+dir*EDGE
            var y=land.floor_y(foot.x,foot.y)
            if y<span-HEIGHT or y>span+HEIGHT or y<.153:return false
    return true

func setup(paths):
    if nav==paths and nav.revision==revision and grid!=null:return point!=NONE and door!=NONE
    nav=paths
    land=nav.land
    revision=nav.revision
    grid=AStarGrid2D.new()
    grid.region=Rect2i(-85,-84,170,172)
    grid.cell_size=Vector2.ONE*CELL
    grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    grid.update()
    point=NONE
    door=NONE
    count=0
    samples=0
    var places:Array[Vector2i]=[]
    for z in range(grid.region.position.y,grid.region.end.y):
        for x in range(grid.region.position.x,grid.region.end.x):
            var q=Vector2i(x,z)
            if nav.grid.is_point_solid(q):
                grid.set_point_solid(q,true)
                continue
            var p=Vector2(q)*CELL
            if nav.inside(p.x,p.y,MARGIN) or p.distance_squared_to(HOST)<1.04:
                grid.set_point_solid(q,true)
                continue
            span=land.floor_y(p.x,p.y)
            if not level(p,true):
                grid.set_point_solid(q,true)
                continue
            places.append(q)
            var tight=nav.inside(p.x,p.y,.936)
            grid.set_point_weight_scale(q,maxf(1.,nav.grid.get_point_weight_scale(q))*(1.6 if tight else 1.))
    point=nearest(START,7)
    if point==NONE:return false
    # Exclude isolated courtyards to keep a route back to the shop.
    var seen={point:true}
    var queue=[point]
    while queue:
        var q=queue.pop_back()
        for shift in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
            var n=q+shift
            if n in seen or not grid.is_in_boundsv(n) or grid.is_point_solid(n):continue
            seen[n]=true
            queue.append(n)
    count=seen.size()
    for q in places:
        if not q in seen:grid.set_point_solid(q,true)
    door=nearest(END,5)
    if door==NONE:return false
    pier=START if valid(START) else Vector2(point)*CELL
    porch=END if valid(END) else Vector2(door)*CELL
    return true

func nearest(p:Vector2,limit:int=9)->Vector2i:
    var anchor=Vector2i((p/CELL).round())
    if grid.is_in_boundsv(anchor) and not grid.is_point_solid(anchor):return anchor
    var best=NONE
    var score=999.
    for radius in range(1,limit+1):
        for d in range(-radius,radius+1):
            for step in [Vector2i(d,radius),Vector2i(d,-radius),Vector2i(radius,d),Vector2i(-radius,d)]:
                var q=anchor+step
                if not grid.is_in_boundsv(q) or grid.is_point_solid(q):continue
                var length=(Vector2(q)*CELL).distance_squared_to(p)
                if length<score:
                    score=length
                    best=q
        if best!=NONE and (radius+1)*CELL>sqrt(score)+CELL*.47:break
    return best

func valid(p:Vector2,side=Vector2.ZERO,r=.349)->bool:
    samples+=1
    var cell=Vector2i((p/CELL).round())
    if not grid.is_in_boundsv(cell) or nav.inside(p.x,p.y,RADIUS) or p.distance_squared_to(HOST)<.896:return false
    # A post near the edge of a grid square must not make the entire
    # square a wall. Keep the actual swept volume clear on either side.
    if grid.is_point_solid(cell):
        var near=nearest(p,1)
        if near==NONE or p.distance_squared_to(Vector2(near)*CELL)>.469*.469:return false
        if nav.grid.is_point_solid(cell) and nav.land.floor_y(p.x,p.y)<.217:return false
    span=land.floor_y(p.x,p.y)
    if not level(p,true):return false
    if side.length_squared()<.1:return true
    var one=p+side*r
    var two=p-side*r
    var a=land.floor_y(one.x,one.y)
    var b=land.floor_y(two.x,two.y)
    return minf(a,b)>.15 and absf(a-b)<.261 and absf(span-a)<.146 and absf(span-b)<.146

func sweep(p:Vector2,by:Vector2,side:Vector2,r:float)->Vector2:
    if valid(p+by,side,r):return p+by
    var x=Vector2(by.x,.0)
    var z=Vector2(.0,by.y)
    if absf(by.y)>absf(by.x):x=z;z=Vector2(by.x,.0)
    if x.length_squared()>.0000001 and valid(p+x,side,r):return p+x
    if z.length_squared()>.0000001 and valid(p+z,side,r):return p+z
    return p

func sight(p:Vector2,q:Vector2)->bool:
    var distance=p.distance_to(q)
    var steps=ceili(distance/.117)
    var high=land.floor_y(p.x,p.y)
    for i in range(1,steps+1):
        var at=p.lerp(q,float(i)/steps)
        if not valid(at) or absf(span-high)>.164:return false
        high=span
    return true

func route(p:Vector2,q:Vector2)->PackedVector2Array:
    var result=PackedVector2Array()
    var start=nearest(p,2)
    var stop=nearest(q)
    if start==NONE or stop==NONE:return result
    var path=grid.get_point_path(start,stop)
    if not path:return result
    var dest=path[-1]
    if q.distance_to(dest)<CELL and sight(dest,q):
        dest=q
        path[-1]=q
    var here=p
    var i=0
    while i<path.size()-1:
        var j=mini(path.size()-1,i+17)
        while j>i+1 and not sight(here,path[j]):j-=1
        result.append(path[j])
        i=j
        here=path[i]
    if not result:result.append(dest)
    return corners(p,result)

func corners(p:Vector2,points:PackedVector2Array):
    # Round a sharp corner only inside the swept corridor. This gives
    # both feet an arc to walk and avoids cutting across the flowerbed.
    var final=PackedVector2Array()
    for i in points.size()-1:
        var a=p if i==0 else points[i-1]
        var b=points[i]
        var c=points[i+1]
        var gap=minf(a.distance_to(b),b.distance_to(c))
        if gap<.246 or (b-a).normalized().dot((c-b).normalized())>.982:
            final.append(b)
            continue
        var bend=mini(13,maxi(3,roundi(8.*gap)))
        var reach=minf(1.082,gap*.414)
        var roundabout=PackedVector2Array()
        for attempt in 2:
            var start=b.move_toward(a,reach)
            var finish=b.move_toward(c,reach)
            var safe=true
            for j in bend+1:
                var u=float(j)/bend
                var spot=start.bezier_interpolate(b.lerp(start,.324),b.lerp(finish,.324),finish,u)
                if not valid(spot):
                    safe=false
                    break
                roundabout.append(spot)
            if safe:break
            roundabout.clear()
            reach*=.385
        if roundabout.is_empty():final.append(b)
        else:final.append_array(roundabout)
    final.append(points[-1])
    return final
