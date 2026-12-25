extends SceneTree
## All arrangements, every service order, both tray sizes, every weekday.
const Book=preload("res://systems/bakery.gd")
const Lunch=preload("res://systems/luncheon.gd")
var errors=0
var checked=0
func check(ok,why):
    checked+=1
    if not ok:
        if errors<7:printerr("FAIL ",why)
        errors+=1
func bake(b,size):
    b.milled=true
    b.picked=[true,true,true]
    b.shaken=7
    b.fruit_bits=63
    for k in ([0,0,0] if size==3 else [1,0,1,0]):b.add(k)
    check(b.pack() and b.bake(3),"morning batch")
func window(b):
    b.set_out()
    while b.phase==Book.OPEN:
        var ordered=b.order()
        for j in b.remaining_slots():
            if ordered==b.tray[j]:
                b.sell(j)
                break
func first():
    var b=Book.new()
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    bake(b,4)
    check(not Lunch.open(b,0),"the first run is for the bell")
    window(b)
    b.mend()
    b.rang=true
    b.home=true
    b.dawn()
    return b
func verify(b):
    return Book.new().restore(JSON.parse_string(JSON.stringify(b.save_data())))
func _initialize():
    var b=first()
    for season in 5:
        for n in [3,4]:
            var backup=b.save_data()
            bake(b,n)
            var base=b.tender
            var day=b.day
            var plan=Lunch.evaluate(day,n)
            check(plan.ways.size()==24 and plan.low<plan.high and plan.best.size()>0,"different outcomes")
            var table=b.save_data()
            var receipts=0
            for seats in plan.ways:
                var t=b.tray.duplicate()
                check(Lunch.open(b,0) and Lunch.sit(b,seats[0]),"take a seat")
                check(not Lunch.sit(b,seats[0]) and not Lunch.sit(b,-1),"no stack")
                check(Lunch.undo(b) and not Lunch.undo(b),"take it back")
                for s in seats:check(Lunch.sit(b,s),"seat "+str(s))
                check(Lunch.exchange(b.outdoor[1],seats[0],seats[1]) and Lunch.exchange(b.outdoor[1],seats[1],seats[0]),"swap and reverse")
                check(b.outdoor[1]==seats and b.tray==t and b.tender==base,"seating does not spend bread")
                check(Lunch.begin(b) and verify(b),"reopen at table")
                check(Lunch.resume_placing(b) and Lunch.begin(b),"second thought")
                var sale=b.save_data()
                for perm in plan.ways:
                    if n==3 and 3 in perm:continue
                    for i in perm:
                        var j=Lunch.slip(b,i)
                        check(not b.sell(j),"cannot sell at two places")
                        check(Lunch.present(b,i)==b.price(t[j]),"one serving")
                        check(not Lunch.present(b,i),"cannot double serve")
                        check(not Lunch.resume_placing(b),"sale fixed")
                        if b.phase==b.OPEN and seats==plan.ways[0]:
                            var prefix=b.save_data()
                            var taken=perm.slice(0,b.sold.size())
                            check(Lunch.withdraw(b) and verify(b),"paid seats to window")
                            var line=Lunch.queue(b)
                            check(line.slice(0,taken.size())==taken,"window respects order")
                            for who in line.slice(taken.size()):
                                check(who not in taken,"already served")
                            check(b.restore(prefix),"restore table")
                    check(b.phase==Book.CLOSED and b.dining==[day,seats] and verify(b),"held dinner")
                    check(b.tender==base+b.projected(),"same till receipts")
                    check((Lunch.total(day,seats)==plan.high)==bool(b.patches&(1<<b.season())),"award every tied optimum")
                    receipts+=1
                    check(b.restore(sale),"round trip")
                check(b.restore(table),"set another table")
            check(receipts==(144 if n==3 else 576),"all arrangements and orders")
            check(Lunch.open(b,1) and Lunch.withdraw(b) and verify(b),"hold the tray again")
            check(Lunch.open(b,2),"repeat")
            for chair in n:Lunch.sit(b,chair)
            check(Lunch.begin(b),"serve")
            var invalid=b.save_data()
            invalid.outdoor[1][1]=invalid.outdoor[1][0]
            check(not Book.new().restore(invalid),"no shared chair on restore")
            Lunch.present(b,n-1)
            check(verify(b),"partial payment")
            check(Lunch.withdraw(b) and b.phase==Book.OPEN,"return to the window")
            check(b.lunch_count==1 and Lunch.queue(b)[0]==n-1,"serve the last person first")
            window(b)
            check(verify(b) and b.tender==base+b.projected(),"switch to takeaway")
            print("Day ",day," x",n,"  score ",plan.low,"–",plan.high,"  best ",plan.best,"  orders ",receipts)
            check(b.restore(backup),"restore inventory")
        bake(b,4)
        Lunch.open(b,0)
        for i in Lunch.evaluate(b.day,4).best[0]:Lunch.sit(b,i)
        Lunch.begin(b)
        for i in [1,0,3,2]:Lunch.present(b,i)
        check(b.dawn() and verify(b),"following day")
    check(b.patches==31,"five pins")
    print("Lunch ",checked," checks, ",errors," errors")
    quit(1 if errors else 0)
