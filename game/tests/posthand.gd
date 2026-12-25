extends "res://tests/porch.gd"
## Test the note as paper. Check that the roll fits in the leg capsule
## and that the graphite tracks the position of each sampled nib.
const Case=preload("res://actors/writing_case.gd")
var box1=Case.new()
var page
func see(tag,offset=Vector3(.0,.0,.37),to=Vector3.ZERO,fov=31.):
    var relative=box1.root.basis*offset
    await shot(tag,relative,box1.root.basis*to,fov)

func inspect():
    page=box1.page
    var script1=page.script1
    var count=0
    var low=1.
    var top=.0
    for i in 4:
        for j in 3:
            page.compose(i+1,j>0,j)
            var drift=.0
            check(script1.strokes>100,"all the words")
            for k in script1.path.size():
                var q=script1.path[k]
                if k:
                    var d=script1.ticks[k]-script1.ticks[k-1]
                    check(d>.0,"advances")
                check(absf(q.x)<.08 and absf(q.y)<.041,"fits")
                check(q.x<.0446 or absf(q.y)>.0141,"paper is clear")
                drift=maxf(drift,script1.journey(script1.ticks[k]).distance_to(q))
                count+=1
            low=minf(low,script1.duration)
            top=maxf(top,script1.duration)
            check(drift<.000003,"nib")
            print(i+1,".",j,": ",script1.strokes," strokes • ",snappedf(script1.cm,.01),"cm ",snappedf(script1.duration,.001),"s")
    var height=.0
    var radius=.0
    page.roll(3.)
    for i in 77:
        for j in 13:
            var v=page.where((i/76.-.5)*page.W,(j/12.-.5)*page.H)-page.axis()
            radius=maxf(radius,Vector2(v.x,v.z).length())
            height=maxf(height,absf(v.y)*2.)
    check(height<.0318 and radius<.0053,"capsule")
    print("Pencil samples ",count," span ",low," … ",top," seconds. Roll ",2.*radius*1000.," x ",height*1000.," mm")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="case"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    f.skip()
    g.advance(.1)
    g.ui.hide()
    g.fade=.0
    g.lens.cam.near=.006
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    p.stage=g.land.at(2.77,4.11,1.017)
    box1.setup(g)
    box1.root.transform=Transform3D(Basis(Vector3.RIGHT,-1.39),p.stage)
    inspect()
    box1.show()
    page=box1.page
    box1.rise(1.17)
    await see("new")
    await see("board",Vector3(.113,-.081,.284),Vector3(.0,.0,.0),41.)
    await see("cover",Vector3(.076,.0,-.297),Vector3(.012,.0,.0),39.)
    for k in 4:
        box1.select(k+1,true)
        box1.rise(.621)
        box1.seal(.54)
        if k==3:await see("paste")
        box1.seal(1.)
        page.write(1.,.0)
        await see("ready"+str(k))
    for i in 10:
        var t=i/9.
        page.write(t,.0)
        if i in [3,5,9]:
            await see("written"+str(i),Vector3(.0,-.022,.182),box1.PIN,32.)
    for k in 31:
        var h=k*.1
        page.roll(h)
        if k in [4,8,11,15,20,21,24,26,28,30]:
            await see("step"+str(k),Vector3(.047,-.065,.197),box1.PIN,36.6)
    await see("rolled",Vector3(-.029,-.016,.067),box1.PIN+page.axis(),37.)
    print(calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
