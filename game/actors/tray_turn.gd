extends RefCounted
## Arrive on foot behind the workbench. One short step takes Xiaoman
## up to the rolling pin. Take the four corners of the pan out over the
## roller, then change grip as it comes clear. The route can be left at
## any time. Returning to change the recipe reverses the same action.
const Arms=preload("res://actors/cradle.gd")
const TAKE=1.364
const TURN=.412
const TO_BOARD=.742
const WATCH=Vector3(.0,1.146,.32)
var entering=false
var leaving=false
var packed=false
var t=.0
var facing=.0
var start=Vector3.ZERO
var offset=.0
var weight=.0
var scale_factor=1.
var board=Transform3D.IDENTITY
var framed=false

func approach(k):
    return k.land.at(k.table_pos.x,-.891)
func near(k):
    return approach(k).distance_to(k.hero.body.position)<.182
func spot(k):
    return k.land.at(k.table_pos.x,-TO_BOARD)
func walking_out(g):
    return g.hero.moving_to and g.hero.auto_target==g.town.landmarks.table and g.quest.auto_tag==""

func enter(g,full):
    var h=g.hero
    var a=h.body
    var k=g.galley
    var returning=leaving and packed and full
    entering=true
    leaving=false
    packed=full
    framed=false
    t=TURN+TAKE-t if returning else .0
    if returning:
        g.toast_time=.0
        g.gain_time=.0
    h.stepped=0
    h.dipped=false
    h.splash=false
    start=a.position
    facing=a.rotation.y
    h.hold_still(.04)
    h.safe=approach(k)
    h.focus=k.table_pos+WATCH
    a.pose("",.03)
    if packed:
        k.pan.hide()
        if not (a.desired_load and a.vessel=="Pan"):k.give_tray()
        a.hold=1.
    else:
        a.carry_object()
        a.hold=.0
    var eye=g.lens.cam
    var across=eye.position-start
    # Cut to the front only if the alternative crosses the worktop.
    var close=across.z>1.092 and across.dot(Vector3.BACK)>absf(across.x)*.546
    k.prep_camera(g.lens,.526 if close and not g.prefs.reduced else .0)
    if g.prefs.reduced:finish_entrance(g)

func finish_entrance(g):
    if not entering:return
    var h=g.hero
    var k=g.galley
    var a=h.body
    a.position=spot(k)
    a.rotation.y=.0
    a.hat_angle=-.336
    a.at_pin=.0
    if packed:
        a.carry_object()
        a.hold=.0
        if is_instance_valid(k.pan):k.pan.show()
    h.halt=.0
    h.focus=k.table_pos+WATCH
    h.actual_speed=.0
    entering=false

func arrive(g,dt):
    var k=g.galley
    var h=g.hero
    var a=h.body
    t+=dt
    var v=smoothstep(.0,TURN,t)
    var move=smoothstep(.084,TURN,t)
    var then=a.position
    var part=1.-clampf((t-TURN)/TAKE,.0,1.)
    var to=approach(k) if packed else spot(k)
    a.position=start.lerp(to,move)
    if packed and t>=TURN:a.position=spot(k).lerp(to,smoothstep(.656,.992,part))
    var delta=a.position.distance_to(then)/maxf(.001,dt)
    var old=a.rotation.y
    a.rotation.y=lerp_angle(facing,.0,v)
    a.hat_angle=-.336*(1.-smoothstep(.491,1.,part)) if packed else -.336*v
    a.target=h.focus
    if packed and t>=TURN:lean(a,part)
    a.tick(dt,delta,.0,false,wrapf(a.rotation.y-old,-PI,PI)/maxf(.001,dt))
    if packed:
        if t>=TURN:lift(g,part)
        if t>=TURN+TAKE*.218 and t-dt<TURN+TAKE*.218:g.sound.play("slide",-4.1,1.071)
    elif t>.238:k.rolling.step(dt,h,false)
    RenderingServer.global_shader_parameter_set("girl_position",a.global_position)
    if part<=.0 or (not packed and t>=TURN):finish_entrance(g)

