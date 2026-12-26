extends RefCounted
## World interactions and the immediate consequences of a shift. Tap a
## three-dimensional prop or walk up to it. Keyboard and touch use the
## same conditions, including cash, inventory and the water connection.
const Book=preload("res://systems/bakery.gd")
const Tale=preload("res://systems/tale.gd")
const BASE=["parlour","pigeon","postoffice","kite","lantern","fountain","petals","order","sail","dock","source","mill","table","oven","counter","bell","home","apricot0","apricot1","apricot2","tower","light","platform0","platform1","platform2"]
const RANGE={"parlour":1.71,"pigeon":1.698,"postoffice":1.993,"kite":1.834,"zhu":1.63,"lantern":1.589,"fountain":1.619,"petals":1.516,"cycle":2.062,"tide":1.838,"lunch":1.681,"order":1.94,"sail":1.766,"swallows":.941,"courier":1.87,"fair":1.98,"dock":2.27,"source":2.53,"mill":2.22,"table":1.82,"oven":1.44,"counter":1.95,"bell":1.57,"home":1.74,"cat":1.86,"ferry":4.09,"tower":2.16,"light":2.1,"platform0":2.84,"platform1":2.84,"platform2":2.84}
const HINTS={"dock":"找陶叔","source":"转动木槽","mill":"取面粉","table":"在案板上做面包","oven":"送进石炉","counter":"开窗营业","bell":"装回铃舌","home":"回家","cat":"摸摸麦粒","ferry":"妈妈！","tower":"看看风车","light":"望向外海","recover":"收回摆件"}
var g
var town
var hero
var nav
var land
var book
var pets
var crew
var lens
var fruit
var pluck=preload("res://actors/scrump.gd").new()
var dial=preload("res://systems/turntable.gd").new()
var shore=preload("res://actors/beachcomber.gd").new()
var harvester=preload("res://actors/harvester.gd").new()
var galley
var yard
var sound
var life
var current=""
var goal=""
var label=""
var hint=""
var auto_tag=""
var known=""
var distance=.0
var held=.0
var cast_tag=""
var zones=[]
var cool=.0
var action=""
var buoy=-1
var pose_time=.0
var pose_span=.0
var hot=.0
var stovetop=.0
var close_after=.0
var welcome=""
var sold_time=.0
var last_key=""
var last_name=""
var last_price=0
var buy_kind=-1
var next_note=.0
var seen=0
var hovered=-1
var tapped=0
var lock_delay=.0
var step_bounce=.0
var gone=false
var grace=.0
var clap_done=.0
var front_door=Vector3.ZERO
var request=""
var trail_angle=.0
var kick=.0
var shelf=0
var selected_slot=0
var left_home=false
var walk_guide=Vector3.INF
var wind_spot=-1
var use_travel=false
var first_wave=.0
var hud_message=""
var headline=""
var ambient=""
var pending=""
var reminder=""
var idle_t=.0
var near_kind=""
var shelf_items=[]
var overhead=""
var greet_time=.0
func setup(parent):
    g=parent
    town=g.town
    hero=g.hero
    nav=g.nav
    land=g.land
    book=g.book
    pets=g.pets
    crew=g.crowd
    lens=g.lens
    fruit=g.fruit
    galley=g.galley
    yard=g.yard
    sound=g.sound
    life=g.life
    dial.setup(self)
func point(key):
    if key=="parlour":return g.salon.door()
    if key=="pigeon":return land.at(g.posthouse.STREET.x,g.posthouse.STREET.y)
    if key=="postoffice":return g.posthouse.stay
    if key=="zhu":return g.sands.kid.position
    if key=="cycle":return g.milk.where()
    if key=="tide":return g.cove.target()
    if key=="lunch":return g.patio.table.stand.position
    if key=="order":return town.landmarks.table
    if key=="table" and book.ready():return galley.table_pos
    if key=="courier": return g.courier.van.position if is_instance_valid(g.courier.van) else g.courier.anchor
    if key=="shell":
        var j=yard.find_shell()
        return yard.places[j] if j>=0 else town.landmarks.quay
    if key=="recover":
        return yard.pieces[-1].position if yard.pieces else town.landmarks.home
    if key.begins_with("shell"): return yard.places[int(key.substr(5))]
    if key.begins_with("apricot"):
        var j=int(key[-1])
        if book.fell(j):
            var b=fruit.nearest(j)
            if b>=0: return fruit.spot(b)
        return town.green.trees[j].position
    if key.begins_with("gift"):
        var j=int(key.substr(4))
        return yard.pieces[j].position if j<yard.pieces.size() else hero.body.position
    if key=="cat": return pets.cat.position
    if key=="home" and not book.home: return crew.where("lin").position
    if key=="ferry": return crew.where("lan").position
    if key.begins_with("say_"): return crew.where(key.substr(4)).position
    if key=="dock": return crew.where("tao").position
    return town.landmarks.get(key,hero.body.position)
func goal_spot(key):
    if key=="table" and book.ready():return galley.rim.approach(galley)
    if key=="parlour":return g.salon.door()
    if key=="pigeon":return land.at(1.86,2.02)
    if key=="postoffice":return g.posthouse.stay+Vector3(.543,.0,.984)
    if key in ["zhu","kite"]:return g.sands.place()
    if key=="cycle":return g.milk.leave_room()
    if key=="tide":return g.cove.place()
    if key=="lunch":return g.patio.table.floor_at(Vector3(.777,.0,1.784))
    if key=="courier": return g.courier.anchor+Vector3(-1.01,0.,.413)
    if key=="dock" and not book.rang: return town.landmarks.dock
    if key=="ferry": return land.at(2.657,32.396)
    if key.begins_with("apricot") and not book.fell(int(key[-1])): return town.landmarks[key]
    if key.begins_with("say_") or key=="cat" or key=="dock" or key.begins_with("gift") or key=="recover":
        var dir=hero.body.position-point(key)
        dir.y=.0
        var pace=1.81 if key=="say_gu" and g.painter.available() else .92
        return nav.snap(point(key)+dir.normalized()*pace)
    if key=="home": return land.at(-4.57,-.37)
    return point(key)
