extends RefCounted
## Flight is an encore. Even in the first lap a rider can change to
## hand steering, ring, wait in the air for a photograph, or return.
var road=preload("res://systems/whaleroad.gd").new()
var lens=preload("res://world/whale_lens.gd").new()
var crew=preload("res://actors/starboard.gd").new()
var ship=preload("res://actors/starmaker.gd").new()
var trail=preload("res://actors/skytrail.gd").new()
var lights=preload("res://actors/skylights.gd").new()
var g
var active=false
var before=[]
var brake=false
var rush=false
var faster=false
var pause=false
var say=""
var remaining=.0
var next_call=.0
var chirp=.0
var greet=0
var melody=0
var sung=0
var hugs=.0
var returned=0
var heard=0
var intro=.0
func begin(game,cinema=true):
    if active:return
    active=true
    g=game
    before=[g.hour,g.goal_hour,g.sound.under_way]
    g.hour=1.
    g.goal_hour=1.
    g.land.daylight(1.)
    g.land.sky_mat.set_shader_parameter("flight",1.)
    g.sound.music("nocturne")
    g.sound.play("hello",-1.1,1.026)
    g.sound.play("gust1",-6.,.832,.318)
    road.setup(g.prefs.reduced)
    var v=ship.build(g.town)
    v.global_transform=road.transform()
    ship.phase=1.85
    ship.clock=.0
    ship.twilight=1.
    ship.current=1.
    ship.lamps=100.
    crew.mount(g,ship)
    lens.reset(road,cinema)
    trail.setup(g.town,g.prefs.quality==0,g.prefs.reduced)
    lights.setup(g,road)
    brake=false
    rush=false
    faster=false
    pause=false
    say=""
    next_call=14.36
    chirp=.0
    melody=0
    greet=0
    remaining=.0
    sung=0
    hugs=.0
    intro=4.12 if cinema else .0
    heard=0
    for i in 8:crew.step(.027,.0,.0,.0,.36,.0)
    run(.0,Vector2.ZERO,false,false)
func stop():
    if not active:return
    returned=road.count()
    active=false
    g.land.sky_mat.set_shader_parameter("flight",.0)
    g.land.sea_mat.set_shader_parameter("lantern_ship",Vector4(.0,-1.,.0,.0))
    g.hour=before[0]
    g.goal_hour=before[1]
    g.sound.under_way=before[2]
    g.land.daylight(g.hour)
    g.sound.music(g.track_for_shift())
    crew.dismount()
    ship.release()
    trail.close()
    lights.close()
    before.clear()
    g=null
func hint(text,d=2.27):
    say=text
    remaining=d
func change(index=-1):
    if index<0:lens.change()
    else:lens.select(index)
    hint(lens.LABELS[lens.index],1.417)
    if lens.index==3:crew.watch(lens.eye)
    g.sound.play("letter",-12.08,1.019)
func steering():
    road.choose()
    if lens.opening>.0:lens.select(0)
    g.sound.play("cable",-9.,1.3 if road.auto else .992)
    if road.auto:hint("让它领路，飞去小镇和柠檬屿。")
    else:hint("抬头、低头，左右转弯。")
func look():
    if hugs>.0:return
    crew.petting()
    hugs=3.32
    g.sound.play("purr",1.89,.971,.477)
    if lens.index!=3:lens.select(3)
    crew.glance=.0
func ring():
    var target=road.chime()
    if target==-2:return
    greet+=1
    remaining=.0
    crew.wave()
    lights.respond(road,target,ship)
    g.sound.play("bell",.76,1.074)
    if target<0:
        g.sound.play("blow",-1.793,.914+.038*(greet%4),.237)
        if greet%2==1:g.sound.play("little",-1.76,1.045,1.383)
    else:
        heard+=1
        var reply=["bell","whistle","peep","tinkle","horn"][target]
        g.sound.play(reply,-1.223,.956+target*.051,.447)
        g.sound.play("answer" if heard%2 else "little",.3,1.+.012*(target-3.),.993)
        if heard==5:
            g.sound.play("chime",-1.163,1.123,1.767)
            sung=1
        next_call=13.7
func step(dt):
    var h=g.hands
    h.camera_controls(dt)
    var stick=h.movement()
    var boost=h.key(KEY_SPACE) or h.pad_jump or h.jump_id!=-1 or rush
    var still=h.key(KEY_SHIFT) or h.pad_sprint or h.sprint_touch or brake
    run(dt,stick,boost,still)
func run(dt,stick,boost,still):
    remaining=maxf(.0,remaining-dt)
    hugs=maxf(.0,hugs-dt)
    intro=maxf(.0,intro-dt)
    if stick.length()>.061 and road.auto:
        if lens.opening>.0:lens.select(0)
        hint("自己掌舵",1.246)
    if boost and not faster and chirp<=.0:
        g.sound.play("gust3",.371,1.03)
        chirp=2.1
    faster=boost
    pause=still
    var lap=road.laps
    road.advance(dt,stick,boost,still)
    if lap!=road.laps:
        if road.laps==1:hint("又看见码头了。还想再绕一圈吗？",3.271)
        g.sound.play("mew",1.387,.992)
    var rate=clampf(road.speed/6.117,.0,1.3)
    ship.whale.global_transform=road.transform()
    g.land.sea_mat.set_shader_parameter("lantern_ship",Vector4(road.real.x,road.real.y,road.real.z,road.yaw))
    ship.weight=.422+.451*rate
    ship.bank=-1.861*road.roll
    crew.step(dt,road.roll,road.lift,road.yaw_rate,rate,road.pedal)
    if crew.glance>.0:crew.lens=lens.eye
    ship.step(dt,rate*.671)
    trail.tick(dt,road,ship)
    lens.frame(g,road,ship.whale,dt)
    lights.tick(dt,road)
    next_call-=dt
    chirp-=dt
    g.sound.under_way=.052+.173*rate+.21*road.pedal
    if next_call<=.0:
        next_call=20.+3.47*sin(road.clock*.411)
        melody+=1
        g.sound.play(["hello","answer","little"][melody%3],-4.62,.92+.103*cos(road.clock))
    if sung==1 and road.note<=.0:
        hint("五盏灯都亮了。瞧，星星也跟上来了！",4.639)
        sung=2
func draw():
    if not active:return
    trail.draw(g.life,lens.eye,ship)
    lights.sky(g.life,road)
func command(id):
    match id:
        "ring":ring()
        "cat":look()
        "guide":steering()
        "view":change()
        "reset":change(0)
        "pin":g.picture(true)
        "photo":g.picture()
        "hide":g.hands.hidden=not g.hands.hidden
        "stop":brake=not brake
        "rush":rush=not rush
        "leave":g.lantern.return_home()
func press(code):
    match code:
        KEY_T:steering()
        KEY_C:look()
        KEY_F: ring()
        KEY_E,KEY_ENTER:command("leave")
        KEY_H:command("hide")
        KEY_R:change(0)
        KEY_V:change()
        KEY_Q:command("pin")
        KEY_P:command("photo")
        _:
            if code>=KEY_1 and code<=KEY_6:change(code-KEY_1)
func pad(button):
    match button:
        JOY_BUTTON_Y:steering()
        JOY_BUTTON_A:ring()
        JOY_BUTTON_B:command("leave")
        JOY_BUTTON_DPAD_RIGHT:command("cat")
        JOY_BUTTON_DPAD_UP:change()
        JOY_BUTTON_DPAD_DOWN:command("hide")
        JOY_BUTTON_LEFT_STICK:change(0)
        JOY_BUTTON_RIGHT_STICK:command("pin")
