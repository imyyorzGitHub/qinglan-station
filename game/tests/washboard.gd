extends "res://tests/porch.gd"
## Make a pencil proof, partially wet it with two tints, let the painter
## finish and undo the two last strokes. No prepared image is used.
const Wash=preload("res://actors/wash.gd")
var test=Wash.new()
var live
func develop(tag):
    test.refresh()
    if not live:return
    await process_frame
    await RenderingServer.frame_post_draw
    var image=test.photograph()
    check(image.get_size()==test.res,"same size")
    var path="res://../build/"+prefix+"-"+tag+".png"
    check(image.save_png(path)==OK,"save "+tag)
    return image
func run():
    flags=OS.get_cmdline_user_args()
    prefix="ocean"
    for arg in flags:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    x=g.hero.body
    h=g.hands
    var point=g.land.at(-2.123,1.13)
    g.hero.warp(point,.421)
    g.lens.snap_angle(.421,.164,3.11)
    g.lens.pursuit(.0)
    for j in 24:g.advance(1./30.)
    g.lens.staging(point+Vector3(.939,1.516,1.799),point+Vector3(-.211,1.112,.116),35.,.0)
    g.crowd.draw_crowd(g.lens)
    test.setup(g)
    live=DisplayServer.get_name()!="headless"
    var image=null
    if live:
        var view=Wash.plate(g,35.)
        await process_frame
        await RenderingServer.frame_post_draw
        image=view.get_texture().get_image()
        view.queue_free()
        image.save_png("res://../build/"+prefix+"-sitter.png")
    var start=Time.get_ticks_msec()
    var ready=await test.prepare(image)
    print("Wash ",ready,"  ",Time.get_ticks_msec()-start," ms")
    check(ready,"prepared")
    test.stage=1.
    var first=await develop("pencil")
    test.stain_size=2
    test.down(Vector2(.446,.432))
    for j in 6:
        var y=.069+.151*j
        test.brush(Vector2(.244+.05*sin(j),y))
        test.brush(Vector2(.736+.031*cos(j),y+.144))
    test.up()
    test.pressure=.0
    var second=await develop("brush")
    test.stain_size=0
    test.paint=2
    test.down(Vector2(.31,.849))
    test.brush(Vector2(.491,.69))
    test.up()
    test.paint=8
    test.down(Vector2(.823,.314))
    test.brush(Vector2(.741,.718))
    test.up()
    test.pressure=.0
    await develop("tint")
    test.automatic()
    test.settle()
    var final=await develop("paint")
    check(test.back() and test.back() and test.back(),"undo")
    var again=await develop("redo")
    check(test.count==1 and test.filled<.01,"water history")
    if live:
        check(again.get_data()==second.get_data(),"same marks")
        check(second.get_data()!=first.get_data() and second.get_data()!=final.get_data(),"different sheets")
    test.back()
    check(not test.back(),"paper clear")
    test.automatic()
    test.settle()
    await develop("natural")
    for i in range(3):
        test.stain_size=i
        for j in test.NAMES.size():
            test.paint=j
            test.down(Vector2(.0,.0))
            test.brush(Vector2(1.,.0))
            test.brush(Vector2(1.,1.))
            test.up()
    check(test.strokes.size()==test.STEPS,"history limit")
    test.erase()
    await create_timer(.131).timeout
    print("Painting ",calls," checks ",bad," errors")
    quit(1 if bad else 0)
