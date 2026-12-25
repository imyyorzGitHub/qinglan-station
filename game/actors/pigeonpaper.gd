extends RefCounted
## Two parallel folds across the stock bring the 88.2 mm side down to
## 29.4 mm. Wind it on its short axis, then put it in a brass capsule.
const Autograph=preload("res://actors/autograph.gd")
const Paper=preload("res://shaders/pigeonpaper.gdshader")
const W=.165
const H=.0882
const GRADE=.000113637
const CORE=.00179
const PRINT=Vector3(.057,.0,.000226)
const HONOUR=.0237
const ROWS=12
const COLUMNS=224
var script1=Autograph.new()
var node
var material
var press
var stamp
var index=0
var tint=0
var lead=Vector3.ZERO
var position=.0
var twist=.0
var fold=Vector2.ZERO
var paper: ArrayMesh
var pencil_time=.0
var page_count=0

func mount(parent,stock):
    press=stock
    node=MeshInstance3D.new()
    node.name="Airletter"
    parent.add_child(node)
    material=ShaderMaterial.new()
    material.shader=Paper
    material.set_shader_parameter("size",Vector2(W,H))
    node.material_override=material
    node.extra_cull_margin=.221
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return self

func compose(code,tomorrow=true,variant=0):
    script1.set_up(code,tomorrow,variant)
    index=code-1
    tint=variant
    var vert=PackedVector3Array()
    var face=PackedInt32Array()
    var flag=PackedVector2Array()
    for r in ROWS+1:
        var y=(float(r)/ROWS-.5)*H
        for i in COLUMNS+1:
            var x=(float(i)/COLUMNS-.5)*W
            vert.append(Vector3(x,y,.0))
            if not r or not i:continue
            var n=r*(COLUMNS+1)+i
            face.append_array(PackedInt32Array([n-COLUMNS-2,n-1,n-COLUMNS-1,n-COLUMNS-1,n-1,n]))
    var count=vert.size()
    page_count=count
    flag.resize(count)
    flag.fill(Vector2.ZERO)
    vert.append_array(script1.vert)
    for z in script1.face:face.append(z+count)
    flag.append_array(script1.times)
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vert
    arrays[Mesh.ARRAY_TEX_UV2]=flag
    arrays[Mesh.ARRAY_INDEX]=face
    paper=ArrayMesh.new()
    paper.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    node.mesh=paper
    if not is_instance_valid(stamp):stamp=press.issue(node,index,HONOUR,false)
    stamp.material_override=press.dyes[index]
    stamp.position=PRINT
    stamp.rotation.z=-.048
    write(.0,.0)
    roll(.0)

func write(u,amount=1.):
    pencil_time=clampf(u,.0,1.)*script1.duration
    lead=script1.journey(pencil_time)
    material.set_shader_parameter("elapsed",pencil_time if u>.0 else -.04)
    material.set_shader_parameter("pressure",amount)
    material.set_shader_parameter("contact",Vector2(lead.x,lead.y))
    return lead

func roll(t):
    position=clampf(t,.0,3.)
    var a=smoothstep(.0,1.,t)
    var b=smoothstep(1.,2.,t)
    twist=smoothstep(2.,3.,t)
    fold=Vector2(a,b)
    material.set_shader_parameter("fold",fold)
    material.set_shader_parameter("roll",twist)
    stamp.visible=t<1.73

func radius():
    return sqrt(CORE*CORE+GRADE*W*twist)

func axis():
    return Vector3(-W*.5+W*twist,.0,radius())

func where(a,b,h=.0):
    # Used by the fingertips and tests. Mirrors the vertex calculation.
    var v=Vector3(a,b,h)
    var line1=H/6.
    if absf(b)>line1+.0000005:
        var k=fold.x if b>.0 else fold.y
        var angle=PI*k
        var dist=absf(b)-line1
        var up=sin(angle)
        var co=cos(angle)
        var layer=.000141 if b>.0 else .000296
        v.y=signf(b)*(line1+dist*co-h*up)
        v.z=up*dist+h*co+layer*(1.-co)*.5
    var sx=a+W*.5
    if sx<W*twist:
        var r=sqrt(CORE*CORE+GRADE*sx)
        var angle=2.*(radius()-r)/GRADE
        v=axis()+Vector3(-(r-v.z)*sin(angle),v.y,-(r-v.z)*cos(angle))
    return v

func contact():
    if position<1.:return where(.0163,H*.471)
    if position<2.:return where(-.013,-H*.471)
    return axis()+Vector3(.0,-.001,radius())
