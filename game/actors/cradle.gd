extends RefCounted
## Palms follow a tray's bottom, not its centroid. The arm bones keep
## their own lengths, even when a taller neighbour is taking the bread.
const LEFT=Basis(Vector3.DOWN,Vector3.FORWARD,Vector3.RIGHT)
const RIGHT=Basis(Vector3.UP,Vector3.FORWARD,Vector3.LEFT)
const SHEET="Pan"
const LOAF="Saltbread"
# A flat tray touches the fleshy base of the thumb. As the sheet
# leaves the counter both palms slide in from the near rim together.
const SHEET_PALM=.02755
static func tray_pad(side):
    return Vector3(-SHEET_PALM*side,-.046,.009)
static func tray_seat(side,edge=.0):
    return Vector3(.267*side,-.0035,-.018+edge-.034*smoothstep(-.149,.0,edge))

const TYPES=[SHEET,LOAF,"Pie","Roll","Copper","Blossom","Moneypurse"]
static func put(who,board:Transform3D,kind:String,ratio:float,strength:float,offset=.0):
    if strength<.001 or not kind in TYPES: return
    var width=.094
    var bottom=-.028
    var near=-.012
    if kind=="Moneypurse":
        width=.068
        bottom=-.039
        near=-.016
    elif kind in ["Copper","Blossom"]:
        # The chased metal is standing on its edge. Both palms cup the
        # lower arc, clear of the petals, hanging paper and two loops.
        width=.057
        bottom=-.0413
        near=-.0116
        offset*=.46
    elif kind!=LOAF and kind!=SHEET:
        width=.041
        near=-.012
        bottom=-.007 if kind=="Roll" else .002
    for side in [-1.,1.]:
        var palm=board.basis*Basis(Vector3.UP,-.193*side)*(LEFT if side>0. else RIGHT)
        if kind in ["Copper","Blossom","Moneypurse"]:
            palm=board.basis*Basis(Vector3.UP,-.364*side)*Basis(Vector3.BACK,(.383 if kind=="Moneypurse" else .614)*side)*(LEFT if side>0. else RIGHT)
            who.fingers(side,"L" if side>0. else "R",.421*strength,.056)
        if kind==SHEET and who.index.has("ThumbL"):
            # Flatten the thumb out to the side under the sheet. Leaving
            # the relaxed hook here catches the nail on the lower rim.
            var thumb=who.index["Thumb"+("L" if side>0. else "R")]
            rotate_joint(who.sk,thumb,Basis.from_euler(Vector3(-.023,.0,.303*side)),strength)
        var pad=tray_pad(side) if kind==SHEET else Vector3(-.022*side,-.046,.009)
        var seat=tray_seat(side,offset) if kind==SHEET else Vector3(side*width,bottom,near+offset)
        var spot=board*(seat*ratio)
        var pole=board.basis*Vector3(side*.63,-.973,-.687)
        solve(who,side,spot-palm*pad,palm,pole,strength)
# When a new grip faces exactly backwards there is no preferred spin
# axis. Take a perpendicular one rather than normalising a zero cross.
static func swivel(start:Vector3,finish:Vector3,angle:float)->Basis:
    var axis=start.cross(finish)
    if axis.length_squared()<1.e-16:
        axis=start.cross(Vector3.UP if absf(start.normalized().y)<.8 else Vector3.RIGHT)
    return Basis(axis.normalized(),angle)
