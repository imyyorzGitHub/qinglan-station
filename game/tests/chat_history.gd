extends "res://tests/placecards.gd"
## Walk all legal first bakes, including the two ways to make nine.
## Visit memories through normal dialogue and through a JSON round trip.
const Story=preload("res://systems/tale.gd")
const Lane=Story.Street
const Phrase=preload("res://actors/phrase.gd")
var found={}
var longest=""
func visit(b):
    check(verify(b),"read save before hello")
    var raw=b.save_data()
    for who in Story.SHORT:
        for idea in Lane.choices(who,b):
            if found.has(idea):continue
            var other=Book.new()
            check(other.restore(raw),"load in lane")
            var names=Lane.choices(who,other)
            for name1 in names:
                if name1==idea:break
                other.tutorial.append(Lane.FLAG+name1)
            var price=other.tender
            var marks=other.earned
            var lines=Story.hello(who,other)
            check(lines==Lane.pair(who,idea),"exchange with "+who+" "+idea)
            check(Story.hello(who,other).size()==1,"break for directions")
            var third=Book.new()
            check(third.restore(JSON.parse_string(JSON.stringify(other.save_data()))),"load after speaking")
            check(not Lane.fresh(who,third)==idea,"once even on reload "+idea)
            check(third.tender==price and third.earned==marks and third.tray==b.tray,"same till")
            found[idea]=who
            for j in lines.size():
                var line=lines[j]
                if line[1].length()>longest.length():longest=line[1]
                check(line[0]==("man" if j==1 else who) and line[1].length()<39,"short exchange")
                var mouth=Phrase.new(line[1])
                check(mouth.length>0 and mouth.length<7.1,"speech")
    check(b.save_data()==raw,"preview does not greet")

func first_story(mix):
    var b=Book.new()
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(i*2)
        b.gather(i*2+1)
    for k in mix:
        b.add(k)
        b.decorate(b.tray.size()-1,1)
    b.flour_dab=2
    visit(b)
    check(b.pack() and b.bake(3),"first day")
    window(b)
    var one=Lane.fresh("lin",b)
    var two=Lane.fresh("pu",b)
    check(one==Lane.TENDER[b.projected()-8] and two=="two_cats","what happened at home")
    visit(b)
    if b.short_by()>0:
        for coin in b.short_by():b.shell(coin)
        check(Lane.fresh("lin",b)=="","enough in the sand")
        b.trade(b.short_by())
    b.mend()
    b.rang=true
    b.home=true
    b.letters.append(4)
    check(Lane.fresh("lan",b)==Lane.EARLY_MIX[b.tray.count(0)],"first memory")
    visit(b)
    b.bouquet=[1,[[3,0,101,7]]]
    b.letters.append_array([2,5,6,7,10])
    b.night_home=1
    b.twins=true
    b.neighbours=3
    b.ever_glide=true
    b.windseed=true
    b.departures=1
    b.lantern=8
    check(b.arrange_lights(b.Lamps.all_plans()[0]) and b.join_table(),"all seated")
    visit(b)
    b.windseed=false
    b.nursery.append([1,10,50])
    b.tutorial.append_array(["lane:postmark","lane:postmark_flour"])
    var snapshot=b.save_data()
    for code in range(1,5):
        check(b.restore(snapshot) and b.Promise.receive(b,code) and b.dawn(),"next day")
        var use=[1,1,1,1] if code==1 else [0,1,0,1] if code<4 else [0,0,0]
        if mix.size()==3:use=[1,0,1,0]
        b.milled=true
        b.picked=[true,true,true]
        b.shaken=7
        b.fruit_bits=63
        for k in use:b.add(k)
        b.pack()
        b.bake(3)
        window(b)
        visit(b)
        b.tutorial.append("press:swallow")
        check(Lane.fresh("lin",b)=="short_wing" and not "coming_back" in Lane.choices("lan",b),"Lin made the first observation")
        visit(b)
        b.tutorial.append("lane:short_wing")
        check(Lane.fresh("lan",b)=="coming_back","another side of the same story")
        visit(b)
    for i in 7:
        check(b.Bottle.turn_in(b,i,b.Bottle.solve(i).recipe)>=0,"drink")
        if i==2:
            visit(b)
            b.flowerboat=true
    b.place(7,Vector3(1.,.0,1.),.0)
    b.Nectar.admit(b,1)
    b.restore_line()
    b.rides=1
    visit(b)
    check(b.dawn(),"next festival")
    b.letters.append(9)
    b.promenade=2
    bake(b,4)
    b.set_out()
    for j in 4:
        for k in b.remaining_slots():
            if b.tray[k]==b.order():
                b.sell(k,b.Nectar.can_give(b))
                break
    check(b.Nectar.install(b,[1,0,0]),"shop front")
    visit(b)
    return b

func _initialize():
    for row in [[0,0,0],[1,1,1,1],[1,0,1,0],[0,1,1,1]]:
        var b=first_story(row)
        for who in Story.SHORT:
            Lane.remember(b,"heard_%d_%s"%[b.day,who])
        for i in 154:
            var key=Story.SHORT.keys()[i%Story.SHORT.size()]
            Story.hello(key,b)
            check(b.talk_log.size()<=46,"bounded")
        for who in Story.SHORT:
            check("heard_%d_%s"%[b.day,who] in b.talk_log,"morning remembered")
        check(verify(b),"long conversation")
    for id in Lane.NOTES:check(id in found,"unreached story "+id)
    print("STREET ",found.size()," exchanges ",checked," checks, ",errors," failed. Longest ",longest)
    quit(int(errors>0))
