extends RefCounted
## Closing-time service in the room below the attic. The street and
## its pending work remain outside. A save keeps the last stable table,
## even when made with a lamp in mid-air.
const Room=preload("res://actors/reading_room.gd")
const Plan=preload("res://systems/lamps.gd")
const Lines=preload("res://systems/last_ferry.gd")
const Walk=preload("res://actors/innkeeper.gd")
const Guest=preload("res://actors/tea_guest.gd")
const Phrase=preload("res://actors/phrase.gd")
const Shutter=preload("res://systems/exposure.gd")
const Y=Vector3.UP
const LOBBY=Vector3(.439,.009,1.913)
const DOORWAY=Vector2(-4.57,-.37)
const BELLSIDE=Vector2(.146,2.415)
const DISPLAY=3
var g
var b
var v
var s
var room=Room.new()
var host=Walk.new()
var kitten=preload("res://actors/hearthside.gd").new()
var shot=preload("res://actors/houselights.gd").new()
var members=[]
var active=false
var previous=Transform3D.IDENTITY
var outside=Vector3.ZERO
var phase=""
var now=.0
var t=.0
var line=""
var speech
var speaker=-1
var spoken_for=.0
var story=[]
var beat=-1
var welcome=false
var optional=""
var timer=.0
var chair=-1
var view=0
var focused=false
var preview=-1
var focus=4
var solved=false
var desired_lamp=-1
var posture=0
var portrait
var recorded=false
var held_picture=false
var lane=[.0,.0]
var history=[]
var returning=false
var reverse_later=false
var fabric=0
var pending=[]
var sheet=0
var angle=.0
var tilt=.0
var zoom=.0
var before=""
var bell_error=.0
var tuck_later=false
var slips=0
var sight=-1
var walking=false
var direction=Vector2.ZERO
var sprint=false
var last_guide=[]
var pose_time=.0
var most_recent=-1
var newest=.0
var wait_for=.0

func setup(game):
    g=game
    b=g.book

func available():
    return b and b.can_host() and not g.hero.body.desired_load and not b.outdoor
func nearby():
    return g.mode=="field" and available() and g.hero.grounded and g.hero.body.position.distance_to(door())<4.112
func door():
    return g.land.at(DOORWAY.x,DOORWAY.y)
func guide():
    if g.modal=="map":g.panel("")
    if not available():
        g.tell("等妈妈回来，早上开工前或打烊后，再去点灯吧。")
        return
    if g.mode=="loft":
        g.loft.leave(true)
        enter()
    elif g.mode=="field":
        if g.hero.grounded and g.hero.body.position.distance_to(door())<1.81:enter()
        else:g.quest.seek("parlour",true)

func assemble():
    if members:return
    room.attach(g)
    s=room.service
    for i in 8:
        var guest=Guest.new()
        guest.build(g,room,i)
        members.append(guest)
    kitten.attach(g,room)
    if g.prints.disk:
        var state=g.prints.read_file(g.prints.file_name(DISPLAY))
        if state:portrait=g.prints.paper_texture(state.image)
    room.exhibit(portrait)

