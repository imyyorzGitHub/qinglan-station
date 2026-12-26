extends SceneTree
## Exercise every order of every batch, and check the stamped fare
## independently against the attainable till and the two kinds of loss.
const Book=preload("res://systems/bakery.gd")
const Offer=preload("res://systems/offer.gd")
const Tally=preload("res://actors/tally.gd")
const PRICES=[[2,2],[4,0],[0,4],[6,0],[0,5]]
var b=Book.new()
var t=Tally.new()
var visits=0
var failures=0

func check(v,reason):
    if v:return
    failures+=1
    if failures<=8:printerr("FAIL ",b.day," ",b.tray," ",reason)

func every_tray():
    visits+=1
    t.board=b.tray.duplicate()
    var mask=t.account(b.tray)
    var sales=t.rate.count(b,t.owner)
    var idle=b.dough()*t.rate.flour+b.fruit()*t.rate.fruit
    var delta=b.tray.count(Book.ROLL) if b.season()==4 else 0
    check(sales==b.projected(),"sales")
    check(t.rate.idle==idle and t.rate.difference==delta,"two kinds of shortfall")
    check(t.rate.gap()+2*sales==t.rate.upper,"all half-coins counted")
    check(t.rate.upper==2*b.frontier()[0],"attainable bound")
    check(t.rate.gap()==0 or sales<b.frontier()[0],"ties")
    var by_slot=[0,0,0,0]
    var pick=t.rate.focus(t.owner)
    if t.rate.gap()==0:check(pick<0,"no false nudge")
    else:
        check(pick>=0 and t.rate.missing[pick]>0,"find gap")
        if b.close_tray() and t.owner[pick]>=0:check(t.split_sun(pick),"two halves remain")
    for i in 10:
        var j=t.owner[i]
        var fee=PRICES[b.season()][int(i>=4)]
        check(bool(mask&(1<<i))==(j>=0),"occupancy")
        check(t.rate.missing[i]+t.rate.charged[i]==fee,"fee")
        check(t.rate.charged[i]>=0 and t.rate.missing[i]>=0,"nonnegative")
        if j>=0:
            by_slot[j]+=t.rate.charged[i]
            if t.rate.missing[i]>0:check(t.rate.cap(i)=="Moonchip" and b.tray[j]==Book.ROLL,"where the half went")
        else:check(not t.rate.charged[i],"no sale for a spare")
    for j in b.tray.size():
        check(by_slot[j]==2*b.price(b.tray[j]),"each recipe")
    if b.day>1:
        for code in range(1,5):
            b.postbook=[[b.day,code]]
            var earned=t.rate.count(b,t.owner)
            check(earned==sales and t.rate.promised,"a reservation is not a purchase")
            var x=b.tray.count(Book.PIE)
            var y=b.tray.count(Book.ROLL)
            var rule=Book.Promise.bound(b)
            check(t.rate.complete==(Vector2i(x,y) in rule.ways),"best tray meeting this reservation")
            var possible=rule.exact.any(func(p):return p.x>=x and p.y>=y)
            check(t.rate.warning(x,y).is_empty()==possible and Book.Promise.can_finish(b)==possible,"reservation warning")
        b.postbook=[]
    for k in 2:
        if b.add(k):
            every_tray()
            b.remove()

func _initialize():
    b.delivered=true
    b.milled=true
    b.water=true
    b.shaken=7
    b.picked=[true,true,true]
    b.fruit_bits=63
    for day in range(1,7):
        b.day=day
        b.departures=0
        b.home=day!=1
        check(Tally.Rates.active(b)==(day==1),"ticket only")
        var q=Offer.new()
        q.set_day(b)
        q.flour=PRICES[b.season()][0]
        q.fruit=PRICES[b.season()][1]
        if day>1:
            check(q.stamp_ticket(b) and Tally.Rates.active(b),"real departure")
            b.quote=[5,6]
        if day<=5:every_tray()
        else:
            t.rate.read_ticket(b)
            check(t.rate.flour==2 and t.rate.fruit==2,"wrapped schedule")
    print("Five markets, ",visits," ordered trays, ",failures," errors")
    quit(1 if failures else 0)