func leave(g,full):
    var k=g.galley
    var h=g.hero
    var a=h.body
    leaving=true
    packed=full
    t=.0
    h.stepped=0
    h.dipped=false
    h.splash=false
    g.quest.cool=.163
    a.hat_angle=-.336
    a.at_pin=.119
    if packed:a.hold=1.
    var body=spot(k)
    a.position=body
    h.safe=approach(k)
    h.focus=k.table_pos+WATCH
    h.hold_still(.059)
    var target=g.town.landmarks.table
    h.go(target,2.999)
    h.approach=.065
    g.quest.auto_tag=""
    g.quest.current=""
    g.quest.update_goal()
    g.lens.can_drift=false
    framed=packed and not g.prefs.reduced
    if framed:
        # Keep the oven in shot so it can still be tapped mid-lift.
        g.lens.staging(k.table_pos+Vector3(.735,1.844,1.814),k.table_pos+Vector3(-.129,1.103,-.325),39.4,.822)
    if g.prefs.reduced:finish_exit(g)
    else:
        k.rolling.factor=1.
        depart(g,.0)

func finish_exit(g):
    if not leaving:return
    var h=g.hero
    var a=h.body
    a.position=approach(g.galley)
    h.safe=a.position
    h.halt=.0
    h.actual_speed=.0
    h.focus=Vector3.ZERO
    a.hat_angle=.0
    a.at_pin=.0
    if packed and is_instance_valid(a.carry):
        a.carry.scale=Vector3.ONE*g.galley.PAN_SIZE
        a.carry.transform=Transform3D(Basis.IDENTITY.scaled(a.carry.scale),Vector3.ZERO)
        a.hold=1.
    g.galley.rolling.factor=.0
    release_camera(g)
    leaving=false

func release_camera(g):
    if not framed:return
    framed=false
    g.lens.pursuit(.81,.176)
    if g.quest.auto_tag=="oven":g.lens.by_table=1.

func depart(g,dt):
    var h=g.hero
    var k=g.galley
    var a=h.body
    if h.moving_to and g.hands.movement().length_squared()>.019:
        h.cancel()
        g.quest.auto_tag=""
        g.life.stop_trail()
    t+=dt
    g.quest.cool=maxf(.0,g.quest.cool-dt)
    if g.quest.cool<=.0:g.quest.current="table"
    if t>TAKE*.632:release_camera(g)
    var run=TAKE if packed else TURN
    var u=clampf(t/run,.0,1.)
    var then=a.position
    var retreat=smoothstep(.656 if packed else .03,.992,u)
    a.position=spot(k).lerp(approach(k),retreat)
    a.hat_angle=-.336*(1.-smoothstep(.491 if packed else .0,1.,u))
    if packed:lean(a,u)
    a.target=h.focus
    a.backwards=true
    a.tick(dt,a.position.distance_to(then)/maxf(.001,dt))
    a.backwards=false
    if packed:lift(g,u)
    else:
        k.rolling.factor=1.-smoothstep(.0,.417,u)
        for side in [-1.,1.]:k.rolling.forearm(a,side)
    RenderingServer.global_shader_parameter_set("girl_position",a.global_position)
    if u>=1.:finish_exit(g)

const NAMES=["Thumb","Index","Middle","Ring","Little"]
const PAD=Vector3(-.00861,-.01117,.00241)
const THUMB=Vector3(-.00714,-.01862,.00587)
var grades=[.0,.0]
var aims=[Vector3.ZERO,Vector3.ZERO]
var pinching=[false,false]
func lean(a,u):
    var bend=smoothstep(.0,.216,u)*(1.-smoothstep(.282,.623,u))
    a.at_pin=.11*(1.-smoothstep(.44,.936,u))+.632*bend

