extends "res://tests/porch.gd"
## Measure the sole that touches the island, including the two edges of
## the heel, forefoot and the upward curl of the leather over the toes.
## Exercise hill starts, sudden stops and runs with the entire cast.
var runner
var line1=0
var walk=""
var data=[]
var worst=[]
var bend=[]
var slide=[]
var sampler=[{},{}]
var error=[]
var angles=[]
var log1
var n=0
var feet=0
var fallback=0
var range1=.0
var floor_worst=0.
var max_brake=.0
var sudden=.0
var presses=0
var rollup=[]
var shots=0
var angle_limit=0.
var sum_slip=.0
var slip_samples=0
const SPOTS=[Vector3(-.018,-.0803,-.041),Vector3(.018,-.0803,-.041),
    Vector3(-.027,-.0803,.001),Vector3(.027,-.0803,.001),
    Vector3(-.023,-.0801,.083),Vector3(.023,-.0801,.083),
    Vector3(-.017,-.0212,.041),Vector3(.017,-.0212,.041)]

func reset(which):
    walk=which
    line1=0
    data.clear()
    worst=[]
    bend=[]
    slide=[]
    sampler=[{},{}]
    error.clear()
    angles.clear()
    rollup=[]
    shots=0
    floor_worst=1.
    for b in x.boots:b.empty()
    x.gait_speed=.0
    x.phase=.1076
    x.airborne=.0
    x.grade=.0
    x.was_air=false
    x.impact=.0
    x.tick(.0,.0)
    runner.halt=.0

func observe(i):
    var s="L" if i==0 else "R"
    var leg=x.boots[i]
    var frame=x.global_transform
    var thigh=x.bone("Thigh"+s)
    var calf=x.bone("Calf"+s)
    var foot=frame*x.bone("Foot"+s)
    var tip=frame*x.bone("Toe"+s)
    var boot=foot*Vector3(.0,-.0802,.0)
    var gap=4.
    var vertex=-1
    for j in SPOTS.size():
        var q=(foot if j<6 else tip)*SPOTS[j]
        var dy=q.y-g.nav.support(q)
        if dy<gap:
            gap=dy
            vertex=j
    var u=fposmod(x.phase+.5*i,1.)
    var contact=x.planted
    var stance=u<contact
    var ratio=u/contact
    var last=sampler[i]
    var quat=x.sk.get_bone_pose_rotation(x.index["Calf"+s])
    var hip=x.sk.get_bone_pose_rotation(x.index["Thigh"+s])
    var ankle=x.sk.get_bone_pose_rotation(x.index["Foot"+s])
    var dataset=[walk,s,line1,x.phase,u,contact,gap,vertex,leg.margin,leg.strength,x.gait_speed,x.position.x,x.position.y,x.position.z]
    var speed=.0
    var knee_pitch=.0
    var hip_pitch=.0
    var foot_pitch=.0
    if last:
        speed=(last.boot-boot).length()/step
        knee_pitch=rad_to_deg(last.quat.angle_to(quat))
        hip_pitch=rad_to_deg(last.hip.angle_to(hip))
        foot_pitch=rad_to_deg(last.ankle.angle_to(ankle))
        var peak=maxf(knee_pitch,maxf(hip_pitch,foot_pitch))
        if line1>5:
            angles.append(peak)
            if not bend or peak>bend[0]:bend=[peak,line1,s,knee_pitch,hip_pitch,foot_pitch,u,ratio,x.gait_speed]
        if line1>4 and "brakes" in flags and runner.actual_speed<.027:
            max_brake=maxf(speed,max_brake)
            sudden=maxf(peak,sudden)
            presses+=1
        if line1>5 and x.gait_speed>1.32:
            if stance and last.ratio>.215 and ratio<.673 and last.ratio<ratio:
                slide.append(speed)
                sum_slip+=speed
                slip_samples+=1
    sampler[i]={"boot":boot,"quat":quat,"hip":hip,"ankle":ankle,"ratio":ratio}
    if line1>5 and x.gait_speed>.913 and runner.grounded and x.impact<.01:
        if gap<floor_worst:
            floor_worst=gap
            worst=[s,line1,vertex,u,ratio,leg.margin,leg.strength,x.position]
        data.append(gap)
        if stance and line1*step>.312 and x.gait_speed>1.327:rollup.append(absf(gap))
        if stance:
            error.append(absf(gap))
            if leg.strength<.95:fallback+=1
            feet+=1
    if log1:
        dataset.append_array([speed,knee_pitch,hip_pitch,foot_pitch,foot.origin.y,boot.x,boot.y,boot.z,runner.actual_speed])
        log1.store_csv_line(PackedStringArray(dataset))
    check(thigh.is_finite() and calf.is_finite() and foot.is_finite() and tip.is_finite(),"finite feet")
    n+=1