func station(key):
    if key=="parlour":return g.salon.door()+Vector3(.0,1.11,-1.23)
    if key=="pigeon":return g.posthouse.atop+Vector3.UP*.061
    if key=="postoffice":return g.posthouse.stay+Vector3.UP*1.164
    if key=="kite":return g.sands.head()
    if key=="zhu":return point(key)+Vector3.UP*.927
    if key=="lantern":return g.lantern.art.root.to_global(g.lantern.art.FRAME)
    if key=="fountain":return g.fizz.art.where(Vector3(.0,1.26,.146))
    if key=="petals":return town.petal_bench.global_position+Vector3.UP*.091
    if key=="cycle":return point(key)+Vector3.UP*.872
    if key=="tide":return g.cove.target()+Vector3.UP*.163
    if key=="lunch":return point(key)+Vector3.UP*.564
    if key=="order":return galley.table_target+Vector3(.0,-.457,.391)
    if key=="sail":return Vector3(7.336,1.089,35.141)
    if key=="swallows": return g.rain.face_of_mobiles()
    if key.begins_with("platform"): return town.line.labels[int(key[-1])]+Vector3.UP*1.97
    var p=point(key)
    if key.begins_with("shell"): return p+Vector3.UP*.14
    if key.begins_with("apricot"):
        return p+Vector3.UP*(.21 if book.fell(int(key[-1])) else 1.41)
    if key=="cat": return p+Vector3.UP*.36
    if key=="courier": return p+Vector3.UP*.46
    if key.begins_with("gift"): return p+Vector3.UP*.69
    if key.begins_with("say_"): return p+Vector3.UP*1.12
    match key:
        "table": return galley.table_target+Vector3.UP*.14
        "oven": return galley.oven_target+Vector3.UP*.156
        "counter": return galley.window_pos+Vector3.UP*1.4
        "bell": return town.bell.global_position-Vector3.UP*.21
        "mill": return town.sacks[1].global_position+Vector3.UP*.29
        "tower": return land.at(6.56,-18.89,3.51)
        "light": return land.at(25.38,14.42,3.43)
        "source": return town.race.ROOT+Vector3(.91,.28,.73)
        "dock","ferry": return p+Vector3.UP*1.31
        "home": return crew.eye("lin") if not book.home else land.at(-5.15,-2.26,1.19)
    return p+Vector3.UP*1.31
func marker(key):
    var h=.49
    if key in ["dock","ferry","home"] or key.begins_with("say_"): h=.92
    if key.begins_with("apricot") and not book.fell(int(key[-1])): h=.44
    if key=="source": h=.88
    return station(key)+Vector3.UP*h
func verb(key):
    if key=="parlour":return "等船的小客厅"
    if key=="pigeon":return g.homing.verb()
    if key=="postoffice":return "看看南风邮局"
    if key in ["kite","zhu"]:return g.sands.mark() if key=="kite" else "跟阿珠放风筝"
    if key=="lantern":return g.lantern.sign()
    if key=="fountain":return g.fizz.sign()
    if key=="petals":return "做一枚胸花" if book.home else "换一束花" if book.bouquet else "给妈妈做朵花"
    if key=="cycle":return "骑车送早餐" if g.milk.Mail.open(book) else "骑车去兜风"
    if key=="tide":return "看望寄居蟹" if book.neighbours==3 else "给寄居蟹撑伞" if g.cove.available() else "看看螺壳"
    if key=="lunch":return "在树下摆长桌"
    if key=="order":return "做早班船的点心"
    if key=="sail":return "和妈妈出海"
    if key=="swallows": return "逗逗小布燕"
    if key=="say_lan" and g.rain.offer(): return "和妈妈撑一把伞"
    if key=="courier": return g.courier.hint()
    if key=="fair": return g.fairs.label() if g.fairs.after_close() else "看看"+g.fairs.label()+"的请柬"
    if key.begins_with("platform"): return ("乘纸鸢号" if book.wind_car else "看站牌")+"  ·  "+town.line.STOPS[int(key[-1])]
    if key.begins_with("shell"): return "拾陶贝"
    if key.begins_with("apricot"):
        var j=int(key[-1])
        if not book.water: return "看看卷起的叶子"
        if book.fell(j): return "捡杏子"
        if pluck.near(g,hero.body.position)>=0: return "摇杏树  ·  也可以跳摘"
        return "摇杏树"
    if key.begins_with("gift"):
        var j=int(key.substr(4))
        if j>=book.purchases.size(): return ""
        if j==book.hive_at() or (book.purchases[j][0] in [1,2,3] and g.bees.can_water(j)): return g.bees.verb(j)
        return ["坐下歇一会","闻闻雏菊","闻闻花香","闻闻紫穗花","打开邮筒","在伞下乘凉","和妈妈喝茶"][int(book.purchases[j][0])]
    if key=="say_lin" and book.phase==Book.PACKED and not book.home:return "让外婆瞧瞧烤盘"
    if key=="say_pu" and g.film.palms.within_reach(g):return "和阿浦盖邮戳"
    if key=="say_gu" and g.painter.ready():return "走进顾先生的画"
    if key.begins_with("say_"):
        return "和%s聊聊"%crew.ALIASES[key.substr(4)]
    match key:
        "dock":
            if not book.delivered: return "递上海盐包"
            if book.can_pay(): return "付十枚贝币，修风铃"
            if book.short_by()>0 and book.earned>=book.short_by(): return "用陶贝补齐铜料"
        "bell":
            if book.rang: return "轻轻摇铃"
            if not book.repaired: return "看看风铃"
        "home":
            if book.home: return "回阁楼休息" if book.phase==Book.CLOSED else "上楼看看"
            return "和外婆说话"
        "table":
            if book.phase==Book.PACKED: return "放下烤盘，换个配法"
            if not book.ready(): return "看看还缺什么"
        "oven":
            if book.phase!=Book.PACKED: return "看看炉子"
        "counter":
            if book.phase==Book.OPEN: return "回到窗口"
            if book.home and book.phase in [Book.WAIT,Book.CLOSED]:return "装扮面包房"
            if book.phase!=Book.BAKED: return "看看价格牌"
        "mill":
            if not book.water: return "看看水轮"
    return HINTS.get(key,"走近")