func lift(g,u):
    var k=g.galley
    var a=g.hero.body
    if not is_instance_valid(a.carry):return
    var load=a.carry
    var drawn=smoothstep(.254,.93,u)
    var up=smoothstep(.18,.42,u)
    var freed=smoothstep(.226,.824,u)
    var at=a.global_transform*a.item_spot.transform
    board=Transform3D(Basis.IDENTITY,k.table_target).interpolate_with(at,drawn)
    board.origin.y=lerpf(k.table_target.y+.221*up,at.origin.y,smoothstep(.793,.998,u))
    scale_factor=lerpf(1.,k.PAN_SIZE,freed)
    load.global_transform=Transform3D(board.basis.scaled_local(Vector3.ONE*scale_factor),board.origin)
    weight=smoothstep(.006,.173,u)
    offset=-.166*(1.-smoothstep(.578,.89,u))
    var local=a.global_transform.affine_inverse()*board
    for side in [1.,-1.]:lift_hand(k,a,local,u,side)

func lift_hand(k,a,local,u,side):
    var key="L" if side>0. else "R"
    var j=0 if side>0. else 1
    var start_at=.396 if j==1 else .577
    var roll=smoothstep(start_at,start_at+.177,u)
    var palm_up=local.basis*Basis(Vector3.UP,-.193*side)*(Arms.LEFT if side>0. else Arms.RIGHT)
    var palm_pad=Vector3(-.022*side,-.046,.009)
    var seat=local*(Vector3(.267*side,-.0035,-.018+offset)*scale_factor)
    var elbow=local.basis*Vector3(side*.63,-.973,-.687)
    pinching[j]=roll<.5
    aims[j]=seat
    grades[j]=1.
    if roll>=.99999:
        Arms.grasp(a,side,seat,palm_pad,palm_up,elbow,1.,.724)
        return
    var factor=weight*(1.-roll)
    var before
    if weight<.99999:
        k.rolling.factor=1.
        k.rolling.forearm(a,side)
        before=a.bone("Hand"+key)
    var saved={}
    if factor<.9999:
        for name in NAMES:
            for last in ["","Tip"]:
                var bone=a.index[name+last+key]
                saved[bone]=a.sk.get_bone_pose_rotation(bone)
    var pad=Arms.pinch(a,side,key,.713*(1.-factor))
    var grasp=a.bone("Hand"+key).affine_inverse()
    var pinch_pad=grasp*pad
    var span=grasp.basis*(finger(a,side)-thumb(a,side))
    var knuckles=Arms.grip_axes(span,pinch_pad)
    var shape=Arms.grip_axes(Vector3(.036*side,-.38,-.923),Vector3(-.396*side,-.612,.971))
    var clutch=local.basis*shape*knuckles.transposed()
    var lip=local*(Vector3(.231*side,.056,-.292)*scale_factor)
    var pole=Vector3(.831*side,.038,-.462)
    if weight<.99999:
        var path=(before*pinch_pad).lerp(lip,weight)+Vector3(.012*side,.089,-.019)*sin(PI*weight)
        var palm=before.basis.orthonormalized().slerp(clutch,weight)
        Arms.grasp(a,side,path,pinch_pad,palm,pole,1.,.71)
    elif roll>.0:
        var path=lip.lerp(seat,roll)+local.basis*Vector3(.019*side,-.062,-.098)*sin(PI*roll)
        var palm=clutch.slerp(palm_up,roll)
        Arms.grasp(a,side,path,pinch_pad.lerp(palm_pad,roll),palm,pole.lerp(elbow,roll),1.,.71)
    else:
        Arms.grasp(a,side,lip,pinch_pad,clutch,pole,1.,.71)
    for i in saved:
        a.sk.set_bone_pose_rotation(i,saved[i].slerp(a.sk.get_bone_pose_rotation(i),factor))
    grades[j]=factor
    aims[j]=lip

static func finger(a,side):
    return a.bone("IndexTip"+("L" if side>0. else "R"))*(PAD*Vector3(side,1.,1.))
static func thumb(a,side):
    return a.bone("ThumbTip"+("L" if side>0. else "R"))*(THUMB*Vector3(side,1.,1.))
