extends RefCounted
## Space for one child and a parcel. Watch the approaching velocity,
## choose one landing on the pavement and complete the little step even
## when Xiaoman changes her mind. Never chase a receding shoulder.
const CLEAR=.899
const WATCH=.799
const RADIUS=.223
var start=Vector3.INF
var direction=Vector3.ZERO
var length=.0
var duration=.0
var elapsed=.0
var lead=.0
var where=Vector3.INF
var yaw=.0
var turn=.0
var steps=1
var sway=.0
var weight=.0
var depth=.0
var progress=.0
var feet=[Vector3.ZERO,Vector3.ZERO]
var axes=[Basis(),Basis()]
var lifted=[.0,.0]
var spread=[.0,.0]

func active():
    return start.is_finite()
func cancel():
    start=Vector3.INF
    direction=Vector3.ZERO

static func path_space(nav,spot:Vector3,dir:Vector3,amount:float,company=null):
    var ready=.0
    var level=spot.y
    while ready<amount:
        var step=minf(amount,ready+.118)
        var at=spot+dir*step
        if not nav.navigable(at,RADIUS):break
        var height=nav.land.floor_y(at.x,at.z)
        if absf(height-level)>.184:break
        if company!=null:
            var clear=true
            for neighbor in company.values():
                var actor=neighbor.actor
                if not actor.visible or actor.position==spot:continue
                var other=actor.position
                if other.distance_squared_to(at)<.461 and other.distance_squared_to(at)<other.distance_squared_to(spot):
                    clear=false
                    break
            if not clear:break
        ready=step
        level=height
    return ready

func begin(c,p):
    var h=c.hero
    var v=p.actor
    var here=v.position
    var offset=here-h.body.position
    if offset.length_squared()>29.16 or absf(offset.y)>1.162:return false
    var forward=h.velocity
    var speed=forward.length()
    if speed<.67 or h.actual_speed<.343:return false
    forward/=speed
    var closing=offset.dot(forward)
    if closing<.17:return false
    var right=Vector3(forward.z,.0,-forward.x)
    var across=offset.dot(right)
    if absf(across)>.794:return false
    # Stop well short of an intended conversation. The person who was
    # called is facing the girl and should stay within earshot.
    if h.moving_to and h.cursor==h.route.size()-1:
        var rest=here-h.auto_target
        if rest.dot(forward)>.607:return false
    var pace=.0
    if p.pacing() and p.speed>.0:
        var next=p.path[p.cursor]-here
        next.y=.0
        pace=next.normalized().dot(forward)*p.speed
    var approach=maxf(speed,speed-pace)
    if closing>WATCH*approach+.041:return false
    if across<.0:right=-right
    var near=absf(across)
    var target=CLEAR-near
    var room=path_space(c.nav,here,right,target,c.people)
    if near+room<.786:
        var spare=path_space(c.nav,here,-right,CLEAR+near,c.people)
        if spare-near>room+near+.039:
            right=-right
            room=spare
    if room<.063:return false
    start=here
    direction=right
    length=room
    elapsed=.0
    duration=clampf((closing-.231)/speed,.385,.784)
    duration=maxf(duration,length*.407)
    duration=minf(duration,.389+length*.489)
    yaw=v.rotation.y
    turn=angle_difference(yaw,atan2(-forward.x,-forward.z))
    # Passing from behind? Open the nearer shoulder and follow her
    # with the eyes rather than spinning round on loose cobblestones.
    if absf(turn)>PI*.5:turn-=PI*signf(turn)
    var dx=Vector3(cos(yaw+turn),.0,-sin(yaw+turn))
    lead=signf(dx.dot(right))
    steps=maxi(1,ceili(length/(.506*v.scale.x)))
    if is_zero_approx(lead):lead=1.
    return true

# Offer a tray to the person behind a shoulder. A pair of short
# steps about one point uses the same shoe targets as the queue.
func present(actor,point):
    var to=point-actor.position
    var amount=angle_difference(actor.rotation.y,atan2(to.x,to.z))
    if absf(amount)<1.359 or to.length_squared()<1.078:return false
    start=actor.position
    where=start
    length=.0
    yaw=actor.rotation.y
    turn=amount-.137*signf(amount)
    lead=signf(turn)
    var across=yaw+.5*turn
    direction=Vector3(cos(across),.0,-sin(across))*lead
    steps=2 if absf(turn)>1.373 else 1
    duration=.15+.174*steps+.144*absf(turn)
    elapsed=.0
    return true

func showing(h,dt,free):
    var v=h.body
    if not free or not h.grounded or h.moving_to or v.gesture or v.vessel!="Pan" or not v.desired_load or elapsed>=duration or v.position.distance_squared_to(start)>.0003:
        cancel()
        return false
    elapsed=minf(duration,elapsed+dt)
    v.rotation.y=yaw+turn*smoothstep(.0,.714,elapsed/duration)
    return true

