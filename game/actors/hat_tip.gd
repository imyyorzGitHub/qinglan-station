extends RefCounted
## Two people who grew up in the harbour. The postman has worn a patch
## on one edge of his cap. Lan greets her daughter with two fingers
## level with the starboard end of the visor.
const Arm=preload("res://actors/cradle.gd")
const FELT=Vector3(.10551,-.05211,.25588)
const VISOR=Vector3(-.1016,-.089,.2213)
const PAD=Vector3(-.00861,-.01117,.00241)
const THUMB=Vector3(-.00714,-.01862,.00587)
const TIP=Vector3(.0051,-.0253,.0016)

static func incline(t):
    return smoothstep(.316,.456,t)*(1.-smoothstep(.493,.622,t))

static func nod(t):
    return smoothstep(.083,.329,t)*(1.-smoothstep(.421,.746,t))

static func timing(t):
    return smoothstep(.004,.29,t)*(1.-smoothstep(.67,.99,t))

static func greeting(a,t,post):
    if not a.index.has("IndexL"):return
    var k=timing(t)
    var cap=a.bone("Hat")
    var angle=cap.basis.orthonormalized()
    var side=1. if post else -1.
    var hold=smoothstep(.169,.302,t)*(1.-smoothstep(.66,.774,t))
    # Retain the underlying walking pose as the fingers unfold.
    var saved={}
    var dexterity=smoothstep(.0,.147,t)*(1.-smoothstep(.821,.996,t))
    if dexterity<.999:
        for finger in ["Thumb","Index","Middle","Ring","Little"]:
            for ending in ["","Tip"]:
                var i=a.index[finger+ending+("L" if post else "R")]
                saved[i]=a.sk.get_bone_pose_rotation(i)
    # The elbow opens in body space before the hand seeks the cap.
    # A sideways glance must not flip the pole of the lifting arm.
    var staging=Vector3(.267*side,1.191,.306)
    var contact=staging.lerp(cap*(FELT if post else VISOR),hold)
    var pole=Vector3(.855*side,-.527,.461)
    if post:
        var mid=Arm.pinch(a,1.,"L",.083+.773*(1.-hold))
        var local=a.bone("HandL").affine_inverse()
        var pad=local*mid
        var span=local.basis*((a.bone("IndexTipL")*PAD)-(a.bone("ThumbTipL")*THUMB))
        var base=Arm.grip_axes(span,pad)
        var aim=angle*Arm.grip_axes(Vector3(.169,.959,.128),Vector3(-.613,.39,-.246))
        var palm=aim*base.transposed()
        Arm.grasp(a,1.,contact,pad,palm,pole,k,.643)
    else:
        a.fingers(-1.,"R",.078,.019)
        var local=a.bone("HandR").affine_inverse()
        var pad=local*(a.bone("IndexTipR")*TIP)
        var palm=Arm.grip_axes(Vector3(.166,.422,.934),Vector3(.608,.719,.121))*Arm.grip_axes(Vector3.LEFT,pad).transposed()
        Arm.grasp(a,-1.,contact,pad,palm,pole,k,.706)
    for i in saved:
        a.sk.set_bone_pose_rotation(i,saved[i].slerp(a.sk.get_bone_pose_rotation(i),dexterity))
