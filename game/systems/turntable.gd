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
        q.hero.body.pose("pull",.579)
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
        r.drop(detent())
    else:
        clear(q)
        q.rotate_gate(piece)
