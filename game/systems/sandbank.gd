extends RefCounted
## West beach. Both fish are always flying. One is moored to a bamboo
## stake until Xiaoman slips the crank out of its cradle. A run, a call
## and a hop can bring a school of real flying fish up to the surface.
const WEST=-20.49
const EAST=-1.662
const STAKE=Vector2(-5.382,22.142)
const AXIS=-PI*.5
const SOCKET=Vector3(.0,1.03,.0)
const SEAT=Vector3(.0,.0,-.417)
const STONES=[0,2,4,6,7]
const CAPTION="两条飞鱼"
const REACTION=["哎，它也跳了！","跟上呀，小蓝！","这次别让鱼先到！","你听，有两声！"]
var g
var b
var h
var kid
var friend=preload("res://actors/playmate.gd").new()
var shoal=preload("res://actors/shoals.gd").new()
var paper=preload("res://actors/carp.gd").new()
var reel=preload("res://actors/capstan.gd").new()
var shot=preload("res://world/foreshore.gd").new()
var gift=preload("res://actors/fishflag.gd").new()
var rack:Node3D
var moored:Node3D
var freewheel:Node3D
var phase=""
var age=.0
var word_time=.0
var speaker=""
var words=""
var call_time=.0
var goal=-1
var got=0
var streak=.0
var skip=.0
var traveled=.0
var pilot=.0
var drive=.0
var queued=""
var destination=.0
var delay=.0
var last=0
var hold=0
var earlier=.0
var got_gift=false
var wait_cat=false
var hooks=0
var last_spool=.0
var old_hat=.0
var old_camera=.0
var awake=false
var jumps=0
var slips=0
var turns=0
var pose_gap=.0
var stall=.0
var last_x=.0
var dust=.0

func reserve(town):
    town.block(STAKE.x,STAKE.y,.147,.103,1.048,AXIS)
    town.landmarks.kite=town.land.at(STAKE.x,STAKE.y)
func setup(game):
    g=game
    b=g.book
    h=g.hero
    shot.setup(g)
    gift.setup(g)
    friend.setup(g)
    kid=friend.z
    paper.build(g,false,.857)
    reel.build(g,h.body,paper)
    var kit=g.town.kit
    rack=kit.make("Fishfork",g.town,centre(),AXIS,1.,38.)
    moored=kit.make("Carpstock",rack,SOCKET)
    freewheel=kit.make("Carpwheel",moored)
    reset()
func centre():
    return g.land.at(STAKE.x,STAKE.y)
func place():
    var p=rack.to_global(SEAT)
    return g.land.at(p.x,p.z)
func head():
    return rack.to_global(SOCKET+reel.GUIDE)
func available():
    return b.delivered and b.phase in [b.WAIT,b.CLOSED] and not b.outdoor and not b.delivery and not h.body.desired_load and not g.rain.together() and not g.rain.covered and not g.voyage.logged()
func mark():
    return "放飞鱼风筝" if not b.twins else "跟阿珠去追鱼"
func guide():
    if g.modal=="map":g.panel("")
    if g.mode!="field":return
    if not available():
        g.tell("阿珠在码头西边放风筝。",3.172,"先把海盐包送给陶叔吧。" if not b.delivered else "等忙完这一阵，去海边找她玩。")
        return
    g.quest.seek("kite",true)
func ready_reel():
    moored.show()
    freewheel.rotation.x=paper.flight.spindle
    reel.leave()
    paper.launch(head(),2.96,.316)
    paper.print_wings(g)
func reset():
    if phase!="":restore()
    ready_reel()
    friend.reset()
    kid.simplification(g.soft)
    gift.reset()
    awake=true
    dust=.0
func decorate():
    if not moored:return
    paper.print_wings(g)
    friend.kite.print_wings(g)
    gift.decorate()
func speak(line,d=2.964,name="阿珠"):
    words=line
    speaker=name
    word_time=d
    if name=="阿珠":friend.glance=maxf(friend.glance,minf(1.967,d))
func wake():
    awake=true
    dust=.0
    kid.show()
    friend.kite.fish.show()
    paper.fish.show()
