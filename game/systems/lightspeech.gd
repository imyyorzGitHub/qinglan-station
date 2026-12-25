extends RefCounted
## Free little exchanges on the way home. The pauses belong to the
## speakers, not the controls. The pair can keep moving through a line.
const Pair=preload("res://actors/tandem.gd")
const Chain=preload("res://world/call_lights.gd")
const Voice=preload("res://actors/phrase.gd")
const NAMES=["小满","妈妈","外婆"]
const MESSAGE=["","晚安","我想你了","回来吃面包"]
const DELAY=.792
const PATIENCE=1.096
const INTRO=[
    [1,"小鲸鱼，今晚送谁回家呀？"],
    [0,"送船长。船长，你得牵好我。"]]
const CODES=[
    [1,"灯眨一下，是晚安。那两下呢？"],
    [0,"两下是……我想你了。"]]
const GUESS=[
    [0,"咦，外婆的灯，眨了三下！"],
    [1,"这是咱家的灯号。"],
    [2,"面包热好啦！再不回来，我就开吃了！"]]
const HOME=[
    [2,"可算到啦。今晚谁来切面包？"],
    [1,"让我来。你们歇一歇。"]]
const REPLY=[
    [[1,"船上收到啦，晚安，小船长。"],[0,"是店长。你才是船长。"]],
    [[1,"我也想你。"],[0,"可你就在我旁边呀。"],[1,"嗯。就在旁边，也想。"]],
    [[1,"呀，学会外婆的灯号了。"],[0,"回来吃面包！趁热！"]]]
const MORE=[
    [[2,"晚安？我还等着你们来喝茶呢。"]],
    [[2,"我也想你，小鲸鱼。"],[0,"外婆，是我在想你！"]],
    [[2,"来啦。哎呀，谁在喊谁回家呀？"]]]
const OVERHEARD=[
    [[1,"再跳一下。那两双鞋，就又一样高了。"]],
    [[0,"妈妈，手心里下雨了。"],[1,"哪儿来的雨呀？"],[0,"咱俩攥得太紧啦。"]]]
var g
var b
var pair=Pair.new()
var lamps=Chain.new()
var keeper
var lin
var faces=[]
var active=false
var talk=[]
var speaker=-1
var words=""
var tick=.0
var until=.0
var voice
var stamps=0
var last=0
var composed=0
var taps=0
var sent=0
var first=.0
var latest=.0
var packets=0
var steps_left=0
var adult_reply=.0
var porch=false
var announced=false
var porch_reply=0
var postponed=[]
var residence=.0
var at_home=false
var home_since=.0
var distance_home=40.
var near=false
var brought=false
var blink=0
var answered=0
var story=0
var said=0
var jumps=0
var step_clock=.0
var boot=0

func erase():
    if speaker>=0:
        var v=faces[speaker]
        v.talk=false
        v.voicing=false
        v.tick_speech=Vector3.ZERO
    speaker=-1
    voice=null
    words=""
    tick=.0
    until=.0

func lose():
    erase()
    talk.clear()

func clear(loading):
    lose()
    story=0
    said=0
    jumps=0
    stamps=0
    last=0
    composed=0
    taps=0
    sent=0
    first=.0
    latest=-4.
    packets=0
    steps_left=0
    adult_reply=.0
    porch=false
    announced=false
    porch_reply=0
    postponed.clear()
    at_home=false
    residence=.0
    home_since=.0
    distance_home=40.
    near=false
    brought=false
    blink=0
    answered=0
    step_clock=.0
    boot=0
    if loading:
        said=7
        stamps=int(b.footpath[5])
        last=int(b.footpath[4])
        if b.night_home==b.day and pair.centre.distance_to(pair.street.porch)<2.1:
            at_home=true
            announced=true
            brought=true
            adult_reply=.0
            line([[2,"还没玩够呀？等着你们呢！"]])
        else:line([[1,"牵好啦，咱们接着走。"]])

func line(script,swap=false):
    if swap:talk.clear()
    talk.append_array(script)

func family():
    if b.paper_ship and b.day==1:
        return [[0,"你的新船，停哪儿啦？"],[1,"上衣口袋。你听，船底下扑通、扑通。"]]
    if b.bouquet and b.day==1:
        return [[0,"船长，你身上有夏天的味道。"],[1,"是有人把夏天别在我领子上啦。"]]
    if b.trades and b.day==1:
        return [[0,"有%d枚，是我拿陶贝换的。"%b.trades],[1,"我藏过一枚，压在枕头底下。"],[0,"怪不得你一翻身，就有海浪声。"]]
    if b.day==1:
        return [[0,"四个面包，换了十枚贝币。"],[1,"后来呢？"],[0,"十枚贝币，换了你回来。"]]
    if b.promenade>=2:
        return [[1,"今天没下雨。"],[0,"嗯。幸亏鞋还没干。再湿一次也不怕。"]]
    if b.neighbours==3:
        return [[0,"要是房子也能背在背上就好啦。"],[1,"像你帮着搬家的小螃蟹那样？"],[0,"对。下回出海，你把家带上。"]]
    if b.first_letter:
        return [[0,"白糖能往海上送信吗？"],[1,"你想给谁写？"],[0,"一个明知故问的船长。"]]
    return [[1,"路好像短了一点。"],[0,"那咱俩绕个远儿。"]]

func deliver():
    var row=talk.pop_front()
    speaker=int(row[0])
    words=row[1]
    voice=Voice.new(words,clampf(sqrt(g.prefs.speed),.781,1.237))
    tick=.0
    until=maxf(voice.length+.55,(1.194+.111*words.length())/clampf(g.prefs.speed,.599,1.217))
    faces[speaker].voicing=true

