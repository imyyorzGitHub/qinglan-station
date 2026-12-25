extends SceneTree
## Exhaust full trays, prices, stamp choices and every sequence of
## payments, including a switch back to the window after any guest.
const B=preload("res://systems/bakery.gd")
const P=preload("res://systems/promises.gd")
const L=preload("res://systems/luncheon.gd")
var bad=0
var calls=0
var roundtrips=0
var trays=0
var mixed=0
var b
var debug=[]
const BASE=[1,0,0,1]

func check(ok,text):
    calls+=1
    if not ok:
        if bad<11:printerr("FAIL ",text," ",debug)
        bad+=1
    return ok
func prep(tray):
    b.milled=true
    b.picked=[true,true,true]
    b.shaken=7
    b.fruit_bits=63
    for kind in tray:check(b.add(kind),"knead")
    check(b.pack() and b.bake(2),"bake")
func counter(reversed=false):
    while b.phase==B.OPEN:
        var what=b.order()
        var ids=b.remaining_slots()
        if reversed:ids.reverse()
        var coins=b.tender
        var paid=0
        for i in ids:
            if b.tray[i]==what:
                paid=b.sell(i)
                break
        if not check(paid>0 and paid==b.price(what) and b.tender-coins==paid,"pay once"):return false
    return check(b.sold.size()==b.tray.size() and b.phase==B.CLOSED,"closed")
func again():
    roundtrips+=1
    return check(b.restore(JSON.parse_string(JSON.stringify(b.save_data()))),"load")
func next_day():
    prep(BASE)
    b.set_out()
    counter()
    if b.day==1:
        check(b.mend(),"mend")
        b.rang=true
        b.home=true

func fresh():
    b=B.new()
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    check(not P.receive(b,2),"mother first")
    next_day()

func test_ledger():
    fresh()
    var legacy=b.save_data()
    for key in ["first_letter","postbook","postmarks","windmarks"]:legacy.erase(key)
    check(b.restore(legacy) and b.first_letter==0,"old saves work")
    for i in [false,-1,0,5,7,1.01,"1",null]:
        check(not P.receive(b,i),"invalid stamp")
    check(P.receive(b,2,true) and P.receive(b,4) and b.first_letter==2,"next day")
    check(b.windmarks==[0,1,0,0],"changing an order keeps the first flight")
    again()
    check(not P.pending(b) and P.pending(b,2)==4,"no retrospective stamp")
    for day in range(2,43):
        debug=[day]
        check(b.dawn(),"wake")
        var recipe=(day-2)%4+1
        check(P.receive(b,recipe,true),"book")
        again()
        prep([[1,1,1,0],BASE,BASE,[0,0,0]][recipe-1])
        check(P.fit(b),"fits")
        check(not P.receive(b,1),"no change after baking")
        b.set_out()
        counter(day%2==1)
        again()
        check(P.count(b)==mini(4,day-1),"one stamp")
        if day==5:
            for pair in [
                ["windmarks",[]],["windmarks",[2,3,4]],["windmarks",[2,.2,4,5]],["windmarks",[2,1,4,6]],
                ["first_letter",0],["first_letter",3],["first_letter",6],
                ["postbook",["x"]],["postbook",[[2,0]]],["postbook",[[2,-1]]],["postbook",[[2,1],[3,4]]],
                ["postbook",[[3,1],[2,1]]],["postbook",[[2,1],[2,2]]],["postbook",[[2,.5]]],
                ["postbook",[[2,1],[8,1]]],["postbook",[[2,1],[3,3],[4,3],[5,4]]],
                ["postmarks",[1,2,3,4]],["postmarks",[0,0,0,0]],["postmarks",[2,2,2,2]],
                ["postmarks",[2,3,4]],["postmarks",[2,3,4,6]],["postmarks",[5,3,4,2]]]:
                var v=b.save_data()
                v[pair[0]]=pair[1]
                check(not b.restore(v) and b.postmarks==[2,3,4,5],["reject",pair])
        check(P.receive(b,4) and P.pending(b)==recipe,"tomorrow is separate")
        again()
    check(b.windmarks==[2,1,4,5],"first four detours")
    check(b.postbook.size()==33 and b.postmarks==[2,3,4,5],"carry old pins")

