extends RefCounted
## Two different grips. The left hand supports the rigid enamel disc, while
## the right hand feels for the edge of the paper. All lengths are metres.
const HANDS="res://assets/actors/peal.glb"
const Z=Vector3.BACK
const FACE=Vector3(.0,-.2326,.0)
const PIN=Vector3(.039,-.562,.0)
const KNOT=Vector3(.0,-.34,.0)
const PRINT=preload("res://shaders/apricot_paper.gdshader")
const FLESH=preload("res://shaders/wrist.gdshader")
const ROOTS=["Finger0","Finger1","Finger2","Finger3","Thumb"]

class Grip:
    var arm:Node3D
    var sk:Skeleton3D
    var joints={}
    var hand:Vector3
    var elbow:Vector3
    var upper:Vector3
    var side:float
    var gap=.0
    var contact=Transform3D.IDENTITY
    func _init(node:Node3D,k:float):
        side=k
        arm=node
        sk=node.get_node("Skeleton3D")
        for i in sk.get_bone_count():joints[sk.get_bone_name(i)]=i
        hand=sk.get_bone_global_rest(joints.Wrist).origin
        elbow=sk.get_bone_global_rest(joints.Fore).origin
        upper=sk.get_bone_global_rest(joints.Arm).origin
    func close_fingers(open:float):
        for i in ROOTS.size():
            var name=ROOTS[i]
            var q=smoothstep(.027*[2,1,0,3,0][i],1.,open)
            var lead=(1. if i==4 else -1.)*side
            var splay=[.11,.031,-.022,-.094,-.112][i]*-side
            var roll=[.251,.233,.207,.197,.284][i]
            var v=[.182,.153,.119,.106,.163][i]
            sk.set_bone_pose_rotation(joints[name],Quaternion.from_euler(Vector3(q*lead*.071,q*lead*roll,q*splay)))
            sk.set_bone_pose_rotation(joints[name+"Tip"],Quaternion.from_euler(Vector3(.0,q*lead*v,.0)))
    func place(target:Transform3D,opening:float,weight:float):
        arm.visible=weight>.0
        if not arm.visible:return
        contact=target
        gap=opening
        # Work from the object back to the shoulder. Translations of
        # the three joints stay at rest, so neither forearm stretches.
        var wrist=target*hand
        var shoulder=Vector3(-.512 if side<0. else .318,-1.237,.463)
        var source=(elbow-hand).normalized()
        var direction=(shoulder-wrist).normalized()
        var away=(target.basis*source).normalized()
        var bend=Quaternion(away,direction)
        var arc=bend.get_angle()
        var follow=minf(.667,.59/maxf(arc,.01))
        var fore=Basis(Quaternion.IDENTITY.slerp(bend,follow))*target.basis
        var elbow_at=wrist+fore*(elbow-hand)
        var towards=Vector3(-.418 if side<0. else .494,-1.46,.541)-elbow_at
        var aim=(upper-elbow).normalized()
        var roll=Quaternion(fore*aim,towards.normalized())
        var sleeve=Basis(Quaternion.IDENTITY.slerp(roll,.779))*fore
        arm.position=elbow_at+sleeve*(upper-elbow)-upper
        sk.set_bone_pose_rotation(joints.Arm,sleeve.get_rotation_quaternion())
        sk.set_bone_pose_rotation(joints.Fore,(sleeve.transposed()*fore).get_rotation_quaternion())
        sk.set_bone_pose_rotation(joints.Wrist,(fore.transposed()*target.basis).get_rotation_quaternion())
        close_fingers(opening)

var pair:Node3D
var left:Grip
var right:Grip
var slip:ShaderMaterial
var float_angle=.0
var slope=.0
var release_time=100.
var released=Transform3D.IDENTITY
var at_lock=Transform3D.IDENTITY
var is_latched=false

func ribbon(r):
    if slip:return
    var red=r.tongue.get_node("Cloth")
    var sheet=PlaneMesh.new()
    sheet.orientation=PlaneMesh.FACE_Z
    sheet.subdivide_depth=27
    sheet.subdivide_width=5
    sheet.size=Vector2(.1,.348)
    sheet.center_offset=Vector3(.0,-.514,.0)
    red.mesh=sheet
    red.transform=Transform3D.IDENTITY
    red.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    red.extra_cull_margin=.43
    slip=ShaderMaterial.new()
    slip.shader=PRINT
    red.material_override=slip

