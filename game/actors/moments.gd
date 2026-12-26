extends RefCounted
## A loaf is fragrant. The wind will take a hat and, on a quiet morning,
## a butterfly might accept an invitation. None of this locks movement.
const Grip=preload("res://actors/cradle.gd")
const NAMES=["随心","扶帽","眨眨眼","等一只蝴蝶","挥挥手","闻面包","妈妈的信"]
const FREE=0
const HAT=1
const PEACE=2
const MOTH=3
const WAVE=4
const LOAF=5
const LETTER=6
var post=preload("res://actors/windpost.gd").new()
var g
var h
var body
var c
var wings:Node3D
var left:Node3D
var right:Node3D
var pose=FREE
var chosen=FREE
var clock=.0
var rest_time=.0
var last_wave=-4.
var turn=0
var amount=.0
var at=.0
var span=.0
var daydream=3.357
var arc=Vector3.ZERO
var point=Vector3.ZERO
var finger=Vector3.ZERO
var camera=Vector3.ZERO
var familiar=false
var took_away=false
var journal=false
var unfold=false
var sweet=false
var close=false
var aim=null
var error=.0
var flight=.0
var focus_override=false
var iris=preload("res://actors/iris.gd").new()
var finder=preload("res://actors/closeups.gd").new()

func setup(game):
    g=game
    h=g.hero
    c=g.lens
    finder.setup(g)
    iris.setup(g)
    post.setup(g)
    body=h.body
    wings=Node3D.new()
    wings.name="Tangerine"
    g.town.add_child(wings)
    left=g.town.kit.make("ButterL",wings)
    right=g.town.kit.make("ButterR",wings)
    wings.visible=false

func can_read():
    if g.modal!="mail" or g.mode!="field" or not h.grounded:return false
    var i=g.memo
    return i>=0 and i<g.book.letters.size() and int(g.book.letters[i]) in [5,6,7]

func read_stamp():
    if not can_read():return
    var which=int(g.book.letters[g.memo])-5
    g.panel("")
    h.hold_still(.091)
    h.focus=Vector3.ZERO
    enter(true)
    journal=true
    unfold=true
    if chosen!=LETTER:
        chosen=LETTER
        front()
    post.memory=which
    begin(LETTER,99999.)
    post.rustled=true
    at=1.124
    amount=1.

func enter(from_mail=false):
    journal=false
    unfold=false
    var caught=not from_mail and pose==LETTER and span>.0 and at<span-.549
    var lifted=maxf(.0,at)
    clear()
    g.state("photo")
    finder.enter(not from_mail)
    camera=Vector3(c.goal_yaw,c.goal_pitch,c.goal_radius)
    familiar=c.can_drift
    c.can_drift=false
    close=false
    sweet=body.vessel=="Saltbread"
    g.toast_time=.0
    if caught:
        chosen=LETTER
        begin(LETTER,99999.)
        at=lifted
        post.rustled=at>.183
        amount=smoothstep(.0,.661,at)
        front()

func compose():
    c.goal_yaw=body.rotation.y+(-.517 if chosen==LETTER else .197)
    c.goal_radius=2.183 if chosen==LETTER else 2.356
    c.goal_pitch=-.032 if chosen==LETTER else .095
    c.aligning=true

func front():
    if g.mode!="photo":return
    if finder.active:
        finder.portrait()
        return
    close=not close
    if close:
        compose()
    else:
        c.goal_radius=camera.z
        c.goal_pitch=camera.y
        c.goal_yaw=camera.x
        c.aligning=true
    if g.prefs.reduced:c.snap_angle(c.goal_yaw,c.goal_pitch,c.goal_radius)

func leave():
    if finder.flight.active:
        finder.flight.leave(finder)
        return
    var watching=finder.active
    finder.clear()
    iris.release()
    if took_away: g.restore_cargo()
    took_away=false
    h.focus=Vector3.ZERO
    c.can_drift=familiar
    c.portrait=.0
    c.portrait_at=c.PAIR
    post.framing=.0
    c.portrait_field=26.15
    c.snap_angle(camera.x,camera.y,camera.z)
    clear()
    g.state("field")
    c.pursuit(.39 if not g.prefs.reduced and not watching else 0.)
    if journal:
        var ix=g.book.letters.find(5+post.memory)
        if ix>=0:g.memo=ix
        g.panel("mail")
        g.parent_menu="ledger"
        journal=false
        unfold=false

