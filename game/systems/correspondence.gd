extends RefCounted
## 收件人，阿浦
## The ink on the slip isn't a sale. Only after the addressee actually
## reads it can the invitation affect the next bake.
const Book=preload("res://systems/bakery.gd")
const Notes=preload("res://systems/promises.gd")
const Route=preload("res://systems/south_wind.gd")
const Words=preload("res://actors/phrase.gd")
const UP=Vector3.UP
const PORT=["还有一声发车铃。","我听见船进港啦。","唔，连信都是烤杏子味儿的。","白糖，你绕过灯塔啦？"]
const RATES=[.461,.478,.514,.51,1.,.516,.464,.477,.411,.31,.391,.41,1.161]
const CLOSER=["welcome","choose","stamp","write","written","fold","lift_note","summon","hello","clasp","launch"]
var g
var b
var a
var h
var p
var pu
var office
var bird
var desk=preload("res://actors/penmanship.gd").new()
var scene=preload("res://actors/messenger.gd").new()
var spin=scene.crossing
var road=spin.road
var phase=""
var code=1
var t=.0
var previous=.0
var clock=.0
var part=.0
var speed=.0
var touches=0
var nuzzle=.0
var paper=0
var received=false
var before=0
var tomorrow=true
var ordered=0
var new_pin=false
var alarm=false
var phraser
var spoken=""
var told_by=""
var talking
var voice_time=.0
var hold=.0
var reply=""
var alert=""
var toast=.0
var old_view=Vector3.ZERO
var letterbox=0
var perched=false
var seated=.0
var heading_home=false
var postman=false
var old_yaw=.0
var seat_yaw=.0
var start=Vector3.ZERO
var spot=Vector3.ZERO
var step_time=.0
var book_open=false
var window=.0
var survey=false
var music=false
var wall_index=0
var finger=-1
var taken=-1
var carrying=false
var push=-1
var turn=-1
var hands_free=true
var screen=Vector2.ZERO
var last=Vector2.ZERO
var origin=Vector2.ZERO
var steer=Vector2.ZERO
var by_hand=.0
var slope=.0
var effect
var boosting=.0
var braking=.0
var pointer=""
var waiting_for_input=false

func setup(game):
    g=game
    b=g.book
    h=g.hero
    a=h.body
    p=g.crowd.people.pu
    pu=p.actor
    office=g.posthouse
    bird=office.bird

func available():
    return b and b.home and b.phase in [Book.WAIT,Book.CLOSED] and not a.desired_load

func boxes():
    if not available() or not h.grounded:return 0
    var loc=a.position
    var near_id=0
    var best=3.917
    for key in office.cages:
        # Use the foot of the box, as the normal letter pickup does.
        # The perch itself sticks out on just one side of a rotated box.
        var q=office.cages[key].get_parent().position
        var d=loc.distance_squared_to(q)
        if d<best:
            near_id=key
            best=d
    return near_id

func verb():
    if not b.first_letter:return "给阿浦寄封信"
    var reserved=Notes.pending(b,Notes.date(b))
    return "给阿浦改预订" if reserved else "请白糖送信"

func notify(words,seconds=2.21):
    alert=words
    toast=seconds

func guide():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if not b.home:
        g.tell("等妈妈回家，再托白糖寄信吧。")
    elif not available():
        g.tell("手里还有一炉点心呢，卖完再来吧。")
    elif boxes():
        begin(boxes())
    else:g.quest.seek("pigeon",true)

func reset_input():
    finger=-1
    taken=-1
    carrying=false
    turn=-1
    push=-1
    pointer=""
    steer=Vector2.ZERO
    by_hand=.0
    slope=.0
    boosting=.0
    braking=.0

func stage(next):
    phase=next
    t=.0
    previous=.0
    waiting_for_input=false
    reset_input()

func first(when):
    return previous<when and t>=when

