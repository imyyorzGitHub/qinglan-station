extends "res://tests/borrowed.gd"
## A shutter held open over a running game must never put the game
## interface in the picture or confuse this trip with another one.
var destinations=[]
var chosen=""
var expected=-1
func pad_button(id):
    h.gamepad(id,true)
    h.gamepad(id,false)
func use_button(name,press,controller):
    if "pad" in flags:pad_button(controller)
    elif "touch" in flags or "mouse" in flags:select(name)
    else:h.press(press)

func readback(custom_photo):
    var extra={}
    var b=Codec.read_local(f.file,extra)
    expect(extra.get("photo",false)==custom_photo and extra.get("view",-1)==f.index,"photo flag and negative number")
    expect(b and not "ticket_view" in b and not "ticket_photo" in b and not "ticket_motif" in b,"ticket metadata not stored")
    expect(extra.get("motif",-1)==(expected if custom_photo else -1),"right vignette")
    expect(b.day==travel.day and b.tender==travel.tender and b.bags==travel.bags,"round trip")
    var recovery=Book.parse_text(JSON.stringify(f.before))
    expect(b==recovery and b.tutorial==f.before.tutorial,"same complete ledger as a local JSON save")
    if b.wheels:
        var delta=.0
        for j in 3:delta=maxf(delta,absf(f.before.wheels[j]-b.wheels[j]))
        print("DISK ",delta," ",f.before.wheels," ",b.wheels)
        expect(delta<.000000001 and b.wheels[3]==f.before.wheels[3],"sub-micrometre precision")
    if custom_photo:chosen=f.file
    print("ISSUED ",custom_photo," ",f.file)
    destinations.append(f.file)

func expose():
    if not shown:
        var proof=Codec.issue(portrait.save_png_to_buffer(),f.before,f.index,true)
        var meta={}
        var record=Codec.read_ticket(proof,meta)
        expect(meta.get("photo",false) and not "ticket_photo" in record and record.tender==travel.tender,"metadata")
        return
    var mode=g.mode
    var took=g.elapsed
    var pos=g.lens.cam.global_transform
    # A re-press or an attempt to print before development cannot issue
    # the previous face. A turn of the station wheel cancels this shot.
    h.press(KEY_C)
    h.press(KEY_C)
    h.press(KEY_P)
    expect(f.photo.winding and not f.photo.showing and not f.file,"winding")
    h.press(KEY_RIGHT)
    await capture("standard")
    expect(not f.photo.winding and not f.photo.slide and not f.file,"cancel shot")
    use_button("passage@shot",KEY_C,JOY_BUTTON_X)
    await capture("preparing")
    wait(.751)
    expect(f.photo.showing and f.photo.slide and not f.photo.winding and not f.error,"live camera")
    if errors:return
    expect(g.mode==mode and is_equal_approx(g.elapsed,took) and g.lens.cam.global_transform==pos,"world remains paused")
    var old=f.photo.slide
    expect(maxi(old.get_width(),old.get_height())==1600 and old.get_image().get_format()==Image.FORMAT_RGB8,"negative")
    if "out" in flags:old.get_image().save_png("res://../build/"+key+"-photo.png")
    await capture("cover")
    if "break" in flags:
        h.press(KEY_R)
        wait(.164)
        h.press(KEY_R)
        wait(.621)
        expect(f.leaf.angle==.0 and not f.leaf.letter and f.photo.slide==old,"interrupted turn")
    await look_back()
    use_button("passage@issue",KEY_P,JOY_BUTTON_Y)
    wait(.31)
    if not f.file or f.error:expect(false,"printed cover");return
    readback(true)
    var previous=f.file
    h.press(KEY_P)
    expect(f.file==previous,"no duplicate")
    h.press(KEY_LEFT)
    wait(.548)
    expect(not f.photo.showing and f.photo.slide==old and f.printer.own=="" and not f.leaf.letter,"keep negative")
    await capture("stock")
    h.press(KEY_P)
    wait(.248)
    expect(f.file!=previous,"postcard")
    readback(false)
    h.press(KEY_C)
    wait(.791)
    expect(f.photo.showing and f.photo.slide==old,"use photograph again")
    # Returning before a new shutter closes must not set up a future ticket.
    g.back()
    h.press(KEY_J)
    h.press(KEY_C)
    g.back()
    h.press(KEY_J)
    await capture("clear")
    expect(not f.photo.showing and not f.photo.winding and not f.photo.slide,"no late callback")
    expect(not g.get_node_or_null("Shutter"),"viewport released")

