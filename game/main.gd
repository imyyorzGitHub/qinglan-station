extends Node
## First day in Qinglan. The world, actors and kitchen live for the whole
## session. Loading a save rebuilds their visible state from one ledger.
const Land=preload("res://world/land.gd")
const Town=preload("res://world/town.gd")
const Paths=preload("res://world/paths.gd")
const Lens=preload("res://world/lens.gd")
const Life=preload("res://world/life.gd")
const Traveler=preload("res://actors/traveler.gd")
const Crowd=preload("res://actors/crowd.gd")
const Flock=preload("res://actors/sparrows.gd")
const Wildlife=preload("res://actors/wildlife.gd")
const Book=preload("res://systems/bakery.gd")
const Tale=preload("res://systems/tale.gd")
const Windbell=preload("res://systems/windbell.gd")
const Direction=preload("res://systems/direction.gd")
const Garden=preload("res://systems/garden.gd")
const Visits=preload("res://systems/visits.gd")
const Kitchen=preload("res://systems/kitchen.gd")
const Worktop=preload("res://systems/worktop.gd")
const Fruit=preload("res://systems/fruit.gd")
const Airmail=preload("res://systems/airmail.gd")
const Sound=preload("res://systems/soundscape.gd")
const Journey=preload("res://systems/journey.gd")
const Tram=preload("res://systems/tram.gd")
const Loft=preload("res://systems/loft.gd")
const Fairs=preload("res://systems/fairs.gd")
const Hands=preload("res://systems/hands.gd")
const Hud=preload("res://ui/hud.gd")
const VERSION="0.1.0"
const FIRST_STEP=Vector2(1.514,2.14)
const PREF="user://settings-windbell.cfg"
var prefs={"music":.81,"effects":.92,"dialogue":.9,"autoplay":false,"quality":2,"muted":false,"large":false,
    "speed":1.,"touch":false,"hints":true,"reduced":false,"invert":false,"running":false,
    "rumble":.6,"deadzone":.16}
var land=Land.new()
var town=Town.new()
var nav=Paths.new()
var lens=Lens.new()
var hero=Traveler.new()
var crowd=Crowd.new()
var study=preload("res://systems/watercolour.gd").new()
var painter=preload("res://actors/pochade.gd").new()
var flower_round=preload("res://actors/flower_round.gd").new()
var stoop=preload("res://actors/stoop.gd").new()
var smith=preload("res://actors/coppersmith.gd").new()
var pets=Wildlife.new()
var tread=preload("res://actors/tread.gd").new()
var grass=preload("res://world/wild_grass.gd").new()
var contacts=preload("res://actors/contacts.gd").new()
const Exposure=preload("res://systems/exposure.gd")
var taking_picture=false
var exposing=false
var leave_after_shot=false
var prints=preload("res://systems/prints.gd").new()
var trips=preload("res://systems/day_pass.gd").new()
var pocket=preload("res://systems/miniport.gd").new()
var passage=preload("res://systems/passage.gd").new()
var moments=preload("res://actors/moments.gd").new()
var sands=preload("res://systems/sandbank.gd").new()
var lantern=preload("res://systems/lantern.gd").new()
var fizz=preload("res://systems/fountain.gd").new()
var blooms=preload("res://systems/flowers.gd").new()
var seal=preload("res://systems/signet.gd").new()
var cove=preload("res://systems/cove.gd").new()
var scout=preload("res://actors/outrider.gd").new()
var pal=preload("res://actors/companion.gd").new()
var birds=Flock.new()
var homeward=preload("res://systems/homeward.gd").new()
var salon=preload("res://systems/parlour.gd").new()
var homing=preload("res://systems/homing.gd").new()
var posthouse=preload("res://actors/letterhouse.gd").new()
var whistler=preload("res://actors/whistler.gd").new()
var book=Book.new()
var film=Direction.new()
var chime=Windbell.new()
var yard=Garden.new()
var visits=Visits.new()
var courier=preload("res://systems/courier.gd").new()
var galley=Kitchen.new()
var craft=Worktop.new()
var fruit=Fruit.new()
var pack=preload("res://actors/pannier.gd").new()
var air=Airmail.new()
var sound=Sound.new()
var life=Life.new()
var quest=Journey.new()
var hands=Hands.new()
var loft=Loft.new()
var tram=Tram.new()
var milk=preload("res://systems/milk_run.gd").new()
var supper=preload("res://systems/supper.gd").new()
var provisions=preload("res://systems/provisions.gd").new()
var voyage=preload("res://systems/voyage.gd").new()
var fairs=Fairs.new()
var patio=preload("res://systems/patio.gd").new()
var tea=preload("res://systems/teatime.gd").new()
var dress=preload("res://systems/dress_shop.gd").new()
var skiff=preload("res://systems/skiff.gd").new()
var taste=preload("res://systems/first_taste.gd").new()
var glaze=preload("res://actors/glaze.gd").new()
var bees=preload("res://systems/apiary.gd").new()
var rain=preload("res://systems/sunshower.gd").new()
var ui=Hud.new()
var mode="boot"
var modal=""
var parent_menu=""
var clock=.0
var elapsed=.0
var hour=.19
var goal_hour=.19
var loaded=false
var touch=false
var test_mode=false
var auto_save=.0
var saved_now=.0
var saved_error=false
var fade=1.
var saved={}
var slot=Book.PATH
var latest_write=0
var browser_saves=null
var take_a_walk=false
var page=0
var day_count=0
var just_opened=false
var toast=""
var toast_time=.0
var toast_span=1.
var detail=""
var gained=""
var gain_time=.0
var splash=""
var title_text=""
var banner_time=.0
var quest_time=.0
var memo=0
var card=0
var video_target=false
var preview_quality=-1
var foot_since=.0
var action_t=0.
var sleep_score=""
var saving_disabled=false
var benchmark=false
var no_input=false
var mouse_wait=.0
var welcome_text=""
var fast=false
var options_return=""
var launch_time=0
var initial_quality=2
var software_device=false
var soft=false
var last_shadow_map=0
var ready_sent=false
var shipment
signal booted
func _ready():
    launch_time=Time.get_ticks_msec()
    var flags=OS.get_cmdline_user_args()
    if flags.has("--check"): test_mode=true
    if flags.has("--fast"): fast=true
    if flags.has("--bench"): benchmark=true
    if flags.has("--small"): preview_quality=0
    if OS.has_feature("web") or OS.has_feature("mobile"): prefs.quality=1
    if OS.has_feature("web"):
        software_device=bool(JavaScriptBridge.eval("!!window.windbellSoftware"))
        if software_device: prefs.quality=0
    elif not test_mode:
        var renderer=RenderingServer.get_video_adapter_name().to_lower()
        for family in ["llvmpipe","softpipe","swiftshader","microsoft basic render","lavapipe"]:
            if renderer.contains(family):
                software_device=true
                prefs.quality=0
                break
    if flags.has("--software"):
        software_device=true
        preview_quality=0
        prefs.quality=0
    if OS.has_feature("mobile"): prefs.quality=0
    if not test_mode:
        var config=ConfigFile.new()
        if config.load(PREF)==OK:
            for k in prefs:
                var v=config.get_value("settings",k,prefs[k])
                if typeof(v)==typeof(prefs[k]): prefs[k]=v
        var candidate=Book.read_data(slot)
        # An IDBFS flush can still be pending when the tab closes. The
        # small synchronous copy in this game's Web shell is verified
        # exactly like a disk save, then compared by commit sequence.
        if OS.has_feature("web"):
            if JavaScriptBridge.eval("!!window.WindbellStock"):
                shipment=JavaScriptBridge.get_interface("WindbellStock")
            browser_saves=JavaScriptBridge.get_interface("WindbellSave")
            if browser_saves!=null: candidate=Book.newest(candidate,browser_saves.read())
        latest_write=candidate.get("sequence",0)
        if candidate.get("introduced",false): saved=candidate
    if preview_quality>=0: prefs.quality=preview_quality
    prefs.quality=clampi(prefs.quality,0,2)
    prefs.speed=clampf(prefs.speed,.4,2.)
    for k in ["music","effects","dialogue"]: prefs[k]=clampf(prefs[k],.0,1.)
    prefs.deadzone=clampf(prefs.deadzone,.06,.38)
    prefs.rumble=clampf(prefs.rumble,.0,1.)
    initial_quality=prefs.quality
    touch=DisplayServer.is_touchscreen_available() or prefs.touch
    var layer=CanvasLayer.new()
    layer.name="Watercolour"
    add_child(layer)
    layer.add_child(ui)
    ui.setup(self)
    hands.setup(self)
    call_deferred("load_harbor")
