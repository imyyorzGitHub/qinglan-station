extends RefCounted
## A scratch copy of yesterday's lunch. Every change preserves a valid
## matching. Neither the purse nor the original record can be edited.
const Plan=preload("res://systems/luncheon.gd")
var day=0
var n=0
var best={}
var record=[]
var draft=[]
var actual=0
var index=-1
var view=false
var row=0
var col=0
var history=[]
var count=[]
func open(b):
    if not b.dining:return
    day=b.dining[0]
    record=b.dining[1].duplicate()
    n=record.size()
    actual=Plan.total(day,record)
    best=Plan.evaluate(day,n)
    count.clear()
    for v in range(best.low,best.high+1):count.append(best.sums.count(v))
    view=false
    reset()
func reset():
    draft=record.duplicate()
    index=-1
    row=0
    col=draft[0]
    history.clear()
func total():
    return Plan.total(day,draft)
func change(i,j):
    if i<0 or i>=n or j<0 or j>=4:return
    row=i
    col=j
    if draft[i]==j:return
    history.append(draft.duplicate())
    if history.size()>32:history.pop_front()
    Plan.exchange(draft,draft[i],j)
    index=-1
func predict(i,j):
    var d=draft.duplicate()
    Plan.exchange(d,d[i],j)
    return Plan.total(day,d)-total()
func earlier():
    if history:draft=history.pop_back()
    index=-1
func next_best():
    history.append(draft.duplicate())
    if history.size()>32:history.pop_front()
    index=(index+1)%best.best.size()
    draft=best.best[index].duplicate()
func peek(value):
    if value<best.low or value>best.high or not value in best.sums:return
    var candidate=best.ways.find(draft)
    for j in best.ways.size():
        var next=(candidate+j+1)%best.ways.size()
        if best.sums[next]!=value:continue
        history.append(draft.duplicate())
        if history.size()>32:history.pop_front()
        draft=best.ways[next].duplicate()
        index=-1
        return
func key(code):
    if code in [KEY_A,KEY_LEFT]:col=posmod(col-1,4)
    elif code in [KEY_D,KEY_RIGHT]:col=(col+1)%4
    elif code in [KEY_W,KEY_UP]:row=posmod(row-1,n)
    elif code in [KEY_S,KEY_DOWN]:row=(row+1)%n
    elif code in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]:change(row,col)
    elif code==KEY_R:reset()
    elif code==KEY_Z:earlier()
    elif code==KEY_F:next_best()
    elif code==KEY_H:view=not view
    elif code>=KEY_1 and code<=KEY_4:change(row,code-KEY_1)
