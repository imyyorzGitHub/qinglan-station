extends RefCounted
## The invitation book has a morning on the other side. If Xiaoman is
## in a hurry Pu can finish the entire round, for exactly the same pay.
## When there are no more deliveries the bicycle is still hers to ride.
const Rider=preload("res://actors/pedaller.gd")
const Mail=preload("res://systems/round_sheet.gd")
const Lane=preload("res://systems/postroad.gd")
const BASKET=Vector3(.0,.656,-.451)
const VIEW=[PI,.986,-.334,-1.281]
const LOOK=[.284,.134,.066,.144]
const DIST=[4.44,3.401,3.337,3.83]
var shot=preload("res://actors/morning_view.gd").new()
var vehicle=preload("res://actors/basket_cycle.gd").new()
var driver=Rider.new()
var rolling=preload("res://systems/cycling.gd").new()
var road=Lane.new()
var parcels=preload("res://actors/postboxes.gd").new()
var chorus=preload("res://actors/bell_flight.gd").new()
var fan=preload("res://actors/morning_star.gd").new()
var stopover=Vector3.INF
var g
var hero
var b
var hands
var phase=""
var label=""
var tutor=.0
var boarding_at=Vector3.ZERO
var bearing=.0
var home=Vector3.ZERO
var sign=[]
var tick=.0
var elapsed=.0
var focus=-1
var lane=0
var turning=.0
var old_pitch=.0
var old_radius=.0
var lens_wait=.0
var end_at=Vector3.ZERO
var braking=false
var leaving=false
var answer=false
var last_ring=.0
var kitten:Node3D
var carrying=false
var pet_hold=false
var last_cat=Vector3.ZERO
var handoff=.0
var start_turn=.0
var clink=.0
func setup(game):
    g=game
    hero=g.hero
    b=g.book
    hands=g.hands
    rolling.setup(g.nav)
    road.setup(g.nav,rolling)
    parcels.setup(game,vehicle,road)
func on_bike():return phase!=""
func outside():
    return Mail.occupied(b) and not on_bike() and not vehicle.empty()
func offered():
    return outside() and Mail.permitted(b) and not hero.body.desired_load and not g.scout.active()
func where():
    return rolling.position
func ready():
    return g.mode=="cycle" and phase=="riding" and g.modal=="" and not leaving
func release():
    if sign:g.nav.release(sign)
    sign=[]
func park():
    release()
    sign=g.nav.reserve(where(),Vector2(.231,.838),rolling.yaw,1.037)
func leave_room():
    # Keep the rack out of the way of the bakery and the wheelbarrows.
    var p=where()
    for n in [1.,-1.,2.,-2.,3.,-3.]:
        var q=p+Vector3(.572*signf(n),.0,(absf(n)-1.)*.447-.236).rotated(Vector3.UP,rolling.yaw)
        q=g.land.at(q.x,q.z)
        if g.nav.navigable(q,.293) and absf(p.y-q.y)<.344:return q
    return g.nav.snap(p)
func stop_angle():
    return .341
func available(q,angle):
    if not rolling.passable(q,angle):return false
    for j in [-.474,.0,.714]:
        var p=q+rolling.flat(angle)*j
        if not g.nav.navigable(p,.34):return false
    return true
func default_place():
    var start=road.places[Lane.SHOP]
    var positions=[start,g.land.at(-.917,3.817),g.land.at(-3.08,3.686),g.land.at(1.831,4.486),g.land.at(-3.517,5.614)]
    for q in positions:
        if available(q,stop_angle()):return q
    road.build()
    var p=road.closest(start)
    return g.land.at(p.x*g.nav.CELL,p.y*g.nav.CELL)
func place(p,facing):
    rolling.place(p,facing)
    rolling.turn=-.143
    vehicle.pose(where(),rolling.yaw,rolling.slope,.0,rolling.turn,rolling.metres,rolling.crank,1.)
func save_position():
    if not Mail.occupied(b) or vehicle.empty():return
    b.wheels=[where().x,where().z,rolling.yaw,on_bike()]
