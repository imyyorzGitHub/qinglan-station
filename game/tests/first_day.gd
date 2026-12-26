extends SceneTree
## Integration test. No teleports, no free goods. Reach every important set
## using the same guide, character, cash and kitchen as a player would.
const Game=preload("res://main.gd")
var g
var book
var controls
var q
var failed=false
var track=[]
var dt=1./18
var recipe=0
var mode=""
var movie=false
var prefix="story"
var pictures=[]
var args
var day_limit=1
var checkpoints=0
var joined=0
func _initialize():
    call_deferred("start")
func start():
    args=OS.get_cmdline_user_args()
    for arg in args:
        if arg.begins_with("prefix="): prefix=arg.substr(7)
        elif arg.begins_with("recipe="): recipe=int(arg.split("=")[1])
        elif arg.begins_with("days="): day_limit=int(arg.split("=")[1])
        elif arg.begins_with("art="): pictures=arg.split("=")[1].split(",")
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
    spend(.97)
    await capture("title")
    controls.press(KEY_ENTER)
    if not require(g.mode=="chat","new chapter"): return
    spend(1.331)
    await capture("breeze")
    controls.press(KEY_E)
    spend(.711)
    await capture("empty")
    spend(3.39)
    if not require(not g.film.porch.active and g.mode=="chat","tried the bell"): return
    for n in 5:
        spend(1.27)
        await capture("intro"+str(n))
        controls.press(KEY_ENTER)
        if g.mode=="chat" and g.film.number==n: controls.press(KEY_ENTER)
    if not require(book.introduced and g.mode=="field","opening chat"): return
    spend(1.1)
    await capture("first")
    spend(2.8)
    await capture("lane")
    if args.has("cat"):
        q.seek("cat",true)
        for i in 170:
            g.advance(dt)
            if g.mode=="act": break
        if not require(g.mode=="act","found cat"): return
        spend(1.)
        await capture("pet")
        spend(3.)
    var attempt=0
    while attempt<124 and not failed:
        attempt+=1
        await run_leg()
        if g.modal=="finish":
            await capture("ending")
            if "tea" in args:
                await teatime()
                if failed:return
            elif day_limit>1:g.back()
            if day_limit==1: break
            spend(.52)
        if g.modal=="sleep":
            if not require(book.home and book.phase==book.CLOSED,"day ready"): return
            await capture("sleep")
            controls.press(KEY_ENTER)
            spend(2.4)
        if book.day>1 and book.phase==book.CLOSED and book.day>=day_limit: break
    if not require(book.home and book.phase==book.CLOSED and book.day==day_limit,"completed"): return
    if not require(joined>=55,"clasp checked"): return
    print("PASS ",book.day," days, ",book.seconds,"s, ",book.steps," steps, first tray ",book.first_bake," quality ",book.first_quality,", shells traded ",book.trades,", saved ",checkpoints," times")
    g.sound.stop_all()
    await create_timer(.167).timeout
    quit()
func report():
    return "%d %s[%s] %s/%s %.1fm, p=%s nav=%s auto=%s needed=%s toast=%s"%[book.day,g.mode,g.modal,book.contract(),q.current,q.distance,g.hero.body.position,g.hero.moving_to,q.auto_tag,q.point(book.contract()),g.toast]
func require(condition,msg):
    if condition: return true
    if not failed: print("FAIL ",msg," ",report())
    failed=true
    quit(1)
    return false
func capture(id):
    if not (id in pictures or "*" in pictures): return
    for n in 2: await process_frame
    await RenderingServer.frame_post_draw
    var target=ProjectSettings.globalize_path("res://../build/"+prefix+"-"+id+".png")
    root.get_texture().get_image().save_png(target)
    print("Captured ",id)
func spend(t):
    var n=maxi(1,ceili(float(t)/dt))
    for _i in n:
        g.advance(t/n)
        if g.mode=="film" and g.film.animation=="end" and g.film.timer>1.09:
            var distance=g.hero.body.hand_contact().distance_to(g.crowd.where("lan").hand_contact())
            require(absf(distance-.034585)<.002,"hand contact")
            joined+=1
