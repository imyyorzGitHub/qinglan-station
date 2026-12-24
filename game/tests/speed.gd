extends SceneTree
## Rendering counters and real frame times at three fixed camera positions.
const Game=preload("res://main.gd")
var g
var level=0
var count=6
var args=[]
func _initialize():
    call_deferred("start")
func time(name):
    for i in 2: await process_frame
    var ct=Time.get_ticks_usec()
    var step_cost=0
    for i in count:
        var start_step=Time.get_ticks_usec()
        g.advance(.025)
        step_cost+=Time.get_ticks_usec()-start_step
        await process_frame
    await RenderingServer.frame_post_draw
    var end=Time.get_ticks_usec()
    var v=root
    print("Shot ",name,"    ",level,"  ms/frame ",snappedf(float(end-ct)/(1000*count),.1)," sim ",snappedf(float(step_cost)/(1000*count),.1),"    primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," shadow ",v.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))
    if not "dry" in args: v.get_texture().get_image().save_png("res://../build/probe-"+name+str(level)+".png")
func start():
    args=OS.get_cmdline_user_args()
    if "normal" in args: level=1
    if "high" in args: level=2
    if "fast" in args: count=2
    if "stats" in args: count=17
    g=Game.new()
    g.benchmark=true
    g.test_mode=true
    g.preview_quality=level
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    var land=g.land
    var town=g.town
    var mover=g.hero
    g.fade=.0
    g.elapsed=1.51
    if "bald" in args or "islandless" in args or "bough" in args:
        for s in town.green.root.find_children("*","GeometryInstance3D",true,false):
            if "bald" in args and s.material_override==town.kit.paint("Canopy"): s.visible=false
            if "bough" in args and s.material_override in [town.kit.paint("Bark"),town.kit.paint("Crown")]: s.visible=false
            if "islandless" in args and s.material_override in [town.kit.paint("Woods"),town.kit.paint("Mountain"),town.kit.paint("Far")]: s.visible=false
    if "groundonly" in args: town.hide()
    if "flat" in args:
        for mesh in land.get_children():
            if mesh is MeshInstance3D and "Ridge" in mesh.name: mesh.hide()
    if "rooms" in args:
        for rec in town.kit.large_models:
            rec[1].hide()
            for node in rec[2]: node.hide()
        town.kit.large_models.clear()
    if "folk" in args:
        for p in g.crowd.people.values():
            for mesh in p.actor.find_children("*","MeshInstance3D",true,false): mesh.hide()
        for mesh in g.hero.body.find_children("*","MeshInstance3D",true,false): mesh.hide()
    if "smaller" in args:
        root.scaling_3d_scale=.54
        root.msaa_3d=Viewport.MSAA_DISABLED
    if "sparse" in args:
        root.mesh_lod_threshold=8.
    if "noshadow" in args: land.root_sun.shadow_enabled=false
    if "bare" in args: town.green.root.visible=false
    if "noui" in args: g.ui.hide()
    if "nodraw" in args: land.hide()
    if "nomotion" in args: g.get_tree().paused=true
    if "half" in args: root.scaling_3d_scale=.224
    if "coarse" in args:
        for s in town.green.root.get_children(): 
            if s is MultiMeshInstance3D and s.material_override==town.meadow.mat: s.visible=false
    if "nosea" in args: land.get_node("Midsummer").visible=false
    if "only" not in args:
        await time("opening")
        g.play()
        await time("chime")
    else: g.play()
    g.film.skip()
    g.fade=.0
    g.banner_time=.0
    await time("street")
    mover.warp(land.at(-4.9,5.4),-.07)
    g.lens.snap_angle(.03,.223,4.28)
    g.lens.pursuit(.0)
    await time("shop")
    mover.warp(land.at(-17.16,2.63),1.7)
    g.lens.snap_angle(-.14,.23,4.73)
    g.lens.pursuit(.0)
    await time("orchard")
    if "only" not in args:
        mover.warp(land.at(3.21,30.54),.0)
        g.lens.snap_angle(PI,.31,4.28)
        g.lens.pursuit(.0)
        await time("wharf")
        mover.warp(land.at(7.01,-13.71),.0)
        g.lens.snap_angle(PI,.42,6.19)
        g.lens.pursuit(.0)
        await time("hill")
    g.sound.stop_all()
    await create_timer(.19).timeout
    quit()

