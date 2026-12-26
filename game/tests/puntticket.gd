extends "res://tests/waybills.gd"
## Continue walking from the picture show. Issue the three real receipts
## at the cart, so the extra invitation carries earned credit as usual.
func start():
    args=OS.get_cmdline_user_args()
    prefix="trips/ride"
    var earlier=FileAccess.get_file_as_string("res://../build/"+prefix+"-whale.json")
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
    spend(.81)
    g.saved=Game.Book.parse_text(earlier)
    if not require(g.saved and g.saved.day==2 and not g.saved.cellar,"expected the show ticket"):return
    g.play(true)
    spend(.75)
    controls.press(KEY_Z)
    go()
    var s=g.fizz
    for i in 3:
        if not require(g.mode=="fountain" and s.phase=="hello" and s.route==i,"talk to customer"):return
        for key in [KEY_E,KEY_B,KEY_F,KEY_R,KEY_E,KEY_E]:
            controls.press(key)
            spend(.298)
        spend(7.52)
        if not require(s.phase=="served" and book.cellar.size()==i+1 and s.bill()==s.Model.solve(i).upper,"third customer"):return
        if i<2:
            controls.press(KEY_E)
            spend(1.524)
    controls.press(KEY_ESCAPE)
    spend(.881)
    if not require(g.mode=="field" and not book.flowerboat,"step away from the cart"):return
    note("punt")
    if failed:return
    print("PASS invitation via the soda cart")
    g.sound.stop_all()
    await process_frame
    quit()
