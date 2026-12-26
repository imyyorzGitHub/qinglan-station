extends "res://tests/first_day.gd"
## The short trips are ordinary playthrough checkpoints. Do not set
## the player's wallet, standing, position, orders, stamps or choices.
## Rebuild with the four plays in tools/invitations.sh.
var route_done={}
func note(key):
    if route_done.has(key):return
    check_save(key)
    if failed:return
    route_done[key]=true
    var file=FileAccess.open("res://../build/"+prefix+"-"+key+".json",FileAccess.WRITE)
    if not require(file!=null,"ticket desk"):return
    file.store_string(JSON.stringify(g.saved))
    file.close()
    print("Ticket ",key," ",book.phase," day ",book.day," ",book.tray," ",book.tender," ",g.saved.player_pos)
func go():
    var n=0
    while g.hero.moving_to and g.mode=="field" and not failed:
        n+=1
        if not require(n<=782,"walking to a stop"):return
        g.advance(dt)
    spend(1.284)
func run_leg():
    if recipe==0 and book.day==1 and book.delivered and not book.water and not route_done.has("breeze"):
        g.air.choose(1)
        go()
        if not require(g.hero.body.position.distance_to(g.air.source(1))<1.1 and g.hero.grounded,"lighthouse"):return
        note("breeze")
    if recipe==0 and book.day==2 and not route_done.has("soda"):
        q.seek("fountain",false)
        go()
        if not require(g.mode=="field","explore"):return
        note("soda")
    await super.run_leg()

func capture(key):
    if book.day==1:
        if recipe==0:
            match key:
                "baker":note("table")
                "out":note("goodmorning")
                "sold":note("tongue")
                "ending":note("night")
                "loft":note("attic")
        if recipe==1 and key=="sold":note("shells")
        if recipe==3 and key=="sold":note("postmark")
        if recipe==2 and key=="choosing":note("oneleft")
    if book.day==2 and recipe==0:
        if key=="out":note("picnic")
        elif key=="sold":
            if not require(book.tender>=book.SERVICE_COST,"expenses"):return
            controls.press(KEY_M)
            controls.press(KEY_R)
            go()
            if not require(g.mode=="depot" and not book.wind_car and g.tram.here==1,"reached the windmill"):return
            controls.press(KEY_R)
            spend(4.13)
            if not require(book.wind_car and g.supper.ready(),"fitted rotor"):return
            note("tram")
            controls.press(KEY_ESCAPE)
            spend(.89)
            if not require(g.mode=="field","leave platform"):return
            q.seek("lantern",false)
            go()
            if not require(g.mode=="field" and g.lantern.available(),"by the show"):return
            note("whale")
