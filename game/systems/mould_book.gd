extends RefCounted
## The old wooden mould can repeat the composition of an actual sold
## tray. The book records counts. No money, flourishes or doneness are
## transferred from an earlier morning.
const Mail=preload("res://systems/promises.gd")
var recipes=[]
var at=0

static func safe(b,row):
    if not (row is Array and row.size()==5):return false
    for value in row:
        if not value is int:return false
    var x=row[1]
    var y=row[2]
    if row[0]<1 or row[0]>=b.day or x<0 or y<0 or x>3 or y>4:return false
    if x+y>4 or 2*x+y>6 or (x+y<4 and 2*x+y<6):return false
    var rate=b.FAIRS[(row[0]-1)%b.FAIRS.size()]
    return row[3]==rate[1]*x+rate[2]*y

func open(b):
    recipes.clear()
    at=0
    var seen={}
    for row in b.archive:
        if not safe(b,row) or seen.has(row[0]):continue
        seen[row[0]]=true
        var day=row[0]
        var weather=(day-1)%b.FAIRS.size()
        var total=row[1]*b.price(0)+row[2]*b.price(1)
        var pieces=[]
        for i in row[1]:pieces.append(0)
        for i in row[2]:pieces.append(1)
        if day==1 and b.first_bake.count(0)==row[1] and b.first_bake.count(1)==row[2] and b.first_bake.size()==pieces.size():
            pieces=b.first_bake.duplicate()
        recipes.append({"day":day,"season":weather,"past":b.FAIRS[weather][0],
            "before":row[3],"today":total,"x":row[1],"y":row[2],"pieces":pieces,
            "warning":Mail.warning(Mail.pending(b),row[1],row[2])})
    return not recipes.is_empty()
func current():
    return recipes[at]

func next(by):
    at=posmod(at+by,recipes.size())
    return current()

func repeat(b):
    if recipes.is_empty() or b.phase!=b.WAIT or not b.ready() or not b.tray.is_empty():return false
    var rec=current()
    var row=[rec.day,rec.x,rec.y,rec.before,0]
    if not safe(b,row) or not b.archive.any(func(old):return old.slice(0,4)==row.slice(0,4)):return false
    if rec.x*b.price(0)+rec.y*b.price(1)!=rec.today:return false
    var carried=b.carried_home
    for piece in rec.pieces:
        if b.add(piece):continue
        b.tray.clear()
        b.carried_home=carried
        return false
    return true
