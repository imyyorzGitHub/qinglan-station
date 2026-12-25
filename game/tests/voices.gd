extends "res://tests/peen.gd"
## Play every recorded line against its text. Test cancelled sentences,
## replay during a transaction and the accessibility controls together.
var record=false
var frames=0
var cast={}
var sound
var again=false
var shots=0

func step_once():
    g.advance(step)
    frames+=1
    if op.close and op.impact:shots+=1
    if record:await process_frame

func wait_for(s):
    for j in ceili(s/step):
        await step_once()

func caption():
    return f.id+"-"+str(f.number)
func ensure_sync():
    var current=f.strip[f.number]
    var speaker=current[0]
    var clock=sound.readings
    var info=clock.take(speaker,current[1])
    var aired=not sound.muted and g.prefs.dialogue>.0
    if info:
        var stream=load("res://assets/voices/"+info[0]+".ogg")
        check(clock.key==(info[0] if aired else ""),"dialogue settings "+str(clock.key))
        check(stream and absf(stream.get_length()-f.phrase.length)<.34,"stream length "+str(info[0]))
        check(f.phrase.reveals.size()==current[1].length(),"complete caption")
        check(f.phrase.reveals[-1]<=f.phrase.length,"reveal before breath")
        cast[info[0]]=true
    else:check(clock.key=="","no prior voice on unrecorded lines")
    check(not clock.take(speaker,current[1]+"？"),"changed line stays silent")
    print("%7.2f  %s   %s"%[frames*step,caption(),info[0] if info else speaker])

func watch():
    var last=-1
    var letters=0
    var made=""
    var limit=frames+ceili(72./step)
    while g.mode=="chat" and frames<limit:
        var shot_id=caption()
        if last!=f.number:
            ensure_sync()
            letters=0
            last=f.number
        var n=f.visible_chars()
        check(n>=letters and n<=f.line.length(),"subtitle order")
        letters=n
        if f.timer>1.074 and made!=shot_id:
            made=shot_id
            await shot(shot_id)
        if "repeat" in flags and f.id=="repair" and last==1 and f.timer>2.146 and not again:
            again=true
            check(shots==3,"worked once")
            var at=f.timer
            if "pad" in flags:h.gamepad(JOY_BUTTON_X,true)
            elif "touch" in flags:h.invoke("listen_again")
            else:h.press(KEY_R)
            check(f.reading_start==at and f.timer==at and f.spoken_time==.0,"speech restarts, animation continues")
            check(f.visible_chars()==f.line.length(),"translated line stays")
            check(book.trades==0,"no charge on replay")
            await shot("repeat")
            await wait_for(.813)
            check(f.spoken_time>.76 and op.count==3,"has resumed without reworking")
            if "cut" in flags:
                h.press(KEY_ESCAPE)
                break
        if f.readout and f.timer>.18 and f.id=="dock" and f.number==1 and "reveal" in flags and not f.revealed:
            f.advance()
            check(f.visible_chars()==f.line.length() and tao.voicing,"tap reveals without interrupting")
        await step_once()
    check(g.mode!="chat" and frames<limit,"dialogue ends")
    await wait_for(.433)

func sale():
    book.water=true
    book.gates=[0,2,0]
    book.milled=true
    book.picked=[true,true,true]
    book.shaken=7
    book.fruit_bits=63
    for i in 4:check(book.add(book.PIE if i<2-debt else book.ROLL),"make bread")
    check(book.pack() and book.bake(3) and book.set_out(),"market")
    while book.phase==book.OPEN:
        for j in book.remaining_slots():
            if book.tray[j]==book.order():
                check(book.sell(j)>0,"sale")
                break
    for j in debt:check(book.shell(j+5),"ceramic")
    g.sync()
    g.update_hour(true)
    g.hero.warp(g.land.at(3.031,32.714),.232)
    await wait_for(.66)
    g.quest.interact("dock")
    await watch()
    check(shots==3,"three hammer beats")
    check(book.tender==0 and book.trades==debt and book.repaired,"one transaction")
    check(x.vessel=="Copper","carrying the tongue")

func samples():
    # Check both alternate versions of the last instruction.
    var extra=[]
    var b=Game.Book.new()
    b.water=true
    extra.append(Tale.dock(b)[-1])
    b.milled=true
    b.fruit_bits=63
    b.picked=[true,true,true]
    extra.append(Tale.dock(b)[-1])
    b.delivered=true
    b.phase=b.CLOSED
    b.tender=8 if not debt else 10
    b.earned=2 if not debt else 0
    extra.append(Tale.dock(b)[1])
    if "cut" in flags:extra.append(Tale.dock(b)[2])
    f.start_chat("samples",extra,"tao")
    await watch()

func run():
    flags=OS.get_cmdline_user_args()
    prefix="radio"
    step=1./16.
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
        if opt.begins_with("debt="):debt=int(opt.substr(5))
    record="audio" in flags
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    f=g.film
    x=g.hero.body
    p=f.porch
    book=g.book
    sound=g.sound
    tao=g.crowd.where("tao")
    op=g.smith
    if record:
        g.ui.hide()
        root.disable_3d=true
    g.prefs.large="large" in flags
    g.prefs.touch="touch" in flags
    g.prefs.muted="muted" in flags
    g.apply_prefs()
    if "quiet" in flags:
        for i in 10:h.setting("dialogue",-1)
        check(g.prefs.dialogue==.0 and sound.fx_volume>.0 and not sound.muted,"quiet dialogue")
    g.panel("options")
    spend(.481)
    await shot("options")
    g.panel("")
    g.play()
    f.skip()
    g.hero.warp(g.land.at(3.12,33.01),.62)
    await wait_for(.86)
    g.quest.interact("dock")
    if "touch" in flags:h.invoke("setting@autoplay")
    elif "pad" in flags:h.gamepad(JOY_BUTTON_Y,true)
    else:h.press(KEY_T)
    check(g.prefs.autoplay,"auto is opt-in")
    if not g.prefs.autoplay:
        quit(1)
        return
    await watch()
    check(book.delivered and not x.desired_load,"hand-off")
    await sale()
    if "main" not in flags:await samples()
    sound.music("evening")
    await wait_for(1.46)
    book.home=true
    f.start_chat("return",Tale.RETURN.slice(0,4)+Tale.LAST_SUMMER,"lan")
    await watch()
    check(cast.size()==(11 if "main" in flags else 14),"all takes "+str(cast))
    await wait_for(.416)
    check(sound.readings.key=="" and sound.readings.duck>.893,"music restored")
    print("Dialogue ",calls," checks, ",bad," failed")
    sound.stop_all()
    await create_timer(.137).timeout
    quit(1 if bad else 0)
