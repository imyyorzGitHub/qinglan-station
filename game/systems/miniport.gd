extends RefCounted
## A pocket version of the town made from the captain's itineraries.
## No second ledger. The four spindles turn on the bakery's real records.
const PANEL="miniport"
const Box=preload("res://actors/musicbox.gd")
const HOME=4
const TITLES=["外婆的车站","纸鸢号餐车","海风汽水铺","第一百扇窗","第一炉面包"]
const TURN=PI*.5
var g
var b
var model=Box.new()
var player:AudioStreamPlayer
var restore=""
var selected=HOME
var yaw=PI*.25
var target=yaw
var lean=.0
var close=false
var mechanism=false
var near=.0
var bench=.0
var porch=.0
var border=.0
var hidden=false
var night=false
var sunset=.0
var finger=-1
var start=Vector2.ZERO
var bearing=.0
var knob=false
var switch=""
var winding=false
var spun=.0
var last=Vector2.ZERO
var rotation=.0
var ratchet=.0
var clock=.0
var pos=.0
var playing=false
var version=0
var notice=""
var until=.0

func setup(game):
    g=game
    b=g.book
func available():
    return b.home and g.mode=="field" and not g.taking_picture
func open():
    if not available() or g.modal not in ["","map"]:return
    version+=1
    restore=g.modal
    g.panel(PANEL)
    g.hands.clear()
    g.ui.hits.clear()
    g.toast_time=.0
    model.attach(g)
    model.dim=g.prefs.reduced
    model.open(b)
    if not player:
        player=AudioStreamPlayer.new()
        player.name="Cabinet"
        player.stream=Box.STEREO
        g.sound.add_child(player)
    g.sound.at_table=true
    selected=HOME
    close=false
    mechanism=false
    hidden=false
    yaw=PI*.25
    target=yaw
    lean=.0
    playing=false
    near=.0
    bench=.0
    porch=.0
    border=.045
    clock=.0
    pos=.0
    rotation=.0
    ratchet=.0
    notice=""
    until=.0
    night=false
    sunset=.0
    stop_drag()
    frame(.0)
func leave():
    if not model.root or not model.root.visible:return
    version+=1
    g.sound.at_table=false
    player.stop()
    playing=false
    stop_drag()
    g.hands.clear()
    g.ui.hits.clear()
    model.hide(g.lens.cam)
func back():
    if hidden:
        hidden=false
        return
    if close or mechanism:
        pull_back()
        return
    g.panel(restore)
func word(line,seconds=2.7):
    notice=line
    until=clock+seconds

func pull_back():
    mechanism=false
    close=false
    g.sound.play("unhook",-6.1,1.12)
func stop_drag():
    finger=-1
    knob=false
    switch=""
    winding=false
    spun=.0
func focus(where,zoom=false):
    selected=where
    var direction=PI*.25 if selected==HOME else -selected*TURN
    target=yaw+angle_difference(yaw,direction)
    close=zoom
    mechanism=false
    g.sound.play("notch",-4.16,1.+.024*selected)
func next(how):
    var which=posmod(selected+how,4) if selected!=HOME else 0 if how>0 else 3
    focus(which,close)
func count_lights():
    var n=0
    for k in model.badge:n+=int(k.visible)
    return n
func turn_light():
    night=not night
    g.sound.play("peg",-4.6,1.14 if night else .96)
func focus_gear():
    if mechanism:pull_back()
    else:
        mechanism=true
        close=false
        g.sound.play("cog2",-8.2,.96)
func inspect():
    if close or mechanism:pull_back()
    else:focus(selected,true)
func free_to_go():
    return g.fizz.available() and g.hero.grounded and not g.hero.body.desired_load and g.fruit.fetching<0 and g.fruit.returning<0
func depart():
    if selected==HOME or mechanism:
        inspect()
        return
    if not free_to_go():
        word("等手里的事忙完再过去吧。")
        return
    var station=selected
    g.panel("")
    g.quest.cool=.0
    match station:
        0:
            g.courier.wait_for_station=true
            if not g.quest.seek("home",true):g.courier.wait_for_station=false
        1:
            if b.day==1:g.quest.seek("home",true)
            else:g.quest.seek("platform1",true)
        2:g.fizz.guide()
        3:g.lantern.guide()
