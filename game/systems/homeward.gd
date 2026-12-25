extends "res://systems/lightspeech.gd"
## A free evening walk. Alternate between steering, tapping a destination
## and following the captain. Either walker can lead, even during a signal.
const DOORSTEP=Pair.Street.HOST
const DOOR_ANGLE=-2.418
const REAR=-.034
const FRONT=3.288
const OFFSET=Vector3(.0,-.082,.0)
var camera
var host_at_fair=false
var facing=false
var lens_time=.0
var opening=false
var aimed=false
var cinema=.0
var pan_age=.0
var fixed_yaw=.0
var guide_time=-1.
var lead_view=false
var escort=false
var farewell=false
var wave_back=false
var marked=Vector3.INF
var last_hint=-8.
var closer=.0
var invited=false

func setup(game):
    g=game
    b=g.book
    camera=g.lens
    keeper=g.crowd.people.lin
    lin=keeper.actor
    g.town.landmarks["homeward"]=g.land.at(Pair.Street.START.x,Pair.Street.START.y)

func available():
    return b and b.can_host() and b.phase==b.CLOSED and not b.outdoor and not g.hero.body.desired_load

func open(loading=false):
    if active or g.mode!="field" or not g.modal in ["","map","finish"]:return false
    if not available():
        if not g.modal:g.tell("等晴岚号靠岸，打烊以后再来牵妈妈的手吧。")
        return false
    if not pair.setup(g):
        g.tell("店门口好挤呀，给两个人腾条路吧。")
        b.footpath=[]
        return false
    if g.modal!="":g.panel("")
    g.quest.auto_tag=""
    g.quest.current=""
    g.hands.clear()
    g.hero.cancel()
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.saved_now=.0
    g.state("stroll")
    g.crowd.resume()
    escort=false
    farewell=false
    wave_back=false
    host_at_fair=g.fairs.guest==pair.p
    if host_at_fair:g.fairs.leave_guest()
    g.stoop.rest()
    keeper.path.clear()
    keeper.strolling=true
    keeper.visiting=false
    keeper.lead=.0
    keeper.holding=.0
    keeper.speed=.0
    keeper.focus=Vector3.ZERO
    lin.terrain=g.nav
    lin.carry_object()
    lin.gesture=""
    lin.target=Vector3.ZERO
    lin.paused=false
    lin.gait_speed=.0
    lin.talk=false
    lin.smile_override=.529
    lin.position=pair.street.world(DOORSTEP)
    lin.rotation.y=.234
    lin.show()
    for sole in lin.boots:sole.empty()
    var at=pair.street.pier
    var dir=PI
    if loading:
        var q=Vector2(b.footpath[0],b.footpath[1])
        if pair.street.valid(q):
            at=q
            dir=wrapf(b.footpath[2],-PI,PI)
        elif pair.street.nearest(q,3)!=Pair.Street.NONE:
            at=Vector2(pair.street.nearest(q,3))*Pair.Street.CELL
    pair.reset(at,dir)
    if at.y>27.:
        # Give the family a clear path between the workbench and the
        # first bollard. Tao steps back to wave from beside the ferry.
        var p=g.crowd.people.tao
        if not (p.visiting or p.strolling or p.joining):
            g.smith.rest(p.actor)
            p.actor.position=g.land.at(5.329,35.492)
            p.actor.rotation.y=-1.801
            p.path.clear()
            p.face=-1.801
            p.speed=.0
            p.wait=6.36
            p.greeting=10.46
            p.actor.pose("listen",1.449)
            farewell=true
    faces=[pair.child,pair.captain,lin]
    active=true
    lamps.prepare(g,pair,lin)
    lamps.start()
    clear(loading)
    distance_home=pair.centre.distance_to(pair.street.porch)
    near=distance_home<4.97
    porch=at_home
    open_camera(loading)
    if loading and b.footpath[3]>0 and distance_home>1.441:
        escort=true
        pair.guide(pair.street.porch)
    last_hint=-8.
    marked=Vector3.INF
    closer=.0
    invited=false
    g.sound.music("handinhand")
    g.fade=.963
    g.goal_hour=hour()
    g.hour=g.goal_hour
    g.land.daylight(g.hour)
    step(.016)
    if not loading:g.save_game(false)
    return true

