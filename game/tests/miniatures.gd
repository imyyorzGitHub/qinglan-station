extends "res://tests/speed.gd"
## Compare full props with distant models at the same size and angle.
## The camera also approaches, backs up and crosses the threshold twice.
var bad=0
var checks=0
var seen=[]
var prefix="cast"
func expect(ok,hint):
    checks+=1
    if not ok:
        printerr("FAIL "+hint)
        bad+=1
func snapshot(m,name,vector,lens,size):
    if DisplayServer.get_name()=="headless":return
    var pos=m.pivot.to_global(m.center)
    var cam=g.lens.cam
    cam.position=pos+vector.normalized()*size
    cam.fov=lens
    cam.look_at(pos)
    g.town.kit.distance_models(cam.global_position,level)
    for show in [true,false]:
        m.model.visible=show
        for mesh in m.detailed:mesh.visible=not show
        await process_frame
        await RenderingServer.frame_post_draw
        var label=prefix+"-"+name+("far" if show else "full")
        root.get_texture().get_image().save_png("res://../build/"+label+".png")
func evaluate(m):
    var name=String(m.model.name).trim_prefix("Small")
    if not m.pivot.is_visible_in_tree():return
    if name in seen:return
    seen.append(name)
    var center=m.pivot.to_global(m.center)
    var eye=m.pivot.global_basis*Vector3(.61,.564,1.286)
    if name=="Tram":eye=m.pivot.global_basis*Vector3(.935,.62,1.096)
    if name=="Carp":eye=m.pivot.global_basis*Vector3(1.07,1.01,.739)
    var triangles=0
    for k in m.model.mesh.get_surface_count():
        triangles+=m.model.mesh.surface_get_array_index_len(k)/3
    print(name," ",triangles," triangles • replaces ",m.detailed.size()," surfaces @ ",center)
    expect(triangles<920 and triangles>93 and m.detailed.size()>=1,name+" simple")
    for d in [1.,m.radius+.743,m.radius-.216,m.radius+.49,m.radius-.915]:
        var want=d>m.radius-.4
        m.update(center+eye.normalized()*d,true,0)
        expect(m.model.visible==want,name+" proxy "+str(d))
        for p in m.detailed:expect(p.visible!=want,name+" "+String(p.name))
    if "all" in args or name in args:
        await snapshot(m,name,eye,41.,5.4 if name!="Tram" else 7.2)
        var offset=eye
        if name=="Florist":offset=Vector3(-1.18,1.226,1.41)
        if name=="Soda":offset=Vector3(.651,.764,-1.232)
        await snapshot(m,"path"+name,offset,40.,m.radius)
        if "back" in args:
            var behind=m.pivot.global_basis*Vector3(-.551,.213,-1.45)
            await snapshot(m,"rear"+name,behind,40.,6.45)
    m.update(center,true,0)
    m.live=false
    m.update(center+Vector3.RIGHT*62.,true,0)
    expect(not m.model.visible and m.detailed.all(func(p):return p.visible),name+" restores all")
    m.live=true
func start():
    args=OS.get_cmdline_user_args()
    for d in args:
        if d.begins_with("prefix="):prefix=d.substr(7)
    if "high" in args:level=2
    g=Game.new()
    g.no_input=true
    g.benchmark=true
    g.test_mode=true
    g.preview_quality=level
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    g.ui.hide()
    if "isolated" in args:
        g.town.green.root.hide()
        g.fizz.art.root.visible=true
    g.fade=.0
    for i in 15:g.advance(.066)
    for m in g.town.kit.miniatures:await evaluate(m)
    for key in ["Carp","Soda","Theatre","Bench","Tram","Florist"]:expect(key in seen,"missing "+key)
    print(checks," checks ",bad," failures")
    g.sound.stop_all()
    # Release the game, its viewports and the audio players before the
    # SceneTree quits. A wall timer alone can leave decoding resources
    # alive on a heavily loaded builder.
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if bad else 0)
