extends RefCounted
## Minimum height under a cruising bird, in metres. Sample at the current
## position and in front of it to start climbing before reaching the roof.
const W=321
const HALF=160
const SPACING=.4
const PATH="res://assets/nature/roofline.field"
const SEA=.762
const SLOPE=.711
const STEP=SLOPE*SPACING
const SQRT2=1.41421356237
var y=PackedFloat32Array()
var raw=PackedFloat32Array()

func setup():
    if not y.is_empty():return
    var bytes=FileAccess.get_file_as_bytes(PATH)
    var data=bytes.decompress(W*W*4,FileAccess.COMPRESSION_ZSTD)
    assert(data.size()==W*W*4,"Missing post altitude map")
    y=data.to_float32_array()

static func index(x,z):
    return (z+HALF)*W+x+HALF

func sample(p:Vector3):
    var u=clampf(p.x/SPACING+HALF,.0,W-1.0001)
    var v=clampf(p.z/SPACING+HALF,.0,W-1.0001)
    var i=int(v)*W+int(u)
    var dx=u-int(u)
    var a=lerpf(y[i],y[i+1],dx)
    var b=lerpf(y[i+W],y[i+W+1],dx)
    return lerpf(a,b,v-int(v))

func here(x,z):
    return sample(Vector3(x,.0,z))

func start():
    raw.resize(W*W)
    raw.fill(SEA)

func include(p:Vector3,room=.935):
    var u=roundi(p.x/SPACING)
    var v=roundi(p.z/SPACING)
    if absi(u)>HALF or absi(v)>HALF:return
    var i=index(u,v)
    raw[i]=maxf(raw[i],p.y+room)

func shape():
    # Chamfer distance in two passes. One metre of flat margin accounts
    # for bank, body, alighting feet and independently flapping primaries.
    y=raw.duplicate()
    for k in 3:
        var prev=y.duplicate()
        for z in range(1,W-1):
            for x in range(1,W-1):
                var i=z*W+x
                y[i]=maxf(y[i],maxf(maxf(prev[i-1],prev[i+1]),maxf(prev[i-W],prev[i+W])))
    for z in range(1,W-1):
        for x in range(1,W-1):
            var i=z*W+x
            var a=maxf(y[i-1],y[i-W])-STEP
            var d=maxf(y[i-W-1],y[i-W+1])-SQRT2*STEP
            y[i]=maxf(y[i],maxf(a,d))
    for z in range(W-2,0,-1):
        for x in range(W-2,0,-1):
            var i=z*W+x
            var a=maxf(y[i+1],y[i+W])-STEP
            var d=maxf(y[i+W-1],y[i+W+1])-SQRT2*STEP
            y[i]=maxf(y[i],maxf(a,d))
    for k in 4:
        var before=y.duplicate()
        for z in range(1,W-1):
            for x in range(1,W-1):
                var i=z*W+x
                var inner=before[i]*4.+2.*(before[i+1]+before[i-1]+before[i+W]+before[i-W])
                var rest=before[i+W+1]+before[i+W-1]+before[i-W+1]+before[i-W-1]
                y[i]=maxf(raw[i],(inner+rest)*.0625)

func save_map():
    var file=FileAccess.open(PATH,FileAccess.WRITE)
    file.store_buffer(y.to_byte_array().compress(FileAccess.COMPRESSION_ZSTD))
    var amount=file.get_position()
    file.close()
    return amount
