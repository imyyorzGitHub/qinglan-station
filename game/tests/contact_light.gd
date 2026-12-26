extends SceneTree
## Exercise the real skeletal poses, not a stand-in for their feet.
const Game=preload("res://main.gd")
var g
var args
var no_pixels=false
var prefix="contact"
var count=0
var fail=0
var peak=0
func _initialize():call_deferred("run")
func check(ok,note):
    count+=1
    if ok:return
    fail+=1
    if fail<5:print("FAIL ",note)
func eyes(at,angle):
    var cam=g.lens.cam
    cam.fov=39.
    cam.near=.03
    cam.global_position=at+angle
    cam.look_at(at)
    g.town.kit.distance_models(cam.global_position,g.prefs.quality)
    g.town.read_signs(cam.global_position,at,.0)
func capture(label):
    if no_pixels:return
    var pool=g.contacts.pool
    if not ("all" in args or label in args):return
    for show in [false,true]:
        pool.visible=show
        for i in 2:await process_frame
        await RenderingServer.frame_post_draw
        var path="res://../build/%s-%s-%s.png"%[prefix,label,"on" if show else "off"]
        check(root.get_texture().get_image().save_png(path)==OK,path)
func verify_feet(actor):
    var pool=g.contacts
    var n=0
    while n<pool.next and not pool.samples[n][6]:n+=1
    check(n+4<=pool.next,"two marks per boot")
    for which in ["FootR","FootL"]:
        var pose=actor.global_transform*actor.bone(which)
        var a=pose*pool.PLANT.HEEL
        var b=pose*pool.PLANT.BALL
        for t in [.076,.936]:
            if n>=pool.next:return
            var target=pool.samples[n][0]
            check(target.distance_to(a.lerp(b,t))<.0001,"heel or toe skipped "+which)
            check(pool.samples[n][5]>.03,"missing sole")
            n+=1
func verify_batch():
    var pool=g.contacts
    check(pool.next<pool.CAPACITY and pool.next==pool.samples.size(),"overflow")
    check(pool.batch.visible_instance_count==pool.next,"stale pool")
    peak=maxi(peak,pool.next)
    for pt in pool.samples:
        check(pt[0].is_finite() and pt[1].is_normalized() and pt[5]<=.75 and pt[5]>.001,"invalid dab")
func run():
    args=OS.get_cmdline_user_args()
    for f in args:
        if f.begins_with("prefix="):prefix=f.substr(7)
    no_pixels=DisplayServer.get_name()=="headless"
    Engine.time_scale=.000001
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.preview_quality=0 if "low" in args else 1 if "normal" in args else 2
    root.add_child(g)
    await g.booted
    await process_frame
    if not g.contacts.batch:g.contacts.setup(g.town)
    var pool=g.contacts
    pool.trace=true
    for j in 19:g.advance(.04)
    g.ui.hide()
    pool.tick(g)
    verify_batch()
    check(pool.next>=8,"title full")
    await capture("title")
    var cat=g.pets.cat
    eyes(cat.to_global(Vector3(.0,.196,.038)),cat.global_basis*Vector3(-.615,.461,.921))
    pool.tick(g)
    verify_batch()
    await capture("cat")
    eyes(g.crowd.people.lin.actor.position+Vector3.UP*.41,Vector3(.716,.292,1.59))
    pool.tick(g)
    verify_batch()
    await capture("gran")
    g.play()
    g.film.skip()
    var actor=g.hero.body
    actor.carry_object()
    for outfit in ["man","apron","sailor"]:
        actor.change(load("res://assets/actors/"+outfit+".glb"))
        var step=1./(10. if "slow" in args else 35.)
        g.hero.warp(g.land.at(-.617,3.11),.0)
        for j in int(1.51/step):
            if j==int(.73/step):g.hero.jump()
            g.hero.tick(step,Vector2(.0,1.),.0,true)
            RenderingServer.global_shader_parameter_set("girl_position",actor.global_position)
            eyes(actor.global_position+Vector3.UP*.281,Vector3(1.52,.431,.379))
            pool.tick(g)
            verify_batch()
            verify_feet(actor)
            if j==int(.5/step) and outfit=="man":await capture("stride")
            if j==int(.954/step) and outfit=="apron":await capture("jump")
    for bank in [[3.226,32.611,"quay"],[5.433,-11.62,"meadow"],[-7.812,1.25,"hearth"]]:
        g.hero.warp(g.land.at(bank[0],bank[1]),.658)
        for j in 16:g.hero.tick(.039,Vector2.ZERO,.0)
        RenderingServer.global_shader_parameter_set("girl_position",actor.global_position)
        eyes(actor.global_position+Vector3.UP*.445,Vector3(-1.215,.635,1.815) if bank[2]=="quay" else Vector3(1.725,.522,1.246))
        pool.tick(g)
        verify_batch()
        verify_feet(actor)
        if bank[2]=="quay":
            var kit=g.town.kit
            check(kit.jetty_skin.mesh==kit.scenery.Jetty,"missing planks")
        await capture(bank[2])
    pool.on=false
    pool.tick(g)
    check(not pool.pool.visible and pool.batch.visible_instance_count==0,"still drawn while disabled")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    print("CONTACTS ",count," checks ",fail," errors max ",peak)
    quit(1 if fail else 0)
