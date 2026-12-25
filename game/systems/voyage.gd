extends RefCounted
## From the jetty to Lemon Island and back. A departure commits the saved
## position to open water. Docking brings back the same cargo and crew.
const Boat=preload("res://actors/lark.gd")
const Chart=preload("res://systems/sailing.gd")
const Camera=preload("res://world/deck_lens.gd")
const Deck=preload("res://actors/deckwork.gd")
const Cargo=preload("res://systems/freight.gd")
const Shore=preload("res://systems/shore_walk.gd")
const LAUNCH=4.139
const MOORING=4.378
const PORTS=["晴岚港","柠檬屿"]
var g
var b
var h
var ship
var sea=Chart.new()
var shoal=preload("res://actors/silver.gd").new()
var lens=Camera.new()
var pier=Deck.new()
var walk=Shore.new()
var stage=""
var age=.0
var at_port=0
var sign=.0
var distant=false
var out_of_play=0
var message=""
var who=""
var hide_in=.0
var coast_wait=.0
var coast=0
var next_boat=0
var player_home=Vector3.ZERO
var landed=0
var braced=false
var idle_hold=.0
var fresh=false
var skipped=false
var columns=[]
func setup(game):
    g=game
    b=g.book
    h=g.hero
    walk.setup(g)
func logged():
    return g.mode in ["sail","isle"]
func useful():
    return b.home and b.phase in [b.WAIT,b.CLOSED] and not h.body.desired_load and not g.rain.together()
func destination():
    return PORTS[sea.target]
func speech(name,line,interval):
    who=name
    message=line
    hide_in=interval
func visit():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if not useful():
        if not b.home:g.tell("等妈妈的船靠岸，就能一起出海了。")
        elif g.rain.together():g.tell("先和妈妈打伞走完回家的小路吧。")
        else:g.tell("先忙完这一炉，再去码头吧。")
        return
    g.quest.seek("order" if g.provisions.useful() else "sail",true)
func change(next):
    stage=next
    age=.0
    g.hands.reset_press()
func prepare():
    if ship!=null:return
    ship=Boat.new()
    ship.setup(g)
    shoal.setup(g)
    ship.hull.show()
func cargo():
    if not ship:return
    for node in columns:node.queue_free()
    columns.clear()
    for k in b.freight.size():
        var item=Cargo.type_of(b.freight[k])
        var at=Vector3(-.47+.464*k,.089,-.45 if k!=1 else -.513)
        var basket=g.town.kit.make(Cargo.MODELS[item],ship.hull,at,.649*k,1.133 if not item else 1.309)
        columns.append(basket)
func on_shift():
    shoal.reset()
    if not b.home:
        if ship:
            ship.hull.hide()
            ship.wash.clear()
            g.land.sea_mat.set_shader_parameter("lark",Vector4(.0,.0,.0,-1.))
        return
    prepare()
    ship.hull.show()
    at_port=0
    moored(.0)
    cargo()
    walk.restore()
func moored(dt):
    ship.clock(dt,sea.MOOR[at_port],sea.HEAD[at_port],.0,.0,sea.air,.0,.0,.0,.0,.0,1.)
func step(dt):
    if stage=="":
        if not b.home:return
        if not ship:on_shift()
        moored(dt)
        return
    age+=dt
    hide_in=maxf(.0,hide_in-dt)
    if g.mode=="isle":
        moored(dt)
        walk.step(dt)
        return
    if g.mode!="sail":return
    if stage=="board":
        moored(dt)
        pier.balance(g,dt,age,true)
        lens.look_at_pier(g,at_port,true,age/pier.HOP)
        if age>=pier.HOP: push_away()
    elif stage=="cast":
        pier.out(g,dt,age/LAUNCH)
        lens.basin(g,age/LAUNCH,true,dt)
        if age>=LAUNCH: depart()
    elif stage=="helm": sail(dt)
    elif stage=="furl":
        pier.home(g,dt,age/MOORING)
        lens.basin(g,age/MOORING,false,dt)
        if age>=MOORING: stop()
    elif stage=="land":
        moored(dt)
        pier.balance(g,dt,age,false)
        lens.look_at_pier(g,at_port,false,age/pier.EXIT)
        if age>=pier.EXIT: release()
