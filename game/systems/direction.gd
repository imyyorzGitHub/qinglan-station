extends RefCounted
## Framing and blocking for the chapter. The camera, light, cast, props
## and save use exactly the same world as the player-controlled scenes.
const Tale=preload("res://systems/tale.gd")
const Book=preload("res://systems/bakery.gd")
const Names=preload("res://actors/crowd.gd").ALIASES
var g
var town
var land
var lens
var hero
var crew
const Phrase=preload("res://actors/phrase.gd")
var phrase
var readout=[]
var spoken_time=.0
var reading_start=.0
var revealed=false
var strip=[]
var id=""
var name=""
var line=""
var partner=""
var number=0
var timer=.0
var age=.0
var animation=""
var duration=.0
var events={}
var from=Vector3.ZERO
var target=Vector3.ZERO
var stage=0
var center=Vector3.ZERO
var tangent=Vector3.RIGHT
var facing=Vector3.BACK
var tight=false
var zoom=43.
var drift=.007
var follow=.0
var frame=""
var intake=Vector3.ZERO
var last_view=""
var aside=false
var sender
var recipient
var exchange_age=.0
var doorstep=preload("res://actors/windowsill.gd").new()
var porch=preload("res://actors/first_breeze.gd").new()
var reunion=preload("res://actors/reunion.gd").new()
var palms=preload("res://actors/mailclap.gd").new()
var lane=preload("res://actors/laneshot.gd").new()
var keepsake=preload("res://actors/keepsake.gd").new()
func setup(scene):
    g=scene
    town=g.town
    land=g.land
    lens=g.lens
    hero=g.hero
    crew=g.crowd
func stage_shot(origin,look,fov=43.,time=.0):
    lens.cam.near=.047
    from=origin
    target=look
    zoom=fov
    age=.0
    lens.staging(origin,look,fov,time)
func title(reset=true):
    var x=hero.body
    if reset:
        hero.warp(land.at(-2.89,3.46),.44)
        x.carry_object(town.kit.make("Saltbread",null,Vector3.ZERO,0.,1.14))
        crew.where("lin").position=land.at(-4.62,-1.51)
        x.hat_angle=-.076
        g.pets.waiting=true
        g.pets.cat.position=land.at(-3.53,3.79)
        g.pets.cat.rotation.y=.19
        g.pets.speed=0.
        hero.focus=x.position+Vector3(1.47,1.44,2.81)
        for _j in 15: hero.tick(.047,Vector2.ZERO,0.,false,false,false)
        var normal=Vector3(.48,0.,.877)
        var right=Vector3(normal.z,0.,-normal.x)
        var spot=x.position-right*.936+Vector3.UP*.949
        stage_shot(spot+normal*2.74+Vector3.UP*.28,spot,41.76)
        timer=.0
    else:
        var t=timer
        var l=sin(t*.291)
        lens.track(from+Vector3(.082*l,.024*sin(t*.51),.077*cos(t*.31)),target+Vector3(.0,.022*cos(t*.43),.03*l),zoom+.31*l)
        hero.focus=x.position+Vector3(.31+1.28*absf(sin(t*.387+1.84)),1.37+.24*sin(t*.64),2.64)
        x.smile_override=.87*pow(maxf(.0,cos(t*.81-2.78)),13.)
        doorstep.look(g,t)
func clear():
    palms.stop(self)
    lane.stop(self)
    doorstep.leave(g)
    g.sound.readings.fade()
    readout=[]
    g.smith.finish()
    porch.away()
    if reunion.ready: reunion.finish()
    if keepsake.ready:keepsake.finish()
    finish_exchange()
    crew.resume()
    crew.stand_back=false
    lens.cam.near=.047
    hero.body.smile_override=.0
    hero.focus=Vector3.ZERO
    hero.body.hat_angle=.0
    hero.body.hand_in_hand=.0
    crew.where("lan").hand_in_hand=.0
    g.pets.waiting=false
    name=""
    line=""
    frame=""
    number=0
    timer=.0
    age=.0
    partner=""
    animation=""
    strip.clear()
