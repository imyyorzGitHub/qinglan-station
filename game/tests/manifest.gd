extends "res://tests/passbook.gd"
## Every legal mix of passengers and tickets leads to one payable
## manifest. The player can hand off any suffix, in any order.
const Sheet=preload("res://systems/round_sheet.gd")
const Story=preload("res://systems/tale.gd")
func corrupt(b,base,name,bad):
    for value in bad:
        var broken=base.duplicate(true)
        broken[name]=value
        check(not b.restore(broken),"reject invalid "+name+" "+str(value))
        check(b.save_data()==base,"failed parse is transactional")
func try_sheet(b,strip,bag_count):
    var before=b.tender
    var paid=Train.paid(b.bags+bag_count)-Train.paid(b.bags)
    var mask=Train.check(b.day,strip).mask
    check(Train.board(b,strip),"invite")
    for i in 6:
        if strip[i]:check(Train.punch(b,i,strip[i]),"deliver trial")
    check(Train.confirm(b) and b.tender==before,"pending")
    check(b.dawn() and verify(b),"morning")
    check(Sheet.open(b) and Sheet.total(b)==bag_count and Sheet.subtotal(b)==paid and b.tender==before+paid,"one deposit")
    check(b.run_sheet[1]==0 and Sheet.addresses(b)==mask and Sheet.remaining(b)==Train.headcount(mask),"postcodes")
    var snapshot=b.save_data()
    for parts in 64:
        if (parts&mask)!=parts:continue
        check(b.restore(snapshot),"copy morning")
        var colours=b.vanes
        for j in 6:
            var i=5-j
            check(not Sheet.greeted(b,i),"cannot call before receipt")
            if not parts&(1<<i):
                if not strip[i]:check(not Sheet.mark(b,i),"no uninvited addresses")
                continue
            check(Sheet.parcel(b,i)==Train.DEMAND[(b.day-2)%5][i][strip[i]-1],"portion")
            check(Sheet.mark(b,i) and not Sheet.mark(b,i) and Sheet.next(b,i)==0,"deliver once")
            var answered=Sheet.answered(b,i)
            check(Sheet.greeted(b,i)!=answered and not Sheet.greeted(b,i),"one paper leaf")
            var who=Train.KEYS[i]
            check(Story.hello(who,b).size()==3 and Story.hello(who,b).size()==1,"conversation")
        check(b.vanes==(colours|parts),"only answered households")
        var n=Train.headcount(mask-parts)
        check(Sheet.remaining(b)==n and Sheet.open(b)==(n>0),"remaining neighbours")
        check(b.doorbells&parts==parts and b.run_sheet[1]==parts,"signed")
        check(Sheet.entrust(b)==(n>0) and not Sheet.entrust(b),"share")
        for h in 6:check(not Sheet.next(b,h) and not Sheet.mark(b,h),"no more bags")
        check(Sheet.remaining(b)==0 and not Sheet.open(b) and b.tender==before+paid,"no more money")
        if parts in [0,mask]:check(verify(b),"save at the end")
    check(b.restore(snapshot),"restore")
func _initialize():
    var b=first()
    var days=0
    var plans=0
    for j in 10:
        bake(b,4)
        window(b)
        if j==0:check(b.restore_line(),"repair")
        var original=b.save_data()
        var choices=Train.all(b.day).all
        for k in (choices.size() if j<5 else 1):
            var row=choices[k]
            check(b.restore(original),"reset")
            try_sheet(b,row[0],row[1])
            plans+=1
        var day=b.save_data()
        var wrong=b.run_sheet[0].duplicate()
        wrong[0]=7
        corrupt(b,day,"run_sheet",["bad",0,[1,0,false],[wrong,0,false],[b.run_sheet[0],127,true],[b.run_sheet[0],-1,false],[b.run_sheet[0],.5,false],[b.run_sheet[0],0,1]])
        corrupt(b,day,"wheels",["text",[true,0,1,false],[.1,.2,54.,false],[0,0,null,true],[1,2,3,.0],[.2,.2,.0]])
        corrupt(b,day,"doorbells",[64,-1,true,-.1,7111])
        corrupt(b,day,"vanes",[64,-1,true,-.1,7111,[4]])
        if j==0:corrupt(b,day,"vanes",[1,2,4,8,16,32,63])
        var old=day.duplicate(true)
        old.erase("vanes")
        check(b.restore(old) and b.vanes==0 and b.doorbells==day.doorbells,"old breakfast with no pinwheel")
        for field in ["wheels","run_sheet","doorbells"]:old.erase(field)
        check(b.restore(old) and Sheet.occupied(b) and not Sheet.open(b),"legacy breakfast still settled")
        check(b.restore(day),"restore day")
        b.wheels=[-2.317,3.1,.8,true]
        check(verify(b),"riding save")
        b.indoors=[1.,1.,.1]
        check(not verify(b),"the bicycle stays outdoors")
        b.indoors=[]
        b.wheels[3]=false
        for i in 6:
            if Sheet.next(b,i):
                check(Sheet.mark(b,i) and verify(b),"next bell")
                if not Sheet.answered(b,i):check(Sheet.greeted(b,i) and verify(b),"keep coloured leaf")
        days+=1
    check(b.doorbells==Sheet.ALL and b.vanes==Sheet.ALL,"six bells")
    print("BREAKFAST ",days," days ",plans," manifests ",checked-errors," passed ",errors," failed")
    quit(1 if errors else 0)
