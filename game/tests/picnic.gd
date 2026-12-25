extends SceneTree
## The same neighbours walk out of the queue. Return to the window or
## finish at the table, with optional save and reload between courses.
const Game=preload("res://main.gd")
const Book=preload("res://systems/bakery.gd")
const Plan=preload("res://systems/luncheon.gd")
var g
var b
var a
var args=OS.get_cmdline_user_args()
var draw=false
var prefix="terrace"
var dt=1./28.
var failed=0
var checks=0
var trace=false
var size=4
var pics=[]
var day=2
func _initialize():call_deferred("run")
func check(ok,label):
    checks+=1
    if not ok:
        printerr("FAIL ",label)
        failed+=1
func batch():
    b.milled=true
    b.picked=[true,true,true]
    b.shaken=7
    b.fruit_bits=63
    for i in [0,0,0] if size==3 and b.day==day else [1,0,1,0]:b.add(i)
    if "flowers" in args:
        for j in b.tray.size():
            check(b.decorate(j,[9,18,3,12][j]),"press pastry")
    check(b.pack() and b.bake(3),"baked for day "+str(b.day))
func day_one():
    b.introduced=true
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    while b.day<day:
        batch()
        b.set_out()
        while b.phase==b.OPEN:
            var good=b.order()
            for i in b.remaining_slots():
                if b.tray[i]==good:
                    b.sell(i)
                    break
        if not b.home:
            b.mend()
            b.rang=true
            b.home=true
        b.dawn()
    batch()
func boot(data={}):
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.saving_disabled=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    a=g.patio
    b=g.book
    g.touch="touch" in args
    g.prefs.large="large" in args
    g.prefs.reduced="reduced" in args
    g.hands.pad="pad" in args
    if not data:
        day_one()
        data=b.save_data()
    g.saved=data
    g.play(true)
    span(1.211)
func stop():
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
func span(seconds):
    for j in ceili(seconds/dt):g.advance(dt)
func photo(tag):
    if not draw or (pics.size()>0 and tag not in pics):return
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+tag+".png")
    print("SHOT ",tag)
func copy():
    return JSON.parse_string(JSON.stringify(b.save_data()))
func state():
    var items=[]
    for person in a.people:items.append([person.key,person.step,person.wish,person.body.position])
    return [a.stage,a.seats,a.promise,b.sold,items]
