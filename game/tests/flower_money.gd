extends SceneTree
## Compare every way of latching the four jars to the six places against
## an independent enumeration and against the continuous LP. A 1 L stop
## suffices in these five cases. No floating point or rounded receipts.
const Market=preload("res://systems/honey_market.gd")
const B=Market.Stock
var h=Market.new()
var calls=0
var bad=0
var visited=0
var ceiling=[0,0,0,0,0]
var best=[0,0,0,0,0]
var closed=[0,0,0,0,0]
var winners=0
func check(yes,reason):
    calls+=1
    if yes:return
    if bad<4:printerr("FAIL ",reason)
    bad+=1

func survey(j):
    if j<4:
        survey(j+1)
        for k in 6:
            if not h.choose(j,k):continue
            survey(j+1)
            check(h.undo(),"undo")
        return
    visited+=1
    var row=h.places.duplicate()
    var qty=Market.decant(row)
    var n=Market.count(row)
    check(qty.min()>=0 and B.cost(qty)==Vector2i(80,60+10*n),"conservation")
    var cash=Market.sales(row)
    var profit=cash-Market.expense(row)
    check(profit==3500+Market.difference(row),"gain")
    best[n]=maxi(best[n],cash)
    if qty[3]==20:closed[n]=maxi(closed[n],cash)
    if Market.lights(row)==2:
        check(n==2 and qty==[80,0,0,0],"two lights")
        winners+=1
    for jar in range(-1,5):
        for seat in range(-2,7):
            var play=h.preview(jar,seat)
            check(h.places==row,"hover cannot charge")
            var changed=h.choose(jar,seat)
            check(changed==(jar>=0 and jar<4 and seat>=-1 and seat<6 and seat!=row[jar] and (seat==-1 or not row.has(seat))),"purchase")
            if changed:
                check(h.places==play and h.before==row and h.picked==jar,"movement")
                var origin=row[jar]
                var added=int(origin==-1)-int(seat==-1)
                var split=int(seat in [0,1])-int(origin in [0,1])
                check(Market.expense(play)==Market.expense(row)+added*200,"one cost")
                check(Market.difference(play)==Market.difference(row)+100*split-50*added,"marginal")
                check(h.undo() and h.places==row,"return")
            else:check(h.places==row,"no charge")
func _initialize():
    for n in 5:
        for a in 9:
            for b in 9-a:
                for pair in 1+(8-a-b)/2:
                    var d=6+n-pair-a
                    if d<0:continue
                    var paid=500*a+200*b+750*pair+150*d
                    ceiling[n]=maxi(ceiling[n],paid)
    survey(0)
    check(visited==1045 and winners==12,[visited,winners])
    check(h.history.is_empty() and h.places==[-1,-1,-1,-1],"home")
    for n in 5:
        var q=Market.compare(n)
        check(q.sealed==closed[n] and q.sold==best[n] and q.sold==ceiling[n],"continuous certificate")
        check(q.estimate>=q.sold and (n<3)==(q.estimate==q.sold),"shadow interval")
        check(q.best==[3500,3550,3600,3550,3500][n],"money to light the boat")
        check(q.mix==Market.decant([[ -1,-1,-1,-1],[0,-1,-1,-1],[1,0,-1,-1],[0,1,2,-1],[0,1,2,3]][n]),"reachable")
    print("Flower money • ",visited," decks, ",calls," checks, ",bad," failures. Sealed ",closed,", open ",best)
    quit(1 if bad else 0)
