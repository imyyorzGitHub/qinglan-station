extends "res://tests/porch.gd"
## Observe the real pose before interfering with the kitten. The first
## study starts at the bakery step, with exactly the ordinary new game.
var pets
var whiff
var cam
var peak=.0
var stretched=1.
var crown=.0
var near_paw=INF
var old_nose=Vector3.INF
var last_back=Vector3.INF
var old_feet=[Vector3.INF,Vector3.INF,Vector3.INF,Vector3.INF]
var fast=[.0,.0,.0]
var rare=["","",""]
var t=.0
var called=0
var placed=0
var released=-1.
var tilt=.0
var grin=.0
var most=.0
var runout=false
var first_motion=false
var hold_still=.0
var nearest=INF

func track(i,velocity):
    if velocity>fast[i]:
        fast[i]=velocity
        rare[i]="%5.3f/%5.3f"%[t,whiff.clock]
func toe(f):
    if f.piece.material_override!=f.coat:return f.node.to_global(f.center)
    var at=f.coat.get_shader_parameter("slippers")
    return f.node.to_global(at*f.center)

func samples():
    var feet=[]
    if x.oven_glance.z>.2:
        tilt=maxf(tilt,x.oven_glance.z)
        grin=maxf(grin,x.oven_glance.w)
    if "friend" in flags:
        nearest=minf(nearest,pets.cat.position.distance_to(x.position))
    if whiff.active and "slant" not in flags:
        most=maxf(most,whiff.clock)
        if pets.speed<.01:hold_still+=step
    var aim=pets.cat.to_local(pets.face.global_position)
    var wrist=pets.cat.to_local(x.item_spot.global_position)
    if last_back.is_finite():
        track(0,pets.back.position.distance_to(last_back)/step)
        track(1,pets.face.global_position.distance_to(old_nose)/step)
    last_back=pets.back.position
    old_nose=pets.face.global_position
    if whiff.gesture:called+=1
    for i in 4:
        var f=pets.soles.limbs[i]
        var foot=toe(f)
        var v=pets.cat.to_local(foot)
        feet.append(v.snapped(Vector3.ONE*.001))
        if old_feet[i].is_finite():track(2,foot.distance_to(old_feet[i])/step)
        old_feet[i]=foot
        if whiff.active:
            check(f.floor_at.distance_to(foot)<.0003,"shadow attached to pads")
        if whiff.active and pets.speed<.01 and not runout:
            if f.front:
                peak=maxf(peak,v.y)
                check(foot.y>=g.land.floor_y(foot.x,foot.z)-.004,"front paws above sand")
            else:
                var gap=foot.y-g.land.floor_y(foot.x,foot.z)
                near_paw=minf(near_paw,gap)
                check(absf(gap)<.003,"planted hind paw")
            stretched=maxf(stretched,f.length)
            check(foot.is_finite() and f.length<1.21,"elbow")
    if whiff.active:
        placed+=1
        crown=maxf(crown,aim.y)
    if "report" in flags and (t<.13 or fmod(t,.113)<step):
        print("ARC %.3f t %s can %s v %.3f trot %.3f path %d/%d ground %s h %.2f plan %d/%d delay %.3f try %.2f back %.2f "%[t,pets.together,whiff.willing(pets),pets.speed,pets.soles.gait,pets.next,pets.route.size(),h.grounded,h.actual_speed,whiff.next_stop,whiff.path.size(),whiff.around,whiff.retreat,pets.watch],x.position," here ",pets.cat.position)
        print("at %.3f/%.3f"%[t,whiff.clock]," gap ",(x.position-pets.cat.position).snapped(Vector3.ONE*.001)," angle ",snappedf(pets.cat.rotation.y,.01)," carrier ",wrist.snapped(Vector3.ONE*.01)," nose ",aim.snapped(Vector3.ONE*.001)," paws ",feet[0]," ",feet[2]," back ",pets.back.position.snapped(Vector3.ONE*.001)," sniff %.3f"%x.sniff," hold %.3f"%x.hold," ",g.mode," ",whiff.active," ",whiff.pause)
func expose(tag,point,offset,fov=34.):
    if prefix=="" or ("all" not in flags and tag not in flags):return
    var then=cam.global_transform
    var lens=cam.fov
    if point!=null:
        g.ui.hide()
        var target=pets.cat.to_global(point)
        cam.position=target+pets.cat.basis*offset
        cam.fov=fov
        cam.look_at(target)
        g.town.kit.distance_models(cam.position,g.prefs.quality)
        g.town.read_signs(cam.position,target,.0)
        g.contacts.tick(g)
    await process_frame
    await RenderingServer.frame_post_draw
    var dest="res://../build/"+prefix+"-"+tag+".png"
    check(root.get_texture().get_image().save_png(dest)==OK,dest)
    cam.global_transform=then
    cam.fov=lens
    if point!=null:g.ui.show()
func cross(time):
    return whiff.clock>=time and whiff.clock<time+step
