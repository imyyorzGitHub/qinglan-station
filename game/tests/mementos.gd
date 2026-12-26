extends SceneTree
## Re-render the three postcards from their actual locations with a
## 16:9 window. The postcard backs and stamps are drawn in the journal.
const Game=preload("res://main.gd")
var g
func _initialize():
    call_deferred("build")
func picture(n):
    for i in 2: await process_frame
    await RenderingServer.frame_post_draw
    var path="res://assets/souvenirs/"+n+".jpg" if OS.get_cmdline_user_args().has("save") else "res://../build/card-"+n+".png"
    var texture=root.get_texture().get_image()
    if path.ends_with("jpg"): texture.save_jpg(path,.96)
    else: texture.save_png(path)
func build():
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.ui.hide()
    g.film.clear()
    g.book.water=true
    g.book.delivered=true
    g.book.gates=[0,2,0]
    g.town.race.restore(g.book.gates)
    g.hero.body.carry_object()
    g.hero.can_fly=true
    g.state("act")
    g.fade=.0
    g.hour=.891
    g.goal_hour=g.hour
    g.land.daylight(g.hour)
    g.hero.warp(g.land.at(3.71,35.38),-.57)
    g.crowd.where("tao").visible=false
    g.town.ferry.visible=true
    g.town.docking=.648
    g.crowd.on_deck=true
    g.crowd.where("lan").visible=true
    g.crowd.where("lan").pose("wave",1.896)
    g.lens.staging(Vector3(4.836,2.87,32.424),Vector3(.522,2.816,37.13),42.8,0.)
    g.hero.body.pose("wave",1.85)
    for i in 20: g.advance(.042)
    await picture("sea")
    g.hero.body.pose("",.1)
    g.crowd.on_deck=false
    g.crowd.where("lan").visible=false
    g.hour=.43
    g.goal_hour=g.hour
    g.land.daylight(g.hour)
    g.hero.warp(g.land.at(-20.1,7.02),1.54)
    g.lens.staging(Vector3(-12.38,5.04,9.19),Vector3(-17.51,3.397,7.78),43.7,0.)
    for i in 32: g.advance(.042)
    await picture("pond")
    g.hour=.38
    g.goal_hour=g.hour
    g.land.daylight(g.hour)
    var p=g.hero.UPDRAFTS[0]
    g.hero.warp(g.land.at(p.x,p.z),.08)
    g.lens.snap_angle(PI+.11,.343,4.14)
    g.lens.pursuit(0.)
    g.hero.jump()
    for i in 88:
        g.hero.tick(1./60.,Vector2.ZERO,PI+.11,false,true)
        g.town.tick(1./60.)
        g.crowd.tick(1./60.,g.lens.cam.position)
        g.pets.tick(1./60.,g.lens.cam.position)
        g.lens.tick(1./60.)
        g.life.tick(1./60.,g.lens.cam.position)
    await picture("wind")
    quit()

