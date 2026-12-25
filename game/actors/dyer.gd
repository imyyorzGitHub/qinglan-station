extends RefCounted
## A real in-world work surface. The same ink is transferred to the larger
## cloth at the door and to a small disk on each wax-paper basket.
const Workshop=preload("res://assets/props/printing.glb")
const Ink=preload("res://actors/inkstone.gd")
const Dye=preload("res://shaders/dyer.gdshader")
const ORIGIN=Vector3(-.188,.768,-1.613)
const PEG=Vector3(-.89,2.276,3.506)
const SHEET=.01482
const PAPER=.5179
const PEN=Vector3(.3651,.047,.2004)
const TINT=[Color("166361"),Color("a44450"),Color("245985"),Color("b34123"),Color("3d3c67")]
var g
var a
var q
var canvas
var curtain:Node3D
var flag:ShaderMaterial
var wrapping:ShaderMaterial
var proof:ShaderMaterial
var hands=preload("res://actors/pressing.gd").new()
var desk:Node3D
var brush:Node3D
var types=[]
var spot=Vector3(-2.,-2.,.21)
var last_tint=-1
var raise=.0
var outside=false
var last_hidden=false

func setup(game,design):
    g=game
    a=g.loft
    q=design
func retain():
    if canvas:return
    canvas=Ink.new()
    canvas.setup(g,q)
    if not g.town.kit.parts.has("DyerRod"):g.town.kit.read(Workshop)
    curtain=g.town.kit.make("DyerRod",g.town.bakery,PEG)
    flag=material(2)
    wrapping=material(3)
    for side in [-1.,.0,1.]:panel(side)
    reset_wind()
func reset_wind():
    if flag:
        flag.set_shader_parameter("air",.096 if g.prefs.reduced else 1.)
        flag.set_shader_parameter("raise",.0)
        raise=.0
func use_design(empty):
    if empty and not canvas:return
    retain()
    curtain.visible=not empty
    canvas.display([])
    hue()
func hue():
    if not canvas:return
    var style=g.dress.sample_style[0]
    if last_tint==style:return
    last_tint=style
    var ink=TINT[style]
    flag.set_shader_parameter("dye",Vector3(ink.r,ink.g,ink.b))
    wrapping.set_shader_parameter("dye",Vector3(ink.r,ink.g,ink.b))
func flutter(dt):
    if not curtain or not curtain.visible:return
    hue()
    var h=g.hero.body
    var near=g.mode=="field" and g.hero.grounded and h.position.distance_squared_to(curtain.global_position-Vector3.UP*2.21)<1.18
    var by=1. if near and not g.prefs.reduced else .0
    if !is_equal_approx(raise,by):
        raise=move_toward(raise,by,dt*(1.396 if near else .864))
        flag.set_shader_parameter("raise",smoothstep(.0,1.,raise))
func material(kind,i=0):
    var result=ShaderMaterial.new()
    result.shader=Dye
    result.set_shader_parameter("medium",kind)
    result.set_shader_parameter("relief",i)
    result.set_shader_parameter("icons",Ink.ATLAS)
    result.set_shader_parameter("print_image",canvas.paper())
    result.set_shader_parameter("fibre",a.kit.A)
    if kind==1:
        var swatch=Ink.ink([5,0,3,4,1,3,2,1,5,3,0,4][i])
        result.set_shader_parameter("dye",Vector3(swatch.r,swatch.g,swatch.b))
    return result
func piece(geom,parent,shader):
    var part=MeshInstance3D.new()
    part.mesh=geom
    part.material_override=shader
    parent.add_child(part)
    part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return part
func square(parent,side,place,shader,above=true):
    var geom=QuadMesh.new()
    geom.size=Vector2.ONE*side
    var part=piece(geom,parent,shader)
    part.position=place
    if above:part.rotation.x=-PI*.5
    return part
func wrap(fold,who="",edge=0):
    if edge in [0,3] and g.book.Promise.invited(g.book,who):
        var label=g.posthouse.stamps.issue(fold,g.book.Promise.pending(g.book)-1,.0356)
        label.position=Vector3(.065,.0233,.0023)
        label.rotation.z=-.083
    if not canvas or g.book.emblem.is_empty():return
    var face=square(fold,.055,Vector3(.0,.02616,.01057),wrapping,false)
    face.name="WaxSeal"
    face.visibility_range_end=8.43
