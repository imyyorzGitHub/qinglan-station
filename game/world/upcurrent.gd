extends RefCounted
## One transparent pass for the thermal and a scatter of petals.
const CURRENT=preload("res://shaders/upcurrent.gdshader")
const COLOUR=[Color("ffcc27"),Color("57f2d2"),Color("ff9161"),Color("ffc92d")]
var drift
var paint
var plant=SurfaceTool.new()

func setup(g):
    drift=MeshInstance3D.new()
    drift.name="Upcurrent"
    drift.extra_cull_margin=7.
    drift.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    paint=ShaderMaterial.new()
    paint.shader=CURRENT
    plant.begin(Mesh.PRIMITIVE_TRIANGLES)
    var seq=[Vector2(0,0),Vector2(0,1),Vector2(1,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]
    for j in 3:
        var width=.058-.0123*j
        for i in 86:
            for point in seq:
                plant.set_uv(Vector2((i+point.x)/86.,float(j)))
                plant.add_vertex(Vector3.UP*(point.y*2.-1.)*width)
    var leaf=[Vector2(-.184,.0),Vector2(-.045,.09),Vector2(.184,.0),Vector2(-.045,-.077)]
    for j in 70:
        for i in [0,1,2,0,2,3]:
            plant.set_uv(Vector2(.0,5.+j))
            plant.add_vertex(Vector3(leaf[i].x,leaf[i].y,.0))
    drift.mesh=plant.commit()
    plant.clear()
    drift.material_override=paint
    g.town.add_child(drift)

func start(g,r):
    if not is_instance_valid(drift):setup(g)
    drift.position=r.view
    paint.set_shader_parameter("warm",COLOUR[r.place])
    drift.show()
    tick(r)

func tick(r):
    if r.swirl>=.891:
        drift.hide()
        return
    paint.set_shader_parameter("clock_s",r.time)
    paint.set_shader_parameter("gust",smoothstep(.0,.887,r.swirl))

func close():
    if is_instance_valid(drift):drift.hide()