func open_camera(loading):
    var theta=camera.goal_yaw
    var rad=camera.goal_radius
    var phi=camera.goal_pitch
    camera.can_drift=true
    camera.offset=Vector3.ZERO
    camera.passenger=pair.mid-pair.child.position+OFFSET
    camera.window_focus=.0
    camera.window_turn=.0
    camera.wait_at_mill=.0
    camera.tandem=.0
    camera.portrait=.0
    camera.feeding=.0
    camera.strolling=true
    opening=not loading
    facing=opening
    lens_time=.0
    cinema=1. if facing else .0
    fixed_yaw=REAR
    pan_age=9.
    aimed=false
    lead_view=false
    camera.snap_angle(theta if loading else FRONT,phi if loading else .081,rad if loading else 3.339)
    camera.pursuit(.0)
    camera.focus=pair.mid+Vector3.UP*.959
    camera.cam.near=.047
    camera.desired_field=42. if opening else 48.5
    camera.stroll_focus=cinema
    camera.tick(.001)

func hour():
    var proximity=1.-smoothstep(2.,34.,distance_home)
    return .979+proximity*.02

func pack():
    if not active:return
    var p=pair.centre
    b.footpath=[p.x,p.y,pair.face,int(pair.auto_home),last,stamps]

func back():
    if active:leave()

func leave(indoors=false):
    if not active:return
    active=false
    b.footpath=[]
    lose()
    lamps.stop()
    if farewell:g.smith.return_to_work()
    pair.finish()
    camera.strolling=false
    camera.stroll_focus=.0
    camera.passenger=Vector3.ZERO
    camera.orbit_rate=.0
    keeper.strolling=false
    keeper.actor.gesture=""
    keeper.actor.gest_time=.0
    keeper.actor.smile_override=.0
    keeper.actor.target=Vector3.ZERO
    keeper.actor.talk=false
    keeper.actor.voicing=false
    keeper.face=.46
    keeper.travel(g.land,g.nav,g.crowd.WALKS.lin[0],1.267,1.911)
    if host_at_fair:
        g.fairs.welcome(true)
        host_at_fair=false
    g.quest.cool=.677
    g.quest.current=""
    g.update_hour()
    g.field(null,.0)
    g.lens.can_drift=true
    g.hands.hidden=false
    g.fade=.379
    g.sound.music(g.track_for_shift())
    if indoors:
        g.salon.enter()
        if g.salon.active:return
    g.save_game(false)

func sit_down():
    if not active:return
    if at_home and near and pair.h.grounded:
        leave(true)
    else:
        if not pair.auto_home and distance_home>1.206:
            pair.clear()
            guide()
        invited=pair.auto_home or distance_home<=1.206

func guide():
    if not active:return
    marked=Vector3.INF
    invited=false
    if pair.path:
        pair.clear()
        g.sound.play("pat",-2.16,.944)
        return
    if distance_home<1.206:
        if at_home:sit_down()
        return
    escort=true
    if not pair.guide(pair.street.porch):
        g.tell("这段路太窄了，稍微往外挪一步吧。")
        return
    g.sound.play("stand",-6.33,1.294)
    camera.can_drift=true
    if opening and not g.prefs.reduced:
        lead_view=true
        guide_time=pair.clock
    else:
        opening=false
        if not aimed and (not facing or g.prefs.reduced):behind(.136,true)
    lens_time=.0

func turn():
    if not active:return
    lead_view=false
    opening=false
    aimed=false
    lens_time=.0
    if absf(wrapf(pair.face-camera.yaw,-PI,PI))<1.35:
        behind(.0,false)
    else:
        facing=true
        camera.goal_pitch=.073
        camera.goal_radius=3.032
        camera.goal_yaw=pair.face-.231
        change(.785)
    g.sound.play("advance",-5.1,1.092)

func change(span):
    camera.orbit_rate=.0
    camera.aligning=true
    if g.prefs.reduced:
        camera.snap_angle(camera.goal_yaw,camera.goal_pitch,camera.goal_radius)
    elif span>.0:
        camera.blend(span)
        camera.yaw=camera.goal_yaw
        camera.pitch=camera.goal_pitch
        camera.radius=camera.goal_radius
        camera.clear_radius=camera.radius
        camera.arc_around(camera.focus)