func load_harbor():
    if not test_mode: await get_tree().process_frame
    add_child(land)
    land.add_child(town)
    land.setup()
    town.kit.software=software_device
    town.setup(land,true,prefs.quality)
    sands.reserve(town)
    smith.build(self)
    nav.setup(town)
    hero.setup(town,land,nav)
    lens.setup(land,hero,nav)
    galley.setup(town,hero,book)
    craft.setup(self)
    crowd.setup(town,nav,hero,book)
    crowd.smith=smith
    pets.setup(town,hero,nav,book)
    pets.neighbors=crowd.people
    if DisplayServer.get_name()!="headless":
        contacts.setup(town)
        tread.setup(town)
        grass.setup(town.meadow)
    stoop.build(self)
    crowd.stoop=stoop
    pets.leaves=stoop.leaves
    birds.setup(self)
    whistler.setup(self)
    life.setup(town,hero,book,lens,pets,galley)
    yard.setup(town,hero,nav,book,lens,life,pets,crowd)
    visits.setup(self)
    crowd.trays=galley.SLOTS
    crowd.lens_ref=lens
    posthouse.setup(self)
    flower_round.setup(self)
    crowd.flowers=flower_round
    painter.setup(self)
    crowd.painter=painter
    bees.setup(self)
    skiff.setup(self)
    taste.setup(self)
    glaze.setup(self)
    dress.setup(self)
    pack.setup(self)
    fruit.setup(self)
    courier.setup(self)
    air.setup(self)
    film.setup(self)
    chime.setup(self)
    quest.setup(self)
    scout.setup(self)
    cove.setup(self)
    loft.setup(self)
    seal.setup(self)
    blooms.setup(self)
    fizz.setup(self)
    lantern.setup(self)
    add_child(sound)
    sound.setup(town,hero)
    tram.setup(self)
    supper.setup(self)
    milk.setup(self)
    fairs.setup(self)
    tea.setup(self)
    patio.setup(self)
    rain.setup(self)
    moments.setup(self)
    prints.setup(self)
    trips.setup(self)
    passage.setup(self)
    pocket.setup(self)
    study.setup(self)
    homing.setup(self)
    salon.setup(self)
    homeward.setup(self)
    voyage.setup(self)
    provisions.setup(self)
    sands.setup(self)
    town.race.restore(book.gates)
    lens.shutters(self)
    land.daylight(hour)
    apply_prefs()
    state("title")
    film.title()
    loaded=true
    fade=.92
    trips.boarding()
    booted.emit()
    print("Windbell ",VERSION," ready in ",Time.get_ticks_msec()-launch_time," ms, quality ",prefs.quality," (software=",soft,")")
