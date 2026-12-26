extends "res://tests/emboss.gd"
## Check the actual imported meshes, including fruit stalks, in the
## narrow passages. Far from the swept surfaces a bounding box suffices.
## Pressure flattens fruit and dough into each other by design.
const TOL=.001
const TRAVEL=240
var stock=[]
var found={}
var inspected=0
var sweep=0

static func solid(a,b):
    return AABB(a,b-a).grow(TOL)

func frame():
    var v=[
        solid(Vector3(-.49,.905,-.284),Vector3(.49,.9372,.284)),
    ]
    for s in [-1.,1.]:
        v.append(solid(Vector3(-.491,.905,s*.27-.014),Vector3(.491,.9681,s*.27+.014)))
        v.append(solid(Vector3(.477*s-.014,.905,-.284),Vector3(.477*s+.014,.9681,.284)))
        v.append(solid(Vector3(.49*s-.038,.907,-.102),Vector3(.49*s+.038,.966,.102)))
        for z in [-.1115,.1115]:
            v.append(solid(Vector3(.5073*s-.033,.885,z-.033),Vector3(.5073*s+.033,1.242,z+.033)))
    return v

func check_path(slot,shape,fixture):
    var item=iron.stocks[slot]
    if not item.visible:return
    var motion=item.transform
    var box=motion*stock[slot][0]
    for i in fixture.size():
        if not fixture[i].intersects(box):continue
        inspected+=1
        var verts=motion*stock[slot][1]
        for pt in verts:
            if not fixture[i].has_point(pt):continue
            confirm(false,"ingredient %d inside fixture %d at %.3f, %s, %s"%[slot,i,iron.travel,pt,shape])
            break

func passes(seq):
    var pies=seq.count(0)
    var rolls=seq.size()-pies
    b.first_bake=seq
    b.archive=[[1,pies,rolls,3*pies+2*rolls,3]]
    confirm(iron.cards.open(b),"day one in press")
    iron.set_row(g)
    var parts=[]
    for rec in iron.load_order:
        var key=str(rec)
        if key in found:continue
        found[key]=true
        parts.append(rec)
    iron.load_order=parts
    if not parts:return
    var rails=frame()
    for j in TRAVEL+1:
        iron.travel=float(j)/TRAVEL
        iron.force=iron.squash(iron.travel)
        iron.ingredients()
        var y=iron.BASE+iron.HEIGHT-iron.STROKE*iron.force
        var fixture=rails+[
            solid(Vector3(-.55,y-.032,-.159),Vector3(.55,y+.037,.159)),
            solid(Vector3(-.137,y-.034,.151),Vector3(.137,y+.031,.182))]
        for entry in parts:
            sweep+=1
            check_path(entry[0],seq,fixture)
        if errors>0:return

func run():
    await setup_day()
    if not await welcome():
        await finish()
        return
    for item in iron.stocks:
        var piece=item.get_child(0)
        var pts=piece.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
        stock.append([piece.transform*piece.mesh.get_aabb(),piece.transform*pts])
    passes([0,0,0])
    var orders=1
    for mask in 16:
        var pieces=[]
        for j in 4:pieces.append(1 if mask&(1<<j) else 0)
        if pieces.count(0)>2:continue
        orders+=1
        passes(pieces)
    print("Clearances • %d orders, %d unique paths / %d samples, %d narrow passes"%[orders,found.size(),sweep,inspected])
    iron.leave(g)
    check_free()
    await finish()