func play(k,extra=.0,pitch=1.,wait=.0):
    g.sound.play(k,extra,pitch,wait)

func hush():
    if is_instance_valid(talking):
        talking.voicing=false
        talking.tick_speech=Vector3.ZERO
        talking.talk=false
    talking=null
    spoken=""
    told_by=""
    hold=.0
    phraser=null

func say(who,words,seconds=2.4):
    hush()
    spoken=words
    told_by="阿浦" if who==pu else "小满"
    talking=who
    voice_time=.0
    phraser=Words.new(spoken)
    hold=maxf(phraser.length+.387,seconds)
    talk(.0)

func talk(dt):
    if hold<=.0:return
    voice_time+=dt
    hold-=dt
    if hold<=.0:
        hush()
        return
    talking.talk=voice_time<phraser.length
    talking.voicing=true
    talking.tick_speech=phraser.sample(voice_time)

func ready():
    g.state("post")
    g.life.stop_trail()
    g.moments.clear()
    g.hands.hidden=false
    g.quest.auto_tag=""
    h.focus=Vector3.ZERO
    h.hold_still(.13)
    h.stepped=0
    h.actual_speed=.0
    a.gesture=""
    a.target=Vector3.ZERO
    a.tick(.0,.0)
    old_view=Vector3(g.lens.yaw,g.lens.pitch,g.lens.radius)
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.visits.talk_time=.0
    postman=false
    alarm=false
    music=false
    received=false
    new_pin=false
    before=b.first_letter
    tomorrow=b.phase==Book.CLOSED
    ordered=Notes.pending(b,Notes.date(b))
    code=ordered if ordered>0 else 1
    if before and not ordered:
        var next=b.postmarks.find(0)
        code=1+(next if next>=0 else b.day%4)
    clock=.0
    nuzzle=.0
    toast=.0
    touches=0
    alert=""
    hide_effect()
    book_open=false
    survey=false
    hands_free=true
    hush()

func locate():
    var centre=office.point(letterbox)
    start=a.position
    old_yaw=a.rotation.y
    var delta=Route.flat(start-centre)
    if delta.length()<.116:delta=Vector3(.62,.0,.86)
    var dir=delta.normalized()
    spot=start
    var best=INF
    var length1=clampf(delta.length(),1.046,1.427)
    for j in [0.,-.49,.49,.961,-.961,1.463,-1.463,1.96,-1.96,2.48,-2.48,PI]:
        var q=centre+length1*dir.rotated(UP,j)
        var here=g.land.at(q.x,q.z)
        if absf(here.y-start.y)>.38 or not g.nav.navigable(here,.318):continue
        var heading1=Route.bearing_to(centre-here)-1.39
        var camera_dir=Basis(UP,heading1)*Vector3(-.16,.0,1.).normalized()
        var clear=g.nav.camera_space(here+UP*1.168,camera_dir,1.606,true)
        var gap=here.distance_to(start)
        if gap>1.19:continue
        if not g.nav.navigable(start.lerp(here,.5),.286):continue
        var score=gap+maxf(.0,1.39-clear)*1.261
        if score<best:
            spot=here
            best=score
    seat_yaw=Route.bearing_to(centre-spot)-1.39
    step_time=.486+.261*spot.distance_to(start)
    if g.prefs.reduced:step_time=.34

func begin(key=0):
    if not available() or not h.grounded or phase!="" or g.modal!="":return
    ready()
    letterbox=key if key in office.cages else 0
    locate()
    office.active=true
    office.capsule.hide()
    perched=not office.taking_air and office.home_id==letterbox
    if not perched:office.call_to(letterbox)
    perched=perched or not office.taking_air
    seated=.0
    bird.show()
    stage("welcome")
    g.fairs.clear_view(spot+UP,.921)
    var at=office.point(letterbox)
    var aim=at+UP*.121 if perched else spot+UP*1.221
    var offset=Basis(UP,seat_yaw)*Vector3(-.531,.137,.962)
    g.lens.staging(aim+offset,aim,38.6,.0 if g.prefs.reduced else .357)
    if not before:say(a,"阿浦说，上回给他寄信的，是他自己。",3.677)
    else:say(a,"白糖，今天也拜托你啦。",2.21)

