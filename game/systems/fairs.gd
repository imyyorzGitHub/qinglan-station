extends RefCounted
## Neighbours take their purchases somewhere after the shutters close.
## All four occasions are optional. They neither consume nor mint currency.
const SUMMER=preload("res://assets/props/summer.glb")
const REGATTA=preload("res://systems/regatta.gd")
const PRESSED=preload("res://assets/props/pressed.glb")
const BLOOM=preload("res://systems/bloom.gd")
const MARKET=preload("res://systems/market.gd")
const LASTNIGHT=preload("res://systems/longsummer.gd")
const PROGRAM=[null,REGATTA,BLOOM,MARKET,LASTNIGHT]
const HOST=["","pu","su","gu","lan"]
const NAMES=["","纸船野餐","杏花树下","风车市集","长夏灯会"]
const ACTIONS=["","去池塘放纸船","去杏林接落花","去市集转风车","去码头点灯"]
const MEMENTO=["","蜡纸帆船","杏花帽环","彩风车","一盏星灯"]
var g
var b
var crew
var kit
var program
var season=0
var guest
var stage=""
var age=.0
var activity_time=.0
var result_time=.0
var site
var hidden=false
var ribbon=false
var daylight=.0
var win=false
var seen=false
var sparkle=.0
var pointer=-1
var old_bearing=.0
var done_here=false
var viewpoint=Vector3.ZERO
var radius=.0
func setup(game):
    g=game
    b=g.book
    crew=g.crowd
    kit=g.town.kit
func dress():
    var h=g.hero.body
    if b.circlet and (b.keepsakes&2)!=0:
        if not kit.parts.has("Circlet"): kit.read(PRESSED)
        if not is_instance_valid(h.garland): h.garland=kit.make("Circlet",h)
        h.garland.show()
        h.place_wreath()
    elif is_instance_valid(h.garland): h.garland.hide()
func announced():
    return program!=null and b.home
func after_close():
    return announced() and b.phase==b.CLOSED
func open_today():
    return after_close() and b.outing!=b.day
func label():
    return NAMES[season]
func invitation():
    return ACTIONS[season]
func prepare():
    clear_view()
    RenderingServer.global_shader_parameter_set("lamp_count",.0)
    if program!=null: program.clear()
    leave_guest()
    if is_instance_valid(site):
        site.hide()
        site.queue_free()
    program=null
    season=b.season()
    stage=""
    age=.0
    activity_time=.0
    result_time=.0
    dress()
    g.town.landmarks.erase("fair")
    if not b.home or PROGRAM[season]==null: return
    if not kit.parts.has("School"): kit.read(SUMMER)
    site=Node3D.new()
    g.town.add_child(site)
    site.name="Invitation"
    program=PROGRAM[season].new()
    program.setup(g,self,site)
    g.town.landmarks.fair=program.mark
    if b.phase==b.CLOSED or (b.phase==b.OPEN and not b.outdoor and host_paid()): welcome(true)
func host_paid():
    if program==null: return false
    var order=crew.CUSTOMERS.find(HOST[season])
    if b.lunch_count:order=b.Lunch.queue(b).find(order)
    return order>=0 and order<b.sold.size()
func welcome(direct=false):
    if program==null: return
    program.purchases()
    if guest!=null: return
    var key=HOST[season]
    if g.visits.active.has(key): g.visits.leave(key)
    guest=crew.people[key]
    if guest.line>=0:
        guest=null
        return
    guest.visiting=true
    guest.greeting=2.3
    var p=program.friend
    guest.travel(g.land,g.nav,Vector2(p.x,p.z),2.837,.941 if not direct else .0)
    guest.face=program.facing
    if direct:
        guest.actor.position=p
        guest.actor.rotation.y=program.facing
        guest.path.clear()
    seen=false
func leave_guest():
    if guest==null: return
    guest.visiting=false
    guest.joining=false
    guest.actor.seated=false
    guest.actor.talk=false
    guest.actor.smile_override=.0
    guest.actor.target=Vector3.ZERO
    guest.path.clear()
    guest.step=0
    guest.wait=1.84
    guest.face=crew.ORIENTATION[guest.name]
    guest=null
func guide():
    if not announced() or g.mode!="field" or g.modal!="": return
    if g.hero.moving_to:
        g.hero.cancel()
        g.quest.auto_tag=""
        g.life.stop_trail()
        return
    g.quest.seek("fair",true)