func enter(loading=false):
    if active or g.mode!="field" or not available():return
    if g.fruit.returning>=0:
        var item=g.fruit.returning
        if g.fruit.pickup(item,true,false):g.quest.got_one(item)
    if b.carried_home:g.pack.unload(g,true)
    g.pack.restore()
    g.hero.hold_still(.21)
    g.hero.cancel()
    g.quest.auto_tag=""
    g.state("parlour")
    active=true
    b.indoors=[]
    b.downstairs=true
    g.banner_time=.0
    g.toast_time=.0
    g.gain_time=.0
    g.life.stop_trail()
    v=g.hero.body
    previous=v.transform
    outside=g.hero.safe
    assemble()
    room.show()
    room.omit(g.pets.cat)
    for key in g.crowd.FACES:room.omit(g.crowd.where(key))
    room.omit(g.crowd.runner)
    room.omit(g.sands.kid)
    room.omit(g.sands.friend.kite.string)
    room.omit(g.sands.friend.kite.fish)
    room.omit(g.sands.friend.jig.stock)
    v.reparent(room.root,false)
    v.position=LOBBY
    v.rotation=Y*(-2.337)
    v.show()
    members[7].reset_body()
    v.target=Vector3.ZERO
    v.hand_in_hand=.0
    v.hat_angle=-.141
    g.hero.focus=Vector3.ZERO
    for n in members:n.clear()
    kitten.clear()
    s.trolley.position=s.STAND
    s.trolley.show()
    s.last_boat.transform=Transform3D(Basis.IDENTITY,s.BELL)
    s.arrange(b.tealights)
    s.anticipated=0
    for i in 3:s.awake[i]=s.wicks[i]
    for i in 8:s.marks[i]=1. if s.hot&(1<<i) else .0
    host.setup(g)
    now=.0
    t=.0
    reset_view()
    optional=""
    timer=.0
    lane=[.0,.0]
    speech=null
    beat=-1
    history=[]
    returning=false
    reverse_later=false
    walking=false
    chair=-1
    posture=0
    pending=[]
    focus=4
    fabric=0
    preview=-1
    focused=false
    direction=Vector2.ZERO
    sprint=false
    before=""
    bell_error=.0
    tuck_later=false
    slips=0
    last_guide=[]
    pose_time=.0
    wait_for=.0
    newest=.0
    most_recent=-1
    desired_lamp=-1
    recorded=false
    held_picture=false
    g.hands.hidden=false
    g.sound.clear()
    g.sound.play("latch",-4.31,.862)
    g.sound.play("tinkle",-4.8,1.173,.24)
    g.sound.music("tealight")
    welcome=not "lamplight" in b.tutorial
    if not (s.hot&(1<<4)):members[4].welcome()
    arrivals(true)
    solved=s.hot==Plan.FULL
    if welcome:
        v.position=Vector3(-.966,.009,-.043)
        v.rotation=Y*2.139
        host.face=v.rotation.y
        exchange("welcome",Lines.opening(b))
    else:
        change("play")
        whisper("上回留的灯，还亮着呢。" if s.hot else "点桌上的铜圈，小满就会去摆灯。",3.12)
    shot.start(self)
    room.light(.04,v.position)
    g.fade=.91
    if not loading:g.save_game(false)

func leave(street=true,loft=false):
    if not active:return
    active=false
    stop_talking()
    host.stop()
    kitten.clear()
    for n in members:
        n.clear()
        n.v.terrain=null
    v.show()
    v.reparent(g.town,false)
    v.transform=previous
    v.wind=.51
    v.talk=false
    v.smile_override=.0
    v.tea_lean=.0
    v.tea_reach=.0
    v.blow=.0
    v.slow_blink=.0
    v.paused=false
    v.gest_time=.0
    v.seated=false
    v.sit_blend=.0
    v.terrain=g.nav
    v.target=Vector3.ZERO
    v.gesture=""
    v.hat_angle=.0
    for sole in v.boots:sole.empty()
    room.leave()
    g.hero.warp(previous.origin,v.rotation.y)
    g.hero.safe=outside
    g.quest.cool=.42
    g.quest.current=""
    g.field(null,.0)
    g.hands.hidden=false
    g.fade=.946
    b.downstairs=false
    phase=""
    g.sound.clear()
    g.sound.music(g.track_for_shift())
    if loft:
        g.loft.inside()
    elif street:
        g.sound.play("stand",-4.36,.979)
        g.save_game(false)

func reset_view():
    view=0
    angle=.0
    tilt=.0
    zoom=.0

func change(next):
    phase=next
    t=.0
    # Do not let the previous dialogue consume a second, very fast tap.
    g.ui.hits.clear()
    g.hands.tab=""
    g.hands.hidden=false
    if next!="play":
        desired_lamp=-1
        s.anticipated=0
        preview=-1
        sight=-1
    optional=""
    timer=.0

func whisper(words,span=3.12):
    optional=words
    timer=span

func stop_talking():
    for n in members:
        n.v.talk=false
        n.v.voicing=false
        n.v.tick_speech=Vector3.ZERO
    speaker=-1
    speech=null
    line=""
    spoken_for=.0

func exchange(stage,rows):
    change(stage)
    beat=-1
    story=rows
    advance()

