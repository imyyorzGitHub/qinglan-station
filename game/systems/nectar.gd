extends RefCounted
## The bakery sells pastry for money. A dollop of honey is an optional
## favour. Households bring embroidered rosettes for the shop in return.
## Both quantities are known before the very first pastry is served.
const COST=[0,1,3,5,8]
const CANVAS=["风铃红","杏花粉","海盐蓝","向日葵","星星夜"]
const CLIENTS=["阿浦","阿穗","顾先生","外婆"]
const REQUESTS=[
    [[1,1],[2,4],[2,2],[1,2]],
    [[2,2],[1,2],[1,1],[2,3]],
    [[1,2],[3,5],[1,2],[1,1]],
    [[2,3],[1,1],[2,4],[1,2]],
    [[1,1],[1,2],[3,5],[1,2]]]
const REACH=4.8
static func orders(day):
    return REQUESTS[posmod(day-1,REQUESTS.size())]
static func jars(mask):
    return int(mask&1)+int((mask>>1)&1)+int((mask>>2)&1)
static func used(day,mask):
    var q=orders(day)
    var n=0
    for i in 4:
        if mask&(1<<i): n+=q[i][0]
    return n
static func petals(day,mask):
    var q=orders(day)
    var value=0
    for i in 4:
        if mask&(1<<i): value+=q[i][1]
    return value
static func available(b):
    return jars(b.honey)-used(b.day,b.poured)
static func can_give(b):
    return b.phase==b.OPEN and b.sold.size()<b.tray.size() and available(b)>=orders(b.day)[b.sold.size()][0]
static func best(day,people,stock):
    var top=0
    for choice in 1<<people:
        if used(day,choice)<=stock:
            top=maxi(top,petals(day,choice))
    return top
static func budget(b):
    return b.morning_jar if b.phase==b.CLOSED else b.honey
static func admit(b,mask):
    if not b.home or b.hive_at()<0 or b.phase not in [b.WAIT,b.CLOSED] or mask<1 or mask>7: return 0
    var newcomers=mask&(~budget(b))
    if not newcomers: return 0
    if b.phase==b.CLOSED: b.morning_jar|=mask
    else: b.honey|=mask
    return jars(newcomers)
static func max_total(b):
    # Start at the second day, the first possible opening with Mum.
    # Work in five-day cycles even for a very old save. A three-pie
    # service has no fourth visitor, and may tighten this bound.
    var days=maxi(0,b.day-2)
    var rounds=floori(float(days)/REQUESTS.size())
    var extra=days%REQUESTS.size()
    var table=[]
    var total=petals(b.day,b.poured)
    for i in REQUESTS.size():
        var n=best(2+i,4,3)
        table.append(n)
        total+=n*(rounds+int(i<extra))
    var seen={}
    for item in b.archive:
        var d=item[0]
        if d<2 or seen.has(d):continue
        seen[d]=true
        var people=item[1]+item[2]
        if people==3:
            total-=table[(d-2)%REQUESTS.size()]-best(d,3,3)
    return total
static func decorate(b,n):
    return install(b,[n,n,n])
static func install(b,parts):
    if not b.home or parts.size()!=3:return false
    for n in parts:
        if not n is int or n<0 or n>=COST.size() or b.rosettes<COST[n]:return false
    b.canvas=parts[0]
    b.fascia=parts[1]
    b.charm=parts[2]
    return true
static func unlocked(amount):
    var n=0
    for i in COST.size():
        if amount>=COST[i]:n=i
    return n
static func valid(b):
    if b.honey>7 or b.morning_jar>7 or b.poured>15:return false
    for k in [b.canvas,b.fascia,b.charm]:
        if k>=COST.size() or b.rosettes<COST[k]:return false
    if (b.honey or b.poured or b.rosettes) and (not b.home or b.day<2): return false
    if b.morning_jar and (b.phase!=b.CLOSED or not b.home): return false
    if b.poured>=(1<<b.sold.size()) or available(b)<0: return false
    var today=petals(b.day,b.poured)
    if b.rosettes<today:return false
    if b.rosettes>0 and b.rosettes>max_total(b):return false
    if not b.integers(b.watered,0,b.purchases.size()-1,b.LIMIT,true): return false
    for i in b.watered:
        if b.purchases[i][0] not in [1,2,3]: return false
    return true