func join():
    if not announced() or g.mode!="field": return
    if not after_close():
        var rate="杏派 %d 枚，甜卷 %d 枚。收店后再来吧。"%[b.price(0),b.price(1)]
        g.tell(b.fair()[3],4.26,rate)
        return
    if g.hero.body.position.distance_to(program.mark)>.431 and g.nav.navigable(program.mark,.288):
        if g.hero.go(program.mark,2.73):
            g.quest.cool=.051
            g.quest.auto_tag="fair"
            return
    if guest==null: welcome()
    if guest==null: return
    g.hero.hold_still(.23)
    old_bearing=g.lens.yaw
    g.banner_time=.0
    g.gain_time=.0
    g.toast_time=.0
    g.life.stop_trail()
    g.quest.auto_tag=""
    age=.0
    hidden=false
    done_here=b.outing==b.day
    if guest.pacing():
        guest.pace=3.87
        guest.lead=.0
        stage="meet"
        g.state("party")
        g.lens.staging(program.meet_eye,program.meet_point,44.,.64)
        g.hero.body.pose("wave",1.4)
    else: greeting()
func greeting():
    age=.0
    guest.face=atan2(g.hero.body.position.x-guest.actor.position.x,g.hero.body.position.z-guest.actor.position.z)
    stage="greeting"
    if done_here:
        begin()
        return
    g.film.start_chat("outing",program.words(),guest.name)
func begin():
    if not after_close():
        g.field(null,.21)
        return
    g.state("party")
    stage="play"
    activity_time=.0
    result_time=.0
    age=.0
    win=false
    pointer=-1
    guest.face=program.facing
    g.pets.waiting=true
    g.hero.hold_still(.12)
    guest.actor.pose("cheer",1.24)
    program.start()
func finish():
    if stage!="play": return
    win=b.projected()==b.frontier()[0]
    var flag=1<<(season-1)
    ribbon=win and (b.golden&flag)==0
    b.mark_outing()
    if season==2:
        b.circlet=true
        dress()
    stage="celebrate"
    pointer=-1
    result_time=.0
    age=.0
    guest.actor.pose("cheer",1.81)
    g.hero.body.pose("wave",2.02)
    g.sound.play("stamp",-.82,1.04)
    g.save_game(false)
func clear_view(where=Vector3.ZERO,r=.0):
    radius=r
    viewpoint=where
    RenderingServer.global_shader_parameter_set("clear_stage",Vector4(where.x,where.y,where.z,r))
func back():
    clear_view()
    if stage!="" and program!=null: program.stop()
    pointer=-1
    stage=""
    hidden=false
    g.pets.waiting=false
    g.hero.body.smile_override=.0
    g.hero.body.hat_angle=.0
    g.hero.body.target=Vector3.ZERO
    g.hero.focus=Vector3.ZERO
    if guest!=null:
        guest.actor.target=Vector3.ZERO
        guest.actor.smile_override=.0
    g.hero.cancel()
    g.field(old_bearing,.63)
    g.quest.cool=.316
    g.save_game(false)
func key(code):
    if code==KEY_P: g.picture();return
    if code==KEY_H: hidden=not hidden;return
    if stage=="celebrate":
        if age<(6.14 if season==4 else 1.17): return
        if code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
            back()
        elif code==KEY_R:
            program.stop()
            done_here=true
            begin()
        return
    if stage=="play": program.key(code)
func tap(id,pos):
    if stage!="play" or pointer!=-1: return
    pointer=id
    program.look(pos,false)
func drag(id,pos):
    if stage=="play" and id==pointer: program.look(pos,true)
func drop(id,cancelled):
    if id==pointer:
        pointer=-1
        if stage=="play": program.release(cancelled)
func reset_touch():
    if pointer>=0: drop(pointer,true)
func tick(dt):
    if program==null: return
    sparkle+=dt
    program.ambient(dt)
    if guest!=null and not guest.pacing() and g.mode not in ["tea","supper","fountain","lantern"]:
        if guest.actor.position.distance_squared_to(g.hero.body.position)<31.:
            if not seen and stage=="":
                guest.actor.pose("wave",1.63)
                guest.greeting=5.
                seen=true
            if stage=="" or stage=="meet": guest.actor.target=crew.eye("man")
        elif stage=="": guest.actor.target=Vector3.ZERO
    if g.mode!="party": return
    age+=dt
    if stage=="meet":
        if (not guest.pacing() and age>.62) or age>7.63:
            if guest.pacing():
                guest.path.clear()
                guest.actor.position=program.friend
                guest.actor.rotation.y=program.facing
            greeting()
        return
    if stage=="play":
        activity_time+=dt
        program.play(dt)
    elif stage=="celebrate":
        result_time+=dt
        program.celebrate(dt)
func draw():
    if program!=null: program.draw()