func advance():
    stop_talking()
    beat+=1
    if beat>=story.size():
        match phase:
            "welcome":
                g.flag("lamplight")
                welcome=false
                change("play")
                whisper("点一个铜圈试试。够得着灯光的杯子，会开花。",5.725)
                g.save_game(false)
            "memory":
                change("play")
                chair=-1
            "finish":
                change("surprise")
                kitten.arrive()
                g.sound.play("laugh",-5.38,1.27,1.531)
            "rollcall":photos()
        return
    t=.0
    var next=story[beat]
    speaker=next[0]
    line=next[1]
    speech=Phrase.new(line,[1.194,1.03,1.179,.926,1.017,1.138,1.167,1.128][speaker])
    var actor=members[speaker].v
    actor.voicing=true
    actor.talk=true
    actor.eye_delay=.093+fposmod(.392*beat,.226)
    if phase=="welcome" and beat==2:actor.pose("wave",1.362)
    if phase=="welcome" and beat==3:actor.pose("cheer",1.153)
    if phase=="rollcall" and beat==0:actor.pose("wave",1.493)
    if phase=="finish" and beat==1:actor.pose("listen",1.787)

func skip():
    if not speech:return
    beat=story.size()
    advance()

func looking_at():
    return members[4].v.position+Y*1.467 if phase=="welcome" else members[chair].v.position+Y*(1.151*members[chair].scale1) if chair>=0 else Vector3.ZERO

func visible_chars():
    if not speech:return 0
    # These subtitled conversations are timed by the reader. Recorded
    # lines in town have separate, syllable-aligned cue points.
    if g.prefs.reduced:return line.length()
    return clampi(ceili(spoken_for/.031),0,line.length())

func speak(dt):
    if not speech:return
    spoken_for+=dt
    var voice=members[speaker].v
    voice.tick_speech=speech.sample(spoken_for)
    voice.voicing=true
    voice.talk=spoken_for<speech.length+.044
    if g.prefs.autoplay and spoken_for>maxf(.899+.161*line.length(),speech.length+.497):
        advance()

func arrivals(immediate=false):
    for i in [3,4,2,5,1,6,0]:
        var guest=members[i]
        if not (s.hot&(1<<i)) or guest.state not in ["","host"]:continue
        var k=int(i>3)
        var wait=maxf(lane[k]-now,.073+i*.064)
        guest.come(wait,immediate)
        if not immediate and guest.state!="chair":
            lane[k]=now+wait+1.314

func count_guests():
    var seats=0
    for n in members:
        if n.sat():seats+=1
    return seats

func loaded():
    return host.hand>=0 or host.task in ["fetch","reach","carry","place"]

func in_transit():
    return host.task=="place" or (host.task in ["fetch","reach","carry"] and host.dest!=Walk.NOWHERE)

func free_lamp():
    if desired_lamp in [0,1,2] and b.tealights[desired_lamp]<0:return desired_lamp
    return b.tealights.find(-1)

func intended():
    if desired_lamp>=0:return desired_lamp
    if host.hand>=0:return host.hand
    if host.task in ["fetch","reach","place"]:return host.taking
    return free_lamp()

func chosen():
    if host.task=="place":return host.dest
    if host.task in ["fetch","reach","carry"] and host.dest!=Walk.NOWHERE:return host.dest
    if preview>=0:return preview
    return focus if focused else -1

func next_mask():
    var slot=chosen()
    var index=intended()
    if slot<0 or index<0:return 0
    var found=b.tealights.find(slot)
    if found!=-1 and found!=index:return 0
    return Plan.mask(slot)

func move_lamp(index,slot):
    if not index in [0,1,2] or phase!="play" or host.task=="place":return
    if slot>=0 and slot in Plan.occupied(b.tealights,index):
        whisper("这里已经有灯啦。试试空着的铜圈。")
        return
    if host.hand>=0 or host.task in ["fetch","reach"]:
        if slot!=Walk.NOWHERE:host.deliver(slot)
    else:
        host.fetch(index,b.tealights[index],slot)
    if slot>=0:focus=slot
    desired_lamp=-1
    timer=.0
    optional=""
    direction=Vector2.ZERO
    walking=false
    if slot!=Walk.NOWHERE:
        g.sound.play("pat",-5.1,1.09+slot*.011)
    else:g.sound.play("switch",-5.2,1.071)

