extends SceneTree
## Check every reachable honey stock, subset of neighbours and tray length.
## An unglazed sale of the identical pastry must always earn the same cash.
const Ledger=preload("res://systems/bakery.gd")
const N=preload("res://systems/nectar.gd")
var errors=0
var count=0
var paths=0
func check(good,label):
    count+=1
    if not good:
        if errors<12:printerr("FAIL ",label)
        errors+=1
func prepare(b,three):
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(2*i)
        b.gather(2*i+1)
    for i in ([0,0,0] if three else [1,0,0,1]):check(b.add(i),"tray")
    check(b.pack() and b.bake(2) and b.set_out(),"open")
func next(b):
    for i in b.remaining_slots():
        if b.tray[i]==b.order():return i
    return -1
func sell_all(b):
    while b.phase==b.OPEN: b.sell(next(b))
func roundtrip(b,why):
    var restored=Ledger.new()
    check(restored.restore(JSON.parse_string(JSON.stringify(b.save_data()))),why)
    check(restored.honey==b.honey and restored.poured==b.poured and restored.rosettes==b.rosettes and restored.canvas==b.canvas and restored.fascia==b.fascia and restored.charm==b.charm and restored.morning_jar==b.morning_jar,"reload totals")
func refuse(b,field,v):
    var bad=b.save_data()
    bad[field]=v
    var before=JSON.stringify(b.save_data())
    check(not b.restore(bad) and JSON.stringify(b.save_data())==before,"forged "+field+" "+str(v))
func day_one():
    var b=Ledger.new()
    b.delivered=true
    b.introduced=true
    b.water=true
    b.gates=[0,2,2]
    check(not b.place(b.HIVE,Vector3.ZERO,.0),"gift requires homecoming")
    prepare(b,false)
    sell_all(b)
    check(b.mend(),"repaired")
    b.rang=true
    b.home=true
    for i in 3:b.shell(i)
    check(b.place(b.HIVE,Vector3(-3.,0.,7.),.0),"hive")
    for i in 3:
        check(b.place(i+1,Vector3(-3.+i,0.,8.8),.0),"plant")
        b.watered.append(i+1)
    return b
func archive():
    var b=day_one()
    var total=0
    for n in 48:
        check(N.admit(b,5)==2 and N.admit(b,5)==0 and N.admit(b,6)==1,"evening")
        check(b.dawn() and b.honey==7 and b.morning_jar==0 and b.poured==0,"dawn")
        check(N.admit(b,7)==0,"no duplicate")
        var three=n%3==0
        prepare(b,three)
        var score=N.best(b.day,b.tray.size(),3)
        total+=score
        var choice=0
        for k in 1<<b.tray.size():
            if N.used(b.day,k)<=3 and N.petals(b.day,k)==score:choice=k
        for j in b.tray.size():check(b.sell(next(b),bool(choice&(1<<j)))>0,"best sale")
        check(b.rosettes==total and b.rosettes<=N.max_total(b),"best lifetime")
        if n<31:check(b.rosettes==N.max_total(b),"old trays counted")
        check(N.decorate(b,N.unlocked(b.rosettes)),"unlock")
        roundtrip(b,"archive "+str(n))
    check(b.canvas==4 and b.archive.size()==31,"all shop decorations")
    for i in 5:
        for j in 5:
            for k in 5:
                check(N.install(b,[i,j,k]),"mix")
                check([b.canvas,b.fascia,b.charm]==[i,j,k],"all three parts")
                check(not N.install(b,[2,5,3]) and [b.canvas,b.fascia,b.charm]==[i,j,k],"atomic change")
                roundtrip(b,"facade")
func service(start,stock,three,choice):
    var b=Ledger.new()
    check(b.restore(start),"base restore")
    check(N.admit(b,stock)==N.jars(stock),"one spoon per species")
    check(N.admit(b,stock)==0,"one use")
    var cash=b.tender
    prepare(b,three)
    var expected=cash+b.projected()
    var balance=N.jars(stock)
    var collected=0
    for j in b.tray.size():
        var i=next(b)
        var coin=b.price(b.order())
        var q=N.orders(b.day)[j]
        var glazed=(choice&(1<<j))!=0
        check(N.can_give(b)==(balance>=q[0]),"enough")
        check(N.admit(b,7)==0,"no topping up in service")
        if glazed and balance<q[0]:
            var sales=b.sold.size()
            check(b.sell(i,true)==0 and b.sold.size()==sales,"cannot borrow tomorrow's honey")
            glazed=false
        if glazed:
            balance-=q[0]
            collected+=q[1]
        check(b.sell(i,glazed)==coin and b.sell(i,true)==0,"same price just once")
        check(N.available(b)==balance and b.rosettes==collected,"independent returns")
    check(b.tender==expected and collected<=N.best(b.day,b.tray.size(),N.jars(stock)),"cash and upper bound")
    for i in N.COST.size():
        check(N.decorate(b,i)==(collected>=N.COST[i]),"unlock "+str(i))
        check(b.rosettes==collected and b.tender==expected,"nothing spent")
    check(b.canvas==N.unlocked(collected),"highest style")
    roundtrip(b,"closed")
    paths+=1
func _initialize():
    var b=day_one()
    refuse(b,"honey",1)
    refuse(b,"canvas",1)
    refuse(b,"rosettes",1)
    refuse(b,"charm",1)
    refuse(b,"fascia",-1)
    refuse(b,"fascia",2)
    for parts in [[],[0,1],[0,0,0,0],[0,1,0],[1,0,-1],[0,0,true],[0,0,2]]:
        check(not N.install(b,parts) and [b.canvas,b.fascia,b.charm]==[0,0,0],"reject invalid or locked part")
    refuse(b,"watered",[0])
    refuse(b,"watered",[1,1])
    refuse(b,"watered",[7])
    refuse(b,"morning_jar",8)
    var old=b.save_data()
    for s in ["morning_jar","honey","rosettes","watered","poured","canvas","charm","fascia"]:old.erase(s)
    check(Ledger.new().restore(old),"existing save")
    check(b.dawn(),"day 2")
    for bad in [["honey",-1],["honey",8],["morning_jar",1],["rosettes",1],["poured",16],["canvas",5]]:refuse(b,bad[0],bad[1])
    check(N.best(2,4,3)==5 and N.best(2,3,3)==4,"wait for the fourth visitor")
    for i in 5:
        for three in [false,true]:
            for stock in 8:
                for choice in (8 if three else 16):
                    service(b.save_data(),stock,three,choice)
        prepare(b,true)
        sell_all(b)
        check(b.dawn(),"cycle")
    archive()
    print("Honey service: ",paths," paths, ",count," checks, ",errors," errors")
    quit(1 if errors else 0)
