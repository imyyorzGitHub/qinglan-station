extends SceneTree
const Figure=preload("res://actors/performer.gd")
func _initialize():
    call_deferred("studio")
func studio():
    var stage=Node3D.new()
    root.add_child(stage)
    var h=Figure.new()
    stage.add_child(h)
    h.dress(load("res://assets/actors/man.glb"))
    var cam=Camera3D.new()
    stage.add_child(cam)
    var bg=Environment.new()
    bg.background_mode=Environment.BG_COLOR
    bg.background_color=Color("dbdfbd")
    cam.environment=bg
    root.msaa_3d=Viewport.MSAA_2X
    var boards=["rest","walk","run","jump","pat","hand","wave","carry","cheer","shake","knead","bell"]
    var args=OS.get_cmdline_user_args()
    if args.size()>0: boards=Array(args)
    for kind in boards:
        var speed={"walk":1.45,"run":5.46,"jump":3.4,"carry":2.86}.get(kind,0.)
        h.desired_load=kind in ["carry","hand"]
        h.eye_delay=2.
        for _k in 52: h.tick(.0167,speed)
        h.pose(kind,2.4)
        h.gest_time=.85
        for i in 6:
            var angle=[0.,.47,1.31,1.505,2.96,-.56][i]
            var pivot=Vector3(0,.84,0)
            cam.fov=33.
            cam.position=pivot+Vector3(sin(angle),.08,cos(angle))*3.38
            cam.look_at(pivot)
            h.phase=i/6.
            h.tick(.048,speed,(2-i)*1.31,kind=="jump")
            if DisplayServer.get_name()=="headless":
                for name1 in ["FootL","FootR","HandR","HandL","Hat","Pelvis"]:
                    var pose=h.bone(name1)
                    if not pose.is_finite() or absf(pose.basis.determinant())<.001:
                        printerr("Invalid pose ",kind," ",i," ",name1)
                        quit(1)
                        return
                continue
            await process_frame
            await RenderingServer.frame_post_draw
            var im=root.get_texture().get_image()
            im.save_png("res://../build/"+kind+str(i)+".png")
            if kind in ["run","walk","carry","pat","hand","rest"]: print(kind,i,"\t",h.bone("FootL").origin," ",h.socket("R")," ",h.socket("L"))
    print("MOVEMENT ",boards.size()*6," poses")
    quit()
