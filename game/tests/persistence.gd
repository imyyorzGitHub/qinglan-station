extends SceneTree
## Rebuild a fresh scene for every checkpoint. Never open the player's own slot.
const Game=preload("res://main.gd")
const Book=preload("res://systems/bakery.gd")
var file="user://save-check-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
var g
var b
var errors=0
var count=0
func _initialize():
    call_deferred("run")
func verify(ok,msg):
    if ok: return
    errors+=1
    printerr("FAILED: ",msg)
func stop():
    if not is_instance_valid(g): return
    # Let the mixer's first block start before simulating an immediate exit.
    await create_timer(.097).timeout
    g.sound.stop_all()
    await create_timer(.23).timeout
    g.queue_free()
    await process_frame
    await process_frame
func launch():
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.slot=file
    root.add_child(g)
    await g.booted
    await process_frame
    b=g.book
    g.play(not g.saved.is_empty())
    if g.mode=="chat": g.film.skip()
func checkpoint(label):
    g.save_game(false)
    var expected=b.save_data()
    var key=b.contract()
    var p=Vector2(expected.player_pos[0],expected.player_pos[1])
    await stop()
    await launch()
    verify(g.mode=="field" and b.introduced,"resumed "+label)
    verify(b.contract()==key,"destination "+label)
    verify(Vector2(g.hero.body.position.x,g.hero.body.position.z).distance_to(p)<.1,"position "+label)
    for i in Book.STORED:
        if i in ["player_pos","purchases","seconds","best_flight"]: continue
        verify(b.get(i)==expected[i],"loaded "+label+" field "+i)
    verify(g.town.clapper.visible==b.rang and g.town.ferry.visible==b.rang,"mooring "+label)
    for i in 2:verify(g.smith.hook[i].visible==(i<b.trades),"ceramic chimes "+label)
    verify(b.water==g.town.race.locked,"stream "+label)
    verify(g.hero.body.desired_load==(not b.delivered or b.phase in [b.PACKED,b.BAKED] or (b.repaired and not b.rang)),"hands "+label)
    for i in 6: verify(g.fruit.world[i].visible==b.drop_at(i),"fruit on ground "+label)
    for i in 3: verify(g.town.green.fruit[i].visible==not b.fell(i),"canopy "+label)
    verify(g.yard.pieces.size()==expected.purchases.size(),"yard "+label)
    for j in g.yard.pieces.size():
        var pos=g.yard.pieces[j].position
        var row=expected.purchases[j]
        verify(Vector2(pos.x,pos.z).distance_to(Vector2(row[1],row[2]))<.02,"location of furniture "+label)
    for i in 9: verify(g.yard.shells[i].visible==not bool(b.shell_bits & (1<<i)),"shell on beach "+label)
    for _i in 3: g.advance(.04)
    count+=1
    print(label," -> ",key,"  wallet ",b.tender,"  fruit ",b.got_fruit(),"  on counter ",b.remaining_slots())
func change_data(key,val):
    var copy=b.save_data()
    copy[key]=val
    return copy
func write(text,path=file):
    var f=FileAccess.open(path,FileAccess.WRITE)
    f.store_string(text)
    f.close()
