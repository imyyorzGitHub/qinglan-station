extends RefCounted
## The same footprints are used for manual motion, camera probes and paths.
const CELL=.44
const RADIUS=.252
const BINS=4.
const EMPTY=[]
var town
var land
var bins={}
var cam_bins={}
var grid:AStarGrid2D
var ready=false
func setup(village):
    town=village
    land=town.land
    for s in town.obstacles:
        _put(bins,s)
        if s[4]>.75: _put(cam_bins,s)
    grid=AStarGrid2D.new()
    grid.region=Rect2i(-94,-92,189,396)
    grid.cell_size=Vector2.ONE*CELL
    grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    grid.update()
    # Keep empty water solid without asking the terrain about every
    # square metre between the two walkable parts of the world.
    grid.fill_solid_region(Rect2i(-94,92,189,212),true)
    grid.fill_solid_region(Rect2i(16,221,71,81),false)
    var clear: Array[Vector2i]=[]
    for z in range(grid.region.position.y,grid.region.end.y):
        if (z>=92 and z<221) or z>=302:continue
        for x in range(16 if z>=221 else grid.region.position.x,87 if z>=221 else grid.region.end.x):
            var wx=x*CELL
            var wz=z*CELL
            var pos=Vector2i(x,z)
            var fy=land.floor_y(wx,wz)
            # Let boots wade in manual play, but keep neighbours, automatic
            # journeys and the kitten on dry ground around the mill pond.
            var in_pond=fy<3.092 and absf(wx+16.98)<4.38 and absf(wz-7.54)<3.72
            if in_pond or fy<.19 or inside(wx,wz,RADIUS+.064) or (absf(wx+16.55)<1.052 and wz> -16.7 and wz<6.97 and land.deck_height(wx,wz)<-1.):
                grid.set_point_solid(pos,true)
            else:
                var dx=land.floor_y(wx+.25,wz)-land.floor_y(wx-.25,wz)
                var dz=land.floor_y(wx,wz+.25)-land.floor_y(wx,wz-.25)
                if dx*dx+dz*dz>.32 and land.deck_height(wx,wz)<-1.:
                    grid.set_point_solid(pos,true)
                else:
                    var cost=1.49-.47*land.road(wx,wz)+sqrt(dx*dx+dz*dz)*.87
                    grid.set_point_weight_scale(pos,cost)
                    clear.append(pos)
    connected_shores(clear)
    ready=true

# Small ledges can be dry at low tide but separated from the rest of a
# shore by water or a sheer drop. They remain walkable and landable in
# direct control. Never snap a cat, errand or map pin to a dead end.
var ledges:Array[Vector2i]=[]
func connected_shores(clear:Array[Vector2i]):
    ledges.clear()
    # One empty guard row on each side lets the walk visit four neighbours
    # without ever crossing the grid's borders. Diagonal routes also require
    # both adjacent sides to be open.
    var stride=grid.region.size.x+2
    var offset=stride*(1-grid.region.position.y)+1-grid.region.position.x
    var state=PackedByteArray()
    state.resize(stride*(grid.region.size.y+2))
    for p in clear:state[offset+stride*p.y+p.x]=1
    var stack:Array[int]=[]
    for port in [town.landmarks.quay,town.isle.locations.lark]:
        var seed=nearest(port)
        var index=offset+stride*seed.y+seed.x
        if state[index]!=1:continue
        stack.append(index)
        state[index]=2
    var directions:Array[int]=[-1,1,-stride,stride]
    while stack:
        var index:int=stack.pop_back()
        for step in directions:
            var target=index+step
            if state[target]==1:
                state[target]=2
                stack.append(target)
    for p in clear:
        if state[offset+stride*p.y+p.x]==1:
            grid.set_point_solid(p,true)
            ledges.append(p)
func _put(dict,shape):
    var r=maxf(shape[2],shape[3])*1.43+.75
    for z in range(floori((shape[1]-r)/BINS),floori((shape[1]+r)/BINS)+1):
        for x in range(floori((shape[0]-r)/BINS),floori((shape[0]+r)/BINS)+1):
            var k=Vector2i(x,z)
            if not dict.has(k): dict[k]=[]
            dict[k].append(shape)
