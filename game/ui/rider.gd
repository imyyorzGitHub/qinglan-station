extends "res://ui/diner.gd"
## The spoke points in the direction to turn the handlebars, even
## through an orbit of the camera. A tap on the dial changes the stop.
const Mail=preload("res://systems/round_sheet.gd")
const Lane=preload("res://systems/postroad.gd")
func compass_card(ride,x,y):
    var road=ride.road
    var i=ride.focus
    var d=road.distance(i)
    var gap=road.addresses[i]-ride.where()
    var aim=ride.rolling.yaw-atan2(gap.x,gap.z)
    var up=Vector2.UP.rotated(aim)
    var side=up.orthogonal()
    var p=Vector2(x+52.,y+5.)
    var until=Mail.remaining(b)
    var hot=hover("rider@next")
    var hi=SUNNY if hot else PALE
    var n=22+large/2
    box(x,y-44.,356.,96.,DINNER,51,colour(hi,.937 if hot else .644),1.77,5)
    dot(p.x,p.y,37.,GREEN)
    dot(p.x,p.y,37.,hi,2.)
    for j in 12:
        var v=Vector2.from_angle(j*PI/6.)
        line(p+v*(27. if j%3==0 else 30.),p+v*33.,hi,2.)
    if d<Lane.ZONE:
        art("bell",p.x,p.y,20.,SUNNY,GREEN)
    else:
        poly([p+up*27.,p+side*9.7,p-side*9.7],CORAL)
        poly([p-up*24.,p+side*9.7,p-side*9.7],PARCH)
        dot(p.x,p.y,4.7,GREEN)
        dot(p.x,p.y,2.28,SUNNY)
    var color=REDINK if d<Lane.ZONE or road.waiting else IVORY
    word(Lane.SITES[i],x+105.,y-15.,n+1,color,BOLD)
    var dist="到了" if d<Lane.ZONE else str(ceili(d))+" 米"
    word(dist,x+302.,y-14.,n-1,SUNNY,BOLD,RIGHT)
    var label=""
    if i==Lane.SHOP:
        if until:label="回店里   ·   还有 %d 家"%until
        else:label="骑车去兜风"
    else:
        var k=b.run_sheet[0][i]
        biscuit(k,x+118.,y+21.,13.)
        label=ride.parcels.BAG[i]+"   %d 袋     余 %d 家"%[Mail.parcel(b,i),until]
    var x0=x+(143. if i!=Lane.SHOP else 104.)
    word(label,x0,y+20.,n-2,hi,BOLD,LEFT,0,CLEAR,x+314.-x0)
    if until:
        arrow(x+328.,y+1.,8.,hi)
        register("rider@next",Rect2(x,y-44.,357.,96.))
func post_sign(ride):
    if ride.parcels.active():return
    var i=ride.reachable()
    if i<0:i=ride.focus
    if i>=Lane.SHOP:return
    var p=ride.road.addresses[i]+Vector3.UP*(1.564+.052*sin(now*4.037))
    var cam=g.lens.cam
    if cam.is_position_behind(p):return
    var q0=cam.unproject_position(p)
    if q0.x<79. or q0.x>W-79. or q0.y<149. or q0.y>H-169.:return
    if absf(q0.x-cx)<97. and q0.y>cy-129.:return
    var near=i==ride.reachable()
    var bg=SUNNY if near else PARCH
    var pen=PINE if near else INK
    var s=ride.parcels.BAG[i]+("  ·  第一百袋" if ride.parcels.cat.target==i else "")
    var w=measure(s,19)+61.
    if q0.x<w*.5+9. or q0.x>W-w*.5-9.:return
    box(q0.x-.5*w,q0.y-23.,w,43.,bg,20,GREEN,1.8,4)
    biscuit(b.run_sheet[0][i],q0.x-.5*w+22.,q0.y-2.,12.)
    middle(s,q0.x+14.,q0.y-2.,19,pen)
    arrow(q0.x,q0.y+27.,8.3,bg,PI*.5,true)
    register("rider@ring" if near else "rider@guide",Rect2(q0-Vector2(.5*w,26.),Vector2(w,61.)))
