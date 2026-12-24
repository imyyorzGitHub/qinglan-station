extends SceneTree
## Dispatch an actual vehicle, optionally race it to the fruit or come back
## from an interrupted trip. Render the same journey with a GL display.
const Game=preload("res://main.gd")
var g
var b
var v
var hands
var flags
var dt=.045
var prefix="egg"
var checks=0
var fails=0
var shots={}
var stamp=0
var tired=0
var submitted=[]
var elevated=.0
func _initialize():
    call_deferred("run")
func check(ok,what):
    checks+=1
    if not ok:
        printerr("FAIL ",what," state ",g.mode," / ",v.stage,"   ",b.delivery," / ",g.toast)
        fails+=1
    return ok
func step(sec):
    var n=maxi(1,ceili(sec/dt))
    for i in n:
        g.advance(sec/n)
        if v.van and v.active():
            var p=v.van.position
            if p.y<.1 or g.nav.inside(p.x,p.z,.212): tired+=1
            if v.van.jump<.002 and not v.handling:
                for tire in v.van.hubs:
                    var x=tire.global_position
                    var h=absf(x.y-.125-g.land.floor_y(x.x,x.z))
                    if h>maxf(.044,elevated) and "diagnose" in flags: print("tire ",snappedf(h,.001)," ",x," under ",g.land.floor_y(x.x,x.z)," body ",p," ",v.destination)
                    if h>.064 and h>elevated and "diagnose" in flags:
                        var at=v.van.root.to_global(v.van.CONTACT[v.van.hubs.find(tire)])
                        print(" root ",v.van.root.global_position," axis ",v.van.root.global_basis.y," hub ",at," surface ",g.land.floor_y(at.x,at.z)," offset ",tire.position.y-.125)
                    elevated=maxf(elevated,h)
func shot(name,force=false):
    if shots.has(name): return
    if DisplayServer.get_name()=="headless" or not ("all" in flags or name in flags or force): return
    shots[name]=true
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+name+".png")
func send(k):
    if "pad" in flags:
        hands.gamepad(k,true)
        hands.gamepad(k,false)
func tap(id):
    if DisplayServer.get_name()=="headless":
        hands.invoke(id)
        return true
    await process_frame
    await RenderingServer.frame_post_draw
    for row in g.ui.hits:
        if row[1]!=id: continue
        var p=row[0].get_center()
        hands.down(103,p,false,true)
        hands.up(103,p)
        return true
    return false
func begin_trip():
    if "touch" in flags: hands.invoke("courier")
    elif "pad" in flags: send(JOY_BUTTON_LEFT_STICK)
    else: hands.press(KEY_N)
    for i in 210:
        if g.mode=="parcel": break
        step(.06)
    step(1.221)
func inspect(note):
    g.save_game(false)
    var clone=Game.Book.new()
    check(clone.restore(JSON.parse_string(JSON.stringify(g.saved))),"valid save "+note)
    check(clone.fruit_bits==b.fruit_bits and clone.milled==b.milled and clone.delivery.size()==b.delivery.size(),"safe stock "+note)
    if v.active():
        check(clone.delivery[4]==b.delivery[4] and clone.delivery[3]==b.delivery[3],"safe cargo "+note)
        var forged=b.save_data()
        forged.delivery[4]=[1,2,2,1]
        check(not clone.restore(forged),"reject repeated calls")
        forged=b.save_data()
        forged.delivery[3]=255
        check(not clone.restore(forged),"no extra load")
        forged=b.save_data()
        forged.delivery[0]=92.
        check(not clone.restore(forged),"in bounds")
func yesterday():
    g.play()
    g.film.skip()
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.cat_friend=true
    b.milled=true
    for i in 3:
        b.shake(i)
        b.gather(2*i)
        b.gather(2*i+1)
    for i in [0,1,0,1]: b.add(i)
    b.pack()
    b.bake(3)
    b.set_out()
    while b.remaining_slots().size()>0:
        for i in b.remaining_slots():
            if b.tray[i]==b.order():
                b.sell(i)
                break
    check(b.mend(),"repair")
    b.rang=true
    b.home=true
    b.letters=[4]
    if not "locked" in flags: b.departures=1
    b.dawn()
    if "partial" in flags:
        g.book.milled=true
        b.shake(1)
        b.gather(2)
        b.gather(3)
        b.shake(2)
        b.gather(4)
    g.sync()
    g.hero.warp(g.land.at(-4.6,1.4),1.67)
    g.lens.pursuit(.0,.251)
    g.banner_time=.0