func begin():
    if g.mode!="field" or not available():return
    var at=place()
    if h.body.position.distance_to(at)>.286:
        if h.go(at,2.861):
            h.approach=.068
            g.quest.auto_tag="kite"
            g.quest.cool=.069
        else:g.tell("走到鱼牌子这边吧。")
        return
    wake()
    queued=""
    phase="take"
    old_camera=g.lens.goal_yaw
    old_hat=h.body.hat_angle
    wait_cat=g.pets.waiting
    g.pets.waiting=true
    g.pets.route.clear()
    h.warp(at,AXIS)
    h.halt=.0
    h.stepped=0
    h.dipped=false
    h.can_fly=false
    h.body.gait_speed=.0
    h.body.pose("",.073)
    h.focus=head()
    h.body.hat_angle=-.133
    h.body.mood="happy"
    g.state("kite")
    g.banner_time=.0
    g.gain_time=.0
    g.toast_time=.0
    g.quest.auto_tag=""
    g.life.stop_trail()
    g.lens.aligning=false
    shoal.prepare(g)
    shot.begin(at)
    shot.step(self,.0)
    age=.0
    goal=-1
    got=0
    drive=.0
    pilot=.0
    skip=.0
    streak=.0
    traveled=.0
    earlier=.0
    slips=0
    turns=0
    jumps=0
    hooks=0
    last_spool=.0
    last_x=at.x
    delay=.0
    last=friend.pebbles
    hold=0
    got_gift=false
    pose_gap=.0
    stall=.0
    call_time=.0
    moored.hide()
    reel.take()
    reel.stock.global_transform=moored.global_transform
    friend.meet()
    friend.hello()
    friend.nearby=true
    friend.alone=.0
    decorate()
    speak("小满姐姐！红尾巴交给你。",2.879) if not b.twins else speak("还记得吗？跟我一起跑！",2.578)
    g.save_game(false)
    g.sound.play("tap_shell",-5.42,1.216)
func restore():
    phase=""
    goal=-1
    pilot=.0
    drive=.0
    word_time=.0
    h.warp(place(),AXIS)
    h.focus=Vector3.ZERO
    h.body.target=Vector3.ZERO
    h.body.mood="calm"
    h.body.hat_angle=old_hat
    h.body.tea_lean=.0
    h.body.tea_reach=.0
    h.body.talk=false
    h.body.smile_override=.0
    h.can_fly=not h.body.desired_load
    h.stepped=0
    h.dipped=false
    g.pets.waiting=wait_cat
    friend.stop()
    friend.glance=.736
    friend.mark=0
    friend.wait=2.32
    shoal.release_all()
    g.fairs.clear_view()
    g.sound.spooling=.0
    ready_reel()
func leave():
    if phase=="":return
    restore()
    g.field(old_camera,.0)
    g.fade=.431
    g.quest.cool=.428
    g.quest.current=""
    g.save_game(false)
    if got_gift:g.tell("阿珠给面包房扎了两条小飞鱼。",3.976,"下次开店，看看屋檐上！")
func back():
    if phase in ["take","hang"]:
        leave()
        return
    if phase!="race":return
    phase="hang"
    age=.0
    delay=.0
    goal=-1
    pilot=.0
    word_time=.0
    h.warp(place(),AXIS)
    h.stepped=0
    h.dipped=false
    h.body.gait_speed=.0
    h.body.gesture=""
    friend.meet()
    friend.glance=2.17
    shoal.release_all()
    g.sound.spooling=.0
    h.body.tick(.014,.0)
    paper.launch(reel.plan(.031),2.694,.346)
    reel.hands()
    shot.step(self,.0)
    g.fade=.784
    if got_gift:speak("我给你扎一对小的，挂在店门口！",2.49)
    elif got:speak("明早我再藏，藏得更远一点。",2.41)
    else:speak("海风还没睡呢。明天见！",2.26)
func take_flight():
    phase="race"
    age=.0
    h.halt=.0
    h.body.tea_lean=.0
    h.body.tea_reach=.0
    pilot=.0
    if not b.twins:
        speak("跑起来使劲一跳，爷爷说海里的鱼也会跟着跳！",4.893)
    else:speak("让红尾巴听听你的脚步！",2.287)
    if queued!="":command(queued)
    queued=""
func unhook(dt):
    var up=phase=="take"
    var t=clampf(age/(1.413 if up else 1.091),.0,1.)
    if not up:t=1.-t
    var grab=smoothstep(.046,.372,t)
    var lift=smoothstep(.407,.948,t)
    var lean=smoothstep(.021,.29,t)*(1.-smoothstep(.571,.941,t))
    h.body.tea_lean=.131*lean
    h.body.tea_reach=.029*lean
    h.focus=head().lerp(paper.flight.knot,lift)
    h.tick(dt,Vector2.ZERO,.0,false,false,false)
    reel.plan(dt,.0)
    var stock=moored.global_transform.interpolate_with(reel.stock.global_transform,lift)
    stock.origin+=Vector3.UP*(.113*sin(lift*PI))
    reel.stock.global_transform=stock
    paper.tick(dt,reel.pin(),.0)
    reel.hands(grab)
    if grab>.999:pose_gap=maxf(pose_gap,reel.gap)
    if (up and t>.396 and hooks==0) or (not up and t<.43 and hooks<2):
        hooks=1 if up else 2
        g.sound.play("unhook" if up else "peg",-.864,1.044 if up else .924)
    if up and t>=1.:take_flight()
    if not up and t<=.0:
        reel.stock.hide()
        moored.show()
        if age>=1.541:leave()