func available(key):
    if key=="parlour":return auto_tag=="parlour" and g.salon.available()
    if key=="pigeon":return g.homing.available()
    if key=="postoffice":return book.home and not hero.body.desired_load
    if key in ["kite","zhu"]:return g.sands.available()
    if key=="lantern":return g.lantern.available() or book.delivered and not book.home
    if key=="fountain":return g.fizz.available() or book.delivered and not book.home
    if key=="petals":return g.blooms.offered()
    if key=="order":return g.provisions.useful()
    if key=="sail":return g.voyage.useful()
    if key.begins_with("apricot"): return not book.picked[int(key[-1])]
    if key=="mill": return not book.milled
    if key=="source": return not book.water
    if key=="oven": return book.phase<=Book.PACKED
    if key=="table": return book.phase<=Book.PACKED
    if key=="counter": return book.home or book.phase!=Book.CLOSED
    if key=="home": return book.phase in [Book.CLOSED,Book.WAIT] if book.home else not crew.waiting
    if key=="bell":
        if book.rang:return not hero.body.desired_load
        return book.repaired or not book.delivered
    return true
func priority(key,dist):
    if key=="pigeon":return 1.07 if dist>1.116 else 1.78
    if key=="postoffice":return 1.894
    if key=="kite":return 3.24
    if key=="zhu":return 1.774
    if key=="lantern":return 3.192 if book.home else .868
    if key=="fountain":return 3.246 if book.home else 1.023
    if key=="petals":return 3.27
    if key=="cycle":return 2.933
    if key==g.scout.focus and g.scout.kept>.0:return 7.611
    if key=="tide":return 3.22
    if key=="lunch":return 4.78
    if key=="order":return 4.144
    if key=="sail":return 3.869
    if key==goal: return 6.
    if key=="swallows": return 1.67
    if key=="courier": return 1.21 if g.courier.offered() else -1.01
    if key=="fair": return 3.1 if g.fairs.after_close() else .0
    if key.begins_with("shell") and goal=="shell": return 6.
    if key.begins_with("shell"): return 2.2
    if key.begins_with("gift"): return 2.16 if int(key.substr(4))==book.table_at() else 1.49
    if key=="say_lan" and g.rain.offer() and book.milled: return 1.95
    if key=="say_lan" and g.rain.together(): return -2.96
    if key=="say_pu" and dist<1.923 and g.film.palms.calling>.0 and g.film.palms.available(g):return 1.716
    if key.begins_with("say_"):
        # Do not offer idle conversation with a passer-by the camera
        # has faded out. Keep their map, tap and explicit invitations.
        var neighbour=crew.people[key.substr(4)]
        if neighbour.screened and neighbour.pacing() and key!=auto_tag:
            return -INF
        return -.34
    if key=="cat":
        # During the brief look back, let E answer the meow even if a
        # neighbour is closer behind us. A deliberate call still wins.
        if pets.leaves and pets.leaves.breeze.calling():return 1.69
        return 1.31 if dist<1.1 and not book.pet_today else -.81
    if not book.delivered and key in ["oven","table","counter"]: return -.93
    if key.begins_with("apricot") and book.water: return 2.31
    if key=="bell":
        if not book.repaired:return -.63
        if book.rang and dist<.63:return 1.957
    return .0
func reach(k,fallback):
    if k=="cat" and pets.leaves and pets.leaves.state=="run":return 2.237
    if k.begins_with("gift") and int(k.substr(4))==book.table_at():return 2.16
    return RANGE.get(k,fallback)
func focus_targets():
    current=""
    var best=-INF
    var p=hero.body.position
    var dir=hero.body.basis.z
    zones.clear()
    if p.distance_squared_to(g.cove.target())<529.:zones.append("tide")
    if g.sands.awake and g.sands.available():zones.append("zhu")
    for k in BASE:
        if available(k): zones.append(k)
    if book.rang and not book.home: zones.append("ferry")
    if g.rain.covered and not hero.body.desired_load: zones.append("swallows")
    if g.fairs.announced(): zones.append("fair")
    if g.courier.live() and is_instance_valid(g.courier.van): zones.append("courier")
    if g.patio.offered():zones.append("lunch")
    if g.milk.offered():zones.append("cycle")
    if goal=="recover": zones.append("recover")
    for i in yard.shells.size():
        if yard.shells[i].visible: zones.append("shell"+str(i))
    for j in yard.pieces.size(): zones.append("gift"+str(j))
    for k in ["su","pu","gu","lan","lin"]:
        if k=="lan" and (not book.home or (g.rain.together() and (hero.moving_to or hero.actual_speed>.45))): continue
        if k=="lin" and not book.home:
            if book.phase==Book.PACKED and not crew.people.lin.pacing():zones.append("say_lin")
            continue
        if crew.people[k].line<0 and crew.where(k).visible: zones.append("say_"+k)
    if not hero.body.desired_load or not book.pet_today: zones.append("cat")
    if not hero.grounded or cool>.0: return
    if galley.rim.leaving:
        current="table"
        return
    for k in zones:
        var d=point(k)-p
        var dist=d.length()
        if dist>reach(k,1.88): continue
        if k.begins_with("shell") and dist>1.37: continue
        var score=priority(k,dist)-dist+.387*dir.dot(d.normalized())
        if score>best:
            current=k
            best=score
    if current!="" and cool<=.0 and not hero.moving_to:
        var at=station(current)
        if (at-p).normalized().dot(dir)>.17: hero.focus=at
        else: hero.focus=Vector3.ZERO
    else: hero.focus=Vector3.ZERO
