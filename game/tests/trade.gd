extends SceneTree
const Shift=preload("res://systems/bakery.gd")
const Race=preload("res://world/race.gd")
var errors=0
var patterns=0
func check(ok,note):
    if not ok:
        errors+=1
        printerr("Unexpected behaviour: ",note)
func _initialize():
    var solutions=0
    for a in 4:
        for b in 4:
            for c in 4:
                if Race.solved_degrees([a,b,c])==3: solutions+=1
    check(solutions==2,"a straight trough has two equivalent orientations")
    for k in range(16):
        var shop=Shift.new()
        check(not shop.add(0),"no dough before milling")
        shop.delivered=true
        shop.water=true
        shop.gates=[0,2,2]
        shop.picked=[true,true,true]
        shop.milled=true
        for i in range(4): shop.add((k>>i)&1)
        if shop.room(1): shop.add(1)
        var x=shop.tray.count(0)
        var y=shop.tray.count(1)
        check(x+y<=4 and 2*x+y<=6,"stock invariant")
        check(shop.close_tray(),"maximal batch")
        check(shop.projected() in [8,9,10],"first day's revenue")
        check(shop.projected()==10 if x==2 else shop.projected()!=10,"unique optimum")
        check(shop.pack() and shop.unpack(),"uncommit")
        check(shop.remove() and not shop.close_tray(),"return ingredients")
        var z=0 if shop.tray.count(0)<x else 1
        check(shop.add(z) and shop.pack() and shop.bake(2) and shop.set_out(),"full cycle")
        check(not shop.bake(1),"no second sale")
        for _j in shop.tray.size():
            var recipe=shop.order()
            for slot in shop.remaining_slots():
                if shop.tray[slot]==recipe:
                    check(shop.sell(slot)>0,"sale")
                    check(not shop.sell(slot),"no duplicate")
                    break
        check(shop.phase==shop.CLOSED and shop.tender==x*3+y*2,"cash and data agree")
        var shortfall=shop.short_by()
        for i in shortfall:
            check(shop.shell(i),"pickup")
            check(not shop.shell(i),"duplicate shell")
        if shortfall>0: check(shop.trade(shortfall),"exchange shortfall")
        check(shop.mend(),"all batches finish")
        check(not shop.mend(),"do not pay twice")
        shop.rang=true
        shop.home=true
        check(shop.dawn(),"next day")
        check(shop.frontier()[0]==8 and shop.frontier()[1].size()==3,"three ties in the picnic")
        var restored=Shift.new()
        check(restored.restore(JSON.parse_string(JSON.stringify(shop.save_data()))),"load")
        check(restored.day==2 and restored.first_bake.size()==x+y,"saved data remains playable")
        patterns+=1
    var baker=Shift.new()
    check(baker.frontier()==[10,[Vector2i(2,2)]],"enumeration")
    baker.earned=5
    baker.home=true
    baker.tender=7
    check(baker.place(0,Vector3.ONE,.22) and baker.place(5,Vector3.ZERO,.33),"decor placement")
    check(baker.yard_funds()==4 and baker.take_back(0) and baker.take_back(0),"refund")
    check(baker.tender==7 and baker.earned==5,"refund currencies")
    var path="user://test-%s.json"%Time.get_ticks_usec()
    baker=Shift.new()
    check(baker.save(path) and baker.save(path),"atomic replace")
    check(baker.restore(baker.read_data(path)),"read file")
    DirAccess.remove_absolute(path)
    DirAccess.remove_absolute(path+".prev")
    print(patterns," bake sequences and 64 channel states. Errors: ",errors)
    quit(1 if errors else 0)
