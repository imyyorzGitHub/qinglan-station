extends "res://tests/milk.gd"
## Test the very same rig as a ride. Sample the back and front rows
## even at angles the steering assist would never choose on its own.
const UP=Vector3.UP
const NEVER=Vector3.INF
const Boxes=preload("res://actors/postboxes.gd")
var line=Boxes.new()
var hand=NEVER
var elbow=NEVER
var arc=0
var sample=""
var moved=0
var culprit={}
var lowest={}
var cap=[]
var outline=[]
func _test(key,v):
    if not lowest.has(key) or lowest[key]>v:
        lowest[key]=v
        culprit[key]=sample

func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    prefix="sail"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    await setting()
    for j in 24:
        var a=TAU*j/24.
        var v=Vector3(.314*cos(a),.0,.32*sin(a))
        v.y=-.041+.065*v.x+.183*v.z+.008*sin(3.*a+.51)
        v.z+=.023
        cap.append(v)
    cap.append(Vector3(.0,.039,.021))
    for y in [.002,.124,.258]:
        for x in [-.072,.072]:
            for z in [-.053,.053]:
                outline.append(Vector3(x,y,z))
    var n=4 if "quick" in flags else 12
    var grades=[.0] if "quick" in flags else ([-.37,.0,.42] if "steep" in flags else [-.182,.0,.19])
    var gap=[1.27,3.66] if not "far" in flags else [1.09,4.062,7.651]
    line.g=g
    line.cycle=bicycle
    for i in 4:
        line.spot=i
        line.source=bicycle.bags[i]
        for a in n:
            for slope in grades:
                for d in gap:
                    await arc_sample(i,a,TAU*a/n,slope,d)
    for key in ["wicker","paper","loop","wave","fingers","brim","umbrella"]:
        check(lowest[key]>.003,key+" clearance at "+culprit[key])
    check(lowest["-wrist"]>-1.95 and lowest["-elbow"]>-1.95,"continuous salute")
    check(rider.hand_error<.005 and rider.foot_error<.006,"holding brake and pedal")
    print("CLEAR ",lowest)
    print("AT ",culprit)
    print("SAILLOFT ",arc," flights, ",moved," frames, ",flags," ",count," checks, ",errors," failures; grip ",rider.hand_error," foot ",rider.foot_error)
    rider.step_off()
    bicycle.unload()
    g.sound.stop_all()
    quit(0 if errors==0 else 1)

func arc_sample(i,a,theta,grade,d):
    var frame=bicycle.frame
    var stop=location+Vector3(sin(theta)*d,.75+clampf(grade*cos(theta)*d,-.784,.921),cos(theta)*d)
    bicycle.pose(location,.0,grade,.0,.0,0.,Rider.READY)
    var goal=Transform3D(Basis(UP,theta+PI),stop)
    var bag_node=line.source
    bag_node.transform=bicycle.homes[i]
    line.flight.rig(bag_node.global_transform,goal,frame.global_transform,"reduced" in flags)
    var parts=ceili(line.flight.duration*(22. if "coarse" in flags else 60.))
    var dt=line.flight.duration/parts
    var label="%d/%d/%.2f/%.2f/"%[i,a,grade,d]
    line.playhead=.0
    line.released=false
    for tick in 5:
        rider.follow(line)
        rider.step(.1,.0,.0,1.,.0)
    line.released=true
    hand=NEVER
    elbow=NEVER
    var wave_top=.0
    for j in range(parts+1):
        var u=float(j)/parts
        line.playhead=u*line.flight.duration
        var where=line.flight.sample(u)
        bag_node.global_transform=where
        rider.follow(line)
        rider.step(dt,.0,.0,1.,.0)
        var shade=line.flight.shade(where,u)
        sample=label+("%.3f"%u)
        measure(i,where,shade,dt)
        wave_top=maxf(wave_top,rider.wave)
        if "trace" in flags and a==0 and grade==.0 and d<1.28 and j%3==0:
            var body=rider.body
            var rel=frame.global_transform.affine_inverse()
            print("TEST ",sample," bag ",rel*where.origin," lid ",rel*body.global_transform*body.bone("Hat").origin," right ",rider.hand_error)
        moved+=1
    check(wave_top>.97 and rider.wave==.0,"left hand "+label)
    check(bag_node.global_transform.is_equal_approx(goal),"arrive "+label)
    bag_node.transform=bicycle.homes[i]
    arc+=1

func gap_to(near:Vector3,span:Vector3,p:Vector3,radius:float)->float:
    return p.distance_to(near+span*clampf((p-near).dot(span)/span.length_squared(),.0,1.))-radius

func measure(id,sack,shade,dt):
    var body=rider.body
    var wrist=body.global_transform*body.bone("HandL")
    var el=body.to_global(body.bone("ForeL").origin)
    var head=body.to_global(body.bone("Head").origin+UP*.107)
    var hat=body.global_transform*body.bone("Hat")
    var line0=sack*Vector3(.0,.04,.0)
    var side=sack.basis.y*.236
    var handle=sack*Vector3(.0,.341,.0)
    var canopy=shade*Vector3(.0,.755,.0)
    var radius=shade.basis.x.length()*.919
    var shell=head.distance_to(canopy)-radius-.178
    var edge=minf(head.distance_to(handle)-.234,gap_to(line0,side,head,.274))
    var fingers=wrist*Vector3(-.005,-.114,.0)
    var clear=gap_to(wrist.origin,fingers-wrist.origin,head,.203)
    var thumb=gap_to(line0,side,fingers,.133)
    for v in cap:
        var pt=hat*v
        edge=minf(edge,minf(handle.distance_to(pt)-.081,gap_to(line0,side,pt,.119)))
        shell=minf(shell,pt.distance_to(canopy)-radius-.026)
        clear=minf(clear,gap_to(wrist.origin,fingers-wrist.origin,pt,.055))
    _test("brim",edge)
    _test("umbrella",shell)
    _test("wave",clear)
    _test("fingers",thumb)
    if hand!=NEVER:
        _test("-wrist",-wrist.origin.distance_to(hand)/dt)
        _test("-elbow",-el.distance_to(elbow)/dt)
    hand=wrist.origin
    elbow=el
    var here=bicycle.frame.global_transform.affine_inverse()*sack
    if here.origin.y>1.064 or line.progress()>.4:return
    for p in outline:
        var point=here*p
        if point.y<.785:
            _test("wicker",minf(.213-absf(point.x),.15-absf(point.z-.734)))
    for j in 4:
        if j==id:continue
        var rel=bicycle.homes[j].affine_inverse()*here
        for p in outline:
            var q=rel*p
            if q.y<.261:_test("paper",maxf(absf(q.x)-.078,absf(q.z)-.057))
            elif q.y<.37:_test("loop",maxf(absf(q.x)-.043,absf(q.z)-.047))
