extends RefCounted
## First steps on Lemon Island. Walk up to a tree or a salt pan, bring a
## whole container down to the boat and, if desired, give it back intact.
const Cargo=preload("res://systems/freight.gd")
const Grip=preload("res://actors/cradle.gd")
const SITES=["lark","brine","lemon0","lemon1","lemon2","kiosk"]
const NAMES=["回船上","取一罐盐花","摘一篮柠檬","摘一篮柠檬","摘一篮柠檬","撑开汽水铺"]
const DURATION=2.431
const SERVICE=7.31
var g
var h
var b
var shore
var crew
var lan
var keep=[]
var previous=Transform3D.IDENTITY
var path=PackedVector3Array()
var index=0
var elapsed=.0
var current=""
var destination=""
var action=""
var spot=""
var time=.0
var fair=.0
var shelves=false
var ready=false
var slot=-1
var last_spot=Vector3.ZERO
var received=false
var point=Vector3.ZERO
var basket
var hold_until=.0
var first=false
var towards=Vector3.ZERO
func setup(game):
    g=game
    h=g.hero
    b=g.book
    crew=g.crowd.people.lan
    lan=crew.actor
    shore=g.town.isle
func restore():
    shore.lid=1. if b.soda else .0
    for j in shore.stash.size():
        shore.stash[j].visible=j not in b.freight and Cargo.open(b)
        shore.stash[j].transform=Transform3D(Basis.IDENTITY,shore.gnarl[j])
    for glass in shore.glasses:glass.hide()
func start(p):
    var resumed=p==null
    var angle=.0
    var view=PI
    if resumed:
        p=g.land.at(b.deck[1],b.deck[2])
        angle=b.deck[3]
        view=g.lens.goal_yaw
        if not g.nav.navigable(p):p=shore.locations.lark
    elapsed=.0
    destination=""
    action=""
    hold_until=.29
    shelves=false
    ready=false
    h.warp(p,angle)
    h.body.seated=false
    h.body.target=Vector3.ZERO
    h.body.terrain=g.nav
    h.can_fly=true
    h.body.tick(.042,.0)
    g.lens.snap_angle(view,.241,4.07)
    g.lens.pursuit(.0)
    g.life.show_places=false
    keep=[lan.transform,lan.target,lan.terrain,crew.strolling,lan.visible,lan.talk]
    lan.seated=false
    lan.sit_blend=.0
    lan.visible=true
    lan.terrain=g.nav
    lan.talk=false
    lan.target=Vector3.ZERO
    lan.position=g.land.at(20.157,103.909) if not resumed else shore.at(1.068,2.974)
    lan.rotation=Vector3.ZERO
    crew.strolling=true
    var meeting=shore.at(1.392,2.771)
    path=g.nav.route(lan.position,meeting)
    index=0
    lan.tick(.041,.0)
    for node in [lan.get_child(0),lan.item_spot]:node.show()
    var pet=g.pets
    if b.cat_friend:
        pet.together=true
        pet.waiting=false
        pet.hugged=false
        pet.avoid=false
        pet.cat.position=g.land.at(20.451,103.41) if not resumed else p
        pet.route.clear()
        pet.visited=Vector3.INF
        pet.checking=.0
    restore()
    first=g.flag("lemon_isle")
    scan()
func leaving():
    if not keep.is_empty():
        lan.transform=keep[0]
        lan.target=keep[1]
        lan.terrain=keep[2]
        crew.strolling=keep[3]
        lan.visible=keep[4]
        lan.talk=keep[5]
        keep.clear()
    lan.tea_lean=.0
    lan.tea_reach=.0
    shelves=false
    h.body.tea_lean=.0
    h.body.tea_reach=.0
    g.life.stop_trail()
    release_props()
func available(key):
    if key=="lark" or key=="kiosk":return true
    if not Cargo.open(b):return false
    if key=="brine":return Cargo.brine(b)>=0
    return int(key[-1]) not in b.freight
func label(key):
    if key=="":return ""
    if key=="kiosk" and b.soda:return "和妈妈喝汽水"
    return NAMES[SITES.find(key)]
func marker(key):
    if key=="lark":return Vector3(19.386,.971,101.641)
    if key=="brine":return shore.at(3.464,-4.414,.683)
    if key=="kiosk":return shore.store.to_global(Vector3(.0,1.44,1.68))
    return shore.gnarl[int(key[-1])]
