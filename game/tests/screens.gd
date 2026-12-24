extends SceneTree
## All menu and optional journal states run on the same renderer.
const Game=preload("res://main.gd")
var g
var args
var n=0
func _initialize():
    call_deferred("load_world")
func spend(t):
    for i in ceili(t/.05): g.advance(.05)
func snap(label):
    if not args.is_empty() and not args.has(label): return
    spend(.37)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/page-"+label+".png")
    print("screen ",label," ",g.mode," ",g.modal," ",g.ui.available().size()," actions")
    n+=1
func panel(label):
    g.panel(label)
    await snap(label)
    g.panel("")
func load_world():
    args=OS.get_cmdline_user_args()
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    spend(1.18)
    g.prefs.large=true
    await panel("help")
    await panel("options")
    await panel("reset")
    g.play()
    g.back()
    spend(4.11)
    await panel("map")
    await panel("pause")
    var b=g.book
    b.water=true
    b.delivered=true
    b.gates=[0,2,0]
    b.milled=true
    for j in 3:
        b.shake(j)
        b.gather(2*j)
        b.gather(2*j+1)
    b.add(0)
    b.add(0)
    b.add(0)
    g.sync()
    spend(1.01)
    g.hands.press(KEY_B)
    await snap("ledger")
    g.hands.invoke("page@1")
    await snap("trial")
    g.hands.invoke("try@22")
    g.hands.invoke("compare")
    await snap("best")
    g.hands.invoke("try@43")
    await snap("impossible")
    g.hands.invoke("page@2")
    await snap("missing")
    b.views=[0,1,2]
    await snap("album")
    g.hands.invoke("card@1")
    await snap("postcard")
    g.back()
    if g.modal!="ledger" or g.page!=2: printerr("bad return")
    g.hands.invoke("page@0")
    b.letters=[0,1,2,3,4]
    await snap("letters")
    g.hands.invoke("read@0")
    await snap("mail")
    g.back()
    g.back()
    if g.modal!="": printerr("bad letters")
    b.pack()
    b.bake(2)
    b.set_out()
    for j in 3: b.sell(j)
    b.earned=10
    b.trade(1)
    b.mend()
    b.rang=true
    b.home=true
    b.tender=11
    g.sync()
    spend(1.)
    await panel("finish")
    await panel("sleep")
    g.panel("map")
    await snap("map2")
    g.panel("")
    g.hero.warp(g.land.at(-8.31,21.08),.24)
    g.lens.snap_angle(3.23,.27,4.13)
    g.lens.pursuit(.0)
    g.hands.garden()
    var yard=g.yard
    for row in [[0,-8.42,22.86,.0],[2,-6.89,22.16,0.],[1,-9.72,22.8,0.],[4,-5.25,23.28,.26],[3,-10.91,22.65,.0],[5,-9.2,21.34,.16]]:
        yard.select(row[0])
        yard.aim=g.land.at(row[1],row[2])
        yard.angle=row[3]
        spend(.78)
        await snap("garden"+str(row[0]))
        g.hands.plant()
    g.back()
    spend(1.)
    g.quest.interact("gift0")
    spend(1.31)
    await snap("sit")
    g.back()
    g.hero.warp(g.land.at(-5.36,22.11),.24)
    spend(.66)
    g.touch=true
    await snap("touch")
    g.hands.garden()
    spend(.91)
    await snap("touchbuild")
    g.back()
    g.hands.photo()
    spend(.69)
    await snap("photo")
    g.back()
    g.hands.invoke("sleep")
    g.hands.invoke("start_day")
    spend(2.3)
    await snap("next")
    g.sound.stop_all()
    await create_timer(.17).timeout
    print("done ",n)
    quit()
