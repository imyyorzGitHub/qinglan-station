extends RefCounted
## The coordinates refer to the little gold pin, in millimetres. Quantise on
## release, including the rotation. Saved arrangements survive a switch from
## the finger-sized interface to an ultra-wide monitor without drifting.
const NAMES=["白雏菊","虞美人","金蜡菊","星辰花","香豌豆","矢车菊"]
const DYES=["莓果红","松石绿","蜂蜜金","海水蓝"]
const THREAD=[Color("d93546"),Color("249681"),Color("f8af32"),Color("3776cd")]
const MAXIMUM=5
const REACH=Vector2(.103,.068)
const MIDDLE=Vector2(.0,.101)
const PLACES=[Vector2(.0,.139),Vector2(-.067,.103),Vector2(.066,.104),Vector2(-.034,.059),Vector2(.037,.061)]
const RADIANS=.261799388
var flowers=[]
var colour=0
var active=-1
var edits=[]
var undone=[]
func arrangement():
    return [] if flowers.is_empty() else [colour,flowers.duplicate(true)]
static func clean(row,lo,hi):
    return typeof(row) in [TYPE_FLOAT,TYPE_INT] and row>=lo and row<=hi and int(row)==row
static func point(row):
    return Vector2(row[1],row[2])*.001
static func valid(d):
    if not d is Array:return false
    if not d:return true
    if d.size()!=2 or not clean(d[0],0,DYES.size()-1) or not d[1] is Array:return false
    if d[1].size()<1 or d[1].size()>MAXIMUM:return false
    var targets=[]
    for p in d[1]:
        if not p is Array or p.size()!=4 or not clean(p[0],0,NAMES.size()-1):return false
        if not clean(p[1],-103,103) or not clean(p[2],33,169) or not clean(p[3],0,23):return false
        var v=point(p)
        if ((v-MIDDLE)/REACH).length()>1.012:return false
        for q in targets:
            if q.distance_to(v)<.043:return false
        targets.append(v)
    return true
func setup(old):
    edits.clear()
    undone.clear()
    colour=0
    flowers=[]
    if old:
        colour=int(old[0])
        for f in old[1]:flowers.append([int(f[0]),int(f[1]),int(f[2]),int(f[3])])
    active=flowers.size()-1
func remember():
    edits.append([colour,flowers.duplicate(true),active])
    if edits.size()>36:edits.pop_front()
    undone.clear()
func undo(reverse=false):
    var other=edits if reverse else undone
    var from=undone if reverse else edits
    if not from:return false
    other.append([colour,flowers,active])
    var old=from.pop_back()
    colour=old[0]
    flowers=old[1]
    active=old[2]
    return true
func reset():
    if not flowers:return false
    remember()
    flowers=[]
    active=-1
    return true
func remove(index):
    if index<0 or index>=flowers.size():return false
    remember()
    flowers.remove_at(index)
    active=mini(index,flowers.size()-1)
    return true
func ribbon(n):
    if n==colour:return false
    remember()
    colour=posmod(n,DYES.size())
    return true
func rotate(n):
    if active<0:return false
    remember()
    flowers[active][3]=posmod(flowers[active][3]+n,24)
    return true
static func clamp_point(v):
    var unit=((v-MIDDLE)/REACH).limit_length(.998)
    return MIDDLE+REACH*unit
func clear(v,except,r=.0449):
    for i in flowers.size():
        if i!=except and v.distance_to(point(flowers[i]))<r:return false
    return true
func place(requested=Vector2.INF,except=-1):
    if requested==Vector2.INF:
        for p in PLACES:
            if clear(p,except,.056):return p
        requested=MIDDLE
    var aim=clamp_point(requested)
    if clear(aim,except):return aim
    # Find a pocket for this bloom rather than teleporting the others.
    # Favour the player's hand over a formally optimal packing.
    for j in range(1,19):
        for i in 16:
            var v=clamp_point(aim+Vector2.from_angle(TAU*i/16.+.171*j)*(.006*j))
            if clear(v,except):return v
    if except>=0:return point(flowers[except])
    return Vector2.INF
func set_head(type,where=Vector2.INF,index=-1,commit=true):
    if type<0 or type>=NAMES.size() or index>=flowers.size():return false
    if index<0 and flowers.size()>=MAXIMUM:return false
    var v=place(where,index)
    if v==Vector2.INF:return false
    var spin=flowers[index][3] if index>=0 else posmod(1+5*flowers.size(),24) if type!=3 else 0
    var row=[type,roundi(v.x*1000.),roundi(v.y*1000.),spin]
    if index>=0 and flowers[index]==row:return false
    if commit:remember()
    if index<0:
        flowers.append(row)
        active=flowers.size()-1
    else:
        flowers[index]=row
        active=index
    return true
func nudge(delta,commit=true):
    if active<0:return false
    var v=point(flowers[active])
    var q=clamp_point(v+delta)
    if not clear(q,active,.044):return false
    return set_head(flowers[active][0],q,active,commit)
