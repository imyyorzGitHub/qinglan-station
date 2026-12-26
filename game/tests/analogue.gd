extends "res://tests/coals.gd"
## Exercises Godot's input events all the way through cooking, rig,
## fall, opening a parasol and reconnecting. Record outgoing motor data
## locally. This test never sends a command to a physical controller.
var kit
var joy
var device=7
var which=JOY_AXIS_TRIGGER_RIGHT
func pull(amount):
    var event=InputEventJoypadMotion.new()
    event.axis=which
    event.axis_value=amount
    event.device=device
    kit.read(event)
func button(id,pressed=true):
    var event=InputEventJoypadButton.new()
    event.button_index=id
    event.device=device
    event.pressed=pressed
    kit.read(event)
func hits(tag):
    var n=0
    for row in joy.trace:
        if row[1]==tag:n+=1
    return n
func run():
    await start()
    kit=g.hands
    joy=kit.controller
    joy.trial=true
    if "left" in flags:which=JOY_AXIS_TRIGGER_LEFT
    if "mute" in flags:g.prefs.rumble=.0
    h.warp(g.town.landmarks.oven)
    q.oven()
    step(2.4)
    check(f.lit,"live oven")
    pull(.065)
    step(.069)
    check(not kit.pad and joy.fire()==.0,"trigger noise")
    pull(1.)
    step(.834)
    check(k.temp>.53 and k.temp<.66 and f.force>.98,"hot")
    var hold=k.temp
    await snap("full")
    for i in 21:
        pull(.516+.027*sin(2.15*i))
        step(.083)
        check(absf(k.temp-hold)<.002,"hold")
    await snap("hold")
    check(f.amount<.58 and f.amount>.43,"half")
    check(hits("gold")==int(not "mute" in flags),"enter")
    pull(.18)
    step(.351)
    check(k.temp<hold-.055,"cool")
    await snap("rest")
    button(JOY_BUTTON_A)
    step(.145)
    button(JOY_BUTTON_A,false)
    check(f.force>.977 and k.temp>hold-.062,"digital override")
    button(JOY_BUTTON_START)
    check(g.modal=="pause" and joy.fire()==.0 and joy.motor<0,"pause")
    var rest=k.temp
    step(.374)
    check(k.temp==rest,"held in pause")
    button(JOY_BUTTON_B)
    check(g.modal=="" and k.working,"resume")
    pull(.86)
    step(.081)
    joy.changed(device,false)
    check(joy.fire()==.0 and not kit.pad and not kit.pad_sprint and kit.joy<0,"release all")
    device=12
    pull(.52)
    step(4.31)
    check(g.mode=="field" and b.phase==b.BAKED and b.warmth==3,"golden")
    check(f.gap<.0041 and max_arm<.417,"grip")
    which=JOY_AXIS_TRIGGER_RIGHT
    pull(.0)
    h.body.carry_object()
    h.warp(g.land.at(-.617,3.11))
    h.can_fly=true
    h.halt=.0
    step(.46)
    pull(.816)
    step(.51)
    check(joy.jumping and not h.grounded and h.glide>.39,"right trigger jump")
    step(.213)
    pull(.17)
    check(not joy.jumping,"release")
    step(.87)
    check(h.grounded,"grounded")
    check(hits("silk")==int(not "mute" in flags),"open once")
    check(hits("landing")==int(not "mute" in flags),"land once")
    check(hits("current")==0,"no column on the street")
    var pillar=h.UPDRAFTS[1]
    h.warp(g.land.at(pillar.x,pillar.z))
    step(.21)
    pull(.9)
    step(1.165)
    check(h.updraft>3.3 and hits("current")==int(not "mute" in flags),"one sustained lift")
    check(h.glide>.91,"fully open")
    joy.changed(device,false)
    step(.81)
    check(h.glide<.03 and not joy.jumping,"release canopy after disconnect")
    if "mute" in flags:
        check(joy.trace.is_empty(),"silent")
    for row in joy.trace:
        check(row[2].x>=.0 and row[2].y>=.0 and row[2].length()<.72,"strength")
        check(row[3]>.0 and row[3]<.142,"always expires")
    print("TRIGGER ",checks," checks ",fail," issues. ",joy.trace.size()," motor commands ",joy.trace.map(func(p):return p[1]))
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(fail>0))
