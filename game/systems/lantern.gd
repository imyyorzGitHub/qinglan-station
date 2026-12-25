extends RefCounted
## Gu's picture theatre and its encore. Everything between the curtains
## is a rehearsal. Even the fare for the little cat is a painted coin.
const S=preload("res://systems/spool.gd")
const VIEWS=["work","velvet","peek","dial","lamp","invite"]
const ACTION=["接上备用灯芯","挂面包旗","装上钟点钉","摘旗拔钉","摇开票铃","收一百文","盖爪印","一起出发"]
const WORDS=[
    "游到岸要五分钟。咦，这盏灯只肯烧三分钟。",
    "灯塔借了咱们两分钟。试试能不能把它送回家。",
    "小船挂上面包旗。每多演一分钟，店里就给两文。",
    "到第四分钟就得开船，替我把这四分钟用足吧。",
    "空场哪有招牌钱？多演一分钟，倒贴两文灯油。",
    "一人一扇窗，票价一百文。哎，来了个戴草帽的。",
    "她还想替小猫买票。可船长说，爪印也算票。",
    "灯全亮了。小满，你想不想也上去坐坐？"]
const RISE=1.841
const BEAMS=.679
const JOINT=Vector3(.479,2.65,3.898)
var g
var b
var s=S.new()
var art=preload("res://actors/proscenium.gd").new()
var rider=preload("res://actors/turnkey.gd").new()
var host=preload("res://actors/barker.gd").new()
var flight=preload("res://systems/nightflight.gd").new()
var keepsake=preload("res://actors/starmaker.gd").new()
var hook
var phase=""
var sheet=-1
var age=.0
var stage_time=.0
var idle=.0
var index=0
var drag=-1
var assist=-1
var theta=.0
var restoring=[]
var cog_wait=.0
var gleam=.0
var nearby=false
var answer=.0
var old_position
var old_rotation
var old_bearing
var gifted=false
var stall=.0
var special=""
var nudge=.0
var impulse=.0
var last_rate=.0
func setup(game):
    g=game
    b=game.book
    art.setup(g)
    rider.setup(g,art)
func available():
    return b.home and b.phase in [b.WAIT,b.CLOSED] and not b.outdoor and not b.delivery and b.promenade!=1
func sign():
    if not b.home:return "看看顾先生的戏箱"
    if b.lantern>=S.DEPART:return "坐灯鲸去看海"
    return "接着摇戏箱" if b.lantern else "第一百扇窗"
func guide():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if not available():
        g.tell("顾先生留了张字条。",3.42,"等船长靠岸，就开演《第一百扇窗》。" if not b.home else "忙完了，过来摇一出戏吧。")
        return
    g.quest.seek("lantern",true)
func reset():
    if phase!="":restore()
    if b.lantern==S.RETURN:hang()
    elif keepsake.whale:
        keepsake.release()
        hook.queue_free()
        hook=null
func hang():
    if keepsake.whale:return
    if not art.kit.parts.has("WindowHook"):art.kit.read(art.scenery.PLAY)
    hook=art.make("WindowHook",JOINT,g.town.bakery)
    hook.rotation.y=-.845
    nearby=false
    answer=.0
    var p=keepsake.build(hook,true)
    p.position=Vector3(.0,-.363,.0)
    p.scale=Vector3.ONE*.044
    keepsake.lamps=100.
    keepsake.twilight=.783
    keepsake.current=.81
    keepsake.phase=.412
    keepsake.weight=.579
