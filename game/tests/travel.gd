extends SceneTree
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
const Traveler=preload("res://actors/traveler.gd")
func _initialize():
    call_deferred("run")
func run():
    var land=Land.new()
    var town=Town.new()
    var nav=Paths.new()
    var pilot=Traveler.new()
    root.add_child(land)
    land.add_child(town)
    land.setup(false)
    town.setup(land,false)
    nav.setup(town)
    pilot.setup(town,land,nav,false)
    var all=town.landmarks
    var miss=0
    var success=0
    var retries=0
    var t=Time.get_ticks_msec()
    var list=Array(OS.get_cmdline_user_args())
    for k in all:
        if list and k!=list[0]: continue
        for q in all:
            if q==k or (list.size()>1 and q!=list[1]): continue
            pilot.warp(all[k])
            pilot.go(all[q])
            var path=pilot.route.duplicate()
            var count=0
            while pilot.moving_to and count<840:
                pilot.tick(.0325,Vector2.ZERO,0.)
                count+=1
            if pilot.body.position.distance_to(all[q])>.32 or pilot.invalid or not pilot.arrived:
                miss+=1
                if miss<10:
                    print(k," -> ",q," stopped at ",pilot.body.position," versus ",all[q]," cursor ",pilot.cursor," tick ",count)
                    if list.size()>1: print(path)
            else: success+=1
            if pilot.retries>0: retries+=1
    print("Time ",Time.get_ticks_msec()-t,"ms. Reached ",success,", missed ",miss,", retried ",retries)
    land.free()
    quit(0 if miss==0 else 1)