func board(side):
    if (side==0 and not useful()) or (side==1 and g.mode!="isle"): return
    prepare()
    if side==1: walk.leaving()
    else:player_home=g.town.landmarks.sail
    at_port=side
    sea.prepare(side,b.day,g.rain.rain)
    g.state("sail")
    change("board")
    g.toast_time=.0
    g.banner_time=.0
    g.quest.auto_tag=""
    g.life.stop_trail()
    h.hold_still()
    g.pets.route.clear()
    g.pets.checking=.0
    g.pets.visited=Vector3.INF
    ship.secure()
    h.body.seated=false
    h.body.sit_blend=.0
    pier.setup(g,side)
    if pier.start.distance_to(pier.landing)>1.26:
        pier.start=pier.landing
        pier.previous=pier.landing
    moored(.0)
    cargo()
    pier.balance(g,.016,.0,true)
    lens.reset(sea.HEAD[side])
    lens.look_at_pier(g,side,true,.0)
    lens.transition(g,.0)
    g.fade=.76
    g.sound.music("lee")
    g.sound.play("lanyard",-.719,1.074)
    if side==0:
        fresh=g.flag("skipper")
        speech("妈妈","今天换你掌舵。还记得那座柠檬屿吗？" if fresh else "看准浪头，抓好啦！",3.337)
    elif b.freight.size()>0:
        speech("小满","都绑好了。回去给外婆一个惊喜！",3.362)
    else:speech("小满","回家的时候，能绕远一点吗？",3.044)
    g.save_game(false)
func push_away():
    change("cast")
    g.sound.play("hoist",-.283,1.046,.366)
    lens.basin(g,.0,true)
    lens.transition(g,.693)
    if at_port==0 and fresh:speech("小满","你小时候卖汽水的那座！旗子往哪边吹？",3.181)
func depart():
    shoal.reset()
    change("helm")
    lens.reset(sea.yaw)
    trim_view(.474)
    coast=0
    coast_wait=5.9
    if at_port==0 and fresh:
        g.banner("柠檬屿的汽水铺","和妈妈一起，去海的另一边",2.411)
        fresh=false
    hide_in=.0
    g.save_game(false)
func trim_view(duration):
    glimpse(.001,true)
    lens.sail(g,.001,sea,ship,true)
    lens.transition(g,duration)
func glimpse(dt,snap=false):
    ship.clock(dt,sea.center,sea.yaw,sea.speed,sea.helm,sea.wind,sea.fill,sea.trim,sea.reef,sea.strength,sea.cycle,.0)
    ship.serve(dt,sea.helm,sea.speed,sea.strength)
    ship.kitten(dt,sea.speed,sea.helm)
    g.sound.under_way=clampf(sea.speed*.263,.0,1.)
func navigate(port=-1):
    if stage!="helm":return
    if port<0 and sea.traveling:
        sea.cancel()
        speech("小满","我来开！",1.581)
        return
    var to=sea.target if port<0 else port
    if sea.near(sea.center)==to:
        dock(to)
        return
    if not sea.hoist:g.sound.play("hoist",-.7)
    sea.plot(to)
    speech("妈妈","我来带路。你看海吧。",2.983)
