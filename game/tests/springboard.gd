extends SceneTree
## Repeated takeoffs and landings with one hand on and off the glider.
const Traveler=preload("res://actors/traveler.gd")
const Girl=preload("res://actors/performer.gd")
const SPOTS=[Vector3(-.018,-.0803,-.041),Vector3(.018,-.0803,-.041),
    Vector3(-.027,-.0803,.001),Vector3(.027,-.0803,.001),
    Vector3(-.023,-.0801,.083),Vector3(.023,-.0801,.083),
    Vector3(-.017,-.0212,.041),Vector3(.017,-.0212,.041)]
class Pier:
    func inside(_x,_z,_w):return false
    func navigable(_p):return true
    func support(_p):return 2.
    func floor_y(_px,_pz):return 2.
    func move(from,change,_off):return from+change
var h
var x
var flags
var speed={}
var marks={}
var record=[]
var count=0
var worst=1.
var light=.0
var bounces=0
var rate=60.
var step=.0
var tagged=[]
var previous={}
var kind=""
func _initialize():call_deferred("go")
func speed_of(bone):
    var id=bone[0]
    var hold=bone[1]
    var amount=.0
    if previous.has(id):
        amount=previous[id].distance_to(hold)/step
        var name=id.substr(0,id.length()-1)+kind
        if amount>speed.get(name,.0):
            speed[name]=amount
            marks[name]=tagged+[id,previous[id],hold]
    previous[id]=hold
    return amount
func floor_of(boot,toe):
    var low=1.
    for j in SPOTS.size():
        var point=(boot if j<6 else toe)*SPOTS[j]
        low=minf(low,point.y+x.position.y-2.)
    return low
func hop(phase,v,release,stay):
    previous.clear()
    h.warp(Vector3(8.,2.,7.),.0)
    h.grounded=true
    h.actual_speed=v
    h.velocity=Vector3.BACK*v
    h.time_off=.0
    h.can_fly=true
    x.impact=.0
    x.airborne=.0
    x.was_air=false
    x.pace_in=.0
    x.gait_speed=v
    x.clock=2.17+11.*phase
    x.phase=phase
    for b in x.boots:b.empty()
    var direction=Vector2.DOWN*minf(1.,v/2.88)
    var dash=v>3.
    for i in ceili(rate*.51):h.tick(step,direction,.0,dash,false)
    var strike=-1
    var air=false
    var t=.0
    for j in ceili(2.53*rate):
        t=step*(j+1)
        if j==0:h.jump()
        var active=t<=release
        if t>.49 and not stay:direction=Vector2.ZERO
        h.tick(step,direction,.0,dash,active)
        if not h.grounded:air=true
        if strike<0 and air and h.grounded:
            strike=j
            bounces+=1
        kind=("up" if t<.222 else "land" if strike>=0 else "air")
        tagged=[rate,v,phase,release,stay,j,t,strike,x.phase,x.airborne]
        var rec=[t,j,h.grounded,h.dy,x.position.y-2.,x.phase,x.airborne,x.impact]
        var min_gap=1.
        for side in ["L","R"]:
            var palm=x.bone("Hand"+side)*Vector3(-.025 if side=="L" else .025,-.048,.011)
            var hind=x.bone("Foot"+side)
            var toe=x.bone("Toe"+side)
            var sole=hind*Vector3(.0,-.08,.0)
            var glove=speed_of(["hand"+side,palm])
            var boot=speed_of(["shoe"+side,sole])
            var gap=floor_of(hind,toe)
            min_gap=minf(min_gap,gap)
            if gap<worst:
                worst=gap
                marks.pier=tagged+[side,sole]
            rec+=[glove,boot,gap,palm.z,sole.z]
        if strike==j and min_gap>light:
            light=min_gap
            marks.height=tagged+[min_gap]
        count+=1
        if "trace" in flags and (t<.25 or strike<0 and h.dy<-.1 or j<strike+14):
            print("hop %5.3f %3d %s %+.2f pos %.3f cycle %.2f a%.2f imp%.2f   L %.1f %.1f %.3f %.3f %.3f   R %.1f %.1f %.3f %.3f %.3f"%rec)
        if strike>=0 and (j-strike)*step>.44:break
func set_stage():
    flags=OS.get_cmdline_user_args()
    h=Traveler.new()
    x=Girl.new()
    h.body=x
    h.paths=Pier.new()
    h.land=h.paths
    root.add_child(x)
    x.dress(Traveler.GIRL)
    x.terrain=h.paths
    h.umbrella=Node3D.new()
    x.add_child(h.umbrella)
    h.skyhook.material=ShaderMaterial.new()
    h.skyhook.material.shader=h.skyhook.FABRIC
    h.spawned=true
func go():
    set_stage()
    var rates=[60,120] if "trial" in flags else [60]
    if "all" in flags:rates=[10,12,15,24,30,45,60,90,120]
    var phases=[.137]
    if "trial" in flags:phases=[.137,.602]
    if "all" in flags:phases=[.047,.222,.326,.442,.623,.829,.939]
    var velocities=[.0,2.88,5.71] if "all" in flags or "trial" in flags else [.0]
    var duration=[.0,.266,.638,3.] if "all" in flags else [.0,.281,3.] if "trial" in flags else [.0]
    for opt in flags:
        if opt.begins_with("fps="):rates=[int(opt.substr(4))]
        if opt.begins_with("v="):velocities=[float(opt.substr(2))]
        if opt.begins_with("hold="):duration=[float(opt.substr(5))]
        if opt.begins_with("phase="):phases=[float(opt.substr(6))]
    for hz in rates:
        rate=float(hz)
        step=1./rate
        for z in phases:
            for velocity in velocities:
                for d in duration:
                    hop(z,velocity,d,not "brake" in flags)
    print("Course ",bounces," • ",count," frames • min ",snappedf(worst,.0001),"m • max touch ",snappedf(light,.0001),"m")
    for name in speed:print(name,"  ",snappedf(speed[name],.001)," at ",marks[name])
    if "pier" in marks:print("ground ",marks.pier)
    if "height" in marks:print("float ",marks.height)
    var total=rates.size()*phases.size()*velocities.size()*duration.size()
    var ok=bounces==total and worst>-.009 and light<.019
    for v in speed.values():ok=ok and v<9.34
    if not ok:printerr("FAIL jump contact and limb speed for ",total," takeoffs")
    x.free()
    quit(0 if ok else 1)
