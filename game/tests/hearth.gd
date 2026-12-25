extends "res://tests/porch_views.gd"
## A half-revealed oven should never stay in a still shot. Test
## different approach directions and compare to rays through the face.
var calls=0
var bad=0
var points=0
var missed=0
var hidden=0
var hits=0
var peak=.0
func check(ok,label):
    calls+=1
    if not ok:
        if bad<9:printerr("FAIL ",label)
        bad+=1

func turn(at,yaw,pitch,distance):
    h.warp(at)
    c.snap_angle(yaw,pitch,distance)
    c.pursuit(.0)
    var view=c.kiln
    var spot=c.cam.position
    var before=view.level
    var solid=0
    for height in [1.153,1.293,1.389]:
        for side in [-.066,.0,.066]:
            var dest=at+Vector3.UP*height+side*c.cam.basis.x
            if view.shell.intersect_segment(view.to_local*spot,view.to_local*dest):solid+=1
    if solid>=3:
        hits+=1
        if before<.99:
            if missed<4:print("glimpse ",solid," ",at," ",spot," ",yaw," ",pitch)
            missed+=1
    if before>.99:hidden+=1
    check(before==.0 or before==1.,"at rest")
    points+=1

func orbit(at,hz):
    var dt=1./hz
    h.warp(at)
    c.snap_angle(.0,.296)
    c.pursuit(.0)
    var view=c.kiln
    var moves=0
    var elapsed=.0
    var frames=0
    var streak=0
    var longest=0
    var changes=[]
    while elapsed<5.37:
        var prev=view.level
        var entirely=view.obscured
        c.drift(-dt*1.168,.0)
        c.tick(dt)
        if entirely!=view.obscured:
            moves+=1
            changes.append(snappedf(elapsed,.01))
        if view.level>.001 and view.level<.999:streak+=1
        else:streak=0
        longest=maxi(longest,streak)
        peak=maxf(peak,absf(prev-view.level)/dt)
        elapsed+=dt
        frames+=1
    for _i in ceili(.614/dt):c.tick(dt)
    check(view.level==.0 or view.level==1.,"a solid edge after orbit")
    check(longest*dt<.481,"dissolve span")
    if moves>4 or "trace" in options:print(at,"  ",hz," hz ",moves," edges ",changes," longest ",longest*dt," frames ",frames)
    check(moves<=6,"no flutter")

func run():
    options=OS.get_cmdline_user_args()
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    c=g.lens
    h=g.hero
    step(.43)
    check(c.kiln.count>500,"kiln geometry")
    for row in [centers.kitchen,centers.oven,centers.prep,centers.door,centers.linen,centers.tray]:
        var at=g.land.at(row[0],row[1])
        if not g.nav.navigable(at):at=g.nav.snap(at)
        for hz in [10,30,60]:orbit(at,hz)
        for pitch in [-.15,.0,.14,.296,.523,.821,1.149]:
            for radius in [2.18,4.43,7.66]:
                for j in 88:turn(at,j*TAU/88.,pitch,radius)
        await process_frame
    print("Oven ",c.kiln.count," triangles, ",points," stills, ",hidden," hidden, ",hits," face hits, ",missed," missed, fade rate ",peak)
    check(hits>300 and hidden<points*.283 and missed==0,"coverage")
    check(peak<7.31,"fade rate")
    c.staging(g.land.at(-3.,3.,3.),h.body.position,39.,.0)
    c.tick(.031)
    var art=g.town.kit
    for simple in [true,false]:
        art.lighting(simple)
        for label in art.FIRED:
            check(art.materials.has(label) and art.materials[label].get_shader_parameter("hearth_mask")==.0,label)
    g.sound.stop_all()
    print("KILN ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