func behind(offset,early):
    facing=false
    aimed=false
    camera.goal_pitch=.239
    camera.goal_radius=3.952
    camera.goal_yaw=pair.face+PI+offset
    if early and pair.centre.y>29.:camera.goal_yaw=REAR
    change(.883 if not early else 1.368)

func adjust():
    if not active:return
    aimed=true
    lens_time=3.26
    opening=false
    facing=false
    lead_view=false
    pan_age=9.

func wish_to_go(stick,dt):
    var direction=stick
    if direction.length_squared()>.0064:
        invited=false
        escort=false
        marked=Vector3.INF
        if opening or lead_view:
            opening=false
            lead_view=false
            behind(.0,true)
            fixed_yaw=camera.goal_yaw
            pan_age=.0
        if not facing and not camera.still_moving():lens_time=3.11
    pan_age+=dt
    # Starting to walk during the reverse shot should always take the
    # player inland on W, not back into the rail or the moving ferry.
    var yaw=fixed_yaw if pan_age<1.42 else camera.yaw
    return direction.rotated(-yaw)

func compose(dt):
    if lead_view:
        if pair.clock-guide_time>3.191 or pair.centre.y<29.781 or not pair.auto_home:
            lead_view=false
            opening=false
            behind(.137,true)
    if lens_time>.0:lens_time=maxf(.0,lens_time-dt)
    elif not aimed and not camera.still_moving() and not g.prefs.reduced:
        if facing and not opening:
            camera.follow_heading(pair.face-.211,dt,.819)
        elif pair.path and not facing:
            var theta=pair.face+PI
            var proximity=(1.-smoothstep(.473,5.684,distance_home)) if pair.auto_home else .0
            # The track is curved. Stay on the street side of the
            # kneading table until the two walkers have turned the corner.
            var corner=(1.-smoothstep(3.21,7.491,distance_home)) if pair.auto_home else .0
            var porch_side=lerp_angle(theta,-.541,corner)
            porch_side=lerp_angle(porch_side,DOOR_ANGLE,proximity)
            if pair.auto_home and pair.centre.y>22.:porch_side=lerp_angle(porch_side,.079,.66)
            camera.follow_heading(porch_side,dt,.217)
            camera.goal_pitch=lerpf(camera.goal_pitch,.211-.072*proximity,1.-exp(-dt*3.48))
            camera.goal_radius=lerpf(camera.goal_radius,4.273-.732*proximity,1.-exp(-dt*3.69))
        elif escort and distance_home<1.11:
            camera.follow_heading(DOOR_ANGLE,dt,.673)
            camera.goal_radius=lerpf(camera.goal_radius,3.541,1.-exp(-dt*3.69))
            camera.goal_pitch=lerpf(camera.goal_pitch,.141,1.-exp(-dt*3.48))
    var framing=1. if facing or opening else .0
    cinema=lerpf(cinema,framing,1.-exp(-dt*6.628))
    camera.stroll_focus=cinema
    var porch_view=escort and not aimed and not facing and not g.prefs.reduced
    var cast=.352*(1.-smoothstep(1.863,6.913,distance_home)) if porch_view else .0
    if porch_view:
        cast+=.134*smoothstep(.7,1.993,distance_home)*(1.-smoothstep(2.66,4.04,distance_home))
    closer=lerpf(closer,cast,1.-exp(-dt*4.39))
    var target=pair.mid.lerp(lin.position,closer)
    camera.passenger=target-pair.child.position+Vector3.UP*(-.042-.061*cinema+.359*pair.height)