func inside(x:float,z:float,rad:float=.26)->bool:
    var k=Vector2i(floori(x/BINS),floori(z/BINS))
    for s in bins.get(k,EMPTY):
        var dx=x-s[0]
        var dz=z-s[1]
        if s[7]:
            if dx*dx+dz*dz<(s[2]+rad)*(s[2]+rad): return true
        elif absf(dx*s[5]-dz*s[6])<s[2]+rad and absf(dx*s[6]+dz*s[5])<s[3]+rad:
            return true
    return false
func navigable(p:Vector3,margin=RADIUS)->bool:
    return land.floor_y(p.x,p.z)>.12 and not inside(p.x,p.z,margin)
func nearest(p:Vector3,search=14):
    var id=Vector2i(roundi(p.x/CELL),roundi(p.z/CELL))
    id.x=clampi(id.x,grid.region.position.x,grid.region.end.x-1)
    id.y=clampi(id.y,grid.region.position.y,grid.region.end.y-1)
    if not grid.is_point_solid(id): return id
    var best=999.
    var goal=id
    for r in range(1,search+1):
        for side in [-1,1]:
            for dx in range(-r,r+1):
                for p1 in [id+Vector2i(dx,r*side),id+Vector2i(r*side,dx)]:
                    if not grid.is_in_boundsv(p1) or grid.is_point_solid(p1): continue
                    var d=Vector2(p1).distance_squared_to(Vector2(p.x,p.z)/CELL)
                    if d<best: best=d;goal=p1
        if best<998.: return goal
    return goal
func snap(p:Vector3)->Vector3:
    var id=nearest(p)
    return land.at(id.x*CELL,id.y*CELL)
func route(p:Vector3,goal:Vector3)->PackedVector3Array:
    var start=nearest(p)
    var end=nearest(goal)
    var pts=PackedVector3Array()
    if grid.is_point_solid(start) or grid.is_point_solid(end): return pts
    var raw=grid.get_point_path(start,end)
    if raw.is_empty(): return pts
    var last=Vector2(p.x,p.z)
    var k=0
    while k<raw.size()-1:
        var j=mini(raw.size()-1,k+10)
        while j>k+1 and not clear_line(last,raw[j]): j-=1
        var next=raw[j]
        pts.append(land.at(next.x,next.y))
        last=next
        k=j
    if pts.size()==0: pts.append(land.at(last.x,last.y))
    var sought=Vector2(goal.x,goal.z)
    if last.distance_to(sought)<1.07 and navigable(goal,.288) and clear_line(last,sought):
        pts[pts.size()-1]=land.at(sought.x,sought.y)
    return pts
func clear_line(a:Vector2,b:Vector2)->bool:
    var n=ceili(a.distance_to(b)/.167)
    var prev=land.floor_y(a.x,a.y)
    for j in range(1,n+1):
        var p=a.lerp(b,float(j)/n)
        var fy=land.floor_y(p.x,p.y)
        if fy<.128 or absf(fy-prev)>.242 or inside(p.x,p.y,RADIUS+.043): return false
        prev=fy
        var id=Vector2i((p/CELL).round())
        if not grid.is_in_boundsv(id) or grid.is_point_solid(id): return false
    return true
func tiles(s:Array,x:float,z:float)->float:
    var along=absf((x-s[9][2])*s[5]-(z-s[1])*s[6])
    return s[9][0]-along*s[9][1]+.094*(1.-smoothstep(.078,.22,along))
func rooftop(p:Vector3)->float:
    var k=Vector2i(floori(p.x/BINS),floori(p.z/BINS))
    var cap=-99.
    for s in bins.get(k,EMPTY):
        if s.size()<10: continue
        var x=p.x-s[0]
        var z=p.z-s[1]
        if absf(x*s[5]-z*s[6])>s[2]+.228 or absf(x*s[6]+z*s[5])>s[3]+.216: continue
        var h=tiles(s,p.x,p.z)
        if p.y>=h-.162: cap=maxf(cap,h)
    return cap
