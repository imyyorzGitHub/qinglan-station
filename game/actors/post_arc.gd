extends "res://actors/hop.gd"
## Transfer to and from the playable flight. Match the outgoing velocity
## at the roof line. The arrival passes over a bare patch of lawn first,
## so the last few metres can always end in Pu's outstretched fingers.
const RUNWAY=Vector3(1.283,.0,4.76)
const UP=Vector3.UP
const DROP=1.523
const STAND=.521
var course
var side=Vector3.RIGHT
var launch_dir=Vector3.ZERO
var touch_yaw=Basis(UP,STAND)
var last=Vector3.ZERO
var first=Vector3.ZERO
var gate=Vector3.ZERO
var lead=Vector3.ZERO
var start_run=.0
var wind=Vector3.ZERO
var prolong=.0

func launch(crossing,who,exit_at):
    course=crossing.road
    launch_dir=(who.global_basis*Vector3(.79,.0,.692)).normalized()
    var p=exit_at.origin-crossing.bird.position
    var length1=clampf(.753+.131*absf(p.y),1.486,3.637)
    begin(crossing.bird,exit_at,.0,length1,false,true)
    side=Vector3.UP.cross(exit_at.basis.z)
    first=start.origin+(launch_dir*1.101+UP*5.05)*(span/3.)
    last=end_at.origin-course.velocity*(span/3.)
    prolong=.116/span

func arrive(crossing,place,hand):
    course=crossing.road
    wind=course.velocity
    gate=place+touch_yaw*RUNWAY
    gate.y=maxf(place.y+6.177,course.air.sample(gate)+.476)
    var delta=gate-crossing.bird.position
    start_run=clampf(.443+.142*delta.length(),.821,3.981)
    begin(crossing.bird,hand,.0,start_run+DROP,true,false)
    first=start.origin+wind*(start_run/3.)
    var line=hand.origin-gate
    side=touch_yaw.x
    lead=(line+side*1.027+UP*.153)*.831
    last=gate-lead*(start_run/3.)

func run_in():
    return out-time-DROP

func at(u):
    var k=clampf(u,.0,1.)
    var p=start.origin
    var q=end_at.origin
    if to_air:
        # Legs extend over the first tenth of a second. Both ends of
        # the curve have zero timing error with the next segment.
        var x=k-prolong*(1.-exp(-k/prolong))*pow(1.-k,3.)
        return p.bezier_interpolate(first,last,q,x)
    var s=k*span
    if s>=start_run:
        var h=(s-start_run)/DROP
        # Keep to the outside of the hand until the last strokes.
        var edge=q+touch_yaw*Vector3(.359,.025,.219)
        return gate.bezier_interpolate(gate+lead*(DROP/3.),edge,q,h)
    var v=s/start_run
    var sky=p.bezier_interpolate(first,last,gate,v)
    var y=course.air.sample(sky)
    sky.y=maxf(sky.y,y+.219*smoothstep(.0,.34,v))
    return sky

func direction(u):
    var basis1=super.direction(u)
    if to_air:
        var flare1=smoothstep(.03,.26,u)*(1.-smoothstep(.563,.96,u))
        return basis1*Basis(Vector3.RIGHT,-.241*flare1)
    return basis1

func impact():
    var t=arrival()
    return smoothstep(-.013,.071,t)*(1.-smoothstep(.118,.372,t))

func snap_at(q):
    if time<REST:
        start=q
        a=q.basis.get_rotation_quaternion()
    return end_at
