extends "res://tests/speed.gd"
## Map connected components after live stalls have claimed their footprints.
## Movement on the diagonals requires a free path round either side, so
## cardinal edges suffice. Count even a single cut-off patch by the jetty.
const DIR=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
var bad=0
var tests=0
var grid
var cell
func check(ok,label):
    tests+=1
    if ok:return
    bad+=1
    if bad<20:printerr("FAIL ",label)
func components():
    var paths=g.nav
    var visited={}
    var areas=[]
    var cells=[]
    for i in range(grid.region.position.y,grid.region.end.y):
        for j in range(grid.region.position.x,grid.region.end.x):
            var id=Vector2i(j,i)
            if not grid.is_point_solid(id):cells.append(id)
    for k in cells:
        if visited.has(k):continue
        var group=[]
        var stack=[k]
        visited[k]=true
        while stack:
            var q=stack.pop_back()
            group.append(Vector2(q)*cell)
            for d in DIR:
                var neighbour=q+d
                if visited.has(neighbour) or not grid.is_in_boundsv(neighbour) or grid.is_point_solid(neighbour):continue
                visited[neighbour]=true
                stack.append(neighbour)
        areas.append(group)
    areas.sort_custom(func(a,b):return a.size()>b.size())
    print(cells.size()," path tiles • ",areas.size()," areas • main ",areas[0].size()," islet ",areas[1].size())
    check(areas.size()==2,"town and islet only")
    check(areas[0].size()>15200 and areas[1].size()>1130,"land coverage")
    print(paths.ledges.size()," isolated ledges")
    for k in paths.ledges:
        var p=Vector2(k)*cell
        check(p.y>90. or p.y<26. or absf(p.x-3.2)>4.,"missing dock tile "+str(p))
    for group in areas.slice(2):
        if "trace" in args:print("Cut ",group.size()," ",group.slice(0,8))
        for pos in group:
            if pos.y>26. and pos.y<39. and absf(pos.x-3.2)<4.:
                check(false,"disconnected dock "+str(pos))
    var total=0
    for k in cells:
        if k.y*cell<30. or absf(k.x*cell-3.2)>3.2 or k.y*cell>38.:continue
        var p=g.land.at(k.x*cell,k.y*cell)
        var steps=paths.route(p,g.town.landmarks.quay)
        check(steps.size()>0,"can reach town "+str(p))
        total+=1
    print(total," departures from jetty")
func start():
    args=OS.get_cmdline_user_args()
    g=Game.new()
    g.no_input=true
    g.benchmark=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    await process_frame
    grid=g.nav.grid
    cell=g.nav.CELL
    components()
    print("Footway ",tests," checks ",bad," failed")
    g.sound.stop_all()
    await create_timer(.23).timeout
    quit(1 if bad else 0)
