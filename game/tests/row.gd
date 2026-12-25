extends "res://tests/porch.gd"
## Stroke contact, at the blade and at all three hands.
const Boat=preload("res://actors/lark.gd")
var boat
var mother
var errs=[0.,0.,0.,0.]
var depth=[]
var limit=0.
var breeze=.0
func run():
    prefix="oar"
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="): prefix=opt.substr(7)
        if opt.begins_with("fps="): step=1./float(opt.substr(4))
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    await process_frame
    f=g.film
    p=f.porch
    h=g.hands
    x=g.hero.body
    mother=g.crowd.where("lan")
    spend(.67)
    h.press(KEY_ENTER)
    f.skip()
    spend(3.7)
    check(g.mode=="field","outside")
    g.book.cat_friend=true
    if "sailor" in flags or "apron" in flags:
        g.book.clothes=2 if "sailor" in flags else 1
        g.loft.chest.restore(g)
    if "reduced" in flags:g.prefs.reduced=true
    x.carry_object()
    x.hold=.0
    boat=Boat.new()
    boat.setup(g)
    boat.secure()
    boat.hull.visible=true
    print("origin ",x.position," mother scale ",mother.scale)
    g.land.daylight(.7 if "peach" in flags else (.95 if "night" in flags else .19))
    g.ui.hide()
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    await process_frame
    for i in 171:
        var phase=float(i%48)/48.
        var t=i*step
        var turn=sin(t*1.74)
        var oar=1. if i<115 else .0
        var sail=1. if i>=67 else .0
        boat.clock(step,Vector2(11.,53.),.267,4.6*sail,turn,-.97,-.927*sail,sail*1.077,sail,oar,phase,.0)
        boat.serve(step,turn,2.,oar)
        boat.kitten(step,4.6,turn)
        RenderingServer.global_shader_parameter_set("girl_position",x.position)
        scan(i,phase)
        if i in [2,8,15,23,30,39]:
            await view("stroke"+str(i),Vector3(-3.34,.27,.87),Vector3(.0,.797,.25),28.)
        if i==16:
            await view("early",Vector3(-5.,2.41,1.596),Vector3(.0,1.22,.0),41.)
            await view("front",Vector3(1.047,1.21,-3.67),Vector3(.0,.932,-.32),34.)
        if i==46:
            await view("seat",Vector3(1.84,.33,1.21),Vector3(-.26,.927,-1.083),33.)
            await view("rudder",Vector3(.69,1.53,-.3),Vector3(-.14,.773,-1.21),43.)
        if i==79:await view("sail",Vector3(4.11,1.46,-6.07),Vector3(.0,2.19,.0),43.)
        if i==120:await view("hem",Vector3(.7,.37,-3.67),Vector3(.0,3.04,-.21),43.)
        if i==125:await view("port",Vector3(-6.91,1.96,-2.76),Vector3(.0,2.18,.0),42.)
        if i==132:await view("course",Vector3(.0,1.88,-6.2),Vector3(.0,1.186,.641),49.)
        if i==135:await view("bay",Vector3(1.23,1.72,7.317),Vector3(.0,2.,.0),44.)
        if i==148:await view("cat",Vector3(-.916,.31,1.8),Vector3(.0,.84,1.56),38.)
        if i==157:await view("cheer",Vector3(1.74,.28,.34),Vector3(.0,1.04,-.362),46.)
        if i==169:await view("stem",Vector3(2.91,.451,-4.3),Vector3(.0,.654,-.0),30.)
    print("Max contact errors ",errs," blade range ",depth.min()," ",depth.max()," worst ",limit)
    check(errs[0]<.028 and errs[1]<.028,"oars stay in mother's hands")
    check(errs[2]<.027,"tiller stays in Xiaoman's left palm")
    check(errs[3]<.021,"right palm rests on the bolster")
    check(depth.min()<-.09 and depth.max()>.147,"tips enter and clear water")
    boat.cast_off()
    check(not x.seated and not cat_attached(),"dismount")
    print("Row complete ",calls," assertions ",bad," issues")
    boat.g=null
    g.sound.stop_all()
    await process_frame
    await process_frame
    await create_timer(.213).timeout
    quit(1 if bad else 0)
func cat_attached():
    return g.pets.hugged
func scan(i,phase):
    var contacts=[]
    for j in 4:
        var who=mother if j<2 else x
        var side=1. if j%2==0 else -1.
        var joint="L" if side>0. else "R"
        var target=boat.grips[j] if j<2 else (boat.tiller_tip if j==2 else boat.hull.to_global(Vector3(-.559,.611,-1.058)))
        var hand=who.bone("Hand"+joint)
        var shoulder=who.bone("Arm"+joint).origin
        var felt=Vector3(-.028*side,-.051,.009)
        var actual=who.to_global(hand*felt)
        var e=target.distance_to(actual)
        contacts.append([snappedf(e,.001),snappedf((who.to_local(target)-shoulder).length(),.001)])
        if e>errs[j]:errs[j]=e
        if j<3:limit=maxf(limit,e)
        if j<2:depth.append(boat.tips[j].y-.069)
    if "report" in flags and i%5==0 and (i<51 or i>136): print("%03d • %.2f "%[i,phase],contacts," tips ",snappedf(boat.tips[0].y,.001)," ",snappedf(boat.tips[1].y,.001))
func view(tag,offset,aim,zoom):
    if DisplayServer.get_name()=="headless" or ("all" not in flags and tag not in flags): return
    var lens=g.lens.cam
    lens.position=boat.hull.to_global(aim+offset)
    lens.fov=zoom
    lens.look_at(boat.hull.to_global(aim))
    g.town.kit.distance_models(lens.position,g.prefs.quality)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+tag+".png")
