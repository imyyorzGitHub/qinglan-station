extends RefCounted
## She lifts her wrist first. The canvas catches air a little later.
## A change in key pressure changes the lift *immediately* in Traveler,
## without ever reversing the angular velocity of a half-open rib.
const Arms=preload("res://actors/cradle.gd")
const STOCK=preload("res://assets/props/headroom.glb")
const FABRIC=preload("res://shaders/parasol.gdshader")
const PALM=Vector3(-.025,-.048,.011)
const LEATHER=Vector3(.0,.062,.0)
const JOINT=.422
const STAY=.463
const ROOT=.027
const HUB=1.105
const LENGTH=.985
const RAISE=.454
const FURL=.43
var progress=.0
var arm=.0
var spread=.0
var extension=.0
var height=.0
var reveal=.0
var flow=.0
var reach_out=.0
var angle=.0
var curve=.0
var bank=.0
var bank_rate=.0
var spill=.0
var touched=false
var grip=Vector3.ZERO
var shaft=Vector3.UP
var raised=.0
var hitch=.0
var old_velocity=Vector3.ZERO
var ankle=Vector2.ZERO
var swing=Vector2.ZERO
var hang=.0
var material
var tip
var runner=.0
var attachment=Vector2.ZERO
var bail=Vector2.ZERO

func make(kit,body,key):
    if not "ParasolWing" in kit.parts:kit.read(STOCK)
    var cover=kit.make(key+"Wing",body)
    if material==null:
        material=ShaderMaterial.new()
        material.shader=FABRIC
    for piece in cover.get_children():
        piece.material_override=material
        piece.lod_bias=2.71
        piece.extra_cull_margin=.43
    return cover

func reset(h):
    arm=.0
    raised=.0
    hitch=.0
    touched=false
    progress=.0
    extension=.0
    spread=.0
    reach_out=.0
    reveal=.0
    height=.0
    flow=.0
    bank=.0
    bank_rate=.0
    spill=.0
    if is_instance_valid(h.umbrella):h.umbrella.hide()
    ankle=Vector2.ZERO
    swing=Vector2.ZERO
    hang=.0
    if h.spawned:
        h.body.flying=.0
        h.body.suspended=Vector4.ZERO

static func rib(u:float,pitch:float,bend:float):
    var span=u*bend*.5
    var bearing=pitch-span
    var reach=LENGTH*u*(sin(span)/span if span>.0001 else 1.)
    return Vector2(ROOT+sin(bearing)*reach,HUB-cos(bearing)*reach)
func advance(h,dt,holding,yaw_speed):
    var lifted=h.do_glide and h.can_fly and not h.body.desired_load
    var reach=holding and not h.grounded and h.can_fly and not h.body.desired_load
    if not reach and progress<=.0:return
    if progress<=.0:old_velocity=h.velocity
    if h.body.desired_load or not h.can_fly or h.splash:
        reset(h)
        return
    # The lost few frames before the wind takes the canopy are used
    # to close the fingers. A short hop never produces an open parasol.
    var trial=minf(.391,h.time_off/RAISE) if reach else .0
    if lifted:touched=true
    # A mid-air catch starts down at the hip, just like the very
    # first one. Time spent falling must not count as time unfolding.
    var goal=1. if lifted else trial
    progress=move_toward(progress,goal,dt/(RAISE if goal>progress else FURL))
    if progress<=.0:
        reset(h)
        return
    var v=progress
    handle(v)
    raised=smoothstep(.211,.594,v)
    h.body.flying=raised
    var target=smoothstep(.497,.935,v)
    var accel=(h.velocity-old_velocity)/maxf(.001,dt)
    old_velocity=h.velocity
    var slant=h.body.basis.inverse()*accel
    var pull=-Vector2(slant.x,slant.z).limit_length(19.)*.0257
    var amount=h.actual_speed
    flow=lerpf(flow,smoothstep(.08,5.43,amount),1.-exp(-6.614*dt))
    var velocity=clampf(yaw_speed*.2,-1.,1.)*flow
    var left=dt
    while left>.00001:
        var d=minf(left,1./120.)
        left-=d
        swing+=d*(24.61*(pull-ankle)-4.63*swing)
        ankle=(ankle+d*swing).limit_length(.374)
        var tension=47.
        var damp=1.328
        hitch+=d*(tension*tension*(target-spread)-tension*damp*hitch)
        spread=maxf(.0,spread+hitch*d)
        bank_rate+=d*(157.*(velocity-bank)-19.753*bank_rate)
        bank=clampf(bank+d*bank_rate,-1.13,1.13)
    spill=lerpf(spill,clampf(h.dy*.186,-1.,1.),1.-exp(-dt*7.7))
    var wanted=smoothstep(.181,.764,spread)
    hang=move_toward(hang,wanted,dt*(4.276 if wanted>hang else 3.046))
    h.body.suspended=Vector4(smoothstep(.0,1.,hang),ankle.x,ankle.y,flow)