func inspect():
    line1+=1
    observe(0)
    observe(1)

func metric(row,k=1.,which=.99):
    if row.is_empty():return .0
    var sorted=row.duplicate()
    sorted.sort()
    return sorted[mini(floori(sorted.size()*which),sorted.size()-1)]*k
func report():
    if not data:return
    var value=metric(slide,1.,.5)
    var avg=.0
    for sh in slide:avg+=sh
    if slide:avg/=slide.size()
    var line2="%-9s %4d   low %6.2f   floor p01 %5.2f cm / %.2f cm   slide %5.2f (med %.2f)  p99 %5.1f° max %5.1f°"%[walk,line1,floor_worst*100.,metric(data,100.,.01),metric(error,100.),avg,value,metric(angles),metric(angles,1.,1.)]
    print(line2)
    if "details" in flags:print("    low ",worst,"\n   peak ",bend)
    angle_limit=maxf(angle_limit,metric(angles))
    range1=minf(range1,floor_worst)
    if "observe" not in flags:
        check(metric(error,100.,.99)<7.,"low stance")
        check(metric(data,100.,.01)>-6.7,"penetration")
        if walk=="turn":
            check(value<.16,"rolling support on bends")
            check(metric(error,100.,.9)<4.,"no second hop in a curve")
        if walk.begins_with("pier") and step<.04:
            check(value<.071,"pinned")
        if "family" in flags or walk.begins_with("pier"):
            check(metric(rollup,100.,.99)<1.16,"normal step")
            check(metric(angles)<maxf(18.4,step*1475.),"cadence")
    calls+=1

func pose(name1,side,z,up):
    if DisplayServer.get_name()=="headless":return
    if name1 not in flags and "all" not in flags:return
    var lens=g.lens.cam
    var ct=x.position
    var look=ct+Vector3(.0,up,.0)
    var eye=look+Vector3(side,.13,z).rotated(Vector3.UP,x.rotation.y)
    lens.position=eye
    lens.fov=35.
    lens.look_at(look)
    g.ui.hide()
    await shot(name1)
    g.ui.hide()

func dock(v):
    runner.warp(g.land.at(3.11,22.97),.0)
    reset("pier-"+str(v))
    var interval=0.
    var landing=false
    while x.position.z<34.5 and line1<1786:
        x.position.z+=v*step
        x.position.y=g.land.floor_y(x.position.x,x.position.z)
        x.tick(step,v)
        inspect()
        if line1>1./step*.6 and not landing and x.phase<.071:
            landing=true
        if landing and shots<12:
            if x.phase>interval or shots==0:
                var tag="p%d_%02d"%[roundi(v*10.),shots]
                await pose(tag,2.967,1.54,.811)
                if shots<7:await pose(tag+"b",1.374,.297,.389)
                shots+=1
                interval+=.077
    report()

func crossing(row):
    runner.warp(g.land.at(row[0],row[1]),.0)
    reset(row[2])
    runner.go(g.town.landmarks[row[2]])
    for j in ceili(34./step):
        runner.tick(step,Vector2.ZERO,.0)
        inspect()
        if not runner.moving_to:break
        if walk=="tower" and step>.016 and step<.017 and line1>=211 and line1<269 and (line1-211)%4==0:
            await pose("slope"+str(line1),3.032,.29,.814)
    report()