func scan():
    var best=INF
    current=""
    if not h.grounded:return
    for k in SITES:
        if not available(k):continue
        var d=h.body.position.distance_to(shore.locations[k])
        if d<best and d<(1.76 if k=="lark" else 1.653):
            best=d
            current=k
func primary():
    if not destination.is_empty():return destination
    if not b.soda:return "kiosk"
    if not Cargo.open(b) or Cargo.weight(b.freight)>5:return "lark"
    var options=[]
    for key in ["lemon0","lemon1","lemon2","brine"]:
        if not available(key):continue
        var id=Cargo.brine(b) if key=="brine" else int(key[-1])
        if Cargo.fits(b,id):options.append(key)
    if "brine" in options and Cargo.quantity(b.freight).x>0 and Cargo.quantity(b.freight).y==0:return "brine"
    return options[0] if options else "lark"
func inventory(view):
    if view==shelves:return
    shelves=view
    g.hands.tab=""
    g.hands.hidden=false
    g.voyage.hide_in=.0
    g.banner_time=.0
    g.fade=.398
    g.sound.play("letter",-7.636,.96 if view else 1.08)
    if view:
        var center=Transform3D(Basis(Vector3.UP,PI),Vector3(18.13,.054,102.19))
        g.lens.staging(center*Vector3(2.287,2.397,-2.637),center*Vector3(.207,.582,-1.454),41.3,.0)
    else:g.lens.pursuit(.0)
func head_for(key=""):
    if hold_until>.0 or action!="":return
    inventory(false)
    if key=="":key=primary()
    if not available(key):return
    var dest=shore.locations[key]
    var gap=h.body.position.distance_to(dest)
    if gap<(.294 if key!="lark" else .971):
        begin(key)
        return
    if h.go(dest,4.063):
        destination=key
        g.life.route(h.route)
        h.approach=.049
        g.lens.can_drift=not g.prefs.reduced
    else:g.tell("走近一点，再试试。")
func touch(screen):
    if action!="":return
    if shelves:inventory(false);return
    var lens=g.lens.cam
    var best=INF
    var place=""
    for key in SITES:
        if not available(key):continue
        var p=marker(key)
        if lens.is_position_behind(p):continue
        var d=lens.unproject_position(p).distance_to(screen)
        if d<best and d<81.:best=d;place=key
    if not place.is_empty():
        head_for(place)
        return
    var ground=g.nav.cast_ground(lens.project_ray_origin(screen),lens.project_ray_normal(screen))
    if ground==Vector3.INF or ground.z<99.:return
    destination=""
    g.quest.walk_to(ground)
func mother(dt):
    if action=="counter":return
    var v=lan.position
    var pace=.0
    if index<path.size() and elapsed>.376:
        var dp=path[index]-v
        dp.y=.0
        var dist=dp.length()
        pace=1.71+minf(.873,dist*.28)
        v+=dp.normalized()*minf(pace*dt,dist)
        lan.position=g.land.at(v.x,v.z)
        if dist>.114:lan.rotation.y=lerp_angle(lan.rotation.y,atan2(dp.x,dp.z),1.-exp(-dt*8.364))
        lan.target=Vector3.ZERO
        if dist<.171:index+=1
    else:
        var dir=h.body.position-lan.position
        if dir.length()<5.71:
            lan.target=h.body.position+Vector3.UP*1.33
            lan.rotation.y=lerp_angle(lan.rotation.y,atan2(dir.x,dir.z),1.-exp(-dt*3.07))
        else:
            lan.target=Vector3.ZERO
            lan.rotation.y=lerp_angle(lan.rotation.y,2.993,1.-exp(-dt*2.617))
    lan.tick(dt,pace)
