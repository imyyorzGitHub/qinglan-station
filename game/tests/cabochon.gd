extends SceneTree
## Study the carved relief and the four stations under real game lighting.
const Box=preload("res://actors/musicbox.gd")
var art=Box.new()
func _initialize():call_deferred("go")
func go():
    var flags=OS.get_cmdline_user_args()
    var prefix="sill/watch"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    var b={"first_bake":[0,1,1,0],"departures":31,"breakfast":[7,[1,2,1,1,1,0]],"cellar":[1,2,3,4,5,6,7],"lantern":8}
    if "empty" in flags:
        b={"first_bake":[0,0,0],"departures":0,"breakfast":[],"cellar":[],"lantern":0}
    art.attach(root)
    art.open(b)
    for rendered in range(19):
        if not ("all" in flags or str(rendered) in flags):continue
        var clock=3.981+rendered*.796
        var night=1. if rendered in [5,10] else .0
        var focus=1. if rendered>=6 else .0
        var bench=1. if rendered in [4,11] else .0
        var yaw=-PI*.5*(rendered%4 if rendered<=5 else (rendered-6)%4)
        var angle=0.
        if rendered==5:
            angle=.26
            yaw=.631
        if rendered==11:
            angle=-.482
            focus=.0
        var porch=.0
        if rendered in [12,13,14,15]:
            focus=.0
            angle=[.0,.14,-.141,.024][rendered-12]
            yaw=PI*.25+floori(rendered-12)*PI*.5
            porch=1.
            if rendered==15:night=1.
        if rendered>=16:
            focus=.0
            clock=clampf((rendered-16)*13.663,.6,27.76)
            night=1.
        art.shoot(yaw,angle,focus,bench,.0,porch)
        art.drive(clock,clock,night)
        for j in 2:await process_frame
        await RenderingServer.frame_post_draw
        var pic=root.get_texture().get_image()
        print("Light ",rendered," triangles ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," maps ",root.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))
        var err=pic.save_png("res://../build/"+prefix+str(rendered)+".png")
        if err:quit(1);return
    quit(0)
