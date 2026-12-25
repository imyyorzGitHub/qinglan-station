extends RefCounted
## A second height survey, aligned to the chart. All surfaces use the
## same diagonal as the mainland so a foot on a slope meets the mesh.
const CENTER=Vector2(22.,117.)
const N=161
const WIDTH=32.
const SIDE=40
const HALF=16.
const STEP=.2
const BYTES=N*N*4
const ORIGIN=Vector2(6.,101.)
var heights:PackedFloat32Array
var weights:PackedByteArray
var shoals:ImageTexture
var model:Node3D
func survey():
    var data=FileAccess.get_file_as_bytes("res://assets/nature/lemons.field")
    assert(data.size()==2*BYTES)
    heights=data.slice(0,BYTES).to_float32_array()
    weights=data.slice(BYTES)
func height(x,z):
    if x<6. or x>=38. or z<101. or z>=133.:return -9.
    var u=clampf((x-ORIGIN.x)*5.,.0,159.999)
    var v=clampf((z-ORIGIN.y)*5.,.0,159.999)
    var k=int(u)+int(v)*N
    u-=int(u)
    v-=int(v)
    if u+v<1.:
        return heights[k]*(1.-u-v)+heights[k+1]*u+heights[k+N]*v
    return heights[k+N+1]*(u+v-1.)+heights[k+1]*(1.-v)+heights[k+N]*(1.-u)
func weight(x,z,ch):
    var k=clampi(roundi((x-ORIGIN.x)*5.),0,N-1)+N*clampi(roundi((z-ORIGIN.y)*5.),0,N-1)
    return weights[k*4+ch]/255.
func setup(land):
    var data=heights.to_byte_array()
    var survey_map=Image.create_from_data(N,N,false,Image.FORMAT_RF,data)
    shoals=ImageTexture.create_from_image(survey_map)
    land.sea_mat.set_shader_parameter("citrus",shoals)
    var idx=land.field_indices(1)
    var levels={.043:land.field_indices(2),.151:land.field_indices(4)}
    model=Node3D.new()
    land.add_child(model)
    model.name="Citron"
    var normal=PackedVector3Array()
    normal.resize(N*N)
    for k in N*N:
        var sx=heights[maxi(k-1,0)]-heights[mini(k+1,N*N-1)]
        var sz=heights[maxi(k-N,0)]-heights[mini(k+N,N*N-1)]
        normal[k]=Vector3(sx,.4,sz).normalized()
    for j in range(0,N-1,SIDE):
        for i in range(0,N-1,SIDE):
            var vs=PackedVector3Array()
            var ns=PackedVector3Array()
            var cs=PackedColorArray()
            var highest=-12.
            for b in range(j,j+SIDE+1):
                for a in range(i,i+SIDE+1):
                    var k=b*N+a
                    highest=maxf(highest,heights[k])
                    vs.append(Vector3(a*STEP+ORIGIN.x,heights[k],b*STEP+ORIGIN.y))
                    ns.append(normal[k])
                    cs.append(Color8(weights[k*4],weights[k*4+1],weights[k*4+2],weights[k*4+3]))
            if highest<-.144:continue
            var parts=[]
            parts.resize(Mesh.ARRAY_MAX)
            parts[Mesh.ARRAY_VERTEX]=vs
            parts[Mesh.ARRAY_NORMAL]=ns
            parts[Mesh.ARRAY_COLOR]=cs
            parts[Mesh.ARRAY_INDEX]=idx
            var grid=ArrayMesh.new()
            grid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,parts,[],levels)
            var piece=MeshInstance3D.new()
            model.add_child(piece)
            piece.name="Orchard_%s_%s"%[i,j]
            piece.mesh=grid
            piece.material_override=land.color_mat
            piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