func restore():
    if on_bike():discard()
    release()
    stopover=Vector3.INF
    if not Mail.occupied(b):
        fan.restore()
        parcels.restore()
        if vehicle.frame:vehicle.frame.hide()
        return
    if not vehicle.frame:
        vehicle.setup(g)
        kitten=g.town.kit.make("BasketCarrier",vehicle.frame,BASKET)
        fan.setup(g,vehicle.frame)
    else:fan.restore()
    vehicle.frame.show()
    parcels.restore()
    kitten.visible=b.cat_friend and b.doorbells>0
    home=default_place()
    if b.wheels:
        var q=g.land.at(b.wheels[0],b.wheels[1])
        if rolling.passable(q,b.wheels[2]):
            place(q,b.wheels[2])
        else:
            b.wheels=[]
            place(home,stop_angle())
    else:place(home,stop_angle())
    park()
    answer=false
func restore_ride():
    if b.wheels and b.wheels[3] and outside() and Mail.permitted(b):
        begin(true)
        return true
    return false
func fetch():
    if g.modal!="":g.panel("")
    if g.mode!="field" or not outside():return
    if not offered():
        g.tell("先把手里的事忙完，再出发送早餐吧。")
        return
    if where().distance_to(hero.body.position)<1.73:begin()
    else:g.quest.seek("cycle",true)
func morning():
    if not b.run_sheet:return false
    if Mail.open(b):
        var a=where()-hero.body.position
        var bearing0=atan2(a.x,a.z)
        hero.body.rotation.y=bearing0
        g.lens.snap_angle(bearing0+PI+.689,.354,4.953)
        g.lens.pursuit(.0)
        g.banner("第 %d 天   ·   %s"%[b.day,b.fair()[0]],"早餐 %d 袋出炉　·　到账 %d 枚　·　另记账 %d 袋"%[Mail.total(b),Mail.subtotal(b),b.bags%4],3.917)
        g.sound.play("paid",-6.943,1.094,.359)
        g.sound.play("ding",-3.788,1.044,1.413)
        handoff=11.3
    return true
func aside(dt):
    if on_bike() or not outside():return
    fan.step(dt,.0)
    if handoff<=.0 or g.mode!="field":return
    var old=handoff
    handoff=maxf(.0,handoff-dt)
    if old>7.24 and handoff<=7.24 and g.toast_time<=.0:
        var key="去车旁" if g.touch or hands.pad else "按 Y"
        g.tell("阿浦   ·   "+key+"骑我的车吧！",3.548,"你要是忙，剩下几家包在我身上。")
func hint(s,d=2.44):
    label=s
    tutor=d
func begin(resume=false):
    if not offered() or g.mode!="field" or not hero.grounded:return
    if not resume:
        var next_to=leave_room()
        if next_to.distance_to(hero.body.position)>.394:
            if not hero.go(next_to,3.824):
                g.tell("绕到车把这边吧。")
                return
            hero.approach=.081
            g.quest.auto_tag="cycle"
            g.quest.cool=.02
            g.life.route(hero.route)
            return
    if g.fruit.fetching>=0 or g.fruit.returning>=0:
        g.tell("等麦粒回来再走吧。")
        return
    release()
    handoff=.0
    focus=-1
    answer=false
    braking=false
    leaving=false
    lane=0
    tick=.0
    elapsed=.0
    last_ring=.0
    lens_wait=.0
    start_turn=rolling.turn
    clink=.0
    driver.grin=.0
    rise_camera()
    phase="riding" if resume else "mount"
    g.quest.auto_tag=""
    g.gain_time=.0
    g.toast_time=.0
    g.banner_time=.0
    boarding_at=hero.body.position
    bearing=hero.body.rotation.y
    hero.hold_still(.113)
    g.state("cycle")
    shot.release()
    hero.safe=where()
    driver.board(hero.body,vehicle)
    vehicle.decorate()
    road.abort()
    kitten.visible=b.cat_friend and b.doorbells>0
    pet_hold=g.pets.waiting
    if kitten.visible:carry()
    focus=closest()
    if resume:
        rolling.present(vehicle,driver,.04)
        g.lens.snap_angle(rolling.yaw+PI,.278,4.533)
        g.lens.pursuit(.0)
        g.fade=.849
    else:
        g.sound.play("stand",-2.148,1.064,.614)
        g.save_game(false)
    if parcels.cat.target>=0 and Mail.next(b,parcels.cat.target):
        hint("小满　·　第一百袋在%s那儿。听得见车铃吗？"%parcels.BAG[parcels.cat.target],5.917)
    elif Mail.open(b):hint("阿浦　·　第一声送面包，第二声问早！",4.81)
    elif b.vanes==Mail.ALL and road.distance(6)<Lane.ZONE:hint("屋檐下的风铃，听得见我的车铃吗？",4.971)
    else:hint("骑过风车坡，沿着小路去看海吧。",3.122)
