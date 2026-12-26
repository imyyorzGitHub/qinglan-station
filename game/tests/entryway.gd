extends "res://tests/porch.gd"
## Inspect the corner of the first playable frame. In the fixed view
## through the porch, nearby details should not veil the distant tiles.

func paint(mesh,idx):
    var m=mesh.material_override
    if not m:
        if mesh is MeshInstance3D:m=mesh.get_active_material(idx)
        else:m=mesh.multimesh.mesh.surface_get_material(idx)
    if not m:return "-"
    if m is ShaderMaterial:
        var value=m.get_shader_parameter("kind")
        return m.shader.resource_path.get_file()+":"+str(value)
    return m.get_class()

func probe():
    var cam=g.lens.cam
    var eye=cam.global_position
    var ray=cam.project_ray_normal(root.get_visible_rect().size*Vector2(.898,.096))
    var end=eye+ray*5.4
    print("LOOK ",eye," ",end)
    for kind in ["MeshInstance3D","MultiMeshInstance3D"]:
        for child in g.find_children("*",kind,true,false):
            if not child.visible or not child.is_visible_in_tree():continue
            var box=child.global_transform*child.get_aabb()
            if box.intersects_segment(eye,end)==null:continue
            if kind=="MultiMeshInstance3D":
                var mult=child.multimesh
                if not mult or not mult.mesh:continue
                for i in mult.instance_count:
                    var transform=child.global_transform*mult.get_instance_transform(i)
                    if (transform*mult.mesh.get_aabb()).intersects_segment(eye,end)!=null:
                        print("MULTI ",child.get_path()," ",i," ",paint(child,0)," ",transform.origin)
                continue
            if not child.mesh:continue
            var v=child.global_transform
            if absf(v.basis.determinant())<.000001:continue
            var t=v.affine_inverse()
            var inside=child.get_aabb().intersects_segment(t*eye,t*end)
            if inside==null:continue
            var pos=v*inside
            print("CLOSE ",child.get_path()," ",paint(child,0)," ",pos," ",eye.distance_to(pos))
            if v.basis.determinant()>.00001:
                var faces=child.mesh.get_faces()
                var closest=5.4
                var from=t*eye
                var to=t*end
                for i in range(0,faces.size(),3):
                    var hit=Geometry3D.segment_intersects_triangle(from,to,faces[i],faces[i+1],faces[i+2])
                    if hit!=null:closest=minf(closest,eye.distance_to(v*hit))
                if closest<5.4:print("  HIT ",child.name," ",closest," ",eye+ray*closest)

func check_lane():
    if DisplayServer.get_name()=="headless":return
    await process_frame
    await RenderingServer.frame_post_draw
    # This strip of the pale road stays clear of the girl and the gull.
    # A pole across the lower right corner leaves a dark bar here.
    var picture=root.get_texture().get_image()
    var w=picture.get_width()
    var height=picture.get_height()
    var blocked=0
    var count=0
    for y in range(int(height*.426),int(height*.617)):
        for col in range(int(w*.696),int(w*.74)):
            count+=1
            if picture.get_pixel(col,y).get_luminance()<.26:blocked+=1
    var ratio=float(blocked)/maxi(1,count)
    print("Dark fraction on the pale road ",ratio)
    check(ratio<.24,"streetlights fade per instance")

func run():
    flags=OS.get_cmdline_user_args()
    prefix="entry"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.saving_disabled=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    x=g.hero.body
    f=g.film
    p=f.porch
    spend(.38)
    g.play()
    f.skip()
    spend(1.41)
    check(g.mode=="field" and g.book.introduced,"on the path")
    if "probe" in flags:probe()
    await shot("path")
    if "veil" in flags:await check_lane()
    var q=g.whistler
    var callsign=g.pets.leaves
    var last=""
    var largest=.0
    var gutter=2.
    var jump=.0
    var gaze=.0
    var layers=0
    var origin=q.bird.position
    for j in ceili(6.84/step):
        var v=q.bird.position
        g.advance(step)
        var k=q.bird
        var height=k.position.y-g.land.floor_y(k.position.x,k.position.z)
        largest=maxf(largest,k.position.distance_to(v)/step)
        if q.hop_age<.0:continue
        jump=maxf(jump,height)
        if q.onlooker>.72:gaze+=step
        if callsign.breeze.turning>.724:
            var cam=g.lens.cam
            var gap=cam.unproject_position(k.position+Vector3.UP*.156)-cam.unproject_position(g.pets.cat.position+Vector3.UP*.216)
            gutter=minf(gutter,absf(gap.x)/root.get_visible_rect().size.y)
            layers+=1
        var label=str(roundi(q.hop_age*10))
        if label!=last and int(label)<22:
            if "detail" in flags:print("hop ",label," ",q.hop_age," ",k.position," ",callsign.streak)
            await shot("hop"+label)
            last=label
    print("Gull rises %.3f m, %.2f m/s, looks for %.3f s, spacing %.3f frame heights"%[jump,largest,gaze,gutter])
    check(jump>.235 and jump<.34,"bird hops")
    check(largest<4.9 and gaze>.63,"follows kitten")
    check(layers>2 and gutter>.075,"clear outlines")
    check(q.bird.position.distance_to(origin)>.91 and q.stage=="wait","stays close")
    g.sound.stop_all()
    print("Entry ",calls," checks, ",bad," failed")
    quit(1 if bad else 0)