func nearest():
    var best=INF
    var result=-1
    for index in STONES:
        var p=g.yard.places[index]
        if not g.yard.shells[index].visible:continue
        var gap=p.distance_squared_to(h.body.position)
        if gap<best:
            result=index
            best=gap
    return result
func find_one():
    if phase=="take":queued="pick"
    if phase!="race" or goal>=0:return
    goal=nearest()
    if goal<0:
        speak("这一边找完啦，另几枚藏在码头东边。" if b.shell_count()<9 else "九枚都叫你找到啦！",3.236)
        return
    pilot=.0
    stall=.0
    var where=g.yard.places[goal]
    var gap=where.distance_to(h.body.position)
    var side=-1. if h.body.position.x<where.x else 1.
    destination=where.x+side*1.11
    for offset in [side*1.11,-side*1.11,side*1.647,-side*1.647,side*.868,-side*.868]:
        var best=where.x+offset
        if best>EAST or best<WEST:continue
        if not g.nav.navigable(g.land.at(best,24.47),.273):continue
        destination=best
        break
    speak("你拉住线，我去捡！" if gap<3.11 else "沙滩上有一朵小花，跟我来！",2.718)
    g.sound.play("clatter",-6.1,1.182)
func help_with_shell(p):
    if goal<0:return .0
    if friend.collecting>=0:return .0
    if absf(destination-p.x)<.248:
        if not friend.fetch(goal):
            goal=-1
            speak("换个地方找找看吧。")
        return .0
    return clampf((destination-p.x)*.718,-.832,.832)
func splash(effect=true):
    if not shoal.race(h.body.position,h.velocity.x):return
    friend.skip(.123)
    g.sound.play("answer",-4.779,1.124,.193)
    g.sound.play("tinkle",-6.134,1.26)
    delay=4.517
    if effect:speak(REACTION[(shoal.passes-1)%REACTION.size()],2.353)
    if not b.twins:
        b.twins=true
        got_gift=true
        gift.reset()
        g.save_game(false)
        speak("来啦！爷爷没骗我！",2.828)
func ask_leap():
    if phase=="take":queued="jump"
    if phase!="race" or friend.collecting>=0:return
    goal=-1
    if h.grounded or h.dy<.0:h.jump()
func start_hop():
    jumps+=1
    var run=absf(h.velocity.x)>1.526
    paper.flight.tug(1. if run else .68)
    g.sound.play("gust3",-4.927,1.237)
    g.sound.play("little",-5.19,1.34)
    if run and delay<=.0:splash()
    elif run:friend.skip(.17)
    elif not b.twins and call_time<=.0:
        call_time=4.251
        speak("再跑快一点，我们一起跳！",2.712)
func chase():
    if phase=="take":queued="auto"
    if phase!="race" or friend.collecting>=0:return
    pilot=.0 if pilot!=.0 else (-1. if h.body.position.x> -11. else 1.)
    if pilot!=.0:
        goal=-1
        skip=.942
        speak("来，跟着我的脚印！",1.788)
    else:word_time=.0