func rise_camera():
    old_pitch=g.lens.goal_pitch
    old_radius=g.lens.goal_radius
    turning=.0
    g.lens.can_drift=false
    g.lens.wait_at_mill=.0
func frame(dt):
    var lens=g.lens
    hands.camera_controls(dt)
    lens_wait=maxf(.0,lens_wait-dt)
    var pace=rolling.speed_factor()
    var assembling=phase in ["mount","dismount"]
    var view=lane
    if hands.looking():lens_wait=2.467
    shot.step(self,dt)
    if assembling:
        if phase=="mount":lens.goal_radius=lerpf(lens.goal_radius,3.74,1.-exp(-dt*2.43))
    elif lens_wait<=.0:
        var a=shot.yaw if shot.active else rolling.yaw+VIEW[view]
        var gain=1.-exp(-dt*(6.14 if not g.prefs.reduced else 3.47))
        if view==0 and not shot.active:a+=.203*rolling.swing*smoothstep(.58,2.,absf(rolling.speed))
        var error=wrapf(a-lens.goal_yaw,-PI,PI)
        if absf(error)>2.731 and turning*error<.0 and absf(turning)>1.4:error-=TAU*signf(error)
        var cap=2.684 if g.prefs.reduced else 3.449
        var speed=clampf(error*6.71,-cap,cap)
        turning=move_toward(turning,speed,dt*19.6)
        lens.goal_yaw+=turning*dt
        var lift=clampf(-rolling.slope*.441,-.121,.266) if view==0 else .0
        lens.goal_pitch=lerpf(lens.goal_pitch,shot.pitch if shot.active else LOOK[view]+lift,gain*.624)
        lens.goal_radius=lerpf(lens.goal_radius,shot.distance if shot.active else DIST[view]+.246*pace,gain*.454)
    else:turning=.0
    var camera_aim=Vector3.UP*-.109
    if not assembling and lane==0:camera_aim+=rolling.v_forward*(.344+.18*pace)
    if shot.active:
        camera_aim=camera_aim.lerp(shot.compose(self),shot.weight)
    elif parcels.active() and lane==0 and lens_wait<=.0:
        var bag=parcels.source.global_position
        camera_aim=camera_aim.lerp((bag-hero.body.position-Vector3.UP*.894).limit_length(1.51),.528)
    lens.passenger=lens.passenger.lerp(camera_aim,1.-exp(-dt*5.813))
func change():
    parcels.cat.release(self)
    if not ready():return
    lane=(lane+1)%4
    lens_wait=.0
    if g.prefs.reduced:
        g.lens.snap_angle(rolling.yaw+VIEW[lane],LOOK[lane],DIST[lane])
        g.lens.pursuit(.0)
        g.fade=.34
    g.sound.play("tuck",-8.314)
func carry():
    carrying=true
    g.pets.waiting=true
    last_cat=g.pets.cat.position
    g.pets.route.clear()
    g.pets.cat.visible=true
    g.sound.play("mew",-4.23,1.169,.327)
