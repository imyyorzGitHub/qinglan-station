extends RefCounted
## Only used by the balancing study. Measure the imported, skinned cloth
## in the coordinates of the moving pan. Testing the forearm or the chest
## joint alone misses the puffed sleeves, brass buttons and scarf tails.
const EDGE=Vector3(.491,.03128,.284)
const CENTRE=Vector3(.0,.02777,.0)
var names=[]
var skin_ids=PackedInt32Array()
var binds:Array[Transform3D]=[]
var palette:Array[Transform3D]=[]
var points=PackedVector3Array()
var offsets=PackedInt32Array()
var bones=PackedInt32Array()
var weights=PackedFloat32Array()
var least=INF
var side=""
var samples=0
var touches=0

func fit(actor):
    var sk=actor.sk
    for node in sk.find_children("*","MeshInstance3D",true,false):
        var skin=node.skin
        if not skin or node.name.begins_with("Shadow"):continue
        var base=binds.size()
        for i in skin.get_bind_count():
            var bone=skin.get_bind_bone(i)
            if bone<0:bone=sk.find_bone(skin.get_bind_name(i))
            names.append(String(sk.get_bone_name(bone)))
            skin_ids.append(bone)
            binds.append(skin.get_bind_pose(i))
        for part in node.mesh.get_surface_count():
            var source=node.mesh.surface_get_arrays(part)
            var coords=source[Mesh.ARRAY_VERTEX]
            var map=source[Mesh.ARRAY_BONES]
            var force=source[Mesh.ARRAY_WEIGHTS]
            if map==null:continue
            var count=int(map.size()/coords.size())
            for j in coords.size():
                var p=coords[j]
                if p.y<.317 or p.y>1.211 or p.z<-.07:continue
                var first=j*count
                var joint=names[base+map[first]].trim_suffix("L").trim_suffix("R")
                if joint not in ["Scarf","Chest","Spine","Arm","Drape","Trail","Strings","Thigh","PleatSide","Pouch","Pelvis"]:continue
                offsets.append(bones.size())
                points.append(p)
                for k in count:
                    var i=first+k
                    if force[i]<.00001:continue
                    bones.append(base+map[i])
                    weights.append(force[i])
    offsets.append(bones.size())
    palette.resize(binds.size())

func read(actor):
    var pan=actor.carry.global_transform.affine_inverse()*actor.global_transform
    for i in binds.size():
        palette[i]=pan*actor.sk.get_bone_global_pose(skin_ids[i])*binds[i]
    var scale=actor.carry.scale.x
    samples+=1
    for i in points.size():
        var vertex=Vector3.ZERO
        for j in range(offsets[i],offsets[i+1]):
            vertex+=(palette[bones[j]]*points[i])*weights[j]
        var outside=(vertex-CENTRE).abs()-EDGE
        var gap=maxf(maxf(outside.x,outside.y),outside.z)*scale
        if gap<.0:touches+=1
        if gap<least:
            least=gap
            side=names[bones[offsets[i]]]
