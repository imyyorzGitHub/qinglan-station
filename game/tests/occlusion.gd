extends SceneTree
## Transfer the Godot world to the offline ambient-occlusion baker in art/.
## Emit triangles after importing the real glTF files and placing the houses.
const Island=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const PATH="res://../build/"
var land
var town
var tris
var faces={}
var far_only=false
func _initialize():
    call_deferred("run")
func write(mesh,pose):
    var origin=pose.origin
    if not far_only and maxf(absf(origin.x),absf(origin.z))>49.: return
    if not mesh in faces: faces[mesh]=mesh.get_faces()
    var vertices:PackedVector3Array=pose*faces[mesh]
    tris.store_buffer(vertices.to_byte_array())
func scan(node):
    if node==town.sails or node==town.wheel or node==town.ferry or node==town.bell or node in town.boats or node==town.hatch: return
    if node in town.race.blocks or node in town.race.channel.leaves: return
    if node.name in ["Silhouette","Laces","Sling","Drum"]: return
    if node is MeshInstance3D or node is MultiMeshInstance3D:
        var mat=node.material_override
        if not mat or not mat in town.kit.materials.values(): return
        if far_only:
            if mat not in [town.kit.paint("Far"),town.kit.paint("Mountain")]: return
        elif mat in [town.kit.paint("Canopy"),town.kit.paint("Far"),town.kit.paint("Mountain"),town.kit.paint("Woods")]: return
        if node is MultiMeshInstance3D:
            var mm=node.multimesh
            for j in mm.instance_count: write(mm.mesh,node.global_transform*mm.get_instance_transform(j))
        elif node.mesh: write(node.mesh,node.global_transform)
    for child in node.get_children(): scan(child)
func run():
    if "compress" in OS.get_cmdline_user_args() or "sunlight" in OS.get_cmdline_user_args():
        var light=FileAccess.get_file_as_bytes(PATH+"sunlight.raw")
        if light.size()!=1536*960*3:
            quit(1)
            return
        var dest=FileAccess.open("res://assets/nature/sunlight.field",FileAccess.WRITE)
        dest.store_buffer(light.compress(FileAccess.COMPRESSION_ZSTD))
        print("Skylight ",dest.get_position()," bytes")
        dest.close()
        if "sunlight" in OS.get_cmdline_user_args():
            quit()
            return
    if "compress" in OS.get_cmdline_user_args() or "coast" in OS.get_cmdline_user_args():
        var coast=FileAccess.get_file_as_bytes(PATH+"tide.raw")
        if coast.size()!=1536*1536*4:
            quit(1)
            return
        var fout=FileAccess.open("res://assets/nature/tide.field",FileAccess.WRITE)
        fout.store_buffer(coast.compress(FileAccess.COMPRESSION_ZSTD))
        print("Coast ",fout.get_position()," bytes")
        fout.close()
        if "coast" in OS.get_cmdline_user_args():
            quit()
            return
        var data=FileAccess.get_file_as_bytes(PATH+"horizon.raw")
        if data.size()!=2048*2048+1536*1536:
            quit(1)
            return
        var compressed=data.compress(FileAccess.COMPRESSION_ZSTD)
        fout=FileAccess.open("res://assets/nature/horizon.field",FileAccess.WRITE)
        fout.store_buffer(compressed)
        fout.close()
        print("Horizon ",compressed.size()," bytes")
        quit()
        return
    land=Island.new()
    root.add_child(land)
    land.setup()
    town=Town.new()
    land.add_child(town)
    town.setup(land)
    tris=FileAccess.open(PATH+"town.tri",FileAccess.WRITE)
    scan(town)
    print("Static ",tris.get_position()/36," triangles")
    tris.close()
    tris=FileAccess.open(PATH+"floor.tri",FileAccess.WRITE)
    for c in land.get_children():
        if c is MeshInstance3D and c.name.begins_with("Ridge"): write(c.mesh,c.global_transform)
    print("Ground ",tris.get_position()/36," triangles")
    tris.close()
    far_only=true
    tris=FileAccess.open(PATH+"offshore.tri",FileAccess.WRITE)
    scan(town)
    print("Archipelago ",tris.get_position()/36," triangles")
    tris.close()
    quit()
