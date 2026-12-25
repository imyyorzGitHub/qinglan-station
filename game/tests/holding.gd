extends "res://tests/two_steps.gd"
## Keep simulation of a large set of approaches cheap: the solver under
## test is the one which moves the pair, not the individual bones.
var pages=0
var lost=0
var distance1=.0
var r=RandomNumberGenerator.new()
var printed=0
var positions=[]
var best1=.0
var worst=.0
func start_pair(at,angle):
    pair.centre=at
    pair.face=angle
    pair.velocity=Vector2.ZERO
    pair.speed=.0
    pair.angular=.0
    pair.start_turn=.0
    pair.width=.694
    pair.clear()

func push(t,wish,sprint):
    var dt1=1./72.
    for j in ceili(t/dt1):
        pair.integrate(dt1,wish,sprint)
        pair.speed=pair.velocity.length()

func follow(want,home=false):
    var from=pair.centre
    var angle=pair.face
    var initial=pair.velocity
    var w=pair.street
    var cell=w.nearest(from,2)
    if not check(cell!=w.NONE,"connected"):return
    if not check(pair.guide(want,home),"route "+str(from)+" to "+str(want)):return
    var stop=pair.path[-1]
    var route1=pair.path.duplicate()
    var total1=0.
    var old=from
    for pt in pair.path:
        total1+=old.distance_to(pt)
        old=pt
    var end=maxf(4.,total1*1.367+4.1)
    var n=0
    var at=-1
    var dt1=1./72.
    var least=INF
    var stalled=.0
    while n<end*72 and not pair.path.is_empty():
        if at!=pair.cursor:
            at=pair.cursor
            least=INF
        var progress=pair.centre.distance_to(pair.path[at])
        if progress<least-.03:
            least=progress
            stalled=.0
        else:stalled+=dt1
        if stalled>1.6:break
        pair.integrate(dt1,Vector2.ZERO,false)
        pair.speed=pair.velocity.length()
        if n%4==0:
            var side=Vector2(cos(pair.face),-sin(pair.face))
            var c=w.world(pair.centre-side*pair.width*.5)
            var m=w.world(pair.centre+side*pair.width*.5)
            if absf(c.y-m.y)>.292 or not g.nav.navigable(c,.216) or not g.nav.navigable(m,.216):
                off_deck+=1
                if off_deck<11:print("Off course ",pages," ",c," ",m)
        n+=1
    var gap=pair.centre.distance_to(stop)
    if gap>.159 or pair.jammed:
        lost+=1
        if printed<12:
            print("Stall ",pages," ",from," at ",pair.centre," from ",angle," speed ",initial," goal ",want," near ",at," v ",pair.velocity," gap ",gap," path ",route1)
            printed+=1
    else:
        worst=maxf(worst,gap)
        distance1+=total1
    pages+=1

func coast():
    var w=pair.street
    for i in range(9):
        var x=2.794+.1*i
        var h0=Vector2(x,w.pier.y)
        if not w.valid(h0):continue
        start_pair(h0,PI)
        push(8.18,Vector2.UP,false)
        print("North ",x," to ",pair.centre)
        follow(w.porch,true)
    for x in [2.996,3.2]:
        for z in [29.70484,29.61863,25.47,31.47,33.09,21.646,17.194]:
            var h0=Vector2(x,z)
            if not w.valid(h0):continue
            for u in [PI,-1.574,.24]:
                start_pair(h0,u)
                pair.velocity=Vector2.UP*2.117
                follow(w.porch,true)
    print("Pier ",pages," lost ",lost)
    check(lost==0,"pier movements")
    if not "all" in flags:return
    for j in range(-83,87):
        for i in range(-84,84):
            var q=Vector2i(i,j)
            if not w.grid.is_point_solid(q):positions.append(Vector2(q)*w.CELL)
    for i in range(110):
        var from=positions[r.randi_range(0,positions.size()-1)]
        var to=positions[r.randi_range(0,positions.size()-1)]
        start_pair(from,r.randf_range(-PI,PI))
        var wish=Vector2.UP.rotated(r.randf_range(-PI,PI))
        push(r.randf_range(.0,1.8),wish,true)
        follow(w.porch if i%2==0 else to,i%2==0)
        if i%20==19:print("At ",i," lost ",lost)
    check(lost==0,"all approaches")

func run():
    await set_scene()
    r.seed=1410391
    check(pair.setup(g),"setup")
    coast()
    check(off_deck==0,"no obstacles "+str(off_deck))
    print("Holding results ",distance1," metres ",pages," approaches ",lost," missed ",worst," m max. Checks ",checks," failures ",failures)
    g.queue_free()
    await process_frame
    quit(int(failures!=0))
