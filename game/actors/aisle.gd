extends RefCounted
## A small reciprocal sidestep for simultaneous requests and for the
## walk from the queue. Both people see the same frame of movement.
const GAP=.467
const REACT=.241
const FURNITURE=[Vector2(-1.575,.017),Vector2(-.533,-.838),Vector2(.533,-.838),Vector2(1.575,.017),Vector2(-1.621,-1.087)]
static func keep_out(person):
    var table=person.table
    var local=table.root.to_local(person.body.position)
    var v=Vector2(local.x,local.z)
    if absf(v.x)>2.44 or absf(v.y)>1.98:return
    var surface=v.clamp(Vector2(-1.255,-.5),Vector2(1.255,.5))
    var diff=v-surface
    if diff.length_squared()<.188*.188:
        v=surface+diff.normalized()*.188
    for chair in FURNITURE:
        var delta=v-chair
        if delta.length_squared()<.41*.41:
            v=chair+delta.normalized()*.41
    person.body.position=table.floor_at(Vector3(v.x,0.,v.y))
static func shift(person,amount):
    person.body.position+=amount
    keep_out(person)
    # A passer-by can occupy an intermediate corner. Steer towards
    # the next one once the original corner has been cleared.
    var p=person.p
    if p.cursor<p.path.size()-1:
        var target=p.path[p.cursor]
        if target.distance_squared_to(person.body.position)<.233*.233:
            p.cursor+=1
static func space(guests,dt):
    var n=guests.size()
    for rep in 4:
        for i in n:
            var a=guests[i]
            var free_a=a.step=="walking"
            for j in i:
                var b=guests[j]
                var free_b=b.step=="walking"
                if not free_a and not free_b:continue
                var d=a.body.position-b.body.position
                d.y=.0
                if d.length_squared()>1.53*1.53:continue
                var pull=Vector3.ZERO
                if rep==0:
                    var v=(d-(a.before-b.before))/maxf(.0001,dt)
                    v.y=.0
                    var closing=-v.dot(d)
                    if closing>.031:
                        var t=clampf(closing/maxf(.001,v.length_squared()),.0,REACT)
                        var sep=d+v*t
                        if sep.length_squared()<.534*.534:
                            var side=Vector3(-v.z,.0,v.x).normalized()
                            if side.dot(d)<-.002:side=-side
                            pull=side*(.534-sep.length())*minf(.797,dt*7.861)
                var overlap=GAP-(d+pull).length()
                if overlap>.0:pull+=(d+pull).normalized()*overlap
                if pull.length_squared()<.000001:continue
                if free_a:shift(a,pull*(.5 if free_b else 1.))
                if free_b:shift(b,-pull*(.5 if free_a else 1.))
    for person in guests:
        if person.step!="walking":continue
        var delta=person.body.position-person.before
        delta.y=.0
        if delta.length_squared()>dt*dt*.071:
            var yaw=atan2(delta.x,delta.z)
            var adjust=clampf(wrapf(yaw-person.body.rotation.y,-PI,PI),-.76,.76)
            person.body.rotation.y+=adjust*(1.-exp(-dt*4.11))
