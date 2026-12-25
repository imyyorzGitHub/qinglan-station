extends RefCounted
## Optional three-stop iris for portraits. The whole draw disappears when
## aiming at scenery. The tasting close-up can also borrow the lens.
const LABELS=["全清晰","浅虚化","深虚化"]
const RADII=[.0,.0056,.0111]
var stop=1
var lens:MeshInstance3D
var glass:ShaderMaterial
var focus=.0
var width=.0
var offered=false

func setup(game):
    var screen=QuadMesh.new()
    screen.size=Vector2(2.,2.)
    glass=ShaderMaterial.new()
    glass.shader=preload("res://shaders/iris.gdshader")
    glass.render_priority=-119
    lens=MeshInstance3D.new()
    lens.name="Iris"
    lens.mesh=screen
    lens.position=Vector3.FORWARD
    lens.material_override=glass
    lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    lens.extra_cull_margin=7.
    lens.hide()
    game.lens.cam.add_child(lens)

func release():
    lens.hide()
    offered=false

func shift(game):
    if game.mode!="photo" or not offered:return
    stop=(stop+1)%RADII.size()
    game.sound.play("focus",-8.,.859+.143*stop)
    measure(game)

func measure(game):
    var v=game.moments
    var camera=game.lens.cam
    var finder=v.finder
    offered=finder.active or v.close
    width=RADII[stop] if offered else .0
    if not finder.active:width*=game.lens.portrait
    lens.visible=width>.0001
    if not lens.visible:return
    var aim:Vector3
    if finder.active:
        aim=finder.subject(.52 if finder.focus.family==finder.KITTEN else finder.zoom)
    else:
        aim=v.body.to_global(v.body.bone("Head")*Vector3(.0,.088,.072))
    focus_on(camera,aim,width)

func focus_on(camera,aim,radius:float):
    width=radius
    lens.visible=width>.0001
    if not lens.visible:return
    focus=clampf(-camera.to_local(aim).z,camera.near+.09,camera.far)
    glass.set_shader_parameter("planes",Vector2(1./camera.near,1./camera.far))
    glass.set_shader_parameter("distance_to_eye",focus)
    glass.set_shader_parameter("iris",width)
