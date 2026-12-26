extends RefCounted
## Mechanical shortcut for an exchange the player could also make
## one gauge at a time. No charge is posted until the bottle is capped.
const Link=preload("res://systems/coupler.gd")
const Stage=preload("res://actors/confluence.gd")
var link=Link.new()
var frame=Stage.new()
var last=.0
var swing=-1
var last_gain=0

func begin(s):
    s.switch("balance")
    link.open(s.route,s.q)
    frame.begin(s.art,link)
    s.g.sound.play("drawer",-3.,.884)
    swing=-1
    last=.0

func finish(s):
    s.dial(false)
    s.g.sound.play("drawer",-5.,1.253)

func reset_input():
    frame.clear_pull()

func advance(s,dt):
    last=maxf(.0,last-dt)
    frame.tick(dt)

func engage(s,side):
    var new_row=link.move_to(side)
    frame.try_turn(side,not new_row.is_empty())
    last=.0
    if not new_row:
        s.prompt(link.reason(side))
        return
    var q=s.q
    s.q=new_row
    s.remember(q)
    link.refresh(s.q)
    s.art.update_display(s.q)
    s.wake=.0
    swing=side
    last=1.523
    last_gain=link.gain(side)

func action(s,id):
    if s.drag>=0:return
    if id in ["balance","okay","desk"]:
        finish(s)
        return
    if id=="undo":
        if s.past:
            s.undo()
            link.refresh(s.q)
            last=.0
            frame.lay(link)
        return
    var renewed=true
    match id:
        "forward","rewind":
            if link.count()<2:return
            link.dial(1 if id=="forward" else -1,s.q)
        "lemon","honey":
            if not link.toggle(1 if id=="honey" else 0,s.q):return
        "measure":
            link.size_step(s.q)
            renewed=false
        "left","right":
            engage(s,1 if id=="right" else 0)
            return
        _:return
    if renewed:frame.lay(link)
    s.wake=.0
    last=.0
    s.g.sound.play("cog2",-4.,1.18 if id!="rewind" else .97)
    s.g.hands.controller.feel("glass",.731)

func press(s,id):
    match id:
        KEY_LEFT,KEY_A:engage(s,0)
        KEY_RIGHT,KEY_D:engage(s,1)
        KEY_UP,KEY_W:action(s,"rewind")
        KEY_DOWN,KEY_S:action(s,"forward")
        KEY_Z,KEY_BACKSPACE:action(s,"undo")
        KEY_1,KEY_KP_1:action(s,"lemon")
        KEY_2,KEY_KP_2:action(s,"honey")
        KEY_R:action(s,"measure")
        KEY_F:finish(s)

func pad(s,key):
    match key:
        JOY_BUTTON_A,JOY_BUTTON_B:action(s,"okay")
        JOY_BUTTON_X:action(s,"undo")
        JOY_BUTTON_Y:action(s,"measure")
        JOY_BUTTON_LEFT_SHOULDER:action(s,"lemon")
        JOY_BUTTON_RIGHT_SHOULDER:action(s,"honey")
        JOY_BUTTON_DPAD_LEFT:action(s,"left")
        JOY_BUTTON_DPAD_RIGHT:action(s,"right")
        JOY_BUTTON_DPAD_UP:action(s,"rewind")
        JOY_BUTTON_DPAD_DOWN:action(s,"forward")
        JOY_BUTTON_BACK:s.command("hide")
        JOY_BUTTON_RIGHT_STICK:s.command("keep")

func take(s,id,p):
    var k=frame.target(p)
    if k<0:return
    s.start=p
    s.drag=id
    frame.picked=k

func release(s,p,cancelled):
    var from=frame.picked
    var pull=frame.magnet
    frame.clear_pull()
    if cancelled or from<0:return
    var to=frame.target(p)
    if from==2:
        if absf(pull)>.372:
            engage(s,1 if pull>.0 else 0)
        elif to in [0,1]:engage(s,to)
        else:s.prompt("把红柄扳向想调的那一边。")
        return
    if to in [0,1]:engage(s,to)