func intended(dt,axis):
    var p=h.body.position
    var requested=shot.axis(axis.x)
    if absf(requested)>.216:
        pilot=.0
        if goal>=0 and friend.collecting<0:goal=-1
    if goal>=0:requested=help_with_shell(p)
    if pilot!=.0:
        if p.x<WEST+1.24 or p.x>EAST-1.311:
            var turn=1. if p.x<WEST+1.24 else -1.
            if pilot!=turn:
                turns+=1
                pilot=turn
                skip=1.373
        requested=pilot*.861
        skip-=dt
        if skip<=.0 and h.grounded and h.actual_speed>2.3 and delay<=.0:
            ask_leap()
            skip=3.34
    if absf(requested)>.36 and absf(p.x-last_x)<.075*dt:stall+=dt
    else:stall=.0
    if stall>1.13:
        pilot=.0
        if goal>=0 and friend.collecting<0:goal=-1
        if stall<1.22:speak("跳一下，越过去！")
    last_x=p.x
    var brake=clampf(((EAST-p.x) if requested>.0 else (p.x-WEST))/.61,.0,1.)
    drive=move_toward(drive,requested*brake,dt*13.62)
    var toward=clampf(p.x+drive*.82,WEST,EAST)
    var z=24.383-.624*sin(.541*toward-.172)+.187*cos(.731*toward)
    var wet=smoothstep(.43,.96,absf(drive))
    z=lerpf(z,z+.216,wet)
    if goal>=0:z=24.47
    var trail=clampf((z-p.z)*.936,-.621,.621)
    if absf(z-p.z)<.021:trail=.0
    if p.z<22.913 and drive<.0 and p.x>=STAKE.x:
        # The reel starts immediately beside the stake. Step towards
        # the water before crossing in front of the fork.
        drive=maxf(drive,-.261)
    return Vector2(drive,trail).limit_length()
func at_sea(dt):
    var input=g.hands.movement()
    var keys=intended(dt,input)
    var grounded=h.grounded
    var p=h.body.position
    var turning=g.hands.key(KEY_SHIFT)
    var reel_by=-input.y
    if absf(reel_by)<.134:reel_by=.0
    if pilot!=.0 and reel_by==.0:paper.flight.desired=4.466+.67*sin(age*.753)
    elif reel_by!=.0:paper.flight.desired+=reel_by*dt*2.833
    var looking=paper.flight.knot+Vector3.UP*.36
    if goal>=0:looking=friend.z.position+Vector3.UP*.721
    elif shoal.focus>=0 and fmod(age,3.723)<2.461:looking=shoal.endpoint
    elif h.actual_speed>2.7 and fmod(age,3.61)<1.537:looking=p+h.velocity*.928+Vector3(.0,1.143,.923)
    h.focus=looking
    h.body.hat_angle=-.197+.041*sin(h.body.clock*3.44)
    if h.actual_speed<.37 and keys.length()<.17:h.turn_to(looking,dt)
    if not turning:
        var furthest=absf(p.x-friend.ground.x)
        var wait_for_her=smoothstep(1.93,4.33,furthest)
        var cap=4.361-.568*wait_for_her if goal<0 else 3.93
        keys=keys.limit_length(cap/h.RUN)
    h.tick(dt,keys,.0,not turning,g.hands.key(KEY_SPACE),true)
    if grounded and not h.grounded and h.dy>1.7:start_hop()
    var v=h.body.position
    traveled+=v.distance_to(p)
    var horizontal=absf(h.velocity.x)
    streak=move_toward(streak,1. if horizontal>2. else .0,dt*1.51)
    var lift=h.body.airborne*.73+.137*streak
    var at=reel.plan(dt,lift)
    paper.flight.trim=-clampf((friend.ground.x-v.x)*.27,-.471,.471)
    paper.tick(dt,at,smoothstep(.711,5.128,h.actual_speed))
    reel.hands()
    pose_gap=maxf(pose_gap,reel.gap)
    var rate=paper.flight.pace*.376
    g.sound.spooling=rate
    if absf(rate)<.111 and absf(last_spool)>=.111:
        g.sound.play("notch",-8.17,1.143)
        g.hands.controller.feel("reel")
    last_spool=rate
    if h.splash:
        slips+=1
        g.sound.play("splash1",-4.86,1.279)
    if h.stepped!=0:
        b.steps+=1
        var shoe=h.body.to_global(h.body.bone("FootL" if h.stepped>0 else "FootR").origin)
        shoe.y=g.land.floor_y(shoe.x,shoe.z)
        if shoe.y<.222:
            shoal.kick(shoe,-h.body.basis.z,.682)
            g.sound.play("splash1",-12.82,1.436+.061*sin(b.steps*.541))
        elif b.steps%3==0:g.sound.play("sand",-11.16,1.109+.077*cos(age))
        else:g.sound.step()
    if h.dipped:
        g.sound.play("thud",-7.86,1.183)
        g.life.impact(v+Vector3.UP*.043,8,true,g.life.SAND)
    if b.twins and shoal.passes==1 and goal<0 and g.flag("red_sand_tip") and not g.hands.hidden:
        earlier=3.417
    if earlier>.0:
        earlier-=dt
        if earlier<=.0 and goal<0 and nearest()>=0:
            speak("飞鱼掠过去的地方，沙子底下还藏着陶贝呢。",3.127)
