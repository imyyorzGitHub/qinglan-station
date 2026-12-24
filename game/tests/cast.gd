extends SceneTree
const Actor=preload("res://actors/performer.gd")
func _initialize():
    call_deferred("shoot")
func shoot():
    var stage=Node3D.new()
    root.add_child(stage)
    var cam=Camera3D.new()
    stage.add_child(cam)
    var bg=Environment.new()
    bg.background_mode=Environment.BG_COLOR
    bg.background_color=Color("e5e7c2")
    cam.environment=bg
    root.msaa_3d=Viewport.MSAA_4X
    var actors=[]
    for k in 7:
        var name=["gu","su","lin","man","lan","tao","pu"][k]
        var height=[1.17,1.016,.997,1.,1.145,1.121,.85][k]
        var x=(k-3)*.758
        var actor=Actor.new()
        stage.add_child(actor)
        actor.dress(load("res://assets/actors/"+name+".glb"),true,k+.24)
        actor.position=Vector3(x,0,.023*pow(abs(x),2.))
        actor.rotation.y=-x*.132
        actor.scale=Vector3.ONE*height
        actor.target=Vector3(0,1.36,4.)
        for i in 20: actor.tick(.034,0.)
        actors.append(actor)
    cam.fov=23.3
    for key in ["townsfolk","right","left","backrow","walkers"]:
        var target=Vector3(0,.947,0)
        var from=target+Vector3(0.,.29,5.97)
        if key=="backrow": from.z=-5.94
        if key=="left" or key=="right":
            target=Vector3(-1.15 if key=="left" else 1.15,1.24,.01)
            from=target+Vector3(0.,.17,3.47)
        if key=="walkers":
            for c in actors:
                for index in 20: c.tick(.036,1.4)
        cam.position=from
        cam.look_at(target)
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png("res://../build/"+key+".png")
    quit()
