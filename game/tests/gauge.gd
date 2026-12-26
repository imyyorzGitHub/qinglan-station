extends SceneTree
## Joint, shaft and fabric clearance checks shared by the flight tests.
var flags=[]
var step=1./30.
var x
func _initialize():call_deferred("run")
var hero
var b
var eye
var cover
var local_time=.0
var axis=Vector3.UP
var point=Vector3.ZERO
var first=true
var farthest=.0
var high_speed=.0
var hard_stop=.0
var before=Vector3.ZERO
var elbow=.0
var hat_gap=1.
var grip_error=.0
var canvas_gap=1.
var flutter_gap=1.
var stern=.0
func inspect_canvas(tr:Transform3D,k,when):
    var roof=x.bone("Hat")
    var shell=tr.affine_inverse()*roof
    var tests=[shell*Vector3(.0,.068,.0),shell*Vector3(.0,.128,.0),shell*Vector3(.0,-.163,-.007)]
    var size=[.154,.092,.2]
    var outline=PackedVector2Array()
    for i in 16:
        var theta=i*TAU/16.
        tests.append(shell*Vector3(.263*sin(theta),.014,.264*cos(theta)))
        size.append(.012)
    var length=.279+.721*k.extension
    for m in 17:
        var v=m/16.
        var pt=k.rib(v-(1.-k.reach_out)*maxf(.0,v-.461),k.angle,k.curve)
        pt.y=.21+(pt.y-.21)*length
        outline.append(pt)
    var corner=k.tip+Vector2(.0,-.119).rotated(k.angle-1.48-k.curve*(.461+.539*k.reach_out)+.646)
    corner.y=.21+(corner.y-.21)*length
    outline.append(corner)
    for i in tests.size():
        var point3=tests[i]
        var here=Vector2(Vector2(point3.x,point3.z).length(),point3.y)
        var best=2.
        var l=-1
        for m in range(1,outline.size()):
            var edge=Geometry2D.get_closest_point_to_segment(here,outline[m-1],outline[m])
            var r=here.distance_to(edge)
            if r<best:
                best=r
                l=m
        best-=size[i]
        if best<canvas_gap:
            canvas_gap=best
            stats.cloth=[best]+when+[i,l,k.spread,k.height,k.extension,here,here.length(),outline[-1],tr.basis.y]
        if best<.041 and "detail" in flags:
            print("cloth ",i," ",l," ",snappedf(local_time,.001)," ",snappedf(best,.001)," ",snappedf(k.spread,.01)," ",here," ",outline[-1]," dir ",tr.basis.y.snapped(Vector3.ONE*.01))
        var barrel=here.distance_to(Vector2(.0,clampf(here.y,-.12,.21+.895*length)))-size[i]-.013
        if barrel<flutter_gap:
            flutter_gap=barrel
            stats.rod=[barrel]+when+[i,k.spread,here]
        var st=Vector2(k.attachment.x,.21+(k.attachment.y-.21)*length)
        var axle=Vector2(.027,.21+(k.runner-.21)*length)
        var steel=here.distance_to(Geometry2D.get_closest_point_to_segment(here,axle,st))-size[i]-.008
        if steel<flutter_gap:
            flutter_gap=steel
            stats.bar=[steel]+when+[i,k.spread,here]
    stern=maxf(stern,absf(k.bail.length()-k.STAY))
var sample_count=0
var prev_axis=Vector3.UP
var stats={}
var last=.0
func record(i):
    var hand=x.bone("HandL")
    var arm=x.bone("ForeL")
    var crown=x.bone("Hat")
    var wrist=hand.origin
    var pad=hand*hero.skyhook.PALM
    var rod=cover.transform
    var show=cover.visible
    var open=hero.glide
    axis=rod.basis.y.normalized()
    point=rod.origin+axis*.062
    var bend=rad_to_deg((wrist-arm.origin).angle_to(hand.basis*x.sk.get_bone_rest(x.index.HandL).origin))
    var distance=(point-pad).slide(axis).length()
    var grade=acos(clampf(absf(axis.dot(hand.basis.z.normalized())),.0,1.))
    var rate=pad.distance_to(before)/step
    var roll=axis.angle_to(prev_axis)/step
    var brim=crown.origin
    var radial=axis
    var on_hat=(brim-point).dot(crown.basis.y)/maxf(.01,crown.basis.y.dot(radial))
    var tip=point+radial*clampf(on_hat,.0,.951*cover.scale.y)
    var gap=tip.distance_to(brim)-.282
    var when=[local_time,i,open,x.rotation.y,hero.dy,x.lean]
    if show:
        inspect_canvas(rod,hero.skyhook,when)
    if show and open>.86:
        sample_count+=1
        if bend>elbow:
            elbow=bend
            stats.elbow=[elbow]+when
        if gap<hat_gap:
            hat_gap=gap
            stats.hat=[gap]+when+[point,brim]
        if distance>grip_error:
            grip_error=distance
            stats.palm=[distance]+when
        if grade>farthest:
            farthest=grade
            stats.tilt=[grade]+when
    if not first:
        if rate>high_speed:
            high_speed=rate
            stats.rate=[rate]+when+[before,pad]
        if show and hero.skyhook.reveal>.951 and last>.951:
            if roll>hard_stop:
                hard_stop=roll
                stats.swing=[roll]+when
    first=false
    before=pad
    prev_axis=axis
    last=hero.skyhook.reveal if show else .0
    if "trace" in flags and (i<19 or i>50 and i<75 or i%15==0):
        print("step ",i," t",snappedf(local_time,.001)," flying %.3f [%s] %.2fmm • bend %.1f° • tilt %.1f° • v%.1f • gap %.2f "%[open,show,distance*1000.,bend,rad_to_deg(grade),rate,gap*1000.],point.snapped(Vector3.ONE*.001)," hat ",brim.snapped(Vector3.ONE*.001))
    if "inspect" in flags and i in [5,9,15,32]:
        print("Arm rest ",x.bone("ArmL")," Elbow ",arm," hand ",hand," rod ",rod)
        for name in ["Thumb","Index","Middle","Ring","Little"]:
            var rest=hand.affine_inverse()*x.bone(name+"L")
            var digit=hand.affine_inverse()*x.bone(name+"TipL")
            var end=digit*(Vector3(-.00714,-.01862,.00587) if name=="Thumb" else Vector3(-.00861,-.014,.00241))
            print(name," ",rest.origin," ",digit.origin," ",end)

func sound_frame():
    return canvas_gap>.021 and flutter_gap>.002 and stern<.000012 and hat_gap>.004
func secure_grip():
    return grip_error<.00014 and farthest<.002 and elbow<43.
