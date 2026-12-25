extends "res://systems/correspondence.gd"
## One or two fingers on the letter case, thumbstick and right orbit.
## A single press can always complete writing, steering and landing.
var soft_key=""

func back():
    g.hands.hidden=false
    if phase=="":return
    if alarm:
        leave()
        return
    if phase in ["choose","welcome","wall"] or received:
        leave()
        return
    reset_input()
    hide_effect()
    alarm=true
    g.sound.soaring=.0

func return_post():
    g.panel("ledger")
    g.page=3
    g.ui.postage_index=wall_index

func auto_flight(via):
    spin.pause=false
    var n=Route.SIGHT if via and not road.stamp else Route.HOME
    if n==road.auto or (n==Route.HOME and road.auto==Route.FLYBY):
        road.cancel_pilot()
        notify("自己来飞",1.557)
    else:
        road.pilot(n)
        notify("先去"+Route.PLACES[road.place] if n==Route.SIGHT else "白糖认路，回邮局。",1.843)
    play("little",-4.116,1.187)

func zoom(by):
    if phase=="wall":survey=by>0
    elif phase=="fly" and not alarm:
        spin.camera.zoom(pow(1.137,by))

func pause():
    spin.pause=not spin.pause
    play("focus",-4.276,1.171)

func angle():
    spin.camera.change()
    play("pat",-5.,1.216)
    notify(spin.camera.LABELS[spin.camera.index],1.57)

func wall_pick(at):
    var best=123456.
    var which=-1
    for j in 4:
        var pos=office.slots[j].global_position
        var cam=g.lens.cam
        if cam.is_position_behind(pos):continue
        var mid=cam.unproject_position(pos)
        var rim=cam.unproject_position(pos+Vector3.UP*.187)
        var u=mid.distance_to(at)
        if u<mid.distance_to(rim) and u<best:
            best=u
            which=j
    return which

func letter_hit(at):
    var paper1=desk.box1.under_cursor(at,.0)
    if paper1==Vector3.INF:return false
    var off=paper1-desk.PIN
    return absf(off.x)<.091 and absf(off.y)<.059

func pin(j):
    wall_index=posmod(j,4)
    survey=false
    play("tap_shell",-6.71,1.227)

func press(key):
    if phase=="" or g.modal!="":return
    var confirm=key in [KEY_ENTER,KEY_KP_ENTER,KEY_E]
    if key==KEY_ESCAPE:
        back()
        return
    if alarm:
        if key==KEY_X:leave()
        elif confirm:alarm=false
        return
    if key==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    if key in [KEY_P,KEY_Q]:
        g.picture(key==KEY_Q)
        return
    var number=key-KEY_1 if key>=KEY_1 and key<=KEY_4 else -1
    var x=-1 if key in [KEY_A,KEY_LEFT] else 1 if key in [KEY_D,KEY_RIGHT] else 0
    var y=-1 if key in [KEY_W,KEY_UP] else 1 if key in [KEY_S,KEY_DOWN] else 0
    match phase:
        "wall":
            if number>=0:pin(number)
            elif x or y:pin(wall_index+x+2*y)
            elif key in [KEY_V,KEY_B]:return_post()
            elif key in [KEY_R,KEY_SPACE]:survey=not survey
            elif confirm:leave()
        "welcome":
            if confirm or key==KEY_SPACE:waiting_for_input=true
        "choose":
            if number>=0:select(number+1)
            elif x or y:select(code+x+2*y)
            elif key==KEY_R:select(code+1)
            elif confirm or key==KEY_SPACE:seal()
        "stamp","write","fold":
            if confirm or key==KEY_T:assist()
            elif phase=="write" and key==KEY_SPACE:by_hand+=.143
        "written":
            if confirm or key==KEY_SPACE:fold_letter()
            elif key==KEY_Z:choose()
        "hello","receive":
            if key in [KEY_C,KEY_SPACE]:pet()
            elif confirm:fasten(phase=="hello")
        "fly":
            if key==KEY_T:auto_flight(false)
            elif key==KEY_V:auto_flight(true)
            elif key==KEY_SPACE:boosting=.4
            elif key==KEY_SHIFT:braking=.253
            elif key==KEY_R:pause()
            elif key==KEY_F:angle()
            elif key in [KEY_MINUS,KEY_KP_SUBTRACT]:zoom(1)
            elif key in [KEY_EQUAL,KEY_KP_ADD]:zoom(-1)
            elif confirm:
                spin.pause=false
                if not road.request():notify("回南风邮局",1.92)
        "read":
            if received and (confirm or key==KEY_SPACE):
                leave()
            elif received and key in [KEY_B,KEY_V]:
                wall_index=code-1
                return_post()
            elif received and key==KEY_R:
                say(pu,reply,3.087)

