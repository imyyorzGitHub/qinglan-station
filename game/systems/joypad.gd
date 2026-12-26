extends RefCounted
## A second way of holding the parasol lets the right thumb stay on the
## camera stick. At the stove, half of the trigger's travel holds heat.
## No motor, speaker, or analogue input is required for an interaction.
const FEEL={
    "landing":Vector3(.226,.53,.078), "surf":Vector3(.388,.448,.106),
    "silk":Vector3(.297,.046,.066), "current":Vector3(.154,.298,.098),
    "flour":Vector3(.081,.376,.061), "nut":Vector3(.263,.127,.046),
    "tap":Vector3(.34,.182,.051), "die":Vector3(.273,.515,.079),
    "hammer":Vector3(.528,.367,.063), "coin":Vector3(.201,.033,.042),
    "gold":Vector3(.397,.129,.074), "warm":Vector3(.172,.021,.052),
    "reel":Vector3(.246,.135,.05), "glass":Vector3(.278,.073,.052),
    "try":Vector3(.295,.516,.111)
}
var g
var left=.0
var right=.0
var jumping=false
var tab_axis=Vector2.ZERO
var previous=Vector2.ZERO
var hesitate=.0
var motor=-1
var until=.0
var strength=.0
var open=false
var lifted=false
var trial=false
var trace=[]

func setup(parent):
    g=parent
    Input.joy_connection_changed.connect(changed)

func detach():
    reset()
    if Input.joy_connection_changed.is_connected(changed):
        Input.joy_connection_changed.disconnect(changed)

func changed(which,connected):
    if not connected and is_instance_valid(g) and which==g.hands.joy:
        # Otherwise an unplug during a held button can leave a fan, an
        # umbrella or a sprint stuck on indefinitely.
        reset()
        clear_buttons()
        g.hands.joy=-1
        g.hands.pad=false
        g.hands.tab=""

func clear_buttons():
    var h=g.hands
    h.pad_confirm=false
    h.pad_sprint=false
    h.pad_jump=false

func select(id):
    var h=g.hands
    if id!=h.joy:
        reset()
        clear_buttons()
        h.joy=id
    h.pad=true

func reset():
    left=.0
    right=.0
    jumping=false
    tab_axis=Vector2.ZERO
    previous=Vector2.ZERO
    hesitate=.0
    stop()

func stop():
    if motor>=0 and not trial and Input.get_connected_joypads().has(motor):
        Input.stop_joy_vibration(motor)
    motor=-1
    until=.0
    strength=.0

func feel(kind,scale=1.):
    if not g.hands.pad or g.hands.joy<0 or g.prefs.rumble<.001:return
    if g.modal!="" and not (kind=="try" and g.modal=="options"):return
    if g.prefs.reduced and kind=="warm":return
    var amp=clampf(scale,.0,1.24)*g.prefs.rumble
    if amp<.025:return
    var id=g.hands.joy
    if not trial and (not Input.get_connected_joypads().has(id) or not Input.has_joy_vibration(id)):return
    var data=FEEL[kind]
    var force=Vector2(data.x,data.y)*amp
    # One transient at a time. Do not replace a broad landing with a
    # little click from a coin on the same tick.
    if kind!="try" and force.length()<=strength and g.clock<until:return
    if trial:
        trace.append([id,kind,force,data.z,g.clock])
    else:
        Input.start_joy_vibration(id,force.x,force.y,data.z)
    motor=id
    strength=force.length()
    until=g.clock+data.z

static func stick(v,zone):
    var reach=clampf((v.length()-zone)/(1.-zone),0.,1.)
    return v.normalized()*reach

func motion(e):
    var raw=e.axis_value
    var trigger=e.axis==JOY_AXIS_TRIGGER_RIGHT or e.axis==JOY_AXIS_TRIGGER_LEFT
    if (raw>.126 if trigger else absf(raw)>maxf(.247,g.prefs.deadzone+.041)):select(e.device)
    var h=g.hands
    if e.device!=h.joy:return
    if trigger:
        var v=clampf((raw-.071)/.893,.0,1.)
        if e.axis==JOY_AXIS_TRIGGER_LEFT:
            var press=left<.483 and v>=.483
            left=v
            if press and h.pad and g.mode=="fountain" and g.modal=="" and g.fizz.pollen.available(g.fizz):
                g.fizz.command("flowerboat")
        else:
            right=v
            if right<.19:jumping=false
            if right>.432 and h.pad and not jumping and g.mode in ["field","isle"] and g.modal=="":
                jumping=true
                g.hero.jump()
    elif e.axis==JOY_AXIS_LEFT_X:tab_axis.x=raw
    elif e.axis==JOY_AXIS_LEFT_Y:tab_axis.y=raw

