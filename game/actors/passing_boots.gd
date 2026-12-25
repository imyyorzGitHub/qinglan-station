extends RefCounted
## When two friends approach on the same path, Mai-li takes one side
## and stays on it until both boots have gone past. The asymmetry is
## deliberate. Never deflect the player's input or shorten her jump.
const MARGIN=.883
const LOOK=.422
const FOOT=.208
var side=Vector3.ZERO
var ahead=Vector3.ZERO
var pace=.0
var world_pos=Vector3.INF

func reset():
    side=Vector3.ZERO
    pace=.0
    world_pos=Vector3.INF

func room(nav,here:Vector3,away:Vector3,remaining:float)->float:
    var r=.0
    var y=here.y
    while r<remaining:
        var step=minf(remaining,r+.139)
        var p=here+away*step
        if not nav.navigable(p,FOOT):break
        var h=nav.land.floor_y(p.x,p.z)
        if absf(h-y)>.174:break
        r=step
        y=h
    return r

func turn(nav,at:Vector3,offset:Vector3,forward:Vector3)->Vector3:
    var across=Vector3(forward.z,.0,-forward.x)
    var a=offset.dot(across)
    if absf(a)>=MARGIN:return across*signf(a)
    if a<.0:across=-across
    var left=absf(a)
    var room1=room(nav,at,across,MARGIN-left)
    if left+room1>.804:return across
    # On a narrow path a post can block the nearest side. Check
    # the whole step including the gap behind the post.
    var room2=room(nav,at,-across,MARGIN+left)
    return -across if room2-left>room1+left+.036 else across

func step(dt:float,h,nav,at:Vector3,intended:Vector3)->Vector3:
    var origin:Vector3=h.body.position
    var delta=origin-world_pos
    world_pos=origin
    if not delta.is_finite() or delta.length_squared()>1.44 or dt<.00001:
        side=Vector3.ZERO
        return Vector3.INF
    delta.y=.0
    var velocity=delta/dt
    var speed=velocity.length()
    var diff=at-origin
    var high=diff.y
    diff.y=.0
    if speed<.153 or diff.length_squared()>26.6 or absf(high)>1.27:
        side=Vector3.ZERO
        return Vector3.INF
    var dir=velocity/speed
    var right_here=dir.dot(diff)
    if side!=Vector3.ZERO and (dir.dot(ahead)<.587 or diff.dot(ahead)<-.71 or right_here<-.871):
        side=Vector3.ZERO
    if side==Vector3.ZERO:
        if right_here<-.142 or high<-.743:return Vector3.INF
        var closing=velocity-intended
        var time=diff.dot(closing)/maxf(.0001,closing.length_squared())
        if time<-.022 or time>LOOK:return Vector3.INF
        var closest=diff-closing*maxf(.0,time)
        if closest.length_squared()>.733*.733:return Vector3.INF
        # A cat braking in front of Xiaoman should not cut back across
        # her boots on the next frame, including mid-air.
        side=turn(nav,at,diff,dir)
        ahead=dir
        pace=maxf(.0,intended.dot(side))
    var sideways=Vector3(dir.z,.0,-dir.x)
    if sideways.dot(side)<.0:sideways=-sideways
    var need=MARGIN-diff.dot(sideways)
    if need<=.001:
        pace=.0
        return Vector3.ZERO
    var hurry=1.-smoothstep(.75,2.52,right_here)
    pace=minf(minf(sqrt(need*35.),pace+dt*19.4),4.86)
    var stride=minf(need,maxf(hurry*3.96,pace)*dt)
    var out=room(nav,at,sideways,stride)
    var move=sideways*out
    # Keep a little of the approach velocity through the turn, then
    # brake. The paws get the real distance travelled, even at 10 Hz.
    var along=intended.dot(dir)*smoothstep(1.04,2.83,right_here)*dt
    if absf(along)>.0001:
        var at2=at+move
        at2.y=nav.land.floor_y(at2.x,at2.z)
        var facing=signf(along)*dir
        move+=facing*room(nav,at2,facing,absf(along))
    return move
