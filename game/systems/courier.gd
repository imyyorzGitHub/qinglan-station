extends RefCounted
## An optional second-day helper. While Xiaoman gets on with her own
## errands, the duck visits the actual stops chosen on the hilltop.
const Duck=preload("res://actors/pudding.gd")
const Route=preload("res://systems/rounds.gd")
const REST=.641
const START_ANGLE=2.967
var g
var b
var van
var map=Route.new()
var stage=""
var age=.0
var focus=Vector3.ZERO
var orbit=.0
var launch=.0
var boost=.0
var spring=.0
var aim=.0
var cursor=0
var destination=-1
var track=PackedVector3Array()
var pause=.0
var handling=false
var handled=false
var parcel=.0
var signal_time=.0
var last_text=""
var trip=.0
var elapsed=.0
var wait_for_station=false
var left_at_door=false
var drag_id=-1
var pointer=Vector2.ZERO
var touched=false
var speed=.0
var anchor=Vector3.ZERO
var desk_yaw=.0
var last_stop=-1
var heading_mode=0
var edit_version=0
func setup(game):
    g=game
    b=g.book
    anchor=g.land.at(Route.START.x,Route.START.y)
func ensure():
    if is_instance_valid(van): return
    van=Duck.new()
    g.town.add_child(van)
    van.build(g)
    g.crowd.runner=van
    g.pets.runner=van
    map.nodes(g)
func active():
    return not b.delivery.is_empty()
func offered():
    return b.day>=2 and b.home and b.phase==b.WAIT and not b.ready()
func remaining(key):
    return Route.needed(b,key)
func live():
    return b.day>=2 and b.home
func reset():
    left_at_door=false
    wait_for_station=false
    stage=""
    handling=false
    handled=false
    pause=.0
    track.clear()
    boost=.0
    speed=.0
    parcel=.0
    launch=.0
    elapsed=.0
    signal_time=.0
    clear_touch()
    if not live():
        if is_instance_valid(van): van.hide()
        return
    ensure()
    van.visible=true
    van.position=anchor
    van.rotation.y=REST
    van.nap=not b.departures
    van.petal_time(-1.)
    van.show_items(0)
    van.crank=.0
    van.jump=.0
    van.velocity=.0
    van.root.transform=Transform3D.IDENTITY
    if active():
        var origin=g.land.at(b.delivery[0],b.delivery[1])
        if g.nav.navigable(origin) and origin.distance_to(anchor)<25.:
            van.position=origin
        van.rotation.y=wrapf(b.delivery[2],-PI,PI)
        van.show_items(b.delivery[3])
        if b.delivery[3]&63: van.petal_time(2.)
        map.nodes(g)
        map.paths.clear()
        last_stop=-1
        route_next()
    van.animate(.26)
func hint():
    if active(): return "看看蛋黄到哪儿了"
    if b.ready() or b.phase!=b.WAIT: return "夸夸蛋黄"
    if not b.departures: return "看看发条鸭"
    return "叫蛋黄去取货"
func inspected():
    if g.mode=="parcel" and stage!="plan" and is_instance_valid(van):
        return van.position+Vector3.UP*.491
    return Vector3.INF
func label():
    if active(): return "跟着蛋黄"
    return "外婆的发条鸭" if not b.departures else "请蛋黄取货"
func errand():
    if not active() or destination<0: return ""
    if destination==0: return "蛋黄载着食材回来啦"
    return "蛋黄去"+map.LABELS[destination]+"了"
func guide():
    if not live() or g.mode!="field" or g.modal!="" or not g.hero.grounded: return
    if active(): watch()
    else: g.quest.seek("courier",true)
func say(words,duration=2.41):
    last_text=words
    signal_time=duration