func update_goal():
    goal=book.contract()
    label=Tale.guide(goal,book)
    hint=Tale.hint(goal,book)
    distance=hero.body.position.distance_to(point(goal))
    if goal!=known:
        known=goal
        idle_t=.0
        life.stop_trail()
        if hero.moving_to and auto_tag not in ["","teagarden"] and not auto_tag in zones and not auto_tag.begins_with("pluck"): auto_tag=""
func survey(dt):
    lens.orchard_side=.0
    lens.by_table=.0
    if hero.moving_to and not g.prefs.reduced:
        if auto_tag in ["oven","table"] and book.ready():
            lens.by_table=1.-smoothstep(2.497,6.763,hero.body.position.distance_to(galley.table_pos))
        if auto_tag.begins_with("pluck"): lens.orchard_side=1.112
        elif auto_tag.begins_with("apricot"): lens.orchard_side=.973
    cool=maxf(.0,cool-dt)
    next_note-=dt
    idle_t+=dt
    update_goal()
    focus_targets()
    harvester.update(g,dt)
    if hero.invalid:
        hero.cancel()
        auto_tag=""
        g.tell("这里过不去，试试从另一边绕。")
    if hero.arrived:
        hero.arrived=false
        var key=auto_tag
        auto_tag=""
        life.stop_trail()
        if key=="teagarden" and hero.grounded:
            g.tea.unfold()
            return
        if key.begins_with("pluck") and hero.grounded:
            pluck.takeoff(g,int(key[-1]))
            return
        if key.begins_with("air") and hero.grounded: g.air.arrive(int(key[-1]))
        if key!="" and hero.grounded and key in zones and cool<=.0:
            if point(key).distance_to(hero.body.position)<RANGE.get(key,2.)+.26: interact(key)
            elif key.begins_with("say_") or key=="cat": g.tell("已经跑开了，走近些再打个招呼吧。")
        if g.mode!="field": return
    wind_spot=-1
    for j in hero.UPDRAFTS.size():
        var v=hero.UPDRAFTS[j]
        if Vector2(v.x-hero.body.position.x,v.z-hero.body.position.z).length()<2.36:
            wind_spot=j
            if hero.grounded and hero.can_fly and g.flag("feathers"):
                g.tell("看，羽毛在往上飞！",3.19,"站进旋风，按住跳跃，再往前飞")
            break
    if hero.dipped and hero.landing_speed>3.1 and book.water and cool<=.0:
        for j in 3:
            if book.fell(j): continue
            if hero.body.position.distance_to(town.green.trees[j].position)<1.62:
                shake(j,true)
                break
    if book.shaken!=0 and book.got_fruit()<6:
        for i in 6:
            if book.drop_at(i) and hero.grounded and fruit.ages[i]>.65 and hero.body.position.distance_to(fruit.ends[i])<1.16 and not hero.moving_to:
                if fruit.pickup(i): got_one(i)
    if book.water and 1 not in book.views:
        if hero.body.position.distance_to(Vector3(-17.,3.21,7.21))<3.45: stamp(1)
    if hero.body.position.distance_to(town.landmarks.light)<2.06: stamp(0)
    if book.pet_today and not pets.together: pets.avoid=false
func stamp(i):
    if book.views.has(i): return
    book.views.append(i)
    g.reward("明信片  ·  "+Tale.LABELS[i])
    sound.play("letter",-.3,1.04)
    life.fire(hero.body.position+Vector3.UP*.84,13,.67)
    g.save_game(false)
func seek(key="",meet=false,walk=true):
    if key=="": key=book.contract()
    if key=="courier" and g.courier.active():
        g.courier.watch()
        return true
    if key=="shell":
        var j=yard.find_shell()
        if j<0: return false
        key="shell"+str(j)
    var to=goal_spot(key)
    var path=nav.route(hero.body.position,to)
    if path.is_empty():
        g.tell("路有点窄，往开阔处走几步。")
        return false
    life.route(path)
    if walk:
        var behind=key=="table" and book.ready()
        var at_work=galley.rim.near(galley) if behind else hero.body.position.distance_to(point(key))<=reach(key,1.48)
        if meet and hero.grounded and at_work:
            interact(key)
            return true
        auto_tag=key if meet else ""
        if book.water and key.begins_with("apricot") and meet and not book.fell(int(key[-1])):
            if not harvester.guide(g,int(key[-1])): interact(key)
        else:
            hero.go(to,4.39)
            if key in ["mill","oven","source","table"] and meet: hero.approach=.023
        lens.can_drift=not g.prefs.reduced
        if lens.can_drift:
            lens.goal_pitch=.296
        g.flag("walk")
    else:
        if not g.prefs.reduced:
            var dir=path[mini(1,path.size()-1)]-hero.body.position
            if dir.length()>.3: lens.goal_yaw=atan2(dir.x,dir.z)+PI
        if g.flag("guide"): g.tell("沿着金色的光点走，或点左上角的任务带路。",3.7)
    sound.play("letter",-4.2,1.17)
    return true
func walk_to(p):
    if p==Vector3.INF: return
    auto_tag=""
    var dest=nav.snap(p)
    if dest.distance_to(p)>4.: return
    if hero.go(dest):
        lens.can_drift=false
        life.route(hero.route)
func near_point(screen:Vector2):
    var best=INF
    var key=""
    var camera=lens.cam
    var vp=g.get_viewport().get_visible_rect().size
    for k in zones:
        var p=station(k)
        if camera.is_position_behind(p) or p.distance_to(hero.body.position)>24.5: continue
        var d=p.distance_to(camera.position)
        var r=.63
        if k.begins_with("say_") or k in ["ferry","dock","home"]: r=.42
        if k.begins_with("shell") or k in ["cat","courier"]: r=.29
        if k.begins_with("apricot") and book.fell(int(k[-1])): r=.22
        var radius=clampf(r*vp.y/maxf(.36,d),35.,107.)
        var dist=camera.unproject_position(p).distance_to(screen)
        if dist>radius: continue
        var rating=dist/radius+d*.007
        if rating<best:
            key=k
            best=rating
    return key