func unlock():
    check(v.stage=="locked","wake")
    await shot("sleepy")
    if "change_mind" in flags:
        hands.press(KEY_E)
        hands.keys[KEY_S]=true
        step(.448)
        hands.keys.erase(KEY_S)
        check(not v.wait_for_station,"can change plans")
        if g.loft.active: g.loft.leave()
        step(.745)
        await begin_trip()
    hands.press(KEY_E)
    for i in 80:
        if g.mode=="station": break
        step(.118)
    step(.468)
    if not check(g.mode=="station","find station"): return false
    var rail=g.loft.rail
    for i in 4: rail.adjust(0,1)
    rail.dispatch()
    step(7.7)
    check(b.departures==2 and g.mode=="loft","ride")
    g.back()
    step(1.341)
    await begin_trip()
    return true
func order():
    await shot("plan")
    if "default" not in flags:
        if "touch" in flags:
            check(await tap("visit@"+str(v.map.active[-1])),"pin")
            check(await tap("visit@0"),"reset")
            check(await tap("visit@-1"),"shortest")
        elif "pad" in flags: send(JOY_BUTTON_LEFT_STICK)
        else:
            if not "partial" in flags:
                hands.press(KEY_3)
                check(v.map.order.front()==3,"reorder on map")
                hands.press(KEY_R)
            hands.press(KEY_Q)
        check(v.map.matches(),"economical")
        step(.64)
        await shot("best")
    if "touch" in flags: check(await tap("windturn"),"map confirmation")
    else: hands.press(KEY_E)
    step(.857)
    check(v.stage=="key","winding")
    await shot("winder")
    if "touch" in flags:
        var p=v.centre()
        var radius=86.
        hands.down(6,p+Vector2.RIGHT*radius,false,true)
        for t in 31:
            var q=p+Vector2.from_angle(float(t)*.198)*radius
            hands.drag(6,q,q-p)
            step(.011)
        hands.up(6,p,true)
        check(v.drag_id==-1 and v.aim>.75,"cranked")
    else: hands.press(KEY_SPACE)
    step(.59)
    await shot("turn")
    for i in 6:
        if v.aim>=v.map.turns(): break
        if "touch" in flags: check(await tap("windturn"),"touch key")
        elif "pad" in flags: send(JOY_BUTTON_A)
        else: hands.press(KEY_E)
        step(.33)
    step(.974)
    check(v.active() and v.stage=="follow","off")
    await shot("roll")
