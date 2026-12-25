extends RefCounted
## The evening dining car. One entry per shop, 0 = stay, 1 = bun ticket,
## 2 = tart ticket. A ticket uses one seat, no matter how many breakfast
## bags the passenger will order for their neighbours in the morning.
const HILL=0
const HARBOUR=1
const NOBODY=0
const BUN=1
const TART=2
const SEATS=4
const SIZE=6
const PASS=["不乘车","甜卷券","杏派券"]
const KEYS=["lin","su","gu","lan","tao","pu"]
const NAMES=["外婆","阿穗","顾先生","妈妈","陶叔","阿浦"]
const STREETS=["山坡","港口"]
const SHOPS=["街坊","花铺","画室","渡轮","船坞","邮局"]
const EMPTY=[0,0,0,0,0,0]
# Trial portions, bun slips, tart slips, half the seats to (0 either,
# +1 harbour, -1 hillside), mail boy rides with the florist.
const RUNS=[
    [6,3,3, 1,true],
    [5,3,2, 0,false],
    [6,3,2, 0,true],
    [5,4,2, 1,true],
    [7,3,3,-1,false]]
# Binding commitments. A zero means this shop did not order that flavour.
const DEMAND=[
    [[3,0],[4,7],[5,4],[2,6],[0, 5],[4, 8]],
    [[6,0],[3,4],[4,3],[3,8],[0, 5],[5, 4]],
    [[3,0],[5,8],[2,6],[6,5],[0, 6],[3, 9]],
    [[4,0],[4,7],[6,6],[3,6],[0,10],[3,10]],
    [[6,0],[4,7],[4,6],[6,6],[0, 9],[3, 7]]]
const PORTIONS=0
const ROLLS=1
const PIES=2
const RATIO=3
const COMPANY=4
const COIN=4
static var tables={}
static func day_index(day):
    return posmod(day-1,RUNS.size())
static func rules(day):
    return RUNS[day_index(day)]
static func asks(day):
    return DEMAND[day_index(day)]
static func quantity(day,i,ticket):
    return asks(day)[i][ticket-1] if ticket in [BUN,TART] and i>=0 and i<SIZE else 0
static func turns(day,i,old,by=1):
    for n in range(1,4):
        var k=posmod(old+by*n,3)
        if k==0 or quantity(day,i,k)>0:return k
    return 0
static func headcount(mask):
    var count=0
    for i in SIZE:count+=(mask>>i)&1
    return count
static func check(day,picks):
    var f=rules(day)
    var prices=asks(day)
    var rolls=0
    var tarts=0
    var hill=0
    var shore=0
    var bags=0
    var mask=0
    var issues=[]
    var short=[]
    if not picks is Array or picks.size()!=SIZE:return {}
    for i in SIZE:
        var k=picks[i]
        if k==NOBODY:continue
        if k not in [BUN,TART]:return {}
        var n=prices[i][k-1]
        if not n:
            issues.append(NAMES[i]+"只收"+PASS[3-k]+"。")
            short.append("flavour")
        if i<3:hill+=1
        else:shore+=1
        if k==BUN:rolls+=1
        else:tarts+=1
        bags+=n
        mask|=1<<i
    var used=rolls+2*tarts
    var seats=hill+shore
    if seats>SEATS:
        issues.append("多了 %d 位客人。只有四个靠海的座位。"%(seats-SEATS))
        short.append("seats")
    if used>f[PORTIONS]:
        issues.append("还差 %d 份面团。换张甜卷券能省一份。"%(used-f[PORTIONS]))
        short.append("flour")
    if rolls>f[ROLLS] or tarts>f[PIES]:
        var k=BUN if rolls>f[ROLLS] else TART
        issues.append("%s只有 %d 张。"%( [PASS[k],f[k]] ))
        short.append("stock")
    if not hill or not shore:
        issues.append("山坡和港口各请至少一位。" if not seats else ("山坡" if not hill else "港口")+"也要请一位。")
        short.append("street")
    if f[COMPANY] and picks[5]>0 and picks[1]==0:
        issues.append("阿浦想和阿穗坐同一班车。")
        short.append("pair")
    if f[RATIO]*(shore-hill)<0:
        issues.append(("港口" if f[RATIO]>0 else "山坡")+"的客人要占一半以上，正好一半也行。")
        short.append("share")
    return {"ok":issues.is_empty(),"why":issues,"errors":short,"seats":seats,"rolls":rolls,
        "tarts":tarts,"used":used,"hill":hill,"shore":shore,"bags":bags,"mask":mask}
static func layout(picks):
    # Approach a free chair from behind. Keep actors in their original
    # left-to-right order. Leave space for an empty chair in small parties.
    var row=[]
    for i in SIZE:
        if picks[i]>0:row.append(i)
    if row.size()==2:return [-1,row[0],row[1],-1]
    if row.size()==3:row.insert(2,-1)
    return row
