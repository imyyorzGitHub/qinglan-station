extends "res://tests/placecards.gd"
const Train=preload("res://systems/vouchers.gd")
const EXPECTED=[[78,23,1],[122,23,1],[122,26,3],[52,24,1],[141,29,1]]
func independent(day,a):
    var count=0
    var volume=0
    var orders=0
    var harbor=0
    for i in 6:
        if a[i]==0:continue
        count+=1
        volume+=a[i]
        if i>2:harbor+=1
        var n=Train.DEMAND[day][i][a[i]-1]
        if n<=0:return 0
        orders+=n
    if harbor==0 or harbor==count or count>4:return 0
    if volume>[6,5,6,5,7][day] or a.count(1)>[3,3,3,4,3][day] or a.count(2)>[3,2,2,2,3][day]:return 0
    if day in [0,2,3] and a[5]>0 and a[1]==0:return 0
    if day in [0,3] and harbor*2<count:return 0
    if day==4 and harbor*2>count:return 0
    return orders
func roundtrip(b,strip,plan):
    check(not Train.confirm(b) and Train.board(b,strip),"good ticket")
    check(not Train.board(b,strip),"one tour")
    check(verify(b),"seated save")
    check(not Train.punch(b,-1,1) and not Train.punch(b,6,2),"no invisible seats")
    for i in 6:
        var k=strip[i]
        if k==0:
            check(not Train.punch(b,i,1),"only riders")
            continue
        check(not Train.confirm(b),"no one goes hungry")
        check(not Train.punch(b,i,3-k),"wishes")
        check(Train.punch(b,i,k) and not Train.punch(b,i,k),"one parcel")
    check(verify(b),"before the till")
    var balance=b.tender
    var bags=b.bags
    check(Train.confirm(b) and not Train.confirm(b),"one receipt")
    check(not Train.board(b,strip) and not Train.remember(b,strip),"booked")
    check(verify(b),"signed save")
    check(Train.ordered(b)==plan.bags and b.tender==balance,"tomorrow")
    var coins=int((bags+plan.bags)/4)-int(bags/4)
    check(Train.credit(b)==coins,"roll over the odd bags")
    b.dawn()
    check(b.tender==balance+coins and b.bags==bags+plan.bags,"paid at dawn")
    check(verify(b) and not Train.today(b),"new day")
func _initialize():
    var b=first()
    var legacy=b.save_data()
    for field in ["breakfast","bags","tickets"]:legacy.erase(field)
    check(b.restore(legacy),"legacy data")
    check(not Train.can_ride(b),"fix the tram before dinner")
    for idx in range(30):
        bake(b,4)
        window(b)
        if idx==0:check(b.restore_line() and b.tender==0,"new track")
        var base=b.save_data()
        var day=b.day
        var j=(day-1)%5
        var tab=Train.all(day)
        check([tab.all.size(),tab.top,tab.choices.size()]==EXPECTED[j],"census")
        if idx<5:
            print("Day ",day," ",tab.all.size()," trips, top by seats ",tab.by_size," best ",tab.choices)
            for n in 729:
                var strip=[]
                var code=n
                for i in 6:
                    strip.append(code%3)
                    code/=3
                var answer=independent(j,strip)
                var plan=Train.check(day,strip)
                check((answer>0)==plan.ok and (not answer or answer==plan.bags),"independent enumeration")
                if not answer:
                    check(not Train.board(b,strip),"reject overbooking")
                    continue
                check(Train.remember(b,strip) and b.tickets[2]==strip and verify(b),"rough plan")
                check(Train.board(b,strip),"boarding")
                var seating=Train.layout(strip)
                check(seating.size()==4 and seating.count(-1)+plan.seats==4,"chair count")
                check(plan.seats==Train.headcount(plan.mask),"exact passengers")
                check(Train.punch(b,seating.max(),strip[seating.max()]),"last diner")
                Train.return_slips(b)
                check(b.tickets[0]==0 and b.tickets[1]==0,"can step off")
                roundtrip(b,strip,plan)
                check(b.restore(base),"repeat")
        var a=tab.choices[0]
        if idx%7==4:
            b.dawn()
            check(verify(b) and b.bags==base.bags and b.tender==base.tender,"holidays")
            continue
        for fake in [1,true,[0,1,[]],[2,0,a],[0,0,[0]],[1,0,[1,1,0,0,0,0]],[1,1.5,a],[1,71,a],[1,1,"hello"],[1,5,[1,1,1,1,1,1]]]:
            var bad=base.duplicate(true)
            bad.tickets=fake
            check(not b.restore(bad) and not b.tickets,"bad ticket")
        for fake in ["",[day+1,a],[day,[0,0,2,2,2,1]],[0,1],[3,3.5],[3],false]:
            var bad=base.duplicate(true)
            bad.breakfast=fake
            check(not b.restore(bad),"bad order")
        roundtrip(b,a,Train.check(day,a))
    print("PASSBOOK ",checked-errors," passed ",errors," failed")
    quit(1 if errors else 0)