func run():
    await launch()
    await checkpoint("carry salt bread")
    b.delivered=true
    b.gates=[0,1,1]
    g.hero.warp(g.town.landmarks.source,.3)
    await checkpoint("halfway through puzzle")
    b.water=true
    b.gates=[0,2,0]
    b.shake(0)
    b.gather(1)
    await checkpoint("second apricot first")
    b.gather(0)
    for j in [1,2]:
        b.shake(j)
        b.gather(j*2)
        b.gather(j*2+1)
    b.milled=true
    b.cat_friend=true
    b.letters=[0,3]
    b.views=[1,2]
    for i in [0,2,4,8]: b.shell(i)
    b.place(0,Vector3(-8.42,0.,22.86),.0)
    b.place(2,Vector3(-7.03,0.,21.87),.07)
    b.add(0)
    g.hero.warp(g.town.landmarks.table,.04)
    await checkpoint("first pie shaped")
    verify(b.remove(),"put ingredients back")
    for i in [0,1,0,1]: verify(b.add(i),"recipe")
    verify(b.pack(),"tray ready")
    await checkpoint("carrying dough")
    verify(b.bake(2),"bake")
    await checkpoint("hot tray")
    verify(b.set_out(),"open")
    for j in b.tray.size():
        var item=b.order()
        for k in b.remaining_slots():
            if b.tray[k]==item:
                verify(b.sell(k)>0,"serve")
                break
        if j==1:
            await checkpoint("two sales only")
            verify(g.crowd.can_serve() or g.crowd.waiting,"customers returned")
    await checkpoint("till")
    verify(b.mend(),"repair")
    await checkpoint("brass clapper in hand")
    b.rang=true
    await checkpoint("ferry")
    verify(g.crowd.people.lan.actor.visible,"mother on deck")
    b.home=true
    b.letters.push_front(4)
    await checkpoint("home")
    verify(b.dawn(),"new day")
    await checkpoint("second morning")
    verify(g.yard.remove_piece(1) and g.yard.remove_piece(0) and b.earned==4,"full refund next morning")
    var good=b.save_data()
    var before=JSON.stringify(good)
    for broken in [false,{},change_data("revision",0),change_data("day",-1),change_data("tray",[0,null]),change_data("phase",1.13),
        change_data("tender",12),change_data("player_pos",[0,0,1,false,1.,1.]),change_data("player_pos",[9e100,0,1,0.,1.,1.]),
        change_data("gates",[1,"b",2]),change_data("gates",[0,1,0]),change_data("picked",[0,0,0]),
        change_data("letters",[69]),change_data("archive",[[1,1,1,1,1]]),change_data("views",[0,0]),change_data("first_bake",[0,"Pie"]),
        change_data("purchases",[[11,1,1,1,1,1]]),change_data("purchases",[{}]),change_data("sold",["3"])]:
        verify(not b.restore(broken),"reject invalid fields")
        verify(JSON.stringify(b.save_data())==before,"failed restore must not alter play")
    var disk=b.save_data()
    var staged=b.save_data()
    staged.sequence=disk.sequence+1
    var mirror=JSON.stringify(staged)
    verify(Book.newest(disk,mirror).sequence==staged.sequence,"newer Web copy")
    verify(Book.newest(staged,JSON.stringify(disk))==staged,"newer disk copy")
    verify(Book.newest({},mirror).sequence==staged.sequence,"interrupted Web disk write")
    for corrupt in ["","{",null,12,JSON.stringify(change_data("sequence",-2)),JSON.stringify(change_data("tender",217))]:
        verify(Book.newest(disk,corrupt)==disk,"invalid mirror ignored")
    staged.erase("sequence")
    verify(Book.parse_text(JSON.stringify(staged)).sequence==0,"earlier saved games")
    verify(b.save(file) and b.save(file),"copy backup")
    write("{")
    verify(b.restore(Book.read_data(file)) and b.earned==4,"truncated primary restored")
    write('{"revision":1}')
    verify(b.restore(Book.read_data(file)) and b.earned==4,"broken schema restored")
    write('{}')
    verify(b.save(file),"save after recovery")
    verify(not Book.read_one(file+".prev").is_empty(),"good backup kept")
    write('null',file+".prev")
    verify(DirAccess.rename_absolute(file,file+".pending")==OK,"simulate interrupted rename")
    verify(b.restore(Book.read_data(file)) and b.day==2,"recover pending full save")
    await stop()
    for suffix in ["",".prev",".pending"]:
        if FileAccess.file_exists(file+suffix): DirAccess.remove_absolute(file+suffix)
    print(count," fresh scenes, isolated disk saves and invalid data, errors: ",errors)
    quit(1 if errors else 0)

