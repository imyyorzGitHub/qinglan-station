extends RefCounted
## Gu's paint box never leaves his left hand. Paper, paint and brush
## are in the same coordinates on the hill and in the close-up.
const Tale=preload("res://systems/tale.gd")
const Arm=preload("res://actors/cradle.gd")
const LEAFLET=preload("res://shaders/leaflet.gdshader")
const PRACTICE=[preload("res://assets/souvenirs/sea.jpg"),preload("res://assets/souvenirs/wind.jpg"),preload("res://assets/souvenirs/pond.jpg")]
const SHEET=Vector2(.2916,.18)
const PAD=Vector3(-.146,-.034,.053)
const THUMB=Vector3(-.022,-.042,.014)
# Local contact and the direction of the staff through the space
# between Gu's index finger and thumb when writing.
const INDEX=Vector3(.02224,-.05109,.03468)
const AXIS=Vector3(-.1031,.773,.626)
const ORIGIN=Vector3(.011,.872,.286)
const GRIP=.084
const HEIGHT=.00124
var g
var p
var v
var rack:Node3D
var box:Node3D
var brush:Node3D
var page:MeshInstance3D
var print_mat:ShaderMaterial
var working=false
var time=.0
var lift=.0
var board=Transform3D.IDENTITY
var aim=Vector2(.61,.42)
var height=.051
var point=Vector3.ZERO
var guide=Vector3.ZERO
var distance=.0
var asked=false
var next=-1
var hold=false
var settle=.0
var pause=.0

func setup(game):
    g=game
    p=g.crowd.people.gu
    v=p.actor
    var kit=g.town.kit
    kit.read(preload("res://assets/props/pochade.glb"))
    rack=Node3D.new()
    rack.name="TravellingStudio"
    v.get_child(0).add_child(rack)
    box=kit.make("Pochade",rack,Vector3.ZERO,.0,1.,21.1)
    box.get_child(0).lod_bias=1.361
    brush=kit.make("Martenbrush",rack,Vector3.ZERO,.0,1.,21.1)
    brush.get_child(0).lod_bias=2.61
    page=paper(box,SHEET,Vector3.UP*HEIGHT)
    page.visibility_range_end=12.1
    print_mat=page.material_override
    reset()

static func paper(parent:Node3D,size:Vector2,at:Vector3):
    var view=MeshInstance3D.new()
    parent.add_child(view)
    view.mesh=QuadMesh.new()
    view.mesh.size=size
    view.material_override=ShaderMaterial.new()
    view.material_override.shader=LEAFLET
    view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    view.rotation.x=-PI*.5
    view.position=at
    return view

func sample_page(which):
    if which==next:return
    next=which
    print_mat.set_shader_parameter("sample_page",true)
    print_mat.set_shader_parameter("print",PRACTICE[which])
    print_mat.set_shader_parameter("shelter",1.)
    page.show()

func wash(page_texture):
    next=-1
    if page_texture==null:
        page.hide()
        return
    print_mat.set_shader_parameter("shelter",.087)
    print_mat.set_shader_parameter("sample_page",false)
    print_mat.set_shader_parameter("print",page_texture)
    page.show()

func reset():
    time=.0
    lift=.0
    asked=false
    pause=.0
    hold=false
    sample_page(0)
    stop()

func stop():
    working=false
    settle=.0
    rack.hide()

func willing():
    if not v.visible or p.visiting or p.strolling or p.joining:return false
    if p.line>=0 or p.holding>.0 or v.desired_load or v.hold>.168:return false
    if g.crowd.waiting or g.crowd.serving or g.film.porch.active:return false
    if g.crowd.anchored and g.film.partner=="gu":return false
    if g.rain.rain>.061 or g.rain.size.get("gu",.0)>.015:return false
    return g.mode in ["field","photo","garden","act","companion","sit","kite","cycle","tram","press","chat","prep","film"]

func called():
    return g.mode=="field" and g.quest.auto_tag=="say_gu" and g.hero.moving_to

func available():
    if g.mode!="field" or pause>.0 or not willing():return false
    if Tale.reply_waiting("gu",g.book):return false
    return not (g.fairs.after_close() and g.fairs.guest==p)

func ready():
    return available() and absf(v.position.y-g.hero.body.position.y)<1.51

