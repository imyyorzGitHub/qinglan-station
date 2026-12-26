extends SceneTree
## Measure a sprint on the quay. Probe both boots, the near knee and
## the sequence of turns with a fixed camera. The frame that accepts a
## direction change is t=0. The simulation need not wait for the pose.
const Game=preload("res://main.gd")
var g
var hero
var v
var opt
var frames=60
var dt=1./60.
var output=""
var label="effort/facing"
var step_in=.687
var errors=0
var checks=0
var trials=[]
var films=[]
var clear_stage=false
var wall_hits=0
var checked_motion=0

# Keep a continuous strip of dock for the exact integration test.
# On the real quay the same inputs hit barrels and the end of the pier.
class Boards:
    var height=1.07
    func navigable(_p):return true
    func inside(_x,_z,_r):return false
    func support(_p):return height
    func move(p,delta,_air):return p+delta

const MARKS=["Pelvis","Chest","Head","FootL","FootR","CalfL","CalfR","HandL","HandR","Hat"]
func _initialize():call_deferred("run")

func visual(k):
    if DisplayServer.get_name()=="headless" or k not in films:return
    var at=v.position+Vector3.UP*.816
    var eye=Vector3(2.974,1.14,1.523)
    if "front" in opt:eye=Vector3(.752,1.281,3.512)
    if "side" in opt:eye=Vector3(3.128,1.051,.241)
    if "low" in opt:
        eye=Vector3(2.196,.622,.211)
        at.y-=.433
    eye+=v.position
    g.lens.staging(eye,at,31.92,.0)
    g.town.kit.distance_models(eye,g.prefs.quality)
    g.town.read_signs(eye,at,.0)
    g.crowd.draw_crowd(g.lens)
    g.contacts.tick(g)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+label+"-"+str(k)+".png")

static func xy(p):return Vector2(p.x,p.z)
static func direction(b):return atan2(b.z.x,b.z.z)
func note(t,row):
    row.append_array([t,v.position.x,v.position.y,v.position.z,v.rotation.y,hero.velocity.x,hero.velocity.z,v.phase,v.planted,v.gait_speed])
    for node in MARKS:
        var pose=v.global_transform*v.bone(node)
        row.append_array([pose.origin.x,pose.origin.y,pose.origin.z,direction(pose.basis)])
    for node in ["FootL","FootR"]:
        var foot=v.global_transform*v.bone(node)
        var suffix=node.right(1)
        var toe=v.global_transform*v.bone("Toe"+suffix)
        var min_y=1.
        for pt in [foot*Vector3(.0,-.079,-.047),foot*Vector3(.0,-.078,.092),toe*Vector3(.0,-.022,.046)]:
            var gap=pt.y-hero.paths.support(pt)
            min_y=minf(min_y,gap)
            row.append_array([pt.x,gap,pt.z])
        row.append(min_y)

func check(ok,msg):
    checks+=1
    if not ok:
        errors+=1
        if errors<7:printerr("FAIL ",msg)