# A pad target is different from a wrist target. Work backwards from
# the knob or cup, retaining the intended palm roll where possible.
# Project the pad into the shoulder's reach cone, find the elbow, and
# feed excessive wrist bend back into the palm before the next solve.
static func grasp(who,side:float,spot:Vector3,pad:Vector3,palm:Basis,pole:Vector3,k:float,limit=.791):
    var key="L" if side>0. else "R"
    var rig:Skeleton3D=who.sk
    var ray=spot-who.bone("Arm"+key).origin
    var first=rig.get_bone_rest(who.index["Fore"+key]).origin
    var second=rig.get_bone_rest(who.index["Hand"+key]).origin
    var a=first.length()
    var b=second.length()
    var c=pad.length()
    var radius=a+b-.0004
    var turn=acos(clampf((ray.length_squared()+c*c-radius*radius)/maxf(.00001,2.*c*ray.length()),-1.,1.))
    for j in 7:
        var contact=palm*pad
        var correction=contact.angle_to(ray)-turn
        if correction>.00002:
            palm=swivel(contact,ray,correction)*palm
            contact=palm*pad
        if j==6:break
        var line=ray-contact
        var dir=line.normalized()
        var d=clampf(line.length(),absf(a-b)+.0003,a+b-.0002)
        var along=(a*a-b*b+d*d)/(2.*d)
        var elbow=dir*along+pole.slide(dir).normalized()*sqrt(maxf(.0,a*a-along*along))
        var lower=d*dir-elbow
        var facing=palm*second
        var angle=facing.angle_to(lower)
        if angle<limit+.0005:break
        palm=swivel(facing,lower,.937*(angle-limit))*palm
    solve(who,side,spot-palm*pad,palm,pole,k)
static func solve(who,side:float,wrist:Vector3,palm:Basis,pole:Vector3,k:float):
    var s="L" if side>0. else "R"
    var rig:Skeleton3D=who.sk
    var i=who.index["Arm"+s]
    var j=who.index["Fore"+s]
    var h=who.index["Hand"+s]
    var first=rig.get_bone_rest(j).origin
    var second=rig.get_bone_rest(h).origin
    var ray=wrist-rig.get_bone_global_pose(i).origin
    var a=first.length()
    var b=second.length()
    var d=clampf(ray.length(),absf(a-b)+.0003,a+b-.0002)
    var dir=ray.normalized()
    var along=(a*a-b*b+d*d)/(2.*d)
    var hinge=pole.slide(dir).normalized()
    var upper=dir*along+hinge*sqrt(maxf(.0,a*a-along*along))
    var lower=dir*d-upper
    var reach=Basis(Quaternion(first.normalized(),upper.normalized()))
    var curl=Basis(Quaternion((palm*second).normalized(),lower.normalized()))*palm
    # A little supination travels up the forearm. Keep the shoulder in
    # its original plane to protect the puff of the blouse sleeve.
    var aim=Basis(Quaternion((reach*second).normalized(),lower.normalized()))*reach
    var arm=aim.slerp(curl,.73)
    var chest=who.bone("Chest").basis.orthonormalized()
    rotate_joint(rig,i,chest.inverse()*reach,k)
    rotate_joint(rig,j,reach.inverse()*arm,k)
    rotate_joint(rig,h,arm.inverse()*palm,k)
static func rotate_joint(rig:Skeleton3D,i:int,where:Basis,k:float):
    var q=where.orthonormalized().get_rotation_quaternion()
    if k<.9999: q=rig.get_bone_pose_rotation(i).slerp(q,k)
    rig.set_bone_pose_rotation(i,q)

static func grip_axes(n:Vector3,reach:Vector3):
    var x=n.cross(reach).normalized()
    var y=n.normalized()
    return Basis(x,y,x.cross(y))

static func pinch(hero,side,id,relax):
    # Pad to pad. The proximal thumb swings out to let go of a corner,
    # then the middle finger curls under the next one.
    var side_r=-side
    # Open a space beneath the curled index, then settle the other
    # fingers alongside it as the thumb lets go of the paper.
    hero.fingers(side,id,.844-.341*relax,.057,.0,.167-.141*relax)
    hero.rot("Index"+id,.13089-relax*.163,-.07367*side_r,(.42442-.241*relax)*side_r)
    hero.rot("IndexTip"+id,-.06369,-.06963*side_r,(1.3884-.837*relax)*side_r)
    hero.rot("Thumb"+id,-.20175,-.30573*side_r,(.10067-.218*relax)*side_r)
    hero.rot("ThumbTip"+id,.32829,-.06686*side_r,.01545*side_r)
    var index=hero.bone("IndexTip"+id)*Vector3(.00861*side_r,-.01117,.00241)
    var thumb=hero.bone("ThumbTip"+id)*Vector3(.00714*side_r,-.01862,.00587)
    return (thumb+index)*.5
