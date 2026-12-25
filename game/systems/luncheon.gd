extends RefCounted
## One guest per chair. A guest values both the light and the place
## setting. A heavier wish counts for two petals. No chair is forbidden.
## The food comes from the same tray as at the front window.
const PLACES=[
    Vector3(-4.871,4.343,-.177),Vector3(-5.137,4.89,.139),
    Vector3(-5.061,3.447,-.431),Vector3(-7.813,8.639,-.571),
    Vector3(-9.169,8.678,-.271),Vector3(-1.391,7.326,.532),
    Vector3(7.106,7.223,.931)]
const GUESTS=["pu","su","gu","lin"]
const NAMES=["阿浦","阿穗","顾先生","外婆"]
const LIGHT=["伞下","向阳"]
const SETTING=["花边","软垫"]
const NEEDS=[
    [[1,1,1,"赶早班船的信，想在伞下坐得软软的。"],
     [2,1,2,"我想挨着花，看看日头下的颜色。"],
     [0,2,1,"画纸怕晃眼。伞下要是有花就好了。"],
     [1,1,2,"想坐软垫，凉快点就更好啦。"]],
    [[0,1,1,"跑热了！想坐伞下，挨着花。"],
     [0,1,2,"我得照看花。最好也遮遮太阳。"],
     [2,1,1,"想把阳光落在花上的样子画下来。"],
     [3,1,2,"腿有点酸，想垫个软垫晒晒太阳。"]],
    [[3,2,1,"鞋湿了，想晒太阳。能坐软垫吗？"],
     [2,1,1,"花瓣沾了雨，我想陪它晒晒。"],
     [3,1,2,"借个软垫吧，我想朝着太阳画。"],
     [0,2,1,"雨又要来了，伞下还有花吗？"]],
    [[2,1,2,"有朵花里藏了封信！我要迎着光看。"],
     [1,2,1,"伞借我躲躲吧。走累了，想要软垫。"],
     [1,1,2,"我要个软垫，能在伞下写生吗？"],
     [2,2,1,"晒晒手上的面粉，也闻闻花香。"]],
    [[3,1,1,"借个软垫。趁天亮想再读会儿信。"],
     [2,2,1,"想在太阳底下给花别一盏小灯。"],
     [0,1,2,"花灯藏在花里，伞下看得最清。"],
     [3,1,2,"听老唱片前，想坐在软垫上晒晒背。"]]]
static func wish(day,guest):
    return NEEDS[(int(day)-1)%5][guest]
static func match_count(day,guest,seat):
    if seat<0:return 0
    var need=wish(day,guest)
    return (need[1] if (seat&2)==(need[0]&2) else 0)+(need[2] if (seat&1)==(need[0]&1) else 0)
static func total(day,seats):
    var amount=0
    for i in seats.size():amount+=match_count(day,i,seats[i])
    return amount
static func evaluate(day,count):
    # There are only 24 complete arrangements in either service.
    # Enumerate once when the table is laid. Keep ties.
    var result={"high":-1,"low":99,"ways":[],"sums":[],"best":[]}
    for a in 4:
        for b in 4:
            if a==b:continue
            for c in 4:
                if c==a or c==b:continue
                var seats=[a,b,c]
                if count==4:seats.append(6-a-b-c)
                var n=total(day,seats)
                result.ways.append(seats)
                result.sums.append(n)
                result.low=mini(n,result.low)
                if n>result.high:
                    result.high=n
                    result.best.clear()
                if n==result.high:result.best.append(seats)
    return result
static func id_for(day,servings,guest):
    # Fix a unique, physical slot for each guest. It is the order the
    # window would receive if the matching slots were served in turn.
    var remaining=range(servings)
    var slot=-1
    for i in guest+1:
        var j=(day+i*2)%remaining.size()
        slot=remaining[j]
        remaining.remove_at(j)
    return slot
static func ready(b):
    return b.day>=2 and b.home and b.phase==b.BAKED and b.outdoor.is_empty()
static func open(b,site):
    if not ready(b) or site<0 or site>=PLACES.size():return false
    b.outdoor=[site,[]]
    return true
static func usable(b):
    return not b.outdoor.is_empty() and b.phase==b.BAKED
