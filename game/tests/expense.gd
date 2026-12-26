extends SceneTree
## Relative costs of a fixed view, without input or simulation jitter.
## Isolate one group at a time. Warm up draw lists before each sample.
const Game=preload("res://main.gd")
const TAGS=["meadow","land","trees","town","people","glass","decor","misc"]
const SPLIT={
    "meadow":0,"soft_meadow":0,
    "ground":1,"soft_ground":1,"sea":1,"soft_sea":1,"archipelago":1,"shoreline":1,
    "canopy":2,"grove":2,"maple":2,"boxwood":2,
    "plaster":3,"soft_plaster":3,"facade":3,
    "figure":4,"outline":4,"sketch":4,"iris":4,"skin":4,"stitch":4,"speech":4,
    "umber":5,"lens":5,"halation":5,"breath":5,
    "imari":6,"loft":6,"lamp":6,"paneglass":6,"dyer":6,"pastry":6}
var g
var cam
var flags=[]
var counts={}
var keep={}
var minimum=1.0
var length=12
var cycles=1
var scene="street"
var plain
var invisible
var old
var mask
var sky
var samples={}
var shift=0
var sets=[]
var split_parts={}
var screen=""
var parts={}
var roles={}
var survey={}
var planes
func visible_bounds(item):
    var box=item.global_transform*item.get_aabb()
    var center=box.get_center()
    var d2=cam.global_position.distance_squared_to(center)
    if item.visibility_range_end>0. and d2>pow(item.visibility_range_end+item.visibility_range_end_margin,2):return false
    if item.visibility_range_begin>0. and d2<pow(item.visibility_range_begin-item.visibility_range_begin_margin,2):return false
    if item.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:return false
    for p in planes:
        if p.distance_to(center)>.5*p.normal.abs().dot(box.size):return false
    return true
func _initialize():call_deferred("run")
func start():
    flags=OS.get_cmdline_user_args()
    for flag in flags:
        if flag.begins_with("n="):length=int(flag.substr(2))
        if flag.begins_with("passes="):cycles=int(flag.substr(7))
        if flag.begins_with("scene="):scene=flag.substr(6)
        if flag.begins_with("shift="):shift=int(flag.substr(6))
        if flag.begins_with("sets="):sets=Array(flag.substr(5).split(","))
        if flag.begins_with("save="):screen=flag.substr(5)
    if "still" in flags:Engine.time_scale=.0000001
    g=Game.new()
    g.benchmark=true
    g.test_mode=true
    g.no_input=true
    g.preview_quality=1 if "normal" in flags else 2 if "high" in flags else 0
    root.add_child(g)
    await g.booted
    Engine.max_fps=0
    await process_frame
    cam=g.lens.cam
    if scene!="title":g.play()
    if scene not in ["title","intro"]:
        g.film.skip()
        if scene!="street":
            var pose={"shop":[-4.9,5.4,.03,.223,4.28],"orchard":[-17.16,2.63,-.14,.23,4.73],
                "hill":[7.01,-13.71,PI,.42,6.19],"sea":[3.21,30.54,PI,.31,4.28]}[scene]
            g.hero.warp(g.land.at(pose[0],pose[1]),pose[2])
            g.lens.snap_angle(pose[2],pose[3],pose[4])
            g.lens.pursuit(.0)
    for i in 12:g.advance(.067)
    g.fade=.0
    g.banner_time=.0
    g.ui.queue_redraw()
    for i in 4:await process_frame
    minimum=root.scaling_3d_scale
    print("SCENE ",scene," size ",root.size," scale ",minimum," MSAA ",root.msaa_3d," renderer ",RenderingServer.get_video_adapter_name())
    old=g.land.outside.environment
    mask=cam.cull_mask
    sky=cam.environment
    invisible=Environment.new()
    invisible.background_mode=Environment.BG_COLOR
    invisible.background_color=Color("447397")
    plain=StandardMaterial3D.new()
    plain.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    plain.vertex_color_use_as_albedo=true
    var materials={}
    planes=cam.get_frustum()
    for item in g.find_children("*","GeometryInstance3D",true,false):
        if not item.is_visible_in_tree() or (item.layers & mask)==0:continue
        var mat=item.material_override
        if not mat and item is MeshInstance3D and item.mesh and item.mesh.get_surface_count()>0:mat=item.get_active_material(0)
        if not mat and item is MultiMeshInstance3D and item.multimesh and item.multimesh.mesh:mat=item.multimesh.mesh.surface_get_material(0)
        var label=mat.shader.resource_path.get_file().get_basename() if mat is ShaderMaterial and mat.shader else "built_in"
        var idx=SPLIT.get(label,TAGS.find("misc"))
        if label in ["plaster","soft_plaster"]:
            var kind=mat.get_shader_parameter("kind")
            if kind in [7,14,3,5]:idx=2
            split_parts[kind]=split_parts.get(kind,0)+1
        if item is MeshInstance3D and (item.skin or item.skeleton!=NodePath("..") and item.skeleton!=NodePath("")):idx=4
        if not parts.has(label):parts[label]=[]
        parts[label].append(item)
        if "groups" in flags and visible_bounds(item):
            var actual=label
            if idx in [2,3] and label in ["plaster","soft_plaster"]:actual+="_"+str(mat.get_shader_parameter("kind"))
            if not survey.has(actual):survey[actual]={}
            var key=String(item.get_parent().name).get_slice("@",0)
            if key=="":key=String(item.name).get_slice("@",0)
            if key=="":key=String(item.get_parent().get_parent().name)
            survey[actual][key]=survey[actual].get(key,0)+1
        keep[item]=[item.layers,item.material_override]
        item.layers=1<<(idx+2)
        roles[item]=item.layers
        counts[idx]=counts.get(idx,0)+1
        if not materials.has(idx):materials[idx]={}
        materials[idx][label]=materials[idx].get(label,0)+1
    if survey:
        for key in survey:
            print("ON ",key," ",survey[key])
    print("KINDS ",split_parts)
    for j in TAGS.size():
        print("LAYER ",TAGS[j],": ",counts.get(j,0)," ",materials.get(j,{}))
    for i in 6:await process_frame
