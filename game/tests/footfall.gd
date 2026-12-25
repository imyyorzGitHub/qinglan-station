extends "res://tests/porch.gd"
## Inspect the same leg shapes used by the cat in the playfield. Between
## two footfalls the paw pad should remain in one place on the cobbles.
var m
var toes
var target
var record={}
var total=0
var moving=.0
var bend=.0
var reach=.0
var soles=.0
var reach_at=0
var stride=[]
var over=.0
var inside=5.
func inspect(speed,seq):
    var max_slip=.0
    var leg=0
    for a in toes.limbs:
        var skin=a.coat.get_shader_parameter("slippers")
        var paw=a.node.to_global(skin*a.center)
        if seq==0 and speed<.7 and leg==0:
            print(a.piece.transform," ",a.piece.get_aabb(),"  paw ",paw," projected ",a.floor_at)
        check(paw.distance_to(a.floor_at)<.0001,"contact transform")
        if a.hit:stride.append([leg,snappedf(toes.phase,.001)])
        if a.stationary:
            if not a.hit and leg in record:
                var change=paw.distance_to(record[leg])
                max_slip=maxf(max_slip,change)
                total+=1
            record[leg]=paw
            soles=maxf(soles,absf(paw.y-g.land.floor_y(paw.x,paw.z)))
        elif leg in record:record.erase(leg)
        bend=maxf(bend,a.length)
        if a.extra>reach:
            reach=a.extra
            reach_at=seq
        var shoulder=a.node.to_global(a.coat.get_shader_parameter("upper_leg")*a.upper)
        var local=m.back.to_local(shoulder)
        over=maxf(over,(local-Vector3(a.side*.051,.0,.113 if a.front else -.113)).length())
        for other in toes.limbs:
            if a!=other:inside=minf(inside,a.floor_at.distance_to(other.floor_at))
        leg+=1
    moving=maxf(moving,max_slip)
func stroll(speed,index):
    toes.rest()
    m.speed=speed
    m.lead_speed=speed
    m.leading=true
    m.waiting=false
    m.lead_face=Vector3.INF
    m.route.clear()
    m.next=0
    m.pat=.0
    m.watch=.0
    m.hugged=false
    m.cat.rotation=Vector3.ZERO
    moving=.0
    reach=.0
    bend=.0
    soles=.0
    over=.0
    inside=1.
    record.clear()
    stride.clear()
    toes.phase=.0
    var length=clampf(.342+speed*.188,.331,1.209)
    var t=length*2.49/speed
    var frames=ceili(t/step)
    var marker=0
    for j in frames:
        var pos=speed*j*step
        m.cat.position=g.land.at(.218,1.947+pos)
        m.time+=step
        # Straight path in front of the shop at constant pace.
        var first=m.cat.position
        m.route=PackedVector3Array([first+Vector3.BACK*3.94])
        m.next=0
        m.paws(step)
        m.collar(step)
        inspect(speed,j)
        if marker<12 and pos>=marker*length/12.:
            p.stage=m.cat.position
            g.life.tick(step,p.stage)
            var view=Vector3(1.086,.021,.118) if "angle" not in flags else Vector3(.839,.248,.708)
            await shot(str(index)+"s"+str(marker),view,Vector3(.0,.298,.035),33.8)
            marker+=1
    print("pace ",speed,"  contacts ",stride.slice(0,6)," drift ",moving," extension ",snappedf(bend,.001),"  shoulder ",snappedf(reach,.0001)," at ",reach_at,"  over ",snappedf(over,.0001),"  distance ",snappedf(inside,.0001)," ground ",soles)
    check(moving<.003,"steady stance on a straight course")
    check(soles<.015,"floor")
    check(inside>.053,"paws are separated")
    check(reach<.114 and bend<1.321,"comfortable extension")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="socks"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    f=g.film
    p=f.porch
    g.play()
    f.skip()
    g.hero.warp(g.land.at(-3.27,1.94),.0)
    m=g.pets
    toes=m.soles
    var speeds=[.612,1.463,2.594,4.314]
    for i in speeds.size():
        await stroll(speeds[i],i)
    m.hugged=true
    m.tick(step,g.lens.cam.position)
    check(not toes.active,"carry pose")
    for a in toes.limbs:check(a.piece.material_override==a.idle,"take off stockings")
    print("Footfall ",calls," checks, ",total," repeats, ",bad," errors")
    g.sound.stop_all()
    await create_timer(.201).timeout
    quit(1 if bad else 0)