func hello():
    wait_for_station=false
    if not live(): return
    ensure()
    if active():
        watch()
        return
    if not offered():
        van.leap(1.84)
        van.salute()
        g.hero.body.pose("cheer",1.28)
        g.sound.play("flutter",-4.,1.13)
        g.life.fire(van.position+Vector3.UP*.67,13,.32)
        g.tell("收工啦，明早见。",2.75)
        return
    if not map.plan(g):
        g.tell("蛋黄出不了门。给小路腾一点地方吧。")
        return
    g.state("parcel")
    g.banner_time=.0
    g.quest.auto_tag=""
    g.life.stop_trail()
    g.hero.hold_still(.1)
    g.hero.focus=van.position+Vector3.UP*.889
    age=.0
    g.flag("egg")
    van.nap=false
    van.salute()
    van.leap(1.45)
    g.sound.play("tinkle",-5.,1.186)
    if not b.departures:
        stage="locked"
        g.hero.warp(anchor+Vector3(-1.046,.0,.209),1.667)
        g.hero.body.pose("pat",2.5)
        g.hero.focus=van.position+Vector3.UP*1.13
        desk_yaw=REST
        var point=anchor+Vector3(-.456,.579,.0)
        var offset=Vector3(.522,.499,2.753)
        g.lens.staging(point+offset,point,34.,.0 if g.prefs.reduced else .72)
        return
    survey()
func station():
    leave()
    wait_for_station=true
    g.quest.cool=.0
    if not g.quest.seek("home",true): wait_for_station=false
func survey():
    clear_touch()
    stage="plan"
    age=.0
    signal_time=.0
    launch=.0
    aim=.0
    spring=.0
    van.crank=.0
    g.fade=.648
    g.hero.warp(anchor+Vector3(-.959,.0,.963),2.364)
    g.lens.staging(Vector3(-13.25,42.77,12.37),Vector3(-13.18,3.12,.123),32.35,.0)
    g.sound.play("letter",-3.8,1.17)
func change(stop):
    if stage!="plan": return
    if stop==0: map.reset()
    elif stop==-1: map.recommend()
    elif not map.choose(stop): return
    g.sound.play("stamp",-4.,1.12+.066*map.choice.size())
    age=.0
func winder():
    stage="key"
    g.hero.focus=van.position+Vector3.UP*.749
    g.hero.body.pose("pat",1.13)
    van.salute(.47)
    desk_yaw=van.rotation.y
    clear_touch()
    age=.0
    spring=.0
    aim=.0
    launch=.0
    signal_time=.0
    van.spin=.0
    g.fade=.654
    g.lens.staging(anchor+Vector3(-.377,1.034,1.989),anchor+Vector3(-.02,.367,.24),40.9,.0)
    g.sound.play("thud",-6.,1.26)
func wind(delta=1.):
    if stage!="key" or launch>0.: return
    var old=aim
    aim=clampf(aim+delta,.0,float(map.turns()))
    if aim>old and (delta>.5 or int(aim*4.)>int(old*4.)):
        g.sound.play("stamp",-4.,.83+.25*aim/float(map.turns()))
        van.flash=.31
    if aim>=float(map.turns())-.0001: clear_touch()
func key(code):
    var yes=code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
    if code==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    if code==KEY_P: g.picture()
    match stage:
        "locked":
            if yes: station()
        "plan":
            if code>=KEY_1 and code<=KEY_4: change(1+code-KEY_1)
            elif code>=KEY_KP_1 and code<=KEY_KP_4: change(1+code-KEY_KP_1)
            elif code==KEY_R: change(0)
            elif code==KEY_Q: change(-1)
            elif yes: winder()
        "key":
            if yes: wind()
            elif code==KEY_R: survey()
        "follow":
            if code==KEY_SPACE: hop()
            elif code==KEY_R: reverse()
            elif yes or code==KEY_N: leave()
        "home":
            if yes:
                leave()
                g.quest.cool=.0
                g.quest.seek("table",true)
func clear_touch():
    drag_id=-1
    touched=false
func centre():
    return g.lens.cam.unproject_position(van.key.to_global(Vector3(.0,.0,-.098)))
func grab(i,p):
    if drag_id!=-1: return
    if stage=="key" and centre().distance_to(p)<g.get_viewport().get_visible_rect().size.y*.258:
        drag_id=i
        touched=false
        pointer=p-centre()
    elif stage=="follow": hop()
func roll(i,p):
    if i!=drag_id or stage!="key": return
    var ray=p-centre()
    var change_in_angle=pointer.angle_to(ray)
    if pointer.length()>14. and ray.length()>14. and absf(change_in_angle)<1.78 and absf(change_in_angle)>.003:
        wind(absf(change_in_angle)/TAU)
        touched=true
    pointer=ray
func drop(i,cancelled):
    if drag_id!=i: return
    if not touched and not cancelled: wind()
    clear_touch()
func pack():
    if not active() or not is_instance_valid(van): return
    b.delivery[0]=van.position.x
    b.delivery[1]=van.position.z
    b.delivery[2]=van.rotation.y
