extends RefCounted
## A small, observable travelling-salesperson problem. The path between
## stops is a real footpath, including the mill bridges, houses and garden
## furniture. No line on the travel board goes through a building.
const LABELS=["面包房","磨坊","桥东","桥西","鸭塘"]
const START=Vector2(-2.893,1.166)
const PER_TURN=21.0
var sites=[]
var paths={}
var metres={}
var active=[]
var best=[]
var minimum=INF
var candidates=0
var order=[]
var choice=[]
var total=.0
var itinerary=PackedVector3Array()
static func distance(path:PackedVector3Array):
    var trip=.0
    for i in range(1,path.size()): trip+=path[i].distance_to(path[i-1])
    return trip
static func road(nav,a,b):
    var route=nav.route(a,b)
    if route.is_empty(): return route
    route.insert(0,a)
    return route
static func needed(book,i):
    if i==0: return true
    return not book.milled if i==1 else not book.picked[i-2]
func nodes(g):
    sites=[g.land.at(START.x,START.y)]
    for key in ["mill","apricot0","apricot1","apricot2"]:
        var p=g.town.landmarks[key]
        # Keep the centre of the sill clear for the baker's hands.
        if key=="mill": p=g.land.at(-21.483,-6.095)
        if key=="apricot2": p=g.land.at(-21.274,4.815)
        if not g.nav.navigable(p,.324) or not g.nav.clear_line(Vector2(p.x,p.z),Vector2(p.x+.02,p.z)):
            p=g.nav.snap(p)
        sites.append(p)
func link_roads(nav,indices):
    paths.clear()
    metres.clear()
    for i in indices:
        for j in indices:
            if j<=i: continue
            var heading=road(nav,sites[i],sites[j])
            var back=road(nav,sites[j],sites[i])
            if heading.size()<2 or back.size()<2: return false
            if heading[-1].distance_to(sites[j])>.11 or back[-1].distance_to(sites[i])>.11: return false
            # Either direction may produce a better string-pulled path.
            if distance(heading)<=distance(back):
                back=heading.duplicate()
                back.reverse()
            else:
                heading=back.duplicate()
                heading.reverse()
            paths[i*5+j]=heading
            paths[j*5+i]=back
            metres[i*5+j]=distance(heading)
            metres[j*5+i]=metres[i*5+j]
    return true
func measure(legs):
    var trip=.0
    var start=0
    for i in legs:
        trip+=metres[start*5+i]
        start=i
    if start>0: trip+=metres[start*5]
    return trip
func visit(remaining:Array,legs:Array):
    if remaining.is_empty():
        candidates+=1
        var length=measure(legs)
        if length<minimum-.001:
            minimum=length
            best=legs.duplicate()
        return
    for i in remaining:
        var rest=remaining.duplicate()
        rest.erase(i)
        visit(rest,legs+[i])
func plan(g):
    nodes(g)
    active=[]
    minimum=INF
    candidates=0
    for i in range(1,5):
        if needed(g.book,i): active.append(i)
    if active.is_empty() or not link_roads(g.nav,[0]+active): return false
    visit(active,[])
    choice=[]
    update()
    return true
func update():
    order=choice.duplicate()
    for i in active:
        if not i in order: order.append(i)
    total=measure(order)
    itinerary.clear()
    var previous=0
    for i in order+[0]:
        itinerary.append_array(paths[previous*5+i])
        previous=i
func choose(i):
    if not i in active: return false
    if choice.size()==active.size(): choice.clear()
    if i in choice: choice.resize(choice.find(i))
    else: choice.append(i)
    update()
    return true
func reset():
    choice=[]
    update()
func recommend():
    choice=best.duplicate()
    update()
func matches():
    return total<minimum+.01
func turns():
    return maxi(1,ceili(total/PER_TURN))
