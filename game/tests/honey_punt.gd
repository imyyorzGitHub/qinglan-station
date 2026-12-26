extends "res://tests/sight.gd"
const Boat=preload("res://actors/marigold.gd")
var actor=Boat.new()
func close_up():
    g.play()
    g.film.skip()
    g.ui.visible=false
    g.state("fountain")
    var s=g.fizz
    g.hero.body.hide()
    actor.open(s.art,[-1,-1,-1,-1])
    for i in 15:
        actor.update(.05)
        g.advance(.05)
    print("locations ",actor.point(Boat.pot(0)),actor.point(Boat.cap(0)),actor.point(Boat.cap(5)))
    await git("float")
    if "pour" in options:
        var bench=Boat.Market.new()
        for n in [[0,1],[2,4],[0,-1],[2,0]]:
            bench.choose(n[0],n[1])
            actor.animate(bench)
            for j in 35:
                actor.update(1./30.,n[1])
                if j in [5,11,16,24,32]:
                    await git("f"+str(n[1])+"-"+str(j))
        actor.release()
        return
    actor.settled([0,2,3,-1])
    for j in 30:actor.update(.03,4)
    await git("one")
    actor.settled([0,-1,1,-1])
    for j in 30:actor.update(.03)
    await git("two")
    actor.shot(Vector3(-.918,.933,1.244),Vector3(-1.126,.615,.0),39.3,true)
    await git("face")
    actor.shot(Vector3(1.488,.811,1.889),Vector3(.0,.334,.068),39.3,true)
    await git("port")
    actor.shot(Vector3(.0,1.186,-2.631),Vector3(.0,.412,.029),37.3,true)
    await git("town")
    actor.release()
