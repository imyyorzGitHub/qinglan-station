extends "res://tests/supper.gd"
## Play on from invitation 08. No changes to the shop, the passenger
## list, the rider or her money except by playing normally through them.
const Day=preload("res://systems/day_pass.gd")
func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="trips/ride"
    var data=Day.record("tram")
    if "print" in flags:
        data=Game.Book.parse_text(FileAccess.get_file_as_string("res://../build/"+prefix+"-tram.json"))
    if not data or data.day!=2 or not data.wind_car:
        printerr("FAIL: evening at the station")
        quit(1)
        return
    await enter(data)
    await ride()
    g.sound.stop_all()
    print("RAIN ",count," checks ",errors," failures")
    quit(1 if errors else 0)
func ride():
    trip=g.supper
    var balance=b.tender
    g.tram.office(1)
    advance(1.76)
    h.press(KEY_F)
    advance(2.47)
    if not check(trip.phase=="platform","dining car"):return
    # The same exchange as in the short film. First give the artist the
    # pie, then trade him for the captain's roll.
    for code in [KEY_1,KEY_3,KEY_3,KEY_4,KEY_6]:
        h.press(code)
        advance(.239)
    advance(.784)
    if not check(trip.summary.bags==17,"first order"):return
    var from=pos(trip.people[2].body.to_global(Vector3(.0,.964,.344)))
    var to=pos(trip.people[3].body.to_global(Vector3(.0,.964,.344)))
    trip.down(31,from,"supper@6")
    trip.dragged(31,to)
    advance(.644)
    trip.release(31,to,false)
    advance(.851)
    if not check(trip.summary.bags==23 and trip.summary.ok,"preferred exchange"):return
    h.press(KEY_E)
    advance(7.617)
    if not check(trip.phase=="ride","supper"):return
    var seats=trip.row.duplicate()
    for j in 4:
        h.press(KEY_1+j)
        for tick in 200:
            g.advance(.057)
            if trip.given&(1<<seats[j]) and not trip.service.guest:break
        if not check(trip.given&(1<<seats[j]),"serve "+str(j)):return
        advance(1.121)
    for tick in 440:
        if trip.phase=="portrait":break
        g.advance(.057)
    if not check(trip.phase=="portrait" and Pass.ordered(b)==23 and b.tender==balance,"reserved"):return
    advance(2.312)
    h.press(KEY_E)
    advance(14.63)
    if not check(g.mode=="field" and b.phase==b.CLOSED,"home"):return
    h.press(KEY_T)
    for tick in 673:
        if g.mode=="loft":break
        g.advance(.06)
    if not check(g.mode=="loft","upstairs"):return
    advance(1.143)
    h.press(KEY_T)
    advance(3.794)
    h.press(KEY_ENTER)
    advance(7.146)
    if not check(b.day==3 and b.bags==23 and b.tender==balance+5,"delivered to baker"):return
    h.press(KEY_Y)
    advance(5.327)
    if not check(g.milk.ready() and g.milk.focus==5 and not b.vanes,"four houses"):return
    g.save_game(false)
    if not check(loaded() and g.saved.wheels[3] and g.saved.run_sheet==[[1,0,1,2,0,1],0,false],"bicycle ticket"):return
    if "print" in flags:
        var file=FileAccess.open("res://../build/"+prefix+"-raincheck.json",FileAccess.WRITE)
        if not check(file!=null,"ticket desk"):return
        file.store_string(JSON.stringify(g.saved))
        file.close()
    print("Ticket raincheck ",b.day," ",b.bags," ",b.tender," ",g.saved.player_pos)
