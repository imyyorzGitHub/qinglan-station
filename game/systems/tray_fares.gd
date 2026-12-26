extends RefCounted
## All amounts are half-coins. Use the pair of prices on a stamped
## railway ticket. Never read the player's next unfinished bid.
const Offer=preload("res://systems/offer.gd")
const Mail=preload("res://systems/promises.gd")
const CAPS={0:"Lakechip",2:"",4:"Pairchip",5:"Summerchip",6:"Threechip"}
var day=-1
var flour=0
var fruit=0
var upper=0
var idle=0
var difference=0
var ticketed=false
var promised=false
var order=0
var best=0
var complete=false
var missing=PackedInt32Array()
var charged=PackedInt32Array()
var pieces=PackedInt32Array()

static func active(b):
    return b.ready() and (b.day==1 or (b.departures&(1<<b.season()))!=0)

func price(i):
    return flour if i<4 else fruit

func read_ticket(b):
    day=b.day
    ticketed=day>1
    var ticket=Offer.record(b.FAIRS,b.season())
    flour=ticket.flour
    fruit=ticket.fruit
    upper=ticket.cost

func count(b,owner):
    if day!=b.day:read_ticket(b)
    order=Mail.pending(b)
    promised=order!=0
    best=Mail.bound(b).best if promised else upper>>1
    idle=0
    difference=0
    pieces.resize(b.tray.size())
    pieces.fill(-1)
    charged.resize(10)
    missing.resize(10)
    # Trace every used ingredient back to exactly one pastry. Put a
    # recipe's shortfall on its first fruit, once, even for a pie.
    for i in 10:
        var j=owner[i]
        var fee=price(i)
        var lost=0
        if j<0:
            lost=fee
            idle+=lost
        elif i>=4 and pieces[j]==-1:
            pieces[j]=i
            var kind=b.tray[j]
            lost=flour+(2-kind)*fruit-2*b.price(kind)
            difference+=lost
        charged[i]=fee-lost
        missing[i]=lost
    var sales=(upper-idle-difference)>>1
    complete=sales==best and (not promised or Mail.fit(b))
    return sales

func gap():
    return idle+difference

func cap(i):
    if missing[i]>0 and charged[i]>0:return "Moonchip"
    return CAPS[price(i)]

func focus(owner):
    # Exhaust a useful spare before touching a half-coin. Leave every
    # spare that has no effect on this market's bound alone.
    for i in 10:
        if owner[i]<0 and missing[i]>0:return i
    for i in 10:
        if missing[i]>0:return i
    return -1

func peek(b,j):
    var kind=b.tray[j]
    var ask=flour+(2-kind)*fruit
    var sale=b.price(kind)
    if ask>sale*2:return "这只甜卷能卖 2 枚，原料在车站值 2.5 枚"
    return ("面团 %s，杏子 %s × %d，%s正好卖 %d 枚" %
        [Offer.price(flour),Offer.price(fruit),2-kind,b.GOODS[kind],sale])

func sign():
    return "车票    面团 %s    杏子 %s"%[Offer.price(flour),Offer.price(fruit)]

func warning(x,y):
    return Mail.warning(order,x,y)

func hint(b):
    if promised:
        if complete:return "守住预订，正好能卖 %d 枚"%best
        return "车票算的是散卖，别忘了预订"
    if gap()==0:
        if b.dough()>0:return "面团还有一份，照样能卖满 %d 枚"%(upper>>1)
        if b.fruit()>0:return "杏子还有 %d 颗，照样能卖满 %d 枚"%[b.fruit(),upper>>1]
        return "和车票一样，满 %d 枚啦"%(upper>>1)
    if idle>0:return "还剩一份面团" if b.dough()>0 else "还剩 %d 颗杏子"%b.fruit()
    return "两只甜卷各少了半枚"
