extends RefCounted
## Each paw has a stance in town space and a swing in body space. The
## torso is allowed to move over a planted foot. Its shoulder, elbow and
## wrist are then fitted from above. No physics bodies on the kitten.
const UP=Vector3.UP
const FWD=Vector3.BACK
var previous=Vector3.INF
var phase=.0
var gait=.0
var walk=.0
var trot=.0
var bound=.0
var stride=.0
var spine:ShaderMaterial
var tail:Node3D
var arch=Vector2.ZERO
const RUMP=Vector3(.0,.033,-.152)
var active=false
var seated=false
var on_heading=.0
var limbs=[]
var earth
var kitten:Node3D

class Limb:
    var front:bool
    var side:float
    var node:Node3D
    var piece:MeshInstance3D
    var idle:ShaderMaterial
    var coat:ShaderMaterial
    var pin=Vector3.INF
    var floor_at=Vector3.INF
    var pad=Vector3.ZERO
    var stationary=false
    var u=.0
    var duty=.0
    var lift=.0
    var pitch=.0
    var flex=.0
    var length=.0
    var upper=Vector3.ZERO
    var middle=Vector3.ZERO
    var wrist=Vector3.ZERO
    var center=Vector3.ZERO
    var extra=.0
    var hit=false
    var roll=.0
    func bind(leg):
        node=leg
        side=signf(node.position.x)
        front=node.position.z>.0
        piece=node.get_child(0)
        piece.extra_cull_margin=.279
        idle=piece.material_override
        coat=idle.duplicate()
        coat.set_shader_parameter("limb",1 if front else 2)
        if front:
            upper=Vector3(.0,.006,.0)
            middle=Vector3(.0,-.0981,-.0188)
            wrist=Vector3(.0,-.1417,-.003)
            center=Vector3(.0,-.206,.021)
        else:
            upper=Vector3(.0,.015,.0)
            middle=Vector3(.0,-.0864,.0263)
            wrist=Vector3(.0,-.1341,-.0276)
            center=Vector3(.0,-.21,.027)
    func free_pin():
        pin=Vector3.INF
        stationary=false
        hit=false
        floor_at=Vector3.INF
        pad=center
        if piece.material_override!=idle:piece.material_override=idle
    # Map two knots exactly. Only the longitudinal direction can stretch.
    func span(a:Vector3,b:Vector3,x:Vector3,y:Vector3)->Transform3D:
        var e=b-a
        var w=y-x
        var v=e.normalized()
        var rot=Basis(Quaternion(v,w.normalized()))
        var scale_axis=v*(w.length()/e.length()-1.)
        var m=rot*Basis(Vector3.RIGHT+scale_axis*v.x,UP+scale_axis*v.y,FWD+scale_axis*v.z)
        return Transform3D(m,x-m*a)
    # A bent elbow points back; a stifle points forward. Preserve a little
    # flex at full reach so the shoulder does not pop as the foot releases.
    func solve(toe:Vector3,lean:float,fold:float,float_up:float,root=Vector3.INF):
        var target=Basis(Vector3.RIGHT,lean)
        var shoetop=toe+target*(wrist-center)
        var k=clampf((toe.z-center.z)*.291,-.031,.035)
        var shoulder=upper+Vector3(side*.0053*fold,float_up,k)
        if root.is_finite():shoulder=root
        var distance=shoetop-shoulder
        var axis=distance.normalized()
        var d=maxf(distance.length(),.001)
        var l1=(upper-middle).length()
        var l2=(middle-wrist).length()
        var extend=lerpf(1.,maxf(1.,d/(l1+l2)),.37)
        var travel=maxf(.0,d-(l1+l2)*extend*.984)
        shoulder+=axis*travel
        distance=shoetop-shoulder
        d=maxf(distance.length(),.001)
        var span1=l1*extend
        var span2=l2*extend
        var lean_min=absf(span1-span2)+.003
        if d<lean_min:
            var ratio=d/lean_min
            span1*=ratio
            span2*=ratio
        var along=(sqr(span1)-sqr(span2)+sqr(d))/(2.*d)
        var height=sqrt(maxf(.0,sqr(span1)-sqr(along)))
        var pole=Vector3((-.067 if front else .317)*side,.0,-1. if front else 1.).slide(axis).normalized()
        var knee=shoulder+axis*along+pole*height
        length=extend
        extra=travel
        flex=height
        coat.set_shader_parameter("upper_leg",span(upper,middle,shoulder,knee))
        coat.set_shader_parameter("lower_leg",span(middle,wrist,knee,shoetop))
        var heel=wrist.lerp(center,.597)
        var heel_at=shoetop.lerp(toe,.597)
        # Roll the heel away from the floor before the toes lift.
        heel_at.z-=.014*roll
        coat.set_shader_parameter("stocking",span(wrist,heel,shoetop,heel_at))
        pad=toe
        coat.set_shader_parameter("slippers",Transform3D(target,toe-target*center))
        if piece.material_override!=coat:piece.material_override=coat
    static func sqr(x):return x*x

func setup(cat:Node3D,land,feet):
    earth=land
    kitten=cat
    tail=kitten.get_node("Wheat/Plume")
    var part=kitten.get_node("Wheat").get_child(0)
    spine=part.material_override.duplicate()
    part.material_override=spine
    spine.set_shader_parameter("spine",true)
    for leg in feet:
        var limb=Limb.new()
        limb.bind(leg)
        limbs.append(limb)