func open_wall():
    if not b.home or g.modal!="" or not h.grounded or phase!="":return
    ready()
    stage("wall")
    a.target=office.depot
    a.tick(.03,.0)
    office.proofs()
    wall_index=code-1
    var slot=b.postmarks.find(b.postmarks.max())
    if b.postmarks.max()>0:wall_index=slot
    window=.0
    survey=true
    var at=office.front.to_global(Vector3(.0,3.673,2.616))
    var axes=office.front.basis.orthonormalized()
    g.lens.staging(at+axes*Vector3(.031,.061,1.271),at,37.512,.0)
    g.fairs.clear_view(at,.741)
    play("letter",-4.,1.23)
    g.fade=.392

func view_wall(dt):
    var a1=office.front
    var whole=a1.to_global(Vector3(.0,3.673,2.616))
    var along=.0 if survey else 1.
    window=lerpf(window,along,1.-exp(-dt*7.41))
    if g.prefs.reduced:window=along
    var at=whole.lerp(office.slots[wall_index].global_position,window)
    var axis=a1.global_basis.orthonormalized()
    var offset=Vector3(.031,.061,lerpf(1.271,.563,window))
    var eye=at+axis*offset
    var k=1. if g.prefs.reduced else 1.-exp(-dt*11.94)
    g.lens.track(g.lens.shot_end.lerp(eye,k),g.lens.shot_at.lerp(at,k),37.512)
    a.tick(dt,.0)

func perch(dt):
    if not perched:
        var end=office.nest(letterbox)
        if office.hop.move(dt,g.sound,end,-2.633):
            bird.perch_at(end)
            office.taking_air=false
            perched=true
    else:
        var pos=office.point(letterbox)
        seated+=dt
        var to=a.position+UP*1.376
        bird.rotation.y=lerp_angle(bird.rotation.y,Route.bearing_to(to-pos)+.188*sin(clock*2.611),1.-exp(-dt*5.631))
        bird.look_at_point(to,dt)
        bird.tuck=.13
        bird.blink=pow(maxf(.0,sin(clock*2.117)),64.)
        bird.noise(fposmod(seated,6.543))
        bird.pose(dt)
        if seated<=dt and phase=="welcome":play("coo2",-2.,1.087)

func welcome(dt):
    var u=smoothstep(.0,step_time,t)
    var q=start.lerp(spot,u)
    a.position=q
    a.rotation.y=lerp_angle(old_yaw,seat_yaw,u)
    a.target=bird.position+UP*.199
    a.smile_override=.266*u
    a.tick(dt,sin(PI*u)*start.distance_to(spot)*1.44/step_time)
    var axes=Basis(UP,seat_yaw)
    var face=spot+axes*Vector3(.0,1.214,.091)
    var focus=office.point(letterbox)+UP*.114
    var side=spot.distance_to(focus)
    var wide=1. if not perched else smoothstep(.43,1.56,t)
    if g.prefs.reduced:wide=1.
    var aim=focus.lerp(face,.537*wide)
    var offset=Vector3(-.531,.137,.962).lerp(Vector3(-.431,.053,.373+1.193*side),wide)
    g.lens.track(aim+axes*offset,aim,38.6+.923*wide)
    if t>step_time:
        if not before and first(3.421):say(a,"咱们换个落款，好不好？")
        if t>=(1.673 if before else 5.968) or waiting_for_input:choose()