func down(id,where,alt=false,tag=""):
    if alarm:return false
    if tag in ["postal@boost","postal@brake"] and phase=="fly":
        push=id
        pointer=tag
        return true
    if tag!="":return false
    if alt or phase=="fly" and spin.pause:
        if phase=="fly":
            turn=id
            screen=where
            return true
        return false
    if finger!=-1:
        if phase=="fly":
            turn=id
            screen=where
            return true
        return false
    finger=id
    origin=where
    last=where
    if phase=="choose":
        taken=desk.box1.pick(where)
        if taken>=0:select(taken+1)
    elif phase=="write":
        by_hand=.171
    elif phase=="fly":
        var dimensions=g.get_viewport().get_visible_rect().size
        if g.touch and (where-Vector2(144.,dimensions.y-142.)).length()<101.:
            origin=Vector2(144.,dimensions.y-142.)
            steer=((where-origin)/61.).limit_length()
        else:steer=Vector2.ZERO
    return true

func drag(id,where):
    if id==turn:
        spin.camera.orbit((where-screen)*Vector2(.0071,.0056))
        screen=where
        return
    if id!=finger:return
    var drift=where-last
    last=where
    var reach=where-origin
    match phase:
        "choose":
            if taken>=0 and reach.length()>11.:carrying=true
        "fly":
            var side=61. if g.touch else 109.
            if reach.length()>side*1.637:
                origin=where-reach.normalized()*side*1.637
            steer=(reach/side).limit_length()
        "write":
            by_hand=minf(.583,by_hand+drift.length()*.0045)
        "written":
            if reach.length()>63.:fold_letter()
        "hello","receive":
            if drift.length()>.93 and nuzzle<=.0:pet()

func up(id,where,cancelled=false):
    if id==push:
        if not cancelled:
            if pointer=="postal@brake":braking=.157
            else:boosting=.28
        pointer=""
        push=-1
    if id==turn:turn=-1
    if id!=finger:return
    finger=-1
    carrying=false
    var pick=taken
    taken=-1
    steer=Vector2.ZERO
    if cancelled or alarm:return
    var d=origin.distance_to(where)
    match phase:
        "wall":
            var j=wall_pick(where)
            if j>=0:pin(j)
            elif d<7.:survey=true
        "choose":
            if pick>=0:
                select(pick+1)
                if d>11. and letter_hit(where):seal()
            elif letter_hit(where):seal()
        "write":by_hand=.0
        "welcome":waiting_for_input=true
        "hello","receive":
            if d<17.:pet()
        "written":fold_letter()

func pad(button):
    if button==JOY_BUTTON_B:
        back()
        return
    if alarm:
        if button==JOY_BUTTON_X:press(KEY_X)
        elif button==JOY_BUTTON_A:press(KEY_E)
        return
    match button:
        JOY_BUTTON_A:press(KEY_E)
        JOY_BUTTON_X:press(KEY_SPACE)
        JOY_BUTTON_Y:press(KEY_Z if phase=="written" else KEY_T if phase in ["stamp","write","fold","fly"] else KEY_V if phase in ["wall","read"] else KEY_R)
        JOY_BUTTON_LEFT_SHOULDER:press(KEY_V if phase=="fly" else KEY_C)
        JOY_BUTTON_RIGHT_SHOULDER:
            if phase!="fly":press(KEY_Q)
        JOY_BUTTON_RIGHT_STICK:press(KEY_F)
        JOY_BUTTON_LEFT_STICK:press(KEY_R)
        JOY_BUTTON_BACK:press(KEY_H)
        JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN:
            var v=button-JOY_BUTTON_DPAD_UP
            if phase=="fly":press([KEY_Q,KEY_P,KEY_MINUS,KEY_EQUAL][v])
            else:press([KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT][v])

func command(tag):
    if tag=="yard":
        if g.mode=="field" and boxes():begin(boxes())
        return
    if tag=="back":
        back()
        return
    var keys={"start":KEY_E,"auto":KEY_T,"wind":KEY_V,"home":KEY_T,"camera":KEY_F,"still":KEY_R,"replay":KEY_R,"cat":KEY_C,
        "hand":KEY_SPACE,"photo":KEY_P,"keep":KEY_Q,"hide":KEY_H,"quit":KEY_X,"resume":KEY_E,"all":KEY_R,"book":KEY_V,"undo":KEY_Z}
    if tag in keys:press(keys[tag])
    elif tag.is_valid_int() and int(tag) in [1,2,3,4]:press(KEY_1+int(tag)-1)
