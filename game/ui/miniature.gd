extends "res://ui/timetable.gd"
## A signed card on the captain's table. The dial's four stars show
## up here as well as on the actual brass track in the model.
const KEEL=Color("71311e")
const LACQUER=Color("183f3cf5")
const TRIM=Color("f5bc65")
func cabin_button(which,x,y,on):
    var key="box@"+str(which)
    var hot=hover(key)
    var light=g.pocket.model.badge[which].visible
    var r=22. if not hot else 24.
    var c=SUNNY if on or hot else PARCH
    dot(x,y+3.,r+2.,Color("170e09b3"))
    dot(x,y,r+2.,KEEL)
    dot(x,y,r,c if light else Color("1d4943"))
    dot(x,y,r-2.,TRIM if not light else HARVEST,1.56)
    star(x,y,15. if light or on else 11.,TERRA if light else c if on or hot else Color("8ba498"))
    if light:star(x,y,6.,SUNNY)
    middle(["车站","餐车","汽水","灯鲸"][which],x,y+43.,20+large/2,c,BOLD,5,Color("431f13ef"))
    if on:
        var p=Vector2(x,y-33.)
        poly([p,p+Vector2(-7.,-9.),p+Vector2(7.,-9.)],SUNNY)
    register(key,Rect2(x-34.,y-27.,68.,87.))
func cabin_note(x,y):
    var m=g.pocket
    var note=m.note()
    var done=m.selected==m.HOME or m.model.badge[m.selected].visible
    var w=316.
    var h=313.
    # Two sheets of folded sea mail. Short ruling under each line.
    box(x-2.,y+8.,w+1.,h,Color("29180fb4"),16)
    box(x+4.,y+4.,w,h,Color("e6bd79"),13,Color("9d663c"),2)
    box(x,y,w,h,Color("fff5d9"),11,Color("e3b263"),2)
    box(x+8.,y+8.,w-16.,h-16.,CLEAR,7,Color("e9cb91"),1)
    for i in 14:
        var cl=SCARLET if i%2 else BLUE
        box(x+15.+i*20.84,y+9.,11.,4.,cl,1)
    var stamp=Vector2(x+w-45.,y+48.)
    dot(stamp.x,stamp.y+2.,21.,HONEY)
    dot(stamp.x,stamp.y,21.,SCARLET if done else GREEN)
    dot(stamp.x,stamp.y,17.6,PARCH,1.)
    art("mail" if m.selected==m.HOME else "check" if done else "pin",stamp.x,stamp.y,13.,PARCH,SCARLET if done else GREEN)
    word(note[0],x+26.,y+46.,34+large/2,PINE,PEN,LEFT,0,UNDER,w-103.)
    for j in 3:
        var row=y+92.+j*35.
        line(Vector2(x+26.,row+18.),Vector2(x+w-26.,row+18.),Color("e9d5a1"),1.)
        word(note[j+1],x+27.,row,22+large/2,INK,SONG,LEFT,0,UNDER,w-50.)
    middle(note[4],x+w*.5,y+207.,19+large/2,RUST,BOLD,0,UNDER,w-45.)
    var inner=m.selected==m.HOME or m.mechanism
    button("box@visit",m.caption()+shortcut("E","A"),x+w*.5,y+263.,258.,57.,0 if inner or m.free_to_go() else 4,"focus" if inner else "pin",23+large/2)
