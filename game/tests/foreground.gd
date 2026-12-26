extends SceneTree
## A very near shoulder may fill the screen without actually crossing
## the centre ray. Above the same actors there is room to look down.
const Game=preload("res://main.gd")
var n=0
var bad=0
func _initialize():call_deferred("run")
func check(ok,message):
    n+=1
    if ok:return
    if bad<12:printerr("FAIL foreground ",message)
    bad+=1
func run():
    var g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    var mob=g.crowd
    var eye=g.lens.cam
    var centre=g.hero.body.position+Vector3.UP*1.035
    var forward=Vector3.BACK
    for step in 11:
        var q=step*TAU/11.
        var side=Vector3.RIGHT.rotated(Vector3.UP,q)
        var back=forward.rotated(Vector3.UP,q)
        for steep in [.127,.412]:
            var dir=back*cos(steep)+Vector3.UP*sin(steep)
            eye.position=centre+dir*4.
            eye.look_at(centre)
            for point in [[.47,.763,false],[.62,1.414,true],[1.653,.2,false],[2.18,.911,true],[4.83,.0,true]]:
                for p in mob.people.values():
                    var v=p.actor
                    v.show()
                    var at=eye.position-dir*point[0]+side*point[1]
                    # For blockers require the lens to cut the body,
                    # even with the shorter resident on rising terrain.
                    if point[2]:at.y=centre.y-1.035
                    else:at.y-=1.082
                    v.position=at
                mob.draw_crowd(g.lens)
                for p in mob.people.values():
                    var v=p.actor
                    check(v.get_child(0).visible==point[2],p.name+" "+str(steep)+" "+str(point))
                    check(v.item_spot.visible==v.get_child(0).visible,p.name+" carried object")
    var bell=g.town.bell
    var at=bell.global_position-Vector3.UP*.387
    eye.position=at+Vector3.BACK*1.407
    g.lens.shot_at=at-Vector3.BACK*2.39
    g.town.clear_bell(g.lens)
    check(not bell.visible,"behind eaves")
    g.lens.shot_at=at+Vector3.RIGHT*2.
    g.town.clear_bell(g.lens)
    check(bell.visible,"along street")
    g.lens.staging(at+Vector3.RIGHT*.58,at,49.,.0)
    g.town.clear_bell(g.lens)
    check(bell.visible,"insert")
    print("Foreground ",n," checks, ",bad," failures")
    g.sound.stop_all()
    await create_timer(.156).timeout
    quit(1 if bad else 0)
