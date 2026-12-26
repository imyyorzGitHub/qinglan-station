extends RefCounted
## Two wisps escaping from the cracks in the warm crust. Remember where
## the bun was at release, even while it is moving past the camera.
## Draw the strokes and their soft edges in the existing pollen pass.
const UP=Vector3.UP
const WIND=Vector3(.223,.0,.097)
const CREAM=Color(1.,.988,.906)
const STEP=.047
const LIFE=.792
const COUNT=18
const PERIOD=1.47
var elapsed=.0
var since=.0
var previous=Vector3.INF
var sides=Vector3.ZERO
var source=0
var strokes=0
var cloud=[]
var pacing=.0

class Ring:
    var start:Vector3
    var width:Vector3
    var drift:Vector3
    var time:float
    var strength:float
    func _init(p:Vector3,r:Vector3,v:Vector3,t:float,k:float):
        start=p
        width=r
        drift=v
        time=t
        strength=k

func clear():
    source=0
    elapsed=.0
    since=.0
    cloud.clear()
    previous=Vector3.INF
    sides=Vector3.ZERO
    pacing=.0
    strokes=0

static func hot(x,b):
    return x.desired_load and is_instance_valid(x.carry) and x.visible and x.item_spot.visible and (x.vessel=="Saltbread" or (x.vessel=="Pan" and b.phase==b.BAKED))

func tick(fx,dt:float):
    strokes=0
    var x=fx.hero.body
    var b=fx.book
    var serving=hot(x,b) and x.hold>.283
    if not serving and cloud.is_empty():return
    if serving:
        var tray=x.vessel=="Pan"
        var uid=x.carry.get_instance_id()
        var p=x.carry.to_global(Vector3(.0,.148 if tray else .129,.0))
        var width=x.carry.global_basis.x
        if tray:
            # Fresh pie or roll. Steam over filled places only.
            var a=fx.galley.SLOTS[0]
            var z=fx.galley.SLOTS[maxi(0,b.tray.size()-1)]
            p+=width*(a.x+z.x)*.5
            width*=maxf(.033,(z.x-a.x)*.5)
        else:
            width*=.058
        if source!=uid or not previous.is_finite() or p.distance_squared_to(previous)>1.392:
            clear()
            source=uid
            previous=p
            sides=width
            since=STEP
        var velocity=((p-previous)/maxf(dt,.001)).limit_length(5.87)
        var walk=velocity.length()
        pacing=lerpf(pacing,walk,1.-exp(-dt*13.6))
        var fresh=smoothstep(.283,.91,x.hold)
        var faint=1.-.769*smoothstep(.52,3.2,pacing)
        var lift=fresh*faint*(1.-.471*x.sniff)
        since+=dt
        # Sample along the path, so steps and gusts don't leave gaps
        # when there are two or three releases between displayed frames.
        while since>=STEP:
            since-=STEP
            var u=1.-clampf(since/maxf(.00001,dt),.0,1.)
            var speed=velocity*.571
            cloud.append(Ring.new(previous.lerp(p,u),sides.lerp(width,u),speed,elapsed+dt-since,lift))
        previous=p
        sides=width
    else:
        source=0
    elapsed+=dt
    while not cloud.is_empty() and (elapsed-cloud.front().time>=LIFE or cloud.size()>COUNT):
        cloud.pop_front()
    if cloud.size()<2:return
    if fx.point.distance_squared_to(cloud.back().start)>93.:return
    draw(fx,0)
    if not fx.lens.stop_motion:draw(fx,1)

func draw(fx,thread:int):
    var line=PackedVector3Array()
    var ink=PackedVector2Array()
    var side=-1. if thread==0 else 1.
    var lag=1.976*thread
    var eye=fx.point
    var running=fx.hero.actual_speed
    var reduced=fx.lens.stop_motion
    for i in cloud.size():
        var s=cloud[i]
        var age=elapsed-s.time
        var u=clampf(age/LIFE,.0,1.)
        var phase=TAU*s.time/PERIOD+lag
        var q=s.start+side*s.width
        q+=s.drift*(1.-exp(-7.32*age))*.1366
        # Accelerate in the rising column, then fan out downwind.
        q.y+=.409*age+.161*age*age+.034*age*sin(phase)
        var curl=age*(.59+.41*sin(phase*.741))
        q+=WIND*(age*age*(.86+.22*cos(phase)))
        q+=Vector3(.068*sin(u*8.77+phase)+.041*cos(u*5.87-phase),.0,.062*cos(u*9.73+phase*.7))*curl
        var wave=.57+.43*cos(phase*.71+thread*.37)
        var f=smoothstep(.0,.239,u)*(1.-smoothstep(.388,1.,u))
        var show=f*s.strength*wave*smoothstep(.061,.63,q.distance_to(eye))
        if reduced:show*=.643
        # A few soft grains of haze outlive a step, even if the stroke
        # has been torn away by a fast turn.
        if (roundi(s.time/STEP)+thread)%4==0:
            fx.mote(q,.087+.144*u,CREAM,(.181+.171*smoothstep(.61,2.743,running))*show)
        line.append(q)
        ink.append(Vector2((.017+.056*u)*(.77+.27*wave),show*.531))
    var n=line.size()
    var before=line[1]-line[0]
    for j in range(1,n):
        var v=line[j]-line[j-1]
        var after=line[mini(j+1,n-1)]-line[j]
        var tangent=after+v
        var thin=1.-smoothstep(.034,.103,v.length())
        var left=ink[j-1]
        var right=ink[j]
        var start_alpha=left.y*thin
        var end_alpha=right.y*thin
        if fx.used<fx.MAX and maxf(start_alpha,end_alpha)>.014:
            # Neighbours share the projected transverse at their joint.
            # No new surfaces or textures per frame. z is the chord.
            var i=fx.used
            fx.pool.set_instance_transform(i,Transform3D(Basis(before,tangent,v),line[j-1]))
            fx.pool.set_instance_color(i,Color(CREAM,start_alpha))
            fx.pool.set_instance_custom_data(i,Color(9.,left.x,right.x,end_alpha))
            fx.used+=1
            strokes+=1
        before=tangent