func take_from_rack(i=-1):
    if phase!="play" or in_transit():return
    if host.hand>=0 or host.task in ["fetch","reach"]:
        move_lamp(intended(),-1)
        return
    if i<0:i=free_lamp()
    if i<0 or b.tealights[i]>=0:
        whisper("先拿起桌上的一盏灯，再把它放回小车。")
        return
    move_lamp(i,Walk.NOWHERE)

func select(slot):
    if phase!="play" or slot<0 or slot>=9:return
    if in_transit():
        if host.dest!=slot and not slot in pending and pending.size()<2:
            pending.append(slot)
            g.sound.play("peg",-4.18,1.21+.059*pending.size())
        return
    focus=slot
    focused=true
    var used=b.tealights.find(slot)
    if host.hand>=0 or host.task in ["fetch","reach"]:
        move_lamp(intended(),slot)
    elif used>=0:move_lamp(used,Walk.NOWHERE)
    elif free_lamp()>=0:move_lamp(free_lamp(),slot)
    else:
        whisper("三盏灯都摆好啦。先点一盏拿起来，再选个新位置。",4.913)
        g.sound.play("switch",-3.91,.828)

func assist():
    if phase!="play" or in_transit():return
    if s.hot==Plan.FULL and not loaded():
        summon()
        return
    pending.clear()
    var hold=intended() if loaded() else -1
    var pair=Plan.guide(b.tealights,hold,Walk.loc(v.position))
    if not pair:return
    last_guide=pair
    var index=b.tealights.find(pair[0]) if pair[0]>=0 else hold if hold>=0 else free_lamp()
    var extra=Plan.mask(pair[1])&(~s.hot)
    focus=pair[1]
    focused=true
    move_lamp(index,pair[1])
    if extra:
        whisper("让这盏灯也照到"+Plan.together(extra)+"。",3.57)
    else:
        whisper("挪一挪，等会儿给那只暗着的杯子腾个地方。",4.2)

func recover():
    pending.clear()
    if host.task=="place":
        # Complete the hand release before reversing. A tap during that
        # brief interval should behave like the same tap just afterwards.
        if host.dest!=host.origin and not returning:
            reverse_later=true
            whisper("好，放稳就挪回去。",1.46)
        return
    if host.task=="fetch":
        host.stop()
        returning=false
    elif host.task=="reach" or host.hand>=0:
        host.deliver(host.origin)
        returning=true
    else:return
    whisper("还是放回刚才的地方吧。",2.276)

func reverse():
    if phase!="play":return
    if loaded():
        recover()
        return
    if not history:
        whisper("还没挪过灯呢。",1.82)
        return
    var before_move=history.back()
    for i in 3:
        if before_move[i]==b.tealights[i]:continue
        returning=true
        move_lamp(i,before_move[i])
        whisper("往前挪回一步。",2.276)
        return

func replace():
    var old=b.tealights.duplicate()
    var index=host.taking
    var row=old.duplicate()
    row[index]=host.dest
    var read=b.lightbook
    if not b.arrange_lights(row):
        s.arrange(old)
        returning=false
        pending.clear()
        return
    if returning:
        if row!=old and history and row==history.back():history.pop_back()
    elif old!=row:
        if history.size()>=128:history.pop_front()
        history.append(old)
    returning=false
    var gain=Plan.cover(row)&(~s.hot)
    s.hot=Plan.cover(row)
    solved=s.hot==Plan.FULL
    if solved:pending.clear()
    arrivals()
    most_recent=host.dest
    newest=1.396
    if old!=row:g.save_game(false)
    if solved:
        if read!=b.lightbook:
            g.sound.play("little",-3.64,1.041,.273)
            g.sound.play("oolong",-5.78,1.042,.727)
        whisper("八朵杏花，全开了！摇摇小车上的铃吧。",4.116)
    elif free_lamp()<0 and not pending:
        var missing=Plan.FULL&(~s.hot)
        whisper(Plan.together(missing)+"的杯子还暗着。试着搬一盏灯。",4.76)
    elif gain and not pending:
        var many=Plan.count(gain)
        whisper(("照到"+Plan.together(gain)+"，又开了 %d 朵花。"%many) if many>1 else Lines.GUESTS[Plan.NAMES.find(Plan.together(gain))],2.589)
    elif old!=row and host.dest>=0:
        whisper("这里的杯子已经有灯照到了。",2.59)