func let_out():
    if not carrying:return
    var pet=g.pets
    carrying=false
    pet.waiting=pet_hold
    pet.cat.basis=Basis(Vector3.UP,rolling.yaw)
    pet.cat.position=g.nav.snap(where()-rolling.v_forward*1.166)
    pet.speed=.0
    pet.back.position=Vector3.UP*.207
    pet.cat.scale=Vector3.ONE
    pet.route.clear()
    pet.checking=.0
    pet.avoid=false
func kitten_pose():
    if not on_bike() or not carrying:return
    var pet=g.pets
    var k=smoothstep(.0,1.114,elapsed) if phase=="mount" else 1.
    var turn=.16*sin(tick*1.861)
    var t=vehicle.frame.global_transform*Transform3D(Basis(Vector3.UP,PI+turn)*Basis(Vector3.BACK,rolling.bank*.48),BASKET+Vector3(.0,.052,-.01))
    if k<1. and not g.prefs.reduced:
        var from=last_cat
        if from.distance_to(where())>2.876:from=where()-rolling.v_forward*.978
        t.origin=from.lerp(t.origin,k)+Vector3.UP*(.369*sin(k*PI))
    pet.cat.global_transform=t
    pet.back.position.y=.179+.004*sin(2.897*tick)+.003*rolling.bump
    pet.back.rotation=Vector3(-.066,.0,.0)
    var flinch=clampf(last_ring-.476,.0,.486)
    var tilt=-rolling.bank*.83
    pet.face.rotation=Vector3(-.034+.11*cos(tick*2.49)-flinch*.52,.54*sin(tick*1.559)+turn+rolling.turn,tilt+.066*cos(tick*3.71))
    pet.tail.rotation=Vector3(.423+.117*sin(tick*3.612),1.14+.231*sin(tick*2.3),.146*sin(tick*1.23))
    pet.mien.desire=smoothstep(.081,.192,flinch)
    pet.mien.love=.22
    pet.mien.fleck=.32+flinch
    pet.mien.attention=Vector3.INF
    for j in pet.ears.size():pet.ears[j].rotation.z=(1. if j==0 else -1.)*(.037+.186*pow(maxf(.0,sin(tick*4.17+j*1.3)),9.))
    for j in pet.feet.size():
        pet.feet[j].rotation.x=.0
        pet.feet[j].position.y=.192 if j%2==0 else .198
func closest():
    var k=Lane.SHOP
    var best=INF
    for j in 6:
        if not Mail.next(b,j):continue
        var p=road.distance(j)
        if p<best:
            k=j
            best=p
    return k
func cycle_focus():
    if not ready() or parcels.active():return
    var i=focus
    for j in 7:
        i=posmod(i+1,7)
        if i==Lane.SHOP or Mail.next(b,i):break
    select(i)
func select(i):
    if not ready() or answer or parcels.active() or i<0 or i>Lane.SHOP:return
    if i!=Lane.SHOP and not Mail.next(b,i):return
    focus=i
    road.abort()
    g.life.stop_trail()
    g.sound.play("notepaper",-4.612,1.086)
func reachable():
    var j=closest()
    if j<6 and road.distance(j)<Lane.ZONE:return j
    return -1
func guide():
    if not ready() or parcels.active():return
    parcels.cat.release(self)
    if road.waiting:
        road.abort()
        g.life.stop_trail()
        hint("车把交给你啦。",1.42)
        return
    if focus==-1:focus=closest()
    if focus<6 and road.distance(focus)<Lane.ZONE:
        ring()
        return
    if not road.guide(focus):
        hint("推到宽一点的路上，再试着找路吧。")
        return
    g.sound.play("tuck",-2.57,.961)
    lane=0
    lens_wait=.0
    g.life.route(road.trail)
    tutor=.0
