extends RefCounted
## A place for a pencil, four postage wells, airmail paper and the
## same folded note that will travel with Sugar. The lid faces +Z.
const Slip=preload("res://actors/pigeonpaper.gd")
const MODELS=preload("res://assets/props/airletter.glb")
const FONT=preload("res://assets/fonts/brush.ttf")
const PIN=Vector3(-.0479,.0021,.00002)
const SLOT=.0298
const SHAFT=Vector3(-.1171,-.05947,.0046)
const GRIP=.0321
var g
var page=Slip.new()
var root
var board
var pencil
var case1
var selection
var stocks=[]
var mounts=[]
var code=1
var motion=.0
var loose=Vector3.INF
var release=Vector3.INF
var ready=false

static func well(i):
    return Vector3(.06702+.04072*(i%2),.02173-.04212*(i/2),.00328)

static func flat(v):
    return Transform3D(Basis(Vector3.FORWARD,PI*.5),v)

func letterpress(text1,point,size,ink,font=FONT):
    var t=Label3D.new()
    t.text=text1
    t.font=font
    t.modulate=ink
    t.font_size=79
    t.outline_size=0
    t.pixel_size=size/79.
    t.double_sided=false
    t.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    root.add_child(t)
    t.position=point
    return t

func setup(game):
    if ready:return
    ready=true
    g=game
    var kit=g.town.kit
    kit.read(MODELS)
    root=Node3D.new()
    root.name="LetterCase"
    g.town.add_child(root)
    board=kit.make("WritingCase",root)
    board.rotation.x=PI*.5
    pencil=kit.make("PostPencil",root)
    pencil.transform=flat(SHAFT)
    page.mount(root,g.posthouse.stamps)
    page.node.position=PIN
    var prints=g.posthouse.stamps
    for i in 4:
        var tab=prints.issue(root,i,SLOT)
        tab.position=well(i)
        tab.rotation.z=[.089,-.044,.033,-.091][i]
        mounts.append(tab)
        var s=prints.issue(root,i,SLOT,true)
        s.position=well(i)+Vector3.UP*.0001+Vector3.BACK*.00038
        stocks.append(s)
    letterpress("南 风 邮 局",Vector3(.08727,.05536,.00284),.01011,Color("ffe59c"))
    letterpress("给 你 的 信",Vector3(-.048,.06978,.00032),.00931,Color("ffe9ae"))
    case1=prints.issue(root,0,SLOT,false,true)
    case1.hide()
    root.hide()

func show(code1=1):
    root.show()
    loose=Vector3.INF
    release=Vector3.INF
    page.node.reparent(root,false)
    page.node.transform=Transform3D(Basis.IDENTITY,PIN)
    pencil.transform=flat(SHAFT)
    ready=true
    case1.hide()
    select(code1,true)

func select(which,force=false):
    if not force and code==which:return
    code=which
    loose=Vector3.INF
    release=Vector3.INF
    var b=g.book
    var later=b.phase==b.CLOSED
    var active=b.Promise.pending(b,b.Promise.date(b))
    var verse=2 if active and active!=which else 1 if b.Promise.count(b) else 0
    page.compose(code,later,verse)
    page.stamp.hide()
    var i=code-1
    case1.material_override.set_shader_parameter("plate",Vector2(i%2,i/2))
    case1.material_override.set_shader_parameter("border",g.posthouse.stamps.COLOURS[i])
    motion=.0
    for j in 4:stocks[j].show()
    rise(.0,force)

func rise(dt,force=false):
    motion+=dt
    var r=smoothstep(.0,.317,motion)
    for i in 4:
        var u=(1. if g.prefs.reduced else r)*(1. if i==code-1 else .0)
        var h=stocks[i].position.z
        var d=well(i).z+.00038+.00568*u
        stocks[i].position.z=lerpf(h,d,1.-exp(-dt*33.)) if not force else d
        stocks[i].rotation=Vector3(.058*u,.124*u,.013*cos(i)-u*.056)
        var w=SLOT*(1.+u*.124)
        stocks[i].scale=Vector3.ONE*w
    return stocks[code-1].position

func pick(at):
    var best=INF
    var i0=-1
    for i in 4:
        var centre=stocks[i].global_position
        var cam=g.lens.cam
        if cam.is_position_behind(centre):continue
        var u=cam.unproject_position(centre)
        var v=cam.unproject_position(centre+root.basis.x*.0236)
        var d=u.distance_to(at)
        if d<maxf(31.,u.distance_to(v)) and d<best:
            i0=i
            best=d
    return i0

# Move the real perforated strip on a plane two centimetres above
# the desk. Limit the reach to the far corners of the stationery.
func under_cursor(at,height=.0194):
    var cam=g.lens.cam
    var frame=root.global_transform.affine_inverse()
    var p=frame*cam.project_ray_origin(at)
    var d=frame.basis*cam.project_ray_normal(at)
    if d.z>-.001:return Vector3.INF
    return p+d*((height-p.z)/d.z)

func lifting(dt,cursor):
    var n=stocks[code-1]
    if loose==Vector3.INF:loose=n.position
    var aim=n.position
    if cursor!=Vector2.INF:
        var where=under_cursor(cursor)
        if where!=Vector3.INF:
            aim=Vector3(clampf(where.x,-.112,.119),clampf(where.y,-.041,.048),.0194)
    var step=minf((loose-aim).length()*(1.-exp(-dt*31.)),dt*.892)
    loose=loose.move_toward(aim,step)
    if cursor==Vector2.INF and loose.distance_to(n.position)<.00035:
        loose=Vector3.INF
        return n.position
    n.hide()
    case1.show()
    case1.position=loose
    var f=smoothstep(n.position.z,.0194,loose.z)
    case1.scale=Vector3.ONE*lerpf(n.scale.x,page.HONOUR*1.11,f)
    case1.rotation=n.rotation.lerp(Vector3(.032,.06,-.145),f)
    case1.material_override.set_shader_parameter("turn",.133*f)
    return loose

func seal(t):
    var n=stocks[code-1]
    var end=PIN+page.PRINT
    var w=sin(t*PI)
    var held=release!=Vector3.INF
    n.visible=t<.0001 and not held
    case1.visible=(held or t>=.0001) and t<.9999
    page.stamp.visible=t>=.9999
    var u=smoothstep(.0,1.,t)
    if held:
        case1.position=release.lerp(end,u)+Vector3(-.003,.002,.004)*w
        case1.rotation=Vector3(.032,.06,-.145).lerp(page.stamp.rotation,u)
        case1.scale=Vector3.ONE*lerpf(page.HONOUR*1.11,page.HONOUR,u)
        case1.material_override.set_shader_parameter("turn",.133*(1.-u))
        return case1.position
    case1.position=n.position.lerp(end,u)+Vector3(-.006,.007,.038)*w
    case1.rotation=n.rotation.lerp(page.stamp.rotation,u)+Vector3(.074,.267,-.096)*w
    case1.scale=Vector3.ONE*lerpf(n.scale.x,page.HONOUR,u)
    case1.material_override.set_shader_parameter("turn",.246*sin(PI*t))
    return case1.position

func hide():
    if not ready:return
    root.hide()
    page.node.hide()
    pencil.hide()
    if page.node.get_parent()!=root:page.node.reparent(root,false)
    page.node.show()
    pencil.show()
