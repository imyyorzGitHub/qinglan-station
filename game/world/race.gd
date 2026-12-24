extends RefCounted
## An actual connected set of three rotating pieces. The north inlet feeds
## the first bend. Flow through each section requires reciprocating sockets.
const CHANNEL=preload("res://shaders/spring.gdshader")
const WATER=preload("res://assets/textures/meadow.png")
const ROOT=Vector3(-18.03,6.29,-18.58)
const CENTRES=[Vector3.ZERO,Vector3(1.48,0,0),Vector3(1.48,0,1.48)]
const DIR=[Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT]
const INLETS=[0,3,0]
const OUTLETS=[1,2,2]
var turns=[3,0,1]
var blocks=[]
var channel=preload("res://world/aqueduct.gd").new()
var hand_index=-1
var hand_active=false
var lowered_from=.0
var snap_back=false
var rush=.0
var drive=.0
var stroke_rate=3.51
var stream:Node3D
var pond:Node3D
var body:Node3D
var town
var connected=0
var water=0.
var mats=[]
var locked=false
var rotating=-1
var target_rot=0.
var rotate_from=0.
var rotate_time=0.
var points=[]
var dry_level=0.
var beat=0.
# Twenty boards, 2 m at the lip. The stream falls .11 m per metre;
# their tips rise clear after ~.256 rad past bottom dead centre.
func paddle(theta):
    beat=fposmod(theta-.016-.256,TAU*.05)/(TAU*.05)
    mats[1].set_shader_parameter("paddles",Vector2(beat,drive))
static func solved_degrees(s):
    var progress=0
    for i in 3:
        var a=posmod(int(s[i]),4)
        var b=(a+(2 if i==2 else 1))%4
        if not ((a==INLETS[i] and b==OUTLETS[i]) or (a==OUTLETS[i] and b==INLETS[i])): break
        progress+=1
    return progress
func setup(owner):
    town=owner
    town.block(-17.28,-18.58,1.59,.78,1.07)
    town.block(-16.55,-17.07,.76,.71,1.12)
    town.block(-18.03,-20.49,.82,1.29,1.64)
    town.landmarks["source"]=town.land.at(-15.36,-17.307)
    if not owner.graphics: return
    for i in 4:
        var mat=ShaderMaterial.new()
        mat.shader=CHANNEL
        mat.set_shader_parameter("type",i)
        mat.set_shader_parameter("paint",WATER)
        mat.set_shader_parameter("terrain",town.land.terrain_image)
        mat.set_shader_parameter("leaves",town.land.FOLIAGE)
        mat.set_shader_parameter("shelter",town.land.shelter)
        mat.set_shader_parameter("rate",.29 if i==2 else 1.)
        mats.append(mat)
    body=town.kit.make("Sluice",town,ROOT)
    for i in 3:
        var part=town.kit.make("Chute" if i==2 else "Elbow",body,CENTRES[i])
        part.rotation.y=-PI*.5*turns[i]
        blocks.append(part)
    town.kit.make("Mossbank",town,ROOT,.0,1.,38.)
    for i in 4:
        town.kit.make("Shoal%d"%i,town,ROOT,.0,1.,38.)
    channel.setup(self)
    stream=Node3D.new()
    stream.name="Brook"
    town.add_child(stream)
    pond=water_plane(town,Vector3(-16.98,3.028,7.54),8.46,7.12,2)
    build_brook()
    restore(turns)
func build_brook():
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var prev=[]
    var travel=0.
    for i in 96:
        var z=-16.531+i*.246
        var x=-16.55+.14*sin(z*.63)
        var y=level(z)-.071-.084*smoothstep(4.14,4.87,z)
        var w=lerpf(.821,1.338,smoothstep(-16.53,-15.73,z))
        var row=[Vector3(x-w,y,z),Vector3(x+w,y,z)]
        if i>0:
            var start=travel
            travel+=row[0].distance_to(prev[0])
            for p in [[prev[0],0,start],[prev[1],1,start],[row[0],0,travel],[row[0],0,travel],[prev[1],1,start],[row[1],1,travel]]:
                st.set_uv(Vector2(p[1],p[2]*.71))
                st.add_vertex(p[0])
        prev=row
        points.append(Vector3(x,y,z))
    var shape=MeshInstance3D.new()
    shape.mesh=st.commit()
    stream.add_child(shape)
    shape.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    shape.material_override=mats[1]