func turn(deg,lead,rate,pace):
    frames=rate
    dt=1./frames
    var pre=roundi(lead*frames)
    hero.warp(g.land.at(3.19,25.82))
    if clear_stage:hero.paths.height=v.position.y
    hero.halt=.0
    v.rotation.y=.0
    v.phase=.12
    v.gait_speed=.0
    v.pace_in=.0
    v.lean=.0
    v.head_y=.0
    for shoe in v.boots:shoe.empty()
    var rows=[]
    var free=v.position
    var speed=Vector3.ZERO
    var calm=.0
    var aim=v.rotation.y
    var previous_path=Vector3.ZERO
    var input=Vector2(sin(deg_to_rad(deg)),cos(deg_to_rad(deg))) if absf(deg)>.1 else Vector2.ZERO
    for k in range(-pre,ceili(.622*frames)+1):
        var stick=Vector2.DOWN if k<0 else input
        var before=v.position
        if clear_stage:
            # Old stick → velocity → displacement. Pose changes must not
            # alter the distance travelled even when we change direction.
            var wish=Vector3(stick.x,.0,stick.y)*(hero.RUN if pace else hero.WALK)
            var span=dt
            while span>.00001:
                var sec=minf(.01667,span)
                var accel=41. if speed.dot(wish)<-.7 else 32.
                speed=speed.move_toward(wish,accel*sec)
                free+=speed*sec
                span-=sec
        hero.tick(dt,stick,.0,pace,false,true)
        var advance=(v.position-before)/dt
        if clear_stage:
            check(free.distance_to(v.position)<.00013,"unaffected position")
            check(speed.distance_to(hero.velocity)<.00013,"unaffected velocity")
        elif k>=0:
            # On the quay check the direction she really travelled.
            # Do not demand the final heading on the same frame a
            # new post deflected her into yet another turn.
            if hero.pivot.wall>.368:wall_hits+=1
            if advance.length_squared()>.487:
                var to=atan2(advance.x,advance.z)
                if previous_path.dot(advance)>.0 and absf(angle_difference(aim,to))<.055:calm+=dt
                else:
                    calm=.0
                    aim=to
                if calm>.248:
                    checked_motion+=1
                    check(absf(angle_difference(to,v.rotation.y))<.142,"follow the dock "+str([deg,lead,k,pace,frames,to,v.rotation.y]))
            else:calm=.0
            previous_path=advance
        if k>=-frames*.17:
            var row=[]
            note(k*dt,row)
            rows.append(row)
        if k in films:await visual(k)
    if output!="":
        var f=FileAccess.open("res://../build/"+output+".txt",FileAccess.WRITE)
        for row in rows:f.store_csv_line(PackedStringArray(row))
    var yaw_delta=.0
    var feet=0.
    var gap=.0
    var cut=0.
    var flight=0.
    var now=0.
    for j in rows.size():
        var row=rows[j]
        var t=row[0]
        var dist=minf(row[59],row[69])
        if t<.0 or j==0:continue
        var p=rows[j-1]
        flight=maxf(flight,dist)
        gap=minf(gap,dist)
        var jump=absf(angle_difference(p[4],row[4]))
        yaw_delta=maxf(yaw_delta,jump)
        for start in [23,27]:
            var move=Vector2(row[start-1]-p[start-1],row[start+1]-p[start+1]).length()/dt
            feet=maxf(feet,move)
        var slip=1e3
        for off in [50,53,56,60,63,66]:
            if row[off+1]<.026 and p[off+1]<.026:
                slip=minf(slip,Vector2(row[off]-p[off],row[off+2]-p[off+2]).length()/dt)
        if slip<1e3:
            cut+=slip*dt
            now+=dt
    var line=[yaw_delta*180./PI,feet,gap,flight,cut,now]
    trials.append(line)
    if not "batch" in opt:
        print("PIVOT %d at %d fps, max yaw %.2f deg, feet %.2f m/s, bottom %.3f m airborne %.3f m, slide %.3f m / %.3fs"%([deg,rate]+line))
    check(hero.grounded,"flat quay")
    check(v.position.is_finite(),"finite")
    check(gap>-.134,"ground "+str(gap))
    if clear_stage:
        var target=deg_to_rad(deg)
        check(absf(deg)<1. or absf(angle_difference(v.rotation.y,target))<.031,"finish turn "+str([rate,pace,lead,deg,rad_to_deg(v.rotation.y)]))
    check(flight<.292,"clearance")
    check(yaw_delta<=rad_to_deg(hero.pivot.YAW_LIMIT*dt)+.011,"turn speed")
    check(feet<15.62,"ankle speed "+str([rate,pace,lead,deg,feet]))

func run():
    opt=OS.get_cmdline_user_args()
    var degrees=180.
    var fps=60
    for a in opt:
        if a.begins_with("prefix="):label=a.substr(7)
        if a.begins_with("output="):output=a.substr(7)
        if a.begins_with("lead="):step_in=float(a.substr(5))
        if a.begins_with("angle="):degrees=float(a.substr(6))
        if a.begins_with("fps="):fps=int(a.substr(4))
        if a.begins_with("take="):
            for n in a.substr(5).split(","):films.append(int(n))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.play(false)
    g.film.skip()
    g.hands.hidden=true
    g.ui.hide()
    g.fade=.0
    hero=g.hero
    v=hero.body
    v.hold=.0
    v.carry_object()
    clear_stage="flat" in opt
    if clear_stage:
        hero.paths=Boards.new()
        v.terrain=hero.paths
    if "batch" in opt:
        for rate in [15,24,60] if not "more" in opt else [10,15,20,24,30,60,90]:
            for pace in [true,false]:
                for deg in [0.,59.,-90.,144.,-166.,180.]:
                    for lead in [.62,.747,.851,.972]:await turn(deg,lead,rate,pace)
        if not clear_stage:check(wall_hits>36 and checked_motion>48,"quay contacts")
        if "stats" in opt:print("MEASURES ",JSON.stringify(trials))
        var avg=Vector3.ZERO
        for row in trials:avg+=Vector3(row[4],row[5],row[1])
        print(trials.size()," turns, mean (slide, contact, boot speed) ",avg/trials.size(),", rail ",wall_hits," heading ",checked_motion)
    else:await turn(degrees,step_in,fps,not "walking" in opt)
    g.sound.stop_all()
    await create_timer(.128).timeout
    print("SWITCH ",checks," checks, ",errors," failed")
    quit(int(errors>0))