func to_bell():
    hero.warp(land.at(-.71,.088),2.86)
    hero.body.carry_object()
    var granny=crew.where("lin")
    granny.position=land.at(-1.906,-.275)
    granny.rotation.y=.93
    granny.carry_object(town.kit.make("Saltbread",null,Vector3.ZERO,0.,1.07))
func to_boat():
    hero.warp(land.at(2.41,33.93),.83)
    var uncle=crew.where("tao")
    uncle.position=land.at(3.691,34.29)
    uncle.rotation.y=-1.04
func arrival():
    crew.on_deck=false
    crew.people.lan.greeting=.0
    crew.where("lan").rotation=Vector3.ZERO
    crew.where("lan").target=Vector3.ZERO
    crew.where("lan").visible=true
    crew.where("lan").position=land.at(3.17,35.92)
    crew.where("lan").rotation.y=-2.68
    crew.where("tao").position=land.at(5.13,35.11)
    crew.people.tao.face=-1.84
func welcome():
    arrival()
    var mom=crew.where("lan")
    mom.position=land.at(3.66,35.64)
    mom.rotation.y=-1.99
    hero.warp(land.at(2.37,35.03),.94)
    crew.where("tao").position=land.at(5.43,35.35)
# Hands meet before responsibility for a prop changes. Also settle the
# exchange immediately if a player advances the line or skips the scene.
func exchange(giver,taker):
    if not is_instance_valid(giver.carry): return
    sender=giver
    recipient=taker
    exchange_age=.0
    giver.pose("pass",1.271)
    taker.pose("pass",1.368)
    taker.vessel=giver.vessel
    taker.vessel_size=giver.carry.global_basis.get_scale().x/taker.scale.x
    taker.desired_load=true
    crew.people[partner].focus=crew.eye("man")+facing*.109
func hands(dt):
    if palms.active:palms.pose(self)
    if g.smith.close:g.smith.waiting_palms()
    if hero.body.hand_in_hand>.0001:
        var mom=crew.where("lan")
        var root=hero.body
        var ground=root.position.lerp(mom.position,.491)
        var sway=.012*sin(root.clock*1.88)
        var shared=ground+root.basis*Vector3(.0,.746+.006*sin(root.clock*2.061),.126+sway)
        root.clasp(shared,root.basis)
        mom.clasp(shared,root.basis)
    if not is_instance_valid(sender): return
    exchange_age+=dt
    var t=smoothstep(.354,.823,exchange_age)
    var obj=sender.carry
    if not is_instance_valid(obj):
        finish_exchange()
        return
    var a=sender.item_spot.global_transform
    var b=recipient.item_spot.global_transform
    b.basis=b.basis*Basis(Vector3.UP,PI)
    var tray=a.interpolate_with(b,t)
    tray.origin.y+=.012*sin(t*PI)
    var size=lerpf((.873 if id=="repair" else 1.07)*sender.scale.x,.873 if id=="repair" else 1.077,t)
    tray.basis=tray.basis.orthonormalized().scaled(Vector3.ONE*size)
    obj.global_transform=tray
    if sender.vessel in ["Saltbread","Copper"]:
        sender.support_load(obj,false,smoothstep(.0,.6,t),1.-smoothstep(.54,.958,t))
        recipient.support_load(obj,true,1.-smoothstep(.4,1.,t),smoothstep(.047,.412,t))
    if t>=.999: finish_exchange()
func finish_exchange():
    if not is_instance_valid(sender): return
    if is_instance_valid(sender.carry):
        var obj=sender.carry
        sender.carry=null
        sender.desired_load=false
        sender.item_spot.remove_child(obj)
        recipient.carry_object(obj)
        obj.scale=Vector3.ONE*((.873 if id=="repair" else 1.077)/recipient.scale.x)
        obj.rotation.y=PI

        if id=="intro": recipient.smile_override=.65
    else: recipient.desired_load=false
    sender=null
    recipient=null
    if partner in crew.people: crew.people[partner].focus=crew.eye("man")+facing*.51
