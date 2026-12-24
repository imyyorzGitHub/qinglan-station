extends SceneTree
const Kit=preload("res://world/kit.gd")
func _initialize():
    var kit=Kit.new()
    for item in [preload("res://assets/town/village.glb"),preload("res://assets/town/landmarks.glb"),preload("res://assets/nature/orchard.glb"),preload("res://assets/props/things.glb")]: kit.read(item)
    for key in ["Bakery","Oven","Worktable","Blue","Coral","Mill","Ferry","Bell","Clapper","Lime","Apricot","Oak","Brush","Ridge","Awning","Fence","Streetlight","Wheel","Roll","Pie"]:
        for rec in kit.parts.get(key,[]):
            var m=rec[1]
            var details=m._get_surfaces()[0]
            var log="%s %s %d "%[key,rec[0],m.surface_get_array_index_len(0)/3]
            var d=details.get("lods",[])
            for i in range(0,d.size(),2):
                log+=" %0.4f=%d"%[d[i],d[i+1].size()/6]
            print(log)
    print("shadow atlas ",RenderingServer.has_method("directional_shadow_atlas_set_size"))
    quit()