func choose():
    # He is already going home by the time Sugar takes wing. If the
    # letter is put away he can finish the same walk on his own.
    if not heading_home:
        if "pu" in g.visits.active:g.visits.leave("pu")
        heading_home=true
        p.visiting=true
        p.face=scene.path.STAND
        p.travel(g.land,g.nav,Vector2(office.stay.x,office.stay.z),2.216)
    hush()
    stage("choose")
    h.warp(spot,seat_yaw)
    desk.begin(g,code)
    book_open=true
    part=.0
    speed=1.
    g.lens.staging(desk.eye,desk.look,desk.fov,.0)
    play("drawer",-1.833,1.086)
    play("notepaper",-3.54,1.166,.297)

func select(n):
    var who=posmod(n-1,4)+1
    if who==code:return
    code=who
    desk.box1.select(code)
    play("letter",-5.3,.986+.031*n)

func seal():
    stage("stamp")
    part=desk.drop()
    speed=1. if part<1. else 1.426
    play("tap_shell",-6.,1.23)

func assist():
    if phase=="write":
        if hands_free and t>.396:speed=3.138
        hands_free=true
    elif phase=="fold":speed=2.261
    else:speed=1.904

func progress():
    return clampf(part-4.,.0,1.)

func hide_effect():
    if is_instance_valid(effect) and effect.playing:effect.stop()
    effect=null

func sound_ink():
    var moving=phase=="write" and part<5. and (hands_free or t<.281 or by_hand>.0 or finger>=0 or held())
    if not moving:
        hide_effect()
        return
    if is_instance_valid(effect) and effect.playing:return
    var k=paper%5
    paper+=1
    var name1=["pencil","carbon","pencil","crosshatch","pencil"][k]
    effect=g.sound.play(name1,-3.611,.962+.073*cos(clock*3.638)+.082*(speed-1.))

func held():
    return g.hands.key(KEY_SPACE) or g.hands.pad_jump

func writing(dt):
    var j=floori(part)
    var amount=dt*speed
    if phase=="write" and part<5.:
        var duration=desk.page.script1.duration
        if held():amount=dt*1.579
        elif by_hand>.0:amount=dt*1.16+minf(.167,by_hand)
        elif not hands_free and t>.281:amount=.0
        amount/=duration
        by_hand=maxf(.0,by_hand-.222)
        if not hands_free and finger>=0:amount=maxf(amount,dt/duration)
    else:amount/=RATES[j]
    var next=minf(part+amount,float(j+1))
    var frac=part-j
    var f=next-j
    if j==1 and frac<.833 and f>=.833:
        play("stamp",-2.,1.17)
        play("little",-7.,1.316,.087)
    if j==1 and next>=2. and desk.box1.release!=Vector3.INF:speed=1.
    if j==3 and frac<.677 and f>=.677:play("notepaper",-5.,1.171)
    if j==5 and frac<.763 and f>=.763:play("tap_shell",-5.8,1.147)
    if j in [8,10,12] and frac<.09 and f>=.09:play("crackle" if j==12 else "fold" if j==8 else "tuck",-6.3,1.09+j*.008)
    part=next
    desk.move(dt,part)
    if part==4. and phase=="stamp":
        stage("write")
        speed=1.
        hands_free=false
    elif part==7.:
        stage("written")
        speed=1.
    elif part==13.:
        stage("lift_note")
        scene.setup(g,desk)
    sound_ink()

func fold_letter():
    stage("fold")
    speed=1.
    part=7.
    play("letter",-4.,.961)

func pet():
    if nuzzle>.0:return
    touches+=1
    nuzzle=1.853
    play("fluff",-6.616,1.186)
    play("coo3" if touches%2 else "coo",1.387,1.08,.369)
    if phase=="hello":say(a,["你身上也有面包香。","哎，别啄我的手指呀。","好，再陪你待一会儿。"][(touches-1)%3],2.)
    elif phase=="receive":say(pu,"白糖，你又去面包房蹭早饭了？",2.539)