func start_chat(key,words,friend):
    g.state("chat")
    id=key
    partner=friend
    hero.hold_still(.26)
    hero.body.smile_override=.0
    strip=words.duplicate(true)
    events={}
    g.pets.waiting=true
    if id=="intro": to_bell()
    if id in ["dock","repair"]: to_boat()
    if id=="bell":
        hero.warp(land.at(.146,-.703),PI)
        hero.body.carry_object()
        crew.where("lin").position=land.at(-1.361,.095)
        crew.where("lin").rotation.y=1.611
    if id=="return": welcome()
    crew.meet(friend)
    if id=="small" and not palms.active:lane.footing(self)
    var one=hero.body.position
    var two=crew.where(friend).position
    center=(one+two)*.5
    tangent=(two-one)
    tangent.y=.0
    if tangent.length()<.019: tangent=Vector3.RIGHT
    tangent=tangent.normalized()
    facing=Vector3(tangent.z,.0,-tangent.x)
    var pref=lens.cam.position-center
    if partner=="tao" or id=="return": pref=Vector3(0.,0.,-1.)
    if id in ["intro","bell"]: pref=Vector3.BACK
    if facing.dot(pref)<0.: facing*=-1.
    if id not in ["dock","intro","repair","bell","return"]:
        var test=g.nav.camera_space(center+Vector3.UP*1.33,facing,2.665)
        if test<1.84 and g.nav.camera_space(center+Vector3.UP*1.33,-facing,2.665)>test: facing*=-1.
    crew.people[partner].focus=crew.eye("man")+facing*.51
    hero.focus=crew.eye(friend)+facing*.51
    if id!="bell": hero.turn_to(two+facing*.82,.0,true)
    if id=="intro": hero.turn_to(town.bell.global_position,0.,true)
    number=-1
    frame=""
    next()
    if id=="intro": porch.start(g)
func advance(force=false):
    if porch.active:
        if not force:
            porch.tap()
            return
        porch.restore()
    if not force and timer<.19: return
    if palms.active and number==palms.LINE:
        if palms.asking(self) or force:
            revealed=true
            palms.tap(self)
        return
    if not force and visible_chars()<line.length():
        revealed=true
        if not readout:
            timer=maxf(timer,line.length()*.035+.17)
            crew.say("")
    else:
        next()
func visible_chars():
    if revealed:return line.length()
    if readout:return phrase.caption_chars(spoken_time)
    return clampi(floori((timer-.061)/.035),0,line.length())
func audible():
    return not readout.is_empty() and g.sound.awake and g.sound.readings.volume>.0

func repeat_line():
    if g.mode!="chat" or porch.active or not audible():return
    var speaker=strip[number][0]
    revealed=true
    reading_start=timer
    spoken_time=.0
    var actor=crew.where(speaker)
    crew.say(speaker)
    actor.voicing=true
    actor.tick_speech=Vector3.ZERO
    g.sound.readings.begin(readout,true)