func panel(side):
    var vertices=PackedVector3Array()
    var index=PackedInt32Array()
    var uv=PackedVector2Array()
    var cloth=PackedVector2Array()
    for j in 19:
        var v=j/18.
        for i in 31:
            var u=i/30.
            var offset=lerpf(-.296,.296,u) if side==.0 else side*(.303+.356*u+.007*v*v)
            vertices.append(Vector3(offset,-.051-.748*v,.031 if side==.0 else .024))
            uv.append(Vector2(.5+offset/1.318,v))
            cloth.append(Vector2(side,u))
            if j>0 and i>0:
                var k=vertices.size()-1
                index.append_array([k-32,k-31,k,k,k-1,k-32])
    var data=[]
    data.resize(Mesh.ARRAY_MAX)
    data[Mesh.ARRAY_VERTEX]=vertices
    data[Mesh.ARRAY_TEX_UV]=uv
    data[Mesh.ARRAY_TEX_UV2]=cloth
    data[Mesh.ARRAY_INDEX]=index
    var geom=ArrayMesh.new()
    geom.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
    piece(geom,curtain,flag).extra_cull_margin=.62
func block(i):
    return Vector3(-.48+((i%3)-1)*.1074,.0246,(floori(i/3.)-1.5)*.1074)
func pad(i):
    return Vector3(.4912+((i%2)-.5)*.12934,.05381,-.0613+(floori(i/2.)-1)*.1122)
func stroke(p):
    return Vector3(p.x/q.SIDE-.5,.0,p.y/q.SIDE-.5)*PAPER+Vector3.UP*SHEET
func sheet(v):
    return (Vector2(v.x,v.z)/PAPER+Vector2(.5,.5))*q.SIDE
func floor_at(screen,height=SHEET):
    var c=g.lens.cam
    var src=desk.to_local(c.project_ray_origin(screen))
    var direction=desk.global_basis.inverse()*c.project_ray_normal(screen)
    if absf(direction.y)<.00001:return Vector3.INF
    return src+direction*((height-src.y)/direction.y)
func screen(p):
    return g.lens.cam.unproject_position(desk.to_global(p))
func studio():
    if desk:return
    retain()
    a.kit.read(Workshop)
    desk=a.prop("InlayDesk",ORIGIN)
    desk.get_node("Frame").material_override=a.pigment("PrintTools")
    proof=material(0)
    square(desk,PAPER,Vector3.UP*SHEET,proof)
    for i in q.BRUSH:
        var stamp=a.prop("PearBlock",block(i),.0,1.,desk)
        stamp.get_node("Frame").material_override=a.pigment("PrintTools")
        var face=square(stamp,.0736,Vector3.UP*.10263,material(1,i))
        face.name="Relief"
        types.append(stamp)
    brush=a.prop("InkBrush",PEN,.0,1.,desk)
    brush.get_node("Frame").material_override=a.pigment("PrintTools")
    hands.build(a,desk)
    store_brush()
    canvas.display([])
    rest()
func store_brush():
    brush.position=PEN
    brush.rotation=Vector3(.0,.0,-PI*.5)
func rest():
    if not desk:return
    hands.rest()
    for i in types.size():
        types[i].position=block(i)
        types[i].rotation=Vector3.ZERO
    store_brush()
    clear_shade()
func clear_shade():
    proof.set_shader_parameter("hand_shade",.0)
    spot=Vector3(-2.,-2.,.21)
    proof.set_shader_parameter("shadow",spot)
func shade(point,strength=1.):
    proof.set_shader_parameter("hand_shade",strength)
    spot=Vector3(point.x/PAPER+.5,point.z/PAPER+.5,maxf(.0,point.y-SHEET))
    proof.set_shader_parameter("shadow",spot)
func fitting(show=true):
    if show==outside:return
    outside=show
    a.place.visible=not show
    g.town.bakery.visible=show
    for n in a.uphill:
        if is_instance_valid(n):n.visible=show
    if show:
        last_hidden=not g.pets.cat.visible
        g.pets.cat.hide()
        use_design(q.marks.is_empty())
        raise=.0
        flag.set_shader_parameter("raise",.0)
        g.fade=.781
    else:
        g.pets.cat.visible=not last_hidden
        g.fade=.732
func shoot(view,dt=.0,t=.0):
    var cam=g.lens
    var p=curtain.global_position+Vector3.DOWN*.413
    var yaw=.0 if g.prefs.reduced else .143*sin(t*.489)
    var aim=p
    var arm=Vector3(-.276+yaw,.036,2.267)
    var fov=36.7
    if view==1:
        arm=Vector3(1.233+yaw,.03,7.13)
        aim+=Vector3(1.096,.237,.0)
        fov=46.5
    if view==2:
        arm=Vector3(-1.373+yaw,-.312,3.117)
        fov=39.
    if dt>0.:cam.staging(aim+arm,aim,fov,dt)
    else:cam.track(aim+arm,aim,fov)
func look(duration=.0):
    # Relative to the arched window. Keep the round sheet near the
    # centre on both 16:9 and 4:3 with a gently foreshortened far edge.
    var win=g.get_viewport().get_visible_rect().size
    var ratio=win.x/maxf(1.,win.y)
    var factor=maxf(1.,1.643/ratio)
    a.pose(ORIGIN+Vector3(.0,1.173,.382)*factor,ORIGIN+Vector3(.0,.018,.009),40.6,duration)
