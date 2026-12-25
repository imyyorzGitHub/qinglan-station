extends "res://tests/parlour.gd"
## Repeated commands during a handover, mixed pointers and the
## shoulder-button undo. Drive the normal input path.
const PAD_KEYS=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]

func joy(which):
    for held in [true,false]:
        var event=InputEventJoypadButton.new()
        event.device=0
        event.button_index=which
        event.pressed=held
        keys.read(event)

func on_keyboard(code,down):
    var event=InputEventKey.new()
    event.keycode=code
    event.pressed=down
    keys.read(event)

func choose_pad(to):
    # Prove reachability from every possible controller focus. Then
    # drive the shortest route from the actual cursor through input.
    var old=a.focus
    var via=[]
    for j in 9:
        var visited={j:[]}
        var queue=[j]
        while queue:
            var n=queue.pop_front()
            for button in PAD_KEYS:
                a.focus=n
                a.focused=true
                joy(button)
                if a.focus in visited:continue
                visited[a.focus]=visited[n]+[button]
                queue.append(a.focus)
        check(visited.size()==9,"all reachable "+str(j)+" "+str(visited.keys()))
        if old==j and to in visited:via=visited[to]
    a.focus=old
    for button in via:joy(button)
    check(a.focus==to,"to "+str(to))

func play_case():
    joy(JOY_BUTTON_RIGHT_STICK)
    step(.729)
    check(keys.pad and a.focused and a.focus==a.nearest(),"controller starts on nearest")
    await photo("anchor")
    choose_pad(0)
    joy(JOY_BUTTON_A)
    if not wait_until("land",func():return a.host.task=="place" and a.host.hand>=0,6.746):return
    joy(JOY_BUTTON_LEFT_SHOULDER)
    step(.213)
    check(a.reverse_later,"finish lower")
    if not still():return
    check(b.tealights==[-1,-1,-1] and not a.history,"undo just as she reaches the table")
    for target in [0,1,8]:
        choose_pad(target)
        joy(JOY_BUTTON_A)
        if not still():return
    check(b.tealights==[0,1,8],"three")
    step(.82)
    joy(JOY_BUTTON_BACK)
    check(a.phase=="notes" and a.inspect_slot==8,"view to book")
    joy(JOY_BUTTON_DPAD_RIGHT)
    check(a.sheet==1,"other page")
    joy(JOY_BUTTON_BACK)
    check(a.phase=="play","shut book")
    choose_pad(1)
    joy(JOY_BUTTON_A)
    if not wait_until("free",func():return a.host.task=="" and a.host.hand==1,5.):return
    choose_pad(4)
    sample()
    check(a.shadowed()==4 and a.s.anticipated==24,"only the third cup loses light")
    await photo("bring")
    joy(JOY_BUTTON_LEFT_SHOULDER)
    if not still():return
    check(b.tealights==[0,1,8] and a.history.size()==3,"cancel same")
    choose_pad(8)
    joy(JOY_BUTTON_A)
    if not wait_until("hold",func():return a.host.task=="" and a.host.hand==2,5.):return
    on_keyboard(KEY_W,true)
    step(.827)
    on_keyboard(KEY_W,false)
    step(.222)
    var where=a.host.v.position
    check(a.host.hand==2 and a.host.task=="","carry while walking")
    joy(JOY_BUTTON_B)
    on_keyboard(KEY_S,true)
    step(.647)
    on_keyboard(KEY_S,false)
    if not still():return
    check(b.tealights==[0,1,8],"don't strand lamp after cancel "+str(where))
    g.touch=true
    keys.pad=false
    keys.joy=-1
    step(.526)
    # Lifting the first ring on a table [1,2,9] loses no light at all.
    var here=a.pad_screen(0)
    var to=a.pad_screen(5)
    keys.down(5,here,false,true)
    keys.drag(5,to,to-here)
    step(.226)
    check(a.dragging and a.shadowed()==0 and a.s.anticipated==56,"light kept")
    await photo("common")
    keys.up(5,to,true)
    check(not a.loaded() and not a.dragging and a.desired_lamp<0,"released outside")
    here=a.pad_screen(1)
    to=a.pad_screen(3)
    keys.down(3,here,false,true)
    keys.drag(3,to,to-here)
    step(.243)
    check(a.shadowed()==0,"retains third seat")
    to=a.pad_screen(4)
    keys.drag(3,to,to-a.pad_screen(3))
    step(.214)
    check(a.shadowed()==4,"loses only seat 3")
    check(Plan.count(a.prediction_base()|a.s.anticipated)==6,"preview includes the loss")
    await photo("dimmer")
    keys.up(3,to)
    if not still():return
    check(b.tealights==[0,4,8],"changed")
    keys.press(KEY_Z)
    if not still():return
    check(b.tealights==[0,1,8],"restored")
    tap(a.pad_screen(1))
    if not wait_until("carry",func():return a.host.hand>=0,4.):return
    check(a.host.hand==1,"chosen")
    keys.press(KEY_T)
    if not still():return
    check(a.last_guide[0]==-1 and b.tealights[1]!=1,"assist with lamp in hand")
    keys.press(KEY_T)
    if not still():return
    check(a.solved,"two steps")
    keys.press(KEY_1+b.tealights[0])
    if not wait_until("interrupt",func():return a.host.hand>=0,8.):return
    var before_move=b.tealights.duplicate()
    resume("left hand")
    check(g.saved.tealights==before_move and g.saved.downstairs,"snapshot")
    keys.invoke("parlour@leave")
    step(.743)
    check(g.mode=="field","outside")
    keys.press(KEY_6)
    if not stage("play"):return
    step(.732)
    check(a.s.hot==255 and not a.loaded() and b.tealights==before_move,"reopen with three lamps")
    await photo("returned")

func run():
    await set_scene()
    await arrive()
    if a.phase=="play":await play_case()
    print("Tongs ",frames," frames ",checks," checks ",failures," failures ",route)
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(failures!=0))