func sail(dt):
    var controls=g.hands
    var v=controls.movement()
    var turn=-v.x
    var oar=controls.key(KEY_SPACE) or controls.pad_jump or controls.fan_id!=-1 or v.y<-.38
    var brake=v.y>.396
    if shoal.close_up and (absf(turn)>.21 or brake):
        shoal.release(self)
    if sea.traveling and (absf(turn)>.21 or oar or brake):
        sea.cancel()
        hide_in=.0
    controls.camera_controls(dt)
    var hits=sea.bumps
    var turn_now=sea.tack
    sea.sail(dt,turn,oar,brake)
    if sea.splashed:
        g.sound.play("oar"+str(1+sea.strokes%5),-.63,.934+.087*sin(sea.strokes*1.631))
    if sea.bumps>hits:
        g.sound.play("thud",-6.,.74)
        if hide_in<.081:speech("妈妈","慢一点。转过船头，顺着水流出去。",2.386)
    if turn_now!=sea.tack and sea.reef>.17:g.sound.play("reef",-7.1,1.26)
    if sea.arrived:
        dock(sea.target)
        return
    if sea.headwind>1.923 and g.flag("against"):
        speech("妈妈","正顶着风呢。转一点舵，或者喊我划桨。",3.571)
    if sea.headwind<.31 and coast_wait>.0:coast_wait-=dt
    if coast_wait<=.0 and sea.port<0 and not controls.hidden:
        chitchat()
    shoal.advance(self,dt)
    glimpse(dt)
    lens.sail(g,dt,sea,ship)
    if shoal.close_up:shoal.frame(self)
func chitchat():
    coast_wait=11.17
    if hide_in>.0 or coast>1:return
    if sea.target==1:
        if not b.soda:
            if coast==0:speech("妈妈","看那座红屋顶。我的第一份工就在那儿。",4.)
            else:speech("小满","外婆说，你偷偷给每一杯都加了两片柠檬。",4.5)
        elif coast==0 and g.book.cat_friend:speech("小满","麦粒，你也闻到柠檬香了吗？",3.671)
    else:
        if not b.freight.is_empty():
            if coast==0:speech("小满","回港以后，我给船上的客人做一回点心。",4.032)
            else:speech("妈妈","好。我去告诉他们，来面包房取。",3.468)
    coast+=1
func toggle():
    if stage!="helm":
        skip()
        return
    if sea.port>=0:
        dock(sea.port)
        return
    sea.cancel()
    sea.hoist=not sea.hoist
    g.sound.play("hoist" if sea.hoist else "reef",.0,.97)
    if not sea.hoist and g.flag("dropcloth"):
        speech("妈妈","收好帆了。用桨也能走。",2.716)
func dock(side):
    shoal.reset()
    if side not in [0,1] or stage!="helm":return
    sea.cancel()
    at_port=side
    change("furl")
    hide_in=.0
    pier.setup(g,side)
    pier.center=sea.center
    pier.yaw=sea.yaw
    lens.basin(g,.0,false)
    lens.transition(g,.831)
    g.sound.play("reef",-1.,.917)
    g.sound.play("lanyard",-3.3,1.2,2.939)
    g.save_game(false)
func stop():
    change("land")
    g.sound.under_way=.0
    pier.setup(g,at_port)
    pier.previous=ship.pilot.position
    moored(.0)
    lens.look_at_pier(g,at_port,false,.0)
    lens.transition(g,.677)
    g.sound.play("thud",-4.,.967)