func fire():
    if not g.hands.pad or g.modal!="" or g.mode!="bake":return .0
    return maxf(left,right)

func field():
    if g.mode not in ["field","isle","companion","stroll","kite"]:
        open=false
        lifted=false
        return
    var h=g.hero
    if h.splash:feel("surf")
    elif h.dipped and h.landing_speed>2.5:feel("landing",clampf(h.landing_speed/7.,.55,1.19))
    elif h.pivot.stance and h.grounded and not g.prefs.reduced:feel("nut",.487)
    if h.glide>.64 and not open:
        open=true
        feel("silk")
    if h.glide<.19:open=false
    if open and h.updraft>3.38 and h.dy>.61 and not lifted and g.clock>=until:
        lifted=true
        feel("current")
    if not open or h.updraft<1.36:lifted=false

const PANELS=["pause","options","finish","help","sleep","reset"]
const DIRS=[Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]
var on_page=""
func menu():
    return g.modal in PANELS or (g.modal=="" and g.mode=="title")
func enter(before,after):
    if before not in PANELS and after not in PANELS:return
    var h=g.hands
    h.tab=""
    h.hovering=""
    on_page=""
    # Wait for another tilt each time we turn a page.
    tab_axis=Vector2.ZERO
    previous=Vector2.ZERO
    if not h.pad:return
    if after=="options":h.tab="setting@music"
    elif after=="pause":h.tab=before if before in ["options","help"] else "back"
    elif after=="reset":h.tab="back"
    elif after=="" and g.mode=="title" and before=="options":h.tab="options"
func navigate(dt):
    if not g.hands.pad or not menu():
        on_page=""
        return
    var page=g.modal if g.modal!="" else g.mode
    if page!=on_page:
        on_page=page
        previous=Vector2.ZERO
        hesitate=.0
    var axis=tab_axis
    if axis.length()<.396:
        previous=Vector2.ZERO
        return
    if axis.length()<.593:return
    var dir=Vector2(signf(axis.x),0.) if absf(axis.x)>absf(axis.y) else Vector2(.0,signf(axis.y))
    hesitate-=dt
    if dir==previous and hesitate>.0:return
    if nudge(dir):
        hesitate=.162 if dir==previous else .427
        previous=dir

func digital(key):
    if not menu():return false
    var i=[KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S,KEY_A,KEY_D].find(key)
    if i<0:return false
    nudge(DIRS[i%4])
    return true

func shortcut(button):
    if not menu():return false
    if button>=JOY_BUTTON_DPAD_UP and button<=JOY_BUTTON_DPAD_RIGHT:
        nudge(DIRS[button-JOY_BUTTON_DPAD_UP])
        return true
    if button==JOY_BUTTON_START and g.modal!="":
        g.back()
        return true
    if button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER] and g.modal=="options":
        var anchor=g.hands.tab
        var key=anchor.get_slice("@",1)
        if key in ["music","effects","dialogue","quality","speed","rumble","deadzone"]:
            var by=1 if button==JOY_BUTTON_RIGHT_SHOULDER else -1
            g.hands.setting(key,by)
            g.hands.tab=("setting@" if by>0 else "decrease@")+key
        return true
    return false

func nudge(dir):
    var h=g.hands
    var pane=g.ui
    if pane.drawn_page!=g.modal or pane.drawn_scene!=g.mode:return false
    var choices=pane.available()
    if not choices:return false
    var at=h.tab
    if at not in choices:
        if g.modal=="":at="play"
        elif g.modal=="options":at="setting@music"
        else:at="back" if "back" in choices else choices[0]
    var target=pane.across(at,dir)
    if not target:target=at
    if h.tab!=target:
        h.tab=target
        h.hovering=""
        g.sound.play("pat",-13.,1.44)
    return true