func imprint(r):
    if not r.g.book.repaired:return
    ribbon(r)
    var marked=not r.g.book.emblem.is_empty() and r.g.seal.art.canvas!=null
    slip.set_shader_parameter("printed",marked)
    if marked:slip.set_shader_parameter("print_image",r.g.seal.art.canvas.paper())

func start(r):
    imprint(r)
    if not pair:
        pair=load(HANDS).instantiate()
        r.bell.add_child(pair)
        var mat=ShaderMaterial.new()
        mat.shader=FLESH
        for mesh in pair.find_children("*","MeshInstance3D",true,false):
            mesh.material_override=mat
            mesh.extra_cull_margin=1.31
            mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            mesh.lod_bias=6.
        left=Grip.new(pair.get_node("Coin"),-1.)
        right=Grip.new(pair.get_node("Slip"),1.)
    pair.show()
    is_latched=false
    float_angle=.0
    slope=.0
    release_time=100.
    tick(r)

func stow():
    if pair:pair.hide()
    if slip:
        for key in ["pressed","swing","hinge","brush"]:slip.set_shader_parameter(key,.0)

func lock(r):
    at_lock=r.tongue.transform
    is_latched=true

func bend(r):
    return clampf(float_angle-r.theta,-.648,.648)

func pinch(r):
    var pivot=Basis(Z,r.theta)
    var sheet=Basis(Z,r.theta+bend(r))
    return Transform3D(sheet,r.HOME+pivot*KNOT+sheet*(PIN-KNOT))

func strike(r):
    # Release at the instant of impact, including between render frames.
    release_time=.0
    released=pinch(r)

func drift(r):
    var leave=smoothstep(.0,.116,release_time)
    var take=smoothstep(.244,.693,release_time) if r.step!=r.ANSWER else .0
    return clampf(leave-take,.0,1.)

func follow(r,dt):
    # The paper lags behind the stem. Integrate on the brass clock so
    # a slow render cannot skip the change from tension to free flight.
    release_time+=dt
    var target=r.theta*(.57+.339*drift(r))
    slope+=((target-float_angle)*98.-slope*10.51)*dt
    float_angle+=slope*dt

func pull(r):
    var age=r.age
    if r.step==r.ANSWER:age=1.
    var again=smoothstep(.0,.645,release_time)
    var air=drift(r)
    var begin=1.-smoothstep(.0,.354,age)
    var quiet=1.-smoothstep(.164,.636,age) if r.step==r.ANSWER else 1.
    var drop=1.-quiet
    var open=clampf(begin*1.594+air*1.553+drop,.0,1.)
    var press=(1.-open)
    var pose=pinch(r)
    var point=pose
    if again<1.:
        point=released.interpolate_with(pose,smoothstep(.024,.611,release_time))
        point.origin+=Vector3(.109,-.066,.102)*sin(PI*again)
    point.origin+=Vector3(.329,-.366,.13)*begin+Vector3(.237,-.554,.096)*drop
    point.basis=Basis(Z,-.198*air-.08*drop-.307*begin)*point.basis
    right.place(point,open,quiet)
    slip.set_shader_parameter("hinge",bend(r))
    slip.set_shader_parameter("swing",clampf(slope*.148,-1.,1.))
    slip.set_shader_parameter("pressed",press)

func tick(r):
    if not pair or not pair.visible:return
    var hold=at_lock if is_latched else r.tongue.transform
    var withdraw=r.age if is_latched else .0
    if r.step==r.ANSWER:withdraw=1.
    var open=smoothstep(.0,.164,withdraw)
    var back=smoothstep(.058,.487,withdraw)
    var grip=Transform3D(hold.basis,hold*FACE)
    grip.origin+=Vector3(-.133,-.031,.0)*smoothstep(.046,.198,withdraw)
    grip.origin+=Vector3(-.303,-.746,.136)*back
    grip.basis=Basis(Z,.354*back)*grip.basis
    left.place(grip,open,1.-back)
    if is_latched:pull(r)
    else:right.arm.hide()
