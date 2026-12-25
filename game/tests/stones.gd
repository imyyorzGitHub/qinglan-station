extends "res://tests/seashore.gd"
## Test the transition from ordinary strides to kneeling. Cover both
## directions along every bank and several distances, at different phases
## of the last step. seashore.gd covers the reward and the actual pickup.
var trials=0
var shortest=INF
var point
var closest_heel=INF
var least_left=INF
var high_error=.0
var worst_glove
var count_frames=0
var outside=0
var low=[1.,1.,1.,1.,1.,1.,1.,1.,1.]
func approach(i,q,start,t,step):
    var h=g.hero
    var reach=g.quest.shore
    var here=g.land.at(start.x,start.z)
    if not g.nav.navigable(here,.229):return
    h.warp(here,t)
    girl.pace_in=q*.314
    girl.gait_speed=q*.377
    girl.phase=fposmod(t*1.974,1.)
    girl.gesture=""
    girl.gest_time=.0
    girl.tick(step,girl.gait_speed)
    reach.begin(g,i)
    trials+=1
    while reach.active:
        reach.prepare(g,step)
        h.tick(step,Vector2.ZERO,.0,false,false)
        reach.press(g)
        if reach.age<.0:continue
        var actor=girl.bone("CalfR")
        var knot=girl.to_global(actor.origin)
        var height=knot.y-g.land.floor_y(knot.x,knot.z)
        var left=girl.to_global(girl.bone("CalfL").origin)
        var height_left=left.y-g.land.floor_y(left.x,left.z)
        var heel=girl.to_global(girl.bone("FootR").origin)
        var zh=heel.y-g.land.floor_y(heel.x,heel.z)
        least_left=minf(least_left,height_left)
        closest_heel=minf(closest_heel,zh)
        if shortest>height:
            shortest=height
            point=[i,t,q,start,reach.stride,reach.age,girl.stoop_grade,knot,zh,step]
        if height<.024:
            outside+=1
            if "trace" in args and outside<11:print("Low ",height," ",point)
        low[i]=minf(low[i],height)
        count_frames+=1
        if reach.error>high_error:
            high_error=reach.error
            worst_glove=[i,t,q,start,reach.stride,reach.age,girl.stoop_grade,step]
    check(reach.hits>=1,"contact "+str([i,q,t]))
    check(h.grounded,"grounded")
    if not g.life.effects.is_empty():g.life.effects.clear()

func run():
    dt=1./30.
    var n=6
    var rounds=2
    for s in args:
        if s.begins_with("n="):n=int(s.substr(2))
        if s.begins_with("gaps="):rounds=int(s.substr(5))
        if s.begins_with("fps="):dt=1./float(s.substr(4))
    draw=false
    await boot()
    girl=g.hero.body
    if "apron" in args or "sailor" in args:
        b.clothes=1 if "apron" in args else 2
        g.sync()
    for i in 9:
        var spot=g.yard.places[i]
        for j in n:
            var t=TAU*j/n+.042*i
            var axis=Vector3(sin(t),.0,cos(t))
            for k in rounds:
                var d=.051+k*1.247/maxi(1,rounds-1)
                var step=dt if not "vary" in args else 1./float([10,12,20,27,30,50,60][posmod(i+j*3+k*2,7)])
                approach(i,k,spot+axis*d,t+PI,step)
        if "trace" in args:print("Through ",i," ",trials," worst ",shortest," ",least_left," hand ",high_error)
    print("Knees ",low," min ",shortest," at ",point," left ",least_left," heel ",closest_heel," impacts ",outside)
    print("Hands ",high_error," at ",worst_glove)
    check(trials>8,"coverage")
    check(shortest>.021 and least_left>.021,"knees over sloping sand")
    check(high_error<.013,"grasp")
    await stop()
    print("Sweeps ",trials," frames ",count_frames," tests ",checks," failures ",failed)
    quit(int(failed!=0))
