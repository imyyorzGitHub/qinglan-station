extends "res://tests/sight.gd"

func scene(tag):
    if tag in options or "all" in options:await git(tag)
func close_up():
    g.play()
    g.film.skip()
    b.delivered=true
    b.twins=true
    b.emblem=[[0,3,5,0,256,256],[11,1,1,0,100,138]]
    b.home=true
    b.rang=true
    b.repaired=true
    b.day=2
    g.sync()
    var f=g.sands.gift
    var house=g.town.bakery.position
    print("House ", house," Pole ",f.rod.global_position," Flag ",f.pair[0].fish.global_position)
    var high=house+Vector3(-.036,4.304,4.319)
    g.ui.visible=false
    h.warp(g.land.at(-1.6,.391),-1.094)
    c.staging(house+Vector3(4.882,1.461,11.117),house+Vector3(1.877,2.493,4.397),47.57,.0)
    step(1.93)
    await scene("front")
    c.staging(high+Vector3(-.314,.566,2.971),high+Vector3.RIGHT*.092,34.65,.0)
    step(.673)
    await scene("perch")
    high+=Vector3.UP*.391
    c.staging(high+Vector3(-.371,.612,2.988),high+Vector3.RIGHT*.128,34.67,.0)
    b.phase=b.OPEN
    g.update_hour()
    step(1.91)
    await scene("raised")
    high-=Vector3.UP*.078
    c.staging(high+Vector3(.841,-.864,2.641),high+Vector3.RIGHT*.119,38.494,.0)
    step(1.31)
    await scene("sky")
    c.staging(house+Vector3(-.977,1.57,12.74),house+Vector3(.687,2.531,4.313),45.37,.0)
    step(.82)
    await scene("shop")
    b.phase=b.WAIT
    g.update_hour()
    for entry in [["palm",.963,3.677,.117],["square",2.185,1.711,.529],["corner",3.356,-.731,.861]]:
        h.warp(g.land.at(entry[1],entry[2]),PI+entry[3])
        c.snap_angle(entry[3],-.026,5.34)
        c.pursuit(.0)
        step(1.33)
        await scene(entry[0])