func turn():
    runner.warp(g.land.at(1.64,4.651),.0)
    reset("turn")
    for i in ceili(11./step):
        var t=i*step
        var v=Vector2.ZERO
        if t<3.8:v=Vector2.from_angle(-.946+t*3.471)
        elif t<6.1:v=Vector2.RIGHT*(1. if fposmod(t,.78)<.416 else -1.)
        elif t>7.:v=Vector2.from_angle(t*4.236)
        runner.tick(step,v,.0,t>1.743 and t<7.36)
        inspect()
    report()

func stop_at(speed1,phase1):
    runner.warp(g.land.at(3.062,23.48),.0)
    reset(("brake" if speed1>3. else "wait")+str(phase1))
    x.phase=float(phase1)/15.
    var cutoff=ceili(.962/step)
    for i in cutoff+ceili(.714/step):
        var t=float(i-cutoff)*step
        runner.tick(step,Vector2.DOWN if t<.0 else Vector2.ZERO,.0,speed1>3.)
        inspect()
        if phase1==5 and speed1>3. and t>=-.06 and t<.46:
            await pose("brake%02d"%(i-cutoff+4),2.94,.948,.757)
    check(runner.velocity.length()<.001 and x.gait_speed<.001,"rest")

func family():
    for person in ["man","apron","sailor","zhu","pu","lan","lin","su","tao","gu"]:
        if person=="zhu":x=g.sands.kid
        elif person in g.crowd.people:x=g.crowd.people[person].actor
        else:
            x=runner.body
            x.change(load("res://assets/actors/"+person+".glb"))
        x.carry_object()
        x.hold=.0
        x.terrain=g.nav
        x.position=g.land.at(3.11,23.61)
        x.rotation.y=.0
        x.show()
        x.seated=false
        x.paused=false
        reset(person)
        for i in roundi(3.66/step):
            var speed1=1.475 if i*step<1.799 else 3.113
            x.position.z+=speed1*step*x.scale.x
            x.position.y=g.land.floor_y(x.position.x,x.position.z)
            x.tick(step,speed1)
            inspect()
            if i==roundi(1.29/step):await pose("look_"+person,2.763*x.scale.x,1.712*x.scale.x,.77*x.scale.x)
        report()
        x.hide()
func run():
    flags=OS.get_cmdline_user_args()
    prefix="cobbles"
    step=1./60.
    for arg in flags:
        if arg.begins_with("fps="):step=1./float(arg.substr(4))
        if arg.begins_with("prefix="):prefix=arg.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.saving_disabled=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    f.skip()
    p=f.porch
    runner=g.hero
    x=runner.body
    x.carry_object()
    x.hold=.0
    x.gesture=""
    if "csv" in flags:
        log1=FileAccess.open("res://../build/"+prefix+".csv",FileAccess.WRITE)
        log1.store_csv_line(["name","foot","frame","phase","u","contact","gap","tip","room","blend","speed","x","y","z","slip","knee","hip","ankle","height","world_x","world_y","world_z","body"])
    if "family" in flags:await family()
    elif "brakes" in flags:
        for v in [2.88,5.71]:
            for repeat in 15:await stop_at(v,repeat)
        print("Settling ",presses," frames, fastest ",max_brake," m/s, largest turn ",sudden,"°")
        check(presses>10 and ("observe" in flags or max_brake<7.7),"finish a step")
    elif not "routes" in flags:
        for v in [1.43,2.88,4.39,5.71]:
            if "slow" in flags and v>1.51:continue
            if "run" in flags and v<5.:continue
            await dock(v)
    if "flat" not in flags and "brakes" not in flags and "family" not in flags:
        for row in [[3.2,26.4,"source"],[-15.,-17.42,"dock"],[-3.76,2.71,"tower"],[6.21,-15.2,"light"],[22.73,18.9,"home"]]:
            await crossing(row)
        turn()
    print("Stride ",n," steps. ",feet," support, ",fallback," outside steady contact. Max penetration ",100.*range1," cm. Peak p99 ",angle_limit,"° slip ",sum_slip/maxi(1,slip_samples)," m/s. ",bad," issues")
    if log1:log1.close()
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
