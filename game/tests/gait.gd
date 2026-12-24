extends SceneTree
## Sample the rig in metres as well as looking at the rendered walk. Check
## the heel, the ball of the foot, and the contact interval of each leg.
const Game=preload("res://main.gd")
var g
var who
var nav
var dt=1./60.
var total=0
var bad=0
var data=[]
var opts
var min_y=1.
var mean_contact=.0
var slip=.0
var worst=.0
var count=0
var slipping=0
var sample_log=[]
var v3=Vector3.ZERO
func _initialize():
    call_deferred("studio")
func observe(vec,heel):
    var p=who.to_global(vec)
    var difference=p.y-nav.support(p)
    min_y=minf(min_y,difference)
    return [p,difference]
func reset():
    mean_contact=.0
    slip=.0
    worst=.0
    count=0
    slipping=0
    min_y=1.
    v3=Vector3.ZERO
func stride(note):
    var ankle=who.bone("FootL")
    var toe=who.bone("ToeL")
    var heel=observe(ankle*Vector3(.0,-.079,-.037),true)
    var ball=observe(ankle*Vector3(.0,-.079,.085),false)
    var end=observe(toe*Vector3(.0,-.022,.05),false)
    var point=ankle*Vector3(.0,-.081,.0)
    var z=who.to_global(point)
    var speed=who.gait_speed
    var contact=who.planted
    var u=who.phase
    var gap=minf(minf(heel[1],ball[1]),end[1])
    if u<contact:
        count+=1
        var error=absf(gap)
        mean_contact+=error
        worst=maxf(worst,error)
        if u>.13*contact and u<.73*contact and v3!=Vector3.ZERO:
            var delta=Vector2(z.x-v3.x,z.z-v3.z).length()
            slip+=delta/dt
            slipping+=1
        sample_log.append([note,g.clock,u,contact,z.x,z.y,z.z,heel[1],ball[1],end[1],speed])
    v3=z
func report(idx):
    if count<1: return
    mean_contact/=count
    var slide=slip/maxi(1,slipping)
    print("%s   floor min %.2f cm   contact error %5.2f cm   max %5.2f cm    slide %4.2f m/s   samples %d"%[idx,min_y*100.,mean_contact*100.,worst*100.,slide,count])
    if mean_contact>.037 or min_y<-.135 or worst>.161: bad+=1
    total+=1
func studio():
    opts=OS.get_cmdline_user_args()
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.play()
    g.film.skip()
    who=g.hero.body
    nav=g.nav
    who.hold=.0
    who.carry_object()
    for speed in [1.43,2.88,4.39,5.71]:
        who.position=g.land.at(3.06,26.11)
        who.rotation.y=.0
        reset()
        for i in 123:
            who.position.z+=speed*dt
            who.tick(dt,speed)
            if i>17 and who.position.z<35.: stride(str(speed))
        report("flat "+str(speed))
    for row in [[3.2,26.4,"source"],[-15.,-17.42,"dock"],[-3.76,2.71,"tower"],[6.21,-15.2,"light"],[22.73,18.9,"home"]]:
        reset()
        var h=g.hero
        h.warp(g.land.at(row[0],row[1]),.0)
        h.go(g.town.landmarks[row[2]])
        for k in 1588:
            if not h.moving_to: break
            h.tick(dt,Vector2.ZERO,.0)
            if k>9 and h.actual_speed>2.3 and h.grounded: stride(row[2])
        report(row[2])
    if "csv" in opts:
        var f=FileAccess.open("res://../build/foot.csv",FileAccess.WRITE)
        f.store_csv_line(["leg","t","phase","contact","x","y","z","heel","ball","toe","speed"])
        for line in sample_log: f.store_csv_line(PackedStringArray(line))
        f.close()
    print("Gait checks ",total," failed ",bad)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await create_timer(.465).timeout
    quit(0 if bad==0 else 1)