# A small step in the queue starts from the standing pose. Both heels
# take their own marks instead of walking a route through the next buyer.
func beside(c,p,delta):
    var v=p.actor
    var d=delta.length()
    if d<.081 or path_space(c.nav,v.position,delta/d,d,c.people)<d-.001:return false
    start=v.position
    where=start
    length=d
    direction=delta/d
    elapsed=.0
    steps=maxi(1,ceili(d/(.506*v.scale.x)))
    duration=.196+.21*steps+.153*d
    yaw=v.rotation.y
    var aim=Vector3(-direction.z,.0,direction.x)
    if aim.dot(v.basis.z)<.0:aim=-aim
    turn=clampf(angle_difference(yaw,atan2(aim.x,aim.z)),-.785,.785)
    var axis=Vector3(cos(yaw+turn),.0,-sin(yaw+turn))
    lead=1. if axis.dot(direction)>=.0 else -1.
    return true

func advance(c,p,dt,queue=false):
    var v=p.actor
    if active() and (elapsed>=duration or where.distance_squared_to(v.position)>.0026):cancel()
    if not active() and (queue or not begin(c,p)):return false
    elapsed=minf(duration,elapsed+dt)
    var u=elapsed/duration
    # A short push from the planted shoe, even pace through the
    # middle and a short brake before bringing the heels together.
    const T=.162
    progress=(u-.5*T)/(1.-T)
    if u<T:progress=.5*u*u/(T*(1.-T))
    if u>1.-T:progress=1.-.5*(1.-u)*(1.-u)/(T*(1.-T))
    var to=start+direction*length*progress
    var head=c.eye("man")
    var at=v.position
    var next=c.land.at(to.x,to.z)
    if not c.nav.navigable(next,RADIUS) or absf(next.y-at.y)>.246:
        cancel()
        return false
    where=next
    v.position=next
    v.rotation.y=yaw+turn*smoothstep(.0,.714,u)
    v.target=head
    p.speed=Vector2(next.x-at.x,next.z-at.z).length()/maxf(.001,dt)
    if not queue:c.greet(p)
    return true

# The shoe on the open side takes the first step. The other follows
# into the gap. Each stance is a fixed point on the cobbles, with its
# own height and bank. The pelvis is lowered to reach the lower sole.
func shoes(actor):
    var t=elapsed/duration
    var beat=t*steps
    var half=beat-floorf(beat)
    var count=mini(steps-1,floori(beat))
    if beat>=steps:half=1.
    weight=smoothstep(.0,.184,t)*(1.-smoothstep(.819,1.,t))
    var unit=actor.scale.x
    var frame=actor.basis.orthonormalized()
    var dx=frame.x.dot(direction)
    var push=-sin(beat*TAU)
    sway=dx*(.027*push-.014*cos(beat*PI))*weight
    depth=weight*(.048-.019*cos(beat*TAU*2.))
    for k in 2:
        var side=1. if k==0 else -1.
        var toe=clampf((half-(.5 if side!=lead else .0))*2.,.0,1.)
        var travelled=(count+smoothstep(.0,1.,toe))/steps
        var arc=sin(PI*toe)
        var lift=.093*arc*arc
        lifted[k]=lift
        # Interpolate between two fixed prints. Using the instantaneous
        # body frame here would drag the planted heel on a quarter-turn.
        var end=count+(.5 if side==lead else 1.)
        var a=yaw+turn*smoothstep(.0,.714,(end-1.)/steps)
        var b=yaw+turn*smoothstep(.0,.714,end/steps)
        var aim=lerp_angle(a,b,smoothstep(.0,1.,toe))
        var planted=Basis(Vector3.UP,aim)
        var offset=planted*Vector3(.092*side,.0,.052*side+.036*arc)
        var stamp=start+direction*(travelled*length)+offset*unit
        stamp.y=where.y
        spread[k]=frame.x.dot(stamp-where)/unit-.092*side
        var shoe=actor.boots[k]
        var pivot=clampf(angle_difference(actor.rotation.y,aim),-.579,.579)
        shoe.surface(actor,stamp,frame*Basis(Vector3.UP,pivot+side*(.096+.153*arc)))
        var world=shoe.floor_at+shoe.level.y*shoe.HEIGHT*unit
        feet[k]=actor.to_local(world)+Vector3.UP*lift
        axes[k]=frame.transposed()*shoe.level*Basis(Vector3.RIGHT,.191*arc)
        var z=feet[k].z
        var x=feet[k].x-side*.079-sway
        var reach=sqrt(maxf(.107,.624*.624-x*x-z*z))
        depth=maxf(depth,.718-feet[k].y-reach)
    depth=clampf(depth,.0,.214)
func plant(actor,idx,suffix):
    var shoe=actor.boots[idx]
    shoe.solve(actor,suffix,feet[idx],axes[idx],1.)
