extends SceneTree
## Load the real title and walk the last few metres to every stop.
## The shell and the photo wall are seeded in *separate* temporary slots.
const Game=preload("res://main.gd")
const Book=Game.Book
const Pass=preload("res://systems/day_pass.gd")
const Travel=["field","prep","counter","stroll","station","fountain","patio","supper","lantern","prep","field","chat","fountain","field","prep","cycle","supper","cycle"]
var g
var opt
var h
var b
var path
var art
var prefix="trips/visit"
var onward=0
var only=-1
var failed=false
var checks=0
var dt=1./15.
func _initialize():call_deferred("run")
func check(ok,note):
    checks+=1
    if not ok:
        if not failed:
            print("FAIL ",note," mode=",g.mode,"/",g.modal," pos=",g.hero.body.position," auto=",g.quest.auto_tag," toast=",g.toast)
            quit(1)
        failed=true
    return ok
func spend(seconds):
    for j in ceili(seconds/dt):g.advance(dt)
func retire():
    g.sound.stop_all()
    await process_frame
    g.queue_free()
    await process_frame
    await process_frame
func snap(name1,j=-1):
    if not art:return
    if j>=0:g.ui.hide()
    for i in 2:await process_frame
    await RenderingServer.frame_post_draw
    var picture=root.get_texture().get_image()
    if j>=0 and "cards" in opt:
        if not check(absf(float(picture.get_width())/picture.get_height()-16./9.)<.001,"16:9 images"):return
        picture.resize(912,513,Image.INTERPOLATE_LANCZOS)
        check(picture.save_jpg(Pass.IMAGES+Pass.ALL[j]+".jpg",.949)==OK,"write photo")
    else:check(picture.save_png("res://../build/"+prefix+"-"+name1+".png")==OK,"screen")
    if j>=0:g.ui.show()