func apply_prefs(save_pref=false):
    if not is_instance_valid(land.root_sun): return
    var quality=clampi(prefs.quality,0,2)
    var view=get_viewport()
    soft=software_device and quality==0
    var limit=564. if soft else [888.,1360.,2080.][quality]
    var rect=DisplayServer.window_get_size()
    var ratio=clampf(limit/float(maxi(1,rect.x)),.188 if soft else .32,1.)
    view.scaling_3d_scale=ratio
    view.msaa_3d=Viewport.MSAA_2X if quality>0 else Viewport.MSAA_DISABLED
    view.mesh_lod_threshold=5.1 if soft else [2.8,1.67,1.][quality]
    if land.using_soft!=soft:
        land.lighting(soft)
        town.kit.lighting(soft)
        for id in lens.counters:lens.counters[id].lighting()
        town.meadow.mat.shader=preload("res://shaders/soft_meadow.gdshader") if soft else town.meadow.SHADER
        if soft: town.meadow.mat.set_shader_parameter("day_field",land.soil_light)
    hero.body.simplification(soft)
    if sands.kid:sands.kid.simplification(soft)
    for p in crowd.people.values(): p.actor.simplification(soft)
    land.root_sun.shadow_enabled=not soft
    var atlas=[1024,1536,2048][quality]
    if last_shadow_map!=atlas:
        last_shadow_map=atlas
        RenderingServer.directional_shadow_atlas_set_size(atlas,true)
    land.root_sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if quality==0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    land.root_sun.directional_shadow_max_distance=[18.7,28.,40.][quality]
    town.kit.distance_models(lens.cam.position,quality)
    lens.stop_motion=prefs.reduced
    life.quality=quality
    pets.low=quality==0
    crowd.light_work=quality==0
    touch=DisplayServer.is_touchscreen_available() or prefs.touch
    sound.settings(prefs.music,prefs.effects,prefs.muted,prefs.dialogue)
    if save_pref and not test_mode:
        var config=ConfigFile.new()
        for k in prefs: config.set_value("settings",k,prefs[k])
        config.save(PREF)
func _exit_tree():
    hands.controller.detach()
    passage.detach()
    homeward.lamps.stop()
    skiff.reset()
    taste.reset()
    tea.teardown()
func _notification(what):
    if not loaded: return
    match what:
        NOTIFICATION_APPLICATION_FOCUS_OUT:
            hands.clear()
            if mode not in ["title","boot"]:
                save_game(false)
                if not test_mode and modal=="" and mode not in ["chat","film"]: panel("pause")
        NOTIFICATION_WM_CLOSE_REQUEST:
            save_game(false)
        NOTIFICATION_WM_SIZE_CHANGED:
            apply_prefs()
func save_game(visible=true):
    if not loaded or not book.introduced or mode=="title" or saving_disabled: return
    auto_save=.0
    book.indoors=[]
    if loft.active:
        book.indoors=[hero.body.position.x,hero.body.position.z,hero.body.rotation.y]
    book.downstairs=salon.active
    homeward.pack()
    var p=loft.previous.origin if loft.active else salon.previous.origin if salon.active else hero.safe
    var roof=not loft.active and not salon.active and hero.grounded and nav.rooftop(hero.body.position)>0.
    if not loft.active and not salon.active and hero.grounded and (roof or nav.navigable(hero.body.position,.26)) and mode not in ["prep","bake","counter","film","chat","sit","tea"]:
        p=hero.body.position
    if mode=="stroll":
        roof=false
        p=hero.safe
    if mode=="sit": p=yard.standing
    if mode=="kite":
        p=sands.place()
        roof=false
    if mode=="lantern" and lantern.phase!="":
        p=lantern.old_position
        roof=false
    if mode=="fountain" and fizz.attached():
        p=fizz.old_position
        roof=false
    if mode=="patio":
        p=patio.table.stand.position
        roof=false
    if mode=="tea":
        p=tea.return_spot
        roof=false
    if mode in ["tram","depot","supper"]:
        roof=false
        p=town.line.anchor[book.terminus if mode=="tram" else tram.here]
    elif mode=="field" and not roof:
        var place=town.line.deck(p.x,p.z)
        if place.x>.0 and absf(land.floor_y(p.x,p.z)-p.y)>.54:
            p=town.line.anchor[town.line.nearest(place.y)]
    if mode=="cater":
        roof=false
        p=town.landmarks.table
        provisions.stamp()
    if mode=="cycle":
        milk.save_position()
        roof=false
        p=milk.where()
    voyage.pack()
    if voyage.logged():
        roof=false
        p=town.landmarks.sail
    if not nav.navigable(p) and not roof: p=nav.snap(p)
    var angle=loft.previous.basis.get_euler().y if loft.active else hero.body.rotation.y
    if salon.active:angle=salon.previous.basis.get_euler().y
    if mode=="tea": angle=tea.return_angle
    if mode=="lantern" and lantern.phase!="": angle=lantern.old_rotation
    if mode=="fountain" and fizz.attached(): angle=fizz.old_rotation
    book.player_pos=[p.x,p.z,angle,lens.goal_yaw,lens.goal_pitch,lens.goal_radius,p.y]
    courier.pack()
    latest_write+=1
    book.sequence=latest_write
    saved=book.save_data()
    if test_mode or trips.live>=0: return
    var mirrored=false
    if browser_saves!=null: mirrored=browser_saves.write(JSON.stringify(saved))==true
    var success=book.save(slot)
    saved_error=not mirrored and not (success and (not OS.has_feature("web") or OS.is_userfs_persistent()))
    if saved_error: tell("暂时没法存档，别急着关掉窗口。",4.)
    if visible: saved_now=1.76