func look_back():
    use_button("passage@over",KEY_R,JOY_BUTTON_RIGHT_STICK)
    expect(f.leaf.letter and is_instance_valid(f.leaf.reverse),"the other side")
    if errors:return
    var press=f.leaf.reverse
    if "reduced" in flags:expect(f.leaf.angle==1.,"reduced turn")
    wait(.135)
    await capture("quarter")
    wait(.196)
    await capture("spine")
    wait(.041)
    await capture("three")
    wait(.494)
    expect(f.leaf.angle==1. and f.leaf.letter and f.photo.showing and press.photo_back,"view note with photo")
    var label=press.stub(f.before)
    if expected==5:expect(label.contains("第 1 船"),"order number")
    if expected==12:expect(label.contains("小蜜号"),"honeyboat")
    if expected==8:expect(label.contains("第 1 幕"),"scene number")
    expect(f.printer.stub(f.before)==label,"same stub front and back")
    if shown:
        await capture("letter")
        expect(press.postal_mark and is_instance_valid(press.postal_mark) and press.drawn,"stamp")
    # Printing from here must still use the original, unaltered front.

func camera_roll():
    expect(g.modal=="" and g.book.introduced,"in town")
    if shown:
        g.picture(true)
        for i in 5:
            await process_frame
            if g.modal=="printing":break
    else:g.prints.offer(portrait)
    wait(.81)
    expect(g.modal=="printing","choose frame")
    var current=g.prints.pending_texture
    var card=g.prints.pending.duplicate()
    g.prints.choose(1)
    await capture("frames")
    use_button("ticketcase",KEY_J,JOY_BUTTON_Y)
    wait(.93)
    expect(g.modal=="passage" and g.parent_menu=="printing" and f.photo.showing and f.photo.slide==current,"send print")
    expect(f.printer.own==card.place,"caption")
    await capture("pinned")
    if not shown:await look_back()
    if shown:
        h.press(KEY_P)
        wait(.651)
        expect(not f.error and f.file!="","printed")
        if errors:return
        readback(true)
    h.press(KEY_C)
    expect(not f.photo.showing and f.printable(),"replace cover")
    h.press(KEY_C)
    expect(f.photo.showing and f.photo.slide==current,"negative preserved")
    g.back()
    wait(.754)
    expect(g.modal=="printing" and g.prints.pending_texture==current and g.prints.selection==1 and f.photo.slide==null,"return to print")
    await capture("returned")
    h.press(KEY_E)
    wait(.731)
    expect(not g.prints.pending and g.modal=="" and g.prints.records[1] and g.prints.copies[1]==current,"mounted")
    compare()

func tour():
    await title()
    g.prefs.reduced="reduced" in flags
    setup_files()
    f.dropped(PackedStringArray([desk]))
    wait(.714)
    expect(not f.photo.possible(f) and f.can_borrow(),"import")
    h.press(KEY_C)
    expect(not f.photo.slide and not f.photo.winding,"no shutter at title")
    h.press(KEY_V)
    wait(1.817)
    expect(g.book.day==travel.day and g.trips.live==Day.ALL.size() and not g.prints.disk,"borrow")
    if errors:return
    if "pier" in flags or "flowerboat" in flags:
        expected=5 if "pier" in flags else 12
        g.fizz.begin(expected==12)
        wait(2.13)
        expect(g.mode=="fountain" and g.fizz.pollen.active==(expected==12),"choosing drinks")
    if "theatre" in flags:
        expected=8
        g.lantern.begin()
        wait(2.35)
        expect(g.mode=="lantern","at the theatre")
    for each in 4:
        if ("view"+str(each)) in flags:
            for turn in each:h.press(KEY_V)
            wait(2.827)
    h.press(KEY_F2)
    wait(.673)
    h.press(KEY_J)
    wait(.68)
    expect(f.printable() and f.photo.possible(f) and not f.photo.showing,"plain first")
    expect(f.photo.motif==expected and f.printer.vignette==expected,"context on ticket")
    await capture("original")
    await expose()
    if errors:return
    h.press(KEY_ESCAPE)
    expect(g.modal=="pause" and not f.photo.slide,"cleared")
    h.press(KEY_F2)
    wait(.531)
    await camera_roll()
    if errors:return
    await stop()
    await title()
    compare()
    h.press(KEY_J)
    wait(.871)
    if shown:f.read_file(chosen)
    else:f.check(travel,false,{"photo":true,"motif":expected})
    wait(.853)
    expect(f.can_borrow() and f.photo.received and f.printer.received and not f.photo.slide,"re-render from ledger only")
    expect(f.photo.motif==expected and f.printer.vignette==expected,"vignette on re-entry")
    h.press(KEY_R)
    expect(f.can_borrow() and not f.leaf.letter and f.photo.received,"cannot bypass incoming ledger")
    await capture("confirm")
    g.back()
    expect(not f.photo.received and f.photo.motif==-1 and f.printer.vignette==-1,"clear notice")
    g.back()
    compare()
    print("COVER ",destinations)
