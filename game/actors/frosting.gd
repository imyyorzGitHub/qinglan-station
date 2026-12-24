extends RefCounted
## Surface coordinates are local to the pastry, including after it has
## been carried away. Read the actual height of the crust, lattice, fruit
## and apricot leaf from Blender's two-millimetre ray samples.
const WIDTH=129
const SHADER=preload("res://shaders/sugar.gdshader")
const PATH="res://assets/props/glaze.field"
const SIDES=8
var heights
var mat
var base
var kind
var radius=.086
var ribbon
var centres=PackedVector3Array()
var steps=[]
var total=.0
var cached=-1
var sequence=0
var thickness=1.
func setup():
    heights=FileAccess.get_file_as_bytes(PATH)
    mat=ShaderMaterial.new()
    mat.shader=SHADER
func prepare(item,recipe,servings=1):
    kind=recipe
    base=item
    thickness=[1.,1.,.843,.728][servings]
    radius=.0856 if kind==0 else .0664
    sequence=0
func begin():
    ribbon=MeshInstance3D.new()
    ribbon.name="HoneyTrail"
    ribbon.material_override=mat
    ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    base.add_child(ribbon)
    sequence+=1
    total=.0
    cached=-1
    steps=[]
    centres.clear()
    return ribbon
func sample(point):
    var ix=clampi(roundi(point.x*500.)+64,2,126)
    var iz=clampi(roundi(point.y*500.)+64,2,126)
    var n=ix+WIDTH*(iz+WIDTH*kind)
    var highest=0
    var centre=heights.decode_u16(n*2)
    # A viscous drop bridges cracks narrower than the flow itself.
    for row in range(n-2*WIDTH,n+2*WIDTH+1,WIDTH):
        for j in range(-2,3): highest=maxi(highest,heights.decode_u16(2*(row+j)))
    var surface=maxf(centre*.00001,highest*.00001-.0004)
    return Vector3(point.x,surface+.00317+.00118*sequence,point.y)
func point(p):
    return sample(p*radius)
func contact(p):
    return base.to_global(point(p))
func draw(p:Vector2):
    var loc=p.limit_length(1.)*radius
    if centres.is_empty():
        centres.append(sample(loc))
        steps.append(.0)
        return
    var last=centres[-1]
    var from=Vector2(last.x,last.z)
    var dist=from.distance_to(loc)
    if dist<.00161:return
    var count=ceili(dist/.0035)
    for k in count:
        var q=sample(from.lerp(loc,(k+1.)/count))
        total+=dist/count
        steps.append(total)
        centres.append(q)
func flush():
    if cached==centres.size() or centres.size()<2:return
    cached=centres.size()
    var count=centres.size()
    var offsets=PackedVector3Array()
    var normals=PackedVector3Array()
    var indices=PackedInt32Array()
    offsets.resize(count*SIDES)
    normals.resize(count*SIDES)
    indices.resize((count-1)*SIDES*6)
    var prev=Vector3.RIGHT
    for i in count:
        var a=centres[maxi(i-1,0)]
        var c=centres[mini(i+1,count-1)]
        var v=c-a
        var tangent=Vector3(v.x,0.,v.z)
        var axis=prev
        if tangent.length_squared()>.00000001:axis=tangent.normalized().cross(Vector3.UP)
        prev=axis
        var r=(.00535 if kind==0 else .00419)*thickness*(.927+.076*cos(steps[i]*184.))
        r*=.52+.48*smoothstep(.0,.0063,minf(steps[i],total-steps[i]))
        for s in SIDES:
            var angle=TAU*s/SIDES
            var dir=Vector3.UP*cos(angle)+axis*sin(angle)
            var j=i*SIDES+s
            normals[j]=dir
            offsets[j]=centres[i]+dir*r
            if i==count-1:continue
            var k=i*SIDES+(s+1)%SIDES
            indices[j*6]=j
            indices[j*6+1]=j+SIDES
            indices[j*6+2]=k
            indices[j*6+3]=k
            indices[j*6+4]=j+SIDES
            indices[j*6+5]=k+SIDES
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=offsets
    arrays[Mesh.ARRAY_NORMAL]=normals
    arrays[Mesh.ARRAY_INDEX]=indices
    var mesh=ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    ribbon.mesh=mesh
func clear():
    centres.clear()
    steps.clear()
    base=null
    ribbon=null