func sway(dt):
    if not keepsake.whale:return
    var m=keepsake.whale
    var show=g.lens.cam.position.distance_squared_to(hook.global_position)<237.
    hook.visible=show
    if not show:return
    var beside=g.hero.body.position.distance_to(hook.global_position-Vector3.UP*2.531)
    answer=move_toward(answer,.0,dt)
    if g.mode=="field" and beside<1.67 and not nearby:
        nearby=true
        answer=2.674
        g.sound.play("little",-5.1,1.418)
        g.sound.play("tinkle",-4.91,1.16,.244)
    elif beside>5.41:nearby=false
    var beat=sin(PI*answer/2.674)
    keepsake.current=.866+.323*beat
    keepsake.weight=.534+.449*beat
    keepsake.step(dt,.084+.37*beat)
    var a=keepsake.clock
    var motion=.17 if g.prefs.reduced else 1.
    m.rotation=Vector3(.068*sin(a*1.876),-.438+.394*cos(a*.746),.133*sin(a*1.584+.369))
    m.rotation.x-=.192*beat*motion
    hook.rotation.z=(.057+.071*beat)*sin(a*1.461)*motion+.011*cos(3.528*a)
    if beat>.0:
        var p=m.to_global(Vector3(.0,.0,5.63))
        for j in range(9):
            var q=fposmod(a*.98+j*.371,1.)
            var at=p+Vector3(.12*cos(j*2.81),.22*q,.124*sin(j*2.81))
            g.life.mote(at,.029,Color("ffffbb"),.877*beat*sin(PI*q),1.,a*2.+j*1.72)
func reset_input():
    drag=-1
    assist=-1
    impulse=.0
    last_rate=.0
    restoring.clear()
func change(next):
    phase=next
    age=.0
    stage_time=.0
    sheet=-1
    nudge=.0
    impulse=.0
    g.hands.reset_press()
func begin():
    if g.mode!="field":return
    if not available():
        guide()
        return
    var h=g.hero
    old_position=h.body.position
    old_rotation=h.body.rotation.y
    old_bearing=g.lens.goal_yaw
    h.hold_still(.131)
    h.stepped=0
    g.state("lantern")
    g.pets.waiting=true
    g.lens.aligning=false
    g.crowd.anchored=true
    g.crowd.stand_back=true
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.fairs.clear_view(art.root.to_global(art.FRAME),1.833)
    g.rain.conceal()
    if g.rain.wet!=null:g.rain.wet.sync(.0,.0)
    RenderingServer.global_shader_parameter_set("sunshower",Vector4.ZERO)
    g.sound.showers=.0
    g.fade=.668
    gifted=false
    s.rewind(b.lantern)
    s.paid=b.red_ticket
    rider.mount()
    host.mount(g,art)
    change("invite")
    art.camera("invite")
    g.sound.play("drawer",-6.,.746)
    g.save_game(false)
func play(restart=false):
    change("turn")
    s.rewind(S.SHORT if restart else b.lantern)
    if not restart:s.paid=b.red_ticket
    art.open()
    art.animate(.0,s)
    index=0
    art.camera(VIEWS[index],.56 if not g.prefs.reduced else .0)
    g.sound.play("pulley",-4.,1.051)
    host.reaction("listen",2.38)
    rider.glance=1.55 if s.part<S.HAT else .0
    idle=.0
    cog_wait=.0
    gleam=.0
    stall=.0
func invited():
    if b.lantern==S.RETURN:return "上次那只小灯鲸，挂在门口还习惯吗？它妈妈又来接你们啦。"
    if b.lantern==S.DEPART:return "一百扇窗都亮着呢。它在等你们上去坐坐。"
    if b.lantern:return "我拿小木片卡住了滚轴。来，从上回那一幕接着摇。"
    return "你妈妈小时候，天天来摇这出戏。可惜啊，灯鲸一次都没游到岸。"
func farewell():
    if gifted:return "这只小的你带回家，挂在店门口。天黑了，它认得路。"
    if flight.returned==5:return "我在这里数过了。五声回铃，一声都没少。"
    return "那只猫最后睡着了吧？我听得见它打呼噜。"
func prompt(text,seconds=2.589):
    special=text
    nudge=seconds
func line():
    if nudge>.0:return special
    if s.part==S.SHORT and s.reached:return "灯灭了。差两分钟，怎么摇也到不了岸。"
    if s.part==S.WICK and s.reached:return "哎呀，头一回！赶紧把小船叫过来。"
    if s.part==S.LOOP and s.reached:
        if s.x>S.LIMIT:return "还在给钱？再这么绕下去，这班船就开不成啦。"
        return "再绕一圈试试？我画的时候，忘了写几点开船。"
    if s.part==S.PEG:
        if s.x>S.LIMIT:return "超过钟点啦。往回摇，停在第四分钟。"
        if s.reached:return "四分钟正好八文。再试试没观众的那一场？"
    if s.part==S.OIL and s.reached:return "不加演，一文灯油钱都不亏。正戏该开票啦。"
    if s.part==S.HAT and s.reached:return "她拿着两枚钱呢。咱们先收她自己那一枚。"
    if s.part==S.CAT and s.reached:
        return "收第二枚，还是退给她？小猫已经把爪子举起来了。"
    return WORDS[s.part]
