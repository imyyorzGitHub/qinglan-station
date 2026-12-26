extends SceneTree
## Host two independent playthroughs, the version in hand and the one
## on the desk. A reboot must preserve the passenger's choice, even if
## the file they bring from another device has an older sequence.
const Game=preload("res://main.gd")
const Codec=preload("res://systems/ticket_png.gd")
const Book=preload("res://systems/bakery.gd")
var file="user://ticket-check-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
var flags=[]
var g
var f
var h
var key
var total=0
var errors=0
var shown=false
var path=""
var travel={}
func _initialize():
    call_deferred("run")
func expect(value,why):
    total+=1
    if value:return
    print("FAIL ",why," ",g.mode," / ",g.modal,"  ",f.text)
    errors+=1
func wait(t):
    var frames=ceili(t*19.)
    for i in frames:g.advance(t/frames)
func start():
    g=Game.new()
    g.no_input=true
    g.benchmark=true
    g.slot=file
    root.add_child(g)
    await g.booted
    await process_frame
    g.prefs.large="large" in flags
    g.touch="touch" in flags
    h=g.hands
    h.pad="pad" in flags
    f=g.passage
    f.drop_root=OS.get_user_data_dir()
    wait(1.54)
func stop():
    g.sound.stop_all()
    await create_timer(.239).timeout
    g.queue_free()
    await process_frame
    await process_frame
func capture(name):
    if not shown:return
    await process_frame
    await RenderingServer.frame_post_draw
    await process_frame
    await RenderingServer.frame_post_draw
    if "all" in flags or name in flags:
        root.get_texture().get_image().save_png("res://../build/"+key+"-"+name+".png")
func select(id):
    if not shown:
        h.invoke(id)
        return
    var p=Vector2.ZERO
    for row in g.ui.hits:
        if row[1]==id:p=row[0].get_center()
    expect(g.ui.hit_at(p)==id,"hit "+id)
    for down in [true,false]:
        var event=InputEventScreenTouch.new() if g.touch else InputEventMouseButton.new()
        if g.touch:event.index=0
        else:event.button_index=MOUSE_BUTTON_LEFT
        event.pressed=down
        event.position=p
        h.read(event)
        wait(.053)
func bring():
    if path!="":f.dropped(PackedStringArray([path]))
    else:f.check(travel)
func run():
    flags=OS.get_cmdline_user_args()
    key="ticket"
    for arg in flags:
        if arg.begins_with("prefix="):key=arg.substr(7)
    shown=DisplayServer.get_name()!="headless"
    await start()
    await capture("title")
    select("ticketcase")
    wait(.47)
    expect(f.active and g.modal=="passage" and not f.printable(),"no ticket yet")
    await capture("empty")
    f.check({})
    wait(.11)
    expect(f.error and f.pending.is_empty() and not g.saved,"ordinary photo")
    await capture("bad")
    h.press(KEY_ESCAPE)
    expect(g.modal=="" and not f.active,"empty desk closed")
    g.play()
    g.film.skip()
    wait(.593)
    g.back()
    wait(.56)
    expect(g.modal=="pause" and g.saved.introduced,"pause")
    await capture("pause")
    select("ticketcase")
    wait(.56)
    expect(g.parent_menu=="pause" and f.printable(),"on the road")
    await capture("desk")
    select("passage@right")
    wait(.628)
    expect(f.index==1,"pond")
    await capture("pond")
    h.press(KEY_D)
    wait(.56)
    await capture("wind")
    travel=f.before.duplicate(true)
    if shown:
        select("passage@issue")
        wait(.34)
        path=f.file
        print("Printed ",path," bytes ",FileAccess.get_file_as_bytes(path).size())
        expect(not f.error and path!="" and FileAccess.file_exists(path),"printed")
        expect(Codec.read_local(path).get("sequence",-1)==travel.sequence,"retained")
        await capture("printed")
    h.press(KEY_ESCAPE)
    expect(g.modal=="pause","out to pause")
    h.press(KEY_ESCAPE)
    wait(.813)
    g.book.delivered=true
    g.book.gates=[0,1,1]
    g.hero.warp(g.town.landmarks.source,.3)
    g.save_game(false)
    expect(not g.saved_error,"have written")
    var prior=g.saved.duplicate(true)
    await stop()
    await start()
    expect(g.saved.delivered and g.saved.sequence==prior.sequence,"keep prior")
    h.press(KEY_J)
    bring()
    wait(.36)
    expect(f.pending and not f.pending.delivered and g.saved.delivered,"look first")
    if shown:expect(f.index==2,"landscape on the ticket")
    await capture("verify")
    select("passage@cancel")
    expect(g.modal=="passage" and not f.pending and g.saved.delivered,"cancel")
    expect(Book.read_data(file).sequence==prior.sequence and not f.last_record(),"no change to primary")
    h.press(KEY_ESCAPE)
    if path!="":bring()
    else:
        h.press(KEY_J)
        bring()
    wait(.592)
    await capture("verify2")
    select("passage@adopt")
    expect(g.mode=="field" and g.modal=="" and not g.book.delivered,"entered")
    expect(f.last_record().delivered and Book.read_data(file).sequence>prior.sequence,"kept")
    wait(1.27)
    await capture("here")
    await stop()
    await start()
    expect(not g.saved.delivered and f.last_record().delivered,"after restart")
    h.press(KEY_J)
    wait(.56)
    await capture("choices")
    select("passage@recall")
    wait(.59)
    expect(f.pending.delivered and f.recall,"read spare")
    await capture("recall")
    h.press(KEY_E)
    wait(1.52)
    expect(g.mode=="field" and g.book.delivered and g.book.gates==[0,1,1],"return to the stream")
    expect(g.hero.body.position.distance_to(g.town.landmarks.source)<.47,"right bank")
    expect(not f.last_record().delivered,"reversible")
    await capture("back")
    await stop()
    print("Return ticket ",total," checks ",errors," errors")
    quit(1 if errors else 0)
