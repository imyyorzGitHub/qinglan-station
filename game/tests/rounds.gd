extends SceneTree
const Planner=preload("res://systems/rounds.gd")
var book=preload("res://systems/bakery.gd").new()
var nav=preload("res://world/paths.gd").new()
var land=preload("res://world/land.gd").new()
var town=preload("res://world/town.gd").new()
var checks=0
var failures=0
func _initialize():
    call_deferred("run")
func check(q,why):
    checks+=1
    if not q:
        failures+=1
        push_error(why)
func run():
    root.add_child(land)
    land.add_child(town)
    land.setup(false)
    town.setup(land,false)
    nav.setup(town)
    var p=Planner.new()
    var best=0
    for subset in range(15):
        book.milled=bool(subset&1)
        for i in 3: book.picked[i]=bool(subset&(2<<i))
        if not p.plan(self):
            check(false,"No route for "+str(subset)+"  "+str(p.sites))
            continue
        check(p.candidates==[1,1,2,6,24][p.active.size()],"Route count")
        check(p.order==p.active,"Default order")
        check(absf(p.total-Planner.distance(p.itinerary))<.01,"Length of road")
        for i in p.active:
            check(p.choose(i),"Pick a stop")
            check(p.order.size()==p.active.size(),"Stop count")
        p.reset()
        p.choose(p.active[-1])
        check(p.order[0]==p.active[-1],"Custom first stop")
        var final=p.total
        var general=p.measure(p.active)
        p.recommend()
        check(p.matches() and p.total<=minf(final,general)+.01,"Shortest round trip")
        if subset==0:
            print(p.sites)
            print("Default ",general,", best ",p.best," ",p.minimum," metres")
            print(p.metres)
            for j in p.paths:
                var leg=p.paths[j]
                print("Leg ",j,"  ",leg)
        var saved=p.total
        p.reset()
        check(p.total+.01>=saved,"Default >= best")
        best+=p.candidates
    print("ROUNDS ",checks," checks, ",best," possible visits. Failed ",failures)
    quit(int(failures>0))