func run():
    flags=OS.get_cmdline_user_args()
    prefix=""
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    Engine.time_scale=.00001
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.preview_quality=0 if "--software" in flags else 2
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hero
    x=h.body
    f=g.film
    p=f.porch
    pets=g.pets
    whiff=pets.bakery
    cam=g.lens.cam
    g.play()
    f.skip()
    if "porch" not in flags:
        var here=Vector3(-14.,.0,23.914)
        var ahead=Vector3(-12.926,.0,23.916)
        if "slope" in flags:
            here=Vector3(6.71,.0,12.6)
            ahead=Vector3(6.242,.0,13.561)
        var heading=atan2(ahead.x-here.x,ahead.z-here.z)
        h.warp(g.land.at(here.x,here.z),heading)
        pets.cat.position=g.land.at(ahead.x,ahead.z)
        pets.cat.rotation.y=heading-PI
        pets.watch=0.
        pets.route.clear()
        pets.delay=11.
        h.halt=.0
        if "friend" in flags:
            x.rotation.y+=PI
            g.book.cat_friend=true
            g.book.pet_today=true
            pets.together=true
        if "pan" in flags or "raw" in flags:
            g.book.delivered=true
            g.book.tray=[0,1,1,0]
            g.book.phase=g.book.PACKED if "raw" in flags else g.book.BAKED
            g.restore_cargo()
    print("ON SET ",x.position," x ",x.rotation.y," cat ",pets.cat.position," cat facing ",pets.cat.rotation.y)
    if "reduced" in flags:g.prefs.reduced=true
    var length=6.7
    if "friend" in flags:length=11.6
    if "linger" in flags:length=21.
    if "two" in flags:length=25.
    for i in roundi(length/step):
        if "follow" in flags:
            g.hands.stick=Vector2.LEFT.rotated(g.lens.yaw) if t<.78 else Vector2.ZERO
        if "two" in flags:
            g.hands.stick=Vector2.RIGHT.rotated(g.lens.yaw) if t>=7. and t<7.804 else Vector2.ZERO
        if "pat" in flags and whiff.clock>1.3:
            g.quest.pat()
        if "hop" in flags or "walk" in flags or "dodge" in flags:
            if whiff.clock>1.296 and released<.0:
                released=t
                if "hop" in flags:h.jump()
                else:runout=true
            if runout:
                var dir=Vector2.RIGHT if "dodge" in flags else Vector2.UP
                g.hands.stick=dir.rotated(g.lens.yaw) if t-released<.901 else Vector2.ZERO
        g.advance(step)
        if released>=.0:
            if t-released<.106 and ((not h.grounded) if "hop" in flags else h.actual_speed>.12):first_motion=true
            if t-released>.346:check(not whiff.active,"returned when bread moves")
        t+=step
        samples()
        if i==roundi(.628/step):await expose("start",null,null)
        if cross(.091):await expose("air",Vector3(.0,.329,.106),Vector3(.7,.093,.56),38.)
        if cross(.333):await expose("low",Vector3(.0,.24,.044),Vector3(.896,.091,.303),36.)
        if cross(.729):await expose("up",Vector3(.0,.328,.073),Vector3(-1.143,.073,.26),38.)
        if cross(.976):await expose("feet",Vector3(.0,.204,.0),Vector3(.727,.04,-.15),37.)
        if cross(1.271):
            await expose("street",null,null)
            await expose("reach",Vector3(.0,.345,.008),Vector3(1.394,.021,.338),34.)
            await expose("close",Vector3(.0,.446,.0),Vector3(.63,.079,.617),33.)
            await expose("pair",Vector3(.0,.717,.615),Vector3(2.75,.47,-.871),36.)
        if cross(1.615):
            await expose("paw",Vector3(.0,.391,.082),Vector3(-1.244,.118,.459))
            await expose("smile",Vector3(.0,.701,.42),Vector3(-1.99,.201,-1.003),39.)
        if cross(2.122):await expose("down",Vector3(.0,.297,.04),Vector3(.734,.19,.86),33.)
        if cross(2.478):await expose("back",Vector3(.0,.312,.1),Vector3(-.871,.073,.664),32.)
        if t>=4.23 and t<4.23+step:await expose("out",Vector3(.0,.776,.57),Vector3(2.847,.391,-1.472),33.)
    print("WARM ",calls," samples, ",bad," failures, ",whiff.seen," reaction(s) in ",placed," frames, chirps ",called," paw %.3f height %.3f extension %.4f floor %.5f"%[peak,crown,stretched,near_paw]," speeds ",fast," at ",rare)
    print("TRACE path ",whiff.loops," look %.2f smile %.2f point %.2f near %.2f pose %.2f"%[tilt,grin,most,nearest,hold_still])
    if "porch" in flags:
        check(whiff.seen==0 and pets.leaves.found,"leave the petals to Mai-li")
    elif "slope" in flags or "raw" in flags:
        check(whiff.seen==0 and not placed,"no leaning here")
    else:
        var repeat=2 if "two" in flags else 1
        check(whiff.seen==repeat and called==repeat,"sees the warm loaf")
        if "friend" in flags:
            check(whiff.loops>=1 and nearest>.63,"a short arc around the boots")
        if released>=.0:
            check(first_motion and whiff.clock<.0,"instant control")
        check(tilt>.75 and grin>.419,"she notices the kitten")
        check(peak>.268 and crown>.47 and not whiff.active,"return to ground")
    check(g.mode=="field" and x.desired_load,"still carrying")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(0 if not bad else 1)
