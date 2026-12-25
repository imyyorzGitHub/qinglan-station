extends RefCounted
## Palms follow a tray's bottom, not its centroid. The arm bones keep
## their own lengths, even when a taller neighbour is taking the bread.
const LEFT=Basis(Vector3.DOWN,Vector3.FORWARD,Vector3.RIGHT)
const RIGHT=Basis(Vector3.UP,Vector3.FORWARD,Vector3.LEFT)
const SHEET="Pan"
const LOAF="Saltbread"
const TYPES=[SHEET,LOAF,"Pie","Roll","Copper","Blossom","Moneypurse"]
static func put(who,board:Transform3D,kind:String,ratio:float,strength:float,offset=.0):
    if strength<.001 or not kind in TYPES: return
    var width=.094
    var bottom=-.028
    var near=-.012
    if kind==SHEET:
        width=.267
        near=-.018
        bottom=-.0035
    elif kind=="Moneypurse":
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
    elif kind!=LOAF:
        width=.041
        near=-.012
        bottom=-.007 if kind=="Roll" else .002
    for side in [-1.,1.]:
        var palm=board.basis*Basis(Vector3.UP,-.193*side)*(LEFT if side>0. else RIGHT)
        if kind in ["Copper","Blossom","Moneypurse"]:
            palm=board.basis*Basis(Vector3.UP,-.364*side)*Basis(Vector3.BACK,(.383 if kind=="Moneypurse" else .614)*side)*(LEFT if side>0. else RIGHT)
            who.fingers(side,"L" if side>0. else "R",.421*strength,.056)
        var pad=Vector3(-.022*side,-.046,.009)
        var spot=board*Vector3(side*width*ratio,bottom*ratio,(near+offset)*ratio)
        var pole=board.basis*Vector3(side*.63,-.973,-.687)
        solve(who,side,spot-palm*pad,palm,pole,strength)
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
    hero.fingers(side,id,.844-.341*relax,.057)
    hero.rot("Index"+id,.13089-relax*.163,-.07367*side_r,(.42442-.241*relax)*side_r)
    hero.rot("IndexTip"+id,-.06369,-.06963*side_r,(1.3884-.837*relax)*side_r)
    hero.rot("Thumb"+id,-.20175,-.30573*side_r,(.10067-.218*relax)*side_r)
    hero.rot("ThumbTip"+id,.32829,-.06686*side_r,.01545*side_r)
    var index=hero.bone("IndexTip"+id)*Vector3(.00861*side_r,-.01117,.00241)
    var thumb=hero.bone("ThumbTip"+id)*Vector3(.00714*side_r,-.01862,.00587)
    return (thumb+index)*.5
