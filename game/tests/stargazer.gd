extends "res://tests/supper.gd"
## Sample every frame of a night flight, including a turn into each
## camera, accelerated circuits, the pause and an assisted recovery.
const Flight=preload("res://systems/nightflight.gd")
var f=Flight.new()
var road=f.road
var worst=.0
var clearance=INF
var seat_gap=.0
var cat_gap=.0
var max_move=.0
var seen=0
var prior=Vector3.ZERO
var shots=false
var fps=17.
var calls=[]
func ride(inputs,boost,brake):
    f.run(1./fps,inputs,boost,brake)
    g.lens.tick(1./fps)
    var w=f.ship.whale
    var deck=w.global_transform
    var loc=deck.affine_inverse()
    var crew=f.crew
    var view=loc*f.lens.eye
    var distance=crew.palm.distance_to(deck*crew.HOLD)
    worst=maxf(worst,distance)
    seat_gap=maxf(seat_gap,absf((loc*crew.girl.global_position).y+.489-f.ship.PILOT.y))
    cat_gap=maxf(cat_gap,absf((loc*crew.cat.cat.global_position).y-f.ship.GUEST.y))
    var height=view.y
    var radius=Vector2(view.x,view.z).length()
    var visible=view.distance_to(Vector3(.0,3.12,2.))
    if radius<7.29:clearance=minf(clearance,height)
    check(radius>6.98 or (height>2.012 and visible>1.311) or height< -3.78,"lens outside paper, eye "+str(view))
    check(f.lens.eye.is_finite() and road.real.is_finite() and deck.is_finite(),"finite")
    check(g.lens.cam.global_position.distance_to(f.lens.eye)<.01,"camera tracking")
    if prior!=Vector3.ZERO and not road.reduced:
        max_move=maxf(max_move,view.distance_to(prior)*fps)
    prior=view
    seen+=1
    if (not headless and shots) or seen%11==1:
        g.life.tick(.047,g.lens.cam.position)
        f.draw()
        g.life.pool.visible_instance_count=g.life.used
        check(g.life.used<g.life.MAX,"motebudget")
        check(f.trail.mesh.get_surface_count()<=1,"one stroke batch")
func show(id):
    if headless or not shots:return
    RenderingServer.global_shader_parameter_set("girl_position",g.hero.body.position)
    g.town.kit.distance_models(g.lens.cam.position,g.prefs.quality)
    g.town.read_signs(g.lens.cam.position,g.hero.body.position+Vector3.UP,.0)
    g.crowd.draw_crowd(g.lens)
    await snap(id)
func orbit():
    f.begin(g,true)
    check(f.active and f.crew.cat.hugged and g.hero.body.seated and g.hour==1.,"flight")
    var program={.0:0,7.:1,11.:2,16.:3,21.:4,26.:5,32.:0,39.:4,45.:1,51.:2,58.:0,64.:3,70.:4,75.:2,80.:1,85.:0}
    var steps=program.keys()
    var index=1
    var frames=ceili(90.*fps)
    var fast="fast" in flags
    var lap=0
    for i in frames:
        if index<steps.size() and road.clock>=steps[index]:
            f.change(program[steps[index]])
            index+=1
        ride(Vector2.ZERO,fast,false)
        if road.at>=0 and road.ready and not road.lit&(1<<road.at):
            calls.append([road.at,road.clock])
            f.ring()
            check(road.chime()==-2,"echo")
        if road.laps!=lap:break
        if i%roundi(3.*fps)==roundi(.674*fps):
            await show("air"+str(roundi(i/(3.*fps))))
        if errors>8:break
    print("ECHO ",calls," lamp bits ",road.lit," time ",road.clock)
    check(road.laps>=1 and road.lit==31 and f.sung==2,"lights on")
    check(f.heard==5 and calls.size()==5,"five different calls")
    check(worst<.001,"grip")
    check(seat_gap<.0001 and cat_gap<.0001,"kept seat")
    for j in roundi(4.*fps):
        ride(Vector2(.81,-.72),true,false)
    check(not road.auto and road.speed>6.,"hand steering")
    for i in roundi(2.246*fps):ride(Vector2.ZERO,false,true)
    check(road.speed<.01,"stop")
    f.look()
    var fixed=road.point
    print("stop ",fixed, " goal ",road.to_goal," climb ",road.climb," auto ",road.auto)
    for i in roundi(2.08*fps):ride(Vector2.ZERO,false,true)
    await show("pet")
    print("pet ",road.point," gap ",road.point.distance_to(fixed)," contact ",f.crew.pet," shift ",f.crew.near)
    check(road.point.distance_to(fixed)<.001 and f.crew.pet>.663,"pause")
    f.steering()
    for i in 6:
        f.change(i)
        for j in roundi(2.31*fps):
            f.lens.adjust(Vector2(.0,.0))
            ride(Vector2.ZERO,false,false)
    check(road.auto,"autopilot")
    if "pan" in flags:
        for i in roundi(92.*fps):
            var time=i/fps
            if i%roundi(fps*2.37)==0:
                f.change((i/roundi(fps*2.37))%6)
            f.lens.adjust(Vector2(3.91*cos(time*.75),sin(time)*3.14)/fps)
            f.lens.zoom(cos(time*.576)*8.41/fps)
            ride(Vector2(sin(time*.617),cos(time*.396)),true,false)
            if errors>6:break
    await show("end")
    f.stop()
    check(not f.active and f.ship.whale==null and not g.hero.body.seated,"dismounted")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="lights"
    shots="shots" in flags
    for k in flags:
        if k.begins_with("prefix="):prefix=k.substr(7)
        if k.begins_with("fps="):fps=float(k.substr(4))
    await enter({})
    a.leave()
    b.cat_friend="cat" in flags
    b.clothes=1 if "apron" in flags else (2 if "sailor" in flags else 0)
    g.sync()
    advance(.334)
    g.ui.hide()
    var now=g.hour
    var actor=g.hero.body.global_position
    var pet=g.pets.cat.global_position
    var price=b.tender
    await orbit()
    print("AIR frames ",seen," gap ",worst," chair ",seat_gap," kitten ",cat_gap," clearance ",clearance," max m/s ",max_move)
    check(max_move<(238. if "pan" in flags else 76.),"continuous lens path")
    check(g.hour==now and b.tender==price,"clock and purse")
    check(g.hero.body.global_position.distance_to(actor)<.01 and g.pets.cat.global_position.distance_to(pet)<.01 and not g.pets.hugged,"home")
    check(g.land.sea_mat.get_shader_parameter("lantern_ship").y<.0,"reflection")
    await process_frame
    g.sound.stop_all()
    await create_timer(.185).timeout
    print("NIGHT ",count," passed, ",errors," failed")
    quit(int(errors>0))
