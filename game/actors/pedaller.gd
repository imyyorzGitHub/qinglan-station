extends RefCounted
## Reuse the full walking skeleton, including the cuffs, hat pins and
## pleats. Plant the ball of each foot on a rotating pedal, solving the
## two leg segments at their rest lengths. Weight follows the downstroke.
const Arm=preload("res://actors/cradle.gd")
const SOLE=Vector3(.0,-.082,.058)
const GRAB=Vector3(-.022,-.054,.005)
const MOUNT=1.43
const READY=3.968
var cycle
var body
var seconds=.0
var foot_error=.0
var hand_error=.0
var max_knee=.0
var old={}
var height=1.
var gaze=Vector3.ZERO
var speaking=false
var grin=.0
var ring=.0
var straighten=.0
var wave=.0
var flick=.0
var open=.0
var tired=.0
func board(who,bike):
    cycle=bike
    body=who
    height=body.scale.x
    old.transform=body.transform
    old.terrain=body.terrain
    old.lean=body.tea_lean
    old.reach=body.tea_reach
    old.seat=body.seated
    old.sit=body.sit_blend
    old.hat=body.hat_angle
    old.focus=body.target
    old.face=body.smile_override
    old.talk=body.talk
    old.paused=body.paused
    old.shown=body.visible
    body.visible=true
    body.terrain=null
    body.seated=true
    body.talk=false
    body.sit_blend=.0
    body.paused=false
    body.pose("",.016)
    body.smile_override=.31
    seconds=.0
    foot_error=.0
    hand_error=.0
    max_knee=.0
    ring=.0
    straighten=.0
    wave=.0
    flick=.0
    open=.0
    gaze=Vector3.ZERO
    speaking=false
func step_off():
    if not body:return
    body.road_wind=.0
    body.transform=old.transform
    body.terrain=old.terrain
    body.seated=old.seat
    body.sit_blend=old.sit
    body.tea_lean=old.lean
    body.tea_reach=old.reach
    body.hat_angle=old.hat
    body.target=old.focus
    body.smile_override=old.face
    body.talk=old.talk
    body.paused=old.paused
    body.visible=old.shown
    body.pose("",.02)
    body=null
    cycle=null
func plant(j,leg,k):
    var name="L" if j else "R"
    var s=1. if j else -1.
    var rig=body.sk
    var i=body.index["Thigh"+name]
    var a=body.index["Calf"+name]
    var b=body.index["Foot"+name]
    var femur=rig.get_bone_rest(a).origin
    var shank=rig.get_bone_rest(b).origin
    var pivot=rig.get_bone_global_pose(i).origin
    var pole=Vector3(.082*s,-.012,1.)
    var forward=body.global_basis.orthonormalized().inverse()*cycle.pedals[j].global_basis.orthonormalized()
    forward=forward.slerp(Basis.IDENTITY,1.-k)
    var ray=body.to_local(leg)-forward*SOLE-pivot
    var u=femur.length()
    var v=shank.length()
    var r=clampf(ray.length(),absf(u-v)+.0003,u+v-.0001)
    var toward=ray.normalized()
    var along=(u*u-v*v+r*r)/(2.*r)
    var bend=pole.slide(toward).normalized()
    var upper=toward*along+bend*sqrt(maxf(.0,u*u-along*along))
    var lower=toward*r-upper
    var twist=Basis(Quaternion(femur.normalized(),upper.normalized()))
    var calf=Basis(Quaternion((twist*shank).normalized(),lower.normalized()))*twist
    var thigh=body.bone("Pelvis").basis.orthonormalized().inverse()*twist
    Arm.rotate_joint(rig,i,thigh,1.)
    Arm.rotate_joint(rig,a,twist.inverse()*calf,1.)
    Arm.rotate_joint(rig,b,calf.inverse()*forward,1.)
    body.rot("Toe"+name,.0)
    if k>.99:
        var actual=body.to_global(body.bone("Foot"+name)*SOLE)
        foot_error=maxf(foot_error,actual.distance_to(leg))
        max_knee=maxf(max_knee,upper.angle_to(lower))
    if body.index.has("Pleat"+name):
        Arm.rotate_joint(rig,body.index["Pleat"+name],thigh,1.)
        rig.set_bone_pose_scale(body.index["Pleat"+name],Vector3(1.,1.,.72))
    if body.index.has("Drape"+name):
        var lead=thigh.get_euler()
        body.rot("Drape"+name,lead.x+.142,lead.y,lead.z*.76)
        body.rot("Trail"+name,lead.x+.041,lead.y,lead.z)
func follow(mail):
    straighten=.0
    wave=.0
    flick=.0
    open=.0
    gaze=Vector3.ZERO
    if not mail.active():return
    if not mail.released:
        gaze=mail.source.global_position+Vector3.UP*.293
        return
    var t=mail.progress()
    straighten=smoothstep(.0,.134,t)*(1.-smoothstep(.375,.672,t))
    var at=mail.flight.sample(t+.038).origin+Vector3.UP*.314
    var arrival=mail.flight.end.origin+Vector3.UP*.183
    gaze=at.lerp(arrival,smoothstep(.49,.735,t))
    # Watch the basket first, then lead the parcel with the eyes.
    # The right hand stays on the brake. Uncurl before lifting the left.
    wave=smoothstep(.173,.441,t)*(1.-smoothstep(.677,.937,t))
    open=smoothstep(.134,.297,t)*(1.-smoothstep(.845,.968,t))
    var arc=clampf((t-.365)/.392,.0,1.)
    flick=wave*sin(TAU*arc)*(.359 if mail.flight.calm else 1.)
