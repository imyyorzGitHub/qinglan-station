extends "res://tests/after.gd"
## Public entrances, physical pickup and putdown, the meal and a
## return upstairs. Do not advance any state with fixture callbacks.
const Plan=preload("res://systems/lamps.gd")
var a
var ledger
var route=[]
var wrists=.0
var comfort=.0
var closest=INF
var alongside=[]
var frames=0
var seen={}
var bend=false
var peak=[]
const RUN="user://test-copper-table.json"
const PIN="user://test-copper-frame-"

func set_scene():
    flags=OS.get_cmdline_user_args()
    prefix="cup"
    dt=1./24.
    game_day=1
    for option in flags:
        if option.begins_with("day="):game_day=int(option.substr(4))
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("fps="):dt=1./float(option.substr(4))
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    b=g.book
    f=g.fairs
    keys=g.hands
    h=g.hero
    a=g.salon
    if "write" in flags or "read" in flags:
        g.prints.path=PIN
        g.prints.disk=true
        if "read" in flags:
            g.saved=Game.Book.read_data(RUN)
            check(g.saved.get("downstairs",false),"saved downstairs")
            g.play(true)
            return
    g.play()
    g.film.skip()
    g.touch="touch" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    g.prefs.autoplay=false
    keys.pad="pad" in flags
    check(not a.available(),"early invitation")
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    sell([1,0,0,1])
    b.mend()
    b.rang=true
    b.home=true
    if game_day>1:
        b.dawn()
        while b.day<game_day:
            sell([0,1,0,1])
            b.dawn()
    if "apron" in flags:b.clothes=1
    if "sailor" in flags:b.clothes=2
    g.sync()
    h.warp(g.land.at(-9.61,4.18) if "afar" in flags else g.land.at(-4.41,.397),.21)
    g.field(.071,.0)
    g.banner_time=.0
    g.fade=.0
    step(1.031)
    check(a.available(),"open door")
    resume("outside")
    ledger=b.tender
    a=g.salon

func tap(p,to=Vector2.INF,cancelled=false):
    keys.down(5,p,false,true)
    if to!=Vector2.INF:
        keys.drag(5,to,to-p)
        keys.up(5,to,cancelled)
    else:keys.up(5,p,cancelled)

func press(code,pad1=-1,tag=""):
    if g.touch and tag!="":keys.invoke("parlour@"+tag)
    elif keys.pad and pad1>=0:
        keys.gamepad(pad1,true)
        keys.gamepad(pad1,false)
    else:keys.press(code)

func signal_next():
    press(KEY_E,JOY_BUTTON_A,"ok")

func sample():
    frames+=1
    g.advance(dt)
    if not a.active:return
    if not route or route[-1]!=a.phase:route.append(a.phase)
    var n=0
    for m in a.members:
        if not m.v.visible:continue
        n+=1
        for j in range(m.i+1,8):
            var second=a.members[j]
            if second.v.visible:
                var d=m.v.position.distance_to(second.v.position)
                if d<closest:
                    closest=d
                    alongside=[m.i,second.i,m.state,second.state,m.v.position,second.v.position,a.now]
    if a.bell_error>wrists:
        wrists=a.bell_error
        peak=[a.t,h.body.transform,h.body.bone("HandR"),a.s.last_boat.position]
    check(a.s.hot>=0 and a.s.hot<=Plan.FULL,"bounded marks")
    check(Plan.valid(b.tealights),"saveable motion")
    check(g.lens.cam.global_position.is_finite(),"track")
    check(n<=8,"people")

func wait_until(label,condition,cap):
    var left=cap
    while not condition.call() and left>=.0:
        sample()
        left-=dt
    if not condition.call():
        print("Stuck ",label," at ",a.phase, " ",a.host.task," ",a.host.dest," ",a.host.hand," layout ",b.tealights," ",a.optional," menu ",g.modal," ",keys.tab)
    return check(condition.call(),label)

func stage(key,cap=11.):
    return wait_until(key,func():return a.phase==key,cap)
func still():
    return wait_until("hands free",func():return a.stable(),14.)

func arrive():
    await photo("out")
    if "loft" in flags:
        g.loft.inside()
        step(1.15)
        await photo("attic")
        check(g.loft.active,"upstairs first")
    elif "map" in flags or "afar" in flags:
        keys.press(KEY_M)
        step(.5)
        check("place@parlour" in g.ui.folio.catalogue,"map")
        await photo("map")
    if ("map" in flags or g.touch) and g.modal=="map":keys.invoke("place@parlour")
    else:press(KEY_6,-1,"guide")
    if not stage("welcome"):return
    g.ui.show()
    check(b.downstairs and not g.loft.active,"downstairs")
    check(g.mode=="parlour" and h.body.get_parent()==a.room.root,"in the room")
    resume("welcome")
    for i in 5:
        step(.82)
        await photo("intro"+str(i))
        check(a.visible_chars()>0 and a.speech and not a.line.is_empty(),"subtitle "+str(i))
        if "fast" in flags:
            press(KEY_T,JOY_BUTTON_Y,"skip")
            break
        signal_next()
    check(a.phase=="play","start")
    step(.843)
    await photo("table")

