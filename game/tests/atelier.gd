extends SceneTree
const Palette=preload("res://actors/palette.gd")
func _initialize():
    call_deferred("shoot")
func shoot():
    var stage=Node3D.new()
    root.add_child(stage)
    var hero=load("res://assets/actors/man.glb").instantiate()
    stage.add_child(hero)
    hero.print_tree_pretty()
    var sk=hero.find_child("*Skeleton*",true,false)
    print(sk.get_bone_name(0)," ",sk.transform, " Rest ",sk.get_bone_global_rest(1))
    for b in ["Mouth","Happy"]:
        var idx=sk.find_bone(b)
        sk.set_bone_pose_scale(idx,Vector3(.001,.001,.001))
    Palette.paint_figure(hero,not OS.get_cmdline_user_args().has("flat"))
    var cam=Camera3D.new()
    stage.add_child(cam)
    var bg=Environment.new()
    bg.background_mode=Environment.BG_COLOR
    bg.background_color=Color("e8e2bc")
    cam.environment=bg
    root.msaa_3d=Viewport.MSAA_4X
    for view in [["face",-.61,1.29,1.46,-.064],["side",.62,1.36,1.24,.105],["outfit",.37,.82,3.26,.13],["rear",2.97,.88,2.96,.23],["profile",1.53,.9,2.96,.083],["action",3.56,1.05,4.16,.35]]:
        var pivot=Vector3(0,view[2],0)
        cam.fov=33.
        cam.position=pivot+Vector3(sin(view[1])*cos(view[4]),sin(view[4]),cos(view[1])*cos(view[4]))*view[3]
        cam.look_at(pivot)
        await process_frame
        await RenderingServer.frame_post_draw
        var im=root.get_texture().get_image()
        im.save_png("res://../build/"+view[0]+".png")
    quit()

