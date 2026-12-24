extends RefCounted
## Grandma's two balances. Prices and all comparisons here are exact half
## coins. The quote is for the same flour and fruit as the day's bake.
const MAX_HALF=6
var flour=0
var fruit=0
var prices=Vector2i.ZERO
var budget=0
var stamp=0
var tariff=""
static var records={}
func set_day(b):
    prices=Vector2i(b.price(0),b.price(1))*2
    budget=b.frontier()[0]*2
    stamp=1<<posmod(b.day-1,b.FAIRS.size())
    tariff=b.fair()[0]
    flour=b.quote[0]
    fruit=b.quote[1]
func part(index):
    return flour if index==0 else fruit
func set_price(index,number):
    number=clampi(number,0,MAX_HALF)
    var moved=part(index)!=number
    if index==0: flour=number
    else: fruit=number
    return moved
func offer(i):
    return flour+fruit*(2 if i==0 else 1)
func difference(i):
    return offer(i)-prices[i]
func truck():
    return 4*flour+6*fruit
func safe(i):
    return difference(i)>=0
func covers():
    return safe(0) and safe(1)
func enough():
    return truck()<=budget
func fair():
    return covers() and enough()
func stamp_ticket(b):
    if not fair() or not b.home: return false
    b.departures|=stamp
    b.quote=[flour,fruit]
    return true
static func price(n):
    return str(n>>1)+(".5" if n%2 else "")
# Re-read the exact fare for the souvenir. All five days have a unique
# cheapest offer at this precision. The tests verify that invariant.
static func record(schedule,index):
    if records.has(index): return records[index]
    var market=schedule[index]
    var cost=INF
    var best={}
    for grain in MAX_HALF+1:
        for apricot in MAX_HALF+1:
            var a=grain+2*apricot
            var b=grain+apricot
            if a<2*market[1] or b<2*market[2]: continue
            var total=4*grain+6*apricot
            if total>=cost: continue
            cost=total
            best={"flour":grain,"fruit":apricot,"pie":a,"roll":b,"cost":total}
    records[index]=best
    return best
func observation(b):
    if fair():
        if truck()>b.projected()*2 and b.phase==b.CLOSED:
            return "这回能换 %s 枚，比今天出炉的面包还多。"%price(truck())
        return "两样都够了，车站的钱也刚刚好。"
    if not covers():
        var i=0 if not safe(0) else 1
        if truck()>=budget:
            if difference(0)>0: return "甜卷还不够。面团标高一点，杏子标低一点呢？"
            if difference(1)>0: return "杏派还不够。杏子标高一点，面团标低一点呢？"
            return "车站的钱快用光了。看看哪样食材用得更多。"
        return "做%s能卖 %s 枚，拆成原料却只收 %s 枚。"%[b.GOODS[i],price(prices[i]),price(offer(i))]
    if fruit>0 and difference(0)>=2 and difference(1)>=1:
        return "两边都有富余。试着每颗杏子少付半枚，六颗就能省三枚。"
    if flour>0 and difference(0)>=1 and difference(1)>=1:
        return "两边都有富余。面团便宜半枚，四份能省两枚。"
    if difference(1)>0:
        return "杏派这边正好。杏子加半枚，面团减一枚，看看货款。"
    if difference(0)>0:
        return "甜卷这边正好。面团加半枚，杏子减半枚，看看货款。"
    return "两边的灯都亮了，可车站还差 %s 枚。"%price(truck()-budget)

