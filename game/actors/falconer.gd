extends RefCounted
## The bird perches crosswise on the index finger. All poses are in
## actor space so a child in boots, a child in an apron and Pu share
## the contact solver. Twist at the wrist, not at the shoulder.
const Arm=preload("res://actors/cradle.gd")
const HOME=Vector3(.372,1.066,.272)
const FINGER=Vector3(-.0038,-.0611,.0436)
const HEAD=Vector3(.0,.215,.065)
var a
var bird
var max_gap=.0
var pad_gap=.0
var perch=Transform3D.IDENTITY
var lift=.0
var age=.0

func setup(person,friend):
    a=person
    bird=friend
    age=.0
    lift=.0
    pad_gap=.0
    max_gap=.0

func wrist(shift:Vector3,roll:float,rise:float,reach:float):
    var s=clampf(rise,.0,1.)
    var n=Vector3.UP
    var forward=Vector3(-.361-.268*reach,.019,.902-.12*reach).normalized()
    var out=n.cross(forward).normalized()
    var palm=Basis(out,-forward,forward.cross(out))*Basis(Vector3.DOWN,roll)
    var near=Vector3(.191,.704,.092)
    var wrist=HOME+shift+Vector3(-.083,.0,.006)*reach
    var turn=smoothstep(.0,1.,s)
    var destination=near.lerp(wrist,turn)+Vector3(.054,.009,.191)*sin(PI*turn)
    # Only the index extends. The web of the thumb holds the outer toe.
    a.fingers(1.,"L",.616+.092*reach,.046,.991)
    a.rot("ThumbL",-.074,-.133,-.526)
    a.rot("ThumbTipL",.038,.067,-.203)
    Arm.solve(a,1.,destination,palm,Vector3(1.,-.92,-.476),smoothstep(.0,.434,s))
    var hand=a.bone("HandL")
    var here=a.to_global(hand*FINGER)
    var direction=(a.basis*(-hand.basis.y)).normalized()
    var axes=Basis(direction,direction.cross(Vector3.UP).normalized().cross(direction),direction.cross(Vector3.UP).normalized())
    axes*=Basis(Vector3.RIGHT,roll)
    perch=Transform3D(axes,here)
    if s>=.999:
        max_gap=maxf(max_gap,wrist.distance_to(hand.origin))
        pad_gap=maxf(pad_gap,(hand*FINGER).distance_to(wrist+palm*FINGER))
    lift=s
    return perch

func rock(t,press=.0,rise=1.,reach=.0):
    age=t
    var breathing=Vector3(.0043*sin(2.77*t),.0051*sin(2.691*t),.0062*cos(2.182*t))
    var shift=Vector3(-.004,-.048,.012)*press
    return wrist(shift+breathing,.031*cos(4.131*t),rise,reach)

func settle(patience=1.):
    bird.transform=perch
    bird.squeeze=patience*.921

func look():
    return perch*HEAD

func sit(dt,t):
    bird.aim.x=.23*cos(t*2.11)
    bird.aim.y=-.21+.118*sin(t*3.283)
    bird.aim.z=.157*sin(t*2.71)
    bird.blink=pow(maxf(.0,sin(t*2.41)),56.)
    bird.ruffle=sin(t*1.71)*.126
    bird.noise(fposmod(t+.021,5.641))
    bird.pose(dt)
