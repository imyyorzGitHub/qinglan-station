extends "res://tests/nectar.gd"
## All changes of market, including the same market next week. A past
## customer cannot add flour, unlock a new flavour or pay us twice.
const Mould=preload("res://systems/mould_book.gd")
const TRAYS=[[1,1,1,1],[1,0,1,1],[1,0,0,1],[0,0,0]]
var uses=0
func supply(b):
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(2*i)
        b.gather(2*i+1)
func history(b):
    var album=Mould.new()
    check(not album.open(b),"no sale yet")
    for n in range(2,48):
        check(b.dawn(),"new morning")
        supply(b)
        check(b.restore(JSON.parse_string(JSON.stringify(b.save_data()))),"from disk")
        var saved=b.save_data()
        check(album.open(b) and album.recipes.size()==mini(n-1,31),"rolling window")
        check(album.current().day==n-1,"start with yesterday")
        for past in album.recipes.size():
            var rec=album.current()
            check(rec.day==n-1-past,"date")
            var cash=b.tender
            var earned=b.earnings
            var tray=TRAYS[2] if rec.day==1 else TRAYS[rec.day%4]
            var fair=b.FAIRS[(rec.day-1)%5]
            var sales=tray.count(0)*fair[1]+tray.count(1)*fair[2]
            var future=tray.count(0)*b.price(0)+tray.count(1)*b.price(1)
            check(rec.before==sales and rec.today==future,"separate tariffs")
            check(album.repeat(b) and not album.repeat(b),"one print")
            check(b.tray.count(0)==tray.count(0) and b.tray.count(1)==tray.count(1),"number of each")
            if rec.day==1:check(b.tray==tray,"keep the first order")
            check(b.close_tray() and b.projected()==future,"current stock")
            check(b.tender==cash and b.earnings==earned and b.phase==b.WAIT,"no money")
            check(b.restore(JSON.parse_string(JSON.stringify(b.save_data()))) and b.projected()==future,"reload the reprint")
            check(b.restore(saved),"try another")
            album.next(1)
            uses+=1
        check(album.at==0 and not b.tray,"round trip")
        for kind in TRAYS[n%4]:check(b.add(kind),"new batch")
        check(b.pack() and b.bake((n%3)+1) and b.set_out(),"bake")
        sell_all(b)

func all_windows():
    var album=Mould.new()
    for from in range(1,6):
        for now in range(6,11):
            for orders in 5:
                for tray in TRAYS:
                    var b=Ledger.new()
                    b.delivered=true
                    b.water=true
                    b.home=true
                    b.day=now
                    if orders:b.Promise.receive(b,orders)
                    var x=tray.count(0)
                    var y=tray.count(1)
                    var fair=b.FAIRS[from-1]
                    var sales=x*fair[1]+y*fair[2]
                    b.archive=[[from,x,y,sales,3]]
                    check(album.open(b),"history")
                    check(not album.repeat(b) and not b.tray,"no imaginary ingredients")
                    supply(b)
                    var rec=album.current()
                    check(rec.warning.is_empty()==(not orders or b.Promise.met(orders,x,y)),"before pressing")
                    check(album.repeat(b) and rec.today==b.projected(),"dough")
                    if orders:check(b.Promise.fit(b)==rec.warning.is_empty(),"promises are real")
                    uses+=1
    var draft=Ledger.new()
    draft.day=2
    draft.archive=[[1,0,0,0,1],[1,2,0,6,0],[1,0,4,9,1],[2,0,4,8,1],[1,-2,3,0,1]]
    check(not album.open(draft) and not album.repeat(draft),"no broken plates")
func _initialize():
    all_windows()
    history(day_one())
    print("Mould checks ",count," • ",uses," reprints, ",errors," errors")
    quit(1 if errors else 0)
