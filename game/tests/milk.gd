extends "res://tests/curios.gd"
const Cycle=preload("res://actors/basket_cycle.gd")
const Rider=preload("res://actors/pedaller.gd")
var bicycle=Cycle.new()
var rider=Rider.new()
var angle=.0
var road=Vector3.ZERO
var location=Vector3.ZERO
func see(id,cam,aim,fov=39.6):
    if not ("all" in flags or id in flags):return
    if headless:return
    g.lens.staging(location+cam,location+aim,fov,.0)
    g.lens.tick(.05)
    g.town.kit.distance_models(g.lens.cam.position,g.prefs.quality)
    g.fade=.0
    g.ui.hide()
    await snap(id)
func view_bike():
    await see("ride",Vector3(-2.11,1.36,2.251),Vector3(.0,.887,.0))
    await see("wheels",Vector3(-2.914,.83,.113),Vector3(.0,.88,.0))
    await see("fork",Vector3(.637,1.54,2.839),Vector3(.0,.854,.0))
    await see("bag",Vector3(-.349,1.187,1.631),Vector3(.0,.719,.725),43.6)
    await see("back",Vector3(.956,1.31,-2.78),Vector3(.0,.897,.0))
    await see("step",Vector3(1.69,.527,.196),Vector3(.0,.347,-.016),32.4)
    await see("grip",Vector3(-.94,1.286,.731),Vector3(-.035,.986,.246),34.824)
    await see("cam",Vector3(.154,1.961,-4.043),Vector3(.0,1.01,.0),51.84)
func setting():
    await enter({})
    a.leave()
    if "emblem" in flags:b.emblem=[[0,0,5,0,256,256]]
    if "apron" in flags:b.clothes=1
    if "sailor" in flags:b.clothes=2
    g.sync()
    road=g.land.at(-1.831,4.132)
    g.hero.warp(road,.0)
    g.crowd.stand_back=true
    for v in g.crowd.people.values():v.actor.visible=false
    g.pets.cat.hide()
    bicycle.setup(g)
    bicycle.frame.show()
    var body=g.hero.body
    if "pu" in flags:
        body.hide()
        body=g.crowd.where("pu")
    bicycle.height=body.scale.x
    rider.board(body,bicycle)
    for j in 4:bicycle.sack(j,1+(j%2))
    location=road
    g.ui.hide()
func run():
    flags=OS.get_cmdline_user_args()
    headless=DisplayServer.get_name()=="headless"
    prefix="almond"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    await setting()
    bicycle.pose(location,.0,.0,.0,.0,.0,Rider.READY,1.)
    rider.body.hide()
    await see("empty",Vector3(-1.536,1.02,1.086),Vector3(.0,.504,.0),45.72)
    rider.body.show()
    print("Scale ",bicycle.height)
    for j in 56:
        var k=float(j)/55.
        bicycle.pose(location,.0,.0,.0,.0,.0,Rider.READY,1.-smoothstep(.38,.72,k))
        rider.step(.028,.0,.0,k,smoothstep(.761,1.,k))
        if j in [0,15,24,31,41,45,55]:
            await see("mount"+str(j),Vector3(2.126,1.09,1.974),Vector3(.0,.836,.0))
            await see("mountB"+str(j),Vector3(.73,1.33,-2.794),Vector3(.0,.886,.0))
    print("Mount ",rider.foot_error," ",rider.hand_error)
    rider.foot_error=.0
    rider.hand_error=.0
    for i in 3:
        var phase=Rider.READY
        var turn=[.0,.226,-.389][i]
        var lean=[.0,.183,-.247][i]
        var y=0
        var worst=.0
        for j in 88:
            phase+=TAU/88.
            bicycle.pose(location,.0,.0,lean,turn,j*.063,phase)
            rider.step(.013,.922,.89)
            if rider.hand_error>worst:
                worst=rider.hand_error
                y=j
            if i==0 and j==10:await view_bike()
            if j in [24,49,64,77]:
                await see("knees%d_%d"%[i,j],Vector3(-2.879,1.168,.156),Vector3(.0,.868,.0))
                await see("arms%d_%d"%[i,j],Vector3(.451,1.918,2.697),Vector3(.0,.93,.036))
            if not headless and j==37:await see("follow"+str(i),Vector3(.0,2.494,-3.874),Vector3(.0,1.119,.0),51.66)
        print("RIDE ",i,"   feet ",rider.foot_error,"   grip ",rider.hand_error," at ",y,"   knee ",rad_to_deg(rider.max_knee))
        check(rider.foot_error<.009 and rider.hand_error<.012,"grip "+str(i))
    rider.step_off()
    bicycle.unload()
    g.sound.stop_all()
    # Give the dummy mixer a chance to release the last Vorbis packets.
    await create_timer(.111).timeout
    print("CYCLE ",count," passed ",errors," failed")
    quit(1 if errors else 0)
