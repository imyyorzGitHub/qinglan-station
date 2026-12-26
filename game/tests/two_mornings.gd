extends "res://tests/first_day.gd"
## One uninterrupted journey from the last ticket. Walk from the bike to
## the station, go on to run the shop, sleep, then deliver the second order.
const Day=preload("res://systems/day_pass.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const Pass=preload("res://systems/vouchers.gd")
const OLD=[1,0,1,2,0,1]
const NEW=[0,1,0,1,2,2]
var days=[]
var visits=[]

func start():
    args=OS.get_cmdline_user_args()
    dt=.076
    for arg in args:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
        elif arg.begins_with("fps="):dt=1./float(arg.substr(4))
        elif arg.begins_with("art="):pictures=arg.split("=")[1].split(",")
    var data=Day.record("raincheck")
    if "print" in args:
        data=Game.Book.parse_text(FileAccess.get_file_as_string("res://../build/"+prefix+"-raincheck.json"))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    book=g.book
    controls=g.hands
    q=g.quest
    g.saved=data
    g.prefs.reduced="reduced" in args
    g.play(true)
    spend(1.936)
    var cash=book.tender
    if not require(book.bags==23 and book.day==3 and book.vanes==0,"ticket at dawn"):return
    if not await ride(OLD,45):return
    if not await railway():return
    if not require(book.tender==cash and book.bags==23,"only tomorrow's order changed"):return
    if not await bakery():return
    if not require(book.bags==49 and book.tender==cash+days[0]+7,"seven more coins"):return
    controls.press(KEY_Y)
    spend(5.814)
    if not await ride(NEW,63):return
    check_save("six-colour pinwheel")
    require(book.tender==cash+days[0]+7 and g.saved.vanes==63 and g.saved.doorbells==63,"paid once")
    if failed:return
    print("PASS six colours, ",visits,", 23 + 26 bags, 5 + 7 commission, shop ",days[0],", cash ",book.tender,", ",checkpoints," saves")
    g.sound.stop_all()
    quit(0)

func ticket(name):
    if "print" not in args:return true
    g.save_game(false)
    var data=FileAccess.open("res://../build/"+prefix+"-"+name+".json",FileAccess.WRITE)
    if not require(data!=null,"save the arrival"):return false
    data.store_string(JSON.stringify(g.saved))
    data.close()
    print("Ticket ",name," ",book.day," ",book.tender," ",book.bags," ",book.vanes," ",g.hero.body.position)
    return true

func ride(picks,expected):
    var bike=g.milk
    var gold=book.tender
    if not require(bike.ready() and book.run_sheet==[picks,0,false],"fresh round"):return false
    var day=book.day
    for n in 4:
        var i=bike.focus
        if not require(i>=0 and i<6 and picks[i]!=0,"next patron"):return false
        controls.press(KEY_T)
        for tick in ceili(38./dt):
            if not bike.road.waiting:break
            g.advance(dt)
        spend(.526)
        if not require(bike.reachable()==i,"at address "+str(i)):return false
        controls.press(KEY_SPACE)
        spend(.714)
        if not Sheet.answered(book,i):
            controls.press(KEY_SPACE)
        spend(5.017)
        if not require(book.vanes&(1<<i) and (book.run_sheet[1]&(1<<i)),"wave back to "+str(i)):return false
        visits.append(i)
        await capture("reply%d-%d"%[day,i])
        check_save("morning "+str(day)+" at "+str(i))
    if not require(book.vanes==expected and not Sheet.open(book) and bike.focus==6 and book.tender==gold,"all letters"):return false
    if not require(bike.fan.colour==expected and bike.fan.posy.visible==(expected==63),"pinwheel matches the letters"):return false
    print("Morning ",day,", ",book.bags," bags, ",book.vanes," colour mask")
    controls.press(KEY_T)
    for tick in ceili(38./dt):
        if not bike.road.waiting:break
        g.advance(dt)
    spend(.648)
    if not require(bike.road.distance(6)<3.66,"rode home"):return false
    await capture("house"+str(day))
    if day==4:
        if not ticket("echo"):return false
        var name=g.chime.breeze
        var notes=name.notes
        var horn=name.answers
        controls.press(KEY_SPACE)
        spend(8.577)
        if not require(name.notes==notes+3 and name.answers==horn+1 and not bike.chorus.active,"paper butterflies ring for Mum"):return false
    controls.press(KEY_E)
    spend(3.616)
    return require(g.mode=="field" and not book.wheels[3],"parked by the bakery")

func railway():
    controls.press(KEY_M)
    spend(.727)
    controls.press(KEY_R)
    for tick in ceili(39./dt):
        g.advance(dt)
        if g.mode=="depot":break
    spend(2.23)
    if not require(g.mode=="depot" and g.tram.here==1,"reached station on foot"):return false
    controls.press(KEY_F)
    spend(2.212)
    var t=g.supper
    if not require(t.phase=="platform" and t.breeze.shown and t.breeze.mask==18,"two more voices"):return false
    controls.press(KEY_V)
    spend(2.771)
    await capture("letters")
    for key in [KEY_2,KEY_4,KEY_6,KEY_6,KEY_3,KEY_3]:
        controls.press(key)
        spend(.282)
    spend(1.719)
    if not require(t.summary.ok and t.summary.bags==26 and t.breeze.fold[4].rest==.0,"first best"):return false
    await capture("early")
    if not ticket("wingpost"):return false
    controls.press(KEY_F)
    spend(.332)
    controls.press(KEY_5)
    spend(.72)
    if not require(t.exchange.source==2 and t.exchange.target==4,"Gu to Tao"):return false
    controls.press(KEY_ENTER)
    spend(1.913)
    if not require(t.picks==NEW and t.breeze.fold[4].rest==1. and t.summary.bags==26 and t.summary.ok,"second best"):return false
    await capture("late")
    check_save("before boarding")
    controls.press(KEY_E)
    spend(7.71)
    if not require(t.phase=="ride" and not t.breeze.shown,"boarded the bread car"):return false
    var reserved=t.row.duplicate()
    for j in 4:
        controls.press(KEY_1+j)
        for n in ceili(14./dt):
            g.advance(dt)
            if t.given&(1<<reserved[j]) and not t.service.guest:break
        if not require(t.given&(1<<reserved[j]),"served "+str(j)):return false
        spend(1.143)
    for tick in ceili(30./dt):
        if t.phase=="portrait":break
        g.advance(dt)
    if not require(t.phase=="portrait" and Pass.ordered(book)==26 and Pass.credit(book)==7,"23 and 26 carry over"):return false
    spend(1.126)
    await capture("party")
    check_save("dinner over")
    controls.press(KEY_E)
    spend(15.921)
    return require(g.mode=="field" and book.phase==book.WAIT and book.breakfast==[3,NEW] and book.run_sheet[0]==OLD,"two separate orders")

func bakery():
    var gold=book.tender
    day_limit=4
    for n in 42:
        if failed:return false
        if book.day==4:break
        await run_leg()
        if failed:return false
        if g.modal=="finish":
            g.back()
            spend(.641)
        if g.modal=="sleep":
            if not require(book.home and book.phase==book.CLOSED,"bedtime"):return false
            days.append(book.tender-gold)
            controls.press(KEY_ENTER)
            spend(6.581)
    return require(book.day==4 and days.size()==1 and days[0]>0,"morning after baking")