func release():
    var side=at_port
    var mate=ship.captain
    var cat=ship.cat
    ship.cast_off()
    var dest=pier.landing
    h.warp(dest,pier.exit_face)
    h.body.target=Vector3.ZERO
    h.body.terrain=g.nav
    h.body.seated=false
    h.body.sit_blend=.0
    h.body.tea_lean=.0
    h.body.tea_reach=.0
    h.body.smile_override=.0
    h.body.tick(.011,.0)
    g.sound.under_way=.0
    moored(.0)
    if side:
        arrive(dest)
    else:
        change("")
        b.deck=[]
        var crew=g.crowd.people.lan
        mate.position=pier.exit_mother
        mate.rotation=Vector3(.0,pier.exit_face,.0)
        mate.visible=true
        mate.target=Vector3.ZERO
        mate.terrain=g.nav
        mate.tick(.013,.0)
        crew.step=0
        crew.strolling=false
        crew.travel(g.land,g.nav,Vector2(2.84,35.27),1.733,.423)
        var unloaded=Cargo.dock(b)
        cargo()
        if b.cat_friend:
            cat.cat.transform=Transform3D(Basis(Vector3.UP,pier.cat_facing),pier.exit_cat)
            cat.route.clear()
            cat.visited=Vector3.INF
            cat.together=true
            cat.waiting=false
        g.fade=.308
        g.field(.0,.0)
        g.sound.music(g.track_for_shift())
        if unloaded:
            g.provisions.restock()
            g.banner("回到晴岚港","带货到面包房门前，做一份早班船的点心",3.167)
        else:g.banner("晴岚港","风正好，船也系好啦。",2.36)
        g.quest.cool=.31
    hide_in=.0
    g.save_game(false)
func arrive(spot=null):
    g.state("isle")
    at_port=1
    moored(.0)
    change("walk")
    walk.start(spot)
    if spot!=null:
        g.fade=.298
        g.banner("柠檬屿","上坡有间旧汽水铺",2.739)
    g.sound.under_way=.0
func pack():
    if not logged():
        b.deck=[]
        return
    if g.mode=="isle" or (stage in ["furl","land"] and at_port==1):
        var p=h.safe if g.mode=="isle" else g.town.isle.locations.lark
        if not g.nav.navigable(p) or p.z<99.:p=g.town.isle.locations.lark
        b.deck=[Cargo.MEADOW,p.x,p.z,wrapf(h.body.rotation.y,-PI,PI),0,0]
    else:
        var at=sea.center if stage=="helm" else sea.GATES[1-sea.target]
        if stage in ["furl","land"]:
            at=sea.LANDING[at_port]
        b.deck=[Cargo.SEA,at.x,at.y,sea.yaw,int(sea.hoist),sea.target]
func resume():
    var v=b.deck
    if not b.home or v.is_empty():return
    player_home=g.town.landmarks.sail
    sea.prepare(1-int(v[5]),b.day,g.rain.rain)
    g.sound.music("lee")
    if v[0]==Cargo.SEA:
        change("helm")
        g.state("sail")
        ship.secure()
        var p=Vector2(v[1],v[2])
        if sea.distance(p)>=sea.PASSAGE-.02:sea.center=p
        sea.port=sea.near(sea.center)
        sea.yaw=v[3]
        sea.hoist=bool(v[4])
        sea.speed=.0
        sea.reef=1. if sea.hoist else .0
        sea.bearing_wind(.0)
        sea.trim=sea.desired()
        sea.fill=sea.tack*sea.power
        lens.reset(sea.yaw)
        trim_view(.0)
    else:
        arrive()
    cargo()
func skip():
    hide_in=.0
    if stage in ["board","cast"]:depart()
    elif stage in ["furl","land"]:
        pier.setup(g,at_port)
        release()
func back():
    if stage in ["board","cast","furl","land"]:skip()
    elif stage=="helm":
        if shoal.close_up:shoal.release(self)
        else:g.panel("pause")
    else:walk.back()
func key(code):
    if code==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    if code==KEY_P:
        g.picture()
        return
    if g.mode=="isle":
        walk.key(code)
        return
    if stage!="helm":
        if code in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:skip()
        return
    if shoal.close_up:
        shoal.release(self)
        return
    match code:
        KEY_F:shoal.follow(self)
        KEY_SPACE,KEY_W,KEY_UP:sea.row()
        KEY_E,KEY_KP_ENTER,KEY_ENTER:toggle()
        KEY_R:lens.change(g)
        KEY_T:navigate()
        KEY_M,KEY_V:
            sea.cancel()
            sea.target=1-sea.target
            speech("小满","这回去"+destination()+"！",2.231)