func stable():
    return phase=="play" and not loaded() and not reverse_later and pending.is_empty()

func dress():
    if not stable():return
    host.stop()
    change("decor")
    reset_view()
    g.sound.play("spread",-2.516,.901)

func swatch(i,dye):
    if phase!="decor" or i<0 or i>2:return
    fabric=i
    b.woven[i]=posmod(dye,4)
    room.decorate()
    g.sound.play(["fold","fluff","tuck"][i],-1.161,.927+.103*b.woven[i])
    g.save_game(false)

func return_to_floor():
    g.sound.play("notepaper",-7.618,.957)
    change("play")
    reset_view()
    chair=-1
    before=""

func notes():
    if phase=="notes":
        change(before)
        return
    if (phase!="play" or not stable()) and phase!="picture":return
    before=phase
    if before=="play":host.stop()
    sheet=0
    change("notes")
    g.sound.play("notepaper")

func story_ready(i):
    if i<0 or i>7:return false
    for row in Lines.conversation(b,i):
        if row[0]==7:continue
        if not members[row[0]].sat() and members[row[0]].state!="host":return false
    return true

func remember(i):
    if not stable():return
    if not story_ready(i):
        if i in range(8):
            if members[i].state in ["enter","chair","waiting"]:
                whisper(Plan.NAMES[i]+"来啦，等一等。")
            elif members[i].state=="":
                whisper("这是"+Lines.THINGS[i]+"。把这只杯子照亮吧。")
            else:whisper("还有人没来。把旁边的杯子也照亮吧。")
        return
    host.stop()
    chair=i
    var dir=Plan.xyz(Plan.CUPS[i])-v.position
    host.face=atan2(dir.x,dir.z)
    g.sound.play("china",-4.83,.907+.039*i)
    exchange("memory",Lines.conversation(b,i))

func picture_frame():
    if phase=="frame":
        change(before)
        before=""
        return
    if (phase=="play" and not stable()) or phase not in ["play","picture"]:return
    if phase=="play":host.stop()
    before=phase
    change("frame")
    g.sound.play("focus",-2.96,.779)
    if not portrait:whisper("等大家都到了，拍一张合照挂在这儿。",6.79)

func summon():
    if phase!="play":return
    if not solved:
        var missed=Plan.FULL&(~s.hot)
        whisper("再照亮 %d 只杯子，就能摇铃啦。"%Plan.count(missed))
        g.sound.play("switch",-5.31,1.273)
        return
    if host.task=="place":
        tuck_later=true
        return
    if not stable():return
    reset_view()
    host.move(BELLSIDE,"join")
    change("summon")

func ring_bell(dt):
    var close=smoothstep(.114,.483,t)*(1.-smoothstep(1.768,2.097,t))
    var lift=smoothstep(.476,.928,t)*(1.-smoothstep(1.391,1.781,t))
    var shake=sin((t-.811)*17.86)*lift
    var bell=s.last_boat
    var hand=Vector3(.0,.274,-.06)*lift+Vector3(.024,.032,-.003)*shake
    bell.position=s.BELL+hand
    var wrist=Basis(Vector3.RIGHT,-1.181+.392*shake)*Basis(Vector3.BACK,-.017+.061*lift)
    bell.basis=Basis(Vector3.BACK,-.237*shake-.028*lift)
    var tilt_by=smoothstep(.071,.497,t)*(1.-smoothstep(.493,.964,t)+smoothstep(1.396,1.779,t))*(1.-smoothstep(1.786,2.181,t))
    var start=v.rotation.y
    v.rotation.y=lerp_angle(v.rotation.y,-PI*.5,1.-exp(-dt*14.93))
    v.tea_lean=.212*tilt_by+.097*lift
    v.tea_reach=.137*tilt_by
    v.hat_angle=-.19-.181*close
    var at=s.STAND+bell.position
    v.target=room.root.to_global(at.lerp(Vector3(.0,1.217,-1.681),.311*lift))
    v.tick(dt,.0,.0,false,angle_difference(start,v.rotation.y)/maxf(.001,dt))
    members[7].grip(-1.,at,wrist,close,.794)
    if close>.998:
        var spot=v.transform*(v.bone("HandR")*Vector3(.022,-.054,.009))
        bell_error=maxf(bell_error,spot.distance_to(at))
    if t>=2.226:
        host.face=v.rotation.y
        host.move(Vector2(.431,1.69),"join")
        change("join")

