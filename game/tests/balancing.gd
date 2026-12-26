extends "res://tests/shoreprint.gd"
## Catch a tray at its actual contact points, at rest and on both
## sides of an airborne reversal. Coordinates are in unscaled prop space.
const LOADS={"Pan":Vector3(.267,-.0035,-.052),"Saltbread":Vector3(.094,-.028,-.012),"Copper":Vector3(.057,-.0413,-.0116)}
var x
var profile
var tilt=.0
var slip=.0
var wrist=.0
var crossing=.0
var old=Vector3.INF
var frames=0
var landings=0
var cloth

func sample(label,reverse):
    frames+=1
    var tray=x.carry
    var mark=LOADS[profile]
    var board=x.item_spot
    check(x.hold>.999 and board.transform.is_finite(),"carry")
    if h.dipped:landings+=1
    if cloth and profile=="Pan" and (h.dipped or (frames-1)%maxi(1,roundi(.073/step))==0):cloth.read(x)
    for s in [1.,-1.]:
        var name="L" if s>.0 else "R"
        var hand=x.bone("Hand"+name)
        var touch=x.to_global(hand*Vector3((-.02755 if profile=="Pan" else -.022)*s,-.046,.009))
        # Tao turns the engraved face toward her as he hands it over.
        # That makes Xiaoman's left hand the right side of the model.
        var face=-1. if profile=="Copper" else 1.
        var point=tray.to_global(Vector3(mark.x*s*face,mark.y,mark.z*face))
        slip=maxf(slip,point.distance_to(touch))
        var bone=x.sk.get_bone_rest(x.index["Hand"+name]).origin
        var fore=hand.origin-x.bone("Fore"+name).origin
        wrist=maxf(wrist,rad_to_deg(fore.angle_to(hand.basis*bone)))
    var angle=rad_to_deg(board.basis.y.angle_to(Vector3.UP))
    if x.sniff<.001:tilt=maxf(tilt,angle)
    if old.is_finite() and reverse:
        var velocity=(board.global_position-old)/step
        crossing=maxf(crossing,Vector2(velocity.x,velocity.z).length())
    old=board.global_position
    if "log" in args:print(profile," ",label," ",x.position," ",board.position," ",angle)

func picture(mark,eye=Vector3(2.31,.31,1.65),fov=38.,object=false):
    if prefix=="" or ("all" not in args and mark not in args):return
    var goal=x.to_global(Vector3(.0,.826,.063))
    if object:goal=x.item_spot.global_position+Vector3.UP*.036
    frame(goal,x.basis*eye,fov)
    g.sands.town_step(step)
    g.sands.draw(step)
    await capture(mark)
    if mark=="rise" and ("follow" in args or "all" in args):
        g.lens.snap_angle(.188,.09,3.471)
        g.lens.pursuit(.0)
        g.sands.town_step(step)
        g.sands.draw(step)
        await capture("follow")

func place(where,dir):
    h.warp(where,dir)
    h.halt=.0
    h.focus=Vector3.ZERO
    old=Vector3.INF
    for j in ceili(1.137/step):h.tick(step,Vector2.ZERO,.0)
    t.reset()

func walk(label,span,stick=Vector2.ZERO,run=false,hop=false):
    for j in roundi(span/step):
        if j==0 and hop:h.jump()
        h.tick(step,stick,.0,run)
        sample(label,label=="reverse")
        t.tick(g,step)
        if profile=="Pan" and prefix!="":
            if label=="sprint" and j==roundi(.43/step):await picture("along")
            if label=="turn" and j==roundi(.149/step):
                await picture("brake",Vector3(.72,.51,2.962),36.)
                await picture("palms",Vector3(1.046,-.375,.511),39.,true)
            if label=="reverse":
                if j==roundi(.14/step):await picture("rise",Vector3(-.705,.751,2.92))
                if j==roundi(.291/step):await picture("crest",Vector3(2.612,-.104,1.55),36.)
                if j==roundi(.311/step):await picture("side",Vector3(-1.15,.163,.014),35.,true)
            if label=="jump" and h.dipped:await picture("ground",Vector3(-1.871,.142,1.973))
            if label=="jump" and j==roundi(.673/step):await picture("settle",Vector3(1.434,.421,2.001))
        elif profile=="Saltbread" and label=="reverse" and j==roundi(.274/step):
            await picture("spring",Vector3(1.609,.328,2.521),37.)
        elif profile=="Copper" and label=="down" and j==roundi(.48/step):
            await picture("home",Vector3(-.942,.195,2.923),35.)