func touch_world(screen):
    if book.water and book.shaken!=7 and hero.grounded and not harvester.active:
        var fruit_id=pluck.screen_fruit(g,screen)
        if fruit_id>=0 and pluck.seek(g,fruit_id): return
    var key=near_point(screen)
    if key!="":
        seek(key,true)
        return
    walk_to(nav.cast_ground(lens.cam.project_ray_origin(screen),lens.cam.project_ray_normal(screen)))
func talk(key):
    if key=="lan" and g.rain.offer():
        g.film.start_chat("shower",Tale.RAIN,"lan")
        return
    if key=="lan" and g.rain.together():
        g.film.start_chat("small",[["lan","店长今天要烤点什么？我来帮你把火生起来。","laugh","pair"]],"lan")
        return
    if g.fairs.after_close() and g.fairs.guest==crew.people.get(key) and crew.where(key).position.distance_to(g.fairs.program.mark)<2.71:
        g.fairs.join()
        return
    if g.visits.on_talk(key): return
    if key=="gu" and g.study.start():return
    if key=="pu" and g.film.palms.invite(g):return
    g.film.start_chat("small",Tale.hello(key,book),key)
func interact(key=""):
    if g.mode!="field" or not hero.grounded or cool>.0: return
    if key=="": key=current
    if key=="":
        if hero.moving_to: hero.cancel()
        else: seek("",false,false)
        return
    if key=="table" and book.ready() and not galley.rim.near(galley):
        seek(key,true)
        return
    hero.hold_still(.11)
    auto_tag=""
    life.stop_trail()
    cool=.21
    var dest=station(key)
    if not key.begins_with("apricot") and not key.begins_with("shell") and key not in ["mill","oven","source","pigeon","table"]: hero.turn_to(dest,.0,true)
    if key=="parlour":
        g.salon.enter()
        return
    if key=="pigeon":
        g.homing.begin()
        return
    if key=="postoffice":
        g.homing.open_wall()
        return
    if key=="cycle":
        g.milk.begin()
        return
    if key in ["kite","zhu"]:
        g.sands.begin()
        return
    if key=="lantern":
        g.lantern.begin()
        return
    if key=="fountain":
        g.fizz.begin()
        return
    if key=="petals":
        g.blooms.begin()
        return
    if key=="tide":
        g.cove.start()
        return
    if key=="lunch":
        g.patio.start()
        return
    if key=="order":
        g.provisions.begin()
        return
    if key=="sail":
        g.voyage.board(0)
        return
    if key=="fair":
        g.fairs.join()
        return
    if key.begins_with("platform"):
        g.tram.office(int(key[-1]))
        return
    if key.begins_with("shell"):
        var j=yard.find_shell() if key=="shell" else int(key.substr(5))
        if j<0: return
        if yard.pick_up(j):
            shore.begin(g,j)
            if g.flag("shell"): g.tell("小满认得这朵花。是镇里烧的陶贝！",3.46,"凭它能换花盆、长椅，也能补铜料")
            g.save_game()
        return
    if key.begins_with("apricot"):
        var j=int(key[-1])
        if not book.water:
            g.tell("叶子都卷起来了，水渠里一滴水也没有。")
        elif book.fell(j):
            var k=fruit.nearest(j)
            if k>=0 and fruit.ages[k]>.48:
                if fruit.pickup(k): got_one(k)
        else: harvester.begin(g,j)
        return
    if key.begins_with("gift"):
        gift(int(key.substr(4)))
        return
    if key.begins_with("say_"):
        talk(key.substr(4))
        return
    match key:
        "courier": g.courier.hello()
        "swallows": g.film.begin("swallows",3.67)
        "home":
            if book.home and book.phase in [Book.CLOSED,Book.WAIT]:
                g.loft.inside()
                if g.courier.wait_for_station:
                    g.courier.wait_for_station=false
                    g.loft.go("station")
            elif not crew.waiting: talk("lin")
            else: g.tell("店里的街坊正等你呢。")
        "ferry":
            g.film.begin("reunion",g.film.reunion.LENGTH)
        "dock":
            var tag="dock" if not book.delivered else "repair" if book.can_pay() or (book.short_by()>0 and book.short_by()<=book.earned) else "small"
            g.film.start_chat(tag,Tale.dock(book),"tao")
        "cat": pat()
        "source": sluice()
        "mill": flour()
        "table": prepare()
        "oven": oven()
        "counter": shop()
        "tower":
            if hero.can_fly:
                g.air.choose(0)
                g.tell("风车把风送上山坡了。",3.63,"走到羽毛中间，按住跳跃撑伞")
            else: g.tell("两只手都占着，先把手里的东西送到吧。")
        "light":
            stamp(0)
            g.card=0
            g.panel("card")
        "recover":
            if yard.remove_piece(yard.pieces.size()-1):
                g.reward("收回摆件  ·  陶贝已退回")
                g.save_game()
        "bell":
            if not book.repaired:
                g.tell("屋檐下只有一个空空的铜壳。")
            elif not book.rang:
                g.chime.begin()
            else:g.chime.breeze.ask(g.chime)
    update_goal()
func letter(i):
    if book.letters.has(i): return
    book.letters.push_front(i)
    sound.play("letter",-2.,1.02,.21)
    g.reward("收到一封信  ·  "+Tale.MAIL[i][0])
    g.save_game(false)