func hold(j,k):
    if k<=.0:return
    var s=1. if j else -1.
    var name="L" if j else "R"
    var handle=cycle.handle(j)
    var wrists=body.global_basis.orthonormalized().inverse()*cycle.fork.global_basis.orthonormalized()
    var palm=wrists*Basis(Vector3.BACK,PI)*Basis(Vector3.RIGHT,-.028)*(Arm.LEFT if j else Arm.RIGHT)
    var point=Vector3(GRAB.x*s,GRAB.y,GRAB.z)
    var root=body.to_local(handle)-palm*point
    var elb=Vector3(s*.614,-.967,-.379)
    var free=open if j else .0
    if j and wave>.0:
        var shoulder=body.bone("ArmL").origin
        var lift=Vector3(.207+.047*flick,.04+.022*sin(wave*PI),.21+.033*flick)
        var normal=Vector3(-.141+.224*flick,.096,1.).normalized()
        var down=Vector3.DOWN.slide(normal).normalized()
        var greet=Basis(-normal,down,(-normal).cross(down))*Basis(Vector3.RIGHT,.353*flick-.138)
        palm=palm.slerp(greet,wave)
        root=root.lerp(shoulder+lift,wave)
        root+=Vector3(.017,.022,.065)*sin(PI*wave)
        elb+=Vector3(.113,-.167,.242)*wave
    Arm.solve(body,s,root,palm,elb,k)
    body.fingers(s,name,k*lerpf(.893,.107+.043*flick,free),.021+.071*free)
    if not j and ring>.0:body.rot("ThumbR",-.38-.247*ring,.076,.257)
    if k>.995 and (not j or wave<=.0):
        var actual=body.to_global(body.bone("Hand"+name)*point)
        hand_error=maxf(hand_error,actual.distance_to(handle))
func step(dt,effort,pace,stage=1.,sailing=1.,lift=.0,reach=1.):
    seconds+=dt
    ring=maxf(.0,ring-dt*3.782)
    var weight=cos(cycle.spin)*effort
    var turn=cycle.lock
    var enter=smoothstep(.116,.632,stage)
    var straddle=smoothstep(.573,.953,stage)
    var sitting=straddle*sailing
    # One foot stays on the flagstones until the opposite pedal takes
    # the weight. Move the hips forward and off the saddle when idling.
    var rock=(-.012*weight+.021*turn)*sitting
    var calf_height=smoothstep(.021,.52,stage)
    var travel=lerpf(.354,.091,enter)
    var x=lerpf(travel,.0,sitting)+rock
    var y=lerpf(.729,.776+.007*effort*absf(weight),sitting)+.015*lift
    var z=lerpf(.119,-.071,sitting)
    z+=.093*(1.-sitting)*calf_height
    var torso=lerpf(.164,.289,sitting)+.059*effort+.021*absf(weight)
    var balance=.154*turn*enter
    var rest=cycle.frame.global_transform
    var pos=rest*Vector3(x,y,z)
    var yaw=.061*weight+.463*turn-.314*(1.-enter)
    var sit_rotation=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,balance)
    var orientation=rest.basis.orthonormalized()*sit_rotation
    var root=Vector3(.0,.73-.148*straddle,.0)
    body.global_transform=Transform3D(orientation*height,pos-orientation*root*height)
    body.seated=straddle>.35
    body.sit_blend=straddle
    body.target=gaze
    if gaze==Vector3.ZERO:
        var look=Vector3(2.22*turn+.464*sin(seconds*.781),1.774-.146*pace,4.08)
        body.target=rest*look
    body.hat_angle=-.127-.135*effort-.041*sin(2.88*seconds)-.042*wave
    body.tea_lean=torso-.058*(1.-straddle)-.164*straighten
    body.road_wind=pace
    body.smile_override=clampf(.197+.117*pace+.066*effort+.164*ring+.537*grin+.185*wave,.0,1.)
    body.talk=speaking
    body.tea_reach=.0
    body.tick(dt,.0)
    body.sk.set_bone_pose_position(0,root)
    var pressure=smoothstep(.13,.711,stage)
    for j in 2:
        var strap=pressure if not j else smoothstep(.5,1.,stage)*sailing
        var contact=cycle.foot(j)
        var shoe=Vector3(.23 if j else .239,.0,.186 if j else .173)
        if j:shoe.x=.451-.187*enter
        var leg=(rest*shoe).lerp(contact,strap)
        if strap<.999:
            var swing=sin(PI*strap)
            leg+=rest.basis*Vector3((.046 if j else -.061)*swing,(.098 if j else .397)*swing,.058*swing)
        plant(j,leg,strap)
        hold(j,reach*smoothstep(.094 if j else .197,.341 if j else .611,stage))
