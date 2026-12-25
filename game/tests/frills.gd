extends "res://tests/handmade.gd"
## Cut, move and share. Check that conversions, cancel, oven, order,
## tray editing and an old journal all describe the same pastry.
const Trim=preload("res://actors/trimmings.gd")
const Tale=preload("res://systems/tale.gd")
var f
var keys
var wrists=preload("res://tests/wrist.gd").new()
var gap=.0
var sample_count=0
var worst=[]

func watch(t):
    var n=ceili(t/dt)
    for frame in n:
        spend(t/n)
        if not k.handmade.active:continue
        wrists.watch(h,f.slot,f.age)
        if f.holding:
            var s=1 if f.active_side>0. else 0
            if f.hand_heat[s]>.999:
                var target=f.contact+Vector3(.009*f.active_side,.009,.001)
                var dist=f.pads[s].distance_to(target)
                sample_count+=1
                if dist>gap:
                    gap=dist
                    worst=[f.slot,f.spot,f.choice,f.age,target,f.pads[s],h.outfit]
func tap_point(point):
    press(point,true)
    spend(.059)
    press(point,false)
func button(name):
    await next_frame()
    var p=panel_point(name)
    confirm(p!=Vector2.ZERO,"button "+name)
    tap_point(p)
func place(i,j,cancel=false):
    var p=f.project(g,f.home(i)+Vector3.UP*.013)
    var target=f.project(g,f.landing(g,j)+Vector3.UP*.012)
    confirm(g.ui.hit_at(p)=="","cutter "+str(i))
    press(p,true)
    watch(.174)
    confirm(f.pointer==i,"lift "+str(i))
    for step in 8:
        move(p.lerp(target,(step+1)/8.))
        watch(.041)
        if step==3:await shot("take"+str(i))
    await shot("hold"+str(i))
    press(target,false,cancel)
    watch(.119)
    await shot("press"+str(i))
    watch(.69)
func choose(i,j):
    if touch or "mouse" in flags:
        await next_frame()
        await place(i,j)
    elif keys.pad:
        for q0 in posmod(i-f.choice,4):
            keys.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
        for q0 in posmod(j-f.spot,5):
            keys.gamepad(JOY_BUTTON_DPAD_UP,true)
        keys.gamepad(JOY_BUTTON_A,true)
    else:
        for q0 in posmod(j-f.spot,5):keys.press(KEY_R)
        keys.press(KEY_1+i)
    if not touch:
        watch(.166)
        await shot("pick"+str(i))
        watch(.286)
        await shot("rise"+str(i))
        watch(.291)
        await shot("settle"+str(i))
    watch(.791)
    confirm(b.trimmings[f.slot]==1+i+4*j,"put %d at %d in slot %d"%[i,j,f.slot])
    var item=k.slices[f.slot].get_node_or_null("Trimming")
    confirm(item and item.visible and item.get_meta("floret")==i+1+4*j,"on the pastry")
    await shot("cut"+str(i))
    if item:await shot("near"+str(i),Vector3(.017,.108,.097),k.table_spot.to_local(item.global_position),38.)

func ledger():
    var alt=b.get_script().new()
    var save=JSON.parse_string(JSON.stringify(b.save_data()))
    confirm(alt.restore(save),"kept decorations")
    confirm(alt.trimmings==b.trimmings and alt.tray==b.tray,"same recipe")
    var old=save.duplicate(true)
    old.erase("trimmings")
    confirm(alt.restore(old) and alt.trimmings==[0,0,0,0],"unmarked legacy")
    for trial in [[1,2,3],[1,2,3,4,5],[1,2,3,.42],[1,21,3,4],[-1,0,2,2],"2",null]:
        var pack=save.duplicate(true)
        pack.trimmings=trial
        confirm(not alt.restore(pack),"rejected "+str(trial))
        confirm(alt.trimmings==[0,0,0,0],"intact ledger")
    if b.tray.size()<4:
        save.trimmings[-1]=12
        confirm(not alt.restore(save),"no floating decorations")
