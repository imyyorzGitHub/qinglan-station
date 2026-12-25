extends "res://tests/curios.gd"
## Print a picture to the local frames, cancel a replacement and revisit
## the room. The save dictionary must never carry screenshots or paths.
var prints
var directory=""
var tap_id=2
func snap_pin():
    if headless:
        var stamp=Image.new()
        stamp.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/textures/ochre.png"))
        prints.offer(stamp)
    else:
        if g.touch:h.invoke("hang")
        elif h.pad:h.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
        else:h.press(KEY_Q)
        await process_frame
        await RenderingServer.frame_post_draw
        await process_frame
    step(.429)
    check(g.modal=="printing" and prints.pending and g.ui.visible,"picture snagged")
    if not headless:
        await process_frame
        await RenderingServer.frame_post_draw
        check("attach" in g.ui.available(),"mount button present")
func move_to_wall():
    if "touch" in flags:h.invoke("attic@album")
    else:h.press(KEY_Q)
    for j in 120:
        step(.081)
        if g.mode=="album":break
    check(g.mode=="album" and a.active,"walk to album")
    step(1.47)
func disk():
    prints=g.prints
    prints.path=directory
    prints.disk=true
    prints.ready=false
    prints.load_photos()
    for j in prints.frames.size():prints.sync_photo(j)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="develop"
    for f in flags:
        if f.begins_with("prefix="):prefix=f.substr(7)
    headless=DisplayServer.get_name()=="headless"
    directory="user://test-"+str(Time.get_ticks_usec())+"-"
    await enter({})
    if "pad" in flags:h.pad=true
    disk()
    check(prints.records==[null,null,null],"no existing photos")
    step(2.74)
    await snap("room")
    move_to_wall()
    await snap("flowers")
    g.back()
    step(.5)
    a.leave()
    step(1.33)
    for i in 3:
        var pt=[Vector3(-3.28,-.328,3.911),Vector3(9.18,-.37,12.85),Vector3(1.427,-2.923,31.14)][i]
        g.hero.warp(g.nav.snap(pt),[.043,.481,3.591][i])
        g.lens.snap_angle(.0,.1,3.)
        h.press(KEY_P)
        h.press(KEY_1+[1,3,2][i])
        step(3.51)
        await snap_pin()
        check(prints.selection==i,"filling in order")
        if i==1: await snap("pick")
        if i==2:
            h.press(KEY_1)
            check(prints.selection==0,"replace selected by number")
            h.press(KEY_ESCAPE)
            check(g.modal=="" and prints.pending==null and prints.records[0].place=="风铃面包房","never silently overwrite")
            await snap_pin()
        if h.pad:h.gamepad(JOY_BUTTON_A,true)
        elif "touch" in flags:h.invoke("attach")
        else:h.press(KEY_ENTER)
        step(.3)
        if not check(g.modal=="" and prints.records[i]!=null and prints.copies[i]!=null and prints.pending==null,"saved on disk"):
            printerr(prints.latest_error)
            quit(1)
            return
        check(FileAccess.file_exists(prints.file_name(i)),"frame file")
        if h.pad:h.gamepad(JOY_BUTTON_A,false)
        g.back()
        step(.531)
    g.hero.warp(g.land.at(-2.06,.47),.782)
    h.press(KEY_P)
    h.press(KEY_4)
    step(3.367)
    await snap_pin()
    h.press(KEY_2)
    var expected=prints.pending.place
    var other=prints.records[2].image
    check(expected=="风铃面包房","off-camera flowers do not rename a bakery portrait")
    await snap("replace")
    h.press(KEY_ENTER)
    step(.6)
    check(prints.records[1].place==expected and prints.records[2].image==other and prints.selection==1,"replace one")
    g.back()
    step(.52)
    var book=JSON.parse_string(JSON.stringify(g.saved))
    check(JSON.stringify(book).length()<30000 and "wbp" not in JSON.stringify(book),"keeps save small")
    g.hero.warp(g.land.at(-4.514,-.37),.4)
    step(.48)
    g.quest.interact("home")
    step(1.39)
    check(a.active and prints.frames.all(func(page):return page.visible),"frames upstairs")
    await snap("hung")
    g.save_game(false)
    var old=g.saved
    await enter(old)
    disk()
    check(a.active and prints.copies.all(func(item):return item!=null),"reloaded")
    move_to_wall()
    h.press(KEY_3)
    await snap("allthree")
    if g.touch:prints.touch(g.lens.cam.unproject_position(prints.frames[2].global_position))
    else:h.press(KEY_E)
    step(1.)
    check(prints.close and prints.selection==2,"look closely")
    await snap("coast")
    h.press(KEY_LEFT)
    step(.692)
    check(prints.close and prints.selection==1,"slide left")
    await snap("second")
    h.press(KEY_ESCAPE)
    check(g.mode=="album" and not prints.close,"step back")
    step(.613)
    h.press(KEY_ESCAPE)
    check(g.mode=="loft","return")
    step(.67)
    print("Prints ",count," checks, ",errors," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(errors>0))