func synchronize(dt):
    if goal<0:return
    if friend.pebbles>last:
        last=friend.pebbles
        got+=1
        h.body.smile_override=.811
        var j=nearest()
        if b.short_by()>0 and b.earned>=b.short_by() and not b.repaired:
            speak("够修铃啦！拿去找我爷爷吧。",3.156)
        elif j<0:
            speak("这边五枚找齐啦，东边也有哦。" if b.shell_count()<9 else "九枚全找着了！",2.947)
        elif got==1:speak("爷爷帮我烧的，这个给你。",2.728)
        else:speak("藏在浪花底下也被你看见了。",2.536)
    if friend.collecting>=0:hold=1
    elif hold!=0:
        hold=0
        goal=-1
        if not friend.success:speak("借我搭个脚。我再找一次。",2.763)
    elif stall>1.23:goal=-1
func step(dt):
    if phase=="":return
    age+=dt
    word_time=maxf(.0,word_time-dt)
    delay=maxf(.0,delay-dt)
    call_time=maxf(.0,call_time-dt)
    h.body.smile_override=move_toward(h.body.smile_override,.0,dt*1.11)
    if phase=="race":
        shoal.leap(dt)
        at_sea(dt)
    else:unhook(dt)
    if phase=="":return
    friend.accompany(dt,h,drive,phase=="race")
    friend.animate(dt,true)
    synchronize(dt)
    shot.step(self,dt)

func town_step(dt):
    gift.step(dt)
    if phase!="":return
    var d=g.lens.cam.position.distance_squared_to(centre())
    dust+=dt
    var approach=g.quest.auto_tag=="kite"
    if d>2578. and not approach:
        if awake:
            awake=false
            paper.fish.hide()
            paper.string.hide()
            kid.hide()
            friend.kite.fish.hide()
            friend.kite.string.hide()
        return
    if not awake:
        wake()
        dust=dt
    if not approach and d>367. and dust<(.228 if g.soft else .116):return
    var span=minf(.117,dust)
    dust=.0
    paper.tick(span,head(),.0)
    friend.on_her_own(span)
    friend.animate(span,false)
    var close=friend.ground.distance_squared_to(h.body.position)<14.34
    if close and not g.hands.hidden and g.mode=="field" and b.delivered and g.flag("hello_zhu"):
        g.sound.play("tinkle",-3.218,1.773)
        if g.toast_time<=.0 and not h.moving_to:
            g.tell("阿珠说，红尾巴那条，留给你放。",3.44,"线轮就挂在小鱼木牌上。")
# During the cut into a movable table close-up either kite can
# already be in the near field. Cull line and keeper together. The
# actual kite continues to fly and the reel keeps turning off camera.
func near_table(point):
    if not g.tea.seated:return false
    var off=point-g.tea.service.root.global_position
    return off.x*off.x+off.z*off.z<13.691

func draw(dt):
    if not awake:
        rack.show()
        return
    var rim=near_table(kid.position)
    var pole=near_table(rack.position)
    kid.visible=not rim
    rack.visible=not pole
    friend.kite.fish.visible=not rim
    paper.fish.visible=not pole
    if rim:friend.kite.string.hide()
    if pole:paper.string.hide()
    if phase=="" and dust>.0:return
    if not rim:friend.draw(dt)
    if not pole:paper.trail(dt,g.lens.cam,g.hour,phase=="",kid.global_position)
    if phase!="":shoal.show_swirl(dt,g.life)
func command(key):
    match key:
        "pick":find_one()
        "jump":ask_leap()
        "auto":chase()
        "end":back()
        "view":shot.profile(shot.view+1)
        "photo":g.picture()
        "pin":g.picture(true)
        "hide":g.hands.hidden=not g.hands.hidden
func press(code):
    if phase=="":return
    match code:
        KEY_E,KEY_ENTER,KEY_KP_ENTER:back()
        KEY_H:command("hide")
        KEY_P:command("photo")
        KEY_Q:command("pin")
        KEY_V:command("view")
        KEY_1,KEY_2,KEY_3,KEY_4:shot.profile(code-KEY_1)
        KEY_SPACE:ask_leap()
        KEY_T:chase()
        KEY_F:find_one()
func pad(button):
    match button:
        JOY_BUTTON_A:ask_leap()
        JOY_BUTTON_B:back()
        JOY_BUTTON_X:find_one()
        JOY_BUTTON_Y:chase()
        JOY_BUTTON_RIGHT_STICK:command("pin")
        JOY_BUTTON_DPAD_UP:command("view")
        JOY_BUTTON_DPAD_DOWN:command("hide")
        JOY_BUTTON_DPAD_RIGHT:command("photo")