func sync():
    film.palms.imprint(self)
    tread.reset()
    grass.reset()
    hero.body.flower_glance=Vector3.ZERO
    skiff.reset()
    taste.reset()
    supper.discard()
    scout.clear()
    whistler.reset()
    homing.reset()
    posthouse.reset()
    quest.harvester.active=false
    quest.shore.clear(self)
    quest.pluck.cancel()
    pack.restore()
    town.mill_lift.reset(self)
    visits.reset()
    crowd.between.reset()
    smith.reset()
    stoop.reset()
    flower_round.reset()
    painter.reset()
    study.reset()
    loft.chest.restore(self)
    town.race.restore(book.gates)
    if book.water!=town.race.locked:
        book.water=town.race.locked
    town.clapper.visible=book.rang
    town.ferry.visible=book.rang
    town.docking=1. if book.rang else .0
    if book.home: crowd.settle_mother()
    elif book.rang: film.arrival()
    pets.together=book.cat_friend
    pets.waiting=false
    yard.restore()
    cove.reset()
    seal.restore()
    if chime.breeze.age>=.0:hero.body.crouch=.0
    pets.listen=.0
    pets.bakery.reset()
    for guest in crowd.people.values():
        guest.scent.leave()
        guest.scent.asked_day=-1
        guest.scent.uid=0
    life.oven_air.clear()
    hero.body.oven_glance=Vector4.ZERO
    chime.breeze.reset()
    chime.palms.stow()
    moments.iris.release()
    chime.palms.imprint(chime)
    blooms.reset()
    fizz.reset()
    lantern.reset()
    sands.reset()
    bees.restore()
    glaze.reset()
    visits.revive()
    tram.reset()
    air.set_sail()
    fruit.refresh()
    galley.refresh()
    galley.cash_register.rebuild()
    galley.swing=galley.counter_wish
    galley.move_awning()
    dress.restore()
    crowd.cancel_line()
    # Today's booths and posts must exist before choosing a place to wait.
    fairs.prepare()
    if not book.outdoor:
        if book.phase in [book.PACKED,book.BAKED,book.OPEN]: crowd.invite(true)
        if book.phase==book.OPEN: crowd.next_in_line(true)
    patio.signboard()
    courier.reset()
    restore_cargo()
    update_hour(true)
    rain.reset()
    voyage.on_shift()
    provisions.restock()
    milk.restore()
func restore_cargo():
    hero.body.carry_object()
    if not book.delivered:
        hero.body.carry_object(town.kit.make("Saltbread",null,Vector3.ZERO,0.,1.09))
    elif book.phase in [book.PACKED,book.BAKED]:
        galley.give_tray()
    elif book.repaired and not book.rang:
        var reel=town.kit.make("Copper",null,Vector3.ZERO,0.,.926)
        hero.body.carry_object(reel)
        reel.rotation.y=PI
    hero.can_fly=not hero.body.desired_load
func play(resume=false):
    if mode!="title": return
    sound.start()
    sound.play("letter",-1.)
    if not resume:film.doorstep.accept_new(self)
    film.clear()
    if resume and not saved.is_empty() and book.restore(saved):
        var at=book.player_pos
        var p=land.at(-4.23,1.42)
        var bearing=-2.51
        if at.size()>=4:
            p=land.at(at[0],at[1])
            bearing=at[3]
            # Earlier saves and two printed trips put the full tray
            # just inside the counter corner. Only adjust that exact
            # collection point. Leave the original ticket unchanged.
            if book.phase==Book.BAKED and absf(p.x+8.201)<.005 and absf(p.z-.745)<.005:
                p=town.landmarks.oven
                if absf(bearing-.34)<.001:bearing=.038
        var roof=false
        if at.size()>=7:
            var height=nav.rooftop(Vector3(p.x,at[6],p.z))
            roof=height>0. and absf(height-at[6])<.17
            if roof: p.y=height
        if not roof and not nav.navigable(p): p=nav.snap(p)
        hero.warp(p,at[2] if at.size()>=3 else .26)
        sync()
        if not roof and not nav.navigable(p): hero.warp(nav.snap(p),hero.body.rotation.y)
        state("field")
        lens.snap_angle(bearing,clampf(at[4],.06,.65) if at.size()>=5 else .24,clampf(at[5],3.,6.8) if at.size()>=6 else 4.43)
        lens.pursuit(.0)
        # A route may be requested before the first field frame. Bind
        # the contract now so the first survey keeps that new destination.
        quest.update_goal()
        sound.music(track_for_shift())
        if milk.restore_ride():pass
        elif Book.Vouchers.onboard(book):supper.open(true)
        elif book.home and book.outdoor:patio.start(true)
        elif book.home and not book.deck.is_empty():voyage.resume()
        elif book.footpath:homeward.open(true)
        elif book.downstairs:salon.enter(true)
        elif book.home and book.indoors.size()==3: loft.inside(true)
        else: banner("第 %d 天   ·   %s"%[book.day,book.fair()[0]],"欢迎回来，小满",2.31)
        fade=1.
        return
    saved={}
    film.start_chat("intro",Tale.OPENING,"lin")
func track_for_shift():
    if book.rang and book.day==1: return "evening"
    if book.phase==Book.CLOSED: return "evening" if book.home else "dawn"
    return "kitchen" if book.ready() else "dawn"
func state(next):
    var before=mode
    if moments.finder.flight.active and (before=="field" and next=="photo" or before=="photo" and next=="field"):
        mode=next
        life.all_directions=next=="photo"
        hands.photograph()
        return
    if before=="field" and before!=next:
        moments.clear()
        scout.quit_walk()
        quest.shore.clear(self)
        scout.tracks.clear()
    if before=="post" and next!="post":homing.reset()
    if before=="sluice" and next!="sluice":quest.dial.leave(quest)
    if before=="field" and next not in ["field","prep"] and galley.rim.leaving:
        galley.rim.finish_exit(self)
    if before=="prep" and next!="prep":
        galley.rim.finish_entrance(self)
        galley.mould.leave(self,false)
        galley.handmade.leave(self,false)
        galley.rolling.leave(hero.body)
    if before=="bake" and next!="bake":
        galley.draught.leave()
        galley.transfer.leave(hero.body)
    craft.reset()
    mode=next
    elapsed=.0
    hands.reset_press()
    life.show_places=next in ["field","garden","sit","photo"]
    life.all_directions=next=="photo"
    if next not in ["field","garden"]: life.stop_trail()
    if next=="field":
        hero.body.hat_angle=.0
        hero.can_fly=not hero.body.desired_load
    if before=="counter" and next!="counter":
        skiff.reset()
        taste.leave(false)
        lens.cam.near=.047
    if before=="counter" or next=="counter":town.cupboard.visible=next!="counter"
func field(bearing=null,seconds=.49):
    if mode=="garden": yard.leave()
    elif mode=="sit":
        birds.lift()
        yard.rise()
    hero.focus=Vector3.ZERO
    hero.hold_still(.09)
    state("field")
    lens.cam.near=.047
    lens.pursuit(seconds,bearing)
func banner(title,subtitle="",hold=2.42):
    splash=title
    title_text=subtitle
    banner_time=hold
    quest_time=hold
