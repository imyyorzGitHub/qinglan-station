extends SceneTree
## Check what reached Godot, not just what left Blender. Without COLOR.a
## the pastries lose their glaze and all flags become rigid.
const REQUIRED={
    "props/things":{"Pie_Furnish":4,"Roll_Furnish":4,"Saltbread_Furnish":4,"Parasol_Cloth":2},
    "town/landmarks":{"Ferry_Cloth":2,"Jetty_Cloth":2},
    "town/village":{"Awning_Cloth":6,"Bakery_Leaves":2},
    "props/festoons":{"Blind1_Cloth":6,"Blind2_Cloth":6,"Blind3_Cloth":6,"Blind4_Cloth":6},
    "nature/companions":{"Wheat_Marmalade":2,"Kitten_Marmalade":3,"Buckwheat_Marmalade":1},
    "town/attic":{"Loft_Cloth":3},
    "town/kite":{"Kite_Cloth":3},
    "props/airmail":{"Seabloom_Cloth":2}
}
var checked=0
var bad=0
func inspect(path,targets):
    var scene=load("res://assets/"+path+".glb").instantiate()
    for tag in targets:
        var child=scene.find_child(tag,true,false)
        var marks={}
        if child!=null:
            var tint=child.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
            if tint:
                for c in tint: marks[roundi(c.a*255.)]=true
        checked+=1
        if marks.size()<targets[tag]:
            print("FAIL ",path," ",tag," ",marks.keys().slice(0,10)," expected ",targets[tag])
            bad+=1
    scene.free()
func _initialize():
    for key in REQUIRED:
        inspect(key,REQUIRED[key])
    for actor in ["man","apron","sailor","pu","su","tao","gu","lin","lan"]:
        inspect("actors/"+actor,{"Portrait":8,"Hair":12,"Costume":20})
    print("Vertex masks ",checked," checks, ",bad," failed")
    quit(1 if bad else 0)