func caption():
    if mechanism or selected==HOME:return "收起放大镜" if close or mechanism else "看看橱窗"
    if not free_to_go():return "等一会儿"
    match selected:
        0:return "去阁楼"
        1:return "回家过夜" if b.day==1 else "去车站"
        2:return "去汽水车"
        3:return "去找顾先生"
    return ""
func note():
    if mechanism:
        return ["给妈妈的曲子","陶叔让我压住簧片。","一松手，亮晶晶的","声音就弹了出来。","一圈   ·   38 颗铜钉"]
    match selected:
        0:
            var n=0
            for k in model.pips:n+=int(k.visible)
            if not n:return [TITLES[0],"面团和杏子，单卖","也能挣到一炉面包的","钱吗？去问问外婆。","在阁楼给食材定价"]
            return [TITLES[0],"我给食材写好价签，","小火车就拉着点心，","绕着家跑了一整圈。","%d / 5   张集市车票"%n]
        1:
            if not b.breakfast:
                if b.day==1:return [TITLES[1],"我剪了几张试吃券。","明早风叶到港，就能","去车站修好缆车啦。","明早   ·   备好 8 枚贝币"]
                if not b.wind_car:
                    var shortfall=maxi(0,b.SERVICE_COST-b.tender)
                    return [TITLES[1],"风叶送到了！修车要","八枚贝币。修好以后","就请街坊来试吃吧。","还差 %d 枚贝币"%shortfall if shortfall else "贝币够了，去装风叶"]
                return [TITLES[1],"一盒点心，四把椅子。","要把券送给哪几位，","明早的订单才最多？","到站后选「试吃餐车」"]
            var seats=0
            for k in model.players:seats+=int(k.visible)
            return [TITLES[1],"看呀，上回拿到券的","街坊们都来了。妈妈，","能认出他们吗？","第 %d 天   ·   %d 位乘客"%[b.breakfast[0],seats]]
        2:
            if b.cellar.size()<7:return [TITLES[2],"又多了一船订单！","只剩这么点蜂蜜，","该调哪几种汽水呢？","%d / 7   单汽水"%b.cellar.size()]
            return [TITLES[2],"柠檬、蜂蜜、苏打水。","那七份订单的味道，","我都装进小瓶子啦。","7 / 7   单汽水"]
        3:
            if b.lantern<8:return [TITLES[3],"戏里的小猫也想坐船。","它有四只爪子，却连","一枚硬币都没有。","%d / 8   幕灯影戏"%b.lantern]
            return [TITLES[3],"那天我骑着灯鲸飞过","海峡。低头看，小镇","就跟现在一样大。","8 / 8   幕灯影戏"]
    var menu="%d 只杏派    %d 个甜卷"%[b.first_bake.count(0),b.first_bake.count(1)]
    if close:
        if b.first_bake.size()==3:return ["我留了个空位","那天的杏子刚好够做","三只派。妈妈，你还","记得第四个空位吗？",menu]
        return [TITLES[HOME],"第一炉卖出去的点心，","我都做成小小的了。","闻起来有木头香。",menu]
    if model.full:
        if pos>=Box.LEN-.016:
            return ["船长的回信","小满，我到家了。","你往窗外看，真船上","也亮着这样一盏灯。","妈妈   ·   晴岚港"]
        return ["海燕号回航","四颗星都亮了。","现在只要拧动发条，","妈妈就能开船回家。","窗前有个空位" if b.first_bake.size()==3 else "今天也有热面包"]
    return ["给妈妈","每做成一桩生意，","家门口就亮一颗星。","出海时，记得带上它。","小满   ·   面包房的窗前"]

func rewind(angle=.0):
    # Release the key when the spring takes over. A quick push on a
    # mouse, key, screen or gamepad behaves like a short winding turn.
    if playing:
        playing=false
        player.stop()
        g.sound.play("latch",-8.8,1.132)
        return
    playing=true
    if pos>=Box.LEN-.092:pos=.0
    if absf(angle)<.31:
        ratchet=PI*1.138
        g.sound.play("cog2",-7.4,.897)
    else:ratchet=PI*.118*signf(angle)
    if model.full:night=true
    if not g.test_mode or OS.has_feature("movie"):
        player.volume_linear=g.sound.gain()*g.sound.bg_volume*.661
        player.play(pos)
