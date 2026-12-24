extends SceneTree
## Installed railway, at walking and wheel height. No surrogate scenery.
const Game=preload("res://main.gd")
var g
var opts=[]
var line
var cam
func _initialize():
    call_deferred("build")
func snap(label,pos,aim,f=47.,hour=.29):
    if DisplayServer.get_name()=="headless" or (not opts.is_empty() and not label in opts): return
    g.land.daylight(hour)
    g.lens.staging(pos,aim,f,.0)
    g.lens.tick(.1)
    g.town.kit.distance_models(cam.position,2)
    g.life.tick(.1,cam.position)
    await process_frame
    await RenderingServer.frame_post_draw
    if DisplayServer.get_name()!="headless":
        root.get_texture().get_image().save_png("res://../build/rail-"+label+".png")
func build():
    g=Game.new()
    opts=OS.get_cmdline_user_args()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    line=g.town.line
    cam=g.lens.cam
    g.play()
    g.film.skip()
    g.hero.body.visible=false
    # Check the track when the parked coach is away.
    g.tram.clear_stamp()
    g.ui.hide()
    g.town.tick(.21)
    var minclearance=10.
    var worst=.0
    var test=0
    for i in range(12,ceili(line.length*10.)-12):
        var d=i*.1
        var a=line.angle(d)
        var at=line.at(d)
        for off in [-1.,-.42,.0,.42,1.]:
            var p=at+Vector3(.0,.0,off).rotated(Vector3.UP,a)
            var h=p.y-g.land.height(p.x,p.z)
            if h<minclearance:
                minclearance=h
                worst=d
            if g.nav.inside(p.x,p.z,.07): test+=1
    print("Railhead to ground ",minclearance," at ",worst," obstacles ",test)
    for i in range(3):
        var h=line.platforms[i]
        var a=line.angle(line.stations[i])
        print("Anchor ",i," ",line.anchor[i]," dif ",line.anchor[i].y-g.land.floor_y(line.anchor[i].x,line.anchor[i].z))
        await snap("platform"+str(i),h+Vector3(-.49,3.146,-7.66).rotated(Vector3.UP,a),h+Vector3(.0,1.67,1.03).rotated(Vector3.UP,a),51.)
        await snap("stop"+str(i),h+Vector3(1.83,2.1,7.83).rotated(Vector3.UP,a),h+Vector3(-.51,1.91,.897).rotated(Vector3.UP,a),52.)
    await snap("office",Vector3(-3.37,8.54,-17.14),Vector3(-.5,9.31,-24.),47.)
    for k in [18,27,35,44,54,67,86,106,119,134]:
        var p=line.at(k)
        var a=line.angle(k)
        await snap("bay"+str(k),p+Vector3(3.81,3.08,-10.44).rotated(Vector3.UP,a),p+Vector3.UP*.416,53.,.34 if k<71 else .89)
        await snap("rail"+str(k),p+Vector3.UP*1.84,line.at(k+7.6)+Vector3.UP*.698,62.,.35)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if test or minclearance<.135 else 0)
