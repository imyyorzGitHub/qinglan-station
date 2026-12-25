extends RefCounted
## Interior above the bakery. Stay in the same 3D world: below the sill
## the actual village continues to move, right down to the ship in port.
const Kit=preload("res://world/kit.gd")
const ROOM=preload("res://assets/town/attic.glb")
const INTERIOR=preload("res://shaders/loft.gdshader")
const ORIGIN=Vector3(-3.576,6.57,-5.31)
const STYLE={"Handcraft":10,"PrintTools":9,"Glow":4,"Brass":6,"Leaves":3,"Cloth":2,"Toy":8}
var g
var chest=preload("res://systems/seachest.gd").new()
var gifts=preload("res://systems/curios.gd").new()
var rail=preload("res://systems/railway.gd").new()
var h
var kit=Kit.new()
var lens
var place:Node3D
var mother
var cat
var illumination:ImageTexture
var coats={}
var uphill=[]
var age=.0
var active=false
var previous
var outside
var mom_before
var mom_visible
var shot=false
var stroll=preload("res://systems/attic_walk.gd").new()
var name=""
var line=""
var still=.0
var span=.0
var locked=.0
var talk_index=0
var mum_full=false
var close=.0
var around=false
var foot_time=.0
var book_time=.0
var last_turn=.0
var follow=Vector3.ZERO
func setup(game):
    g=game
    h=g.hero.body
    lens=g.lens
    mother=g.crowd.where("lan")
func pigment(face):
    var id=STYLE.get(face,0)
    if coats.has(id): return coats[id]
    var mat=ShaderMaterial.new()
    mat.shader=INTERIOR
    mat.set_shader_parameter("room",ORIGIN)
    mat.set_shader_parameter("illumination",illumination)
    mat.set_shader_parameter("washes",Kit.B)
    mat.set_shader_parameter("paper",Kit.A)
    mat.set_shader_parameter("type_of",id)
    coats[id]=mat
    return mat
func dress(prop,toy=false):
    for n in prop.find_children("*","MeshInstance3D",true,false):
        n.material_override=pigment("Toy" if toy else String(n.name))
        n.visibility_range_end=.0
        n.lod_bias=1.61
        n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return prop
func prop(key,where=Vector3.ZERO,rotation=.0,size=1.,parent=null,toy=false):
    return dress(kit.make(key,place if parent==null else parent,where,rotation,size),toy)
func attach():
    if is_instance_valid(place): return
    place=Node3D.new()
    place.name="Attic"
    g.land.add_child(place)
    place.position=ORIGIN
    place.rotation.y=PI
    var bytes=FileAccess.get_file_as_bytes("res://assets/nature/loft.field").decompress(1600*768*4,FileAccess.COMPRESSION_DEFLATE)
    illumination=ImageTexture.create_from_image(Image.create_from_data(1600,768,false,Image.FORMAT_RGBA8,bytes))
    kit.read(ROOM)
    for k in ["Loft","Bunk","Desk","Landing"]: prop(k)
    cat=g.pets.cat.duplicate(0)
    cat.name="BasketCat"
    place.add_child(cat)
    cat.position=Vector3(2.164,.271,.946)
    cat.rotation.y=-1.013
    cat.scale=Vector3.ONE*1.041
    dress(cat)
    sleepy.setup(cat,true)
    rail.setup(self)
    chest.setup(self)
    gifts.setup(self)
    g.prints.attach()
    g.seal.attach()
    place.hide()
