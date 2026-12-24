extends SceneTree
const Game=preload("res://main.gd")
var g
var previous=0.
func _initialize():
    call_deferred("start")
func read(label):
    await process_frame
    await process_frame
    var v=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
    var c=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
    print(label," ",v," (",previous-v," removed). Draw calls ",c)
    previous=v
func start():
    g=Game.new()
    g.benchmark=true
    g.test_mode=true
    g.preview_quality=0
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    var land=g.land
    var town=g.town
    var mover=g.hero
    g.fade=.0
    g.elapsed=1.51
    var flags=OS.get_cmdline_user_args()
    if not flags.has("title"):
        g.play()
        g.film.skip()
    g.fade=.0
    g.banner_time=.0
    g.ui.hide()
    if flags.has("shop"):
        mover.warp(land.at(-4.9,5.4),-.07)
        g.lens.snap_angle(.03,.223,4.28)
        g.lens.pursuit(.0)
    g.advance(.043)
    if not g.soft: root.scaling_3d_scale=.58
    root.msaa_3d=Viewport.MSAA_DISABLED
    if flags.has("lod"): root.mesh_lod_threshold=6.3
    g.land.root_sun.shadow_enabled=false
    await read("Start")
    for s in [g.hero.body,g.hero.body.item_spot]: s.visible=false
    await read("Xiaoman")
    for p in g.crowd.people.values(): p.actor.visible=false
    await read("Crowd")
    g.pets.cat.visible=false
    for j in g.pets.gulls: j[0].visible=false
    for j in g.pets.moths: j[0].visible=false
    for j in g.pets.lakes: j.visible=false
    await read("Wildlife")
    for j in town.green.root.get_children():
        if j is MultiMeshInstance3D and j.material_override==g.town.meadow.mat: j.visible=false
    await read("Meadow")
    for s in town.green.root.get_children():
        if s is Node3D and (s.name.begins_with("Ridge") or s.name.begins_with("Cape") or s.name.begins_with("Cliff") or s.name.begins_with("Reef") or (s.position.x**2+s.position.z**2)>2600.): s.visible=false
    await read("Far hills")
    town.green.root.visible=false
    await read("Grove")
    for s in [town.bakery,town.oven,town.table,g.galley.layer]: s.visible=false
    await read("Bakery")
    for s in town.get_children():
        if s is Node3D and ("House" in s.name or "Coral" in s.name or "Rose" in s.name or "Blue" in s.name or "Fern" in s.name): s.visible=false
    await read("Houses")
    for s in town.get_children():
        if s is Node3D and (s.name.begins_with("Coast") or s.name.begins_with("Ticket") or s.name.begins_with("Kite") or s.name.begins_with("Waitingroom") or s.name.begins_with("Platform")): s.visible=false
    await read("Tram")
    town.visible=false
    await read("Props and town")
    for j in land.get_children():
        if j is MeshInstance3D and "Ridge" in j.name: j.visible=false
    await read("Terrain")
    g.sound.stop_all()
    await create_timer(.19).timeout
    quit()

