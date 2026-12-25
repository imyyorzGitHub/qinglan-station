extends RefCounted
## A sole remembers the cobbles, not a local offset from the pelvis.
## Each heel strike captures the slope once. The wearer rolls over the
## heel, through the flat sole to the ball while the other leg swings.
const X=Vector3.RIGHT
const Y=Vector3.UP
const HEIGHT=.0806
const HEEL=Vector3(.0,-HEIGHT,-.047)
const BALL=Vector3(.0,-HEIGHT,.091)
const ARM=preload("res://actors/cradle.gd")
var floor_at=Vector3.INF
var level=Basis.IDENTITY
var heading=Basis.IDENTITY
var ankle=Vector3.INF
var planted=false
var residual=Vector3.ZERO
var swivel=Quaternion.IDENTITY
var time=.0
var prev=.0
var margin=.0
var pitch=.0
var strength=.0
var first=Vector3.ZERO
var second=Vector3.ZERO
var first_basis=Basis.IDENTITY
var second_basis=Basis.IDENTITY
var a=.0
var b=.0

func empty():
    if planted or time>.0:
        planted=false
        floor_at=Vector3.INF
        ankle=Vector3.INF
        residual=Vector3.ZERO
        swivel=Quaternion.IDENTITY
        time=.0
    strength=.0

func surface(actor,where,aim):
    var terrain=actor.terrain
    var unit=actor.scale.x
    var centre=terrain.support(where)
    var heel=terrain.support(where-aim.z*.047*unit)
    var toe=terrain.support(where+aim.z*.113*unit)
    var left=terrain.support(where+aim.x*.043*unit)
    var right=terrain.support(where-aim.x*.043*unit)
    var slope_z=clampf((toe-heel)/(.16*unit),-.873,.873)
    var slope_x=clampf((left-right)/(.086*unit),-.773,.773)
    heading=aim
    var n=(aim.y-aim.x*slope_x-aim.z*slope_z).normalized()
    var east=n.cross(aim.z).normalized()
    level=Basis(east,n,east.cross(n))
    var ground=maxf(centre,maxf(heel+.047*unit*slope_z,toe-.113*unit*slope_z))
    ground=maxf(ground,maxf(left-.043*unit*slope_x,right+.043*unit*slope_x))
    floor_at=where
    floor_at.y=clampf(ground,where.y-.326*unit,where.y+.341*unit)

# Every shin retains its measured length and its original small outward
# bias. Construct a consistent hinge plane even at full extension.
static func soft(distance,limit,band):
    var a=limit-band
    if distance<=a:return distance
    return a+band*(1.-exp((a-distance)/band))

static func axes(vector,normal):
    var y=-vector.normalized()
    var z=normal.cross(y).normalized()
    return Basis(y.cross(z),y,z)

func solve(actor,suffix,target,orient,blend,support=1.):
    var sk=actor.sk
    var thigh=actor.index["Thigh"+suffix]
    var calf=actor.index["Calf"+suffix]
    var foot=actor.index["Foot"+suffix]
    if a==.0:
        first=sk.get_bone_rest(calf).origin
        second=sk.get_bone_rest(foot).origin
        a=first.length()
        b=second.length()
        first_basis=axes(first,X).transposed()
        second_basis=axes(second,X).transposed()
    var pos=sk.get_bone_global_pose(thigh).origin
    var ray=target-pos
    var length=ray.length()
    margin=a+b-length
    if length<.13:return
    var d=soft(length,a+b-lerpf(.00142,.00053,support),lerpf(.032,.0125,support))
    var dir=ray/length
    var pole=Vector3(orient.z.x*.626,.0,1.)
    var hinge=pole.cross(dir).normalized()
    var along=(a*a-b*b+d*d)/(2.*d)
    var anchor=dir*along+dir.cross(hinge)*sqrt(maxf(.0,a*a-along*along))
    var above=axes(anchor,hinge)*first_basis
    var below=axes(dir*d-anchor,hinge)*second_basis
    var hip=sk.get_bone_global_pose(0).basis.orthonormalized()
    ARM.rotate_joint(sk,thigh,hip.transposed()*above,blend)
    ARM.rotate_joint(sk,calf,above.transposed()*below,blend)
    ARM.rotate_joint(sk,foot,below.transposed()*orient,blend)

