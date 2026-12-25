extends SceneTree
## Check the actual buffers loaded by Godot. Neighbours must agree on
## the rim at different LODs, and changing quality must not change feet.
const World=preload("res://world/land.gd")
const LIMIT=[.014,.048,.121,.278]
var land
var checks=0
var bad=0
var count=0
var worst=[.0,.0,.0,.0]
var marks={}
var flags=[]
func _initialize():
    call_deferred("start")
func expect(value,why):
    checks+=1
    if value:return
    if bad<8:printerr("FAIL ",why)
    bad+=1

func verify(key:Vector2i,ids:PackedInt32Array,lod:int):
    var w=World.SIDE+1
    var height=land.heights
    var edge=PackedByteArray()
    edge.resize(w*w)
    var samples=0
    var peak=.0
    var reversed=0
    var limit=LIMIT[lod]
    for i in range(0,ids.size(),3):
        var a=Vector2(ids[i]%w,ids[i]/w)
        var b=Vector2(ids[i+1]%w,ids[i+1]/w)
        var c=Vector2(ids[i+2]%w,ids[i+2]/w)
        for j in 3: edge[ids[i+j]]=1
        var u=Vector2(a+Vector2(key))*.4-Vector2.ONE*48.
        var v=Vector2(b+Vector2(key))*.4-Vector2.ONE*48.
        var t=Vector2(c+Vector2(key))*.4-Vector2.ONE*48.
        var h0=height[(key.y+int(a.y))*World.N+key.x+int(a.x)]
        var h1=height[(key.y+int(b.y))*World.N+key.x+int(b.x)]
        var h2=height[(key.y+int(c.y))*World.N+key.x+int(c.x)]
        if (b-a).cross(c-a)<=.0:reversed+=1
        for blend in [Vector3(.3,.3,.4),Vector3(.5,.0,.5),Vector3(.5,.5,.0),Vector3(.0,.5,.5)]:
            var p=u*blend.x+v*blend.y+t*blend.z
            var expected=land.height(p.x,p.y)
            var measured=h0*blend.x+h1*blend.y+h2*blend.z
            if maxf(expected,measured)<-.124:continue
            if "check" in flags and absf(measured-expected)>limit+.00021:
                print("EXCESS ",key," level ",lod," ",p," ",expected," vs ",measured," points ",[a,b,c]," relative ",blend)
            peak=maxf(peak,absf(measured-expected))
            samples+=1
    count+=samples
    worst[lod]=maxf(worst[lod],peak)
    expect(peak<=limit+.00021,"height "+str(key)+" "+str(lod)+" "+str(peak))
    expect(reversed==0,"triangle winding")
    for i in w:
        for j in [i,i+World.SIDE*w,i*w,i*w+World.SIDE]:
            var idx=key.x+j%w+World.N*(key.y+j/w)
            if height[idx]>-.123:expect(edge[j]==1,"continuous seam")
func start():
    flags=OS.get_cmdline_user_args()
    land=World.new()
    root.add_child(land)
    land.setup(true)
    for x in range(-30,34,4):
        for z in range(-31,38,3):
            var point=Vector2(x+.117,z-.482)
            marks[point]=land.floor_y(point.x,point.y)
    var rows=land.contour_data()
    expect(rows.size()==land.terrain_tiles.size() and rows.size()==28,"all tiles")
    for key in rows:
        expect(land.terrain_tiles.has(key),"tile "+str(key))
        for lod in 4:verify(key,rows[key][lod],lod)
    for round in 4:
        var on=round%2==0
        land.lighting(on)
        for q in land.contours:
            expect(q[0].mesh==q[2 if on else 1],"round trip "+str(round))
        for spot in marks:
            expect(marks[spot]==land.floor_y(spot.x,spot.y),"contact "+str(spot))
    print("Tested ",count," points on ",rows.size()," tiles • heights ",worst)
    print("Contours ",checks," checks ",bad," failures")
    quit(1 if bad else 0)
