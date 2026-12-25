extends SceneTree
## Recipes are quantised on every drag. A perfectly legal arrangement on the
## table must survive validation after a trip through JSON and back.
const Design=preload("res://systems/posy.gd")
var calls=0
var errors=0
func check(ok,msg):
    calls+=1
    if ok:return
    errors+=1
    if errors<4:printerr("FAIL ",msg)
func _initialize():
    var q=Design.new()
    var rng=RandomNumberGenerator.new()
    rng.seed=84575
    for junk in [null, "wax", [7,[]], [2, [[-1,0,132,12]]], [0,[[1,10,120,-1]]],
        [0,[[1,.3,143,1]]], [0,[[1,20,109,3],[4,15,100,2]]], [0,[[1,23,INF,2]]],
        [0,[[2,-103,38,2]]], [1,[[0,0,144,22,0]]],[0,[[3,3,0,0]]]]:
        check(not Design.valid(junk),junk)
    for i in 250:
        q.setup([])
        for k in 5:
            check(q.set_head(k),"fill")
        check(not q.set_head(1),"capacity")
        for j in 57:
            var p=Vector2(rng.randf_range(-.19,.19),rng.randf_range(-.19,.19)+.096)
            var speed=rng.randi_range(-6,7)
            var n=q.flowers.size()
            var kind=rng.randi_range(0,5)
            match rng.randi_range(0,11):
                0:q.undo()
                1:q.undo(true)
                2:q.rotate(speed)
                3:q.ribbon(speed)
                4:q.remove(q.active)
                5,6:q.nudge(p*.138)
                7,8:q.set_head(kind,p)
                _:
                    if n>0:q.set_head(kind,p,rng.randi_range(0,n-1))
                    else:q.set_head(kind)
            var recipe=q.arrangement()
            check(Design.valid(recipe),recipe)
            check(q.active>=-1 and q.active<q.flowers.size() and (q.active<0)==q.flowers.is_empty(),"selection")
            if j%8==0:
                var wire=JSON.parse_string(JSON.stringify(recipe))
                check(Design.valid(wire),wire)
                var copy=Design.new()
                copy.setup(wire)
                check(copy.arrangement()==recipe,"recover")
    print("Posy ",calls," checks ",errors," failures")
    quit(int(errors!=0))