func rest():
    previous=Vector3.INF
    seated=false
    if not active:return
    active=false
    arch=Vector2.ZERO
    spine.set_shader_parameter("arch",arch)
    tail.position=RUMP
    for limb in limbs:limb.free_pin()

func follow(speed:float,dt:float):
    var moved=kitten.position-previous
    moved.y=.0
    var d=moved.length()
    if not previous.is_finite() or d>maxf(.65,speed*dt*2.1):
        rest()
        d=.0
    seated=active and speed==.0 and gait==.0 and previous==kitten.position and absf(angle_difference(on_heading,kitten.rotation.y))<.005
    if seated:return Vector3.ZERO
    on_heading=kitten.rotation.y
    previous=kitten.position
    active=true
    gait=smoothstep(.0,.578,speed)
    bound=smoothstep(2.007,3.283,speed)
    walk=1.-smoothstep(.661,1.337,speed)
    trot=1.-bound-walk
    stride=clampf(.342+speed*.188,.331,1.209)
    phase=fposmod(phase+d/stride,1.)
    var time=TAU*phase
    var tension=.5-.5*cos(2.*(time-1.357))
    var gallop=.5-.5*cos(time-1.09)
    var tuck=cos(time-.376)
    arch=Vector2(.008+.028*tuck,.024*tuck)*gait*bound
    arch+=Vector2(.0042,.0056)*trot*(1.-2.*tension)*gait
    spine.set_shader_parameter("arch",arch)
    tail.position=RUMP+Vector3(.0,.291*arch.x,.97*arch.y)
    var lift=gait*(walk*(.002+.007*tension)+trot*(-.002+.026*tension)+bound*(.001+.055*gallop))
    var rock=walk*.036*cos(time+.31)+bound*.194*sin(time+.241)
    return Vector3(lift,rock*gait,.026*walk*gait*sin(time-1.13))

func pose(body_height:float):
    if seated:return
    for foot in limbs:
        motion(foot,body_height)

func motion(f:Limb,body_height:float):
    var front=f.front
    var s=f.side
    # Right hind, right fore, left hind, left fore at a walk. Diagonal
    # pairs move together at a trot. At a bound the rear pair pushes off,
    # followed by the front pair. The leading paw lands a little later.
    var offset=(.5 if s>.0 else .0)+(lerpf(.5,.239,walk) if front else .0)
    var run=(.099 if s>.0 else .0)+(.495 if front else .0)
    var first=lerpf(offset,run,bound)
    var q=fposmod(phase-first,1.)
    var duty=walk*(.625 if front else .591)+trot*.449+bound*.258
    var u=clampf((q-duty)/(1.-duty),.0,1.)
    var wave=sin(PI*u)
    var length=stride*gait
    var reach=length*(.5*duty-q+smoothstep(.0,1.,u))
    var swing=wave*wave
    var lift=(.049*walk+.082*trot+.119*bound)*gait*swing
    # Pick up the small front paw inwards. The larger hind paw lands
    # just outside its print, with room for the folded wrist to pass.
    var lane=(-.0134 if front else .0301)
    var out=(-.0084 if front else .014)*swing
    var cross=s*gait*(lane+out)*(1.-.586*bound)
    var aim=f.node.to_global(f.center+Vector3(cross,.0,reach))
    var floor_y=earth.floor_y(aim.x,aim.z)
    var flat=kitten.global_position.y
    var contact=clampf(floor_y-flat,-.052,.056)
    aim.y=flat+contact
    var lock=q<duty and gait>.184
    f.hit=lock and not f.stationary
    if f.hit:f.pin=aim
    if lock:
        var residual=f.pin-aim
        # On a sharp turn, transfer weight to the next foot and allow a
        # little give. Never drag a paw through a wheel or across a curb.
        residual.y=clampf(residual.y,-.028,.028)
        var link=clampf(.029+.032*trot+.056*bound,.041,.088)
        var restraint=Vector3(clampf(residual.x,-link,link),residual.y,clampf(residual.z,-link,link))
        f.pin=aim+restraint
    if f.pin.is_finite():
        var support=(1.-smoothstep(.0,.292,u))*smoothstep(.091,.917,gait)
        aim=aim.lerp(f.pin,support)
    if not lock and (u>.29 or gait<=.091):f.pin=Vector3.INF
    f.stationary=lock
    f.floor_at=aim+UP*lift
    f.lift=lift
    f.u=q
    f.duty=duty
    var local=f.node.to_local(f.floor_at)
    var right=kitten.basis.z*.03
    var slope=earth.floor_y(aim.x+right.x,aim.z+right.z)-earth.floor_y(aim.x-right.x,aim.z-right.z)
    f.roll=swing*(1.-smoothstep(.411,.889,u))*gait
    f.pitch=clampf(-atan(slope/.06),-.321,.321)*(1.-swing)
    f.pitch+=gait*swing*((1.177 if front else .998)*(1.-smoothstep(.19,.78,u))-.317)
    var rise=body_height+(.011 if front else .007)*swing*gait
    if not front:rise+=arch.x*.436
    f.solve(local,f.pitch,swing,rise)