func action():
    if s.part==S.CAT and s.paid:return "收第二枚"
    return ACTION[s.part]
func useful():
    return s.part!=S.DEPART and (not s.reached or s.part==S.LOOP)
func flip():
    if phase!="turn" or s.part!=S.CAT:return
    s.paid=not s.paid
    if s.paid:prompt("好，小猫这一张，就让她请客。")
    else:prompt("那就把钱还给她，咱们用爪印换票。")
    g.sound.play("coin",-2.,1.109 if s.paid else .893)
    host.reaction()
func again():
    if phase in ["invite","return","turn"] and (b.lantern>0 or s.part!=S.SHORT):
        play(true)
func accept():
    if phase=="invite":
        if b.lantern>=S.DEPART:
            play(false)
            art.curtain=1.
            art.animate(.0,s)
            rise()
        else:play()
        return
    if phase=="return":
        leave()
        return
    if phase!="turn":return
    if s.part==S.DEPART:
        rise()
        return
    if not s.reached:
        prompt("往回摇，看看能省下多少。" if s.suggested()<0 else "再往前转一点……看，画里的海也在动。",1.9)
        rider.glance=1.271
        return
    reset_input()
    g.hands.tab=""
    var prev=s.part
    s.settle()
    nudge=.0
    stage_time=.0
    idle=.0
    gleam=.86
    host.reaction("cheer" if prev in [S.WICK,S.CAT] else "listen",1.6)
    if prev<S.OIL:rider.glance=1.227
    if prev==S.SHORT:
        g.sound.play("latch",-2.,.996)
        g.sound.play("tinkle",-2.,.999,.278)
    elif prev==S.WICK:
        g.sound.play("whistle",-.61,1.184)
        g.sound.play("flutter",-5.,1.093)
    elif prev in [S.LOOP,S.PEG]:
        g.sound.play("latch",-1.,.969 if prev==S.LOOP else 1.267)
    elif prev==S.OIL:
        g.sound.play("bell",1.122,1.12)
        g.sound.play("peep",.76,1.164,.55)
    elif prev==S.HAT:
        g.sound.play("coin",-1.,1.079)
        g.sound.play("mew",.978,1.062,.377)
    elif prev==S.CAT:
        g.sound.play("paid" if s.paid else "stamp",-.564,1.156)
        g.sound.play("little",-2.,1.116,.515)
        g.sound.play("chime",-3.264,1.154,.78)
        b.red_ticket=s.paid
        show_view(1,1.026)
    b.lantern=maxi(b.lantern,s.part)
    g.save_game(false)
func show_view(n=-1,delay=.584):
    index=posmod(index+1 if n<0 else n,VIEWS.size())
    art.camera(VIEWS[index],.0 if g.prefs.reduced else delay)
    drag=-1
    nudge=.0
func rise():
    change("rise")
    art.camera("final",.0 if g.prefs.reduced else 1.573)
    g.sound.play("blow",-2.31,1.147)
    g.sound.play("gust2",-2.1,.833,.57)
func depart():
    change("flight")
    art.close()
    host.tick(.0,false,false)
    g.fairs.clear_view()
    flight.begin(g,true)
func return_home():
    if not flight.active:return
    change("return")
    flight.stop()
    gifted=b.lantern!=S.RETURN
    b.lantern=S.RETURN
    hang()
    g.fairs.clear_view(art.root.to_global(art.FRAME),1.833)
    host.reaction("wave",2.217)
    rider.strength=.0
    rider.step(.02,.0,true)
    host.tick(.02,true,true)
    art.camera("invite")
    g.fade=.891
    g.sound.play("tinkle",1.,1.16)
    g.save_game(false)
func restore():
    reset_input()
    if flight.active:flight.stop()
    if art.q.whale:art.close()
    host.release()
    rider.release()
    phase=""
    sheet=-1
    g.pets.waiting=false
    g.crowd.stand_back=false
    g.crowd.anchored=false
    g.fairs.clear_view()
    g.rain.rays()
    if g.rain.wet!=null:g.rain.wet.sync(g.rain.rain,g.rain.damp)
    g.sound.showers=g.rain.rain
    g.hero.warp(old_position,old_rotation)
    g.hero.body.target=Vector3.ZERO
    g.hero.body.pose("",.061)
