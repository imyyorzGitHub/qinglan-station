extends "res://tests/porch.gd"
## Check fingertip and wrist trajectories in the dry pass. In a graphics
## pass render the same poses from both the writing and reverse angles.
const Writer=preload("res://actors/penmanship.gd")
var actor
var writer=Writer.new()
func detail(name1,offset,at,fov=30.):
    var frame=actor.basis.orthonormalized()
    var near=g.lens.cam.near
    g.lens.cam.near=.018
    await shot(name1,frame*offset,actor.to_global(at)-p.stage,fov)
    g.lens.cam.near=near

func view(tag):
    g.ui.hide()
    g.lens.staging(writer.eye,writer.look,writer.fov,.0)
    await shot(tag)
    g.ui.hide()

func inspect(number,outfit="man"):
    actor=g.hero.body
    actor.position=p.stage
    actor.rotation.y=.58
    actor.carry_object()
    writer.begin(g,number)
    var max_speed=.0
    var max_rot=.0
    var aloft=.0
    var prev=actor.bone("HandR")
    var eye=actor.to_global(actor.bone("Head").origin)
    var old=eye
    var event=.0
    var max_d=.0
    var max_r=.0
    for j in 19:writer.move(.033,.0)
    prev=actor.bone("HandR")
    for i in 13:
        var n=roundi(60.*[.51,.472,.519,.516,writer.page.script1.duration,.53,.47,.477,.411,.316,.39,.412,1.2][i])
        for j in n:
            var t=float(j)/n
            writer.move(1./60.,i+t)
            var here=actor.bone("HandR")
            var jitter=here.origin.distance_to(prev.origin)*60.
            var spin=here.basis.get_rotation_quaternion().angle_to(prev.basis.get_rotation_quaternion())
            max_speed=maxf(max_speed,jitter)
            max_rot=maxf(max_rot,spin)
            if writer.gap>max_d:
                max_d=writer.gap
                event=i+t
            if i==4:
                aloft=maxf(aloft,jitter)
                max_r=maxf(max_r,spin)
            var dif=writer.eye.distance_to(old)
            if i>0:check(dif<.033,"smooth camera")
            prev=here
            old=writer.eye
            if not number==3:continue
            if i in [0,2,3,5,6,7,9,11] and j==0:await view("start"+str(i))
            if i in [0,1,2,3,5,6,7,8,9,10,11,12] and j==n/2:await view("mid"+str(i))
            if i==4 and j in [0,42,116,207,318,397,490,548,612,650]:
                await view("pen"+str(j))
            if i==4 and j==260:
                var at=writer.seat.origin
                await detail("front",Vector3(-.246,.059,1.241),Vector3(.016,1.154,.176),35.)
                await detail("side",Vector3(-.733,.275,.374),Vector3(.0,1.064,.187),39.)
                await detail("over",Vector3(1.176,.095,.422),Vector3(.016,1.129,.176),37.)
                await detail("grip",writer.seat.basis*Vector3(-.095,.034,.125),writer.seat*(writer.guide+Vector3(.027,.0,.031)),37.)
                await detail("grip2",writer.seat.basis*Vector3(-.017,.144,.049),writer.seat*(writer.guide+Vector3(.032,.0,.046)),34.)
                await detail("thumb",writer.seat.basis*Vector3(-.071,.024,.229),writer.seat*Vector3(-.155,.0,-.012),34.)
                await detail("sleeve",writer.seat.basis*Vector3(-.075,.024,-.18),writer.seat*Vector3(-.149,.0,-.023),44.)
    writer.move(.016,13.)
    if number==3:await view("rolled")
    print("Scribe ",outfit," ",number," max step °",rad_to_deg(max_rot)," speed ",max_speed," when writing °",rad_to_deg(max_r)," speed ",aloft," gap L ",writer.left," R ",writer.gap," at ",event," nib ",writer.drift)
    check(writer.left<.001 and writer.gap<.001,"unbroken contact")
    check(writer.drift<.0007,"held")
    check(max_speed<2.1 and max_rot<.423,"gesture")
    check(aloft<.783 and max_r<.218,"pencil")
    writer.finish()

func run():
    flags=OS.get_cmdline_user_args()
    prefix="scribe"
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
    g.advance(.04)
    g.ui.hide()
    g.fade=.0
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    p.stage=g.land.at(-4.13,2.67)
    await inspect(3)
    if "verify" in flags:
        for n in [1,2,4]:
            var outfit=["man","apron","sailor","sailor","man"][n]
            actor.change(load("res://assets/actors/"+outfit+".glb"))
            await inspect(n,outfit)
    print("Scribe ",calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
