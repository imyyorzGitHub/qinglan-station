extends SceneTree
## Offline attenuation field for a travelling bank of fair-weather clouds.
## The cells live on a torus. Curl the domain at three spatial scales,
## then union broken shoulders with smaller, thinner puffs.
const FILE="res://assets/nature/cumulus.field"
const N=320
const WIDTH=108.
const BANKS=[
    # centre, horizontal radius, vertical radius, slant, opacity
    [-44.,-42.,11.4,7.5,-.28,.92],
    [-14.,-36.,6.4,4.9,-.47,.68],
    [27.,-46.,13.1,8.6,-.45,1.],
    [4.,-21.,12.6,6.3,-.153,.93],
    [-34.,-9.,14.8,8.87,-.382,1.],
    [45.,-12.,9.8,6.8,.095,.76],
    [17.,8.,8.86,5.53,-.341,.773],
    [-13.,13.,10.7,6.71,-.488,.982],
    [-48.,30.,12.1,6.4,-.419,.937],
    [38.,28.,7.7,4.81,-.61,.781],
    [8.,37.,13.1,7.78,-.47,1.],
    [-24.,44.,7.9,4.88,-.173,.661],
]
var rng=RandomNumberGenerator.new()
var shapes=[]
func add(c:Vector2,span:Vector2,a:float,density:float):
    var x=Vector2.RIGHT.rotated(a)
    shapes.append([c,x/span.x,x.orthogonal()/span.y,density,2.38/minf(span.x,span.y)])
func cloud(def):
    var c=Vector2(def[0],def[1])
    var span=Vector2(def[2],def[3])*.839
    var a=def[4]
    var opacity=def[5]
    var steps=roundi(span.x*1.217)
    add(c,span,a,opacity)
    for j in steps:
        var phase=TAU*(j+rng.randf_range(-.31,.31))/steps
        var d=Vector2.from_angle(phase)*span
        var size=span.y*rng.randf_range(.271,.731)
        var reach=rng.randf_range(.699,1.167) if j%6 else 1.546
        var s=Vector2(size,size*rng.randf_range(.619,.982))
        var opacity2=opacity*rng.randf_range(.773,.999) if j%6 else .423
        add(c+reach*d.rotated(a),s,a+rng.randf_range(-.76,.87),opacity2)

func tint(field:PackedFloat32Array,item:Array,points:PackedVector2Array):
    var center:Vector2=item[0]
    var right:Vector2=item[1]
    var side:Vector2=item[2]
    var density:float=item[3]
    var edge:float=item[4]
    var r=maxf(1./right.length(),1./side.length())
    var radius=ceili((r+4.)*N/WIDTH)
    var at=Vector2i((center/WIDTH+Vector2(.5,.5))*N)
    for z in range(at.y-radius,at.y+radius+1):
        var row=posmod(z,N)*N
        for x in range(at.x-radius,at.x+radius+1):
            var i=posmod(x,N)+row
            var p=points[i]-center
            p.x-=WIDTH*roundf(p.x/WIDTH)
            p.y-=WIDTH*roundf(p.y/WIDTH)
            var u=p.dot(right)
            var v=p.dot(side)
            var length2=u*u+v*v
            if length2>1.96:continue
            var blend=smoothstep(1.-.678*edge,1.+.322*edge,sqrt(length2))
            var dark=(1.-blend)*density
            var gain=maxf(.0,1.-absf(field[i]-dark)/.196)
            # Leave the clear portions of the field clear.
            field[i]=maxf(field[i],dark)+gain*gain*.068*minf(dark,field[i])

func make()->PackedByteArray:
    rng.seed=23543942
    for o in BANKS:cloud(o)
    var points=PackedVector2Array()
    var field=PackedFloat32Array()
    field.resize(N*N)
    var bytes=PackedByteArray()
    bytes.resize(N*N)
    for z in N:
        for x in N:
            var p=(Vector2(x+.5,z+.5)/N-Vector2(.5,.5))*WIDTH
            var u=p.x*(TAU/WIDTH)
            var v=p.y*(TAU/WIDTH)
            var a=1.24*sin(6.*v-3.*u)+.52*sin(9.*v+13.*u)+.212*cos(19.*v-26.*u)+.109*sin(38.*v-52.*u)
            var b=.826*cos(3.*u+4.*v)+.39*sin(14.*u-12.*v)+.169*sin(26.*v+19.*u)+.105*cos(68.*u+35.*v)
            points.append(p+Vector2(a,b))
    for item in shapes:tint(field,item,points)
    for i in bytes.size():bytes[i]=clampi(roundi(field[i]*255.),0,255)
    return bytes

func _initialize():
    var write="save" in OS.get_cmdline_user_args()
    var at=Time.get_ticks_msec()
    var buffer=make() if write else FileAccess.get_file_as_bytes(FILE)
    assert(buffer.size()==N*N)
    var full=0
    var clear=0
    var sum=0
    var highest=0
    var boundary=0
    for z in N:
        for x in N:
            var i=z*N+x
            sum+=buffer[i]
            if buffer[i]>182:full+=1
            if buffer[i]<8:clear+=1
            var dx=absi(buffer[z*N+posmod(x+1,N)]-buffer[i])
            var dz=absi(buffer[posmod(z+1,N)*N+x]-buffer[i])
            if x==N-1:boundary=maxi(boundary,dx)
            if z==N-1:boundary=maxi(boundary,dz)
            highest=maxi(highest,maxi(dx,dz))
    var area=float(N*N)
    print("CUMULUS %.3f shade %.3f direct %.3f dense, edge %d seam %d took %d ms"%[sum/(255.*area),clear/area,full/area,highest,boundary,Time.get_ticks_msec()-at])
    if write:
        var f=FileAccess.open(FILE,FileAccess.WRITE)
        f.store_buffer(buffer)
        f.close()
    quit(0 if clear/area>.56 and full/area>.091 and boundary<159 and highest<216 else 1)
