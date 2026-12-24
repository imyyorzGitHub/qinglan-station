extends RefCounted
## The pitch is uniform. With a square grid every closed path has even
## length, so two meshing wheels always spin in opposite directions.
const HUB=7
const LOCKS=[0,4,14,10]
const PINS=[6,8,2,12,5,9,1,3,11,13]
const LIMIT=5
var picked=[]
var turning=[]
var active=[]
var answers=[]
var count=0
var order=[]
static func adjacent(i,j):
    return absi(i%5-j%5)+absi(i/5-j/5)==1
static func handedness(i):
    return 1 if (i+1)%2==0 else -1
static func linked(parts):
    var found=[HUB]
    var i=0
    while i<found.size():
        var at=found[i]
        for v in parts:
            if v not in found and adjacent(at,v): found.append(v)
        i+=1
    return found
func setup(n):
    active=LOCKS.slice(0,n)
    picked.clear()
    order.clear()
    answers.clear()
    for mask in 1<<PINS.size():
        var trial=[]
        for k in PINS.size():
            if mask&(1<<k): trial.append(PINS[k])
        if trial.size()<4 or trial.size()>LIMIT: continue
        var turning_set=linked(active+trial)
        var solved=true
        for lock in active:
            if lock not in turning_set:
                solved=false
                break
        if solved: answers.append(trial)
    recalc()
func recalc():
    turning=linked(active+picked)
    count=0
    for v in active:
        if v in turning: count+=1
func left():
    return LIMIT-picked.size()
func won():
    return count==active.size()
func update(i,j=-1):
    if i not in PINS or won(): return false
    if j==i: j=-1
    if j!=-1:
        if j not in PINS or j in picked or i not in picked: return false
    elif i not in picked and left()==0: return false
    order.append(picked.duplicate())
    if order.size()>96: order.pop_front()
    if j==-1 and i in picked: picked.erase(i)
    elif j==-1: picked.append(i)
    else: picked[picked.find(i)]=j
    recalc()
    return true
func undo():
    if order.is_empty() or won(): return false
    picked=order.pop_back()
    recalc()
    return true
func return_all():
    if picked.is_empty() or won(): return false
    order.append(picked.duplicate())
    picked=[]
    recalc()
    return true
func suggest():
    # Minimise the number of toggles from this child's current work,
    # then prefer extending a powered path over starting an isolated one.
    if won(): return -1
    var closest=[]
    var distance=99
    for solution in answers:
        var d=solution.size()+picked.size()
        for v in solution:
            if v in picked: d-=2
        if d<distance:
            closest=solution
            distance=d
    for i in picked:
        if i not in closest and i not in turning: return i
    if left()>0:
        for v in closest:
            if v in picked: continue
            for u in turning:
                if adjacent(u,v): return v
    for v in picked:
        if v not in closest: return v
    for v in closest:
        if v not in picked: return v
    return -1
func autoloaded_model():
    # Re-establish the moving town display after a saved visit. It costs no
    # additional pastry and does not change the player's hand during a game.
    picked=answers[0].duplicate()
    recalc()

