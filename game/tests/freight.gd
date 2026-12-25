extends SceneTree
const Book=preload("res://systems/bakery.gd")
const Cargo=preload("res://systems/freight.gd")
var b=Book.new()
var checks=0
var issues=0
func check(ok,what):
    checks+=1
    if not ok:
        issues+=1
        if issues<14:printerr("FAIL ",what)
func batch():
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    for k in 3:
        b.shake(k)
        b.gather(2*k)
        b.gather(2*k+1)
    for item in [0,1,0,1]:b.add(item)
    b.pack()
    b.bake(3)
    b.set_out()
    while b.phase==b.OPEN:
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                b.sell(k)
                break
    if b.day==1:
        b.mend()
        b.rang=true
        b.home=true
func validate(name):
    var copy=Book.new()
    check(copy.restore(JSON.parse_string(JSON.stringify(b.save_data()))),name+" restore")
    check(copy.island_income==b.island_income and copy.soda==b.soda and copy.cargo_day==b.cargo_day and copy.freight==b.freight and copy.crates==b.crates and copy.last_run==b.last_run,name+" storage")
func _initialize():
    batch()
    validate("arrival")
    var original=b.save_data()
    for key in ["soda","deck","freight","crates","last_run","cargo_day","shipments","island_income"]:
        original.erase(key)
    check(b.restore(original),"legacy ledger")
    check(b.crates.is_empty() and b.island_income==0,"legacy defaults")
    for k in 5:
        var best=-1
        var correct=[]
        var visited=0
        var rates=Cargo.tariff(k+1)
        for mask in 32:
            var id=[]
            var weight=0
            var income=0
            for j in 5:
                if mask&(1<<j):
                    id.append(j)
                    weight+=2 if j<3 else 3
                    income+=rates[0] if j<3 else rates[1]
            if weight>7:continue
            var pair=Cargo.quantity(id)
            check(Cargo.weight(id)==weight,"weight")
            check(Cargo.price(pair,k+1)==income,"value")
            if income>best:
                best=income
                correct.clear()
            if income==best and pair not in correct:correct.append(pair)
            visited+=1
        var found=Cargo.ways(k+1)
        check(found[0]==best and correct.size()==found[1].size(),"frontier")
        for pair in correct:check(pair in found[1],"multiplicity")
        print("Day ",k+1," ",visited," holds best ",best," ",found[1])
    for i in 34:
        if b.day>1:batch()
        check(Cargo.open(b),"new order")
        b.deck=[Cargo.SEA,22.13,60.837,-.68,1,1]
        validate("on water")
        b.deck=[Cargo.MEADOW,21.,102.614,-.07,0,0]
        for u in [3,4]:check(Cargo.add(b,u),"jar")
        check(not Cargo.add(b,0),"overweight")
        check(Cargo.unload(b)==4,"take back")
        for u in [0,1]:check(Cargo.add(b,u),"fruit")
        check(not Cargo.add(b,1),"no duplicate")
        check(Cargo.weight(b.freight)==7,"full")
        b.soda=true
        validate("island")
        for property in ["freight","deck","island_income","cargo_day","crates"]:
            var wrong=b.save_data()
            match property:
                "freight":wrong[property]=[3,4,0]
                "deck":wrong[property]=[1,.0,-37.,.0,1,1]
                "crates":wrong[property]=[1]
                _:wrong[property]=b.day*18
            check(not Book.new().restore(wrong),"invalid "+property)
        b.deck=[]
        check(Cargo.dock(b),"delivery")
        validate("ashore")
        var before=b.tender
        var fare=Cargo.price(Vector2i(2,1),b.day)
        if i%2==0:
            b.dawn()
            validate("morning stash")
        check(Cargo.finish(b)==0,"no empty delivery")
        for invalid in [[[]],[[1,1],0,0,0,7,0],[[0],0.1,0,2,2,0],[[0],0,1,Cargo.OVEN+.1,10,0],[[1],0.3,0.4,0,8,0],[[0,0],1.,0,0,7,0],[[0],0.9,1.,1,1,4],[[0],1.01,0,0,1,0],[[0],1,0,0,-1,0],[[0.25],0,0,0,0,0]]:
            var corrupt=b.save_data()
            corrupt.catering=invalid
            check(not Book.new().restore(corrupt),"bad prep "+str(invalid))
        b.catering=[[1,0],.7,0.,0.,11.,3.]
        validate("partially done")
        check(Cargo.finish(b)==0 and b.tender==before,"one portion short")
        b.catering=[[1,0,0],0.,0.,0.,17.4,5.2]
        validate("packed")
        check(Cargo.finish(b)==fare,"locked fare")
        check(b.tender==before+fare and Cargo.finish(b)==0,"pay only once")
        if i%2!=0:
            check(not Cargo.open(b),"day limited")
            b.dawn()
        validate("next shift")
    print("Freight complete ",checks," checks ",issues," errors")
    quit(0 if not issues else 1)