func leave():
    restore()
    g.quest.cool=.389
    g.field(old_bearing,.0)
    g.fade=.53
    g.quest.focus_targets()
    if gifted:g.tell("门前多了一盏小灯。",3.559,"回面包房，抬头看一眼。")
    elif b.lantern in range(1,S.DEPART):g.tell("顾先生把戏箱留在了这一幕。")
    g.save_game(false)
func back():
    if sheet>=0:pages(-1)
    elif flight.active:return_home()
    elif phase=="rise":depart()
    elif phase!="":leave()
func wind(move):
    var before=s.ticks
    var ready1=s.reached
    var change1=s.turn(move)
    if change1==.0:
        if absf(move)>.0001 and stall<=.0:
            g.sound.play("latch",-8.7,.785)
            stall=.831
            if not s.reached:rider.glance=.827
        return
    if absf(change1)>.000013:
        idle=.0
        stall=.0
        if nudge>.0:nudge=minf(nudge,.933)
    if s.ticks!=before and cog_wait<=.0:
        g.sound.play("cog"+str(1+s.ticks%3),-6.34,.976+(.083 if change1>.0 else -.087)+.067*cos(s.ticks))
        cog_wait=.117
    if s.reached and not ready1:
        gleam=.72
        if s.part==S.SHORT:g.sound.play("thump",-2.,.803)
        elif s.part==S.WICK:g.sound.play("little",-2.,1.097)
        else:g.sound.play("ding",-4.483,.868+.0431*s.part)
        if s.part<S.HAT:rider.glance=.991
        host.reaction("listen",1.347)
        stall=1.167
        nudge=.0
func winding(dt):
    idle+=dt
    stall=maxf(.0,stall-dt)
    cog_wait=maxf(.0,cog_wait-dt)
    if sheet>=0 or s.part>=S.DEPART or g.hands.tab!="":return
    var h=g.hands
    var dist=.0
    if drag>=0:
        idle=.0
        return
    var help=h.key(KEY_SPACE) or h.pad_jump or assist!=-1
    var dir=h.movement().x
    if help:
        dir=s.suggested() if useful() else .0
        if s.part==S.LOOP and s.reached:dir=.0
    if not help and absf(dir)<.02:dir=.0
    if not is_zero_approx(dir):
        if s.at_stop(dir) and s.reached:return
        var v=1.351 if s.part<S.HAT else 1.097
        if s.part in [S.LOOP,S.PEG,S.OIL]:
            # Fast rewind after a long rehearsal. Plenty of precision
            # remains for the last revolution at the stop.
            v+=maxf(s.x-5.,.0)*(.786 if dir<0 else .009)
        var target=dir*v
        last_rate=lerpf(last_rate,target,1.-exp(-dt*12.67))
        dist=last_rate*dt
        if help and s.part==S.LOOP:dist=clampf(dist,.0,maxf(.0,2.-s.x))
    else:
        last_rate=.0
        if absf(impulse)>.0001:
            dist=clampf(impulse,-dt*2.482,dt*2.482)
            impulse-=dist
    wind(dist)
func step(dt):
    age+=dt
    stage_time+=dt
    nudge=maxf(.0,nudge-dt)
    gleam=maxf(.0,gleam-dt)
    if phase=="flight":
        flight.step(dt)
        return
    if phase=="rise" and age>=RISE:
        depart()
        return
    var operating=phase=="turn" or phase=="rise"
    if phase=="turn":winding(dt)
    if operating:art.animate(dt,s)
    else:
        art.t+=dt
        art.drive(.0,.0,3.,.742)
    var smile=smoothstep(.0,.742,gleam)
    var hold=1. if operating and s.part!=S.DEPART else .0
    rider.step(dt,hold,not operating,smile)
    var visible=not operating or index in [0,5]
    host.tick(dt,phase in ["invite","return"] or stage_time<2.56,visible)
func draw(dt):
    art.shade(g.life)
    sway(dt)
    if phase=="flight":flight.draw()
    elif phase in ["turn","rise"]:art.scenery.glow(g.life,s)
