extends SceneTree
## Bake five orthographic views of each tree from its real materials. Used
## only beyond the individual branches. Run with a GL display, not headless.
const Kit=preload("res://world/kit.gd")
const Trees=preload("res://world/woodland.gd")
const Models=preload("res://assets/nature/orchard.glb")
var kit=Kit.new()
var stage=SubViewport.new()
var lens=Camera3D.new()
var atlas:Image
const W=Trees.W
const PATH="res://assets/nature/leaflight.field"
func _initialize():
    call_deferred("start")
func start():
    if DisplayServer.get_name()=="headless":
        push_error("A GL display is needed to bake the distant trees")
        quit(1)
        return
    kit.using_soft=true
    kit.read(Models)
    stage.size=Vector2i(W,W)
    stage.own_world_3d=true
    stage.transparent_bg=true
    stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    stage.mesh_lod_threshold=.08
    stage.msaa_3d=Viewport.MSAA_DISABLED
    root.add_child(stage)
    stage.add_child(lens)
    lens.projection=Camera3D.PROJECTION_ORTHOGONAL
    lens.near=.05
    lens.far=18.
    lens.make_current()
    RenderingServer.global_shader_parameter_set("day_phase",Vector3.ZERO)
    RenderingServer.global_shader_parameter_set("wind_power",.0)
    RenderingServer.global_shader_parameter_set("girl_position",Vector3(-91.,-81.,-53.))
    RenderingServer.global_shader_parameter_set("sun_v",Vector3(-.68,.932,.58).normalized())
    atlas=Image.create(W*5,W*Trees.SET.size(),false,Image.FORMAT_RGBA8)
    for i in Trees.SET.size():
        var key=Trees.SET[i]
        var tree=kit.make(key,stage)
        var edge=Trees.SIZE[i]
        var center=Vector3.UP*Trees.MID[i]
        var bounds=AABB()
        for child in tree.get_children():
            bounds=bounds.merge(child.transform*child.get_aabb())
            child.visibility_range_end=0.
        print(key," ",bounds," frame ",edge," at ",center.y)
        lens.size=edge
        for side in 5:
            var axis=Vector3.BACK.rotated(Vector3.UP,side*PI*.5) if side<4 else Vector3.UP
            var top=Vector3.UP if side<4 else Vector3.FORWARD
            lens.look_at_from_position(center+axis*6.18,center,top)
            for j in 2: await process_frame
            await RenderingServer.frame_post_draw
            var sample=stage.get_texture().get_image()
            if sample.get_format()!=Image.FORMAT_RGBA8: sample.convert(Image.FORMAT_RGBA8)
            atlas.blit_rect(sample,Rect2i(0,0,W,W),Vector2i(W*side,W*i))
        tree.free()
    atlas.fix_alpha_edges()
    var packed=atlas.get_data().compress(FileAccess.COMPRESSION_ZSTD)
    var test="test" in OS.get_cmdline_user_args()
    var f=FileAccess.open("res://../build/leaflight.field" if test else PATH,FileAccess.WRITE)
    f.store_buffer(packed)
    f.close()
    print("Woodland ",packed.size()," bytes")
    atlas.save_png("res://../build/leaflight.png")
    quit()
