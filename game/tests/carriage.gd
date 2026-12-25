extends "res://tests/curios.gd"
const Set=preload("res://actors/dining.gd")
var scene=Set.new()
var people=[]
var line=preload("res://actors/bread_rail.gd").new()
func shuttle():
    line.setup(g,scene,people.duplicate())
    for j in people:
        if j.seat<0 or j.seat>=4:continue
        var meal=2 if j.i%2==0 else 1
        if "tart" in flags:meal=2
        if "bun" in flags:meal=1
        var focus=j.seat
        check(line.start(j,meal),"send one")
        var step_s=1./30.
        var id=str(j.i)
        var seen=0
        var worst=.0
        var prev=.0
        var views=[[.412,"take"],[.794,"put"],[1.641,"run"],[line.halfway+.364,"lean"],[line.halfway+.584,"touch"],
            [line.halfway+.919,"pick"],[line.halfway+1.215,"split"],[line.halfway+1.549,"lift"],[line.halfway+1.854,"bite"],[line.halfway+2.361,"smile"]]
        for n in 257:
            if not line.guest:break
            for passenger in people:
                if passenger!=line.guest and passenger.i<6:passenger.ridden(step_s,Vector3.ZERO,false)
            line.advance(step_s)
            if j.contact>worst:
                worst=j.contact
                prev=line.elapsed-line.halfway
            if seen<views.size() and line.elapsed>=views[seen][0]:
                var x=scene.SEATS[focus] if seen>2 else scene.HOME
                await see(id+views[seen][1],Vector3(x+.159,1.896,-1.812),Vector3(x,1.537,-.17),37.61)
                seen+=1
        check(line.completed and line.sent and line.bitten,"served")
        print("SERVICE ",j.key," reach ",worst," at ",prev," man ",people[6].contact)
    await see("finished",Vector3(.0,1.89,-4.81),Vector3(.0,1.42,-.03),35.9)

const Visitor=preload("res://actors/passenger.gd")
const Model=preload("res://systems/vouchers.gd")
func arrange(picks):
    for i in 7:
        var j=Visitor.new()
        people.append(j)
        j.take(g,scene,i)
        if i<6:j.place(picks[i])
    g.lens.staging(scene.windmill(Vector3(-.515,1.941,-3.239)),scene.windmill(Vector3(-.515,1.279,1.797)),38.9,.0)
    for n in 23:
        for j in people:j.attend(.037,j.i==3,false)
    await snap("waiting")
    for j in people:
        print("TICKET ",j.key," ",j.contact)
        j.set_place(Model.layout(picks))
func onboard():
    for n in 126:
        for j in people:j.walk(.036,n*.036)
        if n in [24,58,66,78,88,96,110]:
            await see("board"+str(n),Vector3(-.591,2.16,-5.106),Vector3(.0,1.326,.0),37.39)
            scene.hood.hide()
            await see("up"+str(n),Vector3(.0,5.59,2.238),Vector3(.0,.887,.143),37.39)
            scene.hood.show()
    for j in people:
        print("SEAT ",j.key," ",j.seat," ",j.body.sit_blend)
func sit():
    for n in 12:
        for j in people:j.ridden(.036,Vector3.ZERO,false)

func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="firstcar"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    await enter({})
    a.leave()
    earn(1)
    b.restore_line()
    g.sync()
    g.hero.warp(g.town.line.anchor[1],PI)
    g.tram.office(1)
    step(1.37)
    h.hidden=true
    scene.setup(g)
    scene.build()
    var crew="riders" in flags
    if crew:
        g.ui.hide()
        g.fade=.0
        scene.pose(87.422,.0,.0)
        await arrange(Model.all(int(flags[flags.find("riders")+1])).choices[0])
        scene.pose(scene.track.stations[1],.0,.0)
        await onboard()
        sit()
    scene.set_gate(1.)
    scene.rail(.0,.91)
    scene.place(2)
    await see("platform",Vector3(-4.1,2.638,-6.77),Vector3(.0,1.21,.0),38.)
    scene.pose(107.36,3.4,.032)
    if crew:sit()
    await see("side",Vector3(.0,1.66,-5.736),Vector3(.0,1.39,.0),32.)
    await see("tableau",Vector3(-.4,1.93,-4.36),Vector3(.0,1.431,.0),38.4)
    await see("guest",Vector3(.056,1.947,-1.417),Vector3(.0,1.467,.0),39.12)
    await see("kitchen",Vector3(-1.726,1.72,-1.726),Vector3(-1.65,1.421,-.1),41.3)
    await see("pair",Vector3(-3.68,4.427,-7.61),Vector3(2.81,1.29,.0),38.)
    await see("mini",Vector3(.373,1.577,-1.464),Vector3(.107,1.385,-.574),28.)
    await see("table",Vector3(-1.093,1.842,-1.14),Vector3(-.31,1.212,-.348),37.)
    await see("out",Vector3(1.033,1.819,1.21),Vector3(.292,1.413,-.6),54.)
    if "food" in flags:await shuttle()
    for i in 100:
        var d=72.94+.739*i
        scene.pose(d,4.,.13)
        check(scene.car.position.distance_to(scene.track.at(d))<.24,"track chord")
    g.sound.stop_all()
    await create_timer(.166).timeout
    print("DINING ",count," passed ",errors," failed")
    quit(1 if errors else 0)
func see(id,p,aim,fov):
    if "all" not in flags and not id in flags:return
    g.lens.staging(scene.world(p),scene.world(aim),fov,.0)
    g.lens.tick(.05)
    g.town.kit.distance_models(g.lens.cam.position,g.prefs.quality)
    g.fade=.0
    g.toast_time=.0
    g.ui.hide()
    await snap(id)