func tell(text,seconds=2.32,sub=""):
    toast=text
    detail=sub
    toast_time=seconds
    toast_span=seconds
func reward(text):
    gained=text
    gain_time=1.71
func flag(key):
    if not key in book.tutorial:
        book.tutorial.append(key)
        return true
    return false
func panel(next):
    var old=modal
    if old==next: next=""
    if old=="map":
        hands.tab=""
        hands.hovering=""
    if old=="printing" and next!=passage.PANEL:prints.forget_pending()
    if old==passage.PANEL and parent_menu=="printing" and next!="printing":prints.forget_pending()
    if old==passage.PANEL:passage.close()
    if old==pocket.PANEL:pocket.leave()
    if next!="" and old=="":
        if mode in ["field","garden"]: hero.hold_still(.11)
        if moments.finder.flight.active:hands.photograph()
        else:
            hands.clear()
            quest.auto_tag=""
    if next in ["options","help","reset",passage.PANEL,trips.BOARD] and old=="pause": parent_menu="pause"
    elif old=="printing" and next==passage.PANEL:parent_menu="printing"
    elif next in ["mail","tickets","honeybook","cargo","banquet","breakfast"] and old=="ledger": parent_menu="ledger"
    else: parent_menu=""
    if next=="ledger":
        book.opened_book=true
        if old not in ["mail","card","tickets","honeybook","cargo","banquet","breakfast"]:
            page=1 if mode=="prep" else 0
            memo=0
            ui.candidate=Vector2i(-1,-1)
            ui.compare=false
            var code=book.Promise.pending(book,book.Promise.date(book))
            if not code:code=book.Promise.pending(book)
            if not code and book.Promise.count(book):code=book.postmarks.find(book.postmarks.max())+1
            ui.postage_index=maxi(0,code-1)
    if next=="banquet" and book.dining:patio.journal.open(book)
    if next=="breakfast" and book.breakfast:supper.note.open(book)
    if next=="pause": save_game(false)
    modal=next
    hands.controller.enter(old,next)
    if next=="map":ui.open_map()
    ui.appear=.0
    sound.play("letter",-4.,1.03 if next!="" else .94)
func back():
    # The world is still needed for one draw after the shutter fires.
    # Returning to the street too soon resets both pose and lens.
    if exposing and modal=="":
        leave_after_shot=true
        return
    if modal==pocket.PANEL:
        pocket.back()
        return
    if modal==passage.PANEL:
        passage.back()
        return
    if not modal.is_empty():
        var dest=parent_menu
        if modal=="finish":
            banner("晚风正好","还有一整个傍晚，可以慢慢逛。",2.9)
        panel(dest)
        return
    match mode:
        "title": pass
        "loft","station","train","window","basket","trunk","shelf","album","signet": loft.back()
        "field": panel("pause")
        "stroll":homeward.back()
        "parlour":salon.back()
        "post":homing.back()
        "study":study.back()
        "cycle":milk.back()
        "petals":blooms.back()
        "kite":sands.back()
        "lantern":lantern.back()
        "fountain":fizz.back()
        "supper":supper.back()
        "tram","depot": tram.cancel()
        "sail","isle": voyage.back()
        "cater": provisions.back()
        "party": fairs.back()
        "parcel": courier.back()
        "chat","film": film.skip()
        "chime": chime.leave()
        "sluice":
            if not town.race.locked and town.race.rotating==-1:
                field(.11)
                save_game()
        "prep":
            if galley.mould.active: galley.mould.cancel(self)
            elif galley.handmade.active: galley.handmade.leave(self)
            elif craft.tally.arm>=0: craft.tally.cancel(self)
            elif galley.shaping<.002: quest.quit_prep(false)
        "bake":
            galley.transfer.retrieve(self,true)
        "counter":
            if skiff.active:
                skiff.leave()
                return
            if taste.active:
                taste.leave()
                return
            if glaze.active:
                glaze.cancel()
                return
            if galley.sash.active:
                galley.sash.finish(self,true)
                return
            if book.phase==book.OPEN:
                field(.12,.0)
                fade=.67
                tell("客人们等着你，回窗口就能继续。")
        "shade":cove.leave()
        "patio":patio.back()
        "tea": tea.finish()
        "act","companion": pal.stop()
        "hive": bees.leave()
        "facade": dress.leave()
        "garden","sit": field()
        "photo": moments.leave()
func update_hour(snap=false):
    if book.day==1:
        goal_hour=.184
        if book.delivered: goal_hour=.279
        if book.water: goal_hour=.365+.015*book.got_fruit()
        if book.ready(): goal_hour=.51
        if book.phase>=Book.PACKED: goal_hour=.566
        if book.phase==Book.OPEN: goal_hour=.604+.032*book.sold.size()
        if book.phase==Book.CLOSED: goal_hour=.742
        if book.repaired: goal_hour=.81
        if book.rang: goal_hour=.907
        if book.home: goal_hour=.931
    else:
        goal_hour=.157+.038*book.got_fruit()+(.079 if book.milled else .0)
        if book.phase!=Book.WAIT: goal_hour=.52+.077*book.phase
        if book.phase==Book.CLOSED:
            goal_hour=[.898,.898,.741,.802,.965][book.season()]
            if book.season()==4 and (book.outing==book.day or (mode=="party" and fairs.season==4 and fairs.stage=="play")): goal_hour=1.
    if snap:
        hour=goal_hour
        land.daylight(hour)