func inside(loading=false):
    if active: return
    if g.fruit.returning>=0:
        var item=g.fruit.returning
        if g.fruit.pickup(item,true,false): g.quest.got_one(item)
    if g.book.carried_home: g.pack.unload(g,true)
    g.pack.restore()
    attach()
    rail.sync()
    gifts.reset_items()
    talk_index=0
    active=true
    h.show()
    around=false
    close=.0
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.quest.auto_tag=""
    age=.0
    still=.0
    locked=.18
    stroll.stop()
    place.show()
    g.town.bakery.hide()
    # Pass through the cutaway wall. Keep all downhill vegetation.
    uphill.clear()
    for n in g.town.green.root.get_children():
        if n.visible and (n.position.z<.0 or n.get_meta("uphill",false)):
            uphill.append(n)
            n.hide()
    g.pets.cat.hide()
    g.sound.play("thud",-5.6,1.021)
    g.sound.play("walk3",-3.,.93,.186)
    g.hero.hold_still(.1)
    previous=h.transform
    outside=g.hero.safe
    h.reparent(place,false)
    h.position=Vector3(.66,.014,1.137)
    h.rotation.y=-.877
    if loading:
        var loc=g.book.indoors
        var v=Vector2(loc[0],loc[1])
        if stroll.can_stand(v): h.position=Vector3(v.x,.014,v.y)
        h.rotation.y=wrapf(loc[2],-PI,PI)
    stroll.facing=h.rotation.y
    stroll.closest=stroll.nearby(stroll.coord(h))
    h.hand_in_hand=.0
    h.wind=.136
    h.terrain=null
    h.target=Vector3.ZERO
    g.hero.focus=Vector3.ZERO
    h.hat_angle=-.113
    mom_before=mother.transform
    mom_visible=mother.visible
    mum_full=mother.get_child(0).visible
    mother.reparent(place,false)
    mother.position=Vector3(-1.347,.012,-1.194)
    mother.rotation=Vector3(.0,.48,.0)
    mother.terrain=null
    mother.visible=true
    mother.get_child(0).visible=true
    mother.target=place.to_global(h.position+Vector3.UP*1.23)
    mother.mood="happy"
    mother.hand_in_hand=.0
    mother.wind=.163
    if not loading: mother.pose("wave",2.23)
    follow=h.position
    g.state("loft")
    g.fade=.945
    compose(.0)
    if g.flag("loft"):
        say("妈妈","嘘，麦粒刚睡着。外婆的小火车还在桌上呢。",5.49)
    elif not loading and g.book.outing==g.book.day and g.book.keepsakes!=0:
        say("妈妈","给你腾了一格。玩具火车后面的架子，刚好放得下。",4.47)
    elif not loading and g.book.day>1 and (g.book.departures&rail.q.stamp)==0:
        say("妈妈","站长，有一批新货，照今天集市的价钱收吗？",4.49)
    if not loading: g.save_game(false)
func pose(camera:Vector3,target:Vector3,zoom=46.,duration=.0):
    lens.staging(place.to_global(camera),place.to_global(target),zoom,duration)
func compose(duration=-1.):
    var cam=Vector3(follow.x*.484,2.671,5.75+follow.z*.67)
    var look=Vector3(follow.x*.593,1.297,-.709+follow.z*.4)
    var ratio=smoothstep(.0,1.,close)
    cam=cam.lerp(Vector3(-.564,1.684,2.436),ratio)
    look=look.lerp(Vector3(-.916,1.155,-.982),ratio)
    var fov=lerpf(43.6,37.92,ratio)
    if duration>=.0: pose(cam,look,fov,duration)
    else: lens.track(place.to_global(cam),place.to_global(look),fov)
func actor(dt):
    foot_time-=dt
    var look=h.position-mother.position
    var desired=clampf(atan2(look.x,look.z),-1.177,1.059)
    mother.rotation.y=lerp_angle(mother.rotation.y,desired,1.-exp(-dt*2.74))
    mother.target=place.to_global(h.position+Vector3.UP*1.35)
    mother.talk=name=="妈妈" and still>.306 and span-still<3.28 and g.mode=="loft"
    h.talk=name=="小满" and still>.206 and span-still<2.73
    h.tick(dt,stroll.speed)
    if h.step_side!=0 and foot_time<.0 and stroll.speed>.1:
        foot_time=.118
        g.sound.play("walk"+str(1+posmod(g.book.steps,4)),-6.,1.13)
        g.book.steps+=1
    mother.tick(dt,.0)
    kitten(dt)
    for main in coats.values():
        main.set_shader_parameter("boots",h.position)
        main.set_shader_parameter("shadow",mother.position)
func tick(dt):
    age+=dt
    still=maxf(.0,still-dt)
    locked=maxf(.0,locked-dt)
    g.town.tick(dt)
    if g.courier.active(): g.courier.tick(dt)
    if g.mode=="loft" and not shot:
        var stick=g.hands.movement()
        var done=stroll.step(h,stick,dt,g.hands.key(KEY_SHIFT) or g.hands.sprint_touch)
        follow=follow.lerp(h.position,1.-exp(-dt*5.49))
        var listen=still>.09 and name=="妈妈" and stroll.closest=="mother" and stroll.speed<.07 and not g.prefs.reduced
        close=move_toward(close,1. if listen else .0,dt*1.397)
        compose()
        if done!="":
            act(done)
            if not active: return
        elif stroll.speed>.27: h.target=Vector3.ZERO
    elif g.mode in ["basket","station","shelf","signet"]:
        h.rotation.y=lerp_angle(h.rotation.y,stroll.facing,1.-exp(-dt*14.24))
        if g.mode=="basket" and g.elapsed>4.8: resume()
    chest.tick(dt)
    rail.tick(dt)
    gifts.tick(dt)
    g.seal.step(dt)
    actor(dt)
    lens.tick(dt)
    var cam_local=place.to_local(lens.cam.position)
    var through=cam_local.distance_to(h.position+Vector3.UP*1.491)<1.82
    h.visible=not (g.mode=="shelf" or g.mode in ["station","window","train"] and (g.elapsed>.286 or through) or around and through)
    if g.mode=="album" or g.mode=="signet" and (through or g.elapsed>.279):h.visible=false
    if g.mode=="loft" and h.visible: around=false
    g.town.kit.distance_models(lens.cam.position,g.prefs.quality)

