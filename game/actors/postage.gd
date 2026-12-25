extends RefCounted
## Tiny comb perforations around all four edges. The holes are gaps
## in the paper, so the cut silhouette is there even in depth passes.
const PRINT=preload("res://assets/textures/southwind.png")
const GILT=preload("res://shaders/southwind.gdshader")
const P=preload("res://systems/promises.gd")
const FONT=preload("res://assets/fonts/serif.otf")
const COLOURS=[Color("12634d"),Color("22578a"),Color("af4739"),Color("40345d")]
const TALL=1.13
var paper
var dyes=[]
var vertex=PackedVector3Array()
var coords=PackedVector2Array()
var indices=PackedInt32Array()

static func piece(idx):
    var half=Vector2(PRINT.get_size())*.5
    return Rect2(half*Vector2(idx%2,idx/2)+Vector2(4.,4.),half-Vector2(8.,8.))
func corner(x,y):
    vertex.append(Vector3(x-.5,(.5-y)*TALL,.0))
    coords.append(Vector2(x,y))

func edge(p,q,inward,scallops):
    # Each band is joined to the slightly inset rectangle. Cut the
    # corners on diagonals so adjacent bands never overlap.
    var gap=.043*Vector2(1.,1./TALL)
    var a=p+(Vector2.ONE-2.*p)*gap
    var b=q+(Vector2.ONE-2.*q)*gap
    var k=vertex.size()
    for i in scallops*9+1:
        var u=float(i)/9.
        var n=floorf(u)
        var t=(i%9)/8.
        var c=PI*t
        var h=(n+.5-.333*cos(c))/scallops
        var r=.0213*sin(c)
        if i==0 or i==scallops*9:
            h=0. if i==0 else 1.
            r=.0
        var here=p.lerp(q,h)+inward*r
        var there=a.lerp(b,h)
        corner(here.x,here.y)
        corner(there.x,there.y)
        if i>0:
            indices.append_array(PackedInt32Array([k,k+2,k+1,k+1,k+2,k+3]))
            k+=2

func die():
    var rim=.043
    var rows=18
    var count=16
    for y in rows+1:
        for x in count+1:
            corner(lerpf(rim,1.-rim,x/float(count)),lerpf(rim/TALL,1.-rim/TALL,y/float(rows)))
            if x==0 or y==0:continue
            var j=y*(count+1)+x
            indices.append_array(PackedInt32Array([j-count-2,j-count-1,j-1,j-1,j-count-1,j]))
    edge(Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN/TALL,14)
    edge(Vector2.RIGHT,Vector2.ONE,Vector2.LEFT,16)
    edge(Vector2.ONE,Vector2.DOWN,Vector2.UP/TALL,14)
    edge(Vector2.DOWN,Vector2.ZERO,Vector2.RIGHT,16)
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vertex
    arrays[Mesh.ARRAY_TEX_UV]=coords
    arrays[Mesh.ARRAY_INDEX]=indices
    paper=ArrayMesh.new()
    paper.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    vertex.clear()
    coords.clear()
    indices.clear()
    for i in 4:
        var mat=ShaderMaterial.new()
        mat.shader=GILT
        mat.set_shader_parameter("impressions",PRINT)
        mat.set_shader_parameter("plate",Vector2(i%2,i/2))
        mat.set_shader_parameter("border",COLOURS[i])
        dyes.append(mat)

func issue(parent,idx,w,printed=false,mobile=false):
    if not paper:die()
    var mark=MeshInstance3D.new()
    mark.name="Postage"+str(idx+1)
    mark.mesh=paper
    mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mark.material_override=dyes[idx].duplicate() if mobile else dyes[idx]
    mark.scale=Vector3.ONE*w
    mark.extra_cull_margin=.352
    parent.add_child(mark)
    if printed:
        var face=Label3D.new()
        face.font=FONT
        face.font_size=83
        face.pixel_size=.09/83.
        face.text=P.NAMES[idx]
        face.outline_size=0
        face.modulate=Color("fff1c9")
        face.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
        face.position=Vector3(.0,-.428,.0046)
        face.visibility_range_end=9.117
        face.double_sided=false
        mark.add_child(face)
    return mark

func hang(parent):
    var pins=[]
    for i in 4:
        var stamp=issue(parent,i,.262,true)
        stamp.position=Vector3(.17*(2*(i%2)-1),3.47+.37*(i/2),2.613)
        stamp.rotation.z=[-.041,.037,.023,-.061][i]
        stamp.visibility_range_end=22.
        pins.append(stamp)
    return pins