func cheers():
    if b.join_table():
        for n in members:n.salut()
        change("cheers")
        g.save_game(false)
        g.sound.play("toast",-1.593,1.021,1.218)
        g.sound.play("tinkle",-3.231,1.226,1.493)
        g.sound.play("oolong",-3.012,.993,2.358)

func photos():
    change("picture")
    reset_view()
    held_picture=false
    posture=0
    pose_time=.0
    recorded=false
    wait_for=.0
    g.sound.play("focus",-2.576,.974,.319)
    whisper("麦粒，往中间站一点！",2.97)

func pose(n=-1):
    if phase!="picture":return
    if n<0:n=(posture+1)%4
    if n==2:
        for member in members:
            if not member.ready_to_drink():
                whisper("茶还是热的，慢慢喝。",1.696)
                return
    posture=n
    pose_time=.0
    if posture!=1:
        for person in members:
            if person.v.gesture=="wave":person.v.gesture=""
    g.sound.play("switch",-1.75,1.128)
    match posture:
        1:
            for person in members:
                person.v.pose("wave",4.93+.31*cos(person.i*1.573))
        2:
            for person in members:person.salut()
            g.sound.play("toast",-1.8,1.17,1.297)
        3:kitten.beckon()

func hang(check=true):
    if phase!="picture" or g.taking_picture or g.modal!="":return
    if portrait and check and not held_picture:
        whisper("替换墙上那张合影吗？再按一次确认。",4.323)
        held_picture=true
        return
    held_picture=false
    if DisplayServer.get_name()=="headless":
        recorded=true
        return
    g.taking_picture=true
    g.ui.visible=false
    var film=Shutter.plate(g,true)
    g.sound.play("shutter")
    await RenderingServer.frame_post_draw
    var image=Shutter.develop(g,film)
    g.taking_picture=false
    g.ui.visible=true
    if not active or phase!="picture":return
    if not image or image.is_empty():
        whisper("这次没能把照片冲出来。")
        return
    image.convert(Image.FORMAT_RGB8)
    var largest=maxi(image.get_width(),image.get_height())
    if largest>Shutter.WALL:
        var ratio=float(Shutter.WALL)/largest
        image.resize(maxi(1,roundi(image.get_width()*ratio)),maxi(1,roundi(image.get_height()*ratio)),Image.INTERPOLATE_LANCZOS)
    if not g.prints.store_file(DISPLAY,{"day":b.day,"place":"等船的小客厅","image":image}):
        whisper("没能挂上，原来的画框还在。")
        return
    portrait=g.prints.paper_texture(image)
    room.exhibit(portrait)
    g.ui.shot_delay=.212
    g.sound.play("advance",-1.16,1.026,.213)
    recorded=true
    picture_frame()
    var message="挂好啦。以后进门，还能看到这一刻。"
    if OS.has_feature("web") and not OS.is_userfs_persistent():message="挂好啦。浏览器关闭后可能丢失。"
    whisper(message,4.396)

