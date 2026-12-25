extends RefCounted
## Pu unwinds the roll from his left hand, then flattens the two folds.
## The note faces the reader. The reverse angle looks across his shoulder.
const Hand=preload("res://actors/cradle.gd")
const REACH=.54
const UNROLL=1.321
const UNFOLD=2.133
var g
var post
var page
var a
var frame=Transform3D.IDENTITY
var centre=Vector3.ZERO
var age=.0
var clock=.0
var tip_gap=.0
var gap=.0
var trace=Vector3.ZERO
var read=.0
var grips=[.0,.0]
var arc=[.0,.0]

func begin(game,note):
    g=game
    post=note
    a=post.a
    page=post.page
    page.node.show()
    age=.0
    clock=.0
    gap=.0
    tip_gap=.0
    trace=Vector3.ZERO
    read=.0
    grips=[.0,.0]
    arc=[.0,.0]

func handle(side,pt,amount,transfer=.0,rolled=Transform3D.IDENTITY):
    var id="L" if side>.0 else "R"
    var j=1 if side>.0 else 0
    var n=Vector3(.0907*side,.5792,.8101)
    var base=Hand.grip_axes(n,Vector3(-side*.020205,-.0586,.046191))
    var up=frame.basis.z.normalized()
    var reach=Vector3(-side,.341,.561)
    var palm=Hand.grip_axes(up,reach)*base.inverse()
    var mid=Hand.pinch(a,side,id,1.-amount)
    var grab=a.bone("Hand"+id).affine_inverse()*mid
    var target=pt-palm*grab
    if transfer>.0:
        var roll=rolled.basis.orthonormalized()*post.around(.132)
        palm=palm.slerp(roll*post.pincher,transfer)
        target=target.lerp(rolled.origin+roll*post.PLACE,transfer)
        var hints=[]
        var rig:Skeleton3D=a.sk
        for key in post.Desk.NAMES:
            hints.append(rig.get_bone_pose_rotation(a.index[key]))
        post.grip_hand(-1.)
        for i in hints.size():
            var k=a.index[post.Desk.NAMES[i]]
            rig.set_bone_pose_rotation(k,hints[i].slerp(rig.get_bone_pose_rotation(k),transfer))
    var pole=Vector3(side,-.611,-.293)
    Hand.solve(a,side,target,palm,pole,amount)
    var hand=a.bone("Hand"+id)
    if amount>.9999 and transfer<.0001:
        var d=hand.origin.distance_to(target)
        var error=(hand*grab).distance_to(pt)
        var fore=hand.origin-a.bone("Fore"+id).origin
        arc[j]=maxf(arc[j],rad_to_deg(fore.angle_to(-hand.basis.y)))
        gap=maxf(gap,d)
        tip_gap=maxf(tip_gap,error)
        grips[j]+=1

func eyes(s):
    var q=clampf(s,.0,1.)*4.99
    var row=floori(q)
    return Vector3((-.062+(.032 if row==0 else .109)*fposmod(q,1.)),.031-.015*row,.0)

func step(dt,t,grin=.0,again=.0):
    age+=dt
    clock=t
    var take=smoothstep(.0,REACH,t)
    var open1=clampf((t-REACH)/(UNROLL-REACH),.0,1.)
    var open2=clampf((t-UNROLL)/(UNFOLD-UNROLL),.0,1.)
    var lift=smoothstep(.641,1.856,t)
    var hold=smoothstep(.042,REACH+.156,t)
    var smile=smoothstep(.0,.741,grin)
    var m=sin(PI*open2)
    var life=Vector3(.0067*sin(age*1.39),.0052*cos(age*2.58),.0052*sin(age*2.4))
    var p=Vector3(-.027,.914,.291)+Vector3(.026,.063,.036)*lift+life
    p+=Vector3(.009,.11,-.055)*smile+Vector3(.039,.016,-.022)*again
    p.y+=.027*m
    var tilt=.278+.146*lift+.022*sin(age*2.36)+.164*m-.16*smile
    var b=Basis(Vector3.LEFT,Vector3(.0,cos(tilt),sin(tilt)),Vector3(.0,sin(tilt),-cos(tilt)))
    b*=Basis(Vector3.BACK,-.039-.036*cos(age*1.276)-.068*smile+.293*again)
    b*=Basis(Vector3.UP,.131*sin(PI*open1)+.193*m+.367*again)
    var balance=b.scaled(Vector3.ONE/a.scale.x)
    frame=Transform3D(balance,p)
    var on=post.rest(post.tune+post.TRAVEL+t)
    var centre1=frame*Vector3(page.W*.5,.0,page.CORE)
    var transition=Transform3D(balance,centre1)
    var finger=on.interpolate_with(transition,take)
    finger.origin+=Vector3(-.019,.054,-.033)*sin(PI*take)
    page.roll(3.-open1-2.*open2)
    if t<REACH:
        frame=finger*Transform3D(Basis.IDENTITY,-page.axis())
    page.node.global_transform=a.global_transform*frame
    centre=frame.origin
    read=clampf((t-1.747)/2.416,.0,1.)
    trace=page.node.to_global(eyes(read))
    a.target=trace.lerp(a.to_global(Vector3(.296,1.421,1.4)),smile)
    a.hat_angle=-.213-.066*lift
    a.reading=.971*lift*(1.-smile)
    a.tea_lean=.119*lift*(1.-smile)
    a.tea_reach=.024*lift
    a.smile_override=.088+.656*smile
    a.tick(dt,.0)
    var lug=frame*Vector3(.07773,-.003,.0)
    var spare=frame*Vector3(-.07613,-.003,.0)
    var follow=frame*page.axis()
    var reading=1.-smoothstep(.271,.767,t)
    var left=follow.lerp(spare,smoothstep(.543,1.,open1))
    var spread=1.-smoothstep(.0,.16,open1)
    left+=Vector3(.0162,.0,-.002)*spread
    var ext=1.-smoothstep(.19,.694,t)
    left+=Vector3(.084,.011,-.071)*ext
    var right=lug
    handle(-1.,right,1.,reading,finger)
    handle(1.,left,hold)
    return t>=UNFOLD

func clear():
    if not is_instance_valid(a):return
    a.tea_lean=.0
    a.reading=.0
    a.tea_reach=.0
    a.smile_override=.0
    a.target=Vector3.ZERO
    a.hat_angle=.0
    a.talk=false
    a=null