func move(p:Vector3,motion:Vector3,flying=false)->Vector3:
    var x=p.x+motion.x
    var z=p.z+motion.z
    var key=Vector2i(floori(x/BINS),floori(z/BINS))
    var radius=RADIUS
    var near=bins.get(key,EMPTY)
    for s in near:
        if s.size()>=10:
            if p.y>=tiles(s,x,z)-.162: continue
        elif p.y>s[8]+s[4]-.052 and s[4]<6.6: continue
        var dx=x-s[0]
        var dz=z-s[1]
        if s[7]:
            var r=s[2]+radius
            var sq=dx*dx+dz*dz
            if sq<r*r:
                var k=r/maxf(.001,sqrt(sq))
                x=s[0]+dx*k
                z=s[1]+dz*k
        else:
            var u=dx*s[5]-dz*s[6]
            var v=dx*s[6]+dz*s[5]
            var w=s[2]+radius
            var h=s[3]+radius
            if absf(u)<w and absf(v)<h:
                if w-absf(u)<h-absf(v):
                    u=w*(1. if u>0. else -1.)
                else: v=h*(1. if v>0. else -1.)
                x=s[0]+u*s[5]+v*s[6]
                z=s[1]-u*s[6]+v*s[5]
    var fy=land.floor_y(x,z)
    var old=land.floor_y(p.x,p.z)
    var step_lim=maxf(.071,motion.length()*1.24)
    var deck=land.deck_height(x,z)
    if not flying and fy<-.055 and absf(town.line.deck(p.x,p.z).x-p.y)<.193:
        var next=town.line.deck(x,z)
        if next.y>=.0: return Vector3(x,p.y,z)
        return p
    if not flying and fy<-.055:
        if land.floor_y(x,p.z)>=-.055: z=p.z
        elif land.floor_y(p.x,z)>=-.055: x=p.x
        else: return p
    if fy>maxf(p.y,old)+step_lim and (deck<0. or fy>p.y+.28):
        if land.floor_y(x,p.z)<=p.y+step_lim: z=p.z
        elif land.floor_y(p.x,z)<=p.y+step_lim: x=p.x
        else: return p
    return Vector3(x,p.y,z)
func support(p:Vector3)->float:
    var h=land.floor_y(p.x,p.z)
    if absf(p.x)>21. or p.z< -21.:
        var top=town.line.deck(p.x,p.z).x
        if p.y>=top-.26: h=maxf(h,top)
    var k=Vector2i(floori(p.x/BINS),floori(p.z/BINS))
    for s in bins.get(k,EMPTY):
        if s.size()>=10:
            var rx=p.x-s[0]
            var rz=p.z-s[1]
            if absf(rx*s[5]-rz*s[6])<=s[2]+.228 and absf(rx*s[6]+rz*s[5])<=s[3]+.216:
                var cap=tiles(s,p.x,p.z)
                if p.y>=cap-.162: h=maxf(h,cap)
            continue
        if s[4]>1.57 or p.y<s[8]+s[4]-.08: continue
        var dx=p.x-s[0]
        var dz=p.z-s[1]
        if absf(dx*s[5]-dz*s[6])<s[2]+RADIUS*.84 and absf(dx*s[6]+dz*s[5])<s[3]+RADIUS*.84:
            h=maxf(h,s[8]+s[4])
    return h
var near_wall=Vector4.ZERO
func face_at(s,q:Vector3):
    # Keep the normal and the jambs of the wall facing the player.
    # The sill and shutters should leave the shot with the wall even
    # when a diagonal view projects them beyond the edge of the lens.
    var across=Vector2(s[5],-s[6])
    var along=Vector2(s[6],s[5])
    var origin=Vector2(s[0],s[1])
    var delta=Vector2(q.x,q.z)-origin
    var u=across.dot(delta)
    var v=along.dot(delta)
    var face=along*signf(v)
    var midpoint=origin+face*s[3]
    var half=face*s[2]
    if absf(u)-s[2]>absf(v)-s[3]:
        face=across*signf(u)
        midpoint=origin+face*s[2]
        half=face*s[3]
    near_wall=Vector4(midpoint.x,midpoint.y,half.x,half.y)