func gift(j):
    if j<0 or j>=book.purchases.size(): return
    var p=yard.pieces[j].position
    var kind=int(book.purchases[j][0])
    match kind:
        Book.TABLE:g.tea.begin(j)
        Book.HIVE:g.bees.enter(j)
        0:
            if hero.body.desired_load:
                g.tell("还捧着东西呢，送到再来歇脚吧。")
                return
            g.state("sit")
            yard.sit(j)
            sound.play("pat",-5.,.89)
            if yard.by_flowers(p) and book.cat_friend:
                g.tell("麦粒也喜欢花香。",2.74)
            if yard.sharing:
                g.visits.retry.gu=.0
                if not g.visits.active.has("gu"): g.tell("留了个空位，等会儿画画的人会来吗？",3.07)
            else: g.tell("椅子旁边种盆花，顾先生一定喜欢。",3.14)
        1,2,3:
            if g.bees.can_water(j):
                g.bees.enter(j)
                return
            hero.body.pose("listen",1.07)
            life.fire(p+Vector3.UP*.57,9,.49,Color("ffe8aa"))
            sound.play("tinkle",-6.4,1.31)
            g.visits.retry.su=.0
            g.tell(["白雏菊闻起来，有点像晒过的被单。","红虞美人的花瓣薄得能透光。","紫穗花里，住着一只打瞌睡的蜂。"][kind-1],3.21)
        4:
            hero.body.pose("hand",.6)
            var note=0
            for i in book.gifts:
                if not book.letters.has(i):
                    note=i
                    break
            if not book.letters.has(0): note=0
            elif book.home and not book.letters.has(1): note=1
            elif book.letters.has(note): note=book.letters[0]
            letter(note)
            g.memo=book.letters.find(note)
            g.panel("mail")
        5:
            hero.body.pose("cheer",1.04)
            g.tell("帽檐下有一圈阴凉，伞底下又多了一大圈。",3.2)
    g.save_game(false)
func pat():
    if fruit.fetching!=-1 or fruit.returning!=-1:
        g.tell("麦粒正忙着捡杏子呢！")
        return
    var center=pets.cat.position
    var bearing=2.417
    var candidate=hero.body.position
    var best=-INF
    for j in 32:
        var a=2.417+TAU*j/32.
        var q=center-Vector3(-.146,.0,.557).rotated(Vector3.UP,a)
        q=land.at(q.x,q.z)
        if not nav.navigable(q,.261): continue
        q.y=nav.support(q)
        if q.y>center.y+.074:
            # Lean further into a slope. Shorten the reach by kneeling on
            # the same contour instead of diving below the lower shoulder.
            var closer=center.lerp(q,.846)
            closer.y=land.floor_y(closer.x,closer.z)
            if nav.navigable(closer,.261):
                closer.y=nav.support(closer)
                q=closer
        var v=Vector3(1.78,.46,2.07).rotated(Vector3.UP,a-2.417)
        var score=nav.camera_space(center+Vector3.UP*.54,v.normalized(),v.length())-absf(q.y-center.y)*12.46-q.distance_to(hero.body.position)*.113
        var ray_start=center+Vector3(-.23,.0,.33).rotated(Vector3.UP,a-2.417)
        for step in 9:
            var test=ray_start.lerp(center+v,.2+.1*step)
            if nav.inside(test.x,test.z,.34): score-=1.
        if score>best:
            best=score
            candidate=q
            bearing=a
    if best==-INF:
        g.tell("等麦粒走到空地再摸摸它吧。")
        return
    g.state("act")
    action="pat"
    g.pal.begin(g,book.phase not in [book.PACKED,book.BAKED])
    hero.warp(candidate,bearing)
    hero.body.carry_object()
    hero.focus=center+Vector3.UP*.36
    pets.caress()
    hero.body.pose("pat",1.92)
    var cam=center+Vector3(1.78,1.13,2.07).rotated(Vector3.UP,bearing-2.417)
    var mid=center+Vector3(-.23,.67,.33).rotated(Vector3.UP,bearing-2.417)
    lens.staging(cam,mid,38.,.4 if not g.prefs.reduced else .0)
    sound.play("mew",.0,1.,.22)
    sound.play("purr",-1.3,1.,.52)
    life.item("Heart",center+Vector3.UP*.514,center+Vector3.UP*1.08,1.18,.736,.151,.73)
    g.save_game(false)
func shake(j,jumping=false):
    if not fruit.hit(j): return
    if jumping:
        g.reward("跳一跳，杏子就掉下来啦！")
    sound.play("thud",-1.,.86,.081)
    sound.play("pat",-3.,1.17,.68)
    sound.play("pat",-3.,1.36,.89)
    cool=.49 if not jumping else .56
    if g.flag("apricots"):
        g.tell("杏子滚到草丛里啦。",3.21,"跑过去就能捡，也可以点地上的果子")
    update_goal()
    g.save_game(false)
func got_one(i,treat=""):
    if not book.fruit_bits & (1<<i): return
    sound.play("coin",-4.,1.03+book.got_fruit()*.061,.16)
    g.hands.controller.feel("nut")
    var title="麦粒叼来了杏子！" if fruit.helper else "熟杏  +1"
    if treat!="": title=treat
    g.reward(title+"   %d / 6"%book.got_fruit())
    g.update_hour()
    update_goal()
    g.save_game(false)
    if book.ready():
        g.banner("齐了！","可以回店揉面啦",2.33)
        sound.music("kitchen")
    elif book.got_fruit()==6 and not book.milled:
        g.tell("六颗杏子都在这儿，去磨坊取面粉吧。",2.72)
func flour():
    if not book.water:
        g.tell("水轮停了，推不动石磨。",3.12,"沿着干涸的水渠上山看看")
        return
    if book.milled or town.mill_lift.active: return
    town.mill_lift.begin(g)
func take_flour(at):
    if book.milled: return
    life.impact(at,5,false,Color("ffebcb"))
    book.milled=true
    town.mill_lift.sack.hide()
    galley.refresh()
    sound.play("pat",-3.1,.88)
    sound.play("stamp",-3.,1.02,.38)
    g.reward("面粉一袋   ·   能揉 4 份面团")
    if book.ready():
        g.tell("可以回店，烤第一炉啦。")
        sound.music("kitchen")
    g.update_hour()
    g.save_game()
func sluice():
    if book.water or dial.guide(self): return
    g.state("sluice")
    var pt=town.landmarks.source
    hero.warp(pt,-PI*.5)
    dial.start(self)
    hero.focus=town.race.blocks[0].global_position+Vector3.UP*.34
    lens.staging(pt+Vector3(-2.25,4.72,1.21),pt+Vector3(-1.81,.46,-.97),50.,.52)
    shelf=town.race.connected
    sound.play("letter",-6.,.89)
