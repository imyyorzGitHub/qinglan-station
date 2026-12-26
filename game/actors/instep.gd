extends RefCounted
## During a hard check or a change of heading, one boot can support
## the body longer than a normal stride. Keep a point under the ball
## against the boards. When it has to leave, lift it before recovering.
const SOLE=preload("res://actors/footplant.gd")
const HEIGHT=.08
var shoe=SOLE.new()
var held=false
var lifted=false
var t=.0
var duration=.146
var mark=Vector3.ZERO
var level=Basis.IDENTITY
var lead=Vector3.ZERO
var previous=Basis.IDENTITY
var flat=Vector3.ZERO
var swivel=.0
var slow=false
var step_height=.0
var early=.0
var span=.0

func reset():
    held=false
    lifted=false
    t=.0
    early=.0

func advance(actor,side,suffix,u,duty,dt,corner):
    var motion=absf(corner.rate)
    var checking=corner.timer<.194 and corner.peak>.178
    # Ordinary bends are already followed by the rolling sole. Only
    # brace when the heading will turn by over ~67° during one support
    # interval. A faster stride spends less time on the same boot.
    var support=minf(.215,actor.footprint/maxf(.7,actor.gait_speed))
    var stabilise=checking or motion*support>1.164
    if not held and not lifted and not stabilise:return
    var root=actor.global_transform
    var basis=root.basis.orthonormalized()
    var unit=actor.scale.x
    var sole=actor.bone("Foot"+suffix)
    var natural=root*sole
    var base=natural.basis.orthonormalized()
    if not held and not lifted:
        # Touch near the end of the swing or on the front of the
        # support interval. A trailing leg must be free to come through.
        var boot=natural.origin
        var ball=natural*Vector3(.0,-HEIGHT,.073)
        var heel=natural*Vector3(.0,-HEIGHT,-.043)
        var gap=minf(ball.y-actor.terrain.support(ball),heel.y-actor.terrain.support(heel))
        if gap>.017*unit or (u<.85 and u/duty>.808):return
        if sole.origin.z<-.219 or sole.origin.x*side<.011:return
        held=true
        t=.0
        span=.0
        early=.0
        slow=corner.depth>.511 and checking
        var angle=atan2(base.z.x,base.z.z)
        var aim=Basis(Vector3.UP,angle)
        shoe.surface(actor,boot+aim.z*.076*unit,aim)
        mark=shoe.floor_at
        level=shoe.level
        swivel=angle
        lead=Vector3(.0,-HEIGHT,.076)
        previous=base
        flat=natural.origin
    var turn=actor.rotation.y+side*.071
    var m=actor.to_local(mark)
    var amount=Vector2(m.x,m.z).length()
    var toe=.0
    if held:
        span+=dt
        var duty_done=(u<.749 and u/duty>.876)
        var recover=slow and corner.timer>.262 and actor.gait_speed<1.21
        var spent=not slow and (motion<1.43 and span>.19 or duty_done or span>.282)
        var release=m.x*side<-.028 or m.z<-.267 or amount>.407
        if m.z>.302 and span<.084:release=false
        var early_lift=smoothstep(.24,.424,amount)*(1. if m.z<.0 or m.x*side<.0 else .0)
        var opening=maxf(early_lift,.362*smoothstep(.0,9.8,motion))
        early=lerpf(early,opening,1.-exp(-dt*31.))
        if release or recover or spent:
            held=false
            lifted=true
            t=.0
            duration=.177 if recover else .124
            # A pivot a few cm off the new line needs a much smaller
            # recovery arc than a full step across the old one.
            var shift=flat.distance_to(natural.origin)/unit
            step_height=.049 if recover else lerpf(.017,.051,smoothstep(.017,.311,shift))
        else:
            var angle=angle_difference(swivel,turn)
            swivel+=angle*(1.-exp(-dt*16.13))
            var front=Basis(Vector3.UP,swivel).z
            var x=level.y.cross(front).normalized()
            var facing=Basis(x,level.y,x.cross(level.y))
            toe=.713*early
            var pitch=toe-.014
            var orient=facing*Basis(Vector3.RIGHT,pitch)
            var foot=mark-orient*lead*unit
            var settle=smoothstep(.0,.04,span)
            previous=previous.slerp(orient,settle)
            flat=flat.lerp(foot,settle)
    var where=flat
    var stance=previous
    if lifted:
        t+=dt
        if t>=duration:
            lifted=false
            return
        var x=t/duration
        var blend=smoothstep(.0,1.,x)
        stance=previous.slerp(base,blend)
        where=flat.lerp(natural.origin,blend)
        where.y+=sin(PI*blend)*step_height*unit
        toe=early*.713*(1.-blend)
    shoe.solve(actor,suffix,root.affine_inverse()*where,basis.transposed()*stance,1.)
    var ix=actor.index["Toe"+suffix]
    SOLE.ARM.rotate_joint(actor.sk,ix,Basis(Vector3.RIGHT,-toe),1.-smoothstep(.0,duration,t))