func after_chat(tag):
    match tag:
        "intro":
            book.introduced=true
            crowd.where("lin").carry_object()
            crowd.people.lin.travel(land,nav,Crowd.WALKS.lin[0],1.47)
            crowd.people.lin.greeting=7.1
            restore_cargo()
            # Walk straight down the pale lane between the posts. This is
            # only the initial composition, not steering or a camera rail.
            var downhill=.091
            hero.warp(land.at(FIRST_STEP.x,FIRST_STEP.y),downhill)
            # Skip can cut the opening before the porch's longer
            # movement lock has expired. Use the normal field delay.
            hero.halt=.0
            field(downhill-PI,.0)
            fade=.84
            banner("第一章","等风铃响",3.15)
            sound.play("knead",-4.,.86)
        "dock":
            book.delivered=true
            smith.return_to_work()
            crowd.where("tao").carry_object()
            restore_cargo()
            hero.turn_to(town.landmarks.quay,.0,true)
            field(.011,.0)
            fade=.73
            banner("小满的第一天","卖面包，凑齐修铃的十枚贝币",3.37)
            if book.ready(): sound.music("kitchen")
        "repair":
            var debt=book.short_by()
            if debt>0: book.trade(debt)
            book.mend()
            smith.return_to_work()
            crowd.where("tao").carry_object()
            restore_cargo()
            hero.turn_to(town.landmarks.quay,.0,true)
            field(.024,.0)
            fade=.68
            banner("杏花铜铃舌","刻着杏花的一面，朝着海",2.73)
            life.fire(hero.body.position+Vector3.UP*1.01,17,.84)
            sound.play("paid")
        "bell":
            crowd.people.lin.travel(land,nav,Crowd.WALKS.lin[0],1.4)
            restore_cargo()
            film.begin("ship",6.67 if not prefs.reduced else 4.1)
        "outing": fairs.begin()
        "shower":
            field(null,.45)
            rain.join()
        "return":
            if book.bouquet and not blooms.delivered:
                film.begin("pocket",film.keepsake.END)
                return
            book.home=true
            book.letters.push_front(4)
            film.begin("end",5.29)
        _:
            field(null,.32)
    update_hour()
    save_game()
func after_film(tag):
    match tag:
        "reunion":
            var tale=Tale.RETURN
            if book.bouquet:
                tale=tale.slice(0,4)+[["man","船长，低一点儿。先别动……","listen","face"]]
            film.start_chat("return",tale,"lan")
        "pocket":
            film.start_chat("return",Tale.LAST_SUMMER,"lan")
        "swallows":
            field(null,.37)
            rain.show_wish()
        "water":
            book.water=true
            book.gates=town.race.turns.duplicate()
            town.race.restore(book.gates)
            fruit.refresh()
            hero.turn_to(town.landmarks.mill,.0,true)
            field(2.63,.0)
            fade=.77
            banner("泉水回来了","去磨坊取面粉，或先去摘杏子",2.74)
            sound.play("letter",-1.)
        "ship":
            town.docking=1.
            town.tick(.0)
            film.arrival()
            hero.warp(land.at(-.784,.639),.45)
            field(-2.72,.0)
            fade=.76
            banner("晴岚号靠岸了","去接妈妈吧",2.63)
            sound.music("evening")
        "end":
            hero.warp(land.at(2.61,35.03),.78)
            crowd.people.lan.step=0
            crowd.people.lan.wait=4.16
            crowd.people.lan.face=-2.16
            smith.return_to_work()
            field(3.07,.0)
            fade=.7
            panel("finish")
            sound.play("letter",-2.)
        "rest":
            if not book.dawn():
                field()
                return
            sound.clear()
            sync()
            hero.warp(land.at(-4.12,.72),.98)
            field(-.62,.0)
            fade=1.
            sound.music("dawn")
            banner("第 %d 天   ·   %s"%[book.day,book.fair()[0]],book.fair()[3],3.81)
            milk.morning()
    update_hour()
    save_game()
func start_day():
    if not book.home or book.phase!=Book.CLOSED: return
    panel("")
    if loft.active: loft.leave(true)
    if salon.active:salon.leave(false)
    film.begin("rest",1.26)
    sound.play("letter",.0,.73)
func _input(event):
    if not loaded or no_input or passage.selecting or shipment!=null: return
    hands.read(event)
func _process(delta):
    if not loaded:
        clock+=delta
        ui.queue_redraw()
        return
    if benchmark or taking_picture: return
    if shipment!=null:
        # A return to title can create a new scene in the same tab. The
        # mounted resources live as long as the engine, not the scene.
        var progress=int(shipment.state)
        if progress==1:
            var ok=ProjectSettings.load_resource_pack("/windbell-supper.pck",false)
            shipment.accept(ok)
            if not ok:return
        elif progress!=2:return
        shipment=null
    advance(minf(.115,delta))
    if OS.has_feature("web") and not ready_sent and fade<.045:
        ready_sent=true
        var greeted=JavaScriptBridge.eval("window.WindbellRoof?.hello?.() || 0")
        if greeted:film.doorstep.enter(self,int(greeted))
        JavaScriptBridge.eval("window.windbellReady && window.windbellReady()")
func advance(dt):
    clock+=dt
    hands.controller.navigate(dt)
    fade=move_toward(fade,.0,dt*1.91)
    ui.appear=minf(1.,ui.appear+5.34*dt)
    ui.shot_delay=maxf(.0,ui.shot_delay-dt)
    saved_now=maxf(.0,saved_now-dt)
    toast_time=maxf(.0,toast_time-dt)
    if modal==passage.PANEL:passage.tick(dt)
    if modal==pocket.PANEL:pocket.tick(dt)
    if modal=="":
        if not moments.finder.flight.active:elapsed+=dt
        banner_time=maxf(.0,banner_time-dt)
        gain_time=maxf(.0,gain_time-dt)
        if mode not in ["title","boot"] and not moments.finder.flight.active:
            book.seconds+=dt
            auto_save+=dt
            if auto_save>17. and ((mode in ["field","companion","cycle","stroll"] and hero.grounded) or loft.active or salon.active or voyage.logged() or provisions.active()): save_game(false)
        if trips.wait_car:trips.tick()
        if mode=="photo":
            var finder=moments.finder
            finder.update(dt)
            if finder.frozen:
                hands.camera_controls(dt)
                if not finder.active:moments.pose_camera(dt)
                else:finder.frame(dt)
                if not finder.flight.active:lens.tick(dt)
                town.kit.distance_models(lens.cam.position,prefs.quality)
                town.read_signs(lens.cam.position,hero.body.position+Vector3.UP,.0)
                crowd.draw_crowd(lens)
                blooms.wear()
            else:simulation(dt*finder.pace())
            moments.iris.measure(self)
        else:simulation(dt*(.382 if mode=="sail" and voyage.shoal.close_up else 1.))
        contacts.tick(self)
    sound.embers=galley.cooked
    sound.heat=galley.temp+.61*galley.draught.breeze
    sound.tick(dt,hero.body.global_position,modal!="" or mode=="chat")
    ui.queue_redraw()
