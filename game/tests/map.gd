extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
func _initialize():
    var land=Land.new()
    var town=Town.new()
    var routes=Paths.new()
    root.add_child(land)
    land.add_child(town)
    land.setup(false)
    town.setup(land,false)
    var t=Time.get_ticks_msec()
    routes.setup(town)
    print("Navigation bake ",Time.get_ticks_msec()-t," ms")
    var all=town.landmarks
    var errors=0
    for key in all:
        var target=all[key]
        var path=routes.route(all.home,target)
        print(key, " ",target," ",routes.navigable(target)," ",path.size()," ",path[-1].distance_to(target) if path.size()>0 else -1.)
        if not path.size(): errors+=1
    var miss=0
    for first in all.values():
        for last in all.values():
            if first!=last and routes.route(first,last).is_empty(): miss+=1
    print("Unreachable pairs = ",miss)
    land.free()
    quit(0 if miss==0 else 1)