func dispatch():
    if active() or not offered(): return
    b.delivery=[anchor.x,anchor.z,van.rotation.y,0,map.order.duplicate()]
    trip=.0
    elapsed=.0
    last_stop=0
    speed=.0
    boost=.0
    van.crank=.0
    van.spin=.0
    van.nap=false
    van.show_items(0)
    van.salute()
    van.leap(1.85)
    g.life.fire(van.position+Vector3.UP*.31,13,.611)
    g.sound.play("engine",-8.,1.37)
    g.save_game(false)
    route_next()
    watch()
func watch():
    if not active() or not g.hero.grounded: return
    g.state("parcel")
    g.banner_time=.0
    g.hero.hold_still(.07)
    stage="follow"
    age=.0
    signal_time=.0
    focus=van.position
    orbit=van.rotation.y
    heading_mode=1 if g.prefs.reduced else 0
    g.fade=.63
    shot(.01,true)
func hop():
    if stage!="follow" or pause>0. or boost>.23: return
    if van.leap(2.66):
        boost=1.16
        van.salute(.671)
        g.sound.play("flap",-3.,1.238)
        g.life.impact(van.position,6)
func reverse():
    heading_mode=(heading_mode+1)%3
    g.fade=.67
    shot(.016,true)
func shot(dt,cut=false):
    var height=Vector3.UP*(.449+van.jump*.391)
    var direct=van.basis.z
    var raw=van.position+height
    var target=van.rotation.y+(.0 if heading_mode!=2 else PI)
    orbit=lerp_angle(orbit,target,1.-exp(-dt*2.24))
    focus=focus.lerp(van.position,1.-exp(-dt*14.))
    var look=raw.lerp(focus+height,.67)+direct*minf(.326,speed*.086)
    var offset=-Vector3(sin(orbit),.0,cos(orbit))*3.06+Vector3.UP*1.342
    if heading_mode==0:
        offset+=Vector3(cos(orbit),.0,-sin(orbit))*.782
    elif heading_mode==1:
        offset=Vector3(.446,5.91,3.391)
        look=raw.lerp(focus+height,.72)
    else:
        offset+=Vector3.UP*.251
    # Clear the counter, the girl and the kitten before dropping to
    # axle height. Raise the camera gently on the return journey too.
    if heading_mode!=1:
        var lift=1.-smoothstep(1.14,5.16,van.position.distance_to(anchor))
        offset=offset.lerp(Vector3(1.674,3.073,2.998),lift)
    var wanted=offset.length()
    var direction=offset/wanted
    var short=g.nav.camera_space(look,direction,wanted,true)
    if short<wanted: offset=direction*short
    var where=look+offset
    var zoom=45.74 if heading_mode!=1 else 36.72
    if cut: g.lens.staging(where,look,zoom,.0)
    else: g.lens.track(where,look,zoom)
    g.fairs.clear_view(raw,.756)
func leave():
    clear_touch()
    stage=""
    age=.0
    g.fairs.clear_view()
    g.field(null,.0)
    g.fade=.726
    g.quest.cool=.254
    if active():
        g.tell("蛋黄认得路，忙自己的去吧。",3.2)
    else: van.nap=not b.departures
    g.save_game(false)
func back():
    if stage=="key": survey()
    else: leave()

func route_next():
    if not active(): return
    while b.delivery[4].size() and not remaining(b.delivery[4][0]):
        b.delivery[4].pop_front()
    destination=b.delivery[4][0] if b.delivery[4] else 0
    cursor=0
    handling=false
    handled=false
    pause=.0
    track.clear()
    edit_version=g.nav.revision
    if last_stop>=0 and map.paths.has(last_stop*5+destination) and van.position.distance_to(map.sites[last_stop])<.045:
        track=map.paths[last_stop*5+destination].duplicate()
        track.remove_at(0)
    else:
        track=g.nav.route(van.position,map.sites[destination])
    if track.is_empty():
        # Keep anything already fetched. The standing player can finish on foot.
        abort_round()
func abort_round():
    b.delivery=[]
    parcel=.0
    speed=.0
    van.show_items(0)
    van.position=anchor
    van.rotation.y=REST
    g.galley.refresh()
    if g.mode=="parcel": leave()
    g.tell("小路走不通。蛋黄把取到的东西都带回来了。")
    g.save_game(false)