func simulation(dt):
    hero.pivot.stance=0
    var start_mode=mode
    if absf(hour-goal_hour)>.00036:
        hour=lerpf(hour,goal_hour,1.-exp(-dt*.88))
        land.daylight(hour)
    if mode!="lantern":rain.tick(dt)
    land.wind(dt,prefs.reduced or loft.active or salon.active,rain.rain)
    if salon.active:
        salon.tick(dt)
        blooms.wear()
        return
    if loft.active:
        loft.tick(dt)
        blooms.wear()
        return
    var turn_done=town.tick(dt)
    if turn_done: quest.flow()
    galley.tick(dt)
    craft.tick(dt)
    film.tick(dt)
    tram.tick(dt)
    if mode=="chime": chime.tick(dt)
    moments.update(dt)
    if mode=="prep" and galley.rim.entering:
        galley.rim.arrive(self,dt)
    elif mode=="field" and galley.rim.leaving:
        galley.rim.depart(self,dt)
    elif mode in ["field","photo","garden"]:
        quest.shore.prepare(self,dt)
        hands.motion(dt)
        moments.palms()
        yard.tick(dt)
        if mode=="field":
            milk.aside(dt)
            quest.survey(dt)
            # Arriving on foot can reparent both characters halfway
            # through a town tick. The street must release them at once.
            if loft.active or salon.active:return
    elif pal.phase!="":
        pal.prepare(dt)
    elif mode=="party" and fairs.season==2 and fairs.stage=="play":
        fairs.program.run(dt)
    elif film.porch.active:
        film.porch.step(dt)
    elif mode=="bake" and galley.transfer.active:
        galley.transfer.step(self,dt)
    elif mode=="film" and film.animation=="pocket":
        film.keepsake.step(dt)
    elif mode=="film" and film.animation=="reunion":
        film.reunion.step(dt,film.timer)
    elif mode=="cater":
        provisions.step(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.position)
    elif mode in ["sail","isle"]:pass
    elif mode=="post":homing.step(dt)
    elif mode=="stroll":homeward.step(dt)
    elif mode=="study":study.step(dt)
    elif mode=="kite":
        sands.step(dt)
    elif mode=="lantern":
        lantern.step(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.global_position)
    elif mode=="fountain":
        fizz.step(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.position)
    elif mode=="petals":
        blooms.tick(dt)
    elif mode=="cycle":
        milk.step(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.global_position)
    elif mode=="supper":
        supper.step(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.global_position)
    elif mode=="tram":
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.global_position)
    elif mode=="counter" and galley.sash.active:
        galley.sash.step(self,dt)
    elif mode=="counter" and skiff.active:
        skiff.tick(dt)
    elif mode=="counter" and glaze.active:
        glaze.step(dt)
    elif mode=="hive":
        bees.step(dt)
    elif mode=="shade":
        cove.step(dt)
    elif mode=="patio":
        patio.step(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.position)
    elif mode=="tea":
        tea.tick(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.position)
    elif mode=="sit":
        hero.body.tick(dt,0.)
        hands.camera_controls(dt)
        RenderingServer.global_shader_parameter_set("girl_position",hero.body.position)
    else:
        hero.tick(dt,Vector2.ZERO,lens.yaw,false,false,false)
        quest.actions(dt)
    chime.breeze.tick(chime,dt)
    if mode=="cycle" and milk.chorus.active:milk.chorus.settle(chime,dt)
    quest.pluck.tick(self,dt)
    var take=fruit.tick(dt,(mode=="field" or (mode=="parcel" and fruit.returning>=0)) and hero.grounded)
    if take>=0: quest.got_one(take)
    fairs.tick(dt)
    courier.tick(dt)
    visits.tick(dt)
    film.palms.wait_outside(self,dt)
    bees.tick(dt)
    glaze.tick(dt)
    if mode not in ["lantern","stroll"]:rain.walk(dt)
    voyage.step(dt)
    smith.step()
    taste.tick(dt)
    # Continue the same greeting after the photographer unfreezes the
    # frame. Only an interaction already under way can finish this way.
    var candid=moments.finder.pair
    var watching=mode=="photo" and candid.timing and moments.chosen==moments.FREE
    crowd.tick(dt,lens.cam.position,milk.rolling if mode=="cycle" else null,mode=="field" or (watching and candid.key=="pu"),quest.auto_tag)
    crowd.people.pu.scent.mention(crowd,crowd.people.pu,visits)
    taste.stage()
    skiff.delivery(dt)
    if mode!="stroll":film.hands(dt)
    galley.handmade.face(self,dt)
    scout.prepare(dt)
    pets.bakery.waving=not scout.hint.is_empty()
    stoop.leaves.update(dt,stoop)
    pets.outside=mode=="field" or (watching and candid.key=="cat")
    pets.tick(dt,lens.cam.position)
    crowd.people.pu.scent.acknowledge(crowd)
    if pets.bakery.gesture:
        sound.play("mew",-5.68,1.103)
        sound.play("tinkle",-13.117,1.268,.339)
    scout.pose(dt)
    cove.town_step(dt)
    if mode!="kite":sands.town_step(dt)
    fizz.art.set_air(clock)
    if book.flowerboat or fizz.pollen.flotilla.far:fizz.pollen.flotilla.ambient(fizz.art,clock)
    if mode=="title":film.doorstep.pose(self,film.timer,dt)
    if film.doorstep.hint:film.doorstep.notify(self)
    if film.porch.active: film.porch.cats()
    if pal.phase!="":pal.advance(dt)
    if tram.cat_on: tram.keep_cat()
    milk.kitten_pose()
    pets.collar(dt)
    flower_round.field.tick(dt,lens.cam.position)
    moments.flutter(dt)
    birds.tick(dt,lens.cam.position)
    whistler.tick(dt,lens.cam.position)
    posthouse.tick(dt)
    air.tick(dt)
    town.mill_lift.tick(self,dt)
    if mode!="lantern":rain.cast(dt)
    town.mill_lift.pose(self)
    pack.tick(self,dt)
    quest.dial.drive(quest,dt)
    dress.tick(dt)
    seal.art.flutter(dt)
    if mode=="photo":moments.finder.frame(moments.finder.dt_camera)
    lens.tick(moments.finder.dt_camera if mode=="photo" else dt)
    taste.focus()
    if mode=="chime":chime.focus()
    town.kit.distance_models(lens.cam.position,prefs.quality)
    town.clear_bell(lens)
    if mode=="chime":
        for signpost in town.signs:signpost.hide()
    else:town.read_signs(lens.cam.position,fairs.viewpoint if fairs.radius>.01 else hero.body.position+Vector3.UP,fairs.radius)
    var speaker=fairs.guest if mode=="party" or (mode=="chat" and film.id=="outing") else null
    # Su can pause by the porch just as the camera cuts from the bell
    # to Granny. Screen passers-by for both visits without moving them.
    if mode=="chat" and film.id in ["small","intro","bell"]:speaker=crowd.people.get(film.partner)
    if mode=="tea":speaker=tea.mom
    if mode=="stroll":speaker=homeward.pair.p
    if mode=="post" and homing.postman:speaker=homing.p
    if mode=="study" and study.phase!="shop":speaker=study.p
    if mode=="lantern" and not lantern.flight.active:speaker=lantern.host.guest
    if mode=="fountain":speaker=fizz.counter.guest
    if galley.sash.active:speaker=crowd.people.lan
    if taste.active:speaker=taste.watching.p
    if skiff.active:speaker=skiff.viewer
    crowd.draw_crowd(lens,speaker,milk.aim_point() if mode=="cycle" else courier.inspected())
    if mode=="study":study.in_frame()
    if mode=="post":homing.hide_neighbours()
    blooms.wear()
    life.tick(dt,lens.cam.position)
    tread.tick(self,dt)
    grass.tick(self,dt)
    hands.controller.field()
    taste.vapour()
    if mode=="sail":voyage.shoal.draw(life)
    if voyage.ship:voyage.ship.wash.tick(dt,voyage.ship,voyage.stage in ["cast","helm","furl"],life)
    quest.harvester.press(self)
    quest.shore.press(self)
    galley.draught.gloves(hero.body,book.phase>=Book.BAKED)
    quest.pluck.reveal(self,dt)
    if mode!="lantern":rain.draw(dt)
    air.draw()
    visits.draw()
    bees.draw()
    dress.glow()
    fairs.draw()
    if mode=="tea": tea.draw()
    if mode=="field":patio.signboard()
    if mode=="patio" or patio.offered():patio.draw()
    if mode=="cater":provisions.aroma()
    courier.draw()
    milk.draw()
    birds.draw()
    whistler.draw()
    cove.draw()
    lantern.draw(dt)
    sands.draw(dt)
    if mode=="stroll":homeward.finish_frame()
    life.pool.visible_instance_count=life.used
    if start_mode=="companion" and mode=="companion":
        sound.step()
        if hero.stepped!=0:book.steps+=1
        if hero.splash:
            tell("鞋子湿啦，麦粒倒是干干爽爽。")
            life.fire(hero.body.position+Vector3.UP*.27,18,.86,Color("c2fbff"))
    if start_mode=="field" and mode=="field":
        sound.step()
        if hero.stepped!=0: book.steps+=1
        if hero.dipped: sound.play("thud",-9.2,.84)
        if hero.splash:
            tell("浪把小满送回了岸边，东西都在。")
            quest.auto_tag=""
            life.fire(hero.body.position+Vector3.UP*.27,18,.86,Color("c2fbff"))
        if hero.glide>.46:
            if not book.ever_glide:
                book.ever_glide=true
                tell("抓住风啦！松开跳跃就会收伞。",2.8)
            var distance=hero.body.position-hero.jump_at
            book.best_flight=maxf(book.best_flight,Vector2(distance.x,distance.z).length())
            if distance.y>3.6: quest.stamp(2)
