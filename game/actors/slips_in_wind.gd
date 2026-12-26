extends RefCounted
## The two small pieces of coloured card are the same meshes the
## passengers hold. Draw each colour once as it travels. The destination
## palm keeps moving with the passenger's breathing and catches it.
const UP=Vector3.UP
var cards=[]
var trips=[]
var clock=.0
var span=.0
var hovering=false
var donor=-1
var kind=0
var tucked=Transform3D.IDENTITY
var carried=Transform3D.IDENTITY

func setup(t):
    cards.clear()
    for k in [1,2]:
        var card=t.car.prop("SampleSlip"+str(k),Vector3.ZERO,1.,t.car.root)
        card.hide()
        cards.append(card)
    trips.clear()
    hovering=false

func stow(t):
    for card in cards:
        if is_instance_valid(card):card.hide()
    if not cards.is_empty():
        for p in t.people:
            if p.i>=6:continue
            for j in 2:p.slips[j].visible=p.ticket==j+1 and not p.lent and p.reach>.009
            p.attention=Vector3.ZERO
    trips.clear()
    hovering=false
    kind=0
    donor=-1

func held(p,k):
    var card=p.slips[k-1]
    if p.ticket==k and p.reach>.012:return card.global_transform
    var basis=p.body.global_basis.orthonormalized()*Basis(Vector3.RIGHT,.217)
    var rest=p.body.to_global(Vector3(.0,.964,.344))
    return Transform3D(basis,rest)

func lift(t,i):
    stow(t)
    hovering=true
    donor=i
    kind=t.picks[i]
    clock=.0
    tucked=held(t.people[i],kind)
    carried=tucked
    cards[kind-1].global_transform=tucked

func return_to(t,i):
    if not hovering:return
    var pos=cards[kind-1].global_transform
    span=.229+.082*absf(i-t.focus) if not t.g.prefs.reduced else .157
    trips=[[kind,i,i,pos]]
    hovering=false
    clock=.0

func send(t,swap):
    var a=cards[swap.a-1].global_transform
    trips=[[swap.a,swap.i,swap.j,a]]
    if swap.b:
        var back=held(t.people[swap.j],swap.b)
        trips.append([swap.b,swap.j,swap.i,back])
    hovering=false
    clock=.0
    span=.411+.069*absf(swap.i-swap.j) if not t.g.prefs.reduced else .228

func carry(t,dt,card):
    var cam=t.g.lens.cam
    var next=t.exchange.target
    var destination=donor if next<0 else next
    var basis=cam.global_basis
    var hand=held(t.people[donor],kind)
    var at=hand.origin
    var p=t.people[destination]
    if destination!=donor:at=p.body.to_global(Vector3(.0,1.002,.391))
    # Leave a gap below the other slip, even near the edges of the
    # perspective camera. Aim in screen space at the *raised* depth.
    var hand_point=cam.unproject_position(at)
    var point=hand_point+Vector2(.0,64.)
    if t.drag!=-1 and t.moved:point.x=clampf(t.cursor.x,68.,t.g.ui.W-68.)
    point.y=clampf(point.y,t.g.ui.H*.451,t.g.ui.H*.562)
    var depth=(cam.global_position-at).dot(basis.z)-.643
    var wave=.0 if t.g.prefs.reduced else sin(t.clock*5.583)
    var place=cam.project_position(point,depth)+UP*(.012*wave)
    var lean=clampf((place-carried.origin).dot(basis.x),-.81,.81)
    var rot=basis*Basis(Vector3.BACK,lean*.176+.066*wave)*Basis(Vector3.RIGHT,.056)
    var pose=Transform3D(rot.scaled(Vector3.ONE*1.58),place)
    if t.g.prefs.reduced:return pose
    # The follower runs independently of the ease out of the hand.
    # Applying the ease to last frame's eased pose made a quick flick
    # jump farther per second on a faster screen.
    var move=carried.interpolate_with(pose,1.-exp(-dt*21.8))
    move.origin=carried.origin.move_toward(move.origin,dt*12.7)
    carried=move
    var aim_pose=tucked.interpolate_with(carried,smoothstep(.0,.146,clock))
    aim_pose.origin=card.global_position.move_toward(aim_pose.origin,dt*13.4)
    return aim_pose

func flying(t,trip,n,u):
    var k=trip[0]
    var p=t.people[trip[2]]
    var dest=held(p,k)
    var start=trip[3]
    if t.g.prefs.reduced:
        # Snap to the receiving pose with a small scale pulse.
        var short=dest if u>.44 else start
        short.basis=short.basis.scaled(Vector3.ONE*(1.-.174*sin(u*PI)))
        return short
    var ease=u*u*(3.-2.*u)
    var pose=start.interpolate_with(dest,ease)
    var roll=sin(u*PI)
    var cam=t.g.lens.cam.global_basis
    var rise=.148 if n==0 else -.212
    var range_x=(dest.origin-start.origin).dot(cam.x)
    var gust=sin(u*TAU)*roll
    pose.origin+=cam.z*(roll*(.415 if n==0 else .66))+UP*(rise*roll+.037*gust)
    var turn=signf(range_x)*(-.317*gust+.088*roll)
    var twist=.263*roll if n==0 else -.314*roll
    pose.basis=pose.basis*Basis(Vector3.BACK,turn)*Basis(UP,twist)*Basis(Vector3.RIGHT,.168*gust)
    pose.basis=pose.basis.scaled(Vector3.ONE*(1.+.237*roll))
    return pose

func prepare(t,dt):
    var next=t.exchange.target if hovering else -1
    for p in t.people:
        if p.i>=6:continue
        var lift=.0
        p.attention=Vector3.ZERO
        if hovering:
            if p.i==donor or p.i==next:lift=.947
            var card=cards[kind-1]
            if card.visible and card.global_position.distance_to(p.body.global_position)<3.11:p.attention=card.global_position
        elif trips:
            for trip in trips:
                if p.i!=trip[2] and p.i!=trip[1]:continue
                var card=cards[trip[0]-1]
                if card.visible:p.attention=card.global_position
                lift=maxf(lift,sin(PI*minf(clock/span,1.)) if p.i==trip[2] else .186)
                if p.i==trip[2]:break
        p.lean_in=lerpf(p.lean_in,lift,1.-exp(-dt*10.6))
        if p.lean_in<.001:p.lean_in=.0

func pose(t,dt):
    clock+=dt
    if hovering:
        var card=cards[kind-1]
        card.show()
        t.people[donor].slips[kind-1].hide()
        card.global_transform=carry(t,dt,card)
    elif trips:
        if clock>=span:
            stow(t)
            return
        for i in trips.size():
            var trip=trips[i]
            var k=trip[0]
            var card=cards[k-1]
            card.show()
            for who in [trip[1],trip[2]]:t.people[who].slips[k-1].hide()
            card.global_transform=flying(t,trip,i,clock/span)