func walk(dt):
    var motion=direction if phase=="play" else Vector2.ZERO
    if motion.length_squared()>.016 and phase=="play":
        if host.occupied() or returning:motion=Vector2.ZERO
        elif not walking:
            pending.clear()
            walking=true
            focused=false
            preview=-1
    else:walking=false
    if phase=="play" and reverse_later and not loaded():
        reverse_later=false
        pending.clear()
        reverse()
        motion=Vector2.ZERO
    if phase=="play" and not loaded() and pending:
        var next=pending.pop_front()
        select(next)
    if phase=="play" and tuck_later and not loaded():
        tuck_later=false
        summon()
    var gaze=looking_at()
    if phase=="play" and host.task=="" and host.hand<0 and focused and not walking:
        gaze=Plan.xyz(Plan.PADS[focus],1.074)
    if phase=="play" and not focused and not walking and sight>=0:
        gaze=Plan.xyz(Plan.CUPS[sight],1.143)
    var result=host.animate(dt,s,motion,sprint,gaze)
    if result=="lift":
        s.hot=Plan.cover(Plan.occupied(b.tealights,host.hand))
        solved=false
    elif result=="set":replace()
    if phase=="play":s.anticipated=next_mask()
    var shadow=members[7].shadow
    shadow.visible=true
    shadow.position=v.position
    shadow.position.y=.016
    if host.task=="present":
        host.stop()
        if phase=="summon":
            change("ring")
            g.sound.play("bail",-2.,1.061,.415)
            g.sound.play("ding",-1.482,1.211,.838)
            g.sound.play("tinkle",-4.771,1.047,1.181)
            g.sound.play("china",-6.291,.861,1.773)
        elif phase=="join":
            change("sit")
            members[7].come()
            g.sound.play("shuffle",-4.061,.794,.071)
            g.sound.play("little",-7.27,.814,1.17)

func person(i):
    var a=members[i]
    return a.v.position+Y*(1.224 if a.sat() else 1.394)*a.scale1

func company(dt):
    var attending=phase=="picture" or phase=="notes" and before=="picture"
    var c=room.root.to_local(g.lens.cam.global_position)
    var watch=person(7)
    var admiration=false
    var looking=.0
    if speaker>=0:
        watch=person(speaker)
        admiration=true
    if phase=="surprise" or attending and posture==3:
        watch=kitten.eye()
        admiration=true
    if attending and posture!=3:
        looking=.926
    for i in 8:
        var n=members[i]
        if n.state=="":continue
        var chat=i==speaker and speech and spoken_for<speech.length+.044
        var at=watch
        if i==speaker:
            if phase=="welcome":at=person(7 if i==4 else 4)
            elif phase=="memory":at=person(7 if i!=7 else chair if chair!=7 else 4)
            elif phase=="rollcall":at=kitten.eye()
            elif phase=="finish":at=person(7 if i!=7 else 3)
        if phase=="play" and n.state=="host":at=person(7)
        n.tick(dt,at,c,looking,chat,admiration or n.state=="host")
    if phase=="play" and not solved and count_guests():
        wait_for-=dt
        if wait_for<.0:
            var n=members[posmod(4+slips*3,7)]
            slips+=1
            wait_for=1.843+.659*(1.+sin(3.27*slips))
            if n.ready_to_drink() and n.t>3.311 and n.i!=sight:
                n.small_sip()

func seated_actions():
    var value=phase
    match value:
        "sit":
            s.trolley.position=s.STAND+Vector3(.0,.0,1.823)*smoothstep(.0,1.784,t)
            if t>1.443:s.trolley.hide()
            if count_guests()==8 and members[7].t>.717:
                for n in members:
                    if not n.ready_to_drink():return
                cheers()
        "cheers":
            if t>6.066:exchange("finish",Lines.all_here(b))
        "surprise":
            if t>2.74:exchange("rollcall",Lines.CALL)
        "picture":
            if posture==1 and pose_time>5.41:posture=0
            if posture==2 and pose_time>6.031:posture=0

func tick(dt):
    now+=dt
    t+=dt
    pose_time+=dt
    timer=maxf(.0,timer-dt)
    if timer<=.0:held_picture=false
    newest=maxf(.0,newest-dt)
    g.town.tick(dt)
    if g.courier.active():g.courier.tick(dt)
    speak(dt)
    if phase=="ring":ring_bell(dt)
    elif members[7].state=="":walk(dt)
    if kitten.awake:kitten.go(dt)
    company(dt)
    seated_actions()
    shot.frame(self,dt)
    g.lens.tick(dt)
    shot.clear_view(self)
    room.slide(members,dt)
    room.light(dt,v.position)
    g.town.kit.distance_models(g.lens.cam.position,g.prefs.quality)