func picture(pin=false):
    if taking_picture or modal!="":return
    var where=mode
    if DisplayServer.get_name()=="headless":return
    taking_picture=true
    exposing=true
    ui.visible=false
    var sheet=Exposure.plate(self,pin)
    sound.play("shutter")
    await RenderingServer.frame_post_draw
    var image=Exposure.develop(self,sheet)
    var leaving=leave_after_shot
    leave_after_shot=false
    exposing=false
    taking_picture=false
    ui.visible=true
    var same_place=mode==where and modal==""
    # Back may cancel a frame selection, never a requested download.
    if not image or image.is_empty():
        tell("这次没有存下照片。")
    elif not pin or (same_place and not leaving):
        ui.shot_delay=.214
        sound.play("advance",-1.,1.079,.17)
        if pin:prints.offer(image)
        else:save_image(image)
    if leaving and same_place:back()
func save_image(image,base="Windbell"):
    var noun="画" if base=="Qinglan-Painting" else "照片"
    var file=base+"-"+Time.get_datetime_string_from_system(false,true).replace(":","-").replace(" ","_")+"-%03d.png"%(Time.get_ticks_msec()%1000)
    if OS.has_feature("web"):
        JavaScriptBridge.download_buffer(image.save_png_to_buffer(),file,"image/png")
        tell(noun+"正在下载")
        return true
    var place=OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
    if test_mode: place=ProjectSettings.globalize_path("res://../build")
    if place.is_empty() or not DirAccess.dir_exists_absolute(place): place=OS.get_user_data_dir()
    var result=image.save_png(place.path_join(file))
    if result!=OK:
        place=OS.get_user_data_dir()
        result=image.save_png(place.path_join(file))
    tell(noun+"已存到  "+place if result==OK else "这次没有存下"+noun+"。",3.8)
    return result==OK