func handle(v):
    arm=smoothstep(.061,.357,v)
    height=smoothstep(.236,.798,v)
    extension=smoothstep(.362,.627,v)
    reveal=smoothstep(.178,.467,v)

func fit(h,cast_to=Vector3.INF):
    var shade=h.umbrella
    if not is_instance_valid(shade):return
    shade.visible=reveal>.013
    if arm<.0001:return
    var a=h.body
    var clock=a.clock
    var shoulder=a.bone("ArmL").origin
    # Lift on the outside of the brim and bring the pole in only
    # once she can look out under the silk. A gust tilts the ribs
    # into the turn while the handle follows the hand.
    var w=smoothstep(.286,.979,progress)
    var pull=height
    var direction=Vector3(.503-.797*w+.089*bank*w+.022*w*sin(clock*2.49),
        .982,.279-.557*w+.047*flow-.046*spill+.037*cos(clock*2.938))
    var base=Vector3(.213,-.226,.156)
    var high=Vector3(.217+.021*bank,.259+.015*spill+.009*sin(clock*3.076),.216+.018*flow)
    grip=shoulder+base.lerp(high,pull)+Vector3(.075,.0,.066)*sin(PI*pull)
    grip.x+=.026*pull*(1.-w)
    if cast_to.is_finite():
        # On the beach she holds the shaft low and well out from the
        # brim. Point over the crab instead of leaning into the breeze.
        var track=(cast_to-Vector3(.276,1.,.316)).slide(Vector3.UP)
        var reach=track.limit_length(1.631)
        var toward=Vector3(.118+.087*reach.x,.071+.014*sin(clock*2.338),.319+.018*reach.z)
        grip=shoulder+base.lerp(toward,pull)+Vector3(.058,.0,.027)*sin(PI*pull)
        direction=Vector3(.534,.92,.167).lerp(Vector3(.107,.995,.087)+reach*.417,pull)
    var upright=direction.normalized()
    var lateral=upright.cross(Vector3.BACK).normalized()
    lateral=lateral.rotated(upright,-.106+.032*bank)
    var palm=Basis(lateral,upright.cross(lateral),upright)
    var elbow=Vector3(.791,-.583,-.94)
    Arms.grasp(a,1.,grip,PALM,palm,elbow,arm,.694)
    a.fingers(1.,"L",lerpf(a.grip.x,.871,arm),lerpf(.026,.004,arm))
    if not shade.visible:return
    var hand=a.bone("HandL")
    var contact=hand*PALM
    shaft=hand.basis.z.normalized()
    var bearing=Basis(shaft.cross(Vector3.BACK).normalized(),shaft,Vector3.ZERO)
    bearing.z=bearing.x.cross(shaft)
    bearing=bearing*Basis(Vector3.UP,.131*bank-.216)
    shade.transform=Transform3D(bearing,contact-bearing*LEATHER)
    # For a given crown angle, the upper pin moves on the curved
    # rib. The lower pin is the lower intersection of its circle
    # of radius STAY with the shaft. The stretcher never changes length.
    var u=clampf(spread,.0,1.061)
    var gust=(.012*sin(clock*3.187)+.009*cos(clock*4.764))*u
    angle=lerpf(.069,1.48,u)+gust+.032*spill*u
    curve=lerpf(.023,.646,u)+gust*1.31+.056*spill*u
    attachment=rib(JOINT,angle,curve)
    var width=attachment.x-ROOT
    runner=attachment.y-sqrt(maxf(.0,STAY*STAY-width*width))
    bail=attachment-Vector2(ROOT,runner)
    # A brass collar sits just beyond the stretcher. The last
    # length of each outer rib slides out only once it clears the brim.
    reach_out=.108+.892*smoothstep(.532,.989,u)
    tip=rib(.461+.539*reach_out,angle,curve)
    material.set_shader_parameter("unroll",reveal)
    material.set_shader_parameter("sliding",reach_out)
    material.set_shader_parameter("cane",Vector4(angle,curve,runner,.279+.721*extension))
    material.set_shader_parameter("stay",bail)
    material.set_shader_parameter("stream",Vector4(clock,bank,flow,minf(1.,u)))
