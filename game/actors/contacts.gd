extends RefCounted
## One instanced pass for soft contact under a dozen pairs of shoes.
## Draw only within a few metres of the camera. Each foot follows its
## final pose after all the special gestures, mounts and steps.
const UMBER=preload("res://shaders/umber.gdshader")
const PLANT=preload("res://actors/footplant.gd")
const CAPACITY=64
const UP=Vector3.UP
var batch:MultiMesh
var pool:MultiMeshInstance3D
var next=0
var eye=Vector3.ZERO
var sun=Vector3.ZERO
var low=false
var on=true
var trace=false
var samples=[]
func setup(parent):
    var slab=BoxMesh.new()
    slab.size=Vector3.ONE*2.
    batch=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_custom_data=true
    batch.mesh=slab
    batch.instance_count=CAPACITY
    batch.visible_instance_count=0
    pool=MultiMeshInstance3D.new()
    pool.name="Contacts"
    pool.multimesh=batch
    var coat=ShaderMaterial.new()
    coat.shader=UMBER
    coat.render_priority=-66
    pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pool.material_override=coat
    parent.add_child(pool)

func dab(at:Vector3,front:Vector3,x:float,z:float,h:float,opacity:float,firm=false):
    if opacity<.002 or next>=CAPACITY:return
    var dir=Vector3(front.x,0.,front.z)
    if dir.length_squared()<.00001:dir=Vector3.BACK
    else:dir=dir.normalized()
    var basis=Basis(UP.cross(dir)*x,UP*h,dir*z)
    var roof=clampf(z*.311,.029,.069) if firm else clampf(z*.16,.039,.088)
    var w=Color(opacity,.126 if firm else .24,h/roof,.429 if firm else .697)
    batch.set_instance_transform(next,Transform3D(basis,at))
    batch.set_instance_custom_data(next,w)
    if trace:samples.append([at,dir,x,z,h,opacity,firm])
    next+=1

func tick(g):
    if not batch:return
    # A close-up follows a face or an object. The spot under the boots
    # still belongs to the actor, even in a frozen photograph.
    var man=g.hero.body
    var soles=man.global_position if man.is_visible_in_tree() else Vector3(.0,-125.,.0)
    RenderingServer.global_shader_parameter_set("feet",soles)
    next=0
    if trace:samples.clear()
    if on and not g.salon.active and not g.loft.active:
        eye=g.lens.cam.global_position
        low=g.soft
        sun=-g.land.sun_dir*Vector3(1.,.0,1.)
        visitor(g.hero.body,true)
        for rec in g.crowd.people.values():
            visitor(rec.actor,false)
        if g.sands.kid:visitor(g.sands.kid,false)
        kitten(g.pets)
    batch.visible_instance_count=next
    pool.visible=next>0

func visitor(actor,lead):
    if not actor.is_visible_in_tree() or not actor.sk or not actor.sk.is_visible_in_tree():return
    var pose=actor.global_transform
    var base=pose.origin
    var dist=eye.distance_squared_to(base)
    if dist>256.:return
    var visible=1.-smoothstep(121.,256.,dist)
    var k=pose.basis.y.length()
    if k<.15:return
    var dir=pose.basis.z
    # The depth buffer also contains raised decks, stairs and flight
    # surfaces that have no collision shape. Falloff doubles as a lift.
    var seat=base+dir*(.039+.263*actor.sit_blend)
    dab(seat,dir,k*.431,k*.356,.449*k,visible*(.162 if lead else .257))
    if not lead and low:
        dab(base+sun*.579*k,sun,k*.367,(sun.length()*.731+.177)*k,.647,visible*.268)
    var close=1.-smoothstep(52.,105.,dist)
    if close<.002:return
    for which in ["FootR","FootL"]:
        if not actor.index.has(which):continue
        var end=pose*actor.bone(which)
        var heel=end*PLANT.HEEL
        var toe=end*PLANT.BALL
        var ahead=toe-heel
        dab(heel.lerp(toe,.076),ahead,.108*k,.139*k,.141*k,.446*close,true)
        dab(heel.lerp(toe,.936),ahead,.128*k,.157*k,.153*k,.437*close,true)
func kitten(pets):
    var cat=pets.cat
    if not cat.is_visible_in_tree():return
    var base=cat.global_position
    var d2=eye.distance_squared_to(base)
    if d2>196.:return
    var visible=1.-smoothstep(81.,196.,d2)
    var dir=cat.global_basis.z
    dab(base,dir,.238,.381,.322,.355*visible)
    if low:dab(base+sun*.224,sun,.321,.383,.279,.189*visible)
    var close=1.-smoothstep(35.,81.,d2)
    if close<.002:return
    for leg in pets.soles.limbs:
        # Petals, a greeting or the warm loaf can lift a wrist after
        # the walk solver. Keep the contact shade on the final pad.
        var center=leg.node.to_global(leg.pad if leg.floor_at.is_finite() else leg.center)
        dab(center,dir,.071,.097,.096,.474*close,true)
