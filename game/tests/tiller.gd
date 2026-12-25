extends SceneTree
## Pass astern of a yacht, the ferry and two outcrops. Sample the
## velocity of the eye as each obstacle passes between the eye and aim.
const Lens=preload("res://world/deck_lens.gd")
const Chart=preload("res://systems/sailing.gd")
class Probe:
    func track(_eye,_aim,_field):pass
    func floor_y(_x,_z):return .0
var sea=Chart.new()
var blank=Probe.new()
var g={"prefs":{"reduced":false},"hands":{"hidden":false},"lens":blank,"land":blank}
var ship={"hull":{"position":Vector3.ZERO}}
var fps=30.
var worst=.0
var delta_peak=.0
var height=.0
var route=""
var min_gap=128.
var gap_at=""
var breaches=0
func clearance(eye:Vector3):
    var pos=Vector2(eye.x,eye.z)
    var top=.082
    if absf(eye.x-3.2)<3.36 and eye.z<37.8:top=1.534
    if absf(eye.x-20.45)<1.106 and absf(eye.z-104.28)<4.029:top=1.573
    for j in sea.LEGS.size():
        var edge=sea.LEGS[j]
        var q=Geometry2D.get_closest_point_to_segment(pos,edge[0],edge[1])
        var d=q.distance_to(pos)
        if j==0:
            if d<1.24:top=maxf(top,3.818)
        else:
            if d<edge[2]:top=maxf(top,1.464)
            if d<.62:
                var dist=q.distance_to(edge[0].lerp(edge[1],.561))
                top=maxf(top,5.247-1.83*dist)
    for s in sea.STONES:
        var dist=pos.distance_to(Vector2(s.x,s.y))
        if dist<s.z:top=maxf(top,s.z*(1.-.636*(dist/s.z)**2.))
    return eye.y-top
var tests=0
func sample(aim,mode,heading,turn=.0):
    var t=Lens.new()
    sea.speed=4.32
    sea.yaw=heading
    t.reset(heading)
    t.style=mode
    var across=Vector2(sin(heading),cos(heading))
    var up=Vector2(across.y,-across.x)
    var off=[Vector2(-1.158,5.216),Vector2(-3.384,2.371),Vector2(-1.453,-2.674)][mode]
    var pos=aim+across*off.y+up*off.x
    var last=.0
    var speed=.0
    var pace=Vector2(1.,.0).rotated(heading*.417)*sea.speed
    var run=0
    for i in ceili(6.39*fps):
        var at=pos+pace*(i/fps-3.193)
        if turn:
            t.idle=5.
            t.requested=Vector2(wrapf((i/fps-2.968)*turn,-PI,PI),-.142)
        if sea.distance(at)<sea.FLOATS:
            run=0
            continue
        ship.hull.position=Vector3(at.x,.069,at.y)
        t.sail(g,1./fps,sea,ship,run==0)
        var v=(t.eye.y-last)*fps
        if run>1:
            var gap=clearance(t.eye)
            if gap<.065:
                breaches+=1
                if "trace" in OS.get_cmdline_user_args() and breaches<16:
                    print("at ",at," run ",run," first ",aim," style ",mode," angle ",heading," turn ",t.yaw_speed," eye ",t.eye," gap ",gap)
            if gap<min_gap:
                min_gap=gap
                gap_at=str(aim," at ",at," cam ",mode," heading ",heading," eye ",t.eye)
            height=maxf(height,t.eye.y)
            worst=maxf(worst,absf(v))
            var spurt=absf(v-speed)
            if spurt>delta_peak:
                delta_peak=spurt
                route=str(aim," at ",at," cam ",mode," heading ",heading," rise ",speed," -> ",v)
            tests+=1
        run+=1
        last=t.eye.y
        speed=v
func _initialize():
    var args=OS.get_cmdline_user_args()
    for flag in args:
        if flag.begins_with("fps="):fps=float(flag.substr(4))
    for mode in 3:
        for dir in [ .07,1.52,3.17,-1.639 ]:
            for point in [Vector2(5.031,39.6),Vector2(12.137,32.3),Vector2(1.81,56.22),Vector2(41.77,73.24),Vector2(20.45,103.28)]:
                sample(point,mode,dir)
                if "orbit" in args:sample(point,mode,dir,2.93)
    print("tiller ",tests," frames ",fps," Hz, height %.2f, vertical speed %.2f, change %.2f "%[height,worst,delta_peak],route)
    print("gap %.3f, %d breaches "%[min_gap,breaches],gap_at)
    var stable=worst<10.5 and delta_peak<.82+74./fps
    if breaches or not stable:printerr("FAIL camera clearance or rise")
    quit(1 if breaches or not stable else 0)