func has_letter():
    return not finder.flight.active and g.book.wind_mail()>0

func shift(step):
    if finder.active:
        finder.advance(step)
        return
    var count=6 if sweet else 5
    var extra=has_letter()
    var next=posmod((count if chosen==LETTER else chosen)+step,count+int(extra))
    select(LETTER if extra and next==count else next)

func select(index):
    if g.mode!="photo":return
    if finder.flight.active:
        finder.flight.frame(finder,index,finder.flight.side,false)
        return
    finder.frozen=false
    if finder.active:finder.back()
    unfold=false
    var before=chosen
    chosen=LETTER if index==LETTER and g.book.wind_mail()>0 else posmod(index,6 if sweet else 5)
    if not close and chosen!=FREE:front()
    elif close and before!=chosen and (before==LETTER or chosen==LETTER):
        compose()
        if g.prefs.reduced:c.snap_angle(c.goal_yaw,c.goal_pitch,c.goal_radius)
    if pose==chosen: return
    g.sound.play("pat",-10.,1.08+.061*chosen)

func begin(n,length):
    at=.0
    if n==LETTER:
        var step_back=g.mode=="field" and g.air.on_tiles and not g.prefs.reduced
        at=-post.face_wind(step_back)
        post.collect(g.book)
        post.waiting=.0
    else:post.clear()
    pose=n
    span=length
    amount=.0
    aim=null
    if n==MOTH:
        flight=.0
        arc=body.to_global(Vector3(-1.523,1.861,1.151))
        wings.position=arc
    if g.mode!="photo":return
    if n in [FREE,LOAF]:
        if took_away:
            g.restore_cargo()
            took_away=false
    elif body.desired_load:
        body.carry_object()
        took_away=true

func clear():
    if not body:return
    post.clear()
    body.ease=Vector3.ZERO
    body.wink=.0
    body.delight=.0
    body.helm=.0
    body.sniff=.0
    if focus_override:h.focus=Vector3.ZERO
    focus_override=false
    wings.visible=false
    chosen=FREE
    pose=FREE
    amount=.0
    rest_time=.0
    daydream=3.357
    span=.0
    at=.0
    flight=.0
    aim=null

func idle(dt):
    post.waiting=maxf(.0,post.waiting-dt)
    if g.book.wind_mail()==0 or body.desired_load:post.waiting=.0
    var going=not h.grounded or h.moving_to or h.velocity.length()>.132 or h.jump_queue>.0 or g.hands.movement().length_squared()>.011
    # With a guest on the straw hat, let the landing and the giggle
    # finish before lifting the salt bun to her nose.
    if going or g.whistler.stage=="cap" or body.gesture!="" or g.town.mill_lift.active or span<.0:
        rest_time=.0
        daydream=3.357
        if amount>0.:
            span=-1.
            amount=move_toward(amount,.0,dt*6.37)
            if body.gesture!="" or not h.grounded: amount=.0
        if amount<=.001:clear()
        else:move_body(dt,false)
        return
    var seeds=g.flower_round.field
    var tuft=seeds.gaze()
    if tuft!=Vector3.ZERO:
        if pose!=FREE:clear()
        rest_time=.0
        h.focus=tuft
        focus_override=true
        var after=seeds.time-seeds.tickled
        var smile=smoothstep(.0,.237,after)*(1.-smoothstep(.447,1.21,after))
        body.delight=smile*.946
        return
    if focus_override and pose==FREE:clear()
    rest_time+=dt
    if pose!=FREE:
        at+=dt
        amount=smoothstep(.0,.661,at)*(1.-smoothstep(span-.547,span,at))
        if at>=span:
            clear()
            rest_time=2.
            daydream=7.68+sin(clock)*1.52
            return
    if pose==FREE and post.waiting>.0 and rest_time>.212:
        begin(LETTER,4.627)
    if pose==FREE and rest_time>.123 and clock>last_wave+5.61:
        for name in g.crowd.people:
            var other=g.crowd.people[name].actor
            if not other.visible or other.gesture!="wave" or other.gest_time>.949:continue
            var near=other.position-body.position
            near.y=.0
            if near.length()>3.29 or near.normalized().dot(body.basis.z)<.398:continue
            if body.desired_load:continue
            begin(WAVE,1.734)
            aim=g.crowd.eye(name)
            last_wave=clock
            break
    if pose==FREE and rest_time>daydream:
        rest_time=.0
        if body.vessel=="Saltbread":
            begin(LOAF,2.792)
        elif not body.desired_load:
            var calm=g.rain.enabled
            var green=g.yard.by_flowers(body.position)
            begin(MOTH if not calm and (green or turn%3==2) else HAT,5.161 if green or turn%3==2 else 3.301)
            turn+=1
    if pose!=FREE:move_body(dt,false)