func check_save(name):
    if failed: return
    g.save_game(false)
    var data=JSON.parse_string(JSON.stringify(g.saved))
    var b=Game.Book.new()
    if not require(b.restore(data),"JSON restore "+name): return
    if not require(b.trimmings==book.trimmings,"same cut-outs "+name):return
    if not require(b.contract()==book.contract() and b.dough()==book.dough() and b.fruit()==book.fruit() and b.tender==book.tender and b.earned==book.earned,"invariant "+name): return
    checkpoints+=1
func run_leg():
    if DisplayServer.get_name()=="headless": await process_frame
    spend(.51)
    if not require(g.mode=="field" and g.modal=="","can walk"): return
    var key=book.contract()
    print("Visit ",report())
    track.append(key)
    if track.size()>4 and track.slice(-4)==[key,key,key,key] and key!="shell":
        require(false,"repeating objective")
        return
    controls.press(KEY_T)
    var start=g.clock
    var frames=0
    while g.hero.moving_to and g.mode=="field" and g.clock<start+30.:
        g.advance(dt)
        frames+=1
        if frames%63==0 and book.day==1: await capture("walk"+key+str(frames/63))
    spend(.52)
    if g.mode=="field" and key==book.contract() and not g.hero.moving_to and not key.begins_with("apricot") and g.modal=="":
        print("Arrived ",report())
        if q.current==key: controls.press(KEY_E)
    check_save("arrived at "+key)
    if g.mode=="film" and g.film.animation=="reunion":
        spend(.58)
        await capture("gather")
        spend(1.91)
        await capture("hug")
        spend(g.film.duration-g.film.timer+.196)
        if not require(g.mode=="chat","welcomed"): return
    if g.mode=="chime":
        await capture("hang")
        controls.press(KEY_SPACE)
        spend(1.08)
        if not require(g.chime.step==1,"bell attached"): return
        await capture("tied")
        for i in 3:
            controls.press(KEY_SPACE)
            spend(.441)
            if not require(g.chime.count==i+1,"strike "+str(i)): return
            await capture("strike"+str(i))
            spend(.852)
        spend(1.128)
        if not require(book.rang and g.mode=="chat","bell answered"): return
    match g.mode:
        "chat":
            var tag=g.film.id
            var n=0
            while g.mode=="chat" and n<14:
                spend(1.36)
                await capture(tag+str(n))
                g.film.advance()
                n+=1
            if g.mode=="film":
                var cut=g.film.animation
                spend(.99)
                await capture(cut+"1")
                spend(1.04)
                await capture(cut+"2")
                spend(2.41)
                await capture(cut+"3")
                spend(3.11)
            check_save(tag)
        "sluice":
            await capture("puzzle")
            for i in [0,1,1,2]:
                controls.press(KEY_1+i)
                spend(.41)
                check_save("water")
                if i==0: await capture("running")
            if not require(g.mode=="film","flow"): return
            spend(.71)
            await capture("water")
            spend(1.22)
            await capture("wheel")
            spend(2.1)
            await capture("pond")
            spend(2.1)
        "prep":
            await capture("baker")
            controls.press(KEY_1)
            spend(.37)
            controls.press(KEY_BACKSPACE)
            spend(.27)
            if not require(book.tray.is_empty(),"undo a pie"): return
            var sequence=[[0,1,0,1],[1,1,1,1],[0,0,0],[1,1,0,1]][posmod(recipe+book.day-1,4)]
            for i in sequence:
                if "hand" in args:
                    await roll_by_hand(i)
                    if failed:return
                else:
                    controls.press(KEY_1+i)
                    spend(.381)
                check_save("recipe")
            if "flowers" in args:
                controls.press(KEY_V)
                spend(.697)
                if not require(g.galley.handmade.state=="floret","copper moulds"):return
                for j in sequence.size():
                    controls.press(KEY_RIGHT)
                    spend(.637)
                    var flower=[2,1,4,3][j]
                    controls.press(KEY_1+flower-1)
                    spend(.417)
                    await capture("lift"+str(j))
                    spend(.788)
                    check_save("crimp")
                    await capture("shaped"+str(j))
                    if not require(book.flower_at(j)==flower,"placed "+str(j)):return
                controls.press(KEY_E)
                spend(.717)
            await capture("choosing")
            controls.press(KEY_ENTER)
            spend(.66)
            if not require(book.phase==book.PACKED and g.mode=="field","packed"): return
            if "flowers" in args and not check_tray():return
            await capture("packed")
            if "trayvisit" in args and book.day==1:
                await visit_street("lin")
                if failed:return
        "bake":
            for _i in 351:
                if g.mode!="bake": break
                if g.galley.temp<.62: controls.keys[KEY_SPACE]=true
                else: controls.keys.erase(KEY_SPACE)
                if _i==44: await capture("heat")
                g.advance(dt)
            controls.keys.erase(KEY_SPACE)
            if not require(book.phase==book.BAKED and book.warmth==3 and g.mode=="field","baked"): return
            spend(.71)
            if "flowers" in args and not check_tray():return
            await capture("out")
        "counter":
            for j in book.tray.size():
                for _i in 522:
                    g.advance(dt)
                    if g.crowd.can_serve() and q.sold_time<=.0: break
                if not require(g.crowd.can_serve(),"queue reached counter"): return
                spend(.15)
                await capture("customer"+str(j))
                var units=book.remaining_slots()
                var prior=book.tender
                var k=book.order()
                for x in units:
                    if book.tray[x]!=k: q.serve(x)
                if not require(book.tender==prior,"wrong product"): return
                for x in units:
                    if book.tray[x]==k:
                        controls.press(KEY_1+book.tray.size()-1-x)
                        break
                if not require(book.tender-prior==book.price(k),"received price"): return
                spend(.48)
                await capture("thanks"+str(j))
                if "flowers" in args:
                    var index=book.sold[-1]
                    var answer=preload("res://systems/tale.gd").FLOWERS[q.last_key][book.flower_at(index)-1]
                    print("Cut-out ",index," ",q.last_name," ",q.welcome)
                    if not require(answer==q.welcome,"a guest remembers "+str(index)):return
                    if j==0:
                        spend(1.328)
                        await capture("firstgift")
                        spend(1.721)
                        await capture("bite")
                check_save("transaction")
            spend(2.08)
            await capture("sold")
            if not require(book.phase==book.CLOSED and g.mode=="field","close window"): return
            if "postmark" in args and book.day==1:
                await visit_street("pu")
                if failed:return
        "loft":
            await capture("loft")
            controls.press(KEY_T)
            spend(3.88)
            if not require(g.modal=="sleep","bedtime"): return
        "field":
            spend(.43)
            if key.begins_with("apricot"): await capture("tree"+str(book.got_fruit()))
            elif key=="mill": await capture("flour")
    if g.modal=="" and not require(g.mode=="field","leg "+key): return
    check_save("after "+key)