func run():
    flags=OS.get_cmdline_user_args()
    for a in flags:
        if a.begins_with("prefix="): prefix=a.substr(7)
    if "slow" in flags: dt=.1111
    elif "fine" in flags: dt=.01668
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    v=g.courier
    b=g.book
    hands=g.hands
    if "pad" in flags: hands.pad=true
    g.touch="touch" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    yesterday()
    step(2.)
    inspect("dawn")
    await shot("street")
    await begin_trip()
    if "locked" in flags:
        if not await unlock():
            quit(1)
            return
    if not check(g.mode=="parcel" and v.stage=="plan","reached the board"):
        quit(1)
        return
    print("Route ",v.map.total,"m, best ",v.map.minimum, "  ",v.map.best)
    await order()
    inspect("rollers")
    if "together" in flags:
        hands.press(KEY_ESCAPE)
        step(.325)
        g.hero.warp(g.town.landmarks.mill,PI)
        g.lens.pursuit(.0,-.573)
        for k in 295:
            step(.089)
            if v.handling and v.destination==1: break
        check(v.handling and v.destination==1 and g.mode=="field","together at the mill")
        check(v.van.position.distance_to(g.hero.body.position)>.62,"separate parking space")
        if "duck" in flags: step(.47)
        g.quest.interact("mill")
        step(.294)
        await shot("sill")
        step(.971)
        check(b.milled,"new flour")
        check(bool(b.delivery[3]&64)==("duck" in flags),"loaded on duck")
        check(bool(b.carried_home&64)!=("duck" in flags),"loaded on baker")
        var duplicate=b.save_data()
        duplicate.carried_home|=64
        duplicate.delivery[3]|=64
        check(not Game.Book.new().restore(duplicate),"two bags rejected")
        inspect("lift")
        await shot("snatch")
        v.guide()
    elif "help" in flags:
        hands.press(KEY_ESCAPE)
        step(.3)
        g.hero.warp(g.town.landmarks.apricot0,.0)
        g.quest.shake(0)
        step(1.4)
        for i in 2:
            if b.drop_at(i): g.fruit.pickup(i)
        step(.58)
        v.guide()
    else:
        if "pad" in flags: send(JOY_BUTTON_X)
        elif "touch" in flags: check(await tap("chirp"),"flap")
        else: hands.press(KEY_SPACE)
        step(.266)
        check(v.boost>0. or v.handling,"sped up")
        await shot("hop")
    if "upstairs" in flags:
        g.back()
        step(.68)
        g.quest.seek("home",true)
        for i in 52:
            step(.12)
            if g.loft.active: break
        check(g.mode=="loft","walk up while away")
        g.loft.go("window")
        step(3.14)
        inspect("at the window")
    var n=0
    var seen=-1
    var reloaded=false
    var breaks=false
    for i in 540:
        if not v.active(): break
        step(.12)
        if not v.active(): break
        n+=1
        if i in [13,22,93,128] or ("rushes" in flags and i%7==0):
            await shot("t"+str(i),"rushes" in flags)
        if v.handling and v.handled and seen!=v.destination:
            seen=v.destination
            submitted.append(seen)
            inspect("station "+str(seen))
            step(.674)
            await shot("at"+str(seen))
            if "reload" in flags and not reloaded and seen>0:
                reloaded=true
                g.save_game(false)
                var draft=JSON.parse_string(JSON.stringify(g.saved))
                check(b.restore(draft),"actual restore")
                g.field(null,.0)
                g.sync()
                g.fade=.0
                step(.38)
                check(v.active(),"finish saved trip")
                v.guide()
            elif "release" in flags and not breaks and seen>0:
                g.back()
                breaks=true
                check(g.mode=="field","step away")
                step(1.)
                await shot("busy")
                g.quest.seek("table",true)
        if i in [37,64,108,142,178,235,286] and g.mode=="parcel": hands.press(KEY_R)
        if i%26==6 and v.stage=="follow": hands.press(KEY_SPACE)
    step(1.123)
    print("Stops ",submitted,"  ",v.trip,"m in ",v.elapsed,"s, max contact gap ",snappedf(elevated,.001),"m")
    check(not v.active() and b.ready(),"delivered")
    if not "help" in flags and not "reload" in flags:
        check(absf(v.trip-v.map.total)<.483,"wheels follow the quoted length")
    check(b.fruit_bits==63 and b.milled and b.bases()==4,"correct quantities")
    check(b.earned==0 and b.tender==0,"no charge")
    check(tired==0,"wheels stay on land")
    check(elevated<.095,"suspension follows the ramps")
    check(not v.van.sacks.visible and not v.van.fruit[0].visible,"empty basket")
    await shot("finish")
    if "upstairs" in flags:
        check(g.loft.active and v.left_at_door,"arrives downstairs")
        g.loft.leave()
        step(.2)
        check(not v.left_at_door and b.indoors.is_empty(),"found delivery")
        for i in 3: check(not g.town.green.fruit[i].visible,"pairs picked")
    if g.mode=="parcel": g.back()
    step(1.2)
    check(g.mode=="field" and b.contract()=="table","back to work")
    inspect("delivered")
    hands.press(KEY_T)
    for i in 100:
        if g.mode=="prep": break
        step(.19)
    step(.865)
    check(g.mode=="prep","cook")
    check(b.carried_home==0,"pannier empty at the worktop")
    if "together" in flags:
        for i in 10: check(g.galley.ingredients[i].visible,"stock on the table "+str(i))
    await shot("table")
    print("COURIER ",checks," checks, ",fails," failed")
    g.sound.stop_all()
    quit(1 if fails else 0)
