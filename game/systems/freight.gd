extends RefCounted
## A bounded, whole-item packing problem. The orders are independent
## of that day's four pieces of dough. A fare is locked on return.
const ROOM=7
const OVEN=7.782
const TURNS=2.
const FULL=.999999
# [plated kinds, amount pressed, lid closed, seconds in oven,
#  active preparation time, seconds of squeezing during a bake].
static func ticket(b):
    if b.catering.is_empty() and not b.crates.is_empty():
        b.catering=[[],.0,.0,.0,.0,.0]
    return b.catering
static func valid_shift(b):
    if b.catering.is_empty():return true
    var slip=b.catering
    if b.crates.is_empty() or slip.size()!=6 or not slip[0] is Array:return false
    if not b.integers(slip[0],0,1,b.crates.size()):return false
    var want=quantity(b.crates)
    var left=Vector2i(want.x-slip[0].count(0),want.y-slip[0].count(1))
    if left.x<0 or left.y<0:return false
    for j in range(1,6):
        if not b.real_value(slip[j]) or slip[j]<.0:return false
        slip[j]=float(slip[j])
    if maxf(slip[1],slip[2])>1. or slip[3]>OVEN or slip[5]>slip[4]+.001:return false
    if (left.x==0 and slip[1]!=.0) or (left.y==0 and slip[2]!=.0):return false
    if slip[2]<1. and slip[3]>.0:return false
    return slip[5]<=want.y*OVEN+.001
const BASKET=2
const JAR=3
const GOODS=["柠檬","盐花"]
const ORDERS=["柠檬汽水","盐花酥"]
const SIZES=[BASKET,JAR]
const TARIFF=[[3,5],[4,6],[5,4],[2,5],[3,6]]
const SEA=1
const MEADOW=2
const MODELS=["Lemonbasket","Flake"]
static func tariff(day:int):
    return TARIFF[posmod(day-1,TARIFF.size())]
static func type_of(id):
    return 0 if id<3 else 1
static func quantity(items:Array):
    var x=int(0 in items)+int(1 in items)+int(2 in items)
    return Vector2i(x,items.size()-x)
static func size_of(vec):
    return vec.x*BASKET+vec.y*JAR
static func weight(items):
    return size_of(quantity(items))
static func price(vec,day):
    var rates=tariff(day)
    return vec.x*rates[0]+vec.y*rates[1]
static func ways(day:int):
    var best=-1
    var plans=[]
    for i in 4:
        for j in 3:
            var vec=Vector2i(i,j)
            if size_of(vec)>ROOM:continue
            var value=price(vec,day)
            if value>best:
                plans.clear()
                best=value
            if value==best:plans.append(vec)
    return [best,plans]
static func open(b):
    return b.home and b.phase in [b.CLOSED,b.WAIT] and b.cargo_day!=b.day and b.crates.is_empty()
static func fits(b,id):
    return open(b) and id>=0 and id<5 and id not in b.freight and weight(b.freight)+SIZES[type_of(id)]<=ROOM
static func add(b,id):
    if not fits(b,id):return false
    b.freight.append(id)
    return true
static func brine(b):
    return 3 if 3 not in b.freight else (4 if 4 not in b.freight else -1)
static func unload(b,id=-1):
    if b.freight.is_empty():return -1
    if id<0:id=b.freight[-1]
    if id not in b.freight:return -1
    b.freight.erase(id)
    return id
static func dock(b):
    if b.freight.is_empty() or not open(b):return false
    b.crates=b.freight.duplicate()
    b.freight.clear()
    b.cargo_day=b.day
    return true
static func finish(b):
    if b.cargo_day<1 or b.crates.is_empty() or b.catering.is_empty():return 0
    if not valid_shift(b) or b.catering[0].size()!=b.crates.size():return 0
    var items=quantity(b.crates)
    var cash=price(items,b.cargo_day)
    b.crates.clear()
    b.catering.clear()
    b.last_run=[b.cargo_day,items.x,items.y]
    b.shipments+=1
    b.island_income+=cash
    b.tender+=cash
    return cash
static func valid(b):
    if not b.home:
        return b.catering.is_empty() and b.deck.is_empty() and b.freight.is_empty() and b.crates.is_empty() and b.last_run.is_empty() and not b.soda and b.cargo_day==0 and b.shipments==0 and b.island_income==0
    if b.deck.size()>0:
        if b.deck.size()!=6 or b.indoors.size()>0 or b.phase not in [b.WAIT,b.CLOSED]:return false
        for j in b.deck:
            if not b.real_value(j):return false
        for k in [0,4,5]:
            if not b.whole(b.deck[k]):return false
            b.deck[k]=int(b.deck[k])
        if b.deck[4] not in [0,1] or b.deck[5] not in [0,1] or absf(b.deck[3])>32.:return false
        if b.deck[0]==SEA:
            if b.deck[1]<-15. or b.deck[1]>49. or b.deck[2]<30. or b.deck[2]>136.:return false
        elif b.deck[0]==MEADOW:
            if b.deck[1]<6. or b.deck[1]>38. or b.deck[2]<99. or b.deck[2]>134.:return false
        else:return false
    if not b.freight.is_empty() and (b.deck.is_empty() or not open(b)):return false
    for pile in [b.freight,b.crates]:
        if not b.integers(pile,0,4,3,true) or weight(pile)>ROOM:return false
    # JSON numbers arrive as floats. Normalize both lists before looking
    # for item IDs with Array.has and counting the plated portions.
    if not valid_shift(b):return false
    if b.cargo_day>b.day or b.shipments>b.cargo_day:return false
    if b.cargo_day==0 and not b.crates.is_empty():return false
    if b.shipments==0:
        return b.island_income==0 and b.last_run.is_empty() and ((b.cargo_day==0)==b.crates.is_empty())
    if b.last_run.size()!=3 or not b.integers(b.last_run,0,maxi(4,b.day),3):return false
    var day=b.last_run[0]
    if day<b.shipments or day>b.cargo_day:return false
    if (day==b.cargo_day)!=b.crates.is_empty():return false
    var vec=Vector2i(b.last_run[1],b.last_run[2])
    if vec.x>3 or vec.y>2 or size_of(vec)>ROOM or vec==Vector2i.ZERO:return false
    var balance=b.island_income-price(vec,day)
    return balance>=2*(b.shipments-1) and balance<=15*(b.shipments-1)
