extends SceneTree
## Low and high eye lines through a workbench during free exploration.
const Game=preload("res://main.gd")
var g
var args=[]
var no_pixels=true
var prefix="stall"
var checked=0
var bad=0
var sources={}
var lost=0
func _initialize():call_deferred("run")
func check(ok,hint):
    checked+=1
    if ok:return
    bad+=1
    if bad<=5:print("FAIL ",hint)
func capture(label):
    if no_pixels:return
    if label not in args and "all" not in args:return
    for i in 2:await process_frame
    await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+label+".png")==OK,"capture "+label)
func inspect(key,obj):
    var materials={}
    var centers={}
    var hull=AABB()
    var to_local=obj.global_transform.affine_inverse()
    var n=0
    for m in obj.find_children("*","GeometryInstance3D",true,false):
        if m is MeshInstance3D and String(m.name).begins_with("Small"):continue
        var mat=m.material_override
        var t=mat.shader.resource_path.get_file().get_basename() if mat is ShaderMaterial else m.get_class()
        if t in ["plaster","soft_plaster"]:t+=str(mat.get_shader_parameter("kind"))
        var key_m=t if m.is_visible_in_tree() else "("+t+")"
        materials[key_m]=materials.get(key_m,0)+1
        if not centers.has(t):centers[t]=[]
        if mat not in centers[t]:centers[t].append(mat)
        if not m.is_visible_in_tree():continue
        hull=hull.merge((to_local*m.global_transform)*m.get_aabb())
        if m is MeshInstance3D:n+=m.mesh.get_faces().size()/3
    for k in centers:centers[k]=centers[k].size()
    print("STRUCT ",key," ",materials," unique ",centers," ",hull," tris ",n)
func settle(obj,key,dist,pitch,side=.0,r=4.31):
    var origin=obj.to_global(Vector3(side,.0,dist))
    var goal=g.land.at(origin.x,origin.z)
    if not g.nav.navigable(goal):goal=g.nav.snap(goal)
    check(g.nav.navigable(goal),key+" actor in unwalkable place")
    g.hero.warp(goal,obj.global_rotation.y+PI)
    g.hero.body.tick(.037,.0)
    var aim=obj.global_position-goal
    g.lens.snap_angle(atan2(aim.x,aim.z),pitch,r)
    RenderingServer.global_shader_parameter_set("girl_position",goal)
    if g.soft:RenderingServer.global_shader_parameter_set("feet",goal)
    g.lens.pursuit(.0)
    for i in 12:g.lens.tick(.042)
    g.town.kit.distance_models(g.lens.cam.position,g.prefs.quality)
    g.town.read_signs(g.lens.cam.position,goal,.0)
    g.crowd.draw_crowd(g.lens)
    g.fizz.art.set_air(.0)
    g.contacts.tick(g)
    var title=key+("low" if pitch<.0 else "high" if pitch>.43 else "mid")
    if pitch<.0 and "diag" in args:
        print("AT ",title," actor ",goal," legal ",g.nav.navigable(goal)," camera ",g.lens.cam.position," cut ",g.lens.aperture)
        inspect(key,obj)
        if g.contacts.batch:
            var body=g.hero.body
            var b=body.global_transform*body.bone("FootR")
            var heel=b*g.contacts.PLANT.HEEL
            var toe=b*g.contacts.PLANT.BALL
            print("SOLE ",key," ",heel.y-g.land.floor_y(heel.x,heel.z)," ",toe.y-g.land.floor_y(toe.x,toe.z)," draws ",g.contacts.next)
    var sys=g.lens.counters[key]
    if pitch<.0:check(sys.level==1.,"obstruction remains "+title)
    if key=="bread" and pitch>.6:check(sys.level==.0,"table missing at raised eye")
    check_coats(sys,title)
    await capture(title)
func run():
    args=OS.get_cmdline_user_args()
    for opt in args:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    no_pixels=DisplayServer.get_name()=="headless"
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.preview_quality=0 if "low" in args else 1 if "normal" in args else 2
    root.add_child(g)
    await g.booted
    g.play()
    g.film.skip()
    for j in 6:g.advance(.034)
    g.ui.hide()
    g.hero.body.carry_object()
    g.crowd.people.tao.actor.hide()
    g.crowd.people.lin.actor.hide()
    sources={"brass":[g.smith.root,1.621],"lemon":[g.fizz.art.root,1.421],"theatre":[g.lantern.art.root,1.674],"petal":[g.town.florist,2.31],"bread":[g.town.table,1.288]}
    for key in sources:
        var s=sources[key]
        for angle in [-.166,.227,.61]:
            await settle(s[0],key,s[1],angle)
    if "sweep" in args:
        for key in sources:measure(key,sources[key][0])
    await cycle()
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    print("Workbenches ",checked," checks ",bad," errors")
    quit(1 if bad else 0)