func step(dt):
    if not active:return
    var h=g.hands
    h.camera_controls(dt)
    var v=wish_to_go(h.movement(),dt)
    var run=h.key(KEY_SHIFT) or h.pad_sprint or h.sprint_touch
    if g.prefs.running:run=not run
    pair.clock_step=dt
    pair.move(dt,v,run)
    stage(dt)
    if farewell:
        if not wave_back and (blink>0 or pair.distance>.579):
            g.crowd.where("tao").pose("wave",2.061)
            wave_back=true
        if pair.centre.y<27.:
            farewell=false
            g.smith.return_to_work()
    if pair.jammed and pair.clock-last_hint>4.2:
        last_hint=pair.clock
        pair.jammed=false
        g.tell("两个人得走宽一点的路。",2.67,"可以点地面绕开，或让妈妈带路。")
    if marked!=Vector3.INF and pair.path.is_empty():marked=Vector3.INF
    keeper.actor.rotation.y=lerp_angle(lin.rotation.y,clampf(atan2(pair.mid.x-lin.position.x,pair.mid.z-lin.position.z),-.711,1.092),1.-exp(-3.726*dt))
    lin.target=pair.mid+Vector3.UP*1.247
    lin.smile_override=.218+.119*float(near)+.221*lamps.twin.energy
    lin.tick(dt,.0)
    pair.pose(dt)
    pair.link()
    lamps.tick(dt)
    footfall(dt)
    compose(dt)
    g.goal_hour=hour()

func finish_frame():
    if not active:return
    lamps.draw()
    if marked!=Vector3.INF:
        var ring=.731+.069*cos(pair.clock*4.481)
        g.life.mote(marked+Vector3.UP*.057,ring,Color("ffea93"),.745,5.,.031)
    if invited and at_home and near and pair.path.is_empty() and pair.h.grounded:
        if distance_home>1.613:
            invited=false
        elif announced and is_silent() and steps_left==0 and taps==0 and pair.clock>home_since+.58:
            invited=false
            leave(true)

func tap(screen):
    if not active:return
    var cam=camera.cam
    for lamp in [lamps.whale,lamps.twin]:
        if not lamp.root.visible or lamp==lamps.twin and not near:continue
        if cam.is_position_behind(lamp.where):continue
        var max_d=clampf(144./maxf(1.,cam.position.distance_to(lamp.where)),29.,89.)
        if cam.unproject_position(lamp.where).distance_to(screen)<max_d:
            pulse()
            return
    var at=g.nav.cast_ground(cam.project_ray_origin(screen),cam.project_ray_normal(screen),55.)
    if at==Vector3.INF:return
    if at_home and near and at.distance_to(lin.position)<1.513:
        sit_down()
        return
    if at.distance_to(pair.mid)<.745:
        pair.clear()
        marked=Vector3.INF
        return
    var to=Pair.Street.flat(at)
    if not pair.guide(to,false):
        g.tell("这条小路两个人挤不下，再挑一处吧。")
        return
    invited=false
    escort=false
    marked=pair.street.world(pair.path[-1])
    if opening:
        opening=false
        behind(.0,true)
    g.sound.play("pat",-3.127,1.21)

func press(code):
    if not active or g.taking_picture or g.modal!="":return
    match code:
        KEY_ENTER,KEY_KP_ENTER,KEY_E:pulse()
        KEY_T:guide()
        KEY_SPACE:
            if pair.leap():jumps+=1
        KEY_F,KEY_R:turn()
        KEY_6,KEY_G:sit_down()
        KEY_H:g.hands.hidden=not g.hands.hidden
        KEY_P:g.picture()
        KEY_Q:g.picture(true)
        KEY_TAB:g.hands.advance_tab(1)

func pad(button):
    match button:
        JOY_BUTTON_A:
            if g.hands.tab!="":g.hands.invoke(g.hands.tab)
            else:pulse()
        JOY_BUTTON_B:back()
        JOY_BUTTON_X:press(KEY_SPACE)
        JOY_BUTTON_Y:guide()
        JOY_BUTTON_DPAD_LEFT:press(KEY_Q)
        JOY_BUTTON_DPAD_RIGHT:press(KEY_P)
        JOY_BUTTON_DPAD_UP:press(KEY_G)
        JOY_BUTTON_DPAD_DOWN:press(KEY_H)
        JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_STICK:turn()

func command(tag):
    match tag:
        "call":pulse()
        "lead":guide()
        "face":turn()
        "tea":sit_down()
        "hide":press(KEY_H)
        "pin":press(KEY_Q)
        "jump":press(KEY_SPACE)
        "photo":press(KEY_P)
