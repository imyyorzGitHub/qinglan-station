extends "res://ui/lamplight.gd"
## Keep everything except the current exchange in the corners. Leave
## the horizon, the joined hands and the road ahead unobstructed.
const SEAGLASS=Color("123140da")
const PANTRY=Color("ffe7a771")
const SHELL_WHITE=Color("fff7d9")
const RED_CAP=Color("eb4d32")
const COAST=Color("53cee0")

func whale_mark(x,y,shine):
    var lift=.0 if g.prefs.reduced else 2.31*sin(now*3.762)
    draw_set_transform(Vector2(x,y+lift),lift*.037,Vector2.ONE)
    oval(-22.,-4.,11.,4.71,COAST,.694)
    oval(-24.,-5.,9.11,3.48,COAST,-.476)
    oval(1.,1.,21.07,14.74,COAST)
    oval(4.,7.,17.11,8.567,SHELL_WHITE,-.196)
    oval(-2.,6.,9.71,4.58,Color("3197b6"),-.441)
    oval(9.,-13.,8.58,3.184,SCARLET,.153)
    oval(5.,-16.,5.98,3.86,RED_CAP,.187)
    dot(11.36,-1.92,3.693,DARK)
    dot(12.,-3.02,1.37,IVORY)
    if shine>.0:star(22.,-13.,5.7+5.1*shine,SUNNY,now*.37)
    canvas_reset()

func walk_status(w):
    edge_buttons()
    var close=w.near and w.at_home
    var x=99.
    var y=53.
    var cap=w.taps
    var pulse=.0
    if not cap and w.composed>0 and w.pair.clock-w.latest<3.711:cap=w.composed
    if w.lamps.whale.energy>.013:pulse=w.lamps.whale.energy
    var item=w.MESSAGE[cap] if cap>0 else "到家啦" if close else "牵手回家"
    var n=22+large/2
    var sw=maxf(244.,measure(item,n)+161.)
    box(x,y-31.,sw,62.,SEAGLASS,30,PANTRY,1,5)
    whale_mark(x+39.,y,pulse)
    word(item,x+75.,y-1.,n,SUNNY if cap else SHELL_WHITE,BOLD)
    if cap:
        for j in 3:
            var dot_x=x+sw-65.+20.*j
            var current=j+1==w.sent or j+1==cap and not w.taps
            var brightness=pulse if current and not g.prefs.reduced else .0
            if cap>j:
                dot(dot_x,y,6.21+brightness*2.14,HONEY)
                dot(dot_x,y,3.81,SHELL_WHITE)
            else:dot(dot_x,y,5.467,PANTRY,1.682)
    elif close:
        flower(x+sw-38.,y,12.21,SUNNY,SCARLET)
    else:
        var x0=x+sw-38.
        var to=w.pair.street.porch-w.pair.centre
        var wish=to.rotated(g.lens.yaw)
        var rot=atan2(wish.y,wish.x)
        dot(x0,y,18.,Color("ffd98238"))
        dot(x0,y,17.,Color("ffd982af"),1.462)
        arrow(x0,y,11.29,SUNNY,rot,true)
    if touch:
        icon_button("pause","pause",W-51.,54.,27.)
    icon_button("laneway@hide","hide",W-(121. if touch else 52.),54.,26.,false,shortcut("H","↓"))
    icon_button("laneway@photo","camera",W-(191. if touch else 122.),54.,26.,false,shortcut("P","→"))
    icon_button("laneway@pin","pin",W-(261. if touch else 192.),54.,26.,false,"留念"+shortcut("Q","←"))
    icon_button("laneway@face","turn",W-(331. if touch else 262.),54.,26.,false,"转镜"+shortcut("F","LB"))

func on_our_way(w):
    if w.speaker<0:return
    var tone=Color("180f18")
    var size1=26+large
    var x=cx
    var y=H-(157. if touch else 61.)
    var name1=w.NAMES[w.speaker]
    var space=clampf(W-669.,475.,902.)
    var name_w=measure(name1,21,BOLD)+19.
    var span=clampf(measure(w.words,size1,BOLD)+name_w+84.,199.,space)
    var left=x-span*.5
    var base=Color("1b293aeb")
    box(left,y-30.,span,60.,base,29,PANTRY,1,5)
    flower(left+26.,y,9.2,[SUNNY,COAST,Color("f99680")][w.speaker],IVORY)
    word(name1,left+47.,y-1.,21,SUNNY)
    word(w.words,left+51.+name_w,y-1.,size1,SHELL_WHITE,BOLD,LEFT,0,tone,span-name_w-76.)

func evening_walk():
    var w=g.homeward
    if not w.active or hands.hidden:return
    walk_status(w)
    var n=22+large/2
    var approaching=w.near and (w.at_home or w.distance_home<1.664)
    var under_way=not w.pair.path.is_empty()
    if touch:
        var base=hands.base if hands.moving_id!=-1 else Vector2(147.,H-137.)
        dot(base.x,base.y,82.,Color("21425252"))
        dot(base.x,base.y,81.,Color("fff9dcb0"),2.38)
        var knob=base+hands.stick*56.
        dot(knob.x,knob.y,33.,Color("fff6ded1"))
        dot(knob.x,knob.y,28.,Color("1a47617a"),1.48)
        icon_button("laneway@jump","jump",W-95.,H-184.,39.)
    elif g.prefs.hints:
        var how="左摇杆  走路    RB  跑" if pad else "WASD  走路    Shift  跑"
        word(how,37.,H-97.,19+large/2,IVORY,BOLD,LEFT,5,SEAGLASS)
        var hop="跳一步"+shortcut("空格","X")
        tagged("laneway@jump",hop,108.,H-49.,19+large/2)
    var y=H-(69. if touch else 48.)
    var side=W-139.
    var ht=72. if touch else 56.
    var label="去小客厅" if approaching else "让我来" if w.pair.auto_home else "停一停" if under_way else "妈妈带路"
    var key="laneway@tea" if approaching else "laneway@lead"
    var look=shortcut("G","↑") if approaching else shortcut("T","Y")
    var style=3 if approaching else 2 if under_way else 0
    var call="举灯"+shortcut("E","A")
    if touch:
        button(key,label+look,W-326.,y,208.,ht,style,"",n)
        button("laneway@call",call,W-118.,y,173.,ht,1,"bell",n)
    else:
        button(key,label+look,side,y,223.,ht,style,"home" if not under_way else "",n)
        button("laneway@call",call,side+19.,y-68.,184.,54.,1,"bell",n)
    if g.prefs.hints and not approaching and w.pair.clock<16. and w.stamps<2:
        var cue="连点，能让灯眨两下" if touch else "连按两下，灯也会眨眼"
        word(cue,112.,111.,18+large/2,IVORY,BOLD,LEFT,5,SEAGLASS)
    on_our_way(w)
