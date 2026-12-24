extends SceneTree
## Trace the routes where one might actually tread in a puddle. Check
## that we are on exposed, relatively level ground, away from bridges.
const Game=preload("res://main.gd")
var g
func _initialize(): call_deferred("run")
func test(x,z):
    var p=g.land.at(x,z)
    var steep=.0
    for k in 9:
        var u=Vector2.from_angle(TAU*k/9.)*.94
        steep=maxf(steep,absf(g.land.height(x+u.x,z+u.y)-p.y))
    var good=g.nav.navigable(p,.53)
    print("%6.2f %6.2f   ground %.2f  grade %.2f path %.1f  %s"%[x,z,p.y,steep,g.land.road(x,z),"ok" if good else "edge"])
func visit(a,b):
    var p=g.town.landmarks[a]
    var route=g.nav.route(p,g.town.landmarks[b])
    print("Road ",a,"->",b)
    for q in route:
        var n=maxi(1,roundi(p.distance_to(q)/1.63))
        for i in n:
            var spot=p.lerp(q,i/float(n))
            test(spot.x,spot.z)
        p=q
func run():
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    print("spots ",g.town.landmarks)
    visit("home","mill")
    visit("mill","apricot1")
    visit("apricot0","apricot2")
    visit("apricot2","table")
    visit("table","dock")
    visit("counter","light")
    visit("home","tower")
    visit("mill","source")
    print("stand")
    for x in [-22.,-21.,-20.38,-19.5]:
        for z in [-6.3,-5.7,-5.1]: test(x,z)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.324).timeout
    quit()