func hello(dt):
    nuzzle=maxf(.0,nuzzle-dt)
    var s=1.853-nuzzle
    var cuddle=smoothstep(.0,.641,s)*(1.-smoothstep(.93,1.867,s))
    scene.greet(dt,t,cuddle)
    if first(.116):
        play("coo" if phase=="hello" else "coo2",1.676,1.086)
        if phase=="hello":say(a,"喏，给阿浦的。",2.131)
        elif before:say(pu,"嗬，又有我的信！",2.264)
        else:say(pu,"我瞧瞧，收件人是……",2.337)
    if phase=="receive" and t>2.37 and nuzzle<=.0 and hold<=.0:fasten(false)

func fasten(sender):
    hush()
    nuzzle=.0
    stage("clasp" if sender else "unclasp")
    scene.start_loading()
    if sender:
        music=true
        g.sound.music("bunting")
    play("latch",-3.21,1.371,.587 if sender else .792)
    play("clipper",-2.16,1.116,1.27 if sender else 1.699)
    play("notepaper",-5.773,1.091,1.1)

func postmaster():
    if "pu" in g.visits.active:g.visits.leave("pu")
    p.strolling=true
    p.greeting=6.4
    p.speed=.0
    p.wait=3.5
    p.lead=.0
    p.holding=.0
    p.path.clear()
    pu.talk=false
    pu.gesture=""
    pu.target=Vector3.ZERO
    pu.carry_object()
    pu.get_child(0).show()
    pu.item_spot.show()
    postman=true

func wings(dt):
    var boost=boosting>.0 or held() or pointer=="postal@boost"
    var brake=braking>.0 or pointer=="postal@brake" or g.hands.key(KEY_SHIFT) or g.hands.pad_sprint
    boosting=maxf(.0,boosting-dt)
    braking=maxf(.0,braking-dt)
    var orbit=g.hands.axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
    orbit+=Vector2(float(g.hands.key(KEY_J))-float(g.hands.key(KEY_L)),float(g.hands.key(KEY_I))-float(g.hands.key(KEY_K)))
    if orbit.length_squared()>.008:spin.camera.orbit(orbit*dt*1.85)
    var input=(g.hands.movement()+steer).limit_length()
    if not road.landing and spin.run(dt,input,boost,brake):
        notify(Route.ECHO[road.place],2.7)
    if road.landing:
        stage("dive")
        toast=.0
        postmaster()
        g.fairs.clear_view(office.stay+UP*1.111,1.12)
        scene.expect()

func read(dt):
    var grin=maxf(.0,t-4.376)
    var turn1=smoothstep(3.877,4.139,t)*(1.-smoothstep(4.234,4.797,t))
    scene.read(dt,t,grin,turn1*.346)
    if first(.497):play("letter",-2.46,1.178)
    if first(1.075):play("notepaper",-3.12,.939)
    if first(1.64):play("notepaper",-4.39,1.182)
    if first(2.38) and before==0:say(pu,"……阿浦？",2.03)
    if first(4.441):
        new_pin=road.stamp and not b.windmarks[code-1]
        received=Notes.receive(b,code,road.stamp)
        if received:
            office.proofs()
            g.save_game(false)
            play("letter",-3.,1.043)
            if new_pin:play("tinkle",-2.04,1.29,.836)
            if not before:reply="落款是小满！这回，信可不是我写的啦。"
            elif road.stamp:reply=PORT[code-1]
            elif ordered and ordered!=code:reply="改成"+Notes.TERMS[code-1]+"，记住啦！"
            else:reply="白糖又抢在我前头了。"
        else:reply="小满的信！我得收好。"
        say(pu,reply,3.087)
    if first(7.571):
        var who="我去叫阿穗和顾先生。" if code in [1,4] else "我去叫上阿穗。"
        say(pu,who+("明早见！" if tomorrow else "一会儿见！"),2.942)
    if t>=7.52:waiting_for_input=true

