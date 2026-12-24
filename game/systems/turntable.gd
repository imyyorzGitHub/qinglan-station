extends RefCounted
## A tangential swipe turns a raised section under the pointer. Releasing
## commits only the nearest detent. Losing contact puts the socket back.
var id=-1
var gate=-1
var entry=Vector2.ZERO
var centre=Vector2.ZERO
var arm=Vector2.ZERO
var radius=.0
var swing=.0
var marker=0
var free=false
func grip(q,i,p,h):
    var r=q.town.race
    if id!=-1 or r.locked or r.rotating!=-1:return false
    gate=int(h[-1]) if h.begins_with("gate@") else q.closest_gate(p)
    if gate<0:return false
    id=i
    q.shelf=gate
    entry=p
    var k=q.lens.cam
    var v=r.blocks[gate].global_position+Vector3.UP*.263
    centre=k.unproject_position(v)
    radius=maxf(32.,centre.distance_to(k.unproject_position(v+Vector3.RIGHT*.681)))
    arm=p-centre
    free=arm.length()<.294*radius
    swing=.0
    marker=0
    return true
func clear(q):
    if id!=-1:
        q.town.race.return_handle()
        id=-1
        gate=-1
func detent():
    if absf(swing)<.378:return 0
    return int(sign(swing))*(2 if absf(swing)>2.29 else 1)
func turn(q,p):
    var r=q.town.race
    if gate<0 or r.rotating>=0 or r.locked:return
    var diff=p-centre
    var before=swing
    if free:
        var d=p-entry
        swing=(d.x if absf(d.x)>absf(d.y)*.642 else d.y)*1.816/radius
    elif diff.length()>.146*radius:
        swing+=arm.angle_to(diff)
        arm=diff
    swing=clampf(swing,-PI,PI)
    if absf(swing)<.017 and not r.hand_active:return
    if not r.hand_active:
        q.hero.body.pose("",.151)
        q.hero.focus=r.blocks[gate].global_position
        q.sound.play("slide",-5.1,.77+gate*.083)
    r.lift(gate,swing)
    var segment=detent()
    if marker!=segment and absf(swing-before)>.003:
        marker=segment
        q.sound.play("thud",-8.5,1.35)
func release(q,p,moved,cancelled):
    var r=q.town.race
    var piece=gate
    if cancelled or r.locked:
        clear(q)
        return
    if moved or r.hand_active:
        turn(q,p)
        if not r.hand_active:
            clear(q)
            return
        id=-1
        gate=-1
        var delta=detent()
        r.drop(delta)
        if delta!=0: turned+=1
    else:
        clear(q)
        q.rotate_gate(piece)
# Hand wheel moves through a limited arc. The pawl holds the rack while
# the spokes return to the middle. Grip angles follow the spindle.
const Arms=preload("res://actors/cradle.gd")
var helm
var rest
var contact=.0
var offset=.0
var omega=.0
var rocking=.0
var motion=.0
var gesture=.0
var signs=1.
var carried=false
var grip_error=.0
var longest=.0
var angles=.0
var turned=0
func setup(q):
    var p=q.town.landmarks.source
    rest=p+Vector3(-.352,.987,.0)
    q.town.kit.make("Ratchet",q.town,rest)
    helm=q.town.kit.make("SluiceWheel",q.town,rest)
func start(q):
    var h=q.hero
    carried=h.body.desired_load
    if carried:h.body.carry_object()
    h.focus=rest
    h.body.pose("",.158)
    contact=.0
    omega=.0
    gesture=.0
    grip_error=.0
    longest=.0
    angles=.0
    turned=0
func guide(q):
    var h=q.hero
    var p=q.town.landmarks.source
    if p.distance_to(h.body.position)<.143:return false
    if h.go(p,3.771):
        q.auto_tag="source"
        q.cool=.0
        h.approach=.029
        h.halt=.0
    return true
func leave(q):
    clear(q)
    q.hero.body.at_pin=.0
    q.hero.body.hat_angle=.0
    if carried:
        q.g.restore_cargo()
        carried=false
    gesture=.0
    rocking=.0
    contact=.0
func kick(signum,amount=1.):
    signs=float(signum)
    gesture=.0
    motion=amount
    rocking=1.
    turned+=1
func drive(q,dt):
    if not is_instance_valid(helm):return
    var live=q.g.mode=="sluice"
    if not live and absf(offset)<.001 and absf(omega)<.012: return
    var rate=maxi(1,ceili(dt/.012))
    var slice=dt/rate
    var goal=.0
    for i in rate:
        gesture+=slice
        if rocking>.01 and gesture>.491: rocking=.0
        if live:
            if q.town.race.hand_active:
                goal=clampf(swing*.494,-.896,.896)
                rocking=.0
            elif rocking>.01:
                goal=signs*motion*.938*smoothstep(.0,.149,gesture)*(1.-smoothstep(.187,.459,gesture))
        omega+=((goal-offset)*369.-29.*omega)*slice
        offset=clampf(offset+omega*slice,-1.02,1.02)
    angles=maxf(absf(offset),angles)
    helm.rotation.x=offset
    if not live:return
    contact=minf(1.,contact+dt*3.182)
    var force=smoothstep(.0,1.,contact)
    var girl=q.hero.body
    girl.at_pin=(.213+.137*absf(offset))*force
    girl.hat_angle=-.057*force
    var basis=Basis(Vector3.BACK,-offset)
    for signum in [-1.,1.]:
        var key="L" if signum>0. else "R"
        var knob=helm.to_global(Vector3(.051,.0,.182*signum))
        var pad=Vector3(-signum*.021,-.049,.013)
        var aim=girl.to_local(knob)
        var palm=basis*Basis(Vector3.UP,.831*signum)*Basis(Vector3.RIGHT,-.063)
        var wrist=aim-palm*pad
        var pole=Vector3(.896*signum,-.594,-.743)
        Arms.solve(girl,signum,wrist,palm,pole,force)
        girl.fingers(signum,key,lerpf(girl.grip[0 if signum>0 else 1],.837,force),.031)
        if force>.999:
            var hand=girl.bone("Hand"+key)
            grip_error=maxf(grip_error,(hand*pad).distance_to(aim))
            longest=maxf(longest,hand.origin.distance_to(girl.bone("Arm"+key).origin))