func next():
    g.smith.finish()
    finish_exchange()
    if number>=strip.size()-1:
        var tag=id
        clear()
        g.after_chat(tag)
        return
    number+=1
    var cue=strip[number]
    var speaker=cue[0]
    var actor=crew.where(speaker)
    var gesture=cue[2]
    name=Names[speaker]
    line=cue[1]
    timer=.0
    crew.say(speaker)
    revealed=false
    spoken_time=.0
    reading_start=.0
    readout=g.sound.readings.take(speaker,line)
    g.sound.readings.begin(readout,g.sound.awake)
    phrase=Phrase.new(line,{"pu":1.233,"man":1.146,"lin":.954,"lan":1.021}.get(speaker,1.109),readout)
    actor.voicing=true
    actor.tick_speech=Vector3.ZERO
    # A blink on the cut before the next full expression.
    if actor.eye_delay>.0 and actor.eye_delay<minf(1.72,phrase.length):actor.eye_delay=.048
    crew.where(partner).mood="calm"
    hero.body.mood="calm"
    if gesture in ["laugh","surprise"]: actor.mood=gesture
    elif id=="small" and gesture=="wave" and actor.gesture in ["tip","salute","wave"]:
        # Let a greeting that started in the lane finish on camera.
        actor.mood="happy"
    else: actor.pose(gesture,1.43 if gesture!="bell" else 2.03)
    if id=="dock" and number==3:
        actor.mood="consider"
        actor.pose("",.03)
    var old=frame
    frame=cue[3]
    if id=="intro" and number==4:
        exchange(actor,hero.body)
    if id=="dock" and number==0:
        exchange(hero.body,actor)
    if id=="repair" and number==0:
        actor.carry_object(town.kit.make("Moneypurse",null,Vector3.ZERO,.0,1.016))
        actor.hold=.994
        actor.mood="hope" if g.book.can_pay() else "concern"
        frame="purse"
    if id=="repair" and number==1:
        hero.body.carry_object()
        var copper=town.kit.make("Copper",null,Vector3.ZERO,.0,.873)
        actor.carry_object(copper)
        g.smith.begin()
        frame="planish"
    if id=="repair" and number==2:
        exchange(actor,hero.body)
    if id=="dock" and number==1:
        actor.carry_object()
        actor.carry_object(town.kit.make("Blossom",null,Vector3.ZERO,.0,.936))
        frame="blossom"
    if id=="intro" and number==1: hero.turn_to(crew.where(partner).position+facing*.86,.0,false)
    if frame!="bell" and (old=="bell" or number==0):
        hero.focus=crew.eye(partner)+facing*.5
    if id=="small":
        if palms.active:palms.mark(self)
        lane.align(self,cue,old)
        return
    var focal=(crew.eye("man")+crew.eye(partner))*.5-Vector3.UP*.145
    var gap=hero.body.position.distance_to(crew.where(partner).position)
    match frame:
        "purse":
            var eye=crew.eye(speaker)
            var p=eye+tangent*1.146+facing*1.192+Vector3.UP*.047
            var h=eye+tangent*.184+facing*.089-Vector3.UP*.162
            stage_shot(p,h,40.33)
            g.sound.play("coin",-7.,.914)
        "blossom":
            var eye=crew.eye(speaker)
            var p=eye-tangent*1.292+facing*1.16+Vector3.UP*.121
            var h=eye-tangent*.17+facing*.11-Vector3.UP*.169
            stage_shot(p,h,40.3)
        "planish":
            var shot=g.smith.lens_line()
            stage_shot(shot[0],shot[1],shot[2])
        "bell":
            var bell=town.bell.global_position
            stage_shot(bell+Vector3(.676,-.483,1.61),bell-Vector3.UP*.183,38.3,.0)
            hero.focus=bell
        "boat":
            stage_shot(center+Vector3(-1.,1.81,-4.71),center+Vector3(.0,1.34,.29),41.)
        "daisy":
            var shots=g.rain.daisy()
            stage_shot(shots[0],shots[1],44.,.0)
        "face":
            var gaze=crew.eye(speaker)
            var dir=tangent*(1. if speaker=="man" else -1.)
            var p=gaze+dir*.769+facing*1.21+Vector3.UP*.018
            var h=gaze+dir*.084-Vector3.UP*.097
            stage_shot(p,h,37.8,.0)
        _:
            var direction=facing
            var dist=clampf(1.23*gap+.91,2.09,3.61)
            var p=focal+direction*dist+Vector3.UP*.19
            if id not in ["intro","dock","repair","bell","return"]:
                var r=g.nav.camera_space(focal,direction,dist)
                p=focal+direction*maxf(1.02,r)+Vector3.UP*.51
            stage_shot(p,focal,44.,.213 if old==frame else .0)
    if number==0 and id in ["intro","dock","return"]: g.fade=.91
func once(key:String,at:float):
    if timer<at or events.has(key): return false
    events[key]=true
    return true
