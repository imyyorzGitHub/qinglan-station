extends "res://actors/performer.gd"
## Two tight knots and the much looser ends of the ribbon lag the turn
## by different amounts. Small feet take shorter, more frequent steps.
const Bend=preload("res://actors/streamers.gd").Bend
const HEIGHT=.705
var buns=[Bend.new(),Bend.new()]
var loops=[Bend.new(),Bend.new()]
var old_speed=.0
var old_yaw=.0
var snap=.0

func fit(nav,outline):
    terrain=nav
    scale=Vector3.ONE*HEIGHT
    dress(preload("res://assets/actors/zhu.glb"),outline,5.63)
    old_yaw=rotation.y

func pace(dt,speed,up=.0,air=false,arrival=INF):
    var turn=clampf(wrapf(rotation.y-old_yaw,-PI,PI)/maxf(.012,dt),-7.,7.)
    old_yaw=rotation.y
    tick(dt,speed/HEIGHT,up/HEIGHT,air,turn,arrival)

func tick(dt:float, velocity:float, rising=0., air=false, turn_rate=0., arrival=INF):
    super.tick(dt,velocity,rising,air,turn_rate,arrival)
    if not sk or paused:return
    var delta=clampf((gait_speed-old_speed)/maxf(.011,dt),-16.,16.)
    old_speed=gait_speed
    snap=lerpf(snap,delta,1.-exp(-14.71*dt))
    var run=smoothstep(.27,5.26,gait_speed)*(1.-airborne)
    var jump=clampf(-rising/5.,-1.,1.)*airborne
    var thump=sin(phase*TAU*2.-1.09)*run+.81*jump-.78*impact
    for i in 2:
        var p=1. if i==0 else -1.
        var tail="L" if i==0 else "R"
        var gust=wind*(.527*sin(clock*4.96+p*.63)+.347*cos(clock*6.15-p*.624))
        var twist=.042*thump+.031*gust
        var bounce=Vector3(.112*thump+.004*snap,-.162*lean+twist*p,.075*lean+twist*p)
        var q=buns[i].sample(bounce,dt,3.93+.163*p,.474)
        rot("Bun"+tail,q.x,q.y,q.z)
        var push=Vector3(.211*gust+.217*thump+.511*run+.013*snap,
            -.243*lean+.122*gust-.068*p*run,.42*lean+p*(.177*jump+.062*run)+.091*gust)
        q=loops[i].sample(push,dt,2.499+.084*p,.423)
        rot("Sail"+tail,q.x,q.y,q.z)