func verify_edits():
    var t=b.get_script().new()
    confirm(t.restore(b.save_data()),"copy for test kneading")
    confirm(t.tray==[0,1,0,1] and t.trimmings==[18,3,12,9],"start with a full tray")
    confirm(t.reshape(3,1) and t.trimmings==[18,3,12,0] and t.tray==[0,0,0],"keep destination")
    confirm(t.reshape(1) and t.trimmings==[18,3,12,0] and t.tray==[0,1,0,1],"one decorated and one plain")
    confirm(t.reshape(1,3) and t.trimmings==[18,12,3,0],"carry on the one existing flower")
    confirm(t.remove(0) and t.trimmings==[12,3,0,0],"no invisible extra")
    confirm(t.change_pastry(0,1) and t.trimmings==[12,3,0,0] and t.flower_at(0)==4,"still the little whale")
    confirm(t.remove() and t.trimmings==[12,0,0,0],"last slot")
    confirm(not t.decorate(1,3) and not t.decorate(0,-1) and not t.decorate(0,21),"bad choices refused")
    confirm(t.remove() and t.trimmings==[0,0,0,0],"clean board")
    t.restore(b.save_data())
    confirm(t.pack() and not t.decorate(0,1),"lock when packed")
    confirm(t.unpack() and t.decorate(0,1),"edits allowed again")
    for recipe in 2:
        var n=Node3D.new()
        var before=t.tray[0]
        t.tray[0]=recipe
        for code in range(1,21):
            t.decorate(0,code)
            var side=0 if code<9 else 1 if code>12 else -1
            var total=0
            for s in 2:
                var half=Trim.mount(t,k.kit,n,0,null,s)
                if half:
                    total+=1
                    confirm((s==side or side==-1) and half.get_child(0).mesh.get_surface_count()>0,"visible half")
                    Trim.off(n)
            confirm(total==1+int(side==-1),"split correctly")
        t.tray[0]=before
        n.free()
func undo_and_repeat():
    var old=b.trimmings.duplicate()
    if touch:
        await button("floret@bare")
        watch(.33)
        confirm(not f.mark(g),"lift back out")
        await button("floret@undo")
        watch(1.061)
        confirm(old==b.trimmings,"one stamp back")
        var p=f.project(g,f.landing(g,f.spot))
        tap_point(p)
        watch(.614)
        confirm(b.trimmings[f.slot]==16,"tap to move")
        await button("floret@undo")
        watch(.736)
        confirm(old==b.trimmings,"undo returns to the same part of the rim")
    if "every" in flags:
        for slot in [1,2]:
            f.turn(g,slot,true)
            watch(.931)
            var count=0
            for style in range(4):
                for pos in 5:
                    f.put(g,style,pos)
                    count+=1
                    watch(1.031)
                    confirm(f.spot==pos and b.flower_at(slot)==style+1 and b.trimmings[slot]==pos*4+style+1,"contact at every mark")
                    if pos%2==0:await shot("at%d%d%d"%[slot,style,pos])
            for j in count:f.undo(g)
            watch(1.1)
            confirm(old==b.trimmings,"undo twenty in a row")
    var frozen=b.trimmings.duplicate()
    var p=f.project(g,f.home(1))
    press(p,true)
    move(f.project(g,f.landing(g,0)))
    watch(.111)
    g.panel("pause")
    var age=f.elapsed
    watch(.488)
    confirm(f.elapsed==age,"pause stops the hands")
    g.back()
    press(here,false,true)
    watch(.212)
    confirm(b.trimmings==frozen and k.handmade.id==-1,"pointer cancellation")
func finish_test():
    print("frills ",checked," checks ",errors," failed")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if errors else 0)
func run():
    await ready_board()
    keys=g.hands
    f=k.handmade.flowers
    keys.press(KEY_V)
    confirm(not k.handmade.active,"wait for dough")
    for i in 4:
        q.mixing(i%2)
        spend(1.011)
        if i==0:await shot("one")
    await next_frame()
    await shot("four")
    if touch:await button("frills")
    elif keys.pad:keys.gamepad(JOY_BUTTON_RIGHT_STICK,true)
    else:keys.press(KEY_V)
    watch(.965)
    confirm(k.handmade.active and k.handmade.state=="floret" and f.slot==3,"into close-up")
    if not k.handmade.active:
        await finish_test()
        return
    await shot("start")
    confirm(b.fruit()==0 and b.dough()==0,"offcuts only")
    for i in 4:
        if i>0:
            if touch:await button("floret@right")
            elif keys.pad:keys.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
            else:keys.press(KEY_RIGHT)
            watch(.891)
        confirm(f.slot==(i+3)%4,"turn")
        if i==0 and touch:
            await place(0,1,true)
            confirm(not b.trimmings[3],"cancel")
        await choose(i,[2,4,0,2][i])
    ledger()
    verify_edits()
    await undo_and_repeat()
    confirm(g.prints.where()==f.LABEL,"named photo")
    if touch:await button("floret@done")
    elif keys.pad:keys.gamepad(JOY_BUTTON_Y,true)
    else:keys.press(KEY_E)
    watch(.842)
    await shot("tray")
    confirm(not k.handmade.active and b.trimmings==[18,3,12,9] and b.tray==[0,1,0,1],"back on the tray")
    confirm(b.projected()==2*(b.price(0)+b.price(1)),"unchanged prices")
    wrists.summary()
    confirm(wrists.count>100 and wrists.bend<56.,"keep wrists supple")
    confirm(sample_count>18 and gap<.011,"pinch holds the cut-out")
    print("Grip ",gap," m ",worst,"  n ",sample_count)
    await finish_test()
