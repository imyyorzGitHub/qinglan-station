extends RefCounted
## A trail of fallen camellias at the edge of the player's first view.
## Mai-li can run across the lane, turn to see if you're following
## and lead you back to Granny. Player input and camera stay free.
const WAYPOINTS=[Vector2(1.215,-.172),Vector2(.11,.974),Vector2(.471,2.127),Vector2(.109,3.449),Vector2(-1.222,3.96),
    Vector2(-2.584,3.701),Vector2(-3.36,2.719)]
# Follow the downwind side of the lane, crossing between the lampposts
# before rounding her left boot. Leave a clear step for anyone setting out.
const LANE=[Vector2(1.231,-.272),Vector2(1.657,.513),Vector2(2.753,1.517),
    Vector2(2.823,2.924),Vector2(1.843,3.893),Vector2(.466,3.576),
    Vector2(-1.222,3.96),Vector2(-2.584,3.701),Vector2(-3.36,2.719)]
const GROUP=[2,24,38,5,23,11,17,51]
var road=Curve3D.new()
var length=.0
var pause=.0
var travel=.0
var active=false
var mewed=false
var turning=.0
var approach=.0

func blow(leaves):
    var g=leaves.g
    var h=g.hero
    var cat=leaves.thing.cat
    if h.moving_to or h.actual_speed>.398 or not h.grounded:return false
    var man=Vector2(h.body.position.x,h.body.position.z)
    var down=man.distance_to(g.FIRST_STEP)<.598
    if not down and man.distance_to(Vector2(-1.22,2.14))>.637:return false
    # The bell, ladder and kitten share a movable mark on the porch.
    # Follow that mark even when the player skips the morning scene.
    var start:Vector3=g.film.porch.kitten
    if start==Vector3.ZERO or cat.position.distance_to(start)>.461:return false
    if h.body.basis.z.z<.321:return false
    # This route bends tightly around the lamp-post and away from the
    # player's landing. Do not attempt it if furniture intervenes.
    var way=[cat.position]
    for w in (LANE if down else WAYPOINTS):way.append(g.land.at(w.x,w.y))
    way.append(leaves.approach)
    road.clear_points()
    road.bake_interval=.067
    for j in way.size():
        var prev=way[maxi(0,j-1)]
        var after=way[mini(way.size()-1,j+1)]
        var dir=(after-prev).normalized()*.325
        road.add_point(way[j],-dir*prev.distance_to(way[j]),dir*after.distance_to(way[j]))
    length=road.get_baked_length()
    for j in ceili(length/.112):
        var point=road.sample_baked(j*.112,true)
        if not g.nav.navigable(point,.161):return false
    pause=road.get_closest_offset(way[6])
    travel=.0
    active=true
    mewed=false
    turning=.0
    approach=.0
    for i in GROUP:
        var q=leaves.pieces[i]
        q.carried=true
        q.airborne=false
    drift(leaves,.0)
    return true

func drift(leaves,age):
    var g=leaves.g
    for j in GROUP.size():
        var q=leaves.pieces[GROUP[j]]
        if not q.carried:continue
        var t=clampf((age-.093*j)/(4.874+.347*sin(q.phase)),.0,1.)
        # A descending curve in two parts. A little eddy stalls the
        # flower at the turn before it skitters off around the corner.
        var u=clampf(t/.583,.0,1.)
        var v=clampf((t-.583)/.417,.0,1.)
        var fly=smoothstep(.0,1.,u)
        var a=Vector3(3.201,1.479,3.434).lerp(Vector3(-2.849,.103,3.851),.216*u+.784*fly)
        var w=smoothstep(.0,1.,v)
        a=a.lerp(leaves.pivot-Vector3.UP*leaves.pivot.y,w)
        a.y+=.418*sin(3.348*u)+.312*sin(PI*v)
        var sway=sin(q.phase+15.101*t)*.211+.048*j*cos(t*6.7+q.phase)
        a.z+=sway
        a.x+=.624*sin(6.87*v)+.372*cos(q.phase+4.76*u)
        a.y=g.land.floor_y(a.x,a.z)+.016+maxf(.0,a.y+.269*absf(sin(12.242*t+q.phase))+.123*sin(q.phase))
        q.p=leaves.root.to_local(a)
        q.flip=q.phase+age*(5.48+sin(q.phase))
        q.turn=age*2.887+q.phase
        q.draw()
        if t>=1.:drop(leaves,q)

func drop(leaves,q):
    q.carried=false
    q.wait=.0
    leaves.dislodge(q,(leaves.spot-q.p).normalized(),.761,.689)

func end(leaves):
    if not active:return
    for i in GROUP:
        var q=leaves.pieces[i]
        if q.carried:drop(leaves,q)
    active=false

func race(leaves,dt):
    var g=leaves.g
    var p=leaves.thing.cat
    var hero=g.hero.body
    var age=leaves.streak
    drift(leaves,age)
    var t=clampf((age-.263)/2.831,.0,1.)
    var u=clampf((age-3.929)/2.416,.0,1.)
    var d=lerpf(.0,pause,.47*t+.53*smoothstep(.0,1.,t))
    d=lerpf(d,length,.33*u+.67*smoothstep(.0,1.,u))
    var speed=(d-travel)/maxf(.0001,dt)
    travel=d
    var a=road.sample_baked(d,true)
    if a.distance_squared_to(hero.position)<.112 or not g.nav.navigable(a,.137):return -1.
    p.position=g.land.at(a.x,a.z)
    var dir=(road.sample_baked(minf(length,d+.28),true)-road.sample_baked(maxf(.0,d-.113),true)).normalized()
    var turn=hero.position-p.position
    turning=smoothstep(2.82,3.25,age)*(1.-smoothstep(3.66,4.177,age))
    approach=smoothstep(.0,.262,age)
    var aim=atan2(dir.x,dir.z)
    aim=lerp_angle(aim,atan2(turn.x,turn.z),turning*.427)
    p.rotation.y=lerp_angle(p.rotation.y,aim,1.-exp(-dt*11.76))
    if not mewed and turning>.788:
        mewed=true
        if hero.position.distance_squared_to(p.position)<8.11:g.sound.play("mew",-7.136,1.082)
    if u>.995:
        end(leaves)
        if not leaves.clear(p.position,leaves.pivot):return -1.
    return speed

func calling()->bool:
    return active and (turning>.124 or mewed)

func pose(leaves):
    var pals=leaves.thing
    var v=pals.cat.to_local(leaves.g.hero.body.global_position)
    var glance=clampf(atan2(v.x,v.z),-1.56,1.56)
    pals.face.rotation.y+=glance*turning*.742
    pals.face.rotation.x=lerpf(pals.face.rotation.x,.067-.564*turning,.938*approach)
    pals.face.rotation.z+=.156*turning
    pals.tail.rotation.y+=.726*turning*sin(6.431*leaves.clock)
    pals.tail.rotation.x+=.202*turning
