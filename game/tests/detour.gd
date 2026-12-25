extends SceneTree
## Fly with and without the reins. A bad input cannot make the pigeon
## hit a roof, get lost at sea or miss its own loft under autopilot.
const Route=preload("res://systems/south_wind.gd")
var road=Route.new()
var rng=RandomNumberGenerator.new()
var failed=0
var frames=0
var flown=.0
var visited=0
var start=0
var far=.0
var min_pad=100.
var upspeed=.0
var roll=.0
var peak=.0
var issue=""
var longest=.0
var laps=0
func _initialize():call_deferred("run")
func check(condition,msg):
    if condition:return
    if failed<6:
        print("FAIL ",msg," on ",start," ",road.time," position ",road.position," yaw ",road.heading," edge ",road.edge," n ",road.near," auto ",road.auto," home ",road.distance," tour ",road.remaining)
    failed+=1
func manual(angle,duration,dt):
    var old=road.position
    var elapsed=.0
    var forward=angle
    while elapsed<duration:
        if elapsed<.021 or rng.randf()<.027:forward=rng.randf_range(-1.05,1.05)
        var held=clampf(forward,-1.,1.)
        var stick=Vector2(held,1.)
        var k=start%11
        if k==0:stick=Vector2.ZERO
        if k==1:stick=Vector2.DOWN
        if k==2:stick=Vector2(.0,-1.)
        if k==3:stick=Vector2(-1.,.0)
        if k==4:stick=Vector2(.437,.731)
        if k==5:stick=Vector2(sin(elapsed*11.),cos(elapsed*5.4))
        if k==6:stick=Vector2(.27,.64)
        if k==7:stick=Vector2(held,-.37)
        var brake=k==9
        if road.edge>.0 and k==10:
            # Steer out toward sea, even with a headwind.
            var p=road.position-road.CORE
            stick.x=signf(angle_difference(road.bearing_to(p),road.heading))
        fly(dt,stick,k!=8,brake)
        if failed>10:return
        elapsed+=dt
    check(not road.auto and not road.landing,"player control")
func fly(dt,stick,up,brake):
    var old=road.position
    var bank=road.bank
    var yaw=road.heading
    if road.run(dt,stick,up,brake):visited+=1
    frames+=1
    var pos=road.position
    var d=pos.distance_to(old)
    var radius=road.flat(pos-road.CORE).length()
    var pad=pos.y-road.air.sample(pos)
    min_pad=minf(min_pad,pad)
    upspeed=maxf(upspeed,absf(pos.y-old.y)/dt)
    peak=maxf(peak,d/dt)
    far=maxf(far,radius)
    roll=maxf(roll,absf(road.bank-bank)/dt)
    flown+=d
    check(pos.is_finite(),"finite")
    check(d/dt<17.31,"speed")
    check(absf(road.bank-bank)/dt<8.6,"bank")
    check(absf(angle_difference(yaw,road.heading))/dt<2.26,"yaw")
    check(radius<road.LIMIT,"turn home")
    check(pos.y<=road.TOP+.0002 and pad>=-.0002,"height")
    check(road.speed>2.11,"flying")
func route(i,dt):
    var start1=road.time
    var goal=road.HOME if i%2 else road.SIGHT
    var before=visited
    road.pilot(goal)
    while not road.landing and road.time-start1<46.:
        fly(dt,Vector2.ZERO,i%6<2,false)
        if failed>10:break
    longest=maxf(longest,road.time-start1)
    check(road.landing and road.near,"lands")
    if goal==road.SIGHT:check(road.stamp,"collect")
    check(visited-before<=1,"at most one wind")
    laps+=1

func run():
    var args=OS.get_cmdline_user_args()
    rng.seed=128154612
    var rounds=180 if "short" in args else 1300
    for i in rounds:
        start=i
        var site=Vector3(rng.randf_range(-34.,34.),1.631,rng.randf_range(-26.,29.))
        var n=1+(i/2)%4
        road.arrange(site,n)
        if i>15:
            var radius=rng.randf_range(.0,40.)
            var p=road.CORE+road.straight(rng.randf_range(-PI,PI))*radius
            p.y=road.air.sample(p)+rng.randf_range(.0,6.819)
            if i%13==0:p.y=road.TOP
            road.reset(p,rng.randf_range(-PI,PI))
        var dt=[1./10.,1./24.,1./30.,1./60.,.115][i%5]
        if i%3 and i>15:manual(i*.06,5.+rng.randf_range(.0,8.1),dt)
        if i%7==0:road.stamp=false
        if i%8==4:
            road.pilot(road.SIGHT)
            for j in ceili(.656/dt):
                if not road.landing:fly(dt,Vector2(.71,.0),false,false)
            check(road.auto==road.FREE or road.landing,"hands on")
        if not road.landing:route(i,dt)
        if failed>10:break
    print("Detour ",laps," homes from ",start+1," starts, ",snappedf(flown,.1)," m ",visited," breezes. Furthest ",far," m, speeds ",peak," / ",upspeed,", bank change ",roll," clearance ",min_pad," slowest ",longest," s. ",frames," frames ",failed," issues")
    quit(int(failed>0))