func teatime():
    print("Tea invitation at ",g.hero.body.position)
    controls.invoke("teagarden")
    print("Selected ",g.tea.pitch," from ",g.hero.body.position)
    for i in 241:
        spend(.112)
        if not g.hero.moving_to:break
    if not require(g.mode=="garden","walk to the shore"):return
    spend(1.89)
    print("Walked to ",g.hero.body.position)
    await capture("shore")
    controls.press(KEY_E)
    spend(1.186)
    if not require(g.mode=="tea" and book.table_at()>=0,"pick a spot"):return
    if "flowers" in args and book.sold:
        var code=book.trimmings[book.sold[-1]]
        for item in g.tea.service.pieces:
            var flower=item.get_node_or_null("Trimming")
            if not require(flower and flower.get_meta("floret")==code,"half a flower"):return
    await capture("seat")
    for i in 4:
        if not require(g.tea.task==i and not g.tea.running,"ready at "+str(i)):return
        controls.press(KEY_E)
        spend(1.316)
        await capture("tea"+str(i))
        spend(4.26)
    if not require(10 in book.letters,"letter under the cloth"):return
    check_save("picnic")
    spend(8.)
    await capture("tie")
    controls.press(KEY_ESCAPE)
    spend(1.32)
    if not require(g.mode=="field" and g.nav.navigable(g.hero.body.position,.255),"back on the sand"):return
    check_save("shore")

