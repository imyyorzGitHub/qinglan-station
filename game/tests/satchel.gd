extends "res://tests/porch.gd"
## Calibrate the travel box and the close camera on the *same* artist.
var a
var v
var error=.0
var palm=.0
var neck=.0
var moving=.0
var worst
var at_speed
var behind=.0
var corner=.0
func angle(tag,where,eye,fov):
    p.stage=v.global_position
    await shot(tag,v.global_basis*eye,v.global_basis*where,fov)

func above(tag,pull=.397,pitch=.0,shift=.0):
    var centre=a.box.to_global(Vector3(.037,.0,.0))
    p.stage=centre
    var basis=a.box.global_basis
    var up=basis.y+basis.z*pitch+basis.x*shift
    await shot(tag,up*pull,Vector3.ZERO,43.14)

func paper_screen(tag,d=.293):
    var centre=a.box.to_global(Vector3(.0355,.0,.0))
    p.stage=centre
    var basis=a.box.global_basis
    g.lens.cam.near=.092
    await shot(tag,basis.y*d,Vector3.ZERO,rad_to_deg(2.*atan(.313/(2.*d))))
    g.lens.cam.near=.047

func measure(must=false):
    var contact=v.bone("HandL")*a.THUMB
    var pinch=v.bone("HandR")*a.INDEX
    var left=contact.distance_to(a.board*a.PAD)
    var right=pinch.distance_to(a.brush.transform*(Vector3.UP*a.GRIP))
    palm=maxf(palm,maxf(left,right))
    if must or a.lift>.999:
        var gap=a.point.distance_to(a.guide)
        if must:
            if gap>error:worst=a.aim
            error=maxf(error,gap)
            var turn=a.box.global_basis
            var z=turn.y*.383
            var place=a.box.to_global(Vector3(.037,.0,.0))+z
            var eye=v.to_global(v.bone("Head")*Vector3(.0,.051,.073))
            neck=minf(neck,eye.distance_to(place))
        else:
            if gap>moving:at_speed=a.aim
            moving=maxf(moving,gap)
    for spot in [Vector3(-.173,-.037,.106),Vector3(.244,-.037,.107),Vector3(.0,-.033,.106)]:
        var q=a.board*spot
        behind=minf(behind,q.z)
        corner=minf(corner,q.y)
func run():
    prefix="gouache"
    flags=OS.get_cmdline_user_args()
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
    g.play()
    g.film.skip()
    p=g.film.porch
    a=g.painter
    v=a.v
    x=g.hero.body
    h=g.hands
    var toward=v.basis.z.normalized()
    var here=v.position+toward*1.763
    g.hero.warp(g.land.at(here.x,here.z),v.rotation.y+PI)
    g.lens.snap_angle(v.rotation.y-.45,.21,3.241)
    g.lens.pursuit(.0)
    neck=9.
    corner=100.
    behind=100.
    var last=.0
    for j in range(ceili(6.66/step)):
        g.advance(step)
        measure()
        for k in [.343,1.26,2.26,3.574,4.33,5.676]:
            if k>last and k<=last+step:
                var label=str(roundi(k*100))
                await angle("standing"+label,Vector3(.0,1.007,.0),Vector3(-1.316,.357,1.347),36.)
                await angle("hand"+label,Vector3(.0,.962,.211),Vector3(-.411,.393,.739),27.7)
                await angle("over"+label,Vector3(-.021,.944,.316),Vector3(-.462,.486,-.25),36.)
                await shot("view"+label)
        last+=step
    print("Walking " ,behind," height ",corner," moving ",moving," at ",at_speed)
    check(a.working and a.ready() and a.rack.is_visible_in_tree(),"street")
    a.hold=true
    a.lift=1.
    a.p.strolling=true
    var spots=[]
    for j in 5:
        for i in 7:spots.append(Vector2(i/6.,j/4.))
    for j in 12:spots.append(a.palette(j))
    spots.append(Vector2(1.221,.866))
    for i in spots.size():
        v.tick(.033,.0)
        a.aim=spots[i]
        a.height=.0 if i<35 else .007
        a.direct(1.)
        measure(true)
        if i in [0,6,17,28,34,35,44]:
            await above("box"+str(i))
            await paper_screen("paper"+str(i))
            if i==17:await paper_screen("reader",.243)
            await angle("painter"+str(i),Vector3(.0,1.081,.264),Vector3(-.481,.167,.716),51.)
            if i==17:
                await above("high",.432,.217,-.416)
                await above("short",.321,.0,.031)
                await above("side",.417,-.131,.317)
    print("Sketch ",error," worst ",worst," hand ",palm," neck ",neck," box ",a.box.transform)
    check(palm<.0007,"hands")
    check(error<.0031,"reach")
    a.p.strolling=false
    a.hold=false
    print("Pochade ",calls," checks ",bad," errors")
    g.sound.stop_all()
    await create_timer(.137).timeout
    quit(1 if bad else 0)
