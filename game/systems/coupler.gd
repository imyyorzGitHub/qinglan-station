extends RefCounted
## The trolley's return manifold has four detents. Each connects two
## combinations that take the same scoops. A loose scoop has no selling
## price but it still occupies its own place on the balance.
const Syrup=preload("res://systems/bottler.gd")
const GROUPS=[
    [[1,2],[0]],
    [[0,1],[3]],
    [[3,2],[0,0]],
    [[3],[1,1,2]]]
const START=[0,1,1,2,2,2,3]
const SIGNS=["一勺配一勺","多一勺柠檬","多一勺花蜜","分成三杯"]
const NAMES=["柠檬蜜","清柠","蜜露","双柠蜜","余柠","余蜜"]
const VERSE=[
    "一勺柠檬，一勺花蜜。合在一杯卖，还是分开卖？",
    "双柠蜜多加的那勺柠檬，原本能单做一杯清柠。",
    "花蜜可以取自余料，也能从调好的蜜露里借。",
    "大瓶用两勺柠檬、一勺花蜜。拆开正好够三杯。"]
var order=0
var notch=0
var loose=0
var unit=10
var sides=[]
var due=[0,0]
var held=[0,0,0,0,0,0]
var pieces=[0,0,0,0,0,0]
var columns=Vector2i.ZERO
var room=[0,0]
var shortage=[-1,-1]
var stock=[0,0,0,0,0,0]

func count():
    return 1 if order==0 else GROUPS.size()

func accepts(id):
    if id<0 or id>1:return false
    var k=id+1
    return k in GROUPS[notch][0] or k in GROUPS[notch][1]

func open(s,q):
    order=s
    # Start with the new flavour or new barrel from the customer's
    # request. No recommendation looks at the solution or the prices.
    notch=START[order]
    unit=10
    prepare(q)

func dial(step,q):
    notch=posmod(notch+step,count())
    prepare(q)

func prepare(q):
    loose=0
    var supply=Syrup.spare(order,q)
    for i in 2:
        if not accepts(i):continue
        var k=i+1
        var n=(GROUPS[notch][0].count(k)+GROUPS[notch][1].count(k))*unit
        if q[k]<n and supply[i]>=n:loose|=1<<i
    refresh(q)

func toggle(i,q):
    if not accepts(i):return false
    loose^=1<<i
    refresh(q)
    return true

func size_step(q):
    unit=1 if unit==10 else 10
    refresh(q)

func refresh(q):
    var supply=Syrup.spare(order,q)
    for k in 6:stock[k]=int(q[k]) if k<4 else supply[k-4]
    sides=GROUPS[notch].duplicate(true)
    due=[0,0]
    room=[100,100]
    shortage=[-1,-1]
    pieces.fill(0)
    for side in 2:
        var pan=sides[side]
        held.fill(0)
        var value=Vector2i.ZERO
        for slot in pan.size():
            var k=pan[slot]
            if k in [1,2] and loose&(1<<(k-1)):k+=3
            pan[slot]=k
            if k<4:due[side]+=unit*Syrup.PRICES[order][k]
            held[k]+=unit
            pieces[k]+=unit*(1 if side==1 else -1)
            value+=unit*Syrup.BLENDS[k]
        for k in 6:
            if not held[k]:continue
            var n=stock[k]/held[k]
            room[side]=mini(room[side],n)
            if n==0 and shortage[side]<0:shortage[side]=k
        if side==0:columns=value
        else:assert(value==columns)

func move_to(side):
    # Repeated flavours in a pan are counted twice. No saturation,
    # integer rounding, silent ingredient change or partial swaps.
    if side not in [0,1] or room[1-side]==0:return []
    var sign1=1 if side==1 else -1
    var next=[]
    for k in 4:next.append(stock[k]+sign1*pieces[k])
    assert(Syrup.possible(order,next))
    assert(Syrup.spare(order,next)==Vector2i(stock[4]+sign1*pieces[4],stock[5]+sign1*pieces[5]))
    return next

func gain(side):
    return due[side]-due[1-side]

func caption(side):
    var result=PackedStringArray()
    for k in sides[side]:
        if result.size() and sides[side].count(k)>1 and result[-1]=="两杯"+NAMES[k]:continue
        result.append(("两杯" if sides[side].count(k)>1 else "")+NAMES[k])
    return " ＋ ".join(result)

func reason(side):
    var k=shortage[1-side]
    if k<0:return ""
    var name=NAMES[k] if k<4 else ["柠檬余料","花蜜余料"][k-4]
    var count1=unit*sides[1-side].count(k)
    var noun=" 升" if k<4 else " 勺"
    var txt=name+"还差 "+Syrup.amount(count1-stock[k])+noun
    var alt=k+3 if k in [1,2] else (k-3 if k in [4,5] else -1)
    if alt>=0 and stock[alt]>=count1:txt+="，可以改用"+NAMES[alt]+"。"
    elif unit==10 and stock[k]>=sides[1-side].count(k):txt+="，试试小杯。"
    else:txt+="。"
    return txt
