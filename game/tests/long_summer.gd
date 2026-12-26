extends "res://tests/first_day.gd"
## A ticket earned on foot. Each morning, try the price tags at the
## model railway before collecting today's flour and fruit. The final
## batch and stamps come entirely from player actions.
const PRICES=[[2,2],[4,0],[0,4],[6,0],[0,5]]
func stamp_today():
    var stamp=1<<book.season()
    if book.day<=1 or (book.departures&stamp)!=0:return
    if not require(q.seek("home",true),"path to the stairs"):return
    for i in ceili(23./dt):
        if g.mode!="field":break
        g.advance(dt)
    spend(.889)
    if not require(g.mode=="loft","arrived upstairs"):return
    controls.press(KEY_R)
    for i in ceili(12./dt):
        if g.mode!="loft":break
        g.advance(dt)
    spend(.896)
    if not require(g.mode=="station","by the tracks"):return
    var offer=g.loft.rail.q
    for j in 2:
        var rate=PRICES[book.season()][j]
        if not require(offer.part(j)==0,"a fresh start"):return
        for step in rate:
            controls.press(KEY_1+j)
            spend(.17)
    spend(.371)
    if not require(offer.fair(),"met the budget"):return
    controls.press(KEY_ENTER)
    spend(7.912)
    if not require(g.mode=="loft" and (book.departures&stamp)!=0,"ticket"):return
    controls.press(KEY_ESCAPE)
    spend(1.36)
    if not require(g.mode=="field","back to the shop"):return
    check_save("a stamped fare")
    print("Stamp ",book.day," ",book.quote," ",book.departures)

func run_leg():
    stamp_today()
    if not failed:await super.run_leg()

func capture(key):
    if key!="choosing" or book.day==1 or failed:return
    var t=g.craft.tally
    if not require(t.ready_to_use(g) and t.rate.ticketed and t.count==book.projected(),"ticket at the counter"):return
    if not require(t.rate.gap()==2*(book.frontier()[0]-book.projected()),"actual revenue shortfall"):return
    if book.day!=5:return
    if not require(book.tray==[0,1,0,1] and t.mask==t.WHOLE and t.rate.difference==2,"two summer rolls"):return
    check_save("tickets at the bakery")
    if "print" in args:
        var dest=FileAccess.open("res://../build/"+prefix+"-solstice.json",FileAccess.WRITE)
        if not require(dest!=null,"ticket desk"):return
        dest.store_string(JSON.stringify(g.saved))
        dest.close()
        print("Ticket solstice ",book.phase," day ",book.day," ",book.tray," ",book.tender," ",g.saved.player_pos)
    controls.press(KEY_F)
    spend(.44)
    if not require(t.first_roll()==1 and t.cursor==3,"found the two half-suns"):return
    controls.press(KEY_ENTER)
    spend(1.287)
    if not require(book.tray==[0,0,0] and t.count==15 and t.rate.gap()==0,"joined halves"):return
    check_save("full price of the car")
