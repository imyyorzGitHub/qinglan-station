extends "res://tests/itinerary.gd"
## One day, one real ledger. Start on the public second-day excursion
## above the park. Finish all four errands without changing any stock or
## coordinates in the test. Every station is reached via the model.
const Offer=preload("res://systems/offer.gd")
const Bottler=preload("res://systems/bottler.gd")
var m
var route=[0,1,2,3]
var ledger={}
var lit=0
func trace(name1):
    print(name1," #",checks," ",g.mode," ",g.modal," ",g.hero.body.position," tower=",b.departures," slips=",b.breakfast," drinks=",b.cellar.size()," stage=",b.lantern," cash=",b.tender)
func valid():
    return Book.new().restore(JSON.parse_string(JSON.stringify(b.save_data())))
func until(predicate,secs=18.):
    var max_steps=ceili(secs/dt)
    for j in max_steps:
        if predicate.call():return true
        g.advance(dt)
    return predicate.call()
func go(which):
    trace("Route to "+str(which))
    if not check(g.mode=="field" and g.hero.grounded and m.available(),"town"):return false
    h.press(KEY_M)
    spend(.356)
    h.press(KEY_F)
    if not check(g.modal==m.PANEL and m.count_lights()==lit,"market record"):return false
    h.press(KEY_1+which)
    spend(.823)
    await snap("before"+str(which))
    h.press(KEY_E)
    var expected=["station","depot","fountain","lantern"][which]
    if not until(func():return g.mode==expected,37.):
        trace("Missing "+expected)
        return check(false,"walking to "+expected)
    spend(1.032)
    return true
func attic():
    var price=Offer.record(b.FAIRS,(b.day-1)%b.FAIRS.size())
    var right=[price.flour,price.fruit]
    var rail=g.loft.rail
    for j in 2:
        var steps=right[j]-rail.q.part(j)
        for k in absi(steps):
            h.press(KEY_1+j,steps<0)
            spend(.087)
    spend(.696)
    if not check(rail.q.fair(),"two balances"):return false
    await snap("balances")
    h.press(KEY_E)
    if not check(g.mode=="train","train"):return false
    spend(2.73)
    await snap("journey")
    if not check(until(func():return g.mode=="loft",30.),"train home"):return false
    spend(.935)
    h.press(KEY_ESCAPE)
    return check(b.departures!=0,"souvenir")
func ride():
    var sup=g.supper
    if not check(until(func():return sup.ready()),"meal tickets"):return false
    h.press(KEY_F)
    spend(1.576)
    if not check(g.mode=="supper" and sup.phase=="platform","call travellers"):return false
    var meal=[1,0,1,2,0,1]
    for i in 6:
        for k in 3:
            if sup.picks[i]==meal[i]:break
            h.press(KEY_1+i)
            spend(.272)
    spend(1.537)
    if not check(sup.picks==meal,"place slips"):return false
    await snap("tickets")
    h.press(KEY_E)
    if not check(until(func():return sup.phase=="ride"),"on board"):return false
    spend(.93)
    h.press(KEY_F)
    if not check(until(func():return sup.phase=="portrait",40.),"photo"):return false
    spend(1.221)
    await snap("portrait")
    h.press(KEY_ESCAPE)
    if not check(until(func():return g.mode=="field",20.),"tram home"):return false
    return check(b.breakfast==[2,meal],"saved passengers")
func serve():
    var s=g.fizz
    for k in 7:
        spend(1.044)
        if s.phase=="hello":
            h.press(KEY_E)
            spend(.826)
        if not check(s.phase=="dial" and s.route==k,"soda "+str(k)):return false
        var recipe=Bottler.solve(k).recipe
        h.press(KEY_R)
        spend(.34)
        for i in 4:
            for j in (recipe[i]/10):
                h.press(KEY_1+i)
                spend(.046)
        if not check(s.q==recipe,"recipe "+str(recipe)+" vs "+str(s.q)):return false
        spend(.675)
        if k==1:await snap("soda")
        h.press(KEY_E)
        spend(.841)
        h.press(KEY_E)
        if not check(until(func():return s.phase=="served",16.),"fill "+str(k)+" at "+s.phase):return false
        spend(.829)
        if k==6:await snap("last")
        h.press(KEY_E)
    return check(b.cellar.size()==7 and b.wing==1,"parasol")
func fly():
    var box=g.lantern
    var s=box.s
    if not check(box.phase=="invite","curtain"):return false
    h.press(KEY_E)
    spend(1.902)
    for act in 7:
        if not check(s.part==act,"act "+str(act)):return false
        h.keys[KEY_SPACE]=true
        var done=until(func():return s.reached,12.)
        h.keys.erase(KEY_SPACE)
        if not check(done,"crank "+str(act)):return false
        spend(.665)
        if act==6:await snap("ticket")
        h.press(KEY_E)
        spend(1.407)
    h.press(KEY_E)
    spend(6.76)
    if not check(box.flight.active,"whale"):return false
    await snap("air")
    h.press(KEY_E)
    spend(1.141)
    if not check(b.lantern==8 and not box.flight.active,"one hundred"):return false
    h.press(KEY_E)
    return true
func run():
    opt=OS.get_cmdline_user_args()
    prefix="sill/voyage"
    for arg in opt:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
        elif arg.begins_with("fps="):dt=1./float(arg.substr(4))
        elif arg=="return":route=[3,0,2,1]
        elif arg=="coast":route=[1,2,3,0]
        elif arg=="clockwise":route=[2,3,1,0]
    art="art" in opt
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    b=g.book
    h=g.hands
    m=g.pocket
    if art:
        g.prefs.quality=2
        g.apply_prefs()
    if "reduced" in opt:g.prefs.reduced=true
    g.saved=Pass.record("tram")
    g.play(true)
    spend(2.)
    for which in route:
        if not await go(which):return
        var done=false
        match which:
            0:done=await attic()
            1:done=await ride()
            2:done=await serve()
            3:done=await fly()
        if not done:return
        spend(1.661)
        trace("Done "+str(which))
        if not check(g.mode=="field" and valid(),"resumable ledger"):return
        lit+=1
    g.save_game(false)
    ledger=b.save_data()
    if "keepsake" in opt:
        # No host save is opened, this is a generated test slot.
        var record=FileAccess.open("res://../build/"+prefix+".json",FileAccess.WRITE)
        if not check(record!=null,"write synthetic trip"):return
        record.store_string(JSON.stringify(ledger))
        record.close()
    h.press(KEY_PERIOD)
    if not check(m.model.full and m.count_lights()==4,"box is complete"):return
    spend(.87)
    h.press(KEY_SPACE)
    spend(1.478)
    await snap("cruise")
    spend(8.348)
    h.press(KEY_R)
    spend(1.201)
    await snap("kitchen")
    h.press(KEY_R)
    spend(17.78)
    if not check(m.note()[0]=="船长的回信" and g.modal==m.PANEL,"a reply"):return
    await snap("letter")
    h.press(KEY_H)
    spend(1.047)
    await snap("port")
    h.press(KEY_H)
    h.press(KEY_ESCAPE)
    if not check(b.save_data()==ledger and g.mode=="field" and not g.modal,"whole ledger untouched"):return
    print("PASS Sea Swallow ",checks," checks, ",opt)
    g.sound.stop_all()
    quit(0)