func begin(key,seconds):
    g.state("film")
    animation=key
    timer=.0
    duration=seconds
    events={}
    hero.hold_still(.13)
    if key=="water":
        intake=town.race.ROOT
        stage_shot(lens.cam.position,intake+Vector3(.67,.0,.36),49.,.33)
    if key=="ship":
        town.ferry.visible=true
        town.docking=.0
        crew.on_deck=true
        crew.where("lan").visible=true
        crew.where("lan").pose("wave",2.31)
        g.sound.music("evening")
        stage_shot(Vector3(-6.18,5.44,27.33),Vector3(-5.,1.67,43.),39.6,.0)
        g.fade=.86
    if key=="end":
        var mom=crew.where("lan")
        hero.warp(land.at(2.854,35.29),.0)
        mom.position=land.at(3.409,35.29)
        mom.rotation.y=.0
        crew.people.lan.focus=Vector3(3.46,2.01,42.3)
        hero.focus=Vector3(2.68,2.21,42.71)
        crew.anchored=true
        crew.stand_back=true
        center=land.at(3.15,35.29)
        g.fade=.66
        stage_shot(center+Vector3(.31,1.59,-2.68),center+Vector3(-.17,1.16,.0),43.,.0)
    if key=="swallows":
        g.rain.sing()
    if key=="reunion": reunion.start(g)
    if key=="pocket":keepsake.start(g)
    if key=="rest":
        g.fade=.0
func reaction(a,active,t,v):
    var motion=strip[number][2]
    if v.talk:
        if motion=="laugh" and t>.806:v.mood="happy"
        if motion=="surprise" and t>.716:v.mood="hope"
    if id=="intro":
        if number==1:a.mood="consider" if t>.693 else "calm"
        elif number==2:
            # Realisation, a glance back towards the missing tongue, worry.
            if t>.692:a.mood="concern"
            var glance=smoothstep(.351,.546,t)*(1.-smoothstep(.73,1.087,t))
            var spot=crew.eye(partner)+.51*facing
            hero.focus=spot.lerp(town.bell.global_position,glance*.433)
        elif number==3:
            if t<.864:a.mood="concern"
            elif t<2.181:a.mood="consider"
            else:a.mood="hope"
    elif id=="dock":
        if number==2 and t>.961:a.mood="consider"
        elif number==3:
            # Think during the ellipsis, then meet his eyes on “我”.
            var toward=crew.eye(partner)+.51*facing
            var glance=smoothstep(.01,.224,t)*(1.-smoothstep(.45,.716,t))
            hero.focus=toward+Vector3.DOWN*.789*glance
            if t<.56:a.mood="consider"
            elif t<.759:a.mood="decided"
            elif t<1.15:a.mood="hope"
            else:a.mood="happy"
            if once("decide",.627):a.pose("cheer",1.527)
    elif id=="return":
        if number==0:active.mood="happy"
        if number==1:a.mood="hope"
        if number==2:a.mood="hope"
        if number==3 and t>1.042:a.mood="happy"

func chat(dt):
    if porch.active: return
    var a=hero.body
    var active=crew.where(partner)
    var t=timer
    var speaker=strip[number][0]
    var speaker_body=crew.where(speaker)
    var elapsed=t-reading_start
    var heard=g.sound.readings.position(elapsed,g.benchmark) if readout else elapsed
    spoken_time=maxf(spoken_time,heard)
    if speaker_body.talk:
        if spoken_time>=phrase.length:
            speaker_body.talk=false
            speaker_body.voicing=false
            speaker_body.mood="calm"
        else:
            speaker_body.tick_speech=phrase.sample(spoken_time)
    reaction(a,active,t,speaker_body)
    if id=="small":lane.respond(self,t,dt)
    if palms.active:
        palms.step(self,dt)
        if timer!=t:return
    if id=="intro" and number==4 and once("finder",1.943):
        var gull=g.whistler.call_back()
        stage_shot(gull+Vector3(-.841,.378,-.619),gull+Vector3(-.047,.182,.049),37.3)
    if frame=="planish":
        g.smith.watch(dt)
    elif frame!="bell":
        var turn=smoothstep(.0,.31,t)*(1.-smoothstep(.83,1.54,t)) if is_instance_valid(sender) else .0
        if palms.active:
            var bias=(.11-.084*palms.peak) if number==palms.LINE else .347
            hero.turn_to(active.position+facing*bias,dt)
        else:hero.turn_to(active.position+facing*lerpf(.86,.028,turn),dt)
    var ease=sin(age*.53)
    if frame=="planish":
        var shot=g.smith.lens_line()
        lens.track(shot[0],shot[1],shot[2])
    elif frame=="daisy":
        var shots=g.rain.daisy()
        var across=1.-smoothstep(.0,1.97,t)
        lens.track(shots[0]+Vector3.UP*.106*across,shots[1],zoom-.66*ease)
    else:
        lens.track(from+Vector3(.024*ease,.003*sin(age*1.2),.0),target,zoom-.66*ease)
    if id=="dock" and number==0 and active.gesture=="" and t>1.38 and active.hold>.9 and not events.has("taste"):
        events["taste"]=true
        active.pose("taste",1.21)
    if palms.active and number==palms.LINE:return
    if g.prefs.autoplay:
        var breath=maxf(phrase.length+.449,1.167+.131*line.length())
        if frame=="planish":breath=maxf(breath,4.31)
        if id=="intro" and number==4:breath=maxf(breath,3.98)
        if elapsed>=breath and spoken_time>=phrase.length:next()
