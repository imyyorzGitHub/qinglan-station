extends SceneTree
## Every deposit is one of the actual pieces paid by a resident. Exercise
## manual picking, immediate purchase, pricing, interruption and restoration.
const Game=preload("res://main.gd")
var g
var b
var till
var args
var dt=1./30.
var prefix="cash"
var passed=0
var errors=0
var d=1
var total=0
var push=true
var discard=false
var geo=0.
var observed=0
func _initialize():call_deferred("run")
func check(test,label):
    if test:passed+=1;return
    errors+=1
    if errors<=7:printerr("FAIL ",label," ",g.mode," ",b.day," sales ",b.sold," tender ",b.tender," counter ",till.current,"/",till.target," expects ",total)
func snap(name,place=null):
    if DisplayServer.get_name()=="headless" or (not name in args and not "all" in args):return
    var cam=g.lens.cam
    var old=cam.transform
    var fov=cam.fov
    var far_plane=cam.near
    if place!=null:
        cam.fov=place[2]
        cam.near=.05
        cam.position=place[0]
        cam.look_at(place[1])
        g.ui.visible=false
    g.ui.queue_redraw()
    for i in 2:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+name+".png")
    g.ui.visible=true
    cam.transform=old
    cam.fov=fov
    cam.near=far_plane
func step(t):
    if t<=0.:return
    var n=ceili(t/dt)
    for j in n:
        g.advance(t/n)
        for c in till.coins:
            if c.get_parent()==till.tray:
                var v=c.position
                geo=maxf(geo,maxf(absf(v.x)+.036,v.y+.009))
        if till.target!=total or till.current>total:check(false,"counter target")
func run():
    args=OS.get_cmdline_user_args()
    for v in args:
        if v.begins_with("day="): d=int(v.substr(4))
        if v.begins_with("fps="): dt=1./float(v.substr(4))
        if v.begins_with("prefix="):prefix=v.substr(7)
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.play()
    g.film.skip()
    g.touch="touch" in args
    g.hands.pad="pad" in args
    g.prefs.large="large" in args
    b=g.book
    till=g.galley.cash_register
    b.day=d
    b.home=d>1
    b.rang=b.home
    b.repaired=b.home
    b.gates=[0,2,0]
    b.delivered=true
    b.water=true
    b.milled=true
    b.picked=[true,true,true]
    b.phase=b.BAKED
    b.warmth=3
    b.tray=[0,0,0] if "pies" in args else [1,1,1,1] if "rolls" in args else [1,0,0,1]
    var prior=7 if d>1 else 0
    b.tender=prior
    g.sync()
    g.hero.warp(g.town.landmarks.counter)
    step(.77)
    g.quest.shop()
    var cam=g.lens.cam
    var shop=till.base
    var close=[shop.to_global(Vector3(-.14,.57,-.981)),shop.to_global(Vector3(.0,.263,-.04)),37.]
    var draw=[shop.to_global(Vector3(-.261,.686,-.867)),shop.to_global(Vector3(.0,.212,-.114)),42.]
    var side=[shop.to_global(Vector3(-.467,.531,.697)),shop.to_global(Vector3(.0,.284,-.021)),42.]
    for n in b.tray.size():
        for i in ceili(7./dt):
            if g.crowd.can_serve() and g.quest.sold_time<=.0: break
            step(dt)
        check(g.crowd.can_serve(),"arrival")
        step(.811)
        var key=g.crowd.order_key()
        var slot=-1
        for i in b.remaining_slots():
            if b.tray[i]==b.order():
                slot=i
                break
        var label=str(n)
        await snap("arrive"+label)
        await snap("total"+label,close)
        if n==0: await snap("back",side)
        for i in b.remaining_slots():
            if b.tray[i]!=b.order():
                g.quest.serve(i)
                check(b.sold.size()==n and till.current==total,"wrong pastry")
                step(.25)
                break
        var item=g.galley.bread_slots[slot]
        var amount=b.price(b.order())
        if "drag" in args:
            var origin=cam.unproject_position(g.galley.hand_positions(slot))
            var end=cam.unproject_position(g.crowd.eye(key)-Vector3.UP*.173)
            g.hands.down(3,origin,false,g.touch)
            for i in range(1,16):
                g.hands.drag(3,origin.lerp(end,i/15.),(end-origin)/15.)
                step(.03)
            await snap("drag"+label)
            g.hands.up(3,end)
        else:g.quest.serve(slot)
        var exchange=null if g.crowd.transfer.is_empty() else g.crowd.transfer[-1]
        total+=amount
        if not b.tender==prior+total:
            check(false,"paid")
            break
        check(till.coins.size()==total and till.target==total,"pay once")
        g.quest.serve(slot)
        check(b.tender==prior+total and till.coins.size()==total,"no duplicate")
        var t=.0
        for z in [.047,.14,.264,.359,.466,.58,.649,.774,.91,1.03,1.174,1.34]:
            step(z-t)
            t=z
            await snap("sale"+label+"f"+str(roundi(t*100)))
            if t>.44 and t<1.: await snap("drop"+label+"f"+str(roundi(t*100)),draw)
            if "interrupt" in args and z==.359 and n==0:
                g.back()
                check(g.mode=="field" and g.lens.cam.near<.05,"escape")
                step(.159)
                till.rebuild()
                check(till.current==total and till.flyers.is_empty(),"reload deposit")
                g.quest.shop()
        if exchange!=null:
            check(exchange.pastry==item and item.get_parent()==exchange.paper,"same pastry")
            check(exchange.caught and exchange.in_reach and exchange.samples>0,"new owner")
            check(exchange.hold_at>.101 and exchange.error<.0081,"palms meet")
            print("EXCHANGE ",key," reach ",exchange.in_reach," hold ",exchange.hold_at," samples ",exchange.samples," drift ",exchange.error*1000.," mm, here ",exchange.start)
        check(till.current==total and is_equal_approx(till.odometer,float(total)),"all coins counted")
        check(till.flyers.is_empty() and till.coins.size()==total,"no lost change")
        for j in total:
            var c=till.coins[j]
            check(c.get_parent()==till.tray and c.position==till.stack(j),"stored in drawer")
    await snap("count",draw)
    await snap("last",close)
    step(2.01)
    check(geo<.129 and till.open<=.0,"lid clearance")
    check(g.mode=="field" and b.phase==b.CLOSED and g.lens.cam.near<.05,"close")
    check(total==b.projected(),"income")
    till.rebuild()
    check(till.current==total and till.coins.size()==total,"reload")
    b.day+=1
    b.sold.clear()
    b.tray.clear()
    b.phase=b.WAIT
    total=0
    step(.11)
    check(till.current==0 and till.coins.is_empty() and b.tender>0,"clean slate")
    print("SALES day ",d," ",passed," checks ",errors," issues. ",b.tender-prior," coins, largest stack footprint ",geo)
    g.sound.stop_all()
    g.queue_free()
    for j in 2:await process_frame
    quit(1 if errors>0 else 0)
