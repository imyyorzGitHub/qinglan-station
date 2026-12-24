extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
func _initialize(): call_deferred("plan")
func plan():
    var land=Land.new()
    root.add_child(land)
    land.setup(false)
    var town=Town.new()
    land.add_child(town)
    town.setup(land,false)
    var paths=Paths.new()
    paths.setup(town)
    for centre in [Vector2(-22.,3.),Vector2(5.,6.),Vector2(3.,33.)]:
        var anchor=land.at(centre.x,centre.y)
        print("Site plan centred at ",anchor," heights in decimetres, # solid, + path")
        for v in town.obstacles:
            if Vector2(v[0],v[1]).distance_to(centre)<5.23:
                print(" obstacle ",v.slice(0,8))
        for j in range(-16,17):
            var row="%05.2f "%(centre.y+j*.25)
            for k in range(-24,25):
                var p=centre+Vector2(k,j)*.25
                var h=land.floor_y(p.x,p.y)-anchor.y
                var c="+" if land.road(p.x,p.y)>.61 else "."
                if h>.05: c=str(mini(9,roundi(h*10.)))
                if h<-.054: c="-"
                if j==0 and k==0: c="o"
                if paths.inside(p.x,p.y,.277): c="#"
                row+=c
            print(row)
    quit()