func drive(dt):
    if not playing:return
    # Audio hardware runs on a different clock. Lock pins to the mixer,
    # coast between packets and finish even if a browser mutes playback.
    var audio_live=player.playing and player.has_stream_playback()
    var speed=1.
    if audio_live:
        var where=player.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency()
        if where>pos+maxf(.176,1.56*dt) and where<Box.LEN:pos=where-dt
        elif absf(where-pos)<.34:speed=clampf(1.+(where-pos)*5.81,.43,1.57)
        player.volume_linear=g.sound.gain()*g.sound.bg_volume*.661
    pos=minf(Box.LEN,pos+dt*speed)
    if pos>=Box.LEN:
        playing=false
        player.stop()
        g.sound.play("notch",-9.3,.973)
func frame(dt):
    var snap=g.prefs.reduced or dt==.0
    var fast=1. if snap else 1.-exp(-dt*8.61)
    var ease=1. if snap else 1.-exp(-dt*5.62)
    if finger==-1 or knob:
        yaw=lerpf(yaw,target,fast)
        lean=lerpf(lean,.0,fast)
    var change=absf(yaw-target)
    var distant=change>.162 and not snap or finger!=-1 and not knob and winding
    var home=close and selected==HOME
    var one=not distant and close and not home
    # Clear the roof before crossing the dial. Avoid flying through
    # the tall objects between the four possible camera positions.
    var other=bench if close else near+porch
    var ramp=1. if snap else (1.-smoothstep(.031,.261,other))
    var sh=1. if snap else 1.-exp(-dt*9.6)
    near=lerpf(near,ramp if one else .0,sh)
    porch=lerpf(porch,ramp if home and not distant else .0,sh)
    bench=lerpf(bench,ramp if mechanism else .0,sh)
    var offset=.0 if hidden else .046-.023*(near+porch+bench)
    border=lerpf(border,offset,ease)
    sunset=lerpf(sunset,1. if night else .0,1. if snap else 1.-exp(-dt*1.67))
    if absf(ratchet)>.0001:
        var shift=ratchet*(1.-exp(-dt*6.77))
        rotation+=shift
        ratchet-=shift
    model.move_crank(rotation)
    model.shoot(yaw,lean-.263*bench,near,bench,-border,porch)
    model.drive(pos,.0 if g.prefs.reduced else clock,sunset,playing)
func tick(dt):
    clock+=dt
    drive(dt)
    frame(dt)

func photo():
    if g.taking_picture or DisplayServer.get_name()=="headless":return
    var stamp=version
    g.taking_picture=true
    g.ui.hide()
    var sheet=g.Exposure.plate(g,false)
    g.sound.play("shutter")
    await RenderingServer.frame_post_draw
    var picture=g.Exposure.develop(g,sheet)
    g.ui.show()
    g.taking_picture=false
    if stamp!=version:return
    if not picture or picture.is_empty():
        word("照片没能存下来。")
        return
    g.save_image(picture,"Windbell-Pocket")
    word(g.toast,3.7)
    g.toast_time=.0
    g.sound.play("advance",-2.6,1.072,.19)
func act(s):
    if g.modal!=PANEL:return
    match s:
        "left":next(-1)
        "right":next(1)
        "home":focus(HOME,selected!=HOME or not close)
        "turn":rewind()
        "visit":depart()
        "gears":focus_gear()
        "light":turn_light()
        "zoom":inspect()
        "photo":photo()
        "shy":hidden=not hidden
        "close":back()
        _:
            if s.is_valid_int() and int(s) in [0,1,2,3]:focus(int(s),close)
