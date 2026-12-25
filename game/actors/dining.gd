extends RefCounted
## Two trains on one railway. The powered car and trailer each sample
## their own axles on the 3-D track. The little locomotive runs on the
## copper track in the tabletop. Both turn their wheels by rail distance.
const MODEL=preload("res://assets/town/dining.glb")
const MINI=preload("res://assets/props/railway.glb")
const STEP=.5262
const GAP=5.458
const FRONT=Vector3(2.449,.333,.0)
const SEATS=[1.84,.92,.0,-.92,-1.84]
const SEAT_Y=.9684
const ROW=.105
const PAPER=Vector3(.0,1.3735,-.574)
const HOME=-1.84
const OFFSET=.301
const ROUND=.0327
const WHEELBASE=1.465
const RADIUS=.23
var g
var kit
var tram
var track
var root:Node3D
var car:Node3D
var link:Node3D
var hood:Node3D
var flag:Node3D
var plate:Node3D
var guard:Node3D
var engine:Node3D
var carriage:Node3D
var semaphore:Node3D
var wheels=[]
var axles=[]
var chairs=[]
var trays=[]
var t=.0
var x=HOME
var slide=.0
var speed=.0
var opening=.0
var distance=.0
func setup(game):
    g=game
    tram=g.tram
    kit=g.town.kit
    track=tram.line
func prop(key,place=Vector3.ZERO,scale=1.,parent=null):
    return kit.make(key,parent if parent else car,place,.0,scale)
func build():
    if root:return
    root=Node3D.new()
    root.name="Supper"
    g.town.add_child(root)
    kit.read(MODEL)
    kit.read(MINI)
    car=prop("DiningCar",Vector3.ZERO,1.,root)
    link=prop("OrderCoupler",Vector3.ZERO,1.,root)
    hood=prop("DiningAwning")
    guard=prop("SupperGate",Vector3(.0,.0,.902))
    for i in 5:
        chairs.append(prop("DiningSeat"+str(i%2),Vector3(SEATS[i],STEP,ROW)))
    flag=prop("DinnerFlag",Vector3(-1.741,2.658,.0),1.,hood)
    prop("DiningStop",Vector3(-2.058,1.24,-.829))
    semaphore=prop("DiningSignal",Vector3(-2.058,1.461,-.857))
    g.town.sign_text(car,"风铃号",Vector3(.0,.907,-1.0),.147,PI)
    for a in [-1.,1.]:
        var bogie=prop("Bogie",Vector3.ZERO,1.,root)
        var stock=[]
        for q in [-1.,1.]:stock.append(prop("Mailwheel",Vector3(.0,.0,.56*q),1.,bogie))
        axles.append([bogie,stock,a])
    engine=prop("Engine",Vector3.ZERO,.3)
    carriage=prop("PastryTender")
    plate=prop("ServingSlide",Vector3.ZERO,1.,carriage)
    for s in [-1.,1.]:
        for loc in [-.24,.0,.23]:wheels.append(prop("Trainwheel",Vector3(loc,.109,.147*s),1.,engine))
        for loc in [-.078,.078]:wheels.append(prop("Trainwheel",Vector3(loc,ROUND,.0441*s),.3,carriage))
    for k in ["Roll","Pie"]:
        var bread=prop(k)
        trays.append(bread)
        bread.hide()
    tram.clear_stamp()
    tram.stage="excursion"
    pose(track.stations[1],.0,.0)
    for j in 4:
        var napkin=prop("Crease",Vector3(SEATS[j]-.213,1.221,-.325))
        if g.book.emblem and g.seal.art.canvas:
            g.seal.art.square(napkin,.067,Vector3(.016,.008,-.023),g.seal.art.wrapping,true)
    set_gate(.0)
    rail(HOME)
func world(v):
    return car.to_global(v)
func windmill(v):
    return track.local(1,v.x,v.z,v.y-track.STEP)
func pose(headway,rate,dt):
    t+=dt
    distance=headway
    speed=rate
    tram.speed=rate
    tram.distance=headway+GAP
    tram.step(dt)
    var pts=[]
    for set_of in axles:
        var d=headway+set_of[2]*WHEELBASE
        var base=track.at(d)
        set_of[0].position=base+Vector3.UP*RADIUS
        set_of[0].rotation.y=track.angle(d)
        for wheel in set_of[1]:wheel.rotation.z=-headway/RADIUS
        pts.append(base)
    var f=pts[0].direction_to(pts[1])
    var side=f.cross(Vector3.UP).normalized()
    var up=side.cross(f).normalized()
    var k=clampf(absf(rate)/4.,.0,1.) if not g.prefs.reduced else .0
    var bounce=sin(t*7.21)*k
    car.position=(pts[0]+pts[1])*.5+up*(.003+.0036*bounce)
    car.basis=Basis(f,up,side)*Basis(Vector3.RIGHT,.00381*bounce)
    flag.rotation.y=.079*sin(t*5.3)+.137*sin(t*3.61)+k*.114
    var a=world(FRONT)
    var b=tram.car.to_global(-FRONT+Vector3.UP*.666)
    var v=a.direction_to(b)
    var w=v.cross(Vector3.UP).normalized()
    link.position=(a+b)*.5
    link.basis=Basis(v*(a.distance_to(b)+.219),w.cross(v),w)
    g.sound.rolling=clampf(absf(rate)/5.33,.0,1.)
func set_gate(amount):
    opening=clampf(amount,.0,1.)
    guard.position.y=-.541*(1.-opening)
    guard.visible=opening>.02
func rail(at,signal_up=.0,extension=.0):
    slide=extension
    plate.position.z=slide
    x=at
    engine.position=Vector3(x+OFFSET,1.2704,PAPER.z)
    carriage.position=Vector3(x,1.2704,PAPER.z)
    for wheel in wheels:wheel.rotation.z=-x/ROUND
    semaphore.rotation.z=.05+.994*signal_up
func tray_pos():
    return PAPER+Vector3(x,.0,slide)
func place(k,place_at=Vector3.ZERO,angle=.0,amount=1.):
    for i in 2:
        var bread=trays[i]
        bread.visible=i+1==k and amount>.001
        if not bread.visible:continue
        bread.position=tray_pos() if place_at==Vector3.ZERO else place_at
        bread.scale=Vector3.ONE*amount
        bread.rotation=Vector3(.0,-.292,angle)
func tear_down():
    if not root:return
    root.hide()
    root.queue_free()
    root=null
    car=null
    trays.clear()
    wheels.clear()
    axles.clear()
    chairs.clear()
    g.sound.rolling=.0