func level(z):
    var stops=[[-22.,5.75],[-17.2,5.7],[-15.,5.3],[-12.,4.6],[-8.,4.16],[-4.,3.5],[-1.7,3.15],[0.,3.11],[4.,3.11],[10.,3.11]]
    for i in range(1,stops.size()):
        var b=stops[i]
        var a=stops[i-1]
        if z<=b[0]:
            return lerpf(a[1],b[1],clampf(inverse_lerp(a[0],b[0],z),0.,1.))
    return 3.11
func water_plane(parent,p,w,h,type):
    var node=MeshInstance3D.new()
    parent.add_child(node)
    node.position=p
    var shape=PlaneMesh.new()
    shape.size=Vector2(w,h)
    node.mesh=shape
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.material_override=mats[type]
    return node
func restore(values):
    turns=values.duplicate()
    rotating=-1
    for i in blocks.size():
        blocks[i].rotation.y=-turns[i]*PI*.5
        blocks[i].position.y=.0
    connected=solved_degrees(turns)
    locked=connected==3
    water=1. if locked else 0.
    drive=water
    rush=5.77 if locked else .0
    hand_active=false
    hand_index=-1
    if town.graphics:channel.refresh(self)
    update_flow()
func update_flow():
    if not town.graphics: return
    channel.pipe(self)
    stream.visible=locked and rush>.329
    var front=clampf(-15.92+7.22*maxf(.0,rush-.329),-16.47,8.04) if locked else -17.72
    mats[1].set_shader_parameter("mouth",front)
    stream.position.y=-.017*(1.-drive)
    pond.visible=water>.027
    pond.position.y=lerpf(2.766,3.031,smoothstep(.03,1.,water))
    town.green.irrigate(water)
func return_handle():
    if not hand_active:return
    blocks[hand_index].rotation.y=-turns[hand_index]*PI*.5
    blocks[hand_index].position.y=.0
    hand_active=false
    hand_index=-1
    connected=solved_degrees(turns)
    update_flow()
func lift(i,swing):
    if rotating>=0 or locked:return
    hand_active=true
    hand_index=i
    blocks[i].rotation.y=-turns[i]*PI*.5-swing
    blocks[i].position.y=.087*smoothstep(.0,.223,absf(swing))
    connected=mini(i,connected)
    channel.pipe(self)
func drop(amount):
    if not hand_active:return
    var i=hand_index
    hand_active=false
    hand_index=-1
    rotate_from=blocks[i].rotation.y
    lowered_from=blocks[i].position.y
    target_rot=-PI*.5*(turns[i]+amount)
    turns[i]=posmod(turns[i]+amount,4)
    rotating=i
    rotate_time=.0
    stroke_rate=1./(.092+.093*absf(rotate_from-target_rot))
    snap_back=amount==0
    channel.pipe(self)
func rotate_piece(i,by=1):
    if locked or rotating>=0 or hand_active or i<0 or i>=3: return false
    rotating=i
    rotate_time=0.
    rotate_from=-turns[i]*PI*.5
    target_rot=rotate_from-by*PI*.5
    stroke_rate=3.51
    lowered_from=.0
    snap_back=false
    turns[i]=posmod(turns[i]+by,4)
    connected=mini(i,connected)
    update_flow()
    return true
func tick(dt):
    var finished=false
    if rotating>=0:
        rotate_time=minf(rotate_time+dt*stroke_rate,1.)
        if town.graphics:
            blocks[rotating].rotation.y=lerpf(rotate_from,target_rot,smoothstep(0.,1.,rotate_time))
            blocks[rotating].position.y=lerpf(lowered_from,.0,smoothstep(.11,1.,rotate_time)) if lowered_from>.0 else .078*sin(PI*rotate_time)
        if rotate_time>=1.:
            rotating=-1
            connected=solved_degrees(turns)
            locked=connected==3
            update_flow()
            finished=not snap_back
    if locked and rush<4.24:
        rush=minf(4.24,rush+dt)
        drive=smoothstep(1.441,2.481,rush)
        water=smoothstep(2.561,3.599,rush)
        update_flow()
    if town.graphics:
        var camera=town.get_viewport().get_camera_3d()
        if camera==null or camera.position.distance_squared_to(ROOT)<486. or (locked and rush<4.27): channel.tick(self,dt)
    return finished
