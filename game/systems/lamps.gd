extends RefCounted
## The service is a set covering problem measured on the model itself.
## Plan distances are horizontal. The source and the cup rims retain
## their own heights in the lighting and hand animation.
const PADS=[Vector2(-2.032,1.267),Vector2(-2.032,.081),Vector2(-1.991,-.927),
    Vector2(-.756,-.907),Vector2(.0,-.907),Vector2(.756,-.907),
    Vector2(1.991,-.927),Vector2(2.032,.081),Vector2(2.032,1.267)]
const CUPS=[Vector2(-2.45,1.284),Vector2(-2.45,-.004),Vector2(-1.842,-1.329),
    Vector2(-.619,-1.329),Vector2(.619,-1.329),Vector2(1.842,-1.329),
    Vector2(2.45,-.004),Vector2(2.45,1.284)]
const NAMES=["阿珠","陶叔","顾先生","外婆","妈妈","阿穗","阿浦","小满"]
const WHO=["zhu","tao","gu","lin","lan","su","pu","man"]
const RADIUS=1.6
const FULL=255
const LIMIT=3
const TRAY=.765
const BRASS=.782
const BOOTH=.498

static func xyz(v:Vector2,height=.0):
    return Vector3(v.x,height,v.y)

static func angle(i:int):
    return PI*.5 if i<2 else -PI*.5 if i>5 else .0

static func chair(i:int):
    return xyz(CUPS[i])-Basis(Vector3.UP,angle(i)).z*BOOTH

static func mask(slot:int):
    var seats=0
    for k in CUPS.size():
        if PADS[slot].distance_squared_to(CUPS[k])<=RADIUS*RADIUS:
            seats|=1<<k
    return seats

static func cover(row):
    var seats=0
    for p in row:
        if p>=0:seats|=mask(p)
    return seats

static func count(mask1:int):
    var lit=0
    while mask1:
        mask1&=mask1-1
        lit+=1
    return lit

static func all_plans():
    var plans=[]
    for a in PADS.size()-2:
        for b in range(a+1,PADS.size()-1):
            for c in range(b+1,PADS.size()):
                if cover([a,b,c])==FULL:plans.append([a,b,c])
    return plans

# The next nudge should retain as many of the host's choices as
# possible. Prefer an immediate gain, then a shorter walk between lamps.
static func nudge(row,from:Vector2):
    if cover(row)==FULL:return []
    var best=[]
    var merit=-INF
    for target in all_plans():
        var off=[]
        var keep=[]
        for i in row:
            if i in target:keep.append(i)
            else:off.append(i)
        for slot in target:
            if slot in keep:continue
            for take in (off if row.size()==LIMIT else [-1]):
                var trial=row.duplicate()
                trial.erase(take)
                trial.append(slot)
                var distance=from.distance_to(PADS[slot]) if take<0 else from.distance_to(PADS[take])+PADS[take].distance_to(PADS[slot])
                var score=keep.size()*1024.+count(cover(trial))*64.-distance
                if score>merit:
                    merit=score
                    best=[take,slot]
    return best

static func valid(row):
    if not row is Array or row.size()!=LIMIT:return false
    var seen=0
    for slot in row:
        if not slot is int or slot< -1 or slot>=PADS.size():return false
        if slot<0:continue
        if seen & (1<<slot):return false
        seen|=1<<slot
    return true

static func number(row):
    if cover(row)!=FULL:return -1
    var line=row.duplicate()
    line.sort()
    return all_plans().find(line)

static func occupied(row,ignore=-1):
    var result=[]
    for i in row.size():
        if i!=ignore and row[i]>=0:result.append(row[i])
    return result

static func promise(row,hand,into):
    var result=row.duplicate()
    if hand>=0:result[hand]=into
    return cover(result)

static func together(mask1,except=0):
    var words=[]
    for i in 8:
        if mask1&(1<<i) and not (except&(1<<i)):words.append(NAMES[i])
    return "、".join(words)

# If already carrying a lamp, the first half of a move is done.
# Never ask somebody to return to the stand just to change the colour.
static func guide(row,hand,from):
    return nudge(occupied(row,hand),from)