func camera_space(pivot:Vector3,direction:Vector3,wanted:float,follow=false)->float:
    if follow:near_wall=Vector4.ZERO
    var dist=.35
    while dist<wanted:
        var q=pivot+direction*dist
        if q.y<land.floor_y(q.x,q.z)+.23: return maxf(.68,dist-.27)
        var k=Vector2i(floori(q.x/BINS),floori(q.z/BINS))
        for s in cam_bins.get(k,EMPTY):
            if follow and (s[4]<2.53 or minf(s[2],s[3])<.58): continue
            if s.size()>=10:
                if q.y>tiles(s,q.x,q.z)+.232: continue
            elif q.y>s[8]+s[4]+.23: continue
            var x=q.x-s[0]
            var z=q.z-s[1]
            if s[7]:
                if x*x+z*z<(s[2]+.17)*(s[2]+.17): return maxf(.72,dist-.23)
            elif absf(x*s[5]-z*s[6])<s[2]+.19 and absf(x*s[6]+z*s[5])<s[3]+.19:
                if follow and s.size()>=10:face_at(s,q)
                return maxf(.72,dist-.22)
        dist+=.125
    return wanted
func cast_ground(origin:Vector3,direction:Vector3,maximum=72.)->Vector3:
    var p=origin
    var length=.16
    while length<maximum:
        p=origin+direction*length
        if p.y<maxf(.06,land.floor_y(p.x,p.z)):
            length-=.17
            for k in 13:
                p=origin+direction*length
                if p.y<=maxf(.06,land.floor_y(p.x,p.z)): break
                length+=.015
            if land.floor_y(p.x,p.z)<.01: return Vector3.INF
            return land.at(p.x,p.z)
        length+=.172
    return Vector3.INF

# User-built furniture only invalidates a small square of the path grid.
# Revert it to the exact original terrain when its last footprint leaves.
var revision=0
var props=[]
var original={}
func reserve(p:Vector3,half:Vector2,yaw:float,tall:float):
    var shape=[p.x,p.z,half.x,half.y,tall,cos(yaw),sin(yaw),false,p.y]
    _put(bins,shape)
    if tall>1.12: _put(cam_bins,shape)
    var cells=[]
    var rad=half.length()+RADIUS+.22
    for z in range(floori((p.z-rad)/CELL),ceili((p.z+rad)/CELL)+1):
        for x in range(floori((p.x-rad)/CELL),ceili((p.x+rad)/CELL)+1):
            var cell=Vector2i(x,z)
            if not grid.is_in_boundsv(cell): continue
            var dx=x*CELL-p.x
            var dz=z*CELL-p.z
            if absf(dx*shape[5]-dz*shape[6])>half.x+RADIUS+.064: continue
            if absf(dx*shape[6]+dz*shape[5])>half.y+RADIUS+.064: continue
            cells.append(cell)
            if not original.has(cell): original[cell]=[grid.is_point_solid(cell),0]
            original[cell][1]+=1
            grid.set_point_solid(cell,true)
    var stamp=[shape,cells]
    revision+=1
    props.append(stamp)
    return stamp
func release(stamp):
    revision+=1
    props.erase(stamp)
    for dict in [bins,cam_bins]:
        for set_of_items in dict.values(): set_of_items.erase(stamp[0])
    for cell in stamp[1]:
        if not original.has(cell): continue
        original[cell][1]-=1
        if original[cell][1]==0:
            grid.set_point_solid(cell,original[cell][0])
            original.erase(cell)
func preserved(hero:Vector3):
    var p=nearest(hero)
    if grid.is_point_solid(p): return false
    var finish=nearest(town.landmarks.home)
    if p!=finish and grid.get_id_path(p,finish).is_empty(): return false
    for key in town.landmarks:
        if key=="home": continue
        var end=nearest(town.landmarks[key])
        if grid.is_point_solid(end) or grid.get_id_path(end,finish).is_empty(): return false
    return true