func stop_at_site():
    handling=true
    speed=.0
    handled=false
    pause=1.83 if destination!=0 else 1.57
    van.salute(.659)
    if destination==0:
        desk_yaw=REST
        if g.mode=="parcel":
            g.hero.body.pose("wave",1.64)
            if g.hero.body.position.distance_to(anchor)<1.85:
                g.hero.warp(anchor+Vector3(-1.057,.0,-.038),1.372)
                g.lens.staging(anchor+Vector3(.798,1.038,2.69),anchor+Vector3(-.427,.76,.0),40.83,.0)
            else:
                g.lens.staging(anchor+Vector3(.83,.976,2.2),anchor+Vector3(-.08,.526,.0),38.67,.0)
            g.fade=.6
            g.fairs.clear_view()
    else:
        var point=g.town.sacks[1].global_position if destination==1 else g.town.green.trees[destination-2].position
        var offset=point-van.position
        desk_yaw=atan2(offset.x,offset.z)
        if not g.loft.active and (g.mode=="parcel" or van.position.distance_to(g.hero.body.position)<8.):
            g.sound.play("thud",-5.2,1.29)
        van.leap(1.716)
func snatch():
    handled=true
    if destination==0:
        unload()
        return
    var report=false
    if destination==1 and not b.milled:
        b.milled=true
        b.delivery[3]|=64
        report=true
        var from=g.town.sacks[1].global_position
        if not g.loft.active: g.life.item("Flour",from,van.load_position(6),.49,.0,.71,1.04)
        g.town.mill_lift.sack.hide()
        say("接住啦，一袋面粉")
    elif destination>1 and remaining(destination):
        var tree=destination-2
        var pair=0
        var unshaken=not b.fell(tree)
        if unshaken and b.shake(tree):
            if not g.loft.active: g.life.harvest(tree)
            g.town.green.fruit[tree].visible=false
        for i in [tree*2,tree*2+1]:
            if i==g.fruit.returning: continue
            if not b.gather(i): continue
            if g.fruit.fetching==i:
                g.fruit.fetching=-1
                g.pets.avoid=false
                g.pets.route.clear()
                g.pets.delay=.62
            pair+=1
            report=true
            b.delivery[3]|=1<<i
            var point=g.fruit.starts[i] if unshaken else g.fruit.world[i].position
            g.fruit.world[i].hide()
            if not g.loft.active: g.life.item("Apricotgold",point,van.load_position(i),.47,.121*(i%2),.413,1.07)
        if pair:
            if van.spring_age<.0: van.petal_time(.0)
            say("叮咚，落进篮子 %d 颗杏"%pair)
    if report:
        parcel=.57
        g.galley.refresh()
        if not g.loft.active and (g.mode=="parcel" or van.position.distance_squared_to(g.hero.body.position)<88.):
            g.sound.play("pat",-2.,1.27)
            g.sound.play("coin",-5.,1.08,.47)
        g.update_hour()
        g.save_game(false)
func unload():
    if g.loft.active:
        van.show_items(0)
        return
    var bits=b.delivery[3]
    for i in 7:
        if bits&(1<<i):
            var end=g.galley.table_target+Vector3(.0,.12,.0)
            g.life.item("Flour" if i==6 else "Apricotgold",van.load_position(i),end,.56,.06*i,1.021,1.01)
    van.show_items(0)
    if g.mode=="parcel" or van.position.distance_squared_to(g.hero.body.position)<103.:
        g.sound.play("letter",-3.8,.99)
        g.sound.play("stamp",-3.,1.14,.46)
    van.salute(1.05)
func finish():
    b.delivery=[]
    van.position=anchor
    van.rotation.y=REST
    van.show_items(0)
    speed=.0
    boost=.0
    handling=false
    g.galley.refresh()
    g.update_hour()
    if g.loft.active:
        left_at_door=true
        g.sound.play("tinkle",-7.,1.11)
    else:
        g.life.fire(anchor+Vector3.UP*.452,22,.66)
    if b.ready() and g.mode in ["field","parcel","garden","sit","photo"]:
        g.sound.music("kitchen")
    if g.mode=="parcel":
        if van.spring_age<.0: van.petal_time(.0)
        stage="home"
        if g.hero.body.position.distance_to(van.position)<1.9:
            g.hero.focus=van.position+Vector3.UP*.64
            g.hero.body.pose("hand",1.83)
        age=.0
        signal_time=.0
        g.sound.play("tinkle",-1.5,1.113)
    elif g.mode=="field":
        g.reward("蛋黄送货到店！")
        g.sound.play("stamp",-2.,1.07)
    g.quest.known=""
    g.save_game(false)
