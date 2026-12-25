extends SceneTree
## Read the installed town meshes, including the hill trees and the full
## sweep of the mill. No height estimates or continuous mesh raycasts
## are required on the Web build. Run with -- save to update the asset.
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Survey=preload("res://world/roofline.gd")
const Postal=preload("res://actors/letterhouse.gd")
var land
var town
var peak=Survey.new()
var cache={}
var points=0
var ignored=[]
var above=0
var flags=[]
var top={}

func _initialize():call_deferred("run")
func read(mesh,pose,key):
    if not mesh:return
    var p=pose.origin
    if maxf(absf(p.x),absf(p.z))>67.:return
    var bound=pose*mesh.get_aabb()
    if bound.end.y<.461:return
    if not mesh in cache:
        var data=PackedVector3Array()
        for j in mesh.get_surface_count():
            data.append_array(mesh.surface_get_arrays(j)[Mesh.ARRAY_VERTEX])
        cache[mesh]=data
    var vs:PackedVector3Array=pose*cache[mesh]
    var highest=0.
    var place=Vector3.ZERO
    for q in vs:
        if q.y>.283:
            peak.include(q)
            above+=1
            if q.y>highest:
                highest=q.y
                place=q
    points+=vs.size()
    if highest>top.get(key,[.0])[0]:top[key]=[highest,place]
func scan(node:Node):
    if node==town.ferry or node==town.sails:return
    if node is MeshInstance3D or node is MultiMeshInstance3D:
        var key=node.get_parent().get_meta("model",str(node.name))
        if node.material_override in ignored or str(node.name).begins_with("Silhouette"):return
        if node is MultiMeshInstance3D:
            var m=node.multimesh
            if not m or m.instance_count>970:return
            for j in m.instance_count:read(m.mesh,node.global_transform*m.get_instance_transform(j),key)
        else:read(node.mesh,node.global_transform,key)
    for child in node.get_children():scan(child)
func bake():
    land=Land.new()
    root.add_child(land)
    land.setup()
    town=Town.new()
    land.add_child(town)
    town.setup(land)
    var kit=town.kit
    for kind in ["Far","Mountain","Woods","Path","Grass","Glow","Pollen"]:
        if kit.materials.has(kind):ignored.append(kit.materials[kind])
    kit.read(preload("res://assets/props/aviary.glb"))
    var site=town.fronts[4]
    var building=kit.make("Windpost",town,land.at(site[1],site[2],-.038),site[3],site[4])
    var vane=kit.make("Weathercock",building,Vector3(.0,6.429,1.61))
    peak.start()
    for z in range(-123,124):
        for x in range(-123,124):
            var p=land.at(x*peak.SPACING,z*peak.SPACING)
            # Leave room above pedestrians, bicycles, open parasols,
            # the windcar, and the highest movable flower beds.
            if p.y>.07:peak.include(p,3.456)
    scan(town)
    var sweep=town.sails
    var pose=sweep.transform
    for k in 28:
        sweep.transform=pose*Transform3D(Basis(Vector3.BACK,PI*k/56.),Vector3.ZERO)
        for c in sweep.get_children():scan(c)
    for k in 6:
        vane.rotation.y=2.*PI*k/6.
        scan(vane)
    peak.shape()
    var high=.0
    var up=0
    var unsafe=0
    for i in peak.y.size():
        var h=peak.y[i]
        if h>high:
            high=h
            up=i
        if h<peak.raw[i]-.071:unsafe+=1
    print(points," vertices, ",above," above sea, ",cache.size()," layers, peak ",high," m at ",Vector2(up%peak.W-peak.HALF,up/peak.W-peak.HALF)*peak.SPACING," violations ",unsafe)
    for key in top:
        var row=top[key]
        if row[0]>8.72 and "report" in flags:print(key," ",row[0]," ",row[1])
    if high>27. or high<11. or unsafe>0:return false
    print("Saved ",peak.save_map()," bytes")
    return true
func run():
    flags=OS.get_cmdline_user_args()
    if "save" in flags and not bake():
        quit(1)
        return
    var test=Survey.new()
    test.setup()
    for p in [Vector2(.0,.0),Vector2(-27.,14.),Vector2(6.56,-18.89),Vector2(3.,35.),Vector2(-46.,49.),Vector2(8.,57.),Vector2(-10.,-25.)]:
        print(p,"  ",snappedf(test.here(p.x,p.y),.01)," metres")
    var high=.0
    for z in range(-136,137):
        for x in range(-136,137):
            var i=test.index(x,z)
            var dy=test.y[i]
            var d=maxf(absf(test.y[i+1]-dy),absf(test.y[i+test.W]-dy))
            high=maxf(high,d/test.SPACING)
    print("Steepest slope ",high)
    quit(int(high>1.8))
