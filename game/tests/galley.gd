extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
const Traveler=preload("res://actors/traveler.gd")
const Lens=preload("res://world/lens.gd")
const Kitchen=preload("res://systems/kitchen.gd")
const Bakery=preload("res://systems/bakery.gd")
func _initialize():
    call_deferred("shoot")
func snap(name):
    for _x in 2: await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+name+".png")
func shoot():
    var land=Land.new()
    var town=Town.new()
    var nav=Paths.new()
    var mover=Traveler.new()
    var lens=Lens.new()
    var galley=Kitchen.new()
    var book=Bakery.new()
    root.add_child(land)
    land.add_child(town)
    land.setup()
    town.setup(land)
    nav.setup(town)
    mover.setup(town,land,nav)
    lens.setup(land,mover,nav)
    root.msaa_3d=Viewport.MSAA_2X
    book.delivered=true
    book.milled=true
    book.picked=[true,true,true]
    galley.setup(town,mover,book)
    mover.warp(land.at(-6.62,-.77),.085)
    mover.focus=Vector3(-6.44,3.6,.35)
    mover.body.hat_angle=-.267
    galley.prep_camera(lens,0.)
    for i in 9: mover.tick(.043,Vector2.ZERO,0.)
    await snap("prepare")
    for k in [0,1,0,1]:
        galley.mixing(k)
        for i in 11:
            mover.tick(.032,Vector2.ZERO,0.)
            galley.tick(.032)
        if k==1: await snap("tray"+str(book.tray.size()))
    book.pack()
    galley.refresh()
    galley.give_tray()
    mover.warp(land.at(-5.88,1.24),-.55)
    mover.focus=Vector3.ZERO
    mover.body.hat_angle=.0
    lens.staging(mover.body.position+Vector3(-1.76,1.51,1.94),mover.body.position+Vector3.UP*1.,46.,0.)
    for _j in 16: mover.tick(.034,Vector2.ZERO,0.)
    await snap("ready")
    galley.open_oven()
    galley.bake_camera(lens,0.)
    for j in 100:
        galley.heating(.033,j<29)
        galley.tick(.033)
    await snap("bake")
    galley.finish_bake()
    book.set_out()
    galley.refresh()
    mover.body.carry_object()
    var people=load("res://actors/crowd.gd").new()
    people.setup(town,nav,mover,book)
    mover.warp(land.at(-2.86,-1.016),1.98)
    mover.focus=people.eye("pu")
    for _j in 25:
        people.tick(.053,mover.body.position)
        galley.tick(.053)
        mover.tick(.041,Vector2.ZERO,0.)
    galley.counter_camera(lens,0.)
    await snap("stand")
    for j in 4:
        var who=people.order_key()
        print(who," arrived ",people.can_serve()," at ",people.where(who).position," serving ",book.name_of(book.order()))
        if who!="pu": await snap("stand"+who)
        var good=book.order()
        var k=-1
        for selection in book.remaining_slots():
            if book.tray[selection]==good: k=selection
        book.sell(k)
        people.collect(who,good,galley.bread_slots[k].global_position)
        galley.refresh()
        for jx in 46:
            mover.focus=people.eye(who) if jx<12 or book.phase==book.CLOSED else people.eye(people.order_key())
            people.tick(.041,mover.body.position)
            mover.tick(.041,Vector2.ZERO,0.)
            galley.tick(.041)
            if jx==12 and j==1: await snap("sold")
    quit()