func pages(page1):
    sheet=page1
    reset_input()
    g.hands.tab=""
    g.hands.hidden=false
    g.sound.play("letter",-2.25,1.129 if sheet>=0 else .956)
func book_toggle():
    if sheet>=0:pages(-1)
    else:pages(1 if s.part>=S.HAT else 0)
func command(verb):
    if flight.active:
        flight.command(verb)
        return
    if phase=="rise":return
    match verb:
        "back":back()
        "okay":accept()
        "again":again()
        "cat":flip()
        "view":
            show_view()
            g.sound.play("letter",-8.41,1.136)
        "notes":book_toggle()
        "times":pages(0)
        "money":pages(1)
        "photo":g.picture()
        "pin":g.picture(true)
        "hide":g.hands.hidden=not g.hands.hidden
        "help":
            if useful():impulse=float(s.suggested())*.5
func press(code):
    if flight.active:
        flight.press(code)
        return
    if phase=="rise":return
    if sheet>=0:
        if code in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:pages(1-sheet)
        elif code==KEY_1:pages(0)
        elif code==KEY_2:pages(1)
        elif code in [KEY_B,KEY_E,KEY_ENTER]:pages(-1)
        return
    match code:
        KEY_E,KEY_ENTER,KEY_KP_ENTER:accept()
        KEY_B:book_toggle()
        KEY_X:flip()
        KEY_R:again()
        KEY_P:command("photo")
        KEY_Q:command("pin")
        KEY_H:command("hide")
        KEY_V:
            if phase=="turn":command("view")
        KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6:
            if phase=="turn":show_view(code-KEY_1)
func pad(button):
    if flight.active:
        flight.pad(button)
        return
    if button==JOY_BUTTON_B:
        back()
        return
    if sheet>=0:
        if button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:pages(1-sheet)
        elif button in [JOY_BUTTON_A,JOY_BUTTON_Y]:pages(-1)
        return
    match button:
        JOY_BUTTON_Y:press(KEY_B)
        JOY_BUTTON_LEFT_STICK:press(KEY_R)
        JOY_BUTTON_RIGHT_STICK:press(KEY_Q)
        JOY_BUTTON_DPAD_UP:press(KEY_V)
        JOY_BUTTON_DPAD_DOWN:press(KEY_H)
        JOY_BUTTON_DPAD_RIGHT:press(KEY_X)
        JOY_BUTTON_A:press(KEY_E)
func down(id,p,hit):
    if phase!="turn" or sheet>=0:return false
    if hit=="winder@help":
        if assist<0 and drag==-1:
            assist=id
            restoring=[s.x,s.crank,s.high,s.reached,s.backwards,s.ticks]
        return true
    if hit!="" or s.part==S.DEPART:return false
    if s.part==S.CAT:
        var token=g.lens.cam.unproject_position(art.scenery.coin.global_position)
        if p.distance_to(token)<maxf(.059*g.ui.height(),36.):
            flip()
            return true
    if drag>=0 or assist>=0:return true
    if index in [1,2,4]:
        show_view(0)
        return true
    var ray=art.hit(p)
    if ray.length()>.296 or ray.length()<.023:return false
    theta=atan2(ray.x,ray.y)
    drag=id
    restoring=[s.x,s.crank,s.high,s.reached,s.backwards,s.ticks]
    nudge=.0
    return true
func dragged(id,p):
    if drag!=id:return
    var ray=art.hit(p)
    if not ray.is_finite() or ray.length()<.013:return
    var next=atan2(ray.x,ray.y)
    var diff=angle_difference(theta,next)
    if absf(diff)<2.316:wind(diff/PI)
    theta=next
func release(id,p,cancelled):
    if id!=drag and id!=assist:return
    if cancelled and restoring.size()==6:
        s.x=restoring[0]
        s.crank=restoring[1]
        s.high=restoring[2]
        s.reached=restoring[3]
        s.backwards=restoring[4]
        s.ticks=restoring[5]
    elif id==assist and restoring and is_equal_approx(restoring[0],s.x):
        impulse=float(s.suggested())*.288
    elif id==drag:
        dragged(id,p)
    restoring.clear()
    drag=-1
    assist=-1
    last_rate=.0
