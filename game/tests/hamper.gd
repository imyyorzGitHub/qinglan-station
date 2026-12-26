extends SceneTree
## Locally carried ingredients, ingredients already at the table and the
## little post duck's cargo must be disjoint, including across a reload.
const Game=preload("res://main.gd")
const Shop=preload("res://systems/bakery.gd")
var g
var opt
var h
var b
var p
var q
var dt=1./29.
var checks=0
var bad=0
var tag="hamper"
var frames=0
func _initialize():call_deferred("run")
func check(ok,s):
    checks+=1
    if not ok:
        printerr("FAIL ",s," mask ",b.carried_home," / ",b.fruit_bits," at ",h.body.position," mode ",g.mode," t ",g.elapsed)
        bad+=1
    return ok
func step(t):
    var n=ceili(t/dt)
    for i in n:
        g.advance(t/n)
        frames+=1
func photo(key,d=2.91,yaw=PI,offset=.314,axis=.96):
    if DisplayServer.get_name()=="headless" or not (key in opt or "all" in opt):return
    var cam=g.lens.cam
    if d>.01:
        var pos=h.body.to_global(Vector3(.0,axis,-.111 if d>1.7 else -.286))
        cam.position=pos+h.body.global_basis*Vector3(sin(yaw),offset,cos(yaw))*d
        cam.look_at(pos)
        cam.fov=35.
        g.ui.visible=false
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+tag+"-"+key+".png")
func stock():
    check(p.actual==b.carried_home,"displayed contents")
    var on_table=0
    for i in 6:
        if g.galley.ingredients[4+i].visible: on_table+=1
        if p.goods[i].visible:on_table+=1
    check(on_table==b.got_fruit(),"one copy per apricot")
    var dough=0
    for i in 4:
        if g.galley.ingredients[i].visible:dough+=1
    if p.goods[6].visible:dough+=4
    check(dough==b.bases(),"sack or dough")
    var reader=Shop.new()
    check(reader.restore(b.save_data()) and reader.carried_home==b.carried_home,"retained in save")
func run():
    opt=OS.get_cmdline_user_args()
    for s in opt:
        if s.begins_with("prefix="):tag=s.substr(7)
        if s.begins_with("fps="):dt=1./float(s.substr(4))
    g=Game.new()
    g.no_input=true
    g.test_mode=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    h=g.hero
    b=g.book
    q=g.quest
    p=g.pack
    g.play()
    g.film.skip()
    step(4.16)
    check(not p.enabled,"bread for Tao")
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    if "apron" in opt or "sailor" in opt:
        # The clothes trunk is unlocked after the boat comes home.
        b.milled=true
        for i in 3:
            b.shake(i)
            b.gather(2*i)
            b.gather(2*i+1)
        for k in [0,0,1,1]: b.add(k)
        b.pack()
        b.bake(3)
        b.set_out()
        while not b.remaining_slots().is_empty():
            var order=b.order()
            for j in b.remaining_slots():
                if b.tray[j]==order:
                    b.sell(j)
                    break
        check(b.mend(),"first day")
        b.rang=true
        b.home=true
        b.clothes=1 if "apron" in opt else 2
        check(b.dawn(),"change clothes")
    g.sync()
    h.warp(g.town.landmarks.mill,PI)
    step(.87)
    check(p.enabled and not p.actual,"borrowing basket")
    await photo("empty",2.9,-2.56,.149)
    await photo("front",2.58,.412,.04)
    q.interact("mill")
    step(1.22)
    check(b.milled and p.goods[6].visible and p.busy.is_empty(),"at mill")
    stock()
    await photo("sack",1.29,2.951,.34,.899)
    var forged=b.save_data()
    forged.carried_home|=1
    check(not Shop.new().restore(forged),"no phantom fruit")
    var old=b.save_data()
    old.erase("carried_home")
    check(Shop.new().restore(old),"older save")
    for j in 3:
        h.warp(g.town.landmarks.mill,PI)
        g.fruit.hit(j)
        step(1.28)
        for k in 2:
            var i=2*j+k
            var pt=g.fruit.ends[i]
            h.warp(pt+Vector3(.024,.0,-.049),.56)
            step(.28)
            await photo("rise"+str(i),3.25,2.89,.27)
            step(.59)
            check(not b.drop_at(i) and p.goods[i].visible and p.busy.is_empty(),"collected "+str(i))
            stock()
            await photo("fruit"+str(i),2.179,-2.594,.32,.849)
    check(b.ready() and b.carried_home==127 and p.actual==127,"full basket")
    h.warp(g.land.at(-9.9,4.34),.92)
    g.lens.snap_angle(-.481,.196,3.633)
    g.lens.pursuit(.0)
    step(.72)
    await photo("free",.0)
    await photo("close",1.193,3.03,.254,.826)
    await photo("side",2.512,1.534,.059,.791)
    await photo("stitch",.896,-2.69,.391,.816)
    await photo("full",3.32,-2.512,.083,.806)
    await photo("top",.95,PI,1.3,.86)
    var save=b.save_data()
    b.carried_home=0
    g.sync()
    step(.19)
    check(not p.enabled,"empty once unloaded")
    check(b.restore(save),"saddle returns")
    g.sync()
    step(.23)
    stock()
    var before=h.body.position
    g.hands.keys[KEY_W]=true
    g.hands.keys[KEY_SHIFT]=true
    step(.28)
    await photo("run",3.28,2.451,.124,.81)
    h.jump()
    g.hands.keys[KEY_SPACE]=true
    step(.284)
    check(not h.grounded and p.enabled,"jump")
    await photo("lift",3.32,2.4,.063)
    step(.34)
    check(h.glide>.42,"parasol with load")
    await photo("glide",4.21,-2.286,.07)
    g.hands.keys.clear()
    step(1.21)
    check(before.distance_to(h.body.position)>2.34 and p.angular.length()<.173,"no runaway oscillation")
    if b.carried_home:
        h.warp(g.town.landmarks.table,PI)
        step(.21)
        await photo("home",3.82,2.624,.16)
    step(.96)
    check(b.carried_home==0 and not p.enabled,"home with ingredients")
    stock()
    g.hero.warp(g.galley.rim.approach(g.galley))
    q.prepare()
    step(.5)
    check(g.mode=="prep" and not p.basket.visible and not p.harness.visible,"hands free")
    for k in [0,0,1,1]:
        q.mixing(k)
        step(.51)
    check(b.projected()==b.frontier()[0],"balanced oven")
    g.sound.stop_all()
    print(checks," pannier checks, ",bad," failures in ",frames," frames")
    await create_timer(.256).timeout
    quit(int(bad>0))