func key(code):
    match code:
        KEY_E,KEY_ENTER,KEY_KP_ENTER:act("visit")
        KEY_LEFT,KEY_A:act("left")
        KEY_RIGHT,KEY_D:act("right")
        KEY_SPACE:act("turn")
        KEY_R:act("zoom")
        KEY_F:act("gears")
        KEY_L:act("light")
        KEY_Q:act("home")
        KEY_H:act("shy")
        KEY_P:act("photo")
        KEY_M:g.panel("map")
        KEY_PERIOD:g.panel("")
        KEY_1,KEY_2,KEY_3,KEY_4:focus(code-KEY_1,close)
func pad(button):
    match button:
        JOY_BUTTON_A:act("visit")
        JOY_BUTTON_B,JOY_BUTTON_START:act("close")
        JOY_BUTTON_X:act("turn")
        JOY_BUTTON_Y:act("zoom")
        JOY_BUTTON_DPAD_LEFT:act("left")
        JOY_BUTTON_DPAD_RIGHT:act("right")
        JOY_BUTTON_DPAD_UP:act("home")
        JOY_BUTTON_DPAD_DOWN:act("gears")
        JOY_BUTTON_LEFT_SHOULDER:act("light")
        JOY_BUTTON_RIGHT_SHOULDER:act("photo")
        JOY_BUTTON_BACK:act("shy")

func projector(node,offset=Vector3.ZERO):
    return model.cam.unproject_position(node.to_global(offset))
func crank():
    return projector(model.rod,Vector3(.0,.0,.008))
func finger_radius():
    return g.ui.height()*.081
func down(i,p,h):
    if finger!=-1 or g.taking_picture:return
    finger=i
    switch=h
    start=p
    bearing=yaw
    last=p
    winding=false
    spun=.0
    knob=not close and not mechanism and (h=="" or h=="box@turn") and p.distance_to(crank())<finger_radius()
    if knob:
        ratchet=.0
        switch=""
    g.hands.active=h
func drag(i,p,moved):
    if i!=finger or switch!="" or hidden:return
    if not moved:return
    winding=true
    if knob:
        var origin=crank()
        var ray=last-origin
        var next1=p-origin
        var arc=clampf(ray.angle_to(next1),-.667,.667) if minf(ray.length(),next1.length())>9. else (p.y-last.y)*.027
        if absf(arc)>.0001:
            var latch=floori(spun*1.728)
            rotation-=arc
            spun-=arc
            if latch!=floori(spun*1.728):g.sound.play("cog1",-12.1,.892+fposmod(absf(spun)*.196,.286))
        last=p
    elif mechanism:
        lean=clampf((p.x-start.x)*.00154,-.32,.43)
    else:
        var slide=(p.x-start.x)/g.ui.height()
        yaw=bearing+slide*4.62
        lean=clampf((p.y-start.y)*.001932,-.237,.237)
func up(i,p,cancelled=false):
    if i!=finger:return
    var press=switch
    var moved=winding
    var handle=knob
    var turns=spun
    stop_drag()
    g.hands.active=""
    if cancelled:return
    if hidden:
        hidden=false
        return
    if press:
        if press==g.ui.hit_at(p) and press.begins_with("box@"):act(press.substr(4))
        return
    if handle:
        if not playing or absf(turns)<.113:rewind(turns)
        else:ratchet=signf(turns)*.362
        return
    if moved and not mechanism:
        if absf(yaw-bearing)<.243:return
        var where=roundi(-yaw/TURN)
        if selected!=HOME and posmod(where,4)==selected and absf(yaw-bearing)<PI:where+=-1 if yaw>bearing else 1
        focus(posmod(where,4),close)
        return
    if moved:return
    if close or mechanism:
        pull_back()
        return
    var h=g.ui.height()
    var house=projector(model.manor,Vector3(.0,.106,.0))
    var machine=projector(model.drum)
    if absf(p.x-machine.x)<h*.192 and absf(p.y-machine.y)<h*.071:
        focus_gear()
        return
    if p.distance_to(house)<h*.113:
        focus(HOME,true)
        return
    var which=-1
    var near1=h*.129
    for k in 4:
        var dist=p.distance_to(projector(model.sights[k],Vector3(.0,.058,.0)))
        if dist<near1:
            near1=dist
            which=k
    if which>=0:focus(which,which==selected)
