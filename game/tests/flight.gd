extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
const Traveler=preload("res://actors/traveler.gd")
const Lens=preload("res://world/lens.gd")
func _initialize():
    call_deferred("soar")
func soar():
    var land=Land.new()
    var town=Town.new()
    var nav=Paths.new()
    var mover=Traveler.new()
    var lens=Lens.new()
    root.add_child(land)
    land.add_child(town)
    land.setup()
    town.setup(land)
    nav.setup(town)
    mover.setup(town,land,nav)
    lens.setup(land,mover,nav)
    root.msaa_3d=Viewport.MSAA_2X
    var friends=load("res://actors/wildlife.gd").new()
    var book=load("res://systems/bakery.gd").new()
    var oven=load("res://systems/kitchen.gd").new()
    var life=load("res://world/life.gd").new()
    friends.setup(town,mover,nav,book)
    book.delivered=true
    oven.setup(town,mover,book)
    life.setup(town,mover,book,lens,friends,oven)
    for args in [[.53,-14.59,0.,4.41,1.],[-24.36,-1.82,.68,3.74,1.03],[22.78,18.65,1.71,3.92,1.]]:
        var i=0
        mover.warp(land.at(args[0],args[1]),args[2])
        lens.snap_angle(args[2]+PI,.33,args[3])
        lens.pursuit(0.)
        life.route(nav.route(mover.body.position,town.landmarks.home))
        mover.jump()
        while i<155:
            mover.tick(1./60.,Vector2(0.,-1.) if i>84 else Vector2.ZERO,args[2]+PI,false,true)
            town.tick(1./60.)
            if i==82: lens.goal_yaw=args[2]+.74
            lens.tick(1./60.)
            friends.tick(1./60.,lens.cam.position)
            life.tick(1./60.,lens.cam.position)
            if i in [0,67,120]:
                print(args," ",mover.body.position," glide=",mover.glide, " hand=",mover.body.socket("L"))
                await process_frame
                await RenderingServer.frame_post_draw
                root.get_texture().get_image().save_png("res://../build/soar"+str(int(args[0]))+"_"+str(i)+".png")
            i+=1
    quit()