func begin(key):
    h.hold_still(.14)
    destination=""
    g.life.stop_trail()
    if key=="lark":
        g.voyage.board(1)
        return
    g.toast_time=.0
    spot=key
    time=.0
    received=false
    g.voyage.hide_in=.0
    if key=="kiosk":
        action="counter"
        first=not b.soda
        index=path.size()
        previous=lan.transform
        g.fade=.423
        x_transform(-.413)
        lan.position=shore.at(2.571,2.718)
        lan.rotation=Vector3(.0,.977,.0)
        g.lens.staging(shore.at(6.547,.343)+Vector3.UP*3.737,shore.at(3.,3.284,1.362),36.,.0)
        g.sound.play("hoist",-4.,.861,.486)
        g.voyage.speech("妈妈","这小窗比我小时候矮了好多。" if first else "两杯。今天也要多一片柠檬？",2.829)
        return
    slot=Cargo.brine(b) if key=="brine" else int(key[-1])
    if not Cargo.fits(b,slot):
        g.tell("船要吃水太深了。卸下一份，再试试吧。",3.118)
        inventory(true)
        return
    action="pick"
    point=marker(key)
    towards=point-h.body.position
    towards.y=.0
    var guy=h.body
    last_spot=guy.position
    if slot<3:
        var from=point-towards.normalized()*.294
        from.y=g.land.floor_y(from.x,from.z)
        if g.nav.navigable(from):guy.position=from
    guy.rotation.y=atan2(towards.x,towards.z)
    guy.target=point
    var goal=guy.position+Vector3.UP*(1.163 if slot<3 else .734)+guy.basis.z*.213
    var vp=goal+guy.basis*Vector3(-2.214,1.113,.981)
    var w=g.nav.camera_space(goal,goal.direction_to(vp),goal.distance_to(vp))
    if w<1.976:vp=goal+guy.basis*Vector3(2.287,1.121,.364)
    vp.y=maxf(vp.y,g.land.floor_y(vp.x,vp.z)+.369)
    g.lens.staging(vp,goal,41.,.471)
    basket=g.town.kit.make(Cargo.MODELS[Cargo.type_of(slot)],g.town)
    basket.position=guy.to_global(Vector3(.11,.018,.422))
    if slot<3:basket.scale=Vector3.ONE*.581
    g.sound.play("pat",-4.,1.08,.711)
    g.sound.play("sprinkle",-7.,.929,1.047)
func x_transform(angle):
    var girl=h.body
    girl.position=shore.at(3.656,2.826)
    girl.rotation=Vector3(.0,angle,.0)
func step(dt):
    elapsed+=dt
    hold_until=maxf(.0,hold_until-dt)
    time+=dt
    mother(dt)
    if action=="pick":gather(dt)
    elif action=="counter":open_stand(dt)
    else:
        if not shelves:
            g.hands.motion(dt)
            g.sound.step()
        else:h.body.tick(dt,.0)
        scan()
        if h.arrived and not shelves:
            h.arrived=false
            var k=destination
            destination=""
            g.life.stop_trail()
            if k!="" and available(k) and h.grounded and h.body.position.distance_to(shore.locations[k])<.816:
                begin(k)
                return
        if h.invalid or not h.moving_to:destination=""
        if first and elapsed>3.624 and not shelves:
            first=false
            g.voyage.speech("妈妈","外婆以前把钥匙藏在招牌后头。上去看看？",4.391)
    if g.mode=="isle":RenderingServer.global_shader_parameter_set("girl_position",h.body.position)
func gather(dt):
    var s=smoothstep(.0,.367,time)
    var guy=h.body
    var fruit=slot<3
    var take=smoothstep(.474,.844,time)
    var lift=smoothstep(.892,1.693,time)
    var ease=smoothstep(1.957,DURATION,time)
    var dip=1.-lift if not fruit else .0
    var up=smoothstep(.617,1.371,time)
    guy.tea_lean=(.033+.192*take)*(1.-lift)+.376*dip
    guy.tea_reach=(.061*take+.132*dip)*(1.-lift)
    guy.target=point.lerp(guy.to_global(Vector3(.091,.786,.414)),up)
    guy.tick(dt,.0)
    if fruit:
        var branch=shore.stash[slot]
        var tip=point.lerp(guy.to_global(Vector3(-.136,1.311,.311)),take)
        branch.position=tip.lerp(basket.position+Vector3.UP*.16,up)+Vector3.UP*.139*sin(PI*up)
        branch.rotation.z=guy.rotation.y*.06-.17*up
        branch.scale=Vector3.ONE*(1.-.96*up)
        branch.visible=up<.97
        var offset=guy.to_local(branch.position)
        offset.x-=.044
        var palm=Basis(Vector3.RIGHT,-.744)*Grip.RIGHT
        Grip.solve(guy,-1.,offset-palm*Vector3(.0,-.043,.0),palm,Vector3(-.757,-.611,-.641),s*(1.-smoothstep(.796,.986,up)))
    var y=lerpf(.019,.536,lift)
    basket.position=guy.to_global(Vector3(.0,y,.372+.043*sin(lift*PI)))
    var strength=smoothstep(.896,1.433,time)*(1.-ease)
    var size=.581+.31*lift if fruit else 1.
    basket.scale=Vector3.ONE*size*maxf(.01,1.-.91*ease)
    basket.position+=Vector3.UP*(.093*sin(lift*PI)+.167*ease)
    for side in [-1.,1.]:
        var palm=Basis(Vector3.BACK,1.34*side)*(Grip.LEFT if side>0. else Grip.RIGHT)
        var pad=Vector3(-.033*side,-.051,.009)
        var at=guy.to_local(basket.position)+Vector3((.148 if fruit else .089)*side,.117,.0)
        Grip.solve(guy,side,at-palm*pad,palm,Vector3(.622*side,-.664,-.521),strength)
    if time>1.66 and not received:take_container()
    if time>=DURATION:finish_action()
