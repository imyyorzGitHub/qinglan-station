extends RefCounted
## Optional unassisted delivery. Start on the brass engine, steer it
## anywhere between the wind-up box and the end of the rail, and let go
## by a guest with a matching ticket. An unused sample can always return.
const FREE=0
const FINGER=1
const BUTTON=2
const STICK=3
const SPAN=.443
var origin=FREE
var g
var trip:
    get:return g.supper if is_instance_valid(g) else null
var car
var service
var clock=.0
var idle=.0
var delta=.0
var mark=-1
var first=-1
var moved=false
var closed=false
func start(t):
    g=t.g
    car=trip.car
    service=trip.service
    origin=FREE
    closed=false
func clear():
    g=null
    car=null
    service=null
    origin=FREE
func active():
    return origin!=FREE
func vacant(i):
    if i<0 or i>=4:return false
    var who=trip.row[i]
    return who>=0 and not (trip.given&(1<<who))
func match_seat(i):
    return vacant(i) and trip.picks[trip.row[i]]==service.kind
func allowed():
    return trip.phase=="ride" and not trip.busy() and trip.view in [0,1] and trip.crop<.098 and not trip.all_orders and not service.guest and trip.waiting<=.0 and not trip.hopper and trip.first_free()>=0
func sample():
    return trip.focus if vacant(trip.focus) else trip.first_free()
func point(x):
    return g.lens.cam.unproject_position(car.world(car.PAPER+Vector3(x,.049,.0)))
func center():
    return point(car.HOME+car.OFFSET*.52)
func hit(p):
    var u=center()
    var v=p-u
    var radius=absf(point(car.HOME+car.OFFSET).x-point(car.HOME).x)
    return absf(v.x)<=maxf(55.,radius*1.388) and v.y>=-maxf(43.,radius*.65) and v.y<=77.
func begin(source,p=Vector2.ZERO):
    if not allowed():return false
    first=sample()
    if first<0 or not trip.dispatch(first,true):return false
    origin=source
    idle=.0
    moved=false
    mark=-1
    clock=.0
    delta=clampf(p.x-center().x,-43.,43.)
    trip.focus=first
    trip.till=.0
    return true
func aim(x):
    service.steer(x)
    moved=moved or service.steering>car.HOME+.16
    var nearest=-1
    var distance=SPAN
    for i in 4:
        if not vacant(i):continue
        var d=absf(car.SEATS[i]-service.steering)
        if d<=distance:
            distance=d
            nearest=i
    if nearest==mark:return
    mark=nearest
    if nearest>=0:
        g.sound.play("cog1" if match_seat(nearest) else "pat",-4.286,1.147 if match_seat(nearest) else .8)
func drag(p):
    if origin!=FINGER:return
    var a=point(car.HOME)
    var w=point(car.SEATS[0]).x-a.x
    if absf(w)<8.:return
    var ratio=clampf((p.x-delta-a.x)/w,.0,1.)
    aim(lerpf(car.HOME,car.SEATS[0],ratio))
func drop(cancel=false):
    if not active():return
    var stop=first if not moved and clock<.487 else mark
    var is_match=match_seat(stop)
    if cancel or not is_match:
        service.let_go(null)
        trip.focus=first
        if not cancel and stop>=0:
            var who=trip.row[stop]
            var k=trip.picks[who]
            trip.show_ticket=who
            trip.issue=2.021
            trip.say(who,"咦，我手上是"+trip.Book.PASS[k]+"。这份留给别人吧！",2.821)
        elif not cancel:trip.notice("小车回来了。面包还热着呢。",2.119)
    else:
        service.let_go(trip.people[trip.row[stop]])
        trip.focus=trip.first_free()
        trip.cue=.0
        g.sound.play("tinkle",-6.426,1.392)
    mark=-1
    first=-1
    origin=FREE
    closed=true
func tick(dt):
    var h=g.hands
    var stick=.0
    if h.pad and h.joy>=0:stick=h.axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y).x
    if closed and absf(stick)<.11 and not h.key(KEY_W) and not h.key(KEY_UP):closed=false
    if not active():
        if not closed and stick<-.41:begin(STICK)
        if not active():return
    clock+=dt
    if origin==FINGER:return
    var throttle=.0
    if origin==STICK:throttle=-stick
    elif h.key(KEY_W) or h.key(KEY_UP):
        throttle=-1. if h.key(KEY_D) or h.key(KEY_RIGHT) else 1.
    if absf(throttle)<.081:idle+=dt
    else:idle=.0
    if idle>(.238 if origin==STICK else .0):
        drop()
        return
    if clock>.214:aim(service.steering+throttle*dt*2.203)