func rotate_gate(i,by=1):
    if g.mode!="sluice" or not town.race.rotate_piece(i,by): return
    shelf=i
    dial.kick(by)
    hero.focus=town.race.blocks[i].global_position+Vector3.UP*.24
    sound.play("slide",-1.7,.91+i*.041)
func closest_gate(pos):
    var which=-1
    var dist=maxf(86.,lens.cam.get_viewport().get_visible_rect().size.y*.233)
    for i in 3:
        var p=lens.cam.unproject_position(town.race.blocks[i].global_position+Vector3.UP*.191)
        var d=p.distance_to(pos)
        if d<dist:
            dist=d
            which=i
    return which
func flow():
    var race=town.race
    var old=race.solved_degrees(book.gates)
    book.gates=race.turns.duplicate()
    if race.connected>old:
        for j in range(old,race.connected):
            life.fire(race.blocks[j].global_position+Vector3.UP*.256,9,.42,Color("abffec"))
        sound.play("tinkle",-3.4,.98+.052*race.connected)
        shelf=mini(2,race.connected)
    else:
        sound.play("thud",-5.8,.9)
    if race.locked:
        book.water=true
        sound.play("spate",-1.4,.943,.089)
        g.film.begin("water",5.63)
        g.update_hour()
    g.save_game(false)
func prepare():
    if book.carried_home and hero.body.position.distance_to(g.galley.table_target)<4.7: g.pack.unload(g,true)
    if g.courier.active():
        g.courier.watch()
        return
    if not book.ready():
        if not book.delivered:
            g.tell("先趁热把海盐包送到码头吧。")
        elif not book.water:
            g.tell("没有山泉水，面磨不成，杏子也熟不了。")
        elif not book.milled:
            g.tell("还得去磨坊取袋面粉。")
        else:
            g.tell("面粉够了，还要 %d 颗杏子。"%(6-book.got_fruit()))
        return
    var returning=book.phase==Book.PACKED
    if returning:
        book.unpack()
        crew.cancel_line()
    if book.phase!=Book.WAIT: return
    g.state("prep")
    galley.refresh()
    galley.rim.enter(g,returning)
    selected_slot=0
    sound.play("letter",-3.,.94)
    sound.music("kitchen")
    g.save_game(false)
func mixing(k,drop=Vector3.INF):
    if g.mode!="prep" or galley.shaping>.0 or galley.mould.active or k not in [0,1]: return
    if g.craft.pointer!=-1: return
    galley.rim.finish_entrance(g)
    if galley.handmade.active:
        galley.handmade.choose(g,k)
        return
    if g.craft.last_dough():
        g.craft.label("六颗杏都在派里。试试用这份面团把派分开")
        sound.play("thud",-6.,.91)
        return
    var placed=g.craft.placed
    g.craft.discard()
    g.craft.last_time=.0
    if not galley.mixing(k,placed,drop):
        if book.dough()==0: g.tell("面团用完了。点烤盘里的点心可以重做。")
        elif book.fruit()==0: g.tell("六颗杏都用完了。可以收盘，也可以重做。")
        else: g.tell("只剩一颗杏。做甜卷刚好，做派差一颗。")
        sound.play("thud",-6.,.91)
        return
    sound.play("knead",.0,.97+.07*k)
    g.hands.controller.feel("flour")
    life.impact(galley.tray_point(book.tray.size()-1) if placed else galley.rolling.pin.global_position,8)
    g.save_game(false)
func remove_bun(i=-1):
    if g.mode!="prep" or galley.mould.active: return
    if g.craft.pointer!=-1: return
    if g.craft.placed:
        g.craft.discard()
        g.craft.label("面团放回去了")
        if i<0: return
    if galley.adjust(i):
        sound.play("pat",-1.,1.27)
        g.save_game(false)
func quit_prep(pack=true):
    if g.mode!="prep" or galley.shaping>.0 or galley.mould.active: return
    if pack and not book.pack():
        g.tell("盘里还能加。用完其中一样原料就能收盘。",2.7)
        return
    galley.rim.finish_entrance(g)
    galley.refresh()
    g.restore_cargo()
    lens.by_table=.0
    g.field(.17,.0 if g.prefs.reduced else .821)
    galley.rim.leave(g,pack)
    if pack:
        crew.invite()
        sound.play("slide",-1.6,.87)
        g.reward("装好啦  ·  %d 个点心"%book.tray.size())
    g.update_hour()
    g.save_game()
func oven():
    if book.phase!=Book.PACKED:
        g.tell("炉子预热好了，先在右边的案板上配一盘。")
        return
    if galley.transfer.guide(g): return
    g.state("bake")
    g.toast_time=.0
    g.gain_time=.0
    galley.open_oven()
    galley.transfer.enter(g)
    sound.play("slide",-2.8,.83)
    hot=0.
func take_back():
    galley.finish_bake(true)
    g.field(.038,.42)
    current=""
    update_goal()
    g.tell("烤盘拿出来了，想好再烤。")
func baked():
    galley.finish_bake()
    sound.play("slide",-3.,1.15,.12)
    hero.hold_still(.126)
    g.field(.038,.65)
    current=""
    update_goal()
    life.fire(hero.body.position+Vector3.UP*1.14,19,.96)
    g.reward(["","热腾腾出炉","飘出杏香","金黄酥脆！"][book.warmth])
    crew.invite()
    g.patio.signboard()
    g.update_hour()
    g.save_game()
func shop():
    if book.home and book.phase in [Book.WAIT,Book.CLOSED]:
        g.dress.open()
        return
    if not book.phase in [Book.OPEN,Book.BAKED]:
        g.tell("今日牌价   ·   杏派 %d 枚，甜卷 %d 枚"%[book.price(0),book.price(1)],3.29,book.fair()[3])
        return
    var opening=book.phase==Book.BAKED
    if opening:
        book.set_out()
        g.patio.signboard()
        galley.refresh()
        if not is_instance_valid(hero.body.carry) or hero.body.vessel!="Pan":galley.give_tray()
        g.update_hour()
    g.state("counter")
    g.taste.open()
    sold_time=.0
    last_key=""
    last_price=0
    welcome=""
    selected_slot=book.remaining_slots()[0]
    if opening:galley.sash.start_window(g,hero.body.carry)
    else:checkout_camera()
    g.save_game()