func take_container():
    if received:return
    received=true
    if Cargo.add(b,slot):
        g.sound.play("coin",-6.,1.133)
        g.voyage.cargo()
        g.life.fire(h.body.position+Vector3.UP*1.014,9,.63)
        g.reward("装上船  ·  "+("一篮柠檬" if slot<3 else "一罐盐花"))
        g.save_game(false)
func open_stand(dt):
    var girl=h.body
    var k=smoothstep(.391,1.681,time)
    shore.lid=k if first else 1.
    girl.tea_lean=.067*sin(k*PI)
    girl.target=shore.store.to_global(Vector3(.0,1.747,1.37))
    lan.target=girl.to_global(Vector3(.0,1.33,.0))
    if time>1.994:
        girl.target=lan.to_global(Vector3(.0,1.384,.0))
        girl.rotation.y=lerp_angle(girl.rotation.y,-1.428,1.-exp(-dt*3.62))
    for who in [lan,girl]:
        who.tick(dt,.0)
        who.smile_override=.719
    if time>=2.021 and not received:
        received=true
        b.soda=true
        g.sound.play("china",-2.1)
        for glass in shore.glasses:glass.show()
        g.save_game(false)
    if time>2.973 and not ready:
        ready=true
        g.voyage.speech("小满","是妈妈长高了呀。今天换我请你。" if first else "给外婆留一杯，咱们仨一人一杯。",3.631)
    if time>=SERVICE:finish_action()
func release_props():
    if is_instance_valid(basket):basket.queue_free()
    basket=null
    for glass in shore.glasses:glass.hide()
func finish_action():
    var guy=h.body
    if action=="pick":
        take_container()
        if not g.nav.navigable(guy.position):guy.position=last_spot
    elif action=="counter":
        b.soda=true
        first=false
        lan.transform=previous
        lan.smile_override=.0
        guy.smile_override=.0
        g.fade=.37
    guy.tea_lean=.0
    guy.tea_reach=.0
    guy.target=Vector3.ZERO
    h.hold_still(.129)
    release_props()
    restore()
    g.lens.pursuit(.616,PI+guy.rotation.y)
    g.voyage.hide_in=.0
    action=""
    time=.0
    ready=false
    hold_until=.27
    g.save_game(false)
func undo(id=-1):
    if action!="":return
    var released=Cargo.unload(b,id)
    if released>=0:
        g.sound.play("pat",-2.,.867)
        restore()
        g.voyage.cargo()
        g.save_game(false)
        g.tell("放回了"+("一篮柠檬" if released<3 else "一罐盐花")+"。",1.543)
func back():
    if action!="":finish_action()
    elif shelves:inventory(false)
    elif g.hands.hidden:g.hands.hidden=false
    else:g.panel("pause")
func key(code):
    if action!="":
        if code in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER] and time>.433:finish_action()
        return
    if shelves and code in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:inventory(false);return
    match code:
        KEY_E,KEY_ENTER,KEY_KP_ENTER:
            if current!="":head_for(current)
            else:head_for()
        KEY_T:head_for()
        KEY_SPACE:
            if not shelves:h.jump()
        KEY_M,KEY_B:inventory(not shelves)
        KEY_F:head_for("kiosk")
        KEY_N:head_for("brine")
        KEY_R:head_for("lark")
        KEY_BACKSPACE,KEY_X:undo()
        KEY_1,KEY_2,KEY_3:head_for("lemon"+str(code-KEY_1))
