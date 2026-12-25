extends RefCounted
## The bread cycle. Both hubs are driven by distance, with an independent
## freewheel. The rack belongs to the head tube, not the handlebars.
const SOURCE=preload("res://assets/props/milkround.glb")
const REAR=Vector3(.0,.295,-.41)
const FRONT=Vector3(.0,.255,.55)
const AXIS=Vector3(.0,.6737,.4378)
const TILT=Vector3(.0,.965926,-.258819)
const HUB=Vector3(.0,.259,.02)
const SEAT=Vector3(.0,.676,-.083)
const GRIP=Vector3(.214,.914,.3468)
const CRANK=.126
const PEDAL=.136
const REAR_R=.295
const FRONT_R=.255
const TRAVEL=.96
const LEVER=Vector3(.0,.265,-.026)
const BOX=Vector3(.0,.594,.734)
var g
var kit
var frame:Node3D
var fork:Node3D
var crank:Node3D
var pedals=[]
var wheels=[]
var stand:Node3D
var bags=[]
var homes=[]
var numbers=[]
var wrappers=[]
var tags=[]
var angle=.0
var tread=.0
var lock=.0
var spin=.0
var height=1.
var script_id=[]
func setup(scene):
    g=scene
    kit=g.town.kit
    kit.read(SOURCE)
    frame=kit.make("RoadFrame",g.town)
    fork=kit.make("RoadFork",frame,AXIS)
    crank=kit.make("RoadCrank",frame,HUB)
    for s in [-1.,1.]:
        pedals.append(kit.make("RoadPedal",crank,Vector3(s*PEDAL,s*CRANK,.0)))
    wheels.append(kit.make("RoadRear",frame,REAR))
    wheels.append(kit.make("RoadFront",fork,FRONT-AXIS))
    stand=kit.make("RoadStand",frame,LEVER)
    frame.hide()
    for n in 4:
        var x=(1. if n%2 else -1.)*.089
        var y=.079-(n/2)*.145
        var k=BOX+Vector3(x,.005,y)
        homes.append(Transform3D(Basis(Vector3.UP,-x*.714)*Basis(Vector3.BACK,-x*.581),k))
    pose(Vector3.ZERO,.0,.0,.0,.0,0.,.647,1.)
func unload():
    for bag in bags:
        bag.hide()
        bag.queue_free()
    wrappers.clear()
    bags.clear()
    tags.clear()
    numbers.clear()
func sack(who,kind):
    if not frame or bags.size()>=4:return
    var n=bags.size()
    var bag=kit.make("LoafBag"+str(kind),frame)
    var print=kit.make("BushelSeal",bag,Vector3(.0,.1743,.0609))
    bags.append(bag)
    tags.append(print)
    wrappers.append(null)
    numbers.append(who)
    personalize(n)
    bag.transform=homes[n]
func personalize(n):
    if n<0 or n>=bags.size():return
    var blank=g.book.emblem.is_empty() or not g.seal.art.canvas
    tags[n].visible=blank
    if not blank and not wrappers[n]:
        wrappers[n]=g.seal.art.square(bags[n],.101,Vector3(.0,.1743,.0614),g.seal.art.wrapping,false)
    if wrappers[n]:wrappers[n].visible=not blank
func empty():
    return not frame or not frame.visible
func pose(origin,yaw,slope,bank,turn,dist,pedals_at,park=0.):
    if not frame:return
    lock=turn
    angle=yaw
    tread=dist
    spin=pedals_at
    var heading=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-slope)
    var roll=Basis(Vector3.BACK,-bank)
    frame.transform=Transform3D((heading*roll).scaled(Vector3.ONE*height),origin)
    fork.basis=Basis(TILT,turn)
    wheels[0].rotation.x=dist/REAR_R
    wheels[1].rotation.x=dist/FRONT_R
    stand.rotation.x=lerpf(1.454,.0,park)
    crank.rotation.x=spin
    for i in 2:pedals[i].rotation.x=-spin+shoe(i)
func shoe(i):
    return .061+.144*sin(spin+float(1-i)*PI-.76)
func foot(i):
    return pedals[i].to_global(Vector3(.0,.0076,.0))
func handle(i):
    var p=GRIP
    if i==0:p.x=-p.x
    return fork.to_global(p-AXIS)
func shade():
    return frame.to_global(SEAT)
func surface(n):
    return frame.global_transform*homes[n]
func decorate():
    for n in bags.size():
        if not bags[n].visible:continue
        personalize(n)
func squash(dt,clock,effort,jolt):
    for i in bags.size():
        var sack_node=bags[i]
        if not sack_node.visible:continue
        var v=homes[i]
        var bob=sin(clock*11.024+2.86*i)+.29*sin(clock*26.519+2.11*i)
        v.origin.y+=.005*effort*maxf(.0,bob)+.012*jolt
        v.basis=v.basis*Basis(Vector3.RIGHT,.028*bob*effort+.061*jolt)
        sack_node.transform=sack_node.transform.interpolate_with(v,1.-exp(-22.12*dt))
func shade_road():
    if empty() or g.life.point.distance_squared_to(frame.position)>179.:return
    g.life.contact(frame.position,.626,1.619,angle,.331)
    for i in 2:
        var q=wheels[i].global_position
        q.y=g.land.floor_y(q.x,q.z)
        var heading=angle+lock*i
        g.life.contact(q,.211,.563,heading,.436)
        g.life.contact(q,.113,.288,heading,.543)