func pose_camera(dt):
    var target=1. if chosen==LETTER else .0
    post.framing=move_toward(post.framing,target,dt*2.36)
    var q=smoothstep(.0,1.,post.framing)
    # The cap is taller than the straw hat. Keep a little sky above it.
    var cap=g.book.clothes==1
    c.portrait_at=Vector3(-.04,1.218,.076).lerp(Vector3(.066,1.204 if cap else 1.166,.077),q)
    c.portrait_field=lerpf(26.15,22.16 if cap else 20.584,q)
    c.portrait=move_toward(c.portrait,1. if close else .0,dt*(1.61 if close else 2.17))

func update(dt):
    clock+=dt
    post.release_feet()
    if g.mode=="field":
        idle(dt)
        return
    if g.mode=="study":return
    if g.mode!="photo":
        if pose!=FREE:clear()
        return
    pose_camera(dt)
    post.waiting=.0
    if chosen!=pose:
        amount=move_toward(amount,.0,dt*4.11)
        if amount<=.001:
            begin(chosen,99999.)
    else:
        at+=dt
        amount=smoothstep(.0,.661 if pose==LETTER else .47,at) if pose!=FREE else .0
    move_body(dt,true)

func move_body(dt,sitting):
    var k=amount
    var wave=sin(at*2.11)
    var focus=null
    var grin=.097 if sitting else .0
    var tilt=Vector3.ZERO
    var lift=.0
    body.wink=.0
    body.sniff=.0
    if sitting and not finder.active and c.cam.global_position.distance_to(body.global_position)>.681:
        var forward=c.cam.global_position-body.global_position
        forward.y=.0
        if body.basis.z.dot(forward.normalized())>.035:
            focus=c.cam.global_position
    match pose:
        HAT:
            tilt=Vector3(.028,-.164,.088+.029*wave)
            lift=(.041+.032*wave)*k
            grin+=.082*k
            if not sitting: focus=body.to_global(Vector3(1.17,1.815,2.97))
        PEACE:
            grin=.201*k
            body.wink=k*(.941+.059*wave)
            tilt=Vector3(.038,.081,.139+.037*wave)
        MOTH:
            tilt=Vector3(-.021,-.24,.091)
            grin+=.106*k
            focus=body.to_global(Vector3(-.262,1.216,.514))
        WAVE:
            tilt=Vector3(.023,-.151,.089*wave)
            if aim!=null:focus=aim
            grin+=.876*k
        LETTER:
            post.turn(at)
            if not post.rustled and at>.183 and span>0.:
                g.sound.play("notepaper",-8.,1.086)
                post.rustled=true
            if not g.prefs.reduced:post.breeze(at,k)
            if at<.132:focus=body.to_global(Vector3(-.916,1.446,1.76))
            var q=post.landscape(at)
            lift=.021*q*k
            tilt=Vector3(-.014,.063,-.063).lerp(Vector3(.008,.021,.032),q)
            grin=(.073+.139*smoothstep(.927,2.146,at)+.466*exp(-pow((at-1.621)*6.77,2.)))*k
            if k>.043:focus=post.focus(body,at)
        LOAF:
            body.sniff=k
            grin+=.92*k
            tilt=Vector3(-.011,.021,.099)
            if k>.032:focus=body.item_spot.global_position
    body.ease=tilt*k
    body.helm=lift
    body.delight=grin
    focus_override=focus!=null
    if focus_override: h.focus=focus
    elif sitting:h.focus=Vector3.ZERO