func step(dt):
    if phase=="" or alarm:return
    clock+=dt
    previous=t
    t+=dt
    toast=maxf(.0,toast-dt)
    talk(dt)
    if phase in ["welcome","choose","stamp","write","written","fold","lift_note"]:perch(dt)
    match phase:
        "wall":view_wall(dt)
        "welcome":welcome(dt)
        "choose":desk.follow(dt,last if carrying else Vector2.INF)
        "stamp","write","fold":writing(dt)
        "written":desk.move(dt,7.)
        "lift_note":
            if scene.pick(dt,t) and perched:
                stage("summon")
                scene.open_hand()
        "summon":
            if scene.summon(dt,t):stage("hello")
        "hello","receive":hello(dt)
        "clasp","unclasp":
            if scene.load_ring(dt,t):
                if phase=="clasp":
                    stage("launch")
                    scene.dispatch()
                else:
                    stage("read")
                    scene.upward()
        "launch":
            if scene.lift(dt):
                stage("fly")
                g.fairs.clear_view()
        "fly":wings(dt)
        "dive":
            if scene.swoop(dt):
                stage("receive")
        "read":read(dt)

func hide_neighbours():
    if phase not in CLOSER:return
    # The automatic camera usually hides signposts up close. This one
    # is the bird's perch and must remain until both feet have left it.
    if not letterbox and phase in ["welcome","summon","hello","clasp","launch","lift_note"]:
        office.marker.show()
    var here=spot+UP*1.063
    var eye=g.lens.cam.position
    var w=here-eye
    for one in g.crowd.people.values():
        var person=one.actor
        if not person.visible:continue
        var p1=person.position+UP*.984
        var along=(p1-eye).dot(w)/maxf(.001,w.length_squared())
        if along<-.37 or along>1.342:continue
        var behind=(p1-eye)-w*along
        if behind.length_squared()<1.191:
            person.get_child(0).hide()
            person.item_spot.hide()

func reset():
    if not phase:return
    var wall=phase=="wall"
    hush()
    hide_effect()
    scene.clear()
    if book_open:desk.finish()
    if music:g.sound.after_flight(g.track_for_shift())
    if heading_home:
        p.visiting=false
        heading_home=false
    if postman:
        p.strolling=false
        p.greeting=4.387
        p.speed=.0
        p.wait=4.78
        p.face=pu.rotation.y
        p.path.clear()
        pu.talk=false
        pu.target=Vector3.ZERO
        pu.gesture=""
        pu.tick(.016,.0)
        postman=false
    if not wall:
        if letterbox and letterbox not in office.cages:letterbox=0
        office.active=false
        office.home_id=letterbox
        office.angle=office.yaw(letterbox)
        office.look=office.time
        office.taking_air=false
        office.capsule.hide()
        office.closure(1.)
        bird.perch_at(office.nest(letterbox))
        bird.show()
    g.fairs.clear_view()
    g.hands.hidden=false
    g.lens.cam.near=.047
    g.lens.roll=.0
    g.lens.reference_width=16./9.
    h.focus=Vector3.ZERO
    a.gesture=""
    a.target=Vector3.ZERO
    a.smile_override=.0
    if not wall:h.warp(spot,seat_yaw)
    a.tick(.014,.0)
    stage("")

func leave():
    var wall=phase=="wall"
    var keep=received and not wall
    reset()
    g.fade=.469
    g.lens.snap_angle(old_view.x,old_view.y,old_view.z)
    g.field(null,.0)
    h.hold_still(.156)
    g.quest.cool=.291
    if keep:
        var tray=Notes.TERMS[code-1]
        var title="明早的预订" if tomorrow else "今天的预订"
        g.banner(title+"   ·   "+tray,("捎回了"+Route.PLACES[code-1]+"的风，燕子徽章别进了手账。" if new_pin else "阿浦在邮局等着，记得给他们留点心。"),3.87)
        g.save_game(false)
    elif not wall:g.tell("写到一半的信先收起来了，预订没变。")