func check_coats(state,where):
    for mat in state.surfaces:
        var value=mat.get_shader_parameter("counter_cut")
        check(value!=null and is_equal_approx(value,state.strength),where+" uniform")
    for pair in state.labels:
        check(is_equal_approx(pair[0].modulate.a,(1.-state.strength)*pair[1]),where+" text")
        check(is_equal_approx(pair[0].outline_modulate.a,(1.-state.strength)*pair[2]),where+" text edge")
    for m in state.pigments:
        check(state.pigments[m].shader==m.shader,where+" switch")
        var v=m.get_shader_parameter("counter_cut")
        check(v==null or v<.0,where+" shared material")
func cycle():
    var was=g.prefs.quality
    var dt=1./(10. if "slow" in args else 58.)
    var source=g.town.table
    var test=g.lens.counters.bread
    var eye=source.to_global(Vector3(.0,.497,-1.67))
    var goal=source.to_global(Vector3(.0,.0,1.41))
    for quality in [0,1,2,0,was]:
        g.prefs.quality=quality
        g.apply_prefs()
        for key in sources:
            var prop=sources[key][0]
            var s=g.lens.counters[key]
            var from=prop.to_global(Vector3(.0,.866,-1.3))
            var at=prop.to_global(Vector3(.0,.0,2.811))
            s.frame(from,at,false,true,dt)
            var n=0
            while n*dt<.36:
                var prev=s.level
                s.frame(from,at,true,false,dt)
                check(s.level>=prev and s.level<=prev+dt/.129+.0001,key+" fade out")
                n+=1
            check(s.strength==1.,key+" same level for all fittings")
            g.galley.refresh()
            check_coats(s,key+" entries")
            s.frame(from,at,false,true,dt)
            check_coats(s,key+" interact")
            check(s.strength==.0,key+" switched to staged")
            s.frame(from,at,true,true,dt)
            n=0
            while n*dt<.43:
                var prev=s.level
                s.frame(prop.to_global(Vector3(.0,2.161,5.37)),at,true,false,dt)
                check(s.level<=prev and s.level>=prev-dt/.235-.0001,key+" restore")
                n+=1
            check(s.strength==.0,key+" restored on approach")
    test.frame(eye,goal,true,true,dt)
    for i in 3:
        g.galley.refresh()
        for prop in g.galley.ingredients+[g.galley.pan]:
            for p in prop.find_children("*","MeshInstance3D",true,false):
                check(p.material_override in test.surfaces,"refilled trays")
    test.frame(eye,goal,false,false,dt)
    check_coats(test,"table")
func measure(key,obj):
    var screen=g.lens.counters[key]
    var shell=TriangleMesh.new()
    var faces=PackedVector3Array()
    g.fizz.art.root.show()
    g.fizz.art.face.show()
    g.fizz.art.hanging.show()
    g.fizz.art.small.show()
    var kit=g.town.kit
    kit.distance_models(obj.global_position,g.prefs.quality)
    for m in obj.find_children("*","MeshInstance3D",true,false):
        if not m.is_visible_in_tree() or String(m.name).begins_with("Small"):continue
        var pose=screen.local*m.global_transform
        faces.append_array(pose*m.mesh.get_faces())
    shell.create_from_faces(faces)
    var miss=[]
    var blocks=0
    var extra=0
    var points=0
    var across=[.0,-.914,.871,-1.226,1.392]
    var distances=[sources[key][1],sources[key][1]+1.22]
    if "around" in args:
        across=[.0,-.512,.613,-1.721,1.59]
        distances=[-.191,-1.127,-2.21,.947,1.733]
    for dist in distances:
        for side in across:
            var origin=obj.to_global(Vector3(side,.0,dist))
            var pos=g.land.at(origin.x,origin.z)
            if not g.nav.navigable(pos):continue
            if absf(g.land.floor_y(pos.x,pos.z)-obj.global_position.y)>1.16:continue
            g.hero.warp(pos,obj.global_rotation.y+PI)
            for pitch in [-.169,.046,.263,.584,.82]:
                for j in 44:
                    var angle=(j-22)*TAU/44.+obj.global_rotation.y
                    g.lens.snap_angle(angle,pitch,4.37)
                    g.lens.pursuit(.0)
                    var current=screen.blocked
                    var from=screen.local*g.lens.cam.global_position
                    var end=screen.local*pos
                    var touched=false
                    var hit
                    for v in [1.445,1.216,1.046]:
                        hit=shell.intersect_segment(from,end+Vector3.UP*v)
                        if hit:
                            touched=true
                            break
                    if touched:
                        blocks+=1
                        if not current:
                            if miss.size()<8:miss.append(hit.position)
                            lost+=1
                        check(current,key+" line of sight")
                    elif current:extra+=1
                    points+=1
                    # Each sampled point starts outside the hysteresis band.
                    screen.blocked=false
    print("CAM ",key," ",points," case ",blocks," intersections ",extra," edge ",miss)
