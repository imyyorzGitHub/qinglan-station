extends SceneTree
## Inspect linen, serving heights and shade from the three lunch cameras.
const Game=preload("res://main.gd")
const Table=preload("res://actors/garden_table.gd")
var g
func _initialize():call_deferred("run")
func run():
    g=Game.new()
    g.no_input=true
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    var args=OS.get_cmdline_user_args()
    var sample=Table.new()
    sample.setup(g)
    g.book.patches=31
    sample.lay_table(0,true)
    for i in 4:sample.bread(i,i%2)
    g.hero.body.position=sample.floor_at(Vector3(1.486,.0,1.434))
    g.hero.body.rotation.y=-2.4
    g.ui.hide()
    for info in [["square",Vector3(1.01,1.733,4.84),Vector3(-.366,1.278,.0),39.],
                 ["stalls",Vector3(-.021,3.123,3.652),Vector3(.0,.934,.0),37.],
                 ["cutlery",Vector3(.823,1.644,.789),Vector3(.517,.778,-.237),33.],
                 ["seam",Vector3(.0,.91,1.421),Vector3(.0,.68,.514),32.]]:
        if args and info[0] not in args and not "all" in args:continue
        g.lens.staging(sample.world(info[1]),sample.world(info[2]),info[3],.0)
        for j in 23:
            g.advance(.0333)
            sample.dress(.0333)
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://../build/napery-"+info[0]+".png")
        print("SHOT ",info[0])
    sample.strike()
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit()
