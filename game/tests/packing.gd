extends "res://tests/passage.gd"
## Porters can leave and come back while an iron is hot. Drive the table
## by touching the props themselves, including a cancelled drag over the tray.
var job
var mouse=false
func finger(point,down,id=7):
    if not mouse:
        super.finger(point,down,id)
        return
    var ev=InputEventMouseMotion.new() if down==-1 else InputEventMouseButton.new()
    ev.position=point
    if down==-1:ev.relative=point-cursors.get(id,point)
    else:
        ev.button_index=MOUSE_BUTTON_LEFT
        ev.pressed=down==1
    keys.read(ev)
    cursors[id]=point
func to_table():
    step(.371)
    await button("canal")
    for j in ceili(23./dt):
        if g.mode=="cater":break
        step(dt)
    job=g.provisions
    if not check(g.mode=="cater","back to table"):return false
    step(1.149)
    check(job.stage=="idle","ready")
    return true
func apply_lid():
    await button("bench@1")
    step(.734)
    if not check(job.stage=="work" and job.kind==1,"open iron"):return
    await render()
    var handle=job.screen(job.tools.handle())
    finger(handle,1)
    check(job.hands_id!=-1 and not job.drag,"grab lid")
    for n in 12:
        finger(handle+Vector2(-4.6,18.)*(n+1),-1)
        step(.053)
        if n==6:await photo("down")
    finger(handle+Vector2(-56.,216.),0)
    step(1.104)
    check(job.stage=="idle" and job.cooking(),"iron latched")
func crank():
    await button("bench@0")
    step(.818)
    if not check(job.stage=="work" and job.kind==0,"open mixer"):return
    await render()
    var hub=job.screen(job.tools.spinner.global_position)
    var hand=hub+Vector2(116.,.0)
    finger(hand,1)
    check(job.hands_id!=-1,"grab crank")
    for n in 37:
        hand=hub+Vector2.from_angle((n+1)*PI/8.)*116.
        finger(hand,-1)
        step(.052)
        if n==21:await photo("circle")
    finger(hand,0)
    step(1.286)
    check(job.stage=="idle" and job.filled(0),"cup ready "+str(job.ticket))
func drag_dish(k,interrupt=false):
    await render()
    var from=job.screen(job.marker(k))
    var to=job.screen(job.tools.tray.global_position)
    var prev=job.packed.size()
    finger(from,1)
    if not check(job.stage=="drag","pick up "+str(k)+" at "+str(from)+" "+g.ui.hit_at(from)):return
    for i in 10:
        finger(from.lerp(to,(1.+i)/10.),-1)
        step(.038)
    step(.251)
    check(job.above,"align tray")
    await photo("hold"+str(k))
    if interrupt:keys.up(100 if mouse else 7,to,true)
    else:finger(to,0)
    step(1.01)
    if interrupt:check(job.packed.size()==prev and job.filled(k),"cancel safely")
    else:check(job.packed.size()==prev+1 and job.packed.back()==k,"packed "+str(k))
func run():
    flags=OS.get_cmdline_user_args()
    prefix="grip"
    headless=DisplayServer.get_name()=="headless"
    dt=.059
    mouse="mouse" in flags
    for opt in flags:
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    await boot()
    g.touch=not mouse
    for j in [3,2,1]:check(Cargo.add(b,j),"stock")
    check(Cargo.dock(b),"on land")
    var initial=b.tender
    g.sync()
    g.banner_time=.0
    step(.794)
    await photo("land")
    if not await to_table():
        end_trip()
        return
    await apply_lid()
    await crank()
    await drag_dish(0,true)
    await drag_dish(0)
    await button("back")
    step(.541)
    var cooking=b.catering.duplicate(true)
    if not await transfer("field"):
        end_trip()
        return
    g.touch=not mouse
    check(cooking[0]==b.catering[0] and cooking[0]==[0],"packed drink")
    check(absf(cooking[3]-b.catering[3])<.003 and b.catering[3]>0.,"hot iron")
    if not await to_table():
        end_trip()
        return
    step(1.346)
    await photo("saved")
    await drag_dish(1)
    await button("bench@0")
    step(.426)
    if not headless:await button("press_tool",3.811)
    else:
        check(job.grab(7,Vector2.ZERO,"press_tool"),"hold handle")
        step(3.811)
        job.release(7,Vector2.ZERO,false)
    step(1.723)
    check(job.stage=="idle" and job.filled(0),"tap & hold")
    await drag_dish(0)
    if not check(job.completed(),"ready to serve "+str(job.ticket)):
        end_trip()
        return
    check(b.tender==initial and job.overlap>.409,"no early payout")
    await button("packnow")
    step(5.169)
    check(b.tender==initial+14 and b.shipments==1,"payout")
    await button("tally")
    check(job.drawer,"replay")
    await button("loadtest@11")
    check(g.ui.sample_pair==Vector2i(3,2),"too much")
    await photo("excess")
    await button("tally")
    await button("packnow")
    check(g.mode=="field","home")
    step(.841)
    await button("ledger")
    await photo("book")
    await button("freightbook")
    check(g.modal=="cargo","journal open")
    await button("loadtest@8")
    check(g.ui.sample_pair==Vector2i(0,2),"trial")
    keys.press(KEY_RIGHT)
    check(g.ui.sample_pair==Vector2i(1,2),"select")
    keys.press(KEY_LEFT)
    keys.press(KEY_LEFT)
    check(g.ui.sample_pair==Vector2i(0,2),"clamp")
    await photo("compare")
    await button("back")
    check(g.modal=="ledger","parent")
    g.back()
    await transfer("field")
    check(b.tender==initial+14 and b.last_run==[2,2,1] and b.catering.is_empty() and b.crates.is_empty(),"history unaffected")
    print("Re-opened ",reloads," saves across ",presses," button events. Mouse ",mouse,". Real drawing ",not headless)
    end_trip()