func checkout_camera():
    hero.warp(land.at(-2.438,-.977),1.928)
    hero.focus=crew.eye(crew.order_key())
    galley.counter_camera(lens)
    g.fade=.61
func serve(slot,hand_pos=null,glazed=false):
    if g.mode!="counter" or book.phase!=Book.OPEN or galley.sash.active or g.glaze.active or g.skiff.active: return
    if g.craft.pointer!=-1 or slot<0 or slot>=book.tray.size() or slot in book.sold: return
    if not crew.can_serve():
        if sold_time<=.0: g.tell("稍等一会儿，客人就到啦。",1.34)
        return
    var who=crew.order_key()
    var good=book.order()
    var amount=book.sell(slot,glazed)
    if amount<=0:
        var label_text=book.name_of(good)
        g.tell("我想要的是"+label_text+"，谢谢！",1.57)
        sound.play("pat",-5.3,.86)
        crew.where(who).pose("listen",.74)
        return
    g.toast_time=.0
    last_key=who
    last_name=crew.ALIASES[who]
    last_price=amount
    buy_kind=good
    sold_time=2.171 if book.flower_at(slot) else 1.36
    welcome=Tale.thanks(who,book)
    if book.day==1 and book.paper_ship and book.phase==Book.CLOSED:
        welcome="连小船也一起，留到晚茶吧。" if who=="lin" else "这条船，我来送到码头。"
    if glazed:
        var gift=book.Nectar.orders(book.day)[book.sold.size()-1][1]
        welcome=["甜得像放暑假！","我家雏菊的味道！","这朵花，真舍不得咬。","唔，像你妈妈小时候做的。"][book.sold.size()-1]
        if book.Nectar.unlocked(book.rosettes)>book.Nectar.unlocked(book.rosettes-gift):
            sound.play("chime",-7.64,1.21,.922)
            g.dress.credit=4.291
        life.fire(crew.eye(who)+Vector3.UP*.102,12,.636,Color("ffe192"))
    var item=galley.bread_slots[slot]
    hero.body.pose("sale",.911)
    var parcel=crew.collect(who,good,hand_pos if hand_pos!=null else item.global_position,item)
    g.taste.give(parcel)
    g.skiff.wrap(parcel)
    if g.skiff.parcel:sold_time=g.skiff.LINGER
    if g.fairs.announced():
        if g.fairs.host_paid() or book.phase==Book.CLOSED: g.fairs.welcome()
        else: g.fairs.program.purchases()
    galley.refresh()
    sound.play("paid",-1.7,1.+book.sold.size()*.021,.24)
    g.hands.controller.feel("coin")
    var cash=crew.where(who).position+Vector3(.183,.913,-.151)
    galley.cash_register.charge(amount,cash,sound)
    if book.phase==Book.OPEN: selected_slot=book.remaining_slots()[0]
    else: close_after=g.skiff.LINGER if g.skiff.parcel else 1.87
    g.update_hour()
    g.save_game(false)
func transaction(dt):
    sold_time=maxf(.0,sold_time-dt)
    if g.taste.watching:return
    if book.phase==Book.CLOSED:
        close_after-=dt
        if close_after>.0: return
        crew.cancel_line()
        hero.warp(land.at(-2.41,.52),1.48)
        g.field(.164,.0)
        g.film.palms.shop(g)
        g.fade=.71
        hero.body.pose("cheer",1.56)
        sound.play("stamp",-1.,1.12)
        life.fire(hero.body.position+Vector3.UP*1.24,24,1.04)
        var msg="明天的牌价又会不一样。"
        if book.day==1:
            msg="去码头找陶叔吧！"
            if book.short_by()>0:
                msg="还差 %d 枚。陶叔说，沙滩的陶贝也能换铜料。"%book.short_by()
            elif book.warmth==3: msg="刚好十枚！陶叔还在码头，去找他修铃吧。"
        else:
            sound.music("evening")
            if not book.wind_car and book.tender>=book.SERVICE_COST:
                msg="够换风叶了！打开地图，去风车坡站。"
        if g.fairs.after_close() and (book.wind_car or book.day!=2): msg=crew.ALIASES[g.fairs.guest.name]+"约你"+g.fairs.invitation()+"。"
        g.banner("售罄  ·  收入 %d 枚"%book.projected(),g.posthouse.receipt(msg),3.74)
        update_goal()
        g.save_game()
    else:
        var key=crew.order_key()
        if key=="": return
        if sold_time<.71: hero.focus=crew.eye(key)
        if crew.can_serve() and sold_time<=.0:
            welcome=Tale.customers(key,book.order(),book)
            crew.where(key).talk=crew.buyer_age<1.15
        elif crew.buyer_age>1.42: crew.where(key).talk=false
func actions(dt):
    match g.mode:
        "prep":
            if galley.mould.active:galley.mould.step(g,dt)
            elif galley.handmade.active: galley.handmade.step(g,dt)
            else: galley.rolling.step(dt,hero,g.craft.moving)
        "counter":
            transaction(dt)
        "bake":
            var swings=galley.draught.strokes
            var held_fire=galley.draught.stoke(g,dt,g.hands.fanning())
            if galley.draught.strokes>swings:
                sound.play("gust"+str(1+swings%3),-1.3,.83+.083*sin(1.967*swings))
                g.hands.controller.feel("warm",galley.draught.amount)
            var good=galley.temp>=.437 and galley.temp<=.757
            var finished=galley.heating(dt,held_fire,galley.draught.force)
            if not good and galley.temp>=.437 and galley.temp<=.757:g.hands.controller.feel("gold")
            if finished:
                galley.transfer.retrieve(g)
            elif held_fire:
                hot-=dt
                if hot<=.0:
                    hot=.384
                    life.impact(galley.oven_target+Vector3.UP*.11,3,false,Color("ffde92"))

