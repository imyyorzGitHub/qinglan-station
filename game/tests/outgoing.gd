extends "res://tests/porch.gd"
## Replaying an actual reservation and its first postmark at the window.
## The graph and the three-dimensional street display use the same issue.
const Promise=preload("res://systems/promises.gd")
var b
var code=1
var late=5
var last=1
func crop():
    b.milled=true
    b.shaken=7
    b.fruit_bits=63
    b.picked=[true,true,true]

func shift(plan):
    crop()
    for j in plan:b.add(j)
    check(b.pack() and b.bake(2) and b.set_out(),"day")
    while b.phase==b.OPEN:
        for i in b.remaining_slots():
            if b.tray[i]==b.order():
                b.sell(i)
                break

func history():
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    shift([1,0,0,1])
    b.mend()
    b.rang=true
    b.home=true
    if "allstamps" in flags:
        for i in 4:
            Promise.receive(b,1+i,"wing" in flags)
            b.dawn()
            shift([[1,1,0,1],[0,1,0,1],[1,1,0,0],[0,0,0]][i])
        late=6
    while b.day<late-1:
        b.dawn()
        shift([1,0,0,1])
    check(Promise.receive(b,code,"wing" in flags),"accept reservation")
    check(b.restore(b.save_data()),"closing save")
    g.sync()

func view(id):
    if "all" in flags or id in flags:
        g.ui.queue_redraw()
        await shot(id)

func note():
    spend(.391)
    h.press(KEY_B)
    spend(.43)
    check(g.modal=="ledger","day book")
    await view("day")
    h.press(KEY_V)
    spend(.461)
    check(g.page==3 and g.ui.postage_index==code-1,"go to issue")
    await view("empty")
    h.press(KEY_DOWN)
    check(g.ui.postage_index==code%4,"next print")
    h.press(KEY_UP)
    h.press(KEY_B)
    spend(.364)

func make():
    b.dawn()
    crop()
    g.sync()
    g.hero.warp(g.town.landmarks.table)
    spend(.634)
    g.hero.warp(g.galley.rim.approach(g.galley))
    g.quest.prepare()
    spend(1.32)
    check(g.mode=="prep","make a tray")
    await view("mix")
    h.press(KEY_B)
    spend(.472)
    h.invoke("try@3")
    spend(.154)
    await view("try")
    h.press(KEY_X)
    spend(.169)
    check(g.ui.compare,"compare")
    await view("bound")
    h.invoke("try@22")
    spend(.153)
    await view("among")
    h.press(KEY_B)
    spend(.253)
    var plan=[[1,1,1,0],[1,0,0,1],[1,0,0,1],[0,0,0]][code-1]
    if "miss" in flags:
        plan=[1,1,1,1] if code>1 else [0,0,0]
    for i in plan.size():
        g.quest.mixing(plan[i])
        spend(1.24)
        if not i:await view("one")
    check(b.close_tray(),"close a complete tray")
    await view("enough")
    check(b.pack() and b.bake(2),"oven")

func sales():
    g.sync()
    g.field(.0,.0)
    g.hero.warp(g.town.landmarks.counter)
    spend(.58)
    g.quest.shop()
    spend(.622)
    g.back()
    for j in b.tray.size():
        for index in 221:
            if g.crowd.can_serve() and g.quest.sold_time<=.0:break
            spend(.062)
        check(g.crowd.can_serve(),"ready")
        spend(.42)
        var who=g.crowd.order_key()
        var requested=Promise.invited(b,who)
        await view("order"+str(j))
        for i in b.remaining_slots():
            if b.tray[i]!=b.order():continue
            g.quest.serve(i)
            break
        check(b.sold.size()==j+1,"sale")
        check(b.restore(b.save_data()),"replay")
        spend(.492)
        if requested:
            var item=g.crowd.transfer[-1]
            var foil=item.leaves[0].get_node_or_null("Postage"+str(code))
            check(is_instance_valid(foil),"on the wax paper")
            p.stage=item.paper.global_position
            var near=g.lens.cam.near
            g.lens.cam.near=.021
            await shot("fold"+str(j),item.paper.global_basis.orthonormalized()*Vector3(-.269,.147,.423),Vector3.UP*.017,35.)
            g.lens.cam.near=near
        if g.taste.active:g.back()
        spend(.337)
    spend(1.643)
    check(g.mode=="field" and b.phase==b.CLOSED,"after sale")
    await view("banner")
    var kept=not "miss" in flags or "allstamps" in flags
    check(g.posthouse.slots[code-1].visible==kept,"post office wall")
    spend(3.82)
    h.press(KEY_B)
    h.press(KEY_V)
    spend(.527)
    await view("reply")
    h.press(KEY_B)

func run():
    flags=OS.get_cmdline_user_args()
    prefix="postmark"
    step=.053
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
        if option.begins_with("code="):code=int(option.substr(5))
        if option.begins_with("day="):late=int(option.substr(4))
        if option.begins_with("fps="):step=1./float(option.substr(4))
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    h=g.hands
    b=g.book
    f.skip()
    g.touch="touch" in flags
    h.pad="pad" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    history()
    await note()
    await make()
    if bad==0:await sales()
    print("Checked issue ",code," • days ",late," • ",calls," observations • ",bad," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
