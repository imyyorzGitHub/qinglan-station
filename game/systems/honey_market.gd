extends RefCounted
## Su has her own stand on the evening flower float. Its order is separate
## from the bakery's invoices. All prices here are hundredths of a shell.
## Each jar travels with its little cap. A change of destination moves a
## purchase without refunding it first or buying the same honey twice.
const Stock=preload("res://systems/bottler.gd")
const FAIR=2
const BASE=[40,0,0,20]
const JARS=4
const COST=200
const WICK=50
const FREE=-1
const SPLIT=2
const SEATS=SPLIT+JARS
var places=[FREE,FREE,FREE,FREE]
var history=[]
var before=[]
var picked=-1
var aim=-1

func reset():
    places.fill(FREE)
    history.clear()
    before.clear()
    picked=-1
    aim=-1

static func count(row):
    return JARS-row.count(FREE)

static func decant(row):
    # Litres are measured on the same decilitre stops as the real wagon.
    # The four finished lemonades are put away. There are exactly two
    # large jugs left unsealed, and four empty glasses.
    var q=BASE.duplicate()
    for target in row:
        if target<0:continue
        if target<SPLIT:
            q[0]+=20
            q[3]-=10
        else:q[2]+=10
    return q

static func sales(row):
    return Stock.pay(FAIR,decant(row))

static func expense(row):
    return COST*count(row)

static func difference(row):
    return sales(row)-expense(row)-Stock.pay(FAIR,BASE)

static func lights(row):
    return clampi(difference(row)/WICK,0,2)

func movable(jar,seat):
    return jar>=0 and jar<JARS and seat>=FREE and seat<SEATS and places[jar]!=seat and (seat==FREE or not places.has(seat))

func preview(jar,seat):
    if not movable(jar,seat):return places
    var row=places.duplicate()
    row[jar]=seat
    return row

func choose(jar,seat):
    if not movable(jar,seat):return false
    history.append(places)
    if history.size()>32:history.pop_front()
    before=places
    places=preview(jar,seat)
    picked=jar
    aim=seat
    return true

func undo():
    if not history:return false
    before=places
    places=history.pop_back()
    for i in JARS:
        if before[i]!=places[i]:
            picked=i
            aim=places[i]
            return true
    return false

# The two counterfactuals here use the actual stock and rates, not the
# number of lamps on the boat. Leaving both jugs sealed restricts new
# purchases to one possible use. Reopening them restores the full value
# of a scoop, but only up to the point where lemon runs out.
static func compare(jars):
    var stock=Stock.stock(FAIR)+Vector2i(0,10*jars)
    var cert=Stock.certificate(FAIR,Stock.rates(FAIR),stock)
    var old=Stock.solve(FAIR)
    var fixed=BASE.duplicate()
    fixed[Stock.NECTAR]+=10*jars
    var price=old.price.y
    var buy=jars*COST
    return {"sold":cert.upper,"sealed":Stock.pay(FAIR,fixed),"estimate":old.upper+jars*price,
        "cost":buy,"best":cert.upper-buy,"mix":cert.recipe,"price":cert.price}