func study(kind):
    profile=kind
    g.book.delivered=profile!="Saltbread"
    if profile=="Pan":
        g.book.tray=[0,1,1,0]
        g.book.phase=g.book.BAKED
    elif profile=="Copper":
        g.book.phase=g.book.CLOSED
        g.book.repaired=true
    g.restore_cargo()
    check(x.vessel==profile,"expected prop")
    tilt=.0
    slip=.0
    wrist=.0
    crossing=.0
    frames=0
    landings=0
    place(g.land.at(-14.,24.),PI*.5)
    await walk("steady",.619)
    await walk("go",.918,Vector2.RIGHT)
    await walk("sprint",.954,Vector2.RIGHT,true)
    await walk("turn",.721,Vector2.LEFT,true)
    await walk("stop",.472)
    await walk("again",.594,Vector2.RIGHT,true)
    await walk("jump",.808,Vector2.RIGHT,true,true)
    await walk("curve",.502,Vector2(-.49,.712),true)
    await walk("end",.935)
    place(g.land.at(7.71,10.191),-.39269)
    var dir=Vector2(-.382683,.92388)
    await walk("down",1.191,dir,true)
    await walk("up",1.18,-dir,true)
    await walk("slope",.703,-dir)
    await walk("bank",.921,dir,true,true)
    await walk("slow",.54)
    place(g.land.at(-5.,24.),PI*.5)
    await walk("step",.476,Vector2.LEFT)
    await walk("reverse",.611,Vector2.RIGHT,false,true)
    await walk("still",.53)
    await walk("spring",.844,Vector2.ZERO,true,true)
    if kind=="Saltbread":
        for i in roundi(2.4/step):
            x.sniff=smoothstep(.0,.721,i*step)*(1.-smoothstep(1.541,2.247,i*step))
            h.tick(step,Vector2.ZERO,.0)
            sample("fragrance",false)
            if x.sniff>.99:check(absf(x.item_spot.position.y-1.073)<.028,"can smell loaf")
        x.sniff=.0
    print(profile," ",frames," frames ",landings," landings • tilt %.3f° wrist %.3f° • gap %.5f mm • across %.3f m/s"%[tilt,wrist,slip*1000.,crossing])
    check(landings==4,"touchdown")
    check(tilt<=(5.3 if profile=="Pan" else 7.9),"keep level")
    check(wrist<56.1 and slip<.0002,"both palms")
    check(crossing<7.62,"no reversal snap")

func run():
    args=OS.get_cmdline_user_args()
    step=1./60.
    for f in args:
        if f.begins_with("prefix="):prefix=f.substr(7)
        if f.begins_with("fps="):step=1./float(f.substr(4))
    Engine.time_scale=.000001
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.preview_quality=0 if "--software" in args else 2
    root.add_child(g)
    await g.booted
    await process_frame
    if not g.tread.batch:g.tread.setup(g.town)
    t=g.tread
    h=g.hero
    cam=g.lens.cam
    x=h.body
    g.ui.hide()
    g.play()
    g.film.skip()
    for i in 11:g.advance(.04)
    g.book.clothes=2 if "sailor" in args else (1 if "apron" in args else 0)
    if g.book.clothes:g.loft.chest.restore(g)
    if "cloth" in args:
        cloth=preload("res://tests/cloth_edge.gd").new()
        cloth.fit(x)
    await study("Saltbread")
    await study("Pan")
    if cloth:
        print("CLOTH ",cloth.samples," poses of ",cloth.points.size()," vertices, nearest ",cloth.side," at %.2f mm, "%[1000.*cloth.least],cloth.touches," intrusions")
        check(cloth.points.size()>1500 and cloth.samples>100,"costume exercised")
        check(cloth.least>.00051 and cloth.touches==0,"keep sleeves and scarf off pan")
    await study("Copper")
    print("TRAVEL ",n," measurements with ",x.outfit," at ",roundi(1./step)," fps, ",fail," problems")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if fail else 0)
