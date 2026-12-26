extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
const Cycle=preload("res://systems/cycling.gd")
const Lane=preload("res://systems/postroad.gd")
var b=Cycle.new()
var route=Lane.new()
var land
var nav
var town
var elapsed=.0
var ok=0
var failed=0
var shown=0
var trace=false
var show_tour=false
var fps=30.
var convoy=false
var quick=false
var direction=.0
var drift=.0
var highest=.0
func _initialize():
    call_deferred("run")
func check(flag,rule):
    if flag:ok+=1
    else:
        if failed<9:printerr("FAIL ",rule)
        failed+=1
    return flag
func trip(first,last):
    var u=route.places[first]
    var v=route.addresses[last]
    var d=1./fps
    var point=route.closest(u)
    if not check(route.inner(point),"free start "+str(first)):return
    var p=land.at(point.x*nav.CELL,point.y*nav.CELL)
    var theta=direction
    if not convoy:b.place(p,theta)
    if not check(route.guide(last),"reachable %d %d"%[first,last]):return
    var k=first*10+last
    var length=route.far()
    if trace:print("Trip ",k," ",length," ",route.trail)
    var t=.0
    var done=false
    var tick=0
    var lost=0
    var y=b.position.y
    var delta=.0
    var early=false
    while t<51. and route.waiting:
        var z=route.steering(d)
        b.step(d,z.x,z.y,false,z.z>.5)
        if b.blocked:lost+=1
        if d<.11:delta=maxf(delta,absf(b.position.y-y)/d)
        y=b.position.y
        if absf(b.slope)>.56 and absf(b.slope)>drift:print("Steep ",k," ",b.position," ",b.rear," ",b.front)
        drift=maxf(drift,absf(b.slope))
        highest=maxf(highest,b.top)
        if trace and (tick%int(1.+fps*.277)==0 or route.trouble):
            print("  ",tick," ",route.index," ",b.position,"  yaw %.2f v %.2f"%[b.yaw,b.speed]," ",z," stuck ",b.blocked)
        t+=d
        tick+=1
        if quick and last<6 and route.distance(last)<Lane.ZONE:
            route.abort()
            early=true
            for j in ceili(1.7*fps):b.step(d,.0,.0,false,true)
            break
    done=early or route.final and route.distance(last)<Lane.ZONE
    if show_tour or not done:
        print("Trip ",k," ",snappedf(length,.1),"m in ",snappedf(t,.1),"s at ",b.position," gap %.2f hits %d "%[route.distance(last),lost]," success " if done else " missed ",route.index)
    check(done,"complete "+str(k))
    check(delta<6.527,"vertical "+str(k))
    elapsed+=t
func run():
    land=Land.new()
    town=Town.new()
    nav=Paths.new()
    root.add_child(land)
    land.add_child(town)
    land.setup(false)
    town.setup(land,false)
    nav.setup(town)
    var opts=OS.get_cmdline_user_args()
    var one=-1
    var two=-1
    trace="trace" in opts
    quick="quick" in opts
    convoy="convoy" in opts or quick
    show_tour="show" in opts
    for option in opts:
        if option.begins_with("from="):one=int(option.substr(5))
        if option.begins_with("to="):two=int(option.substr(3))
        if option.begins_with("fps="):fps=float(option.substr(4))
        if option.begins_with("yaw="):direction=float(option.substr(4))
    b.setup(nav)
    route.setup(nav,b)
    if "offsets" in opts:
        for i in 7:
            var p=route.addresses[i]
            print("Door ",i," ",p)
            for shape in town.obstacles:
                if Vector2(shape[0]-p.x,shape[1]-p.z).length()>maxf(shape[2],shape[3])+2.924:continue
                print(" ",Vector2(shape[0],shape[1])," ",Vector3(shape[2],shape[3],shape[4]),"  " if not shape[7] else " circle")
        land.free()
        quit()
        return
    if quick and not "bins" in opts:
        for i in [5,3,0,2]:
            var step=route.places[i]-route.addresses[i]
            nav.reserve(route.addresses[i],Vector2(.268,.219),atan2(step.x,step.z),1.)
    if "bins" in opts:
        for i in 6:nav.reserve(route.addresses[i],Vector2(.272,.241),.0,1.02)
    var j=Time.get_ticks_msec()
    route.build()
    print("Road clearance ",Time.get_ticks_msec()-j," ms")
    for i in 7:
        var stop=route.addresses[i]
        var base=route.places[i]
        var id=route.closest(base)
        print("At ",i," ",stop," ",nav.navigable(stop,.23),"  cycle ",base," ",b.passable(base,.0)," clearance ",land.at(id.x*nav.CELL,id.y*nav.CELL))
    if quick and not "convoy" in opts:
        b.place(route.places[6],direction)
        var stop=6
        for goal in [5,3,0,2,6]:
            trip(stop,goal)
            stop=goal
    elif convoy:
        b.place(route.places[6],direction)
        var seed_value=RandomNumberGenerator.new()
        seed_value.seed=4981
        var stop=6
        for repeat in 99:
            var goal=(stop+1+seed_value.randi_range(0,5))%7
            trip(stop,goal)
            stop=goal
            if failed:break
    else:
        for k in 7:
            if one>=0 and k!=one:continue
            for h in 7:
                if h==k or two>=0 and h!=two:continue
                trip(k,h)
    print("Elapsed ",snappedf(elapsed,.1)," max slope ",rad_to_deg(drift)," peak ",highest)
    print("ROADS ",ok," passed ",failed," failed")
    land.free()
    quit(1 if failed else 0)