func run():
    draw=DisplayServer.get_name()!="headless"
    trace="trace" in args
    for item in args:
        if item.begins_with("prefix="):prefix=item.substr(7)
        if item.begins_with("art="):pics=item.substr(4).split(",")
        if item.begins_with("day="):day=int(item.substr(4))
    if "little" in args:size=3
    if "slow" in args:dt=.083
    await boot()
    var choices=[]
    for j in Plan.PLACES.size():
        if a.room(j):choices.append(j)
    print("SITES ",choices," ",a.site)
    check(a.offered() and g.mode=="field","after the oven")
    if not a.offered():
        await stop()
        quit(1)
        return
    await photo("offer")
    if not g.hands.pad:g.hands.press(KEY_F)
    else:g.hands.invoke("luncheon")
    for j in ceili(16./dt):
        g.advance(dt)
        if g.mode=="patio":break
    print("GUIDE ",g.mode," ",g.hero.body.position," ",a.table.stand.position)
    check(g.mode=="patio","F to sign")
    if not a.active:a.start()
    span(2.981)
    await photo("start")
    var seats=a.totals.best[0].duplicate()
    for option in args:
        if option.begins_with("seats="):
            seats=[]
            for digit in option.substr(6):seats.append(int(digit))
    if trace:print("BEST ",a.totals.best)
    a.runner.track_contacts="measure" in args
    for i in size:
        if g.touch:g.hands.invoke("chair@"+str(seats[i]))
        elif g.hands.pad:
            for j in 4:
                if a.cursor==seats[i]:break
                g.hands.press(KEY_RIGHT)
            g.hands.press(KEY_SPACE)
        else:g.hands.press(KEY_1+seats[i])
        span(.677)
        await photo("walk"+str(i))
        span(1.171)
        await photo("chair"+str(i))
    span(3.047)
    print("PLACED ",state())
    check(a.settled() and a.full() and a.promise==Plan.total(b.day,seats),"all sitting")
    await photo("seated")
    if "resume" in args:
        var state1=copy()
        await stop()
        await boot(state1)
        check(g.mode=="patio" and a.seats==seats and a.settled(),"mid-seating reload")
    if "rethink" in args:
        var initial=a.seats.duplicate()
        var x=initial[0]
        var z=initial[-1]
        g.hands.press(KEY_1+x)
        await photo("rethink")
        g.hands.press(KEY_1+z)
        span(.616)
        await photo("swap")
        for j in ceili(4.919/dt):
            if a.settled():break
            g.advance(dt)
        check(a.settled() and a.seats[0]==z and a.seats[-1]==x,"exchange while watching")
        a.select(x)
        a.select(z)
        for j in ceili(5.561/dt):
            if a.settled():break
            g.advance(dt)
        check(a.settled() and a.seats==initial,"exchange back")
        a.undo()
        span(.68)
        check(not a.full(),"one back to standing")
        a.select(z)
    g.hands.press(KEY_E)
    for i in ceili(11./dt):
        if a.stage=="serve":break
        g.advance(dt)
    span(.8)
    check(a.stage=="serve","open table")
    await photo("serve")
    var income=b.tender
    var tx=range(size)
    if "reverse" in args:tx.reverse()
    for i in tx:
        if a.stage!="serve":break
        if g.touch:g.hands.invoke("chair@"+str(seats[i]))
        else:g.hands.press(KEY_1+seats[i])
        for j in ceili(5./dt):
            g.advance(dt)
            if a.runner.tempo>.0:break
        span(.78)
        if "flowers" in args:
            var code=b.trimmings[a.runner.slot]
            var cut=a.runner.hot.get_node_or_null("Trimming")
            check(cut and cut.get_meta("floret")==code,"same offcut")
            for j in 2:
                var piece=a.runner.portions[j].get_node_or_null("Trimming")
                var marked=code>=9 and code<=12 or (code<=8)==(j==0)
                check(marked==(piece!=null),"split along the diameter")
        await photo("hand"+str(i))
        span(.681)
        await photo("paid"+str(i))
        span(.988)
        await photo("bite"+str(i))
        span(1.154)
        await photo("thanks"+str(i))
        if trace:print("COURSE ",i," ",state())
        check(Plan.id_for(day,size,i) in b.sold,"one charge")
        span(.744)
        if i==tx[0] and "window" in args:
            g.back()
            g.back()
            check(g.mode=="field" and b.phase==b.OPEN and b.lunch_count==1,"fold outdoor table")
            check(Book.new().restore(copy()),"takeaway saved")
            var returned=copy()
            await stop()
            await boot(returned)
            var line=g.crowd.order_key()
            check(line!=Plan.GUESTS[i] and g.crowd.people[Plan.GUESTS[i]].line<0,"paid guest stays out")
            check(g.crowd.people[line].line==0 and g.crowd.waiting and g.crowd.can_serve(),"next customer")
            g.quest.shop()
            var safety=0
            while b.phase!=b.CLOSED and safety<size:
                for j in b.remaining_slots():
                    if b.tray[j]==b.order():
                        g.quest.serve(j)
                        break
                span(3.)
                safety+=1
            check(b.phase==b.CLOSED and b.tender==income+b.projected() and Book.new().restore(copy()),"window finishes normally")
            await stop()
            print("WINDOW ",checks," checks ",failed," fail")
            quit(int(failed>0))
            return
        if i==tx[0] and "resume" in args:
            var state2=copy()
            var coins=b.tender
            await stop()
            await boot(state2)
            check(g.mode=="patio" and a.stage=="serve" and a.seats==seats and a.settled() and b.tender==coins,"reload after 1 course")
            check(a.runner.slots.size()==size and not a.runner.slots[b.sold[0]].visible,"plate stays on table")
            if "flowers" in args:
                var n=b.sold[0]
                var id=b.trimmings[n]
                var visible_frill=false
                for part in a.table.plates[seats[i]].get_children():
                    if not part.visible:continue
                    var item=part.get_node_or_null("Trimming")
                    if item and item.get_meta("floret")==id:visible_frill=true
                check((id<=12)==visible_frill,"uneaten half still in place")
            a.request(seats[i])
            check(a.runner.guest==null and b.tender==coins,"no duplicate payment")
    print("ARM ",[a.runner.reach_error,a.runner.support_error,a.runner.bite_error])
    print("PAID ",state()," ",b.dining)
    check(a.stage=="share" and b.phase==b.CLOSED,"everyone ate")
    span(2.132)
    await photo("end")
    check(b.projected()+income==b.tender,"earnings match price list")
    check(Book.new().restore(copy()),"finished lunch saves")
    g.hands.press(KEY_B)
    span(.46)
    check(g.modal=="banquet","open notebook")
    await photo("trial")
    if g.modal=="banquet":
        var m=a.journal
        var at=m.draft.duplicate()
        var target=(m.draft[0]+1)%4
        var diff=m.predict(0,target)
        g.hands.press(KEY_1+target)
        check(m.draft[0]==target and m.total()==m.actual+diff,"try a chair")
        g.hands.press(KEY_Z)
        check(m.draft==at,"undo")
        g.hands.press(KEY_F)
        g.hands.press(KEY_H)
        await photo("model")
        check(m.total()==m.best.high and m.view and m.record==at and b.dining[1]==at,"theory remembers actual meal")
        g.hands.press(KEY_ESCAPE)
    g.hands.press(KEY_E)
    span(.711)
    await photo("goodbye")
    check(g.mode=="field" and not a.active,"home")
    for v in a.Plan.GUESTS:
        check(not g.crowd.people[v].strolling and not g.crowd.people[v].actor.seated,"free guest")
    check(not a.marked and g.nav.navigable(g.hero.body.position),"paths released")
    check(not g.fairs.after_close() or g.fairs.guest!=null,"fair still open")
    g.hands.press(KEY_B)
    g.hands.press(KEY_L)
    check(g.modal=="banquet","revisit latest record")
    g.hands.press(KEY_ESCAPE)
    check(g.modal=="ledger","return to journal")
    g.hands.press(KEY_ESCAPE)
    g.start_day()
    span(3.)
    check(b.day==day+1 and b.dining[0]==day and Book.new().restore(copy()),"persists after sleep")
    await stop()
    print("PICNIC ",checks," checks ",failed," fail")
    quit(int(failed>0))
