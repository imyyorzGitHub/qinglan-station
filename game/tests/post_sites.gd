extends "res://tests/porch.gd"
## Frames at both ends of Pu's daily route. Check that the sill and
## handoff have space for people without a new barrier in the lane.
func run():
    flags=OS.get_cmdline_user_args()
    prefix="villa"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    f.skip()
    g.advance(.042)
    g.ui.hide()
    g.fade=.0
    g.lens.cam.near=.021
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    var post=g.posthouse
    var front=post.front
    p.stage=front.position
    var stage=front.basis.orthonormalized()
    print("Mailbox ",p.stage," landing ",post.depot," Pu ",post.stay)
    check(not g.nav.inside(post.stay.x,post.stay.z,.49),"the postman's place")
    check(not g.nav.inside(post.atop.x+.62,post.atop.z+.86,.51),"signpost arrival")
    check(g.nav.route(g.hero.body.position,post.stay).size()>=2,"find the post")
    await shot("front",stage*Vector3(.181,1.746,10.669),Vector3(.0,2.933,1.379),39.6)
    if "proof" in flags:
        g.book.postmarks=[2,3,4,5]
        if "wing" in flags:g.book.windmarks=[1,2,3,4]
        post.proofs()
        RenderingServer.global_shader_parameter_set("follow_view",.0)
        await shot("proof",stage*Vector3(.031,.061,1.261),front.to_global(Vector3(.0,3.675,2.616))-p.stage,37.512)
        for k in 4:
            await shot("plate"+str(k),stage*Vector3(.031,.061,.521),post.slots[k].global_position-p.stage,38.4)
    await shot("side",stage*Vector3(-5.929,3.311,7.238),Vector3(.0,2.641,1.712),43.1)
    await shot("sort",stage*Vector3(.372,.661,5.251),stage*Vector3(.0,2.211,2.384),42.3)
    await shot("gate",stage*Vector3(-1.891,.317,.796),stage*Vector3(-2.33,2.311,2.912),38.6)
    await shot("world",stage*Vector3(3.734,6.671,11.469),Vector3(.0,2.746,1.377),42.1)
    post.bird.position=post.depot
    post.bird.rotation.y=post.front.rotation.y+.61
    post.bird.show()
    await shot("roost",stage*Vector3(.331,.334,2.713),stage*Vector3(.0,4.461,2.469),35.84)
    await shot("home",stage*Vector3(.631,.044,1.299),stage*Vector3(.0,4.393,2.627),31.73)
    var pu=g.crowd.where("pu")
    pu.position=post.stay
    pu.rotation.y=post.front.rotation.y+.061
    await shot("street",stage*Vector3(-.718,1.274,5.41),post.stay-p.stage+Vector3.UP,36.7)
    await shot("letter",stage*Vector3(-.314,.062,1.817),post.stay-p.stage+Vector3.UP*1.129,38.4)
    await shot("brass",stage*Vector3(-1.197,.527,1.616),stage*Vector3(.0,6.497,1.428),37.2)
    post.reset()
    post.bird.show()
    p.stage=post.atop
    await shot("crown",Vector3(1.309,.367,1.812),Vector3.DOWN*.269,37.)
    await shot("sugar",Vector3(-.684,.061,.693),Vector3.UP*.117,31.)
    await shot("corner",Vector3(2.18,1.272,4.171),Vector3(-.613,-.761,-.116),43.63)
    await shot("corner2",Vector3(-1.18,-.317,3.047),Vector3(.0,-.475,-.116),42.6)
    print("Done")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if bad else 0)