func prepare(dt,far):
    pause=maxf(.0,pause-dt)
    if not willing() or minf(far,v.position.distance_squared_to(g.hero.body.position))>542.:
        if working:stop()
        return
    if not working:
        working=true
        rack.show()
        lift=.184
    time+=dt
    var child=g.hero.body
    distance=child.position.distance_to(v.position)
    var still=p.speed<.13 and not v.talk and v.gait_speed<.381
    var close=distance<3.22 and g.mode=="field" and not g.hero.moving_to
    if close or still:p.greeting=maxf(2.3,p.greeting)
    if v.gesture=="wave":v.gesture=""
    if not still:settle=.0
    else:settle+=dt
    var pose=smoothstep(.113,.731,settle)
    lift=lerpf(lift,pose,1.-exp(-dt*5.31))
    if settle<.21:sample_page((p.step+g.book.day)%3)
    var stroll=.977+time*.171
    var lap=fposmod(stroll,1.)
    var lookout=1.-smoothstep(.23,.323,lap)+smoothstep(.821,.946,lap)
    var color=smoothstep(.26,.346,lap)*(1.-smoothstep(.372,.451,lap))
    var glance=smoothstep(.7,.953,lookout)
    var squiggle=Vector2(.459+.218*sin(time*3.194)+.061*sin(time*12.19),.46+.239*sin(1.742*time)+.113*cos(4.19*time))
    aim=squiggle.lerp(Vector2(1.159,.314),color)
    height=.001+.028*pow(sin(2.34*time),10)+.014*color+.091*glance
    if color>.879:height=.01
    var subject=g.crowd.eye("man") if close else v.to_global(Vector3(.99*sin(.414*time),1.349,6.956))
    if lift>.1:
        var down=v.to_global(guide if guide!=Vector3.ZERO else ORIGIN)
        v.target=down.lerp(subject,glance)
    if close and settle>1.26 and not asked and ready() and rack.is_visible_in_tree():
        if g.banner_time<=.0 and g.toast_time<=.0 and g.visits.talk_time<=.0:
            g.visits.line("gu","小满，画里正好少一顶帽子。",3.49)
            asked=true

func board_pose(k:float,static_view:float):
    var move=smoothstep(.1,1.364,v.gait_speed)
    var pace=move*cos(v.phase*TAU+.911)
    var walk=Vector3(.057,.741+.017*pace,.189+.037*pace)
    var hover=Vector3(-.011*sin(1.179*time),.037+.023*cos(1.748*time),-.022+.016*sin(time*1.676))
    var position=walk.lerp(ORIGIN+hover.lerp(Vector3.ZERO,static_view),k)
    var roll=(.047*cos(time*2.714)+.069*pace)*(1.-static_view)
    var angle=lerpf(.118+.131*pace,.568+sin(time*1.37)*.06,k)
    angle=lerpf(angle,.362,static_view)
    var orientation=Basis(Vector3.UP,PI-.049*(1.-k)-.031*(1.-static_view))*Basis(Vector3.RIGHT,angle)*Basis(Vector3.BACK,roll)
    board=Transform3D(orientation,position)
    # Meet the underside of the board rather than the centre of the page.
    var flat=Basis(Vector3.RIGHT,-.21)*Arm.LEFT
    var palm=Basis(Vector3.RIGHT,-angle*.377)*Basis(Vector3.UP,.09)*flat
    var wrist=board*PAD-palm*THUMB
    Arm.solve(v,1.,wrist,palm,Vector3(.661,-.931,-.41),1.)
    v.fingers(1.,"L",.413,.086)
    board.origin+=v.bone("HandL")*THUMB-board*PAD
    box.transform=board

func paper_spot(uv:Vector2,elevation=.0):
    return Vector3((uv.x-.5)*SHEET.x,HEIGHT+elevation,(uv.y-.5)*SHEET.y)

func palette(i):
    var q=Vector2(.2+(.01453 if i%2 else -.01453),.07704-floori(i/2.)*.02339)
    return Vector2(.5+q.x/SHEET.x,.5-q.y/SHEET.y)

func direct(static_view=.0):
    if not working:return
    board_pose(lift,static_view)
    var stride=cos(v.phase*TAU+1.431)*smoothstep(.1,1.21,v.gait_speed)
    # The wrist arcs over the edge, with a little pronation on an
    # outward stroke. A fixed point between index and thumb grips
    # the brush, even when the tip is pointing down on a walk.
    var here=paper_spot(aim,height)
    var stroke=board*here
    var skew=clampf(.471+.188*(.58-aim.x),.199,.636)
    var shaft=(board.basis*Vector3(skew,.81,.442)).normalized()
    var close=stroke+shaft*GRIP
    var free=Vector3(-.274,.716+.026*cos(time*3.61),.163-.151*stride)
    var carry=Vector3(.038,.921+.13*stride,-.462+.172*stride).normalized()
    var heading=carry.lerp(shaft,lift).normalized()
    var grip=free.lerp(close,lift)
    var rot=Basis(Vector3.BACK,-.281-.033*stride)*Basis(Vector3.RIGHT,-.619+.331*stride)
    var draw=Basis(Vector3.RIGHT,-1.247)*Basis(Vector3.BACK,-.273)*Basis(Vector3.UP,.771)
    var curl=.795-.724*aim.x
    var align=Basis(Quaternion((draw*AXIS).normalized(),shaft))
    var palm=rot.slerp(Basis(shaft,curl)*align*draw,lift)
    var direction=heading.lerp((palm*AXIS).normalized(),lift).normalized()
    Arm.solve(v,-1.,grip-palm*INDEX,palm,Vector3(-.641,-.769,-.71),1.)
    v.fingers(-1.,"R",.876,.057,.0)
    var actual=v.bone("HandR")*INDEX
    point=actual-direction*GRIP
    guide=stroke
    brush.transform=Transform3D(Basis(Quaternion(Vector3.UP,direction)),point)