func draw_layer(label):
    var match_id=TAGS.find(label)
    cam.cull_mask=mask
    if match_id!=-1:cam.cull_mask=1<<(match_id+2)
    elif label in ["window","ui","sky"]:cam.cull_mask=0
    cam.environment=invisible if label not in ["sky","town+sky","all","small","headless"] else sky
    g.ui.visible=label in ["ui","all","small","flat"]
    root.scaling_3d_scale=minimum*.621 if label=="small" else minimum
    if label.begins_with("no-"):
        var index=TAGS.find(label.substr(3))
        assert(index>=0,label)
        cam.cull_mask=mask & ~(1<<(index+2))
        cam.environment=sky
        g.ui.visible=true
    if label.begins_with("bare-"):
        var index=TAGS.find(label.substr(5))
        assert(index>=0,label)
        cam.cull_mask=1<<(index+2)
    if label in parts.keys():
        for m in parts[label]:
            if is_instance_valid(m):m.layers=1<<18
        cam.environment=sky
        g.ui.visible=true
        cam.cull_mask=mask&~(1<<18)
    var testing=label.begins_with("bare-") or label.begins_with("flat-") or label=="flat"
    if testing:
        var msk=cam.cull_mask
        if label.begins_with("flat-"):
            var index=TAGS.find(label.substr(5))
            assert(index>=0,label)
            msk=1<<(index+2)
            cam.environment=sky
            g.ui.visible=true
        for m in keep:
            if is_instance_valid(m) and (m.layers&msk)!=0:m.material_override=plain
    for i in 4:await process_frame
    var results=[]
    for i in length:
        var t=Time.get_ticks_usec()
        await process_frame
        results.append((Time.get_ticks_usec()-t)*.001)
    var n=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
    var tr=root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
    var size=results.size()
    results.sort()
    var mean=results.reduce(func(a,b):return a+b,.0)/size
    print("LAP %s %-10s %6.1f ms %5.1f/%5.1f/%5.1f  %4d calls  %7d triangles"%[scene,label,mean,results[size/10],results[size/2],results[9*size/10],n,tr])
    if not samples.has(label):samples[label]=[]
    samples[label].append(mean)
    if screen!="" and not samples.has(label+"-still"):
        samples[label+"-still"]=true
        await RenderingServer.frame_post_draw
        var path="res://../build/"+screen+"-"+scene+"-"+label+".png"
        assert(root.get_texture().get_image().save_png(path)==OK)
    if label in parts.keys():
        for m in parts[label]:
            if is_instance_valid(m):m.layers=roles[m]
    if testing:
        for m in keep:
            if is_instance_valid(m):m.material_override=keep[m][1]
func run():
    await start()
    var options=["all","ui","window","sky"]+TAGS+["town+sky","small","flat","all"]
    if "quick" in flags:options=["all","window","town","people","flat","all"]
    if sets:options=sets
    for j in cycles:
        for k in options.size():
            var test=options[posmod(k+shift,options.size())]
            await draw_layer(test)
        options.reverse()
    for item in keep:
        if is_instance_valid(item):item.layers=keep[item][0]
    cam.cull_mask=mask
    cam.environment=sky
    root.scaling_3d_scale=minimum
    g.ui.show()
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit()
