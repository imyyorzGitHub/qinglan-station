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
    var friends=load("res://actors/wildlife.gd").new()
    friends.setup(town,mover,nav,book)
    var cat=friends.cat
    friends.waiting=true
    friends.tick(.27,cat.position)
    cat.rotation.y=-.19
    var center=cat.position
    lens.staging(center+Vector3(.49,.49,1.073),center+Vector3.UP*.286,41.,0.)
    await snap("kitty")
    var bearing=2.417
    mover.warp(center-Vector3(-.146,.0,.602).rotated(Vector3.UP,bearing),bearing)
    mover.focus=center+Vector3.UP*.4
    friends.caress()
    mover.body.pose("pat",1.92)
    lens.staging(center+Vector3(-1.87,1.26,-1.56),center+Vector3(-.239,.63,.27),39.4,.0)
    for k in 30:
        friends.tick(.033,center)
        mover.tick(.033,Vector2.ZERO,0.)
        if k%3==0: print(k," hand ",mover.body.socket()," head ",mover.body.to_local(friends.face.global_position)," ext ",mover.body.to_local(friends.face.to_global(Vector3(0.,.093,.043))))
    await snap("stroking")
    lens.staging(center+Vector3(1.78,1.13,2.07),center+Vector3(-.23,.67,.33),38.,.0)
    await snap("caress")
    town.race.restore([0,2,2])
    friends.tick(.05,center)
    lens.staging(Vector3(-19.91,4.31,9.53),Vector3(-16.71,3.12,7.62),44.,0.)
    RenderingServer.global_shader_parameter_set("girl_position",Vector3(-16.71,2.12,7.62))
    await snap("duck")
    quit()
