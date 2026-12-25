extends "res://tests/portrait.gd"
## Inspect a whole stride in the moving character frame. Test starts,
## stopping and turning as well as the settled jog and flat-out sprint.
const Walk=preload("res://actors/traveler.gd")
var step=1./60.
var frames=0
var closest=1.
var seed_girl=.511
var when=[]
var shoulder_min=90.
var shoulder_max=-90.
var fold_min=180.
var fold_max=-180.
var low_x=1.
var high_y=.0
var moment=0.
var clear_min=1.
var min_frame=[]
func clearance(p):
    # Softened box following the slanted leather volume. Axes match
    # Blender's Pouch in the bind pose, after the Y-up conversion.
    var f=actor.bone("Pouch").affine_inverse()*p-Vector3(-.0012,-.0744,-.0814)
    var turn=Basis(Vector3.UP,.58)*Basis(Vector3.BACK,.21)*Basis(Vector3.RIGHT,.02)
    var local=turn.inverse()*f+Vector3(.0,.0,.008)
    var delta=local.abs()-Vector3(.095,.078,.052)+Vector3.ONE*.016
    if actor.outfit=="sailor":
        var tilt=Basis(Vector3.UP,.572)*Basis(Vector3.BACK,-.49)*Basis(Vector3.RIGHT,.081)
        local=tilt.inverse()*(f+Vector3(-.0041,.02919,.00684))
        var q=Vector2(Vector2(local.x,local.z).length()-.059,absf(local.y-.003)-.113)
        return q.max(Vector2.ZERO).length()+minf(.0,maxf(q.x,q.y))
    return delta.max(Vector3.ZERO).length()+minf(.0,maxf(delta.x,maxf(delta.y,delta.z)))-.016
func inspect(steady,turn):
    var swing=0.
    for label in ["L","R"]:
        var a=actor.bone("Arm"+label).origin
        var b=actor.bone("Fore"+label).origin
        var c=actor.bone("Hand"+label).origin
        var d=actor.bone("Foot"+label).origin
        var tip=actor.socket(label)
        var shoulder=rad_to_deg(atan2(b.z-a.z,a.y-b.y))
        var elbow=rad_to_deg((c-b).angle_to(b-a))
        shoulder_max=maxf(shoulder_max,shoulder)
        shoulder_min=minf(shoulder_min,shoulder)
        fold_min=minf(fold_min,elbow)
        fold_max=maxf(fold_max,elbow)
        low_x=minf(low_x,absf(c.x))
        high_y=maxf(high_y,tip.y)
        swing+=tip.z*d.z
        if label=="R":
            for j in 12:
                var q=b.lerp(c,j/8.) if j<=8 else c.lerp(tip,(j-8)/3.)
                var gap=clearance(q)-(.035 if j<=5 or j>8 else .027)
                if gap<closest:
                    closest=gap
                    when=[speed,actor.phase,turn,j,q]
                if gap<clear_min and steady:
                    clear_min=gap
                    min_frame=[speed,actor.phase,turn,j,q]
    if steady:
        moment+=swing
        frames+=1
    time+=step
func sample_pace(v):
    frames=0
    shoulder_min=90.
    shoulder_max=-90.
    fold_min=180.
    fold_max=-180.
    moment=.0
    low_x=1.
    high_y=.0
    closest=1.
    clear_min=1.
    speed=v
    for i in roundi(4.717/step):
        var t=i*step
        var turn=sin(t*5.317)*smoothstep(2.264,2.974,t)*7.127
        actor.tick(step,speed if t<4.23 else .0,.0,false,turn)
        inspect(t>.461 and t<2.264,turn)
    print("speed %4.2f   upper %5.1f to %4.1f    elbow %4.1f to %4.1f    x %.3f   y %.3f   opposite %.3f   bag %.3f  straight %.3f"%[v,shoulder_min,shoulder_max,fold_min,fold_max,low_x,high_y,moment/frames,closest,clear_min])
    if "detail" in args:print(when," ",min_frame)
    test(closest>-.002,"sling "+str(when))
    test(shoulder_min> -65. and shoulder_max<42.,"shoulder")
    test(fold_min>2. and fold_max<121.,"elbow")
    if v>.89:test(moment/frames<-.0015,"counter")
    test(high_y<1.244 and low_x>.026,"wrist")
func shoot():
    stage=Node3D.new()
    root.add_child(stage)
    args=OS.get_cmdline_user_args()
    for opt in args:
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
        if opt.begins_with("seed="):seed_girl=float(opt.substr(5))
    actor=Actor.new()
    stage.add_child(actor)
    actor.dress(load("res://assets/actors/sailor.glb") if "sailor" in args else Walk.GIRL,false,seed_girl)
    actor.position=Vector3.ZERO
    actor.wind=.59
    for v in [.0,.389,.622,.841,.94,1.39,1.87,2.17,Walk.WALK,3.32,4.21,4.776,Walk.RUN,6.03]:
        sample_pace(v)
    print("Swing ",checks," checks, ",errors," errors")
    quit(int(errors>0))
