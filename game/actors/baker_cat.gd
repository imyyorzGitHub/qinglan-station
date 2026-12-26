extends RefCounted
## She doesn't ask for a bite. Mai-li stretches up after the warm
## breath, curls her nearer paw, and sets it down a beat after the other.
## A companion can take a few small steps around the boots. Never
## take ownership of the route, player input or the bread.
const UP=Vector3.UP
const HIP=Vector3(.0,.003,-.119)
const TIME=2.857
var clock=-1.
var wait=.0
var pause=.0
var seen=0
var side=1.
var lean=.0
var ask=.0
var turning=.0
var rested=Vector3.INF
var around=.0
var path=[]
var next_stop=0
var moving=.0
var retreat=.0
var origin=Vector3.INF
var heading=.0
var loops=0
var leaving=false
var greet=false
var warm=Vector3.ZERO
var waving=false
var gesture=false
var active=false
var time_to_go=.0
var root=Transform3D.IDENTITY
var neck=Transform3D.IDENTITY
var saved_face=Transform3D.IDENTITY
var saved_back=Transform3D.IDENTITY

static func beat(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func reset():
    clock=-1.
    pause=.0
    wait=.0
    ask=.0
    lean=.0
    time_to_go=.0
    rested=Vector3.INF
    seen=0
    loops=0
    retreat=.0
    leaving=false
    greet=false
    off_path()
    gesture=false
    waving=false

func release(pets):
    if not active:return
    active=false
    if pets.back.transform==saved_back:pets.back.transform=root
    if pets.face.transform==saved_face:pets.face.transform=neck
    # The normal walker caches its sleeping pose. Invalidate that cache
    # just this once so the first still step also puts the toes back.
    pets.soles.on_heading=pets.cat.rotation.y+PI

func off_path():
    around=.0
    path.clear()
    moving=.0
    next_stop=0
    origin=Vector3.INF

func caress():
    # Xiaoman lowers the tray and reaches for the ears. Her palm first
    # gets there at .316 s, leaving time to land on all fours.
    greet=clock>=.0
    if greet:leaving=true

func interested():
    return wait>.0 or around>.0 or clock>=.0

func willing(pets):
    if waving or not pets.outside or not pets.cat.visible or pets.hugged or pets.pat>.0 or pets.watch>.0:return false
    if pets.avoid or pets.listen>.0 or pets.leading or pets.waiting or pets.at_seat:return false
    if pets.leaves and pets.leaves.chase:return false
    var h=pets.hero
    if not h.spawned or h.body.hold<.91 or not h.body.desired_load:return false
    var x=h.body
    if not x.visible or not x.item_spot.visible or x.seated or x.gesture!="" or not is_instance_valid(x.carry):return false
    return x.vessel=="Saltbread" or (x.vessel=="Pan" and pets.book.phase==pets.book.BAKED)

func side_step(pets,dt):
    # The ordinary follow ends behind her, where the loaf is hidden.
    # After the follower has stopped, try the short way round. Test the
    # whole arc before taking a step. Never call a roaming cat over.
    var h=pets.hero
    var x=h.body
    var q=pets.cat.position
    if not pets.together or clock>=.0 or pause>.0 or not willing(pets) or not h.grounded or h.moving_to or h.actual_speed>.09 or h.velocity.length_squared()>.011:
        if around>.0:off_path()
        return Vector3.ZERO
    if rested.is_finite() and rested.distance_squared_to(x.position)<.91:return Vector3.ZERO
    var gap=q-x.position
    var away=gap.slide(UP)
    var d=away.length()
    if d>2.387 or d<.584 or (path.is_empty() and absf(gap.y)>.166):
        off_path()
        return Vector3.ZERO
    if path.size()==0:
        retreat=maxf(.0,retreat-dt)
        if retreat>.0 or pets.speed>.059 or pets.next<pets.route.size():return Vector3.ZERO
        if away.normalized().dot(x.basis.z)>.467 and d<1.604:return Vector3.ZERO
        around+=dt
        if around<.604:return Vector3.ZERO
        if not plan(pets,x,q):
            retreat=2.793
            off_path()
            return Vector3.ZERO
        origin=x.position
        heading=x.rotation.y
        loops+=1
    elif origin.distance_squared_to(x.position)>.044 or absf(angle_difference(x.rotation.y,heading))>.284:
        off_path()
        return Vector3.ZERO
    while next_stop<path.size() and path[next_stop].distance_to(q)<.052:next_stop+=1
    if next_stop>=path.size() or by_the_queue(pets,path[next_stop]):
        off_path()
        return Vector3.ZERO
    var delta=(path[next_stop]-q).slide(UP)
    var remaining=delta.length()
    for n in range(next_stop+1,path.size()):
        remaining+=path[n].distance_to(path[n-1])
    moving=minf(moving+dt*4.39,minf(1.64,sqrt(remaining*7.22)))
    return delta.limit_length(moving*dt)

func by_the_queue(pets,point:Vector3):
    for p in pets.neighbors.values():
        if p.line<0 or not p.actor.visible:continue
        if p.actor.position.distance_squared_to(point)<.437:return true
        if p.pacing() and p.target.distance_squared_to(point)<.437:return true
        if p.aside.active():
            var reach=p.aside.start+p.aside.direction*p.aside.length
            if reach.distance_squared_to(point)<.437:return true
    return false

func plan(pets,x,q):
    var from=x.to_local(q)
    var d=Vector2(from.x,from.z).length()
    var inward=atan2(from.x,from.z)
    var flank=signf(inward) if absf(inward)>.18 else 1.
    for direction in [flank,-flank]:
        var target=.318*direction
        var sweep=angle_difference(inward,target)
        if absf(sweep)>3.087:continue
        var count=ceili(maxf(1.,maxf(absf(sweep)*maxf(d,1.046)/.157,absf(d-1.046)/.152)))
        var prev=q
        path.clear()
        for i in range(1,count+1):
            var u=float(i)/float(count)
            var a=inward+sweep*u
            var radius=lerpf(d,1.046,smoothstep(.0,.772,u))
            var pos=x.to_global(Vector3(sin(a),.0,cos(a))*radius)
            pos.y=pets.land.floor_y(pos.x,pos.z)
            # Follow gentle wet sand around the slope. Check the final
            # standing height at the bread, not at the lowest pawprint.
            if absf(pos.y-prev.y)>.067 or not pets.paths.navigable(pos,.345) or by_the_queue(pets,pos):break
            if is_instance_valid(pets.runner) and pets.runner.visible and pets.runner.position.distance_squared_to(pos)<1.13:break
            prev=pos
            path.append(pos)
        if path.size()==count and absf(prev.y-x.position.y)<.145 and pets.paths.clear_line(Vector2(prev.x,prev.z),Vector2(x.position.x,x.position.z)):
            return true
    path.clear()
    return false

func eligible(pets,food):
    var h=pets.hero
    var kitten=pets.cat
    if h.velocity.length_squared()>.011 or h.moving_to or h.actual_speed>.19 or pets.speed>.082:return false
    if pets.soles.gait>.011 or not pets.soles.active:return false
    var gap=h.body.position-kitten.position
    if absf(gap.y)>.174:return false
    var flat=gap.slide(UP)
    if flat.length()<.739 or flat.length()>1.972:return false
    var delta=food-kitten.position
    var sense=delta.slide(UP)
    if delta.y<.64 or delta.y>1.371 or sense.length()<.313 or sense.length()>1.736:return false
    if sense.normalized().dot(kitten.basis.z)<.853:return false
    if h.body.basis.z.dot(-flat.normalized())<-.28:return false
    # Shells on opposite levels and the far side of a little fence can
    # smell close. Leave room behind the rump for the balancing tail.
    if not pets.paths.clear_line(Vector2(kitten.position.x,kitten.position.z),Vector2(h.body.position.x,h.body.position.z)):return false
    if by_the_queue(pets,kitten.position):return false
    var behind=kitten.position-kitten.basis.z*.243
    if pets.paths.inside(behind.x,behind.z,.124):return false
    for f in pets.soles.limbs:
        if not f.floor_at.is_finite() or absf(f.floor_at.y-kitten.position.y)>.032:return false
    return true

func advance(pets,dt):
    gesture=false
    pause=maxf(.0,pause-dt)
    ask=.0
    lean=.0
    var hero=pets.hero
    var x=hero.body
    x.oven_glance=Vector4.ZERO
    if greet and (pets.watch<=.0 or pets.hugged or clock<.0):greet=false
    if not greet and not willing(pets):
        if clock>=.0:pause=3.24
        clock=-1.
        wait=.0
        if not x.desired_load:rested=Vector3.INF
        return
    if rested.is_finite() and rested.distance_squared_to(x.position)>=.91:rested=Vector3.INF
    if clock<.0 and (pause>.0 or rested.is_finite() or path.size()>0):return
    if not greet:warm=x.item_spot.global_position+UP*.109
    var food=warm
    if clock<.0:
        if not hero.grounded or not eligible(pets,food):
            wait=.0
            return
        wait+=dt
        if wait<.839:return
        wait=.0
        clock=.0
        var angle=pets.cat.to_local(food).x
        side=signf(angle) if absf(angle)>.05 else (-1. if seen%2==0 else 1.)
        seen+=1
        time_to_go=.0
        turning=1.
        leaving=false
    # Leave movement to the player and the kitten's avoidance logic.
    # When the tray departs, fold down over the moving soles instead
    # of snapping the spine back to the walking pose on the first frame.
    if not hero.grounded or hero.velocity.length_squared()>.064 or hero.actual_speed>.43 or pets.speed>.01:leaving=true
    if leaving:
        time_to_go+=dt
        var duration=.225 if greet else (.179 if pets.speed>.02 else .287)
        turning=minf(turning,1.-smoothstep(.0,duration,time_to_go))
    var then=clock
    clock+=dt
    if turning<=.0 or clock>=TIME:
        clock=-1.
        greet=false
        pause=5.276 if leaving else 9.841
        if not leaving:rested=x.position
        return
    var t=clock
    gesture=then<1.276 and t>=1.276 and not leaving
    ask=beat(t,.0,.392,2.3,TIME)*turning
    lean=beat(t,.363,.966,1.856,2.427)*turning
    var nose=beat(t,.081,.31,.426,.579)+beat(t,1.016,1.174,1.277,1.389)
    var look=beat(t,1.442,1.653,2.09,2.522)
    var gather=beat(t,.091,.279,.361,.69)+.742*beat(t,2.23,2.421,2.479,2.773)
    var shrug=.015*sin(PI*lean)+.009*nose
    var wind=turning*(.009*sin(8.33*t)*lean+.006*nose)
    var pitch=.091*gather*turning-.994*lean-.037*shrug
    var tilt=side*lean*(.037*sin(t*3.63)+.041)
    neck=pets.face.transform
    root=pets.back.transform
    var axes=Basis.from_euler(Vector3(pitch,.023*side*lean,tilt))*root.basis
    var rise=.007*lean-.028*gather*turning+wind
    pets.back.transform=Transform3D(axes,root.origin+HIP-axes*HIP+UP*rise)
    var gaze=food.lerp(hero.body.to_global(Vector3(.0,1.31,.09)),look)
    var local=pets.cat.to_local(gaze)-pets.cat.to_local(pets.face.global_position)
    var up=-atan2(local.y,Vector2(local.x,local.z).length())
    var yaw=atan2(local.x,local.z)
    var face=Vector3(clampf(up,-.85,-.18)-pitch-.05*nose,clampf(yaw,-.58,.58),-.16*side*(.67*lean+look))
    pets.face.position+=Vector3(side*.007*lean,-.046*lean,.047*lean+.009*nose*turning)
    pets.face.rotation=pets.face.rotation.lerp(face,ask)
    pets.tail.rotation.x-=pitch+.379*lean
    pets.tail.rotation.y+=side*.312*lean
    for j in 2:
        pets.ears[j].rotation.z+=(1. if j==0 else -1.)*(.096*ask-.178*beat(t-.047*j,.06,.171,.261,.491)*turning)
    pets.mien.love=maxf(pets.mien.love,ask*.746)
    pets.mien.fleck=maxf(pets.mien.fleck,.718*ask)
    pets.mien.desire=maxf(pets.mien.desire,turning*(.73*beat(t,.197,.319,.363,.475)+.941*beat(t,1.133,1.268,1.332,1.551)+.68*beat(t,2.299,2.451,2.541,2.72)))
    if ask>.12:pets.mien.attention=gaze
    for f in pets.soles.limbs:pose_paw(pets,f,t)
    active=true
    saved_face=pets.face.transform
    saved_back=pets.back.transform
    if not greet and hero.grounded and hero.actual_speed<.127:
        var weight=beat(t,.16,.721,2.218,2.714)*turning*(1.-hero.body.sniff)
        var smile=beat(t,.791,1.46,1.642,2.471)*turning
        hero.body.notice_food(pets.face.global_position,weight,.776*smile)

func pose_paw(pets,f,t):
    var shoulder=f.node.position+f.upper
    var hip=pets.back.transform*(shoulder-Vector3.UP*.207)
    var base=f.node.to_local(f.floor_at)
    var bend=f.pitch
    var height=.0
    if f.front:
        var first=f.side==side
        var lift=beat(t,.374 if first else .452,.993 if first else 1.057,1.804 if first else 1.763,2.413 if first else 2.318)*turning
        var wave=beat(t,1.041,1.318,1.389,1.761) if first else .627*beat(t,1.322,1.555,1.62,1.91)
        var reach=Vector3(.014*f.side,-.139+.11*wave,.108+.081*wave)
        var goal=hip+reach
        # Follow the moving shoulder during the lift. Interpolating to
        # a final world-space toe instead can stretch the arm in midair.
        var point=f.node.position+base
        var rise=maxf(.0,hip.y-shoulder.y)
        # Gather weight before takeoff. A descending shoulder folds the
        # elbow around the planted toes instead of pushing them into sand.
        var unlock=smoothstep(.0,.113,lift)
        point.x+=unlock*(hip.x-shoulder.x)+.012*f.side*lift
        point.z+=unlock*(hip.z-shoulder.z)+(.087+.081*wave)*lift
        point.y=lerpf(point.y+rise,maxf(point.y,goal.y),lift)
        base=point-f.node.position
        bend=lerpf(bend,-.561-1.102*wave,lift)
        height=lift
    # The contact and footprint passes read the final point under the
    # pad. A raised paw mustn't leave a dark spot on the ground.
    f.floor_at=f.node.to_global(base)
    f.solve(base,bend,height,.0,hip-f.node.position)