func check_tray():
    var n=0
    for cake in g.hero.body.carry.get_children():
        if cake.get_meta("model","") not in ["Pie","Roll"]:continue
        var result=cake.get_node_or_null("Trimming")
        if not require(result and result.visible and result.get_meta("floret")==book.trimmings[n],"decoration "+str(n)):return false
        n+=1
    return require(n==book.tray.size(),"still on the tray")
# All the way from the orchard to the till, including each hand gesture.
func roll_by_hand(product):
    var m=g.galley.handmade
    var n=book.tray.size()
    var fruit=book.fruit()
    controls.press(KEY_SPACE)
    controls.keys[KEY_SPACE]=true
    spend(2.978)
    controls.keys.erase(KEY_SPACE)
    if not require(m.state=="pick" and book.fruit()==fruit,"knead before committing"):return
    controls.press(KEY_F)
    controls.press(KEY_1+product)
    spend(1.713)
    if not require(m.lace.taking and m.lace.ready,"ready to shape"):return
    if not require(book.tray.size()==n+1 and book.tray[n]==product and book.fruit()==fruit+product-2,"fruit count"):return
    check_save("on the board")
    for key in ([KEY_W,KEY_D] if product==0 else [KEY_S]):
        controls.keys[key]=true
        spend(.472 if product==0 else .913)
        await capture("hands"+str(n)+"-"+OS.get_keycode_string(key))
        spend(.631)
        controls.keys.erase(key)
        spend(.347)
    spend(1.68)
    require(not m.active and g.galley.slices[n].visible,"hand shaped pastry delivered")
    print("On the tray ",book.tray," with ",book.fruit()," apricots left")

func visit_street(who):
    var key="say_"+who
    var p=g.crowd.people[who]
    var f=g.film
    var post=f.palms
    var c=book.tender
    var before=book.contract()
    var express=who=="pu"
    var limit=g.clock+22.5
    while g.clock<limit:
        g.advance(dt)
        if p.pacing() or p.holding>.0 or not key in q.zones:continue
        if not express or post.looked:break
    print("Neighbour ",who," • ",p.actor.position," ",report()," ",p.pacing()," ",p.holding," ",g.visits.talk_time)
    if not require(key in q.zones and not p.pacing(),"talk to "+who):return
    if express:
        if not require(post.looked and g.visits.talk_time>.0,"returns to the shop"):return
        spend(.572)
        await capture("calling")
    if express and q.current==key:
        controls.press(KEY_E)
    elif not require(q.seek(key,true),"visit"):return
    spend(.354)
    while g.mode=="field" and g.clock<limit+9.:g.advance(dt)
    spend(.437)
    if not require(g.mode=="chat" and f.partner==who and post.active==express,"conversation"):return
    if not express:
        if not require(f.strip.size()==3 and f.strip[0][4] in ["flat","basket","scrap","one_apricot"],"a resource was used"):return
    for j in range(1,17):
        if g.mode!="chat":break
        spend(1.91)
        await capture("note"+who+str(f.number))
        controls.press(KEY_E)
        if f.number==2 and post.active and post.committed:
            for _k in 19:
                g.advance(dt)
                if post.stamped:
                    await capture("five")
                    break
            if not require(post.stamped and post.miss<.002,"postmark"):return
            check_save("stamp")
            spend(1.681)
    if not require(g.mode=="field" and book.contract()==before and book.tender==c,"ordinary route intact"):return
    if not express and not require(g.hero.body.vessel=="Pan" and g.hero.body.desired_load,"carried tray"):return
    if express and not require((post.DUST in book.tutorial)==("hand" in args),"flour remembered"):return
    spend(.817)
    check_save("neighbour")