func miniature():
    var m=g.pocket
    if m.hidden:return
    var reduced=g.prefs.reduced
    var dark=Color("210f09db")
    var c=PARCH
    var d=Color("ffd888")
    var space=clampf((W-1440.)*.236,.0,191.)
    var edge=32.+space
    var side=W-edge
    var inside=m.close or m.mechanism
    shade(.0,.0,441.+space,H,Color("210e09b4") if inside else Color("36180a70"),CLEAR,true)
    shade(.0,.0,W,152.,Color("2d130ccc"),CLEAR)
    shade(.0,H-132.,W,132.,CLEAR,Color("2714058a"))
    var title="口袋里的晴岚"
    word(title,edge+3.,62.,46,IVORY,PEN,LEFT,5,dark)
    star(edge+318.,51.,9.,d)
    word("航海八音盒",edge+11.,116.,22+large/2,d,SONG,LEFT,4,dark)
    var route=m.count_lights()
    var label="回港" if route==4 else "%d / 4   星灯"%route
    word(label,edge+318.,116.,21+large/2,c,BOLD,RIGHT,4,dark)
    line(Vector2(edge+139.,117.),Vector2(edge+198.,117.),Color("ffdc95b8"),1.3)
    cabin_note(edge+3.,cy-208.)
    var y=cy+167.
    line(Vector2(edge+44.,y),Vector2(edge+282.,y),TRIM,2.)
    for k in 4:cabin_button(k,edge+46.+77.*k,y,m.selected==k and not m.mechanism)
    var swipe="拖动小镇，轻触一站" if touch else "十字键左右转动小镇" if pad else "A   /   D     转动小镇"
    middle(swipe,edge+160.,y+98.,19+large/2,PARCH,BOLD,4,dark)
    button("box@home",("全景" if m.selected==m.HOME and m.close else "家门口")+shortcut("Q","上"),edge+92.,H-62.,176.,52.,2,"home",19+large/2)
    button("box@gears",("收起" if m.mechanism else "机芯")+shortcut("F","下"),edge+262.,H-62.,146.,52.,2,"turn",19+large/2)
    for j in 4:
        var x=side-24.-j*79.
        var lab=["B","RB","LB","视图"][j] if pad else ["返回","拍照","灯光","隐藏"][j] if touch else ["Esc","P","L","H"][j]
        icon_button(["box@close","box@photo","box@light","box@shy"][j],["back","camera","sun","hide"][j],x,52.,28.,j==2 and m.night,lab)
    var right=side-107.
    if not inside and m.near+m.porch+m.bench<.078:
        var gear=m.crank()
        var span=m.finger_radius()
        var glow=1. if reduced else .5+.5*sin(4.*m.clock)
        var strength=1. if m.knob or m.playing else .42+.36*glow
        draw_arc(gear,span,0.,TAU,70,colour(SUNNY,strength*.82),2.3,true)
        var current=m.pos/m.Box.LEN
        draw_arc(gear,span,-PI*.5,-PI*.5+maxf(.001,current*TAU),70,PARCH,4.,true)
        var aim=gear+Vector2(.7,.71)*span
        var stop=Vector2(right-96.,H-121.)
        if stop.x>aim.x+22.:
            line(aim,stop,colour(SUNNY,.791),1.6)
            dot(aim.x,aim.y,4.6,PARCH)
    var crank="停一下" if m.playing else "再听一遍" if m.pos>=m.Box.LEN-.092 else "接着听" if m.pos>.0 else "上发条"
    var active=m.playing or m.pos>.0
    if active:
        var phase=m.pos/m.Box.LEN
        box(right-99.,H-203.,198.,11.,dark,5)
        box(right-97.,H-201.,194.*phase,7.,TRIM,3)
        star(right-97.+194.*phase,H-197.,8.4,IVORY)
    button("box@turn",crank+shortcut("空格","X"),right,H-137.,231.,63.,3,"pause" if m.playing else "play",20+large/2)
    if m.selected!=m.HOME and not m.mechanism:
        button("box@zoom",("看全景" if inside else "凑近看")+shortcut("R","Y"),right,H-61.,202.,52.,2,"focus",21+large/2)
    else:
        var guide="转动金钥匙" if touch else "X    拧动金钥匙" if pad else "也可以拖动金钥匙"
        if inside:guide="轻触画面回到全景" if touch else "B    回到全景" if pad else "点击画面回到全景"
        middle(guide,right,H-60.,19+large/2,PARCH,BOLD,4,dark)
    if m.until>m.clock:toast_label(m.notice,cx,H-63.,21+large/2)
