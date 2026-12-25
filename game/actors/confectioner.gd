extends RefCounted
## Look beyond the wrist when deciding how to lay a palm on dough.
## First construct the elbow-to-pad chord, with some bend left in the
## wrist. Aim the fingers along part of that chord. Restoring the true
## two bone lengths then puts the pad back on its intended spot.
const Arm=preload("res://actors/cradle.gd")
const CURL=.0121
static func fold(body,side:float,palm:Basis,pad:Vector3,contact:Vector3,weight:float,pitch=.36):
    var id="L" if side>0. else "R"
    var shoulder=body.bone("Arm"+id).origin
    var rig=body.sk
    var a=rig.get_bone_rest(body.index["Fore"+id]).origin.length()
    var b=rig.get_bone_rest(body.index["Hand"+id]).origin.length()
    var fore=b+pad.length()-CURL
    var delta=contact-shoulder
    var dir=delta.normalized()
    var d=clampf(delta.length(),absf(a-fore)+.0003,a+fore-.0002)
    var mid=(a*a-fore*fore+d*d)/(2.*d)
    var pole=Vector3(side,.355,-.28)
    var n=pole.slide(dir).normalized()
    var elbow=shoulder+dir*mid+n*sqrt(maxf(.0,a*a-mid*mid))
    var tangent=(contact-elbow).normalized()
    var old=(palm*pad).normalized()
    var guided=(old.lerp(tangent,.57)+Vector3.DOWN*pitch).normalized()
    var pose=Basis(Quaternion(old,guided))*palm
    Arm.solve(body,side,contact-pose*pad,pose,pole,weight)