# Rotate the descending boot into the bank before the heel touches
# down. Preserve the path of the moving ankle until the last few cm,
# then let the sole meet the gradient under its own ball and heel.
func land(actor,suffix,side,u,run,weight,pose,ground,frame):
    var step=Vector3(side*lerpf(.083,.067,run),.0,pose.origin.z)
    var where=ground*step
    var flat=frame*Basis(Y,side*lerpf(.096,.046,run))
    surface(actor,where,flat)
    var bank=frame.transposed()*level
    var up=smoothstep(.741,.999,u)
    var start=lerpf(-.217,-.076,run)
    var pitch1=Basis(X,start)
    var lift=Y*HEIGHT+HEEL-pitch1*HEEL
    var sole=ground.affine_inverse()*floor_at+bank*lift
    var aim=pose.origin.lerp(sole,smoothstep(.874,1.,u))
    aim.y=maxf(sole.y+.00051+smoothstep(.107,.461,actor.grade)*.087*(1.-smoothstep(.827,1.,u)),aim.y)
    var orient=pose.basis.orthonormalized().slerp(bank*pitch1,up)
    solve(actor,suffix,aim,orient,weight*smoothstep(.715,.932,u),up)

func reach(actor,suffix,side,u,duty,z,run,dt,weight):
    if weight<.001 or dt>.135:
        empty()
        return
    var stance=u<duty
    if not stance and not planted and time<=.0 and u<.716:return
    var ground=actor.global_transform
    var unit=actor.scale.x
    var pose=actor.bone("Foot"+suffix)
    var pos=pose.origin
    if not stance:
        if u>.715:
            time=.0
            planted=false
            land(actor,suffix,side,u,run,weight,pose,ground,ground.basis.orthonormalized())
            return
        if planted:
            # The last planted pose may be far from the animated
            # ankle on a sloping or turning path. Start at the actual
            # rolling heel, with a little upward momentum off the ball.
            planted=false
            time=.123
            var tipoff=level.y*(.471+run*.767)+level.z*(.127+run*.857)
            var point=ankle+tipoff*dt*unit
            residual=(ground.affine_inverse()*point-pos).limit_length(.222)
            var relative=ground.basis.orthonormalized().transposed()*level*Basis(X,pitch)
            swivel=(relative*pose.basis.transposed()).orthonormalized().get_rotation_quaternion()
        time=maxf(.0,time-dt)
        var r=smoothstep(.0,.121,time)
        if r<=.0:return
        var swing=Basis(Quaternion.IDENTITY.slerp(swivel,r))*pose.basis
        var carry=residual*r
        solve(actor,suffix,pos+carry,swing,weight,r)
        return
    var frame=ground.basis.orthonormalized()
    var flat=frame*Basis(Y,side*lerpf(.096,.046,run))
    var step=Vector3(side*lerpf(.083,.067,run),.0,z)
    var predicted=ground*step
    var mismatch=predicted-floor_at
    var slip=Vector2(mismatch.x,mismatch.z).length()/unit
    var hit_now=not planted or u+.16<prev or slip>.307
    if hit_now:
        surface(actor,predicted,flat)
        planted=true
        time=.0
    elif slip>.111 or flat.z.dot(heading.z)<.712:
        # Keep a planted sole during ordinary steering. Under a sharp
        # reversal allow a pivot before the legs start to cross.
        var f=1.-exp(-dt*17.)
        var pick=floor_at.lerp(predicted,f)
        pick.y=predicted.y
        surface(actor,pick,heading.slerp(flat,f))
    prev=u
    var phase=u/duty
    var roll=smoothstep(.589,1.,phase)
    var load=1.-smoothstep(.0,.266,phase)
    pitch=lerpf(-.217,-.076,run)*load+lerpf(.693,.795,run)*roll
    var pivot=HEEL if pitch<.0 else BALL
    var swivel1=Basis(X,pitch)
    var rocker=pivot-swivel1*pivot
    var sole=level*(Y*HEIGHT+rocker)
    ankle=floor_at+sole*unit
    var target=ground.affine_inverse()*ankle
    var orient=frame.transposed()*level*swivel1
    var cost=target.distance_to(pos)
    strength=weight*(1.-smoothstep(.212,.377,cost))
    if strength<.001:return
    solve(actor,suffix,target,orient,strength)
    var toe=actor.index["Toe"+suffix]
    ARM.rotate_joint(actor.sk,toe,Basis(X,-maxf(.0,pitch)*.995),strength)