func by_guest(base,who,amount,stamp):
    var queue=L.queue(b)
    var arrived=b.sold.size()
    var charged=b.tender
    var earned=[]
    for id in b.tray.size():
        var k=P.slot(b,id)
        check(not k in earned,"seat bijection")
        earned.append(k)
    check(P.slot(b,who)==L.slip(b,who),"same item")
    check(L.present(b,who)>0 and L.present(b,who)==0,"no double sale")
    if b.phase==B.CLOSED:
        check((stamp==P.count(b)) and b.tender-base==amount,"patio receipt")
        return
    var saved=b.save_data()
    check(L.withdraw(b) and b.lunch_count==arrived+1,"switch")
    queue=L.queue(b)
    check(queue[arrived]==who,"queue preserves customers")
    counter(true)
    check(stamp==P.count(b) and b.tender-base==amount,"mixed receipt")
    mixed+=1
    if mixed%103==0:again()
    check(b.restore(saved) and b.tender>charged,"resume meals")
    for other in b.tray.size():
        if L.slip(b,other) in b.sold:continue
        by_guest(base,other,amount,stamp)
        check(b.restore(saved),"return")

func all_trays():
    fresh()
    for day in range(2,7):
        b.dawn()
        var start=b.save_data()
        var cash=b.tender
        for code in range(1,5):
            check(P.receive(b,code),"ask")
            var stats=P.bound(b)
            var best=-1
            var solutions=[]
            var exact=0
            for x in 5:
                for y in 5:
                    if x+y>4 or 2*x+y>6 or x<P.STOCK[code-1].x or y<P.STOCK[code-1].y:continue
                    exact+=1
                    var gain=x*b.price(0)+y*b.price(1)
                    if gain>best:
                        best=gain
                        solutions.clear()
                    if gain==best:solutions.append(Vector2i(x,y))
            check(stats.best==best and stats.ways==solutions and stats.exact.size()==exact and stats.all.size()==13,"constrained optimum")
            for bits in range(17):
                var tray=[]
                if bits==16:tray=[0,0,0]
                else:
                    for k in 4:tray.append((bits>>k)&1)
                    if tray.count(0)>2:continue
                check(b.restore(start) and P.receive(b,code),"reset")
                debug=[day,code,tray]
                prep(tray)
                trays+=1
                var stamp=int(tray.count(0)>=P.STOCK[code-1].x and tray.count(1)>=P.STOCK[code-1].y)
                var amount=tray.count(0)*b.price(0)+tray.count(1)*b.price(1)
                check(int(P.fit(b))==stamp,"agreement")
                var oven=b.save_data()
                b.set_out()
                for i in tray.size():
                    var wanted=b.order()
                    check(wanted==b.tray[P.slot(b,i)],"counter guest")
                    check(P.count(b)==0,"no early award")
                    var slots=b.remaining_slots()
                    slots.reverse()
                    for j in slots:
                        if b.tray[j]==wanted:
                            check(b.sell(j)>0,"exchange equal items")
                            break
                    again()
                check((stamp==P.count(b)) and b.tender-cash==amount,"credit")
                if bad>10:return
                check(b.restore(oven) and L.open(b,2),"patio")
                for i in tray.size():check(L.sit(b,i),"sit")
                check(L.begin(b),"serve")
                var base=b.save_data()
                for who in tray.size():
                    by_guest(cash,who,amount,stamp)
                    check(b.restore(base),"replay other order")
                if bad>10:return
            check(b.restore(start),"overnight")
        next_day()

func _initialize():
    test_ledger()
    all_trays()
    print("Bookings ",calls," checks • ",trays," batches • ",roundtrips," JSON roundtrips • ",mixed," patio/window changes • ",bad," errors")
    quit(int(bad>0))