func bike_controls(ride):
    if touch:
        var base=hands.base if hands.moving_id!=-1 else Vector2(158.,H-141.)
        dot(base.x,base.y,83.,Color("173d2e4e"))
        dot(base.x,base.y,81.,Color("fff8dbbd"),2.36)
        var knob=base+hands.stick*55.
        dot(knob.x,knob.y,32.,Color("fff8dfc3"))
        dot(knob.x,knob.y,27.,Color("3164468d"),1.83)
        if hands.moving_id==-1:
            for side in [-1,1]:arrow(base.x+side*56.,base.y,10.,IVORY,PI if side<0 else .0)
            middle("蹬",base.x,base.y-57.,20,IVORY,BOLD,4,UNDER)
            middle("刹",base.x,base.y+55.,20,IVORY,BOLD,4,UNDER)
    elif g.prefs.hints:
        var words="左摇杆  骑车    RB  加速" if pad else "W 蹬车     A D 转向     S 刹车     Shift 加速"
        if ride.road.waiting:words="动一下摇杆，就能自己骑。" if pad else "按方向键，随时自己骑。"
        word(words,38.,H-51.,19+large/2,IVORY,BOLD,LEFT,5,UNDER)
    var y=H-(77. if touch else 61.)
    var h=70. if touch else 58.
    var n=22+large/2
    var near=ride.reachable()>=0
    var moving=ride.road.waiting
    var underway=ride.parcels.active()
    if not underway:
        var greet=ride.call_at()>=0
        var sing=ride.chorus.invited(ride)
        var kitten=ride.parcels.cat.present(ride)
        var label="叫风铃" if sing else ("问声早" if greet else ("送到啦" if near else "按铃"))
        if kitten:label="逗纸猫"
        button("rider@ring",label+shortcut("空格","X"),W-151.,y,243.,h,3 if near or greet or sing or kitten else 1,"bell",n+1)
        if not near:
            var name="自己骑" if moving else ("回店" if ride.focus==Lane.SHOP else "带路")
            button("rider@guide",name+shortcut("T","Y"),W-382.,y,184.,h,0 if moving else 2,"pin" if not moving else "",n)
    button("rider@leave","下车"+shortcut("E","A"),W-570.,y,153.,h,2,"",n)
    if Mail.open(b) and not underway:
        tagged("rider@next","换一家"+shortcut("F","LB"),102.,165.,20+large/2)
        tagged("rider@entrust","托给阿浦"+shortcut("X","←"),272.,165.,20+large/2)
func bicycle():
    var ride=g.milk
    if hands.hidden and not ride.answer:return
    var words=ride.fan.caption()
    if words=="":words=ride.parcels.praise()
    if words=="" and ride.tutor>.0:words=ride.label
    if ride.answer:
        shade(.0,H-248.,W,248.,CLEAR,Color("112e27ec"))
        middle("阿浦帮忙把剩下的 %d 家送完？"%Mail.remaining(b),cx,H-175.,31+large,IVORY,SONG,6,UNDER)
        middle("今早的货款已经收好。",cx,H-132.,21+large,REDINK,BOLD,5,UNDER)
        button("rider@back","我自己来"+shortcut("Esc","B"),cx-145.,H-61.,253.,63.,2,"",23+large)
        button("rider@entrust","拜托了"+shortcut("E","A"),cx+145.,H-61.,253.,63.,3,"",23+large)
        return
    if ride.ready() and ride.parcels.cat.watching:
        var cat=ride.parcels.cat
        for i in [2,0,1,3]:
            var p=g.lens.cam.unproject_position(cat.tap(i))
            var r=[53.,53.,81.,44.][i]*maxf(.86,H/810.)
            register("rider@"+["paw0","paw1","kitten","chime"][i],Rect2(p-Vector2.ONE*r,Vector2.ONE*2.*r))
        var y=H-(77. if touch else 61.)
        icon_button("pause","pause",W-55.,57.,28.)
        icon_button("hide","hide",W-127.,57.,28.)
        icon_button("capture","camera",W-199.,57.,28.,false,"" if touch or pad else "P")
        button("rider@ring","摸鼻子"+shortcut("空格","X"),W-151.,y,243.,70. if touch else 58.,3,"bell",22+large/2)
        var road="回店" if ride.focus==Lane.SHOP else "接着送"
        button("rider@guide",road+shortcut("T","Y"),W-382.,y,191.,70. if touch else 58.,2,"pin",22+large/2)
        button("rider@back","回去"+shortcut("Esc","B"),117.,y,174.,70. if touch else 58.,2,"",22+large/2)
        return
    if ride.ready() and ride.chorus.looking:
        # Keep the shutter and exit available without the route, speed,
        # address and compass covering the small paper wings.
        var y=H-(77. if touch else 61.)
        icon_button("pause","pause",W-55.,57.,28.)
        icon_button("hide","hide",W-127.,57.,28.)
        icon_button("capture","camera",W-199.,57.,28.)
        icon_button("rider@ring","bell",W-151.,y,29.)
        tagged("rider@leave","下车"+shortcut("E","A"),W-276.,y,21+large/2)
        return
    if ride.ready():
        compass_card(ride,30.,68.)
        icon_button("pause","pause",W-55.,57.,28.)
        icon_button("hide","hide",W-127.,57.,28.,false,"" if touch else "H" if not pad else "")
        icon_button("capture","camera",W-199.,57.,28.,false,"" if touch or pad else "P")
        icon_button("rider@view","turn",W-271.,57.,28.,false,"视角"+shortcut("V","↑"))
        if g.banner_time<=.0:tagged("hang","挂在阁楼"+shortcut("Q","R3"),W-137.,137.,19+large/2)
        if not ride.parcels.active():
            post_sign(ride)
            bike_controls(ride)
        elif ride.call_at()>=0:
            button("rider@ring","问声早"+shortcut("空格","X"),W-151.,H-(77. if touch else 61.),243.,70. if touch else 58.,3,"bell",23+large/2)
    if words!="" and g.toast_time<=.0:
        var corner=ride.shot.active
        toast_label(words,cx,61. if corner and W>1338. else H-(164. if touch else 133.),22+large/2,true)
