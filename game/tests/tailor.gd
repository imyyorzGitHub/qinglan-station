extends SceneTree
const Person=preload("res://actors/performer.gd")
func _initialize():
    call_deferred("photos")
func photos():
    var flags=OS.get_cmdline_user_args()
    var parent=Node3D.new()
    root.add_child(parent)
    var h=Person.new()
    parent.add_child(h)
    h.dress(preload("res://assets/actors/man.glb"))
    var lens=Camera3D.new()
    parent.add_child(lens)
    lens.fov=36.
    var bg=Environment.new()
    bg.background_mode=Environment.BG_COLOR
    bg.background_color=Color("e9e2cc")
    lens.environment=bg
    root.msaa_3d=Viewport.MSAA_4X
    var frames=0
    for name in flags:
        h.change(load("res://assets/actors/"+name+".glb"))
        h.hat_angle=-.068
        h.seated=false
        h.flying=.0
        h.gesture=""
        h.wind=.574
        for shot in ["front","left","back","run","side","squat","jump","sit","happy"]:
            var speed=.0
            var air=false
            var view=.48
            var pitch=.138
            var focus=Vector3(.0,.839,.0)
            var distance=2.961
            var steps=30
            match shot:
                "left": view=-1.026
                "back": view=3.56
                "run","side":
                    speed=5.76
                    view=-.769 if shot=="run" else 1.487
                    steps=40 if shot=="run" else 10
                "squat":
                    view=.987
                    h.pose("pat",1.07)
                "jump":
                    view=-.86
                    h.gesture=""
                    h.flying=1.
                    air=true
                "sit":
                    view=.781
                    h.flying=.0
                    h.seated=true
                "happy":
                    h.seated=false
                    h.pose("wave",1.481)
                    focus.y=1.239
                    view=-.22
                    distance=1.59
                    pitch=.062
            for n in steps: h.tick(1./60.,speed,2.94 if air else .0,air)
            lens.position=focus+Vector3(sin(view)*cos(pitch),sin(pitch),cos(view)*cos(pitch))*distance
            lens.look_at(focus)
            await process_frame
            await RenderingServer.frame_post_draw
            root.get_texture().get_image().save_png("res://../build/"+name+"-"+shot+".png")
            frames+=1
    print("PASS garments ",frames)
    quit()