func palms():
    var front=g.mode=="photo"
    if not front and g.mode not in ["field","study"]:return
    var k=amount
    var swirl=sin(at*6.99)
    error=.0
    if k<.001:return
    if pose==LETTER:
        var release=chosen!=LETTER if front else (at>span-.551 or span<.0)
        post.hold(body,at,k,release)
        if unfold and post.ready(self):
            unfold=false
            if not finder.active:finder.switch()
        error=post.error
        return
    var reach=Vector3.ZERO
    var twist=Basis.IDENTITY
    var pole=Vector3(-.847,-1.,-.783)
    var fist=.0
    var part=.122
    var skyward=Basis(Vector3.BACK,Vector3.DOWN,Vector3.RIGHT)
    var bend=.0
    match pose:
        HAT:
            var hood=body.bone("Hat")
            # Brims and the pleated band have different radii.
            var cloth=body.outfit!="man"
            var spot=Vector3(-.291,-.044,.135)
            if body.outfit=="apron":spot=Vector3(-.157,-.016,.105)
            elif body.outfit=="sailor":spot=Vector3(-.153,-.036,.125)
            var brim=hood*spot
            twist=skyward.rotated(Vector3.UP,1.86 if not cloth else 2.3)
            twist=twist.rotated(Vector3.FORWARD,.26)
            point=brim
            reach=brim-twist*Vector3(.014,-.085,.018)
            if cloth:reach.x-=.018
            fist=.276
            part=.067
            pole=Vector3(-.678,-.662,.451)
        PEACE:
            point=Vector3(-.219,1.196,.199)
            twist=skyward.rotated(Vector3.BACK,.111+.069*swirl)
            twist=twist.rotated(Vector3.UP,.277)
            reach=point
            fist=.872
        WAVE:
            point=Vector3(-.318+.041*swirl,1.285+.021*cos(at*4.6),.19)
            twist=skyward.rotated(Vector3.BACK,.231-.418*swirl)
            twist=twist.rotated(Vector3.UP,.331)
            reach=point
            part=.174
            fist=.038
        MOTH:
            point=Vector3(-.183,1.116+.015*swirl,.308)
            twist=Grip.RIGHT.rotated(Vector3.UP,-.367).rotated(Vector3.RIGHT,-.547)
            reach=point
            fist=.44
            part=.031
            bend=1.
        _:return
    Grip.solve(body,-1.,reach,twist,pole,k)
    body.fingers(-1.,"R",fist*k+.167*(1.-k),part,bend)
    if pose==PEACE:
        body.rot("IndexR",-.332*k,.0,-.084*k)
        body.rot("IndexTipR",.0,.0,.032*k)
        body.rot("MiddleR",.304*k,.0,-.054*k)
        body.rot("MiddleTipR",.01,.0,.021*k)
        body.rot("ThumbR",.089*k,.633*k,.663*k)
    error=body.bone("HandR").origin.distance_to(reach)
    finger=body.to_global(body.bone("IndexTipR")*Vector3(.008,-.021,.0))

func flutter(dt):
    if not wings:return
    var wanted=pose==MOTH and amount>.113 and g.mode in ["photo","field"]
    var time=at
    var q=flight
    flight=move_toward(flight,1. if wanted else .0,dt*(.554 if wanted else 1.23))
    wings.visible=flight>.002
    if not wings.visible:return
    var k=smoothstep(.067,1.,flight)
    var clockwork=smoothstep(.698,1.,flight)
    var dest=finger
    if not wanted:
        dest=wings.position
        dest+=Vector3(.489,1.136,.886)*dt
        wings.position=dest
    else:
        var away=Vector3(.161*sin(time*6.),.215*sin(time*3.1),.307*cos(time*3.7))
        wings.position=arc.lerp(dest,k)+sin(k*PI)*away
    var yaw=body.rotation.y+lerpf(-.32,3.894,clockwork)
    var roll=lerpf(.42*cos(time*1.97),.19+.123*sin(time*2.12),clockwork)
    wings.rotation=Vector3(-.076+.127*cos(time*2.11),yaw,roll)
    var wave=lerpf(.492+.831*sin(clock*26.04),.748+.432*cos(time*3.61+.76*sin(time*4.67)),clockwork)
    wings.scale=Vector3.ONE*(1.18*smoothstep(.0,.321,flight))
    left.rotation.z=wave
    right.rotation.z=-wave
    if q<.971 and flight>=.971:g.sound.play("pat",-15.6,1.219)