func direct():
    var reference=b.tealights.duplicate()
    if g.touch:
        tap(a.lamp_screen(0),a.pad_screen(0),true)
        step(.18)
        check(not a.loaded(),"cancel drag")
        tap(a.lamp_screen(0),a.pad_screen(0))
    else:keys.press(KEY_1)
    step(.493)
    await photo("walk")
    if not wait_until("first grip",func():return a.host.hand>=0,3.):return
    resume("carrying")
    check(reference==b.tealights,"no write on lift")
    await photo("lift")
    step(.516)
    await photo("aisle")
    if not still():return
    check(b.tealights==[0,-1,-1] and a.s.hot==3,"first lamp")
    step(.433)
    await photo("one")
    if "extra" in flags:
        press(KEY_Z,JOY_BUTTON_LEFT_SHOULDER,"undo")
        if not still():return
        check(b.tealights==reference,"one undo")
        keys.press(KEY_1)
        if not still():return
        keys.press(KEY_1)
        if not wait_until("in hand",func():return a.host.hand>=0,3.):return
        press(KEY_ESCAPE,JOY_BUTTON_B,"back")
        if not still():return
        check(b.tealights==[0,-1,-1],"cancel carry")
        keys.press(KEY_2)
        keys.press(KEY_9)
        if not still():return
        check(not a.solved and Plan.count(a.s.hot)==5,"one overlap")
        resume("move")
        if g.touch:tap(a.pad_screen(1),a.pad_screen(3))
        else:
            keys.press(KEY_2)
            keys.press(KEY_4)
        if not still():return
        check(b.tealights==[0,3,8] and Plan.count(a.s.hot)==7,"meet")
        await photo("move")
        if g.touch:tap(a.pad_screen(8),a.pad_screen(7))
        else:press(KEY_T,JOY_BUTTON_Y,"hint")
    elif g.touch:
        tap(a.pad_screen(3))
        tap(a.pad_screen(7))
    else:
        keys.press(KEY_4)
        keys.press(KEY_8)
    step(1.253)
    await photo("line")
    if not still():return
    check(b.tealights==[0,3,7] and a.s.hot==255,"all three "+str(b.tealights))

func guided():
    for i in 3:
        press(KEY_T,JOY_BUTTON_Y,"hint")
        if not still():return
    check(a.s.hot==255,"by request")

