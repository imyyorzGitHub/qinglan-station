extends SceneTree
## Check actual skinned cloth near the seat for all four guest rigs.
const Actor=preload("res://actors/performer.gd")
const Crew=preload("res://actors/crowd.gd")
const Chair=preload("res://actors/lunch_guest.gd")
var errors=0
func _initialize():
    call_deferred("run")
func posed_vertices(v):
    var collected=PackedVector3Array()
    for item in v.sk.find_children("*","MeshInstance3D",true,false):
        var mesh=item.mesh
        var skin=item.skin
        if not skin:continue
        var palette=[]
        for i in skin.get_bind_count():
            var ix=skin.get_bind_bone(i)
            if ix<0:ix=v.sk.find_bone(skin.get_bind_name(i))
            palette.append(v.sk.get_bone_global_pose(ix)*skin.get_bind_pose(i))
        for i in mesh.get_surface_count():
            var buffers=mesh.surface_get_arrays(i)
            var points=buffers[Mesh.ARRAY_VERTEX]
            var bones=buffers[Mesh.ARRAY_BONES]
            var weight=buffers[Mesh.ARRAY_WEIGHTS]
            if bones==null:continue
            var stride=int(bones.size()/points.size())
            for j in points.size():
                var point=points[j]
                if point.y>.776 or point.y<.343 or absf(point.x)>.207:continue
                var world=Vector3.ZERO
                for r in stride:
                    var offset=j*stride+r
                    if weight[offset]>.0001:
                        world+=(palette[bones[offset]]*point)*weight[offset]
                if world.y<.75:collected.push_back(world)
    return collected
func run():
    for key in Crew.CUSTOMERS:
        var v=Actor.new()
        root.add_child(v)
        v.dress(Crew.FACES[key],true)
        v.scale=Vector3.ONE*Crew.SIZE[key]
        v.seated=true
        v.sit_blend=1.
        for lean in [.0,.46,.61]:
            v.tea_reach=(.16 if key=="pu" else .116)*lean/.61
            v.tea_lean=lean
            for j in 21:v.tick(.0333,.0)
            var u=posed_vertices(v)
            var low=[]
            var peak=.0
            var thigh=.0
            var front=[]
            for p in u:
                if p.z>=.284/v.scale.x and p.y<.752 and absf(p.x)<.146:thigh=maxf(thigh,p.y)
                if absf(p.x)>.172: continue
                if p.z>-.13 and p.z<.161 and p.y>.28:low.append(p.y)
                if p.z>-.17 and p.z<.213 and p.y>.28:front.append(p.y)
                peak=maxf(peak,p.z)
            low.sort()
            front.sort()
            if not low:
                errors+=1
                continue
            var gap=(low[0]-Chair.CONTACT)*v.scale.x
            if gap>.006 or gap<-.022 or thigh>.705:
                printerr("FAIL ",key," chair gap ",gap," knee ",thigh)
                errors+=1
            print("FIT ",key," lean ",lean," min %.4f p10 %.4f min-wide %.4f front %.4f knee %.3f gap %.3f"%[
                low[0],low[mini(10,low.size()-1)],front[0],peak,thigh,gap])
        v.free()
    quit(1 if errors else 0)
