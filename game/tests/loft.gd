extends SceneTree
const Game=preload("res://main.gd")
const Loft=preload("res://systems/loft.gd")
var game
var a
var opts
func _initialize():
    call_deferred("run")
func show(id,source=null,aim=null,fov=42.):
    if not id in opts and not "all" in opts: return
    if source!=null: a.pose(source,aim,fov)
    for k in 8: a.tick(.061)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/room-"+id+".png")
    print("Shot ",id)
func run():
    opts=OS.get_cmdline_user_args()
    game=Game.new()
    game.test_mode=true
    game.no_input=true
    game.benchmark=true
    root.add_child(game)
    await game.booted
    await process_frame
    game.film.clear()
    game.hero.body.carry_object()
    game.hero.body.hold=.0
    game.ui.hide()
    game.town.ferry.visible=true
    game.town.docking=1.
    game.land.daylight(.46)
    game.book.home=true
    game.book.rang=true
    game.book.repaired=true
    a=game.loft
    a.inside()
    a.shot=true
    for k in 12: a.tick(.061)
    await show("day")
    await show("whole",Vector3(.0,3.47,7.11),Vector3(.0,1.447,-.38),39.)
    await show("view",Vector3(-.37,1.65,-1.75),Vector3(-1.42,1.28,-5.14),58.)
    await show("bed",Vector3(-1.494,2.61,2.38),Vector3(-2.49,.92,-1.25),46.)
    await show("desk",Vector3(2.39,1.77,.738),Vector3(2.694,1.04,-1.703),41.)
    await show("tin",Vector3(2.69,2.11,.114),Vector3(2.69,1.201,-1.792),46.)
    game.book.departures=31
    game.book.quote=[2,2]
    a.rail.sync()
    await show("rate",Vector3(2.69,2.01,.116),Vector3(2.69,1.21,-1.76),43.84)
    a.rail.board(3.49)
    await show("shelf",Vector3(.0,4.066,1.782),Vector3(.0,4.097,-2.36),49.)
    await show("cars",Vector3(.0,4.29,-.107),Vector3(.0,4.04,-2.36),49.)
    a.rail.stop()
    game.land.daylight(.929)
    a.compose(.0)
    await show("evening")
    await show("out",Vector3(-.161,1.62,-.84),Vector3(-.777,1.39,-4.07),57.)
    game.sound.stop_all()
    quit()