var sleepy=preload("res://actors/kitten.gd").new()
func kitten(dt):
    var back=cat.get_node("Wheat")
    var face=back.get_node("Kitten")
    var tail=back.get_node("Plume")
    var awake=g.mode=="basket"
    var t=g.elapsed
    var lift=smoothstep(.03,.76,t)*(1.-smoothstep(3.11,4.61,t)) if awake else .0
    var breath=.006*sin(2.44*age)
    back.position.y=.117+breath+.049*lift
    back.rotation=Vector3(.116-.18*lift,-.271,.047)
    face.position.y=.053+.113*lift
    face.rotation=Vector3(.038-.371*lift+.051*sin(age*2.14),.463-.211*lift,-.21+.23*lift)
    tail.rotation=Vector3(-.332,.402+.066*cos(age*1.56),.497+.243*sin(age*1.641)+.34*lift)
    sleepy.desire=1.-.79*sleepy.pulse(t,.329,.482,.844,1.267)-.951*sleepy.pulse(t,2.322,2.55,3.427,3.923) if awake else 1.
    sleepy.love=.7*lift
    sleepy.quiet=.42
    sleepy.attention=lens.cam.global_position
    sleepy.after_pose(dt)
    for part in face.get_children():
        if String(part.name).begins_with("Ear"):
            part.rotation.z=(.093+.221*pow(maxf(.0,sin(age*3.02+part.position.x)),11.))*(1. if part.position.x>.0 else -1.)
    for leg in cat.get_children():
        if leg==back: continue
        leg.position.y=.162+.016*lift
        leg.rotation.x=-.732 if leg.position.z>.0 else .613
func say(person,text,duration=4.):
    line=text
    name=person
    still=duration
    span=duration
func label(key):
    match key:
        "bed": return "钻进被窝" if g.book.phase==g.book.CLOSED else "整理床铺"
        "basket": return "轻轻摸麦粒"
        "album": return "看看床头照片"
        "door": return "下楼"
        "mother": return "和妈妈说话"
        "station": return "玩小火车"
        "shelf": return "看看纪念架"
        "trunk": return "看看海员箱"
        "window": return "趴在窗边看海"
        "signet": return "做一枚店印"
    return "走近看看"
func back():
    if not active: return
    match g.mode:
        "station","train": rail.return_to_room()
        "signet":g.seal.back()
        "shelf": gifts.back()
        "album":
            if g.prints.close:g.prints.magnify()
            else:resume()
        "loft": leave()
        _: resume()
func leave(dawn=false):
    if not active: return
    if g.seal.active:g.seal.finish()
    active=false
    gifts.leave()
    chest.finish()
    h.show()
    rail.stop()
    stroll.stop()
    g.book.indoors=[]
    g.pets.cat.show()
    h.reparent(g.town,false)
    h.transform=previous
    h.target=Vector3.ZERO
    h.hat_angle=.0
    h.wind=.51
    h.seated=false
    h.terrain=g.nav
    h.talk=false
    h.gest_time=.0
    h.gesture=""
    g.hero.warp(previous.origin,h.rotation.y)
    mother.reparent(g.town,false)
    mother.transform=mom_before
    mother.wind=.51
    mother.terrain=g.nav
    mother.visible=mom_visible
    mother.target=Vector3.ZERO
    mother.talk=false
    mother.mood="calm"
    mother.gesture=""
    mother.get_child(0).visible=mum_full
    place.hide()
    g.town.bakery.show()
    for n in uphill:
        if is_instance_valid(n): n.show()
    uphill.clear()
    g.quest.cool=.379
    g.quest.current=""
    g.field(.0,.0)
    g.fade=.91
    if not dawn:
        g.sound.play("thud",-4.,.936)
        g.save_game(false)
func resume(duration=.444):
    if g.mode=="trunk": chest.finish()
    around=g.mode in ["station","train","window","shelf","album","signet"]
    g.state("loft")
    h.target=Vector3.ZERO
    h.gesture=""
    h.talk=false
    still=.0
    stroll.stop()
    stroll.facing=h.rotation.y
    follow=h.position
    compose(.0 if g.prefs.reduced else duration)
    if g.prefs.reduced: g.fade=.73
    locked=.187
