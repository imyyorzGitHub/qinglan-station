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
    var guests=load("res://actors/crowd.gd").new()
    guests.setup(town,nav,mover,book)
    var yard=load("res://systems/garden.gd").new()
    yard.setup(town,mover,nav,book,lens,life,friends,guests)
    var audio=load("res://systems/soundscape.gd").new()
    root.add_child(audio)
    audio.setup(town,mover)
    audio.start()
    var missed=0
    for p in yard.places:
        mover.warp(town.landmarks.dock)
        mover.go(p)
        var k=0
        while mover.moving_to and k<630:
            mover.tick(.05,Vector2.ZERO,0.)
            k+=1
        var distance=mover.body.position.distance_to(p)
        if distance>.32: missed+=1
        print("Shell ",p," distance ",distance)
    mover.warp(land.at(-8.31,21.08),.24)
    book.home=true
    book.earned=9
    book.tender=17
    var savings=book.yard_funds()
    yard.enter()
    for row in [[0,-8.42,22.86,.0],[2,-7.03,21.87,0.],[1,-9.72,22.8,0.],[4,-3.36,22.38,.26],[3,-10.91,22.65,.0],[5,-9.2,21.34,.16]]:
        yard.select(row[0])
        yard.aim=land.at(row[1],row[2])
        yard.angle=row[3]
        var ok=yard.build()
        print(row," success? ",ok," reason ",yard.message)
        if not ok: missed+=1
    yard.leave()
    if yard.pieces.size()==0:
        quit(1)
        return
    yard.sit(0)
    for i in 69:
        var dt=.038
        mover.body.tick(dt,.0)
        friends.tick(dt,mover.body.position)
        town.tick(dt)
        yard.tick(dt)
        guests.tick(dt,lens.cam.position)
        life.tick(dt,lens.cam.position)
        audio.tick(dt,mover.body.position)
        lens.tick(dt)
    for angle in [.45,-.88,3.4]:
        if DisplayServer.get_name()=="headless": break
        lens.snap_angle(angle,.306,4.3)
        lens.pursuit(.0)
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://../build/patio"+str(int(angle*10.))+".png")
    yard.rise()
    for _j in yard.pieces.size(): yard.remove_piece(0)
    if book.yard_funds()!=savings or not yard.pieces.is_empty(): missed+=1
    print("after refunds ",book.yard_funds()," grid cells ",nav.original.size()," errors ",missed)
    audio.stop_all()
    audio.queue_free()
    land.queue_free()
    await process_frame
    await create_timer(.465).timeout
    quit(0 if missed==0 else 1)
