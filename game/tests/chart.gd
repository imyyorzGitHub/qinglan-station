extends SceneTree
## The boat must make port under power, stopped head to wind, and from
## the lee side of every shoal. This rehearsal needs no rendering.
const Water=preload("res://systems/sailing.gd")
var sea=Water.new()
var dt=1./20.
var count=0
var errors=0
var shortest=120.
var longest=.0
var farthest=.0
var contacts=0
var max_trip=.0
var bad={}
func check(ok,what):
    count+=1
    if not ok:
        errors+=1
        if errors<11:printerr("FAIL ",what)
func transit(at,yaw,port,wind,base=false):
    sea.prepare(1-port,port+1,.0)
    sea.air=wind
    sea.center=at
    sea.yaw=yaw
    sea.speed=.0
    sea.plot(port)
    var start=sea.track.duplicate()
    var limit=169. if not base else 74.
    for k in ceili(limit/dt):
        sea.sail(dt,.0,false,false)
        if sea.arrived:break
    if base:
        print("harbor ",port," seconds %.2f"%sea.age," coverage %.2f"%sea.covered," m strokes ",sea.strokes," wind %.1f"%wind," trace ",start)
        max_trip=maxf(max_trip,sea.age)
    if sea.arrived:
        shortest=minf(shortest,sea.age)
        longest=maxf(longest,sea.age)
        farthest=maxf(farthest,sea.covered)
        if sea.bumps>0: contacts+=1
        count+=1
    else:
        var s="from %s yaw %.3f to %d wind %.3f path %s current %s at %s speed %.2f heading %.3f"%[at,yaw,port,wind,start,sea.track,sea.center,sea.speed,sea.yaw]
        check(false,s)
        var key=Vector2i(sea.center.round())
        bad[key]=bad.get(key,0)+1
func _initialize():
    var args=OS.get_cmdline_user_args()
    var n=28
    for item in args:
        if item.begins_with("sims="):n=int(item.substr(5))
        if item.begins_with("fps="):dt=1./float(item.substr(4))
    sea.prepare(0,1,.0)
    for port in 2:
        for wind in [-1.21,.0,1.64,2.96]:
            transit(sea.GATES[1-port],sea.bearing(sea.GATES[port]-sea.GATES[1-port]),port,wind,true)
    var rng=RandomNumberGenerator.new()
    rng.seed=349118
    for i in n:
        var pt=Vector2(rng.randf_range(-12.,46.29),rng.randf_range(31.,133.72))
        var trials=0
        while sea.distance(pt)<sea.PASSAGE+.013 and trials<95:
            trials+=1
            pt=Vector2(rng.randf_range(-12.,46.),rng.randf_range(32.,133.))
        if trials>=95:continue
        transit(pt,rng.randf_range(-PI,PI),i%2,rng.randf_range(-PI,PI))
    sea.prepare(1,1,.0)
    sea.wind=sea.yaw+PI
    sea.air=sea.wind
    for i in 240:sea.sail(1./30.,.0,false,false)
    check(sea.speed<.06,"luff")
    sea.hoist=false
    sea.row()
    for i in 90:sea.sail(1./30.,.0,false,false)
    check(sea.strokes==1,"single stroke")
    var was=sea.center
    for i in 180:sea.sail(1./30.,.0,true,false)
    check(sea.center.distance_to(was)>5.3,"row into the wind")
    for i in 90:sea.sail(1./30.,.0,false,true)
    check(sea.speed<.013,"brake")
    print("Journeys from %f s to %.2f s, furthest %.1f, contacts %d, crossing %.1f"%[shortest,longest,farthest,contacts,max_trip])
    print("Chart complete ",count," checks, ",errors," errors ",bad)
    quit(1 if errors else 0)