func go(where):
    if not active or g.mode!="loft" or not stroll.HERE.has(where): return
    h.target=Vector3.ZERO
    h.gesture=""
    still=.0
    stroll.go(stroll.coord(h),stroll.HERE[where],where)
func near():
    var key=stroll.closest
    if key=="" or key=="door" and stroll.coord(h).x<3.18:
        say("小满","床在左边，桌上有外婆做的小火车。",2.46)
    else: go(key)
func touch(p):
    if g.mode!="loft" or locked>.0: return
    var best=""
    var cost=1.
    var view=lens.cam
    var size=view.get_viewport().get_visible_rect().size
    for key in stroll.LOOK:
        var v=place.to_global(stroll.LOOK[key])
        if view.is_position_behind(v): continue
        var rad={"signet":.108,"album":.113,"bed":.163,"basket":.109,"window":.134,"mother":.089,"trunk":.088,"station":.113,"shelf":.121,"door":.116}[key]
        var delta=(view.unproject_position(v)-p)/Vector2(1.69 if key in ["station","album"] else 1.,1.54 if key in ["door","mother"] else 1.)
        var c=delta.length()/maxf(41.,size.y*rad)
        if c<cost:
            cost=c
            best=key
    if best!="":
        go(best)
        return
    var at=Plane(Vector3.UP,ORIGIN.y+.014).intersects_ray(view.project_ray_origin(p),view.project_ray_normal(p))
    if at==null: return
    var v=place.to_local(at)
    var stop=Vector2(v.x,v.z)
    if not stroll.go(stroll.coord(h),stop):
        var which=stroll.nearby(stop)
        if which!="": go(which)
func act(key):
    if not active: return
    stroll.stop()
    locked=.19
    var at=stroll.LOOK[key]
    h.target=place.to_global(at)
    close=.0
    stroll.facing=atan2(at.x-h.position.x,at.z-h.position.z)
    match key:
        "album":g.prints.begin()
        "signet":g.seal.start()
        "shelf":
            h.pose("hand",.667)
            gifts.begin()
        "station":
            h.pose("hand",.683)
            rail.begin()
        "mother":
            var news=family()
            say("妈妈",news,5.946)
            mother.pose(["hand","wave","bow"][talk_index%3],1.723)
            talk_index+=1
            h.pose("listen",1.937)
            g.sound.play("pat",-6.)
        "bed":
            if g.book.phase==g.book.CLOSED: g.panel("sleep")
            else:
                h.pose("knead",1.53)
                say("小满","晒过太阳的被单好香。等打烊再来睡吧。",3.71)
        "trunk":
            chest.begin()
        "door": leave()
        "window":
            g.state("window")
            h.pose("listen",2.33)
            pose(Vector3(-.161,1.62,-1.141),Vector3(-.79,1.38,-4.19),57.,.0 if g.prefs.reduced else .744)
            if g.prefs.reduced: g.fade=.48
            g.sound.play("tinkle",-10.)
        "basket":
            g.state("basket")
            h.pose("pat",3.284)
            pose(Vector3(2.324,1.434,3.287),Vector3(1.844,.657,.972),43.8,.464)
            g.sound.play("purr",-1.3,.964,.49)
            if not g.book.cat_friend:
                g.book.cat_friend=true
                g.pets.together=true
                g.save_game(false)
func family():
    if talk_index==0:
        if g.book.outing>0:
            match (g.book.outing-1)%5:
                1: return "阿浦教我叠纸船。我的那只一下水，麦粒就把它叼回来啦。"
                2: return "杏核钻个小眼就成了珠子。你小时候的第一串，外婆总算留住了。"
                3: return "顾先生小时候在风车上贴了羽毛，还真以为它会飞呢。"
                4:
                    if g.book.keepsakes==15: return "四个小格子都住满了。今夜给外婆留灯，明早让她多睡一会儿。"
                    return "外婆睡前又下楼看了一回。星灯还亮着，她就放心了。"
        if rail.car_count()==5: return "小时候我总算不对最后一笔。原来还可以给杏子标半枚。"
        if g.book.day==1:
            if g.book.trades>0: return "陶叔的孙女送来一串新的陶铃。听，今天风从家里吹来。"
            return "进港时风是逆的。先听见你的铃，然后，我才看见灯塔。"
        return "我今天也想当一次司机。你来当收原料的站长，好吗？"
    if talk_index%3==1: return "想试试桌上的火车吗？给面团和杏子标个价，看看能不能抵得上面包。"
    if talk_index%3==2: return "我给六颗杏子各加半枚，钱一下少了三枚。还真得小心。"
    return "原先我从这扇窗望着港口，想知道海有多大。现在从海上找这扇窗。"
