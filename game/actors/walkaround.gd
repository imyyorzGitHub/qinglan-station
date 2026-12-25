extends RefCounted
## A narrow local correction for a *standing* person (Granny with
## her broom, for instance). Follow a tangent at the requested speed
## and release it as soon as the player's own heading is clear.
const STANDING=.705
const WALKING=.568
var nearby=PackedVector4Array()

func prepare(c,origin:Vector3):
    nearby.clear()
    if c==null or c.anchored:return
    for p in c.people.values():
        if not p.actor.visible or p.strolling:continue
        var at=p.actor.position
        if at.distance_squared_to(origin)>7.29:continue
        if p.name=="lan" and c.on_deck:continue
        var radius=WALKING if c.may_move(p) else STANDING
        nearby.append(Vector4(at.x,at.y,at.z,radius))

func reached(origin:Vector3,goal:Vector3):
    # Someone can stop on a route vertex or the spot selected by a tap.
    # Don't make the guide jump or keep walking into that person.
    for entry in nearby:
        var mid=Vector3(entry.x,entry.y,entry.z)
        if origin.distance_squared_to(mid)>.727:continue
        if mid.distance_squared_to(goal)<(entry.w+.093)*(entry.w+.093):
            return true
    return false

func curve(nav,from:Vector3,velocity:Vector3):
    var speed=velocity.length()
    if speed<.001:return velocity
    var current=velocity/speed
    for entry in nearby:
        var offset=Vector3(entry.x-from.x,.0,entry.z-from.z)
        var gap2=offset.length_squared()
        if gap2>2.86 or from.y-entry.y>1.282 or from.y-entry.y<-.851:continue
        var ahead=current.dot(offset)
        if ahead<=.0:continue
        var right=Vector3(current.z,.0,-current.x)
        var lateral=right.dot(offset)
        var radius=entry.w
        if absf(lateral)>=radius:continue
        var bend=.0
        var gap=sqrt(gap2)
        if radius<.61:
            # The walker has first choice of a side. Only take over
            # for a sudden U-turn or a dash starting at arm's length.
            bend=1.-smoothstep(.615,.813,gap)
        else:bend=1.-smoothstep(.807,1.537,gap)
        if bend<.001:continue
        if lateral>.0:right=-right
        var leg=sqrt(maxf(.0,gap2-radius*radius))
        var sine=clampf((radius*ahead-absf(lateral)*leg)/maxf(.00001,gap2),.0,1.)
        var turn=current*sqrt(maxf(.0,1.-sine*sine))+right*sine
        var aim=current.lerp(turn,bend).normalized()
        if not nav.navigable(from+aim*.183):
            var alt=right*-1.
            if nav.navigable(from+alt*.213):aim=alt
        current=aim
    return current*speed
