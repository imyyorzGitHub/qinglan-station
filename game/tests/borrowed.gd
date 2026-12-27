extends "res://tests/return_trip.gd"
## Real file writes are enabled. The primary, its fallback and an existing
## picture must survive a differently dated ticket, play, printing and restart.
const Day=preload("res://systems/day_pass.gd")
var desk=""
var portrait
var evidence={}
var empty=false
func title():
    await start()
    g.prints.path=file+".prints."
    expect(not g.test_mode,"saving enabled")
func stored():
    return [file,file+".prev",file+".pending",f.spare(),f.spare()+".prev",g.prints.file_name(0),g.prints.file_name(1),g.prints.file_name(2)]
func seal():
    for p in stored():
        evidence[p]=FileAccess.get_file_as_bytes(p) if FileAccess.file_exists(p) else null
func compare():
    for p in stored():
        if evidence[p]==null:expect(not FileAccess.file_exists(p),"no write "+p.get_file())
        else:expect(FileAccess.get_file_as_bytes(p)==evidence[p],"same "+p.get_file())
func setup_files():
    portrait=Image.create(32,32,false,Image.FORMAT_RGB8)
    portrait.fill(Color.DARK_SEA_GREEN)
    if not empty:
        expect(f.store(Day.record("breeze"),false) and f.store(Day.record("oneleft"),false),"local")
        expect(f.store(Day.record("night"),true),"backup")
        g.saved=Book.read_data(file)
        expect(g.saved.tray.size()==3,"first loaf")
        g.latest_write=g.saved.sequence
        expect(g.prints.store_file(0,{"image":portrait,"day":7,"place":"码头"}),"wall")
    if desk=="":
        desk=file+".png"
        var guest=Day.record("echo" if not "indoor" in flags else "attic")
        if "pier" in flags:guest=Day.record("soda")
        if "theatre" in flags:guest=Day.record("whale")
        if "flowerboat" in flags:guest=Day.record("punt")
        guest.sequence+=139
        var data=Codec.issue(portrait.save_png_to_buffer(),guest,1)
        var out=FileAccess.open(desk,FileAccess.WRITE)
        out.store_buffer(data)
        out.close()
    travel=Codec.read_local(desk)
    seal()

func tour():
    await title()
    setup_files()
    expect(travel and Day.match_visit(travel)<0,"personal PNG")
    if errors:return
    h.press(KEY_J)
    f.check(Day.record("night"))
    wait(.62)
    h.press(KEY_V)
    expect(f.invitation>=0 and not f.can_borrow() and g.mode=="title","fixed invitation has its own action")
    f.back()
    if not empty:
        f.action("recall")
        wait(.58)
        f.action("borrow")
        expect(f.recall and not f.can_borrow() and g.mode=="title","backup untouched")
        f.back()
    f.back()
    if g.modal!="" or errors:return
    f.dropped(PackedStringArray([desk]))
    h.press(KEY_V)
    expect(f.can_borrow() and g.trips.live<0 and f.invitation==-1,"no accidental visit")
    wait(.781)
    compare()
    await capture("verify")
    if "pad" in flags:
        h.gamepad(JOY_BUTTON_X,true)
        h.gamepad(JOY_BUTTON_X,false)
    elif "touch" in flags:select("passage@borrow")
    elif "mouse" in flags:select("passage@borrow")
    else:h.press(KEY_V)
    if errors:return
    wait(1.381)
    var t=g.trips
    expect(g.mode!="title" and t.live==Day.ALL.size() and not f.active and not g.prints.disk and g.modal=="","guest")
    expect(g.book.day==travel.day and g.book.tender==travel.tender and g.book.bags==travel.bags,"actual balance")
    if travel.wheels and travel.wheels[3]:expect(g.mode=="cycle" and g.milk.ready(),"bicycle")
    if travel.indoors:expect(g.loft.active,"inside")
    print("BORROW ",g.mode," day ",g.book.day," bags ",g.book.bags," coins ",g.book.tender," ",g.book.run_sheet)
    await capture("guest")
    compare()
    if errors:return
    g.flag("borrow:test")
    g.save_game(false)
    h.press(KEY_F2)
    wait(.613)
    expect(g.modal=="pause","pause")
    await capture("menu")
    h.press(KEY_J)
    wait(.672)
    expect(f.printable() and "borrow:test" in f.before.tutorial,"can take home")
    if shown:
        h.press(KEY_P)
        wait(.478)
        expect(f.file!="" and "borrow:test" in Codec.read_local(f.file).get("tutorial",[]),"printed")
    g.back()
    h.invoke("daypass")
    wait(.638)
    expect(g.modal==Day.BOARD and t.pick==0,"visit an ordinary stop")
    h.press(KEY_V)
    h.press(KEY_9)
    expect(t.pick==17,"last normal stop")
    g.back()
    if g.modal!="":g.back()
    var image=portrait.duplicate()
    image.fill(Color.CORAL)
    g.prints.offer(image)
    g.prints.choose(0)
    g.prints.mount()
    expect(g.prints.records[0].day==travel.day,"temporary wall")
    g.save_game(false)
    compare()
    await stop()
    await title()
    expect((g.saved.is_empty() if empty else g.saved.tray.size()==3 and "borrow:test" not in g.saved.tutorial) and g.prints.disk and g.trips.live==-1,"after restart")
    compare()
    await capture("after")

func run():
    flags=OS.get_cmdline_user_args()
    key="borrow"
    for arg in flags:
        if arg.begins_with("prefix="):key=arg.substr(7)
        elif arg.begins_with("ticket="):desk=arg.substr(7)
    empty="empty" in flags
    shown=DisplayServer.get_name()!="headless"
    await tour()
    if is_instance_valid(g):await stop()
    print("BORROWED ",total," checks ",errors," errors")
    quit(1 if errors else 0)