func visit():
    if "guided" in flags:await guided()
    else:await direct()
    if not check(a.solved and b.lightbook and not b.cupful,"ready to ring"):return
    step(.836)
    await photo("waiting")
    if "extras" in flags:
        press(KEY_R,JOY_BUTTON_RIGHT_SHOULDER,"cloth")
        for i in 3:
            step(.614)
            press(KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT,"colour"+str(i)+"1")
            step(.792)
            await photo("fabric"+str(i))
            keys.press(KEY_DOWN)
        signal_next()
        check(b.woven==[1,1,1],"converted")
        resume("dress")
        step(.871)
        press(KEY_B,-1,"book")
        step(.171)
        await photo("note")
        press(KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT,"flip")
        step(.416)
        await photo("second")
        signal_next()
        for i in 3:
            press(KEY_V,JOY_BUTTON_RIGHT_STICK,"view")
            step(.643)
            await photo("view"+str(i))
        keys.press(KEY_X)
        step(.521)
        await photo("wall")
        signal_next()
        step(.641)
    if "memories" in flags:
        if not wait_until("sat",func():return a.count_guests()==7,16.):return
        step(1.373)
        await photo("seated")
        for j in 8:
            var pt=a.seat_screen(j)
            print("Seat ",j," ",pt," tag ",a.tag_at(pt))
            tap(pt)
            if not check(a.phase=="memory" and a.chair==j,"conversation "+str(j)):continue
            step(.417)
            await photo("thing"+str(j))
            step(1.131)
            await photo("guest"+str(j))
            for k in range(1,a.story.size()):
                signal_next()
                step(.716)
                await photo("guest"+str(j)+"_"+str(k))
            signal_next()
            step(.732)
        check(a.phase=="play","return")
    resume("places")
    if g.touch:tap(a.bell_screen())
    else:press(KEY_F,JOY_BUTTON_X)
    if not stage("ring"):return
    for i in range(7):
        var until1=.29*(i+1)
        while a.phase=="ring" and a.t<until1:sample()
        await photo("ring"+str(i))
    if not stage("sit"):return
    check(a.bell_error<.004,"bell follows the hand "+str(a.bell_error))
    step(.81)
    await photo("round")
    step(1.076)
    await photo("home")
    if not stage("cheers"):return
    check(b.cupful==b.day and a.count_guests()==8,"share")
    step(1.42)
    await photo("glasses")
    step(1.364)
    await photo("taste")
    step(2.321)
    await photo("together")
    if not stage("finish"):return
    for i in 2:
        step(.671)
        await photo("finish"+str(i))
        signal_next()
    if not stage("surprise"):return
    step(.726)
    await photo("cat")
    step(.496)
    await photo("cat1")
    step(.966)
    await photo("cat2")
    if not stage("rollcall"):return
    for i in 2:
        step(.733)
        await photo("last"+str(i))
        signal_next()
    if not stage("picture"):return
    step(1.31)
    await photo("photo")
    press(KEY_C,JOY_BUTTON_Y,"talk")
    step(.493)
    await photo("jump")
    for i in 4:
        press(KEY_F,JOY_BUTTON_X,"pose")
        step(1.299)
        await photo("pose"+str(i))
        if i==1:step(5.1)
    signal_next()
    if DisplayServer.get_name()!="headless":
        await process_frame
        await RenderingServer.frame_post_draw
        await process_frame
        check(a.portrait and a.phase=="frame","frame")
        step(.821)
        await photo("exhibit")
        signal_next()
        step(.689)
    check(a.recorded,"portrait")
    check(b.tender==ledger,"no charge")
    resume("portrait")
    if "write" in flags:
        check(b.save(RUN),"physical save")
        var card=g.prints.read_file(g.prints.file_name(3))
        check(card and card.day==b.day,"portrait written")
        if card:print("Print ",card.place," ",card.image.get_size())
        check(JSON.stringify(g.saved).length()<31000 and not ".wbp" in JSON.stringify(g.saved),"separate files")

func go_away():
    if not a.active:return
    press(KEY_G,-1,"loft")
    step(.617)
    check(g.mode=="loft" and not b.downstairs and b.indoors.size()==3,"upstairs")
    check(g.hero.body.terrain!=a.room,"floor restored")
    await photo("up")
    resume("attic")
    keys.press(KEY_6)
    if not stage("play"):return
    step(1.151)
    await photo("still")
    check(a.s.hot==255 and a.count_guests()==7 and a.solved,"table retained")
    if a.portrait:
        keys.press(KEY_X)
        step(.478)
        await photo("stillwall")
        signal_next()
    g.back()
    step(.881)
    check(g.mode=="field" and not b.downstairs and not g.loft.active and h.body.get_parent()==g.town,"outside again")
    check(g.town.bakery.visible and not a.room.root.visible and h.body.terrain==g.nav,"street")
    await photo("outside")
    resume("pavement")

func reload_room():
    check(g.mode=="parlour" and a.active,"resume in parlour")
    if not a.active:return
    step(1.228)
    check(a.solved and b.cupful and a.count_guests()==7,"prior table")
    check(a.portrait and a.room.portrait and a.room.portrait.is_visible_in_tree(),"old print")
    keys.press(KEY_X)
    step(.649)
    await photo("loaded")
    signal_next()
    step(.738)
    keys.press(KEY_F)
    if not stage("finish",21.):return
    keys.press(KEY_T)
    if not stage("rollcall",4.):return
    keys.press(KEY_T)
    step(1.177)
    var prior=a.portrait
    signal_next()
    step(.421)
    check(a.held_picture and not g.taking_picture and a.portrait==prior,"replace confirmation")
    await photo("protection")
    step(4.64)
    check(not a.held_picture and a.portrait==prior,"no stale replacement")
    keys.press(KEY_Q)
    await process_frame
    await RenderingServer.frame_post_draw
    await process_frame
    check(g.modal=="printing" and g.prints.pending.place=="等船的小客厅","separate frames")
    if g.modal=="printing":
        step(.493)
        await photo("pin")
        g.back()
    check(a.portrait==prior,"leave frame unharmed")
    g.back()
    step(.91)
    check(g.mode=="field","street")
    resume("resume")

func run():
    await set_scene()
    if "read" in flags:await reload_room()
    else:
        await arrive()
        if a.phase=="play":await visit()
        if a.phase=="picture":await go_away()
    print("positions ",closest," m ",alongside," bell ",wrists," m ",peak)
    print("Parlour ",frames," frames ",checks," checks ",failures," failures ",route)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(failures!=0))