func call_at():
    if not ready() or answer or road.waiting or fan.pending>=0 or not b.run_sheet or b.run_sheet[2]:return -1
    if parcels.active():
        return -1 if Mail.answered(b,parcels.spot) else parcels.spot
    if reachable()>=0:return -1
    # There is no timing challenge. Even if an early downhill brake took
    # her past the post, the answer is available until she rides on.
    if stopover!=Vector3.INF and where().distance_squared_to(stopover)<.24 and parcels.who>=0 and not Mail.answered(b,parcels.who):
        return parcels.who
    var nearest=Lane.ZONE
    var result=-1
    for i in 6:
        if not (b.run_sheet[1]&(1<<i)) or Mail.answered(b,i):continue
        var gap=road.distance(i)
        if gap<nearest:
            nearest=gap
            result=i
    return result
func ring():
    if not ready():return
    var again=call_at()
    if again>=0:
        last_ring=.856
        driver.ring=1.
        g.sound.play("ding",-3.117,1.243)
        if parcels.active():
            fan.pending=again
            driver.grin=.749
        elif fan.receive(again,parcels.boxes[again]):
            driver.grin=.94
            shot.follow_letter(g,self,again)
            g.save_game(false)
        return
    if parcels.cat.command(self):return
    if last_ring>.0 or parcels.active():return
    last_ring=1.083
    driver.ring=1.
    g.sound.play("ding",-2.138,1.+.019*sin(tick))
    var i=reachable()
    if i<0:
        fan.blow()
        chorus.send(self)
        for resident in g.crowd.people.values():
            if resident.actor.visible and where().distance_to(resident.actor.position)<5.94:
                resident.actor.pose("wave",1.387)
                resident.greeting=1.473
        return
    if not parcels.let_fly(i):return
    road.abort()
    g.life.stop_trail()
    focus=i
    tutor=.0
    if absf(rolling.speed)<.068:shot.arrive(g,self,i)
func register(i):
    stopover=where()
    if fan.pending==i and fan.receive(i,parcels.boxes[i]):shot.follow_letter(g,self,i)
    fan.pending=-1
    driver.grin=.963
    driver.gaze=Vector3.ZERO
    focus=closest()
    if not Mail.open(b):
        if b.doorbells==63 and g.flag("all_ribbons"):hint("六家屋檐都响过你的铃了。",4.146)
        elif not carrying and b.cat_friend:hint("全送到啦。下趟把麦粒也带上吧。",3.731)
        else:hint("篮子空了。接下来想去哪儿，就去哪儿。",3.771)
        g.sound.play("chime",-6.73,1.173,.41)
    g.save_game(false)
func halt():
    road.abort()
    g.life.stop_trail()
    hero.velocity=Vector3.ZERO
    hero.actual_speed=.0
    g.sound.ratchet=.0
func discard():
    halt()
    release()
    let_out()
    restore_body()
    parcels.cancel()
    fan.restore()
    hands.clear()
func restore_body():
    parcels.cat.release(self)
    chorus.finish(self)
    driver.step_off()
    shot.release()
    g.lens.can_drift=not g.prefs.reduced
    g.lens.goal_pitch=old_pitch
    g.lens.goal_radius=old_radius
    g.lens.passenger=Vector3.ZERO
    phase=""
    tutor=.0
    leaving=false
    answer=false
func finish():
    let_out()
    restore_body()
    hero.warp(end_at,rolling.yaw)
    hero.actual_speed=.0
    hero.body.tick(.043,.0)
    g.quest.cool=.414
    g.quest.current=""
    hands.clear()
    g.field(null,.376)
    save_position()
    g.save_game(false)
func stop():
    if not ready():return
    parcels.cat.release(self)
    road.abort()
    g.life.stop_trail()
    chorus.finish(self)
    leaving=true
    answer=false
    tutor=.0
    if absf(rolling.speed)>1.37:g.sound.play("cable",-2.937,.947)
func unload():
    if not ready() or parcels.active() or not Mail.open(b):return
    parcels.cat.release(self)
    if not answer:
        answer=true
        road.abort()
        g.life.stop_trail()
        g.sound.play("letter",-2.477)
        return
    if Mail.entrust(b):
        parcels.restore()
        focus=Lane.SHOP
        hint("阿浦   ·   剩下的我来送，车子你留着骑吧。",3.847)
        g.sound.play("ding",-6.664,1.23,.19)
        g.save_game(false)
    answer=false