func film(dt):
    var t=timer
    match animation:
        "pocket":keepsake.prepare(dt)
        "swallows": g.rain.flutter(t)
        "water":
            if t<1.72:
                var run=smoothstep(.0,1.82,t)
                var p=intake+Vector3(4.71,3.85,2.03+5.76*run)
                var look=intake+Vector3(1.21,-1.86*run,.81+run*5.46)
                lens.track(p,look,46.1)
            elif t<3.6:
                var wheel=town.wheel.global_position
                if once("mill",1.72):
                    stage_shot(wheel+Vector3(3.21,1.73,4.26),wheel+Vector3(-.14,-.36,.33),50.2)
                    g.sound.play("slide",-8.3,.86)
                lens.track(from+Vector3(.0,.0,.44*sin((t-1.72)*.71)),target,zoom)
            else:
                var pond=town.race.pond.global_position
                if once("ducks",3.6):
                    stage_shot(pond+Vector3(3.97,1.68,1.56),pond+Vector3(-.53,.27,-.09),48.6)
                lens.track(from+Vector3(.0,.3*(t-3.6),.19*(t-3.6)),target,zoom)
        "ship":
            town.docking=clampf(t/duration,.0,1.)
            if once("deck",duration*.46): crew.where("lan").pose("wave",duration*.46)
            if once("ahoy",duration*.649):
                crew.where("tao").pose("wave",1.89)
                crew.people.tao.focus=town.ferry.position+Vector3.UP*2.64
                crew.anchored=true
            var cut=duration*.608
            if t<cut:
                var dst=town.ferry.position
                var camera=dst+Vector3(-11.36+t*1.37,4.48,-12.14-t*.62)
                lens.track(camera,dst+Vector3(.73,1.71,.0),29.84)
                if once("horn",.53): g.sound.play("horn",-1.)
            else:
                if once("jetty",cut):
                    stage_shot(Vector3(.63,3.39,28.74),Vector3(3.71,2.41,39.11),43.4)
                var wave=smoothstep(cut,duration,t)
                lens.track(from+Vector3(.51*wave,.0,.51*wave),target,zoom-2.*wave)
        "end":
            var k=smoothstep(.03,1.03,t)
            hero.body.hand_in_hand=k
            crew.where("lan").hand_in_hand=-k
            var z=smoothstep(.03,duration+.76,t)
            lens.track(from+Vector3(-3.69*z,2.26*z,-4.1*z),target+Vector3(-.73*z,.361*z,.067*z),zoom+2.1*z)
            if once("late",1.19): g.sound.play("tinkle",-3.1)
        "rest":
            g.fade=smoothstep(.0,1.11,t)
    if timer>=duration: end_film()
func end_film():
    var key=animation
    clear()
    g.after_film(key)
func skip():
    if g.mode=="chat":
        var key=id
        clear()
        g.after_chat(key)
    elif g.mode=="film": end_film()
func tick(dt):
    timer+=dt
    age+=dt
    match g.mode:
        "title": title(false)
        "chat": chat(dt)
        "film": film(dt)