static func sit(b,seat):
    if not usable(b) or seat<0 or seat>=4:return false
    if seat in b.outdoor[1] or b.outdoor[1].size()>=b.tray.size():return false
    b.outdoor[1].append(seat)
    return true
static func undo(b):
    if not usable(b) or b.outdoor[1].is_empty():return false
    b.outdoor[1].pop_back()
    return true
static func exchange(seats,a,z):
    if a not in seats or z<0 or z>=4 or z==a: return false
    var i=seats.find(a)
    var j=seats.find(z)
    seats[i]=z
    if j>=0:seats[j]=a
    return true
static func begin(b):
    if not usable(b) or b.outdoor[1].size()!=b.tray.size():return false
    return b.set_out()
static func resume_placing(b):
    if b.outdoor.is_empty() or not b.sold.is_empty() or b.phase!=b.OPEN:return false
    b.phase=b.BAKED
    return true
static func withdraw(b):
    # Before payment the girl can simply take the tray back. With one
    # or more sold, the remaining pastries return to the sales window.
    if b.outdoor.is_empty():return false
    resume_placing(b)
    b.lunch_count=b.sold.size()
    b.outdoor=[]
    return true
static func slip(b,i):
    if b.outdoor.is_empty() or i<0 or i>=b.tray.size():return -1
    return id_for(b.day,b.tray.size(),i)
static func present(b,guest):
    if b.phase!=b.OPEN or b.outdoor.is_empty():return 0
    var slot=slip(b,guest)
    if slot<0 or slot in b.sold:return 0
    var coins=b.record_sale(slot)
    if b.phase==b.CLOSED:
        var plan=b.outdoor[1]
        b.dining=[b.day,plan.duplicate()]
        if total(b.day,plan)==evaluate(b.day,b.tray.size()).high:
            b.patches|=1<<b.season()
        b.outdoor=[]
    return coins
static func queue(b):
    # After outdoor service in arbitrary order, only the neighbours
    # still waiting come to the window. The paid prefix is reconstructed
    # from the original slot numbers, even after a reload.
    var ids=range(b.tray.size())
    for i in b.lunch_count:
        for j in range(i,ids.size()):
            if id_for(b.day,b.tray.size(),ids[j])==b.sold[i]:
                var u=ids.pop_at(j)
                ids.insert(i,u)
                break
    return ids
static func legal(b):
    if b.patches>31:return false
    if b.lunch_count:
        if not b.home or b.day<2 or b.outdoor or b.phase not in [b.OPEN,b.CLOSED]:return false
        if b.lunch_count>=b.tray.size() or b.lunch_count>b.sold.size():return false
        if b.poured&((1<<b.lunch_count)-1):return false
    if (b.dining or b.outdoor or b.patches) and (b.day<2 or not b.home):return false
    var served=b.day if b.phase==b.CLOSED else b.day-1
    if b.dining:
        var d=b.dining
        if d.size()!=2 or not b.whole(d[0]) or d[0]<2 or d[0]>served:return false
        d[0]=int(d[0])
        if not d[1] is Array or d[1].size()<3 or not b.integers(d[1],0,3,4,true):return false
        if d[0]==b.day and (d[1].size()!=b.tray.size() or b.poured>0 or b.lunch_count):return false
        var high=evaluate(d[0],d[1].size()).high
        var unlocked=b.patches&(1<<((d[0]-1)%5))
        if total(d[0],d[1])==high and not unlocked:return false
        if d[0]<=6 and total(d[0],d[1])<high and unlocked:return false
        for i in 5:
            if b.patches&(1<<i) and d[0]<(i+1 if i>0 else 6):return false
    elif b.patches:return false
    if b.outdoor:
        var v=b.outdoor
        if b.phase not in [b.BAKED,b.OPEN] or b.poured>0 or v.size()!=2:return false
        if not b.whole(v[0]) or v[0]<0 or v[0]>=PLACES.size():return false
        v[0]=int(v[0])
        if not v[1] is Array or not b.integers(v[1],0,3,b.tray.size(),true):return false
        if b.phase==b.OPEN and v[1].size()!=b.tray.size():return false
    return true