func changeover(dt):
    var up=phase=="mount"
    var u=smoothstep(.0,Rider.MOUNT,elapsed)
    var k=u if up else 1.-u
    var lock=lerpf(start_turn if up else -.143,.0,smoothstep(.066,.681,k))
    var prop=1.-smoothstep(.38,.72,k)
    rolling.turn=lock
    vehicle.pose(where(),rolling.yaw,rolling.slope,.0,lock,rolling.metres,rolling.crank,prop)
    driver.step(dt,.0,.0,k,.0)
    var step_to=smoothstep(.0,.227,k)
    if step_to<1.:
        var standing=Transform3D(Basis(Vector3.UP,bearing if up else rolling.yaw)*driver.height,boarding_at if up else end_at)
        var body=hero.body
        body.global_transform=standing.interpolate_with(body.global_transform,step_to)
    if u>=1.:
        if up:
            phase="riding"
            elapsed=.0
        else:finish()
func dismount():
    halt()
    park()
    end_at=leave_room()
    # Parking by the edge of a bridge must never close the only way home.
    if not g.nav.navigable(end_at,.269) or not g.nav.preserved(end_at):
        release()
        leaving=false
        hint("这里要留给行人过。再往前骑一点吧。",2.867)
        return
    phase="dismount"
    elapsed=.0
    g.sound.play("stand",-2.948,.916,.441)
func operate(dt):
    var v=hands.movement()
    var sprint=hands.key(KEY_SHIFT) or hands.pad_sprint or hands.sprint_touch
    var manning=v.length_squared()>.019
    if road.waiting and manning:
        road.abort()
        g.life.stop_trail()
    var running=road.waiting
    var old_speed=rolling.speed
    var ease=leaving or answer or parcels.active()
    if running:
        var stick=road.steering(dt)
        rolling.step(dt,stick.x,stick.y,false,stick.z>.5)
        if road.final or road.trouble:
            g.life.stop_trail()
            if road.trouble:hint("前头有点挤。扶稳车把，试着再来一次。")
            elif focus==Lane.SHOP:
                if b.vanes==Mail.ALL and not Mail.open(b):hint("屋檐下的风铃，听得见我的车铃吗？",5.291)
                else:hint("到家啦，下车歇一歇吧。")
            else:
                shot.arrive(g,self,focus)
                hint("朝小红旗按一下车铃。")
    elif ease:rolling.step(dt,.0,.0,false,true)
    else:rolling.step(dt,-v.y,-v.x,sprint)
    g.sound.ratchet=rolling.speed_factor()*(1.-.61*rolling.effort)
    clink=maxf(.0,clink-dt)
    if rolling.clunk>.0 and clink<=.0:
        clink=.92
        g.sound.play("thud",-4.43,.918)
    if not ease and not running and not braking and v.y>.062 and old_speed>1.583:g.sound.play("cable",-3.56,.943+.182*rolling.speed_factor())
    braking=rolling.braking>.01
    if rolling.stuck>.56 and manning and tutor<=.0:
        hint("往后退一点，停好也能转车把。",2.414)
    driver.grin=maxf(.0,driver.grin-dt*.743)
    if parcels.active() and not parcels.released and absf(rolling.speed)<.018:shot.arrive(g,self,parcels.spot)
    driver.follow(parcels)
    if chorus.active:
        driver.gaze=chorus.home
        driver.grin=maxf(driver.grin,.676)
    if absf(rolling.speed)<.28 and not parcels.active() and (fan.who>=0 or fan.gleam>=0):
        var q=fan.sweep if fan.who>=0 else 1.
        var look_back=smoothstep(.193,.855,q)*(1.-smoothstep(.371,.786,fan.settled))
        var note=fan.wings[fan.who].global_position if fan.who>=0 else fan.hub.global_position
        var near=vehicle.frame.to_local(note)
        # Follow the paper over the left shoulder without switching the
        # sign of the head turn as it passes behind the rider.
        near.x=lerpf(near.x,maxf(.574,near.x),smoothstep(.29,.594,q))
        near.z=maxf(near.z,.0)
        driver.gaze=vehicle.frame.to_global(near)
        driver.straighten=.843*look_back
    rolling.present(vehicle,driver,dt)
    vehicle.squash(dt,tick,rolling.effort,rolling.bump)
    hero.actual_speed=absf(rolling.speed)
    hero.velocity=rolling.v_forward*rolling.speed
    hero.safe=where()
    if leaving and not parcels.active() and absf(rolling.speed)<.021 and rolling.boarded<.002 and absf(angle_difference(rolling.crank,Rider.READY))<.046 and absf(rolling.turn)<.027:
        dismount()
