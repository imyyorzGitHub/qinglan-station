extends SceneTree
## Exercise the whole brood and the terrain where the sluice becomes a pool.
const Game=preload("res://main.gd")
var g
var flock
var flags=[]
var fail=0
var checks=0
var dt=.03333333
var closest=2.
var maxspeed=.0
var min_visitor=12.
var margin=1.
func _initialize():
    call_deferred("run")
func check(ok,label):
    if not ok:
        printerr("FAIL ",label)
        fail+=1
    checks+=1
func frame(t):
    var n=maxi(1,ceili(t/dt))
    for _j in n: g.advance(t/n)
func photo(label):
    if DisplayServer.get_name()=="headless" or not (label in flags or "all" in flags): return
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/brood-"+label+".png")
func gather():
    var v=g.hero.body.position
    for i in 4:
        var bird=flock.family[i]
        for j in i:
            var delta=bird.position-flock.family[j].position
            closest=minf(closest,delta.length())
        min_visitor=minf(min_visitor,bird.position.distance_to(v))
        var p=bird.position
        margin=minf(margin,p.y-g.land.height(p.x,p.z))
        maxspeed=maxf(maxspeed,flock.speeds[i].length())
func wait(d):
    var n=ceili(d/dt)
    for i in n:
        g.advance(d/n)
        gather()
func observe(eye,target,fov):
    g.lens.staging(eye,target,fov,0.)
func run():
    flags=OS.get_cmdline_user_args()
    if "slow" in flags: dt=.105
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    flock=g.pets.pond
    g.play(false)
    g.film.skip()
    g.banner_time=.0
    g.ui.visible=false
    g.book.delivered=true
    g.sync()
    var h=g.hero
    var l=g.lens
    var x=-16.933
    var z=10.39
    h.warp(g.land.at(x,z),PI)
    l.snap_angle(.0,.43,4.2)
    l.pursuit(.0)
    frame(1.51)
    check(not flock.family[0].visible and not flock.lilies[-1].visible,"dry")
    await photo("empty")
    g.book.gates=[0,2,0]
    g.book.water=true
    g.sync()
    g.hour=.45
    g.goal_hour=.45
    g.land.daylight(.45)
    wait(.384)
    check(flock.family[0].visible and flock.lilies[-1].visible,"brook")
    await photo("wet")
    wait(1.01)
    await photo("approach")
    wait(3.32)
    check(flock.cuddle>.949,"waiting quietly")
    check(h.actual_speed<.1,"standing still")
    await photo("together")
    var p=flock.family[0].position
    observe(p+Vector3(1.34,.684,.93),p+Vector3(-.17,.189,-.197),37.6)
    await photo("face")
    observe(Vector3(-15.11,4.27,5.16),g.land.at(x,z,.291),34.)
    await photo("from_bank")
    wait(8.06)
    var acc=.0
    for i in 4: acc+=flock.family[i].position.distance_to(h.body.position)
    check(acc*.25<1.84,"arrive near visitor")
    l.snap_angle(.0,.4,4.2)
    l.pursuit(.0)
    h.go(g.land.at(-17.,4.78),5.46)
    wait(.49)
    check(flock.foot>=0,"foot steps")
    await photo("splash")
    wait(.478)
    await photo("wade")
    h.warp(g.land.at(-11.3,11.7),PI)
    l.pursuit(.0)
    wait(2.6)
    check(flock.cuddle==.0,"release")
    for j in 8:
        var angle=j*PI*.25
        var s=flock.CENTER+flock.RADII*Vector2(cos(angle),sin(angle))*(.391 if j%2 else 1.)
        h.go(g.land.at(s.x,s.y),5.46)
        wait(4.776)
    print("Closest two ducks ",closest," visitor ",min_visitor," bank ",margin," fastest ",maxspeed)
    check(closest>.301,"separate bodies")
    check(maxspeed<1.675,"pace")
    check(margin>.0,"stay over water")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    print("Brood checks ",checks,", failures ",fail)
    quit(1 if fail else 0)
