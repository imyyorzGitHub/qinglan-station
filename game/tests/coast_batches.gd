extends SceneTree
## Quantify how many placements share a submission, then compare the
## world-space pose of every lamp, rock, pole and fence in the two builds.
const World=preload("res://world/land.gd")
const Village=preload("res://world/town.gd")
var checks=0
var bad=0
var groups=[]
var places=[]
var visual=false
func check(ok,msg):
    checks+=1
    if not ok:
        if bad<6:printerr("FAIL ",msg)
        bad+=1
func _initialize():
    call_deferred("run")
func survey(soft):
    var land=World.new()
    var town=Village.new()
    root.add_child(land)
    land.add_child(town)
    land.setup()
    var kit=town.kit
    kit.software=soft
    town.setup(land,true,0)
    var lookup={}
    for key in ["Rock0","Rock1","Rock2","Rock3","Streetlight","Fence","Post"]:
        for rec in kit.parts[key]:lookup[rec[1]]=key+"."+rec[0]
    var counts={}
    var table={}
    for p in town.find_children("*","GeometryInstance3D",true,false):
        var multi=p is MultiMeshInstance3D
        if not multi and not p is MeshInstance3D:continue
        if multi and not p.multimesh:continue
        var mesh=p.multimesh.mesh if multi else p.mesh
        if not (mesh in lookup):continue
        var name=lookup[mesh]
        var batch=1
        if multi:batch=p.multimesh.instance_count
        if not table.has(name):table[name]=[]
        counts[name]=counts.get(name,0)+1
        for i in batch:
            var pose=p.global_transform*p.multimesh.get_instance_transform(i) if visual and multi else p.global_transform
            table[name].append(pose)
    groups.append(counts)
    places.append(table)
    if visual:
        land.hide()
        await process_frame
        await RenderingServer.frame_post_draw
    land.free()
func run():
    visual=DisplayServer.get_name()!="headless"
    await survey(false)
    await survey(true)
    var before=0
    var after=0
    var count=0
    check(groups[1].size()==groups[0].size(),"same families")
    for name in groups[0]:
        before+=groups[0][name]
        after+=groups[1].get(name,0)
        var stock=places[0][name]
        var low=places[1].get(name,[])
        count+=stock.size()
        check(low.size()==stock.size(),"instance count "+name)
        if not visual:continue
        for pose in stock:
            var found=-1
            for i in low.size():
                if low[i].origin.distance_squared_to(pose.origin)<.0000001 and pose.basis.is_equal_approx(low[i].basis):
                    found=i
                    break
            check(found>=0,"transform "+name+" "+str(pose.origin))
            if found>=0:low.remove_at(found)
    check(count>450,"missing fixtures")
    check(after<before*.56,"fixed mesh budget")
    print("Coast ",count," placements • ",before," -> ",after," shared groups • ",checks," checks ",bad," failures")
    await create_timer(.32).timeout
    quit(1 if bad else 0)