func step(dt):
    if not on_bike():return
    tick+=dt
    elapsed+=dt
    tutor=maxf(.0,tutor-dt)
    last_ring=maxf(.0,last_ring-dt)
    if phase=="riding":operate(dt)
    else:changeover(dt)
    if not on_bike():return
    fan.step(dt,rolling.speed)
    var delivered=parcels.step(dt)
    if delivered>=0:register(delivered)
    frame(dt)
    chorus.step(self,dt)
    parcels.cat.step(self,dt)
func aim_point():
    if parcels.cat.watching:return parcels.cat.face.global_position
    if chorus.looking:return chorus.home
    if shot.active:return shot.aim
    return hero.body.position+Vector3.UP*.97
func draw():
    if vehicle.empty():return
    vehicle.shade_road()
    parcels.draw()
    fan.draw()
func back():
    if not ready():return
    if parcels.cat.watching:
        parcels.cat.release(self)
        return
    if answer:
        answer=false
        return
    if road.waiting:
        guide()
        return
    stop()
func command(name):
    if name=="back":
        back()
        return
    if not ready():return
    if answer:
        if name=="entrust":unload()
        return
    match name:
        "entrust":unload()
        "leave":stop()
        "guide":guide()
        "next":cycle_focus()
        "ring":ring()
        "paw0","paw1","kitten","chime":
            if parcels.cat.watching:parcels.cat.command(self,["paw0","paw1","kitten","chime"].find(name))
        "view":change()
        "reset":
            shot.release()
            lane=0
            lens_wait=.0
            g.lens.aligning=true
        "book":g.panel("ledger")
        "photo":g.picture()
        "pin":g.picture(true)
        _:
            if name.is_valid_int():select(name.to_int())
func press(code):
    if answer:
        if code in [KEY_E,KEY_X,KEY_ENTER,KEY_SPACE]:unload()
        elif code==KEY_BACKSPACE:back()
        return
    if code>=KEY_1 and code<=KEY_7:
        select(code-KEY_1)
        return
    match code:
        KEY_X:command("entrust")
        KEY_E,KEY_ENTER:command("leave")
        KEY_T:command("guide")
        KEY_F,KEY_TAB:command("next")
        KEY_SPACE:command("ring")
        KEY_R:command("reset")
        KEY_V:command("view")
        KEY_P:command("photo")
        KEY_Q:command("pin")
        KEY_B:command("book")
func pad(button):
    if answer:
        if button==JOY_BUTTON_A:unload()
        elif button==JOY_BUTTON_B:back()
        return
    match button:
        JOY_BUTTON_Y:command("guide")
        JOY_BUTTON_X:command("ring")
        JOY_BUTTON_A:command("leave")
        JOY_BUTTON_B:back()
        JOY_BUTTON_DPAD_LEFT:command("entrust")
        JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_DPAD_RIGHT:command("next")
        JOY_BUTTON_RIGHT_STICK:command("pin")
        JOY_BUTTON_LEFT_STICK:command("reset")
        JOY_BUTTON_DPAD_UP:command("view")
        JOY_BUTTON_DPAD_DOWN:command("book")