func visit(i):
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    b=g.book
    h=g.hands
    if "large" in opt:g.prefs.large=true
    if "touch" in opt:g.touch=true
    if "reduced" in opt:g.prefs.reduced=true
    if "pad" in opt:h.pad=true
    # Never exercise the player's own slot. Reading from the browser
    # mirror is disabled by test_mode during boot.
    path="user://itinerary-"+str(OS.get_process_id())+"-"+str(i)
    g.slot=path+".json"
    g.prints.path=path+"-photo-"
    g.prints.disk=true
    g.test_mode=false
    var original=Book.new()
    original.introduced=true
    original.sequence=13001+i
    if not check(original.save(g.slot),"sentinel"):return
    var image=Image.create(16,16,false,Image.FORMAT_RGB8)
    image.fill(Color.SEA_GREEN)
    if not check(g.prints.store_file(0,{"day":11,"place":"麦粒","image":image}),"photo"):return
    var note=FileAccess.get_file_as_bytes(g.slot)
    var pin=FileAccess.get_file_as_bytes(g.prints.file_name(0))
    if i>0:g.saved=Book.read_data(g.slot)
    spend(1.167)
    if i<2 or only>=0:await snap("title"+str(i))
    var voucher="tickets" in opt
    if voucher:
        var guest=Pass.record(Pass.ALL[i])
        if not check(Pass.match_visit(guest)==i,"our ticket"):return
        var copied=guest.duplicate(true)
        copied.sequence+=1
        if not check(Pass.match_visit(copied)<0,"not this ticket"):return
        h.press(KEY_J)
        g.passage.check(guest)
        if not check(g.passage.invitation==i and not g.passage.pending.is_empty(),"inspected ticket"):return
    elif "pad" in opt:
        h.gamepad(JOY_BUTTON_Y,true)
        h.gamepad(JOY_BUTTON_Y,false)
        if i>=Pass.PER_PAGE:
            h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
            h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,false)
        for j in i%Pass.PER_PAGE:h.gamepad(JOY_BUTTON_DPAD_DOWN,true)
    else:
        h.press(KEY_T)
        if i>=Pass.PER_PAGE:h.press(KEY_V)
        h.press(KEY_1+i%Pass.PER_PAGE)
    spend(.48)
    if not voucher and not check(g.modal==Pass.BOARD and g.trips.pick==i,"timetable "+str(i)):return
    await snap("table"+str(i))
    if "pad" in opt:
        h.gamepad(JOY_BUTTON_A,true)
        h.gamepad(JOY_BUTTON_A,false)
    else:h.press(KEY_E)
    if not check(g.trips.live==i and not g.prints.disk and not g.modal,"boarded"):return
    for step in ceili(20./dt):
        g.advance(dt)
        if g.mode==Travel[i] and not g.hero.moving_to:break
    if not check(g.mode==Travel[i],"get to "+Pass.ALL[i]):return
    spend([1.43,2.21,1.38,1.99,1.34,2.29,2.88,2.18,2.73,2.58,2.32,1.28,1.133,3.276,2.345,.881,1.72,1.31][i])
    print("Stop ",i+1," ",Pass.ALL[i]," ",g.mode," ",b.day," ",b.tray," ",g.hero.body.position," ",g.toast)
    await snap("arrive"+str(i))
    match i:
        0:
            h.keys[KEY_SPACE]=true
            h.press(KEY_SPACE)
            spend(1.56)
            if not check(not g.hero.grounded and g.hero.skyhook.spread>.86,"updraft"):return
        1:
            if not check(b.tray==[0,0,0] and b.dough()==1,"three pies"):return
        2:
            if not check(b.phase==b.OPEN and b.sold.is_empty(),"street"):return
            for j in ceili(8./dt):
                if g.crowd.can_serve() and not g.galley.sash.active:break
                spend(dt)
            spend(.146)
            for x in b.remaining_slots():
                if b.tray[x]==b.order():
                    h.press(KEY_1+b.tray.size()-1-x)
                    break
            spend(1.788)
            if not check(b.sold.size()==1 and g.taste.active,"meet the postman"):return
        3:
            if not check(g.homeward.active and b.home,"link arms"):return
        4:
            if not check(g.loft.active and b.indoors,"railway"):return
        5:check(b.cellar.is_empty() and g.fizz.attached(),"sea soda")
        6:check(g.patio.active and b.day==2,"lunch")
        7:check(b.wind_car and b.day==2 and b.breakfast.is_empty(),"tram")
        8:check(g.lantern.phase!="","whale")
        9:check(b.ready() and b.tray.is_empty(),"empty tray")
        10:
            check(b.tender==8 and b.short_by()==2,"short of copper")
            h.press(KEY_T)
            for j in ceili(12./dt):
                if not g.hero.moving_to:break
                g.advance(dt)
            spend(.476)
            check(b.earned==1,"one shell")
        11:check(b.tender==10 and g.film.id=="repair","talk to Tao")
        12:
            var s=g.fizz
            if not check(b.cellar.size()==3 and s.pollen.stage=="talk" and s.route==2,"at the cart"):return
            h.press(KEY_F)
            spend(1.51)
            if not check(s.pollen.stage=="mix" and not b.flowerboat,"to the float"):return
        13:
            if not check(b.tender==9 and b.flour_dab==1 and g.quest.current=="say_pu","the first customer came back"):return
            var f=g.film
            h.press(KEY_E)
            if not check(g.mode=="chat" and f.palms.active,"the shop mark"):return
            for step in [2.01,1.79,1.21]:
                spend(step)
                h.press(KEY_E)
            for j in ceili(1.8/dt):
                g.advance(dt)
                if f.palms.stamped:break
            if not check(f.palms.stamped and f.palms.miss<.002 and f.palms.DUST in b.tutorial,"the high five"):return
        14:
            var tally=g.craft.tally
            if not check(b.day==5 and b.projected()==14 and tally.rate.difference==2 and tally.mask==tally.WHOLE,"solstice"):return
            if not check(tally.split_sun(6) and tally.split_sun(9),"blue halves"):return
        15:
            var bike=g.milk
            if not check(bike.ready() and b.vanes==0 and b.doorbells==0 and b.bags==23 and b.tender==5,"loaded bicycle"):return
            h.press(KEY_T)
            for j in ceili(17./dt):
                g.advance(dt)
                if not bike.road.waiting:break
            if not check(bike.reachable()==5,"blue house"):return
            spend(.801)
            h.press(KEY_SPACE)
            spend(.567)
            await snap("paper")
            h.press(KEY_SPACE)
            spend(3.386)
            if not check(b.vanes==32 and b.doorbells==32 and b.tender==5 and bike.fan.colour==32,"second bell"):return
        16:
            var trip=g.supper
            if not check(trip.picks==[0,1,2,1,0,2] and trip.summary.bags==26 and trip.breeze.shown,"two empty leaves"):return
            h.press(KEY_V)
            spend(3.195)
            if not check(trip.breeze.out and trip.breeze.fold[1].rest==1. and trip.breeze.fold[4].rest==.0,"one moth waits"):return
        17:
            var song=g.milk.chorus
            if not check(song.invited(g.milk) and b.bags==49 and b.vanes==63,"at the shop with six colours"):return
            h.press(KEY_SPACE)
            spend(3.179)
            if not check(song.active and g.chime.breeze.notes==1,"first answer"):return
    if failed:return
    await snap("photo"+str(i),i)
    if i==16:
        var trip=g.supper
        for k in [KEY_RIGHT,KEY_RIGHT,KEY_F,KEY_5,KEY_ENTER]:
            h.press(k)
            spend(.272)
        spend(1.797)
        if not check(trip.picks==[0,1,0,1,2,2] and trip.summary.bags==26 and trip.breeze.fold[4].rest==1.,"both have a slip"):return
    if i==17:
        spend(5.26)
        if not check(g.chime.breeze.notes==3 and g.chime.breeze.answers==1,"ship answered"):return
    if i==14:
        h.press(KEY_F)
        spend(.482)
        h.press(KEY_ENTER)
        spend(1.057)
        if not check(b.tray==[0,0,0] and b.projected()==15 and not g.craft.tally.rate.gap(),"summer fare"):return
    if i==13:
        spend(2.72)
        h.press(KEY_E)
        spend(1.56)
        h.press(KEY_E)
        spend(.434)
        if not check(g.mode=="field" and b.short_by()==1 and b.contract()=="shell","one missing copper"):return
    if i==0:
        h.keys.clear()
        spend(5.4)
    g.save_game(true)
    if not check(not g.saved_now and g.saved.day==b.day and g.saved.sequence==b.sequence,"memory only"):return
    image.fill(Color.PEACH_PUFF)
    g.prints.offer(image)
    if not check(g.prints.selection==0 and g.prints.records[0]==null,"guest wall"):return
    g.prints.mount()
    if not check(g.prints.records[0].day==b.day,"kept for this visit"):return
    spend(.171)
    if art and "touch" in opt and "guestpause" in g.ui.available():
        var target=Vector2.ZERO
        for hit in g.ui.hits:
            if hit[1]=="guestpause":target=hit[0].get_center()
        var event=InputEventScreenTouch.new()
        event.position=target
        event.pressed=true
        h.read(event)
        event.pressed=false
        h.read(event)
    else:h.press(KEY_F2)
    if not check(g.modal=="pause","pause"):return
    if i==1 or only>=0:await snap("pause"+str(i))
    h.press(KEY_J)
    if not check(g.modal==g.passage.PANEL and g.passage.before.day==b.day and g.passage.before.tray==b.tray,"return ticket"):return
    if not check(not Book.parse_text(JSON.stringify(g.passage.before)).is_empty(),"valid ticket"):return
    h.press(KEY_ESCAPE)
    h.invoke("daypass")
    if not check(g.modal==Pass.BOARD and g.trips.pick==i,"reboard"):return
    h.press(KEY_DOWN)
    if not check(g.trips.pick==i-i%Pass.PER_PAGE+(i+1)%Pass.PER_PAGE,"next stop"):return
    h.press(KEY_ESCAPE)
    check(g.modal=="pause","change mind")
    h.press(KEY_ESCAPE)
    if not check(g.modal=="" and g.trips.live==i,"back to visit"):return
    g._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
    if not check(FileAccess.get_file_as_bytes(g.prints.file_name(0))==pin,"persisted photos intact"):return
    if not check(FileAccess.get_file_as_bytes(g.slot)==note and not FileAccess.file_exists(g.slot+".prev"),"host untouched"):return
    await retire()
func run():
    opt=OS.get_cmdline_user_args()
    art=DisplayServer.get_name()!="headless"
    for tag in opt:
        if tag.begins_with("prefix="):prefix=tag.substr(7)
        elif tag.begins_with("from="):onward=int(tag.substr(5))-1
        elif tag.begins_with("stop="):only=int(tag.substr(5))-1
        elif tag.begins_with("fps="):dt=1./float(tag.substr(4))
    for i in Pass.ALL.size():
        if i<onward or (only>=0 and only!=i):continue
        if "special" in opt and i<9 and i!=2:continue
        await visit(i)
        if failed:return
    print("PASS timetable ",checks," checks, ",opt)
    quit()