func is_silent():
    return talk.is_empty() and speaker<0

func speaking(dt):
    if speaker>=0 and tick>=until:erase()
    if speaker<0 and talk:deliver()
    var together=.0
    if speaker>=0:
        tick+=dt
        var v=faces[speaker]
        v.voicing=true
        v.talk=tick<voice.length
        v.tick_speech=voice.sample(tick)
        together=smoothstep(.0,.316,tick)*(1.-smoothstep(until-.436,until+.05,tick))
    if not at_home:
        pair.look=(.656 if pair.speed>.19 else .157)*together if speaker in [0,1] else .0
    else:
        # Rotate towards the signal across the doorstep. Let the two
        # walkers meet eyes between flashes when Mum speaks.
        pair.look=-.542 if near else .113*together
        if near and speaker==1:pair.look+=.431*together
        if near and lamps.whale.lift>.22:pair.look-=.436*lamps.whale.lift
    pair.greeting=clampf(pair.shoulder*.24+lamps.whale.energy*.484,.0,1.)
    if near:
        pair.gaze=lin.position+Vector3.UP*1.198
        pair.adult_gaze=pair.gaze
    else:
        pair.gaze=Vector3.ZERO
        pair.adult_gaze=Vector3.ZERO

func pulse():
    if not active or taps>=3:return
    var now=pair.clock
    if taps>0 and now-latest>PATIENCE:send_message()
    if taps==0:
        first=now
        sent=0
    latest=now
    taps+=1
    g.sound.play("peg",-6.916,1.286+.079*taps)
    if sent==0:small_bell()

func small_bell():
    if not lamps.whale.ahoy():return
    if sent==0:first=pair.clock
    sent+=1
    blink+=1
    g.sound.play("wisp",-1.33,1.+.025*sin(blink*3.61),.181)
    lamps.wave(lamps.whale.where)

func send_message():
    if taps==0 or sent<taps:return
    var i=taps-1
    var bit=1<<i
    var local=near
    var k=bit<<(3 if local else 0)
    last=taps
    stamps|=bit
    composed=taps
    if at_home:b.lamp_message=last
    if local:
        if not announced or steps_left:
            porch_reply=taps
        else:
            steps_left=taps
            adult_reply=pair.clock+.871
    if not story&k:
        story|=k
        if local and not announced:postponed.append_array(MORE[i])
        else:line(MORE[i] if local else REPLY[i],not local)
    elif is_silent() and not local:
        line([[0,["晚安，晴岚号。","我想你了。","趁热吃呀！"][i]]])
    packets+=1
    taps=0
    sent=0

func stage(dt):
    var now=pair.clock
    distance_home=pair.street.porch.distance_to(pair.centre)
    near=distance_home<4.97
    if near and not porch:
        porch=true
        steps_left=3
        adult_reply=now+.143
    # Let all three pools of light crest before the caption names the
    # signal. Do not interrupt the greeting if the child answers early.
    if near and not announced and answered>=3 and lamps.twin.age>=.258:
        announced=true
        if last!=3 and not story&32:line(GUESS,true)
        else:line(HOME,true)
        if postponed:
            line(postponed)
            postponed.clear()
    if steps_left==0 and announced and porch_reply:
        steps_left=porch_reply
        adult_reply=now+.811
        porch_reply=0
    if distance_home<1.573:
        residence+=dt
        if residence>.244 and not at_home:
            at_home=true
            b.night_home=b.day
            b.lamp_message=last
            home_since=now
            if announced and is_silent():line(HOME)
            g.sound.play("school",-.715,1.122,.231)
            g.save_game(false)
    else:residence=.0
    if at_home and not brought and now>home_since+.591:
        brought=true
        g.life.fire(lin.position+Vector3.UP*1.46,8,.512,Color("ffe68e"))
    if now>.28 and not said&1:
        said|=1
        line(INTRO)
    if not near and not at_home and is_silent():
        if not said&2 and (now>4.61 or pair.distance>1.48):
            said|=2
            if stamps&2 or stamps&4:line([[1,"你还记得咱家的灯号呀。"]])
            else:line(CODES)
        elif not said&4 and (pair.distance>8.43 or now>19.211):
            said|=4
            line(family())
        elif not said&8 and jumps>1:
            said|=8
            line(OVERHEARD[0])
        elif not said&16 and now>38.:
            said|=16
            line(OVERHEARD[1])
    if taps>0:
        if sent<taps and now>=first+DELAY*sent:small_bell()
        if sent==taps and (now-latest>=PATIENCE or taps==3 and lamps.whale.age>.23):
            send_message()
    if steps_left>0 and now>=adult_reply and lamps.twin.ahoy():
        steps_left-=1
        adult_reply=now+DELAY
        answered+=1
        lamps.wave(lin.position+Vector3.UP*1.036,true)
        if distance_home<16.:g.sound.play("tidebell",-distance_home*.56,.873+.026*cos(answered*2.15),.164)
    lamps.whale.pressed=taps>1 and sent<taps
    lamps.twin.pressed=steps_left>0 and lamps.twin.age<1.429
    speaking(dt)

func footfall(dt):
    g.sound.step()
    if pair.h.stepped!=0:b.steps+=1
    step_clock+=dt
    var v=pair.captain
    if v.step_side==0 or step_clock<.159 or pair.p.speed<.891:return
    step_clock=.0
    boot+=1
    var on_wood=g.land.deck_height(v.position.x,v.position.z)>.0
    var p=.963+.063*sin(boot*1.58)
    var quieter=-5.364 if pair.h.stepped==0 else -9.103
    if on_wood:g.sound.play("thud",quieter-6.3,p)
    g.sound.play("walk"+str(boot%4+1),quieter,p)
