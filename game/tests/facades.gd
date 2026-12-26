extends SceneTree
## Compare the three actual mesh tiers with the same camera and sun.
const Kit=preload("res://world/kit.gd")
var kit=Kit.new()
var stage
var cam
var flags
var out="walls"
var bad=0
func _initialize(): call_deferred("run")
func verify(ok,text):
    if not ok:
        printerr("FAIL ",text)
        bad+=1
func run():
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="): out=opt.substr(7)
    stage=Node3D.new()
    root.add_child(stage)
    kit.software=true
    kit.detail=0
    kit.landscape(preload("res://assets/town/distance.glb"))
    kit.read(preload("res://assets/town/village.glb"))
    kit.read(preload("res://assets/town/landmarks.glb"))
    kit.lighting(true)
    cam=Camera3D.new()
    stage.add_child(cam)
    var bg=Environment.new()
    bg.background_mode=Environment.BG_COLOR
    bg.background_color=Color("cfe7ed")
    cam.environment=bg
    root.msaa_3d=Viewport.MSAA_DISABLED
    RenderingServer.global_shader_parameter_set("sun_v",Vector3(-.48,.77,.51).normalized())
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    var faces=0
    for key in ["Coral","Blue","Rose","Fern","Mill","Bakery"]:
        var obj=kit.make(key,stage)
        var group=kit.large_models[-1]
        var far=group[1]
        kit.distance_models(Vector3(1.,1.2,15.),0)
        verify(kit.roofs.parts.has(key),"missing "+key)
        verify(far.visible and far.material_override==kit.roofs.mat,"paint "+key)
        var mesh=far.mesh
        var count=mesh.surface_get_array_index_len(0)/3
        verify(count>64 and count<485,"budget "+key)
        var c=mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
        var dark=0
        for v in c:
            if v.a<.1: dark+=1
        verify(dark>0 and dark<c.size(),"mask "+key)
        var trim=kit.roofs.entries[-1][6]
        verify(not trim.visible,"far trim "+key)
        faces+=count
        if DisplayServer.get_name()!="headless" and ("all" in flags or key in flags):
            var center=Vector3(.0,3.12,.0)
            var dist=15.
            if key=="Bakery": dist=17.2
            elif key in ["Rose","Fern"]: center.y=2.44
            for i in range(6):
                if not "allviews" in flags and not str(i) in flags and i>0: continue
                var az=[-.461,1.17,2.94,-1.861,.53,-.219][i]
                var y=[.164,.071,.311,-.071,1.15,.21][i]
                var name=out+"-"+key+str(i)
                cam.fov=34.
                cam.position=center+Vector3(sin(az)*cos(y),sin(y),cos(az)*cos(y))*dist
                cam.look_at(center)
                RenderingServer.global_shader_parameter_set("day_phase",Vector3(1.,1.,1.) if i==5 else Vector3.ZERO)
                for label in (["", "relief","mid","full"] if "compare" in flags else [""]):
                    if label=="":
                        kit.roofs.enabled=true
                        kit.roofs.prior=-1
                        kit.distance_models(cam.position,0)
                    elif label=="relief":
                        kit.distance_models(cam.position*.37,0)
                    elif label=="mid":
                        kit.roofs.enabled=false
                        kit.roofs.prior=-1
                        kit.distance_models(cam.position,0)
                    else:
                        far.visible=false
                        for n in group[2]: n.visible=true
                    await process_frame
                    await RenderingServer.frame_post_draw
                    root.get_texture().get_image().save_png("res://../build/"+name+label+".png")
        kit.roofs.enabled=true
        kit.distance_models(Vector3(.0,1.4,5.9),0)
        verify(far.material_override==kit.roofs.mat and trim.visible,"near "+key)
        kit.distance_models(Vector3(2.,1.5,53.3),0)
        verify(far.material_override==kit.roofs.mat and far.visible and not trim.visible,"far again "+key)
        kit.lighting(false)
        kit.distance_models(Vector3(2.,1.5,12.6),2)
        verify(not far.visible,"hardware "+key)
        kit.lighting(true)
        obj.hide()
    var works=["Wheel","Sluice","Chute","Elbow","Shoal0","Shoal1","Shoal2","Shoal3","Windmill"]
    var parent=Node3D.new()
    stage.add_child(parent)
    parent.position=Vector3(-21.,4.,-11.)
    for key in works:
        var root_pos=Vector3(5.37,1.74,0.) if key=="Wheel" else Vector3(-18.03,6.29,-18.58)
        var obj=kit.make(key,parent if key=="Wheel" else stage,root_pos)
        var entry=kit.large_models[-1]
        var pivot=entry[0]
        var far=entry[1]
        verify(far.get_parent()==obj and obj.has_node("Sunblock"),"missing distant silhouette "+key)
        if key=="Wheel":
            verify(pivot.distance_to(obj.global_position)<.01,"waterwheel pivot in mill coordinates")
            obj.rotation.x=1.47
        var n=far.mesh.surface_get_array_index_len(0)/3
        verify(n<1200,"budget "+key)
        var shade=obj.get_node("Sunblock")
        verify(shade.mesh==far.mesh and shade.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,"shadow proxy "+key)
        for quality in [0,1,2,0]:
            kit.lighting(quality==0)
            kit.distance_models(pivot+Vector3.BACK*2.6,quality)
            verify(not far.visible and entry[2][0].visible,"close "+key)
            kit.distance_models(pivot+Vector3.BACK*34.,quality)
            verify(far.visible and not entry[2][0].visible,"far "+key)
            verify(far.global_transform.is_equal_approx(shade.global_transform),"moving shadow "+key)
        obj.hide()
    var jetty=kit.make("Jetty",stage,Vector3(3.2,1.,29.56))
    kit.distance_models(Vector3(3.,3.,1.),0)
    verify(kit.jetty_skin.mesh==kit.scenery["Breakwater"],"outer pier")
    kit.distance_models(Vector3(3.,3.,15.),0)
    verify(kit.jetty_skin.mesh==kit.scenery["Jetty"],"pier ropes")
    for level in ["Breakwater","Jetty"]:
        var faces3=kit.scenery[level].get_faces()
        var deck=TriangleMesh.new()
        deck.create_from_faces(faces3)
        for xz in [Vector2(.14,3.14),Vector2(-2.59,5.921),Vector2(2.33,5.88)]:
            var spot=Vector3(xz.x,.0,xz.y)
            var surface=deck.intersect_segment(spot+Vector3.UP*.14,spot-Vector3.UP*.11)
            verify(surface and absf(surface.position.y-.065)<.002,"quay height "+level+" "+str(xz))
    jetty.hide()
    print("Six cottages and ten waterside assemblies, ",faces," cottage triangles, ",bad," failures")
    quit(int(bad>0))
