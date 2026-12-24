extends SceneTree
## Exercise both abrupt and continuous turns. Sample the actual follow
## camera over real approach paths, including the roofs and thermal columns.
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
const Traveler=preload("res://actors/traveler.gd")
const Lens=preload("res://world/lens.gd")
var land=Land.new()
var town=Town.new()
var nav=Paths.new()
var h=Traveler.new()
var c=Lens.new()
var dt=1./30.
var failed=0
var total=0
var route=""
var t=.0
var peak={}
var high={}
var stop=false
var debug=false
var samples=[]
func _initialize():
    call_deferred("run")
func test(ok,why):
    total+=1
    if not ok:
        if failed<9:printerr("FAIL ",route," ",why," at ",t," ",h.body.position)
        failed+=1
func note(key,k):
    if absf(k)>peak.get(key,-INF):
        peak[key]=absf(k)
        high[key]="%s t%.3f at (%.2f,%.2f) "%[route,t,h.body.position.x,h.body.position.z]
func measure(controls=Vector2.ZERO,glide=false,turn=.0):
    var from=c.cam.transform
    var before=c.clear_radius
    var view=c.cam.fov
    h.tick(dt,controls,c.yaw,true,glide)
    if turn!=.0:c.drift(turn*dt,.0)
    c.tick(dt)
    t+=dt
    var now=c.cam.transform
    var direction=from.basis.z.angle_to(now.basis.z)/dt
    var speed=now.origin.distance_to(from.origin)/dt
    var dolly=(c.clear_radius-before)/dt
    var zoom=(c.cam.fov-view)/dt
    var axis=h.body.position+Vector3.UP-now.origin
    var front=-now.basis.z.dot(axis.normalized())
    note("speed",speed)
    note("dolly",dolly)
    note("spin",direction)
    note("zoom",zoom)
    note("error",rad_to_deg(acos(clampf(front,-1.,1.))))
    if absf(dolly)>5. or direction>2.87 or absf(zoom)>37.:samples.append([t,dolly,direction,zoom])
    test(front>.893,"centre")
    test(c.cam.position.is_finite() and c.cam.position.y>land.floor_y(c.cam.position.x,c.cam.position.z),"no sinks")
    test(c.aperture>=.0 and c.aperture<=1.001,"wall factor")
    if debug and total%3==0:print("%.2f %.2f (%.2f,%.2f) r%.2f spin%.2f zoom%.2f fov%.2f"%[t,h.actual_speed,h.body.position.x,h.body.position.z,c.clear_radius,direction,zoom,c.cam.fov])
func reset(angle,at):
    t=.0
    h.warp(at,angle+PI)
    c.pursuit(.0,angle)
    c.can_drift=not stop
func totals(group):
    test(samples.is_empty(),group+" abrupt changes "+str(samples.size()))
    test(peak.speed<13.4,group+" camera speed")
    print(group," ",peak," ",samples.size()," quick frames")
    for key in peak:print("  ",key," ",high[key])
    peak.clear()
    high.clear()
    samples.clear()
func run():
    var flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
    stop="reduced" in flags
    debug="report" in flags
    root.add_child(land)
    land.add_child(town)
    land.setup(false)
    town.setup(land,false)
    nav.setup(town)
    h.setup(town,land,nav,false)
    h.body.set_script(preload("res://actors/performer.gd"))
    c.setup(land,h,nav)
    c.stop_motion=stop
    var places=town.landmarks
    var legs=["home","dock","source","mill","apricot1","apricot0","apricot2","table","oven","counter","dock","bell","light","tower","home"]
    reset(PI,places.home)
    for i in range(1,legs.size()):
        route=legs[i-1]+" to "+legs[i]
        t=.0
        test(h.go(places[legs[i]],4.39),"path")
        while h.moving_to and t<26.:measure()
        test(h.arrived and not h.invalid,"arrival")
        for j in ceili(.6/dt):measure()
    totals("walk")
    for id in ["counter","mill","oven","home","light","bell","tower","apricot1"]:
        route=id+" orbit"
        reset(.0,places[id])
        c.can_drift=false
        for j in ceili(5.7/dt):measure(Vector2.ZERO,false,2.346)
    totals("orbit")
    for j in 3:
        route="glide "+str(j)
        var air=h.UPDRAFTS[j]
        reset([2.749,1.516,-1.422][j],land.at(air.x,air.z))
        c.can_drift=false
        h.jump()
        for k in ceili(3.85/dt):
            measure(Vector2.UP if t>1.57 else Vector2.ZERO,true)
    totals("flight")
    print("Framing: ",total," checks, ",failed," errors")
    quit(1 if failed else 0)
