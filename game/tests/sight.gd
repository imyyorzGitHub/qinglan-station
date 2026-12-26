extends SceneTree
## Exercise the actual follow camera, the canopy cutaway and close-range
## architecture. Pass site names or "key" for just the fixed camera shots.
const Game=preload("res://main.gd")
var g
var b
var c
var h
var options
var out="view"
var shown=0
func _initialize():
    call_deferred("run")
func step(t):
    var n=ceili(t/.054)
    for j in n: g.advance(t/n)
func git(label):
    shown+=1
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+out+"-"+label+".png")
    var pos=c.cam.position
    print(label,"   distance ",snappedf(c.clear_radius,.05),"   ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," triangles, ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," draws")
func close_up():
    step(1.44)
    await git("title")
    g.play()
    step(1.19)
    await git("opening")
    g.film.skip()
    step(4.88)
    await git("lane")
    b.water=true
    b.delivered=true
    b.milled=true
    b.shaken=7
    b.fruit_bits=63
    b.gates=[0,2,0]
    b.picked=[true,true,true]
    g.sync()
    h.warp(g.town.landmarks.table,.0)
    g.hero.warp(g.galley.rim.approach(g.galley))
    g.quest.prepare()
    step(2.)
    await git("prep")
    for n in [0,0,1,1]:
        g.quest.mixing(n)
        step(.54)
    await git("full")
    g.quest.quit_prep()
    step(.75)
    h.warp(g.town.landmarks.oven)
    g.quest.oven()
    step(2.)
    await git("bake")
    step(23.)
    h.warp(g.town.landmarks.counter)
    g.quest.shop()
    step(8.21)
    await git("shop")
    for j in 4:
        g.quest.serve(b.remaining_slots()[0])
        step(2.5)
    step(2.)
    await git("sold")
    g.hands.press(KEY_M)
    step(.48)
    await git("map")
    g.back()
    g.hands.press(KEY_B)
    step(.51)
    await git("book")
func run():
    options=OS.get_cmdline_user_args()
    for arg in options:
        if arg.begins_with("prefix="): out=arg.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.touch="touch" in options
    c=g.lens
    h=g.hero
    b=g.book
    if "key" in options: await close_up()
    else:
        g.play()
        g.film.skip()
        b.water=true
        b.gates=[0,2,0]
        b.delivered=true
        g.sync()
        step(4.61)
        g.ui.visible=false
        var spots=g.town.landmarks.duplicate()
        spots.quay=g.land.at(3.67,19.03)
        spots.pond=g.land.at(-14.03,6.96)
        spots.turn=g.land.at(-1.62,5.1)
        spots.hill=g.land.at(4.04,-10.51)
        spots.shade=g.land.at(-10.66,2.91)
        spots.water=g.land.at(-16.42,-2.)
        spots.roof=g.land.at(-5.37,-5.42)
        spots.roof.y=g.nav.rooftop(Vector3(-5.37,18.,-5.42))
        for name in spots:
            if not (name in options or "all" in options): continue
            var p=spots[name]
            if name!="roof" and not g.nav.navigable(p,.22): p=g.nav.snap(p)
            var n=8 if not "four" in options else 4
            print(name," ",p)
            for i in n:
                if "choose" in options and not (str(i) in options): continue
                var angle=i*TAU/n
                h.warp(p,angle+PI+.17)
                c.snap_angle(angle,.234)
                c.pursuit(.0)
                step(.44)
                await git(name+str(i))
    g.sound.stop_all()
    print(shown," views")
    await create_timer(.185).timeout
    quit()