static func all(day):
    # Compute once per fare, preserving all ties and the best total by
    # occupancy. Both the invitation book and the replay use this table.
    var j=day_index(day)
    if tables.has(j):return tables[j]
    var by_size=[-1,-1,-1,-1,-1]
    var records=[]
    var choices=[]
    var top=-1
    var lowest=10000
    for code in 729:
        var left=code
        var strip=[]
        for i in SIZE:
            strip.append(left%3)
            left/=3
        var row=check(day,strip)
        if not row.ok:continue
        var score=row.bags
        by_size[row.seats]=maxi(by_size[row.seats],score)
        records.append([strip,score,row.used,row.seats])
        if score>top:
            top=score
            choices.clear()
        if score==top:choices.append(strip)
        lowest=mini(lowest,score)
    tables[j]={"choices":choices,"all":records,"by_size":by_size,"top":top,"low":lowest}
    return tables[j]
static func nearest(day,picks):
    var gap=SIZE+1
    var target=[]
    for strip in all(day).choices:
        var count=0
        for i in SIZE:count+=int(strip[i]!=picks[i])
        if count<gap:
            target=strip
            gap=count
    return target.duplicate()
static func can_ride(b):
    return b.wind_car and b.home and b.day>=2 and b.phase in [b.WAIT,b.CLOSED] and not b.deck and not b.delivery
static func today(b):
    return not b.breakfast.is_empty() and b.breakfast[0]==b.day
static func ordered(b):
    if not today(b):return 0
    return check(b.day,b.breakfast[1]).bags
static func paid(count):
    return int(count)/COIN
static func credit(b):
    return paid(b.bags+ordered(b))-paid(b.bags)
static func settle(b):
    if today(b):
        b.tender+=credit(b)
        b.bags+=ordered(b)
    b.tickets=[]
static func strip_valid(b,strip,day):
    if not strip is Array or strip.size()!=SIZE or not b.integers(strip,0,2,SIZE):return false
    for i in SIZE:
        if strip[i] and not quantity(day,i,strip[i]):return false
    return true
static func onboard(b):
    return not b.tickets.is_empty() and b.tickets[0]==1
static func remember(b,picks):
    if not can_ride(b) or today(b) or onboard(b) or not strip_valid(b,picks,b.day):return false
    b.tickets=[] if picks==EMPTY else [0,0,picks.duplicate()]
    return true
static func board(b,picks):
    if not can_ride(b) or today(b) or onboard(b) or not strip_valid(b,picks,b.day):return false
    if not check(b.day,picks).ok:return false
    b.tickets=[1,0,picks.duplicate()]
    return true
static func return_slips(b):
    if not onboard(b):return
    b.tickets[0]=0
    b.tickets[1]=0
static func punch(b,i,k):
    if not can_ride(b) or today(b) or not onboard(b) or i<0 or i>=SIZE:return false
    if k not in [BUN,TART] or b.tickets[2][i]!=k or b.tickets[1]&(1<<i):return false
    b.tickets[1]|=1<<i
    return true
static func confirm(b):
    if not can_ride(b) or today(b) or not onboard(b):return false
    var row=check(b.day,b.tickets[2])
    if not row.ok or row.mask!=b.tickets[1]:return false
    b.breakfast=[b.day,b.tickets[2].duplicate()]
    b.tickets=[]
    return true
static func legal(b):
    if not b.wind_car:return not b.breakfast and not b.tickets and b.bags==0
    if b.breakfast:
        if b.breakfast.size()!=2 or not b.whole(b.breakfast[0]):return false
        var d=int(b.breakfast[0])
        if d<2 or d>b.day:return false
        b.breakfast[0]=d
        if not strip_valid(b,b.breakfast[1],d):return false
        var order=check(d,b.breakfast[1])
        if not order.ok:return false
        var prior=b.bags-int(d<b.day)*order.bags
        if prior<0 or prior>(d-2)*29:return false
    elif b.bags>0:return false
    if b.tickets:
        if today(b) or b.tickets.size()!=3 or not b.whole(b.tickets[0]) or not b.whole(b.tickets[1]):return false
        b.tickets[0]=int(b.tickets[0])
        b.tickets[1]=int(b.tickets[1])
        if b.tickets[0] not in [0,1] or not strip_valid(b,b.tickets[2],b.day):return false
        if onboard(b):
            var ride=check(b.day,b.tickets[2])
            if not can_ride(b) or not ride.ok or b.indoors or b.outdoor:return false
            if (b.tickets[1]&ride.mask)!=b.tickets[1]:return false
        elif b.tickets[1]!=0:return false
    return true
