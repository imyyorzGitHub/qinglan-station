extends "res://ui/theatre.gd"
## The only gauge is a small wooden reel. Clear the centre and the
## horizon. A left-hand drag steers horizontally and pays out vertically.
const BLUE_WASH=Color("0f4256ab")
const SHALLOWS=Color("183640ed")
func line_gauge(a,x,y):
    var t=a.paper.flight
    var rise=(t.reach-t.LEFT)/(t.RIGHT-t.LEFT)
    var angle=t.spindle
    var rim=Color("ffc961")
    var stroke=Color("a34a32")
    dot(x,y+3.,46.,Color("35272b72"))
    dot(x,y,45.,SHALLOWS)
    dot(x,y,44.,WAX,1.5)
    dot(x,y,38.3,Color("bd6d32"))
    dot(x,y,35.,WAX)
    for i in 6:
        var p=Vector2(x,y)+Vector2.from_angle(angle+i*PI/3.)*27.
        dot(p.x,p.y,4.,stroke)
    dot(x,y,17.3,stroke)
    dot(x,y,12.1,SHALLOWS)
    var pin=Vector2(x,y)+Vector2.from_angle(angle+.317)*24.
    line(Vector2(x,y),pin,RIM,5.)
    dot(pin.x,pin.y,6.839,SHALLOWS)
    dot(pin.x,pin.y,5.,rim)
    dot(x,y,5.4,rim)
    if rise>.001:draw_arc(Vector2(x,y),42.,-PI*.5,TAU*rise-.5*PI,52,SUNNY,4.1,true)
    var s=("%.1f 米"%t.reach)
    word(s,x+62.,y-14.,27+large/2,WAX,SONG,LEFT,4,SHALLOWS)
    if g.gain_time>.0:word("陶贝  +1",x+62.,y+18.,22+large/2,SUNNY,BOLD,LEFT,4,SHALLOWS)
    elif a.pilot!=.0:word("跟着阿珠跑",x+62.,y+18.,19+large/2,WAX,BOLD,LEFT,4,SHALLOWS)
    elif a.goal>=0:word("一起来找陶贝",x+62.,y+18.,19+large/2,WAX,BOLD,LEFT,4,SHALLOWS)
    elif touch:word("上下滑动收放线",x+62.,y+18.,19+large/2,WAX,BOLD,LEFT,4,SHALLOWS)
    else:word("放线"+shortcut("W","↑")+"    收线"+shortcut("S","↓"),x+62.,y+18.,19+large/2,WAX,BOLD,LEFT,4,SHALLOWS)
func shore_play():
    var a=g.sands
    if hands.hidden:return
    var active=a.phase=="race"
    var y=H-59.
    shade(.0,.0,W,137.,Color("0d424579"),CLEAR)
    shade(.0,H-183.,W,183.,CLEAR,Color("213737be"))
    if active:
        line_gauge(a,76.,70.)
        icon_button("pause","pause",W-54.,54.,27.)
        icon_button("flyfish@hide","hide",W-126.,54.,27.,false,shortcut("H","↓").strip_edges())
        icon_button("flyfish@pin","pin",W-198.,54.,27.,false,"挂画"+shortcut("Q","R3"))
        icon_button("flyfish@photo","camera",W-270.,54.,27.,false,shortcut("P","→").strip_edges())
        icon_button("flyfish@view","turn",W-342.,54.,27.,false,"视角"+shortcut("V","↑"))
        var text1="自己跑" if a.pilot!=.0 else "跟着阿珠"
        var get="阿珠去捡啦" if a.goal>=0 else "找陶贝"
        if touch:
            var base=hands.base if hands.moving_id!=-1 else Vector2(147.,H-147.)
            dot(base.x,base.y,83.,Color("11385445"))
            dot(base.x,base.y,79.,Color("fff9dcb2"),2.4)
            var grab=base+hands.stick*51.
            dot(grab.x,grab.y,31.,Color("fff7d9bb"))
            if hands.moving_id==-1:
                for side in [-1,1]:arrow(base.x+side*54.,base.y,11.,IVORY,PI if side<0 else .0)
                middle("放",base.x,base.y-52.,18,IVORY,BOLD,4,VELVET)
                middle("收",base.x,base.y+52.,18,IVORY,BOLD,4,VELVET)
            button("flyfish@jump","跳起来",W-146.,H-143.,197.,72.,3,"wind",25+large)
            button("flyfish@pick",get,cx+117.,y,213.,61.,2 if a.goal<0 else 4,"shell",22+large)
            button("flyfish@auto",text1,cx-117.,y,213.,61.,2,"",22+large)
        else:
            button("flyfish@auto",text1+shortcut("T","Y"),151.,y,219.,53.,2,"",22+large)
            word("左右跑"+shortcut("A D","左摇杆"),294.,y,21+large,IVORY,BOLD,LEFT,4,VELVET,238.)
            button("flyfish@jump","跳起来"+shortcut("空格","A"),cx,y,247.,63.,3,"wind",22+large)
            button("flyfish@pick",get+shortcut("F","X"),W-436.,y,213.,55.,2 if a.goal<0 else 4,"shell",21+large)
        tagged("flyfish@end","挂回线轮"+shortcut("E","B"),W-143.,y,20+large)
    else:
        icon_button("back","back",57.,54.,28.)
        middle("两条飞鱼",191.,54.,38,IVORY,PEN,5,SHALLOWS)
    if a.word_time>.0:
        var text1=a.speaker+"　"+a.words
        var width=minf(measure(text1,22+large)+72.,W-(548. if touch else 282.))
        var v=y-81. if active else y-19.
        box(cx-width*.5,v-24.,width,48.,Color("153234ab"),24)
        middle(text1,cx,v-2.,22+large,IVORY,BOLD,3,Color("1f3a3d91"),width-39.)