func drive_step(dt):
    var previous=van.position
    var yaw_before=van.rotation.y
    if handling:
        van.rotation.y=lerp_angle(van.rotation.y,desk_yaw,1.-exp(-dt*7.11))
        pause-=dt
        if not handled and pause<1.13: snatch()
        if pause<=.0:
            if destination==0: finish()
            elif remaining(destination) and g.fruit.returning>=0 and (g.fruit.returning>>1)==destination-2:
                # That apricot is in the kitten's mouth. Wait for Maily
                # to give it to Xiaoman rather than duplicating it.
                pause=.13
            else:
                last_stop=destination
                route_next()
    else:
        if edit_version!=g.nav.revision:
            last_stop=-1
            map.paths.clear()
            route_next()
            if not active(): return
        if destination>0 and not remaining(destination):
            last_stop=-1
            route_next()
            if not active(): return
        if cursor>=track.size():
            stop_at_site()
        else:
            var direction=track[cursor]-previous
            direction.y=.0
            var distance=direction.length()
            var turn_target=atan2(direction.x,direction.z) if distance>.001 else van.rotation.y
            var correction=wrapf(turn_target-van.rotation.y,-PI,PI)
            var cruise=4.67 if boost>.0 else 2.94
            var desired=cruise*(1.-.873*smoothstep(.44,1.68,absf(correction)))
            if cursor==track.size()-1: desired=minf(desired,maxf(.41,sqrt(19.31*distance)))
            speed=move_toward(speed,desired,dt*10.13)
            van.rotation.y=wrapf(van.rotation.y+clampf(correction,-dt*6.7,dt*6.7),-PI,PI)
            var movement=minf(distance,speed*dt)
            var next=previous+direction.normalized()*movement
            van.position=g.land.at(next.x,next.z)
            trip+=van.position.distance_to(previous)
            if movement>=distance-.0001: cursor+=1
    var turn=wrapf(van.rotation.y-yaw_before,-PI,PI)
    van.animate(dt,van.position.distance_to(previous),turn,true)
func drive(dt):
    elapsed+=dt
    boost=maxf(.0,boost-dt)
    parcel=maxf(.0,parcel-dt)
    if parcel==.0 and not (destination==0 and handled):
        van.show_items(b.delivery[3])
    var n=ceili(dt/.02777777)
    for i in n:
        if not active(): break
        drive_step(dt/n)
    if active(): pack()
    if stage=="follow" and g.mode=="parcel" and (not handling or destination>0):
        shot(dt)
func tick(dt):
    if not live() or g.mode=="title": return
    if not is_instance_valid(van): reset()
    if wait_for_station and (g.mode!="field" or g.quest.auto_tag!="home"):
        wait_for_station=false
    if left_at_door and g.mode=="field":
        left_at_door=false
        g.reward("蛋黄送货到店！")
        if b.ready(): g.sound.music("kitchen")
    age+=dt
    signal_time=maxf(.0,signal_time-dt)
    if g.mode=="parcel" and stage=="follow":
        g.hero.focus=van.position+Vector3.UP*.659 if g.hero.body.position.distance_to(van.position)<4.6 else Vector3.ZERO
    if active():
        drive(dt)
        return
    var before=van.rotation.y
    if g.mode=="parcel":
        if stage=="key":
            van.rotation.y=lerp_angle(van.rotation.y,START_ANGLE,1.-exp(-dt*10.))
            spring=move_toward(spring,aim,dt*2.46)
            van.crank=-TAU*spring
            if spring>=float(map.turns())-.0002:
                launch+=dt
                if launch>.312: dispatch()
        elif stage=="plan":
            van.rotation.y=lerp_angle(van.rotation.y,START_ANGLE,1.-exp(-dt*6.8))
    else:
        van.rotation.y=lerp_angle(van.rotation.y,REST,1.-exp(-dt*4.74))
        van.nap=not b.departures
        van.crank=move_toward(van.crank,.0,dt*13.)
    van.animate(dt,.0,wrapf(van.rotation.y-before,-PI,PI))
func draw():
    if live() and is_instance_valid(van): van.shadow()
