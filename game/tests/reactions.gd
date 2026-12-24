extends "res://tests/porch.gd"
## Stop on the same spoken beat at high and low frame rates. Advance
## early, too, to ensure we hand props over just once on a cut.
const Tale=preload("res://systems/tale.gd")
func observe(label,at):
    if at>f.timer:spend(at-f.timer)
    await shot(label)
    check(x.tick_speech.is_finite() and x.eye_lid>=.0 and x.eye_lid<=1.,"healthy motion")
func read_out(dialogue):
    var rapid="rapid" in flags
    for i in dialogue.size():
        check(f.number==i and f.line==dialogue[i][1],"sequence")
        var mouth=g.crowd.where(dialogue[i][0])
        check(mouth.voicing and mouth.talk,"speaker")
        var span=f.phrase.length
        var cue=f.id+str(i)
        if not rapid:
            await observe(cue,.557)
            if cue=="intro2":
                await observe("missing",1.318)
                check(x.worry>.79,"worried")
                await observe("still",3.46)
            elif cue=="intro3":await observe("encourage",1.47)
            elif cue=="dock2":await observe("cost",1.62)
            elif cue=="dock3":
                check(x.thoughtful>.79,"thinking")
                await observe("rising",.86)
                await observe("cheer",1.284)
                await observe("business",2.171)
            elif cue=="return3":await observe("mother",1.7)
            spend(maxf(span+.19-f.timer,.316))
            # Tao is still taking a bite when the first line ends.
            var tasting=mouth.gesture=="taste" and cue=="dock0"
            check(not mouth.voicing and not mouth.talk,"breath after phrase "+cue)
            if tasting:spend(.53)
            check(mouth.jaw<.144,"lips settle after "+cue+" "+str(mouth.jaw))
        else:
            spend(.13)
        f.advance(true)
    check(not x.voicing and not x.talk,"end")
func run():
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="): prefix=opt.substr(7)
        if opt.begins_with("fps="): step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    x=g.hero.body
    f=g.film
    p=f.porch
    if "reduced" in flags:g.prefs.reduced=true
    spend(.661)
    h.press(KEY_ENTER)
    spend(1.537)
    h.press(KEY_E)
    while p.active:spend(step)
    await read_out(Tale.OPENING)
    check(g.book.introduced,"got bread")
    spend(.517)
    var dock=Tale.dock(g.book)
    f.start_chat("dock",dock,"tao")
    await read_out(dock)
    spend(.52)
    check(g.book.delivered,"handed bread over")
    g.book.home=true
    f.start_chat("return",Tale.RETURN,"lan")
    await read_out(Tale.RETURN)
    print("Spoken cues: ",calls," checks, ",bad," failed")
    g.sound.stop_all()
    await process_frame
    quit(1 if bad else 0)
