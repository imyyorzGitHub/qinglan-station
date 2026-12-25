extends "res://ui/counter.gd"
## A brass course dial and the early ferry's bill of lading. The dial
## turns with the hull, independent of the camera or who has the helm.
const Freight=preload("res://systems/freight.gd")
const BRASS=Color("f9cc67")
const SEA_INK=Color("104755")
const GLASS=Color("136075e2")
const NAVY=Color("0b3541de")
func shortcut(k,j=""):
    if pad:return "  "+j if j!="" else ""
    if touch:return ""
    return "  "+k
func skiff(x,y,r,c,accent):
    var a=Vector2(x,y)
    var pole=a-Vector2(.122,.849)*r
    var heel=a+Vector2(-.122,.369)*r
    line(heel,pole,c,.094*r)
    poly([pole+Vector2(.124,.126)*r,a+Vector2(.054,.13)*r,a+Vector2(.807,.003)*r],accent)
    poly([pole+Vector2(-.117,.312)*r,a+Vector2(-.238,.163)*r,a+Vector2(-.804,.098)*r],c)
    poly([a+Vector2(-.926,.268)*r,a+Vector2(.924,.231)*r,a+Vector2(.512,.679)*r,a+Vector2(-.658,.649)*r],c)
func boating():
    var v=g.voyage
    if hands.hidden:return
    var walking=g.mode=="isle"
    var island=v.walk
    var underway=not walking and v.stage=="helm"
    var waiting=walking and island.action==""
    if walking and island.action=="counter" and island.soda.waiting:
        one_more(island.soda)
        return
    if waiting and island.shelves:
        manifest(island)
        return
    if underway and v.shoal.close_up:
        icon_button("fish","back",58.,57.,29.,false)
        tagged("hang","挂在阁楼"+shortcut("Q","RB"),cx-136.,H-54.,21+large)
        button("capture","拍照"+shortcut("P","→"),cx+122.,H-55.,217.,57.,0,"camera",22+large)
        tagged("fish","回到船上"+shortcut("F","R3"),W-149.,58.,20+large)
        return
    if underway or waiting:
        var y=60.
        icon_button("pause","pause",W-58.,y,28.)
        icon_button("hideboat","hide",W-131.,y,28.,false,"" if touch or pad else "H")
        icon_button("capture","camera",W-204.,y,28.,false,"" if touch or pad else "P")
        if underway:
            icon_button("east","turn",W-277.,y,28.,false,"视角"+shortcut("R","LB"))
        if g.banner_time<.28 and (underway or v.walk.elapsed>3.):
            tagged("hang","挂在阁楼"+shortcut("Q","RB"),W-183.,y+86.,19+large)
        if underway and v.shoal.focus>=0 and v.shoal.fish[v.shoal.focus].t<=.762:
            tagged("fish","看飞鱼"+shortcut("F","R3"),W-183.,y+145.,21+large)
        if touch:
            var base=hands.base if hands.moving_id!=-1 else Vector2(148.,H-143.)
            dot(base.x,base.y,79.,Color("113e533f"))
            dot(base.x,base.y,76.,Color("fff7d99c"),2.4)
            var stick=base+hands.stick*54.
            dot(stick.x,stick.y,31.,Color("fff7d9bb"))
            if underway and hands.moving_id==-1:
                for side in [-1,1]:arrow(base.x+side*53.,base.y,11.,IVORY,PI if side<0 else .0)
                middle("划",base.x,base.y-52.,19,IVORY,BOLD,4,UNDER)
                middle("停",base.x,base.y+52.,19,IVORY,BOLD,4,UNDER)
        if underway: at_sea(v)
        else: aground(island)
    else:
        if v.age>.462:tagged("cross","略过"+shortcut("E","A"),W-124.,H-60.,18+large)
    if v.hide_in>.0:
        var y=H-171. if underway or waiting else H-84.
        if touch and (underway or waiting):y-=51.
        if underway:y=H-65.
        var n=24+large
        var span=measure(v.message,n)+122.
        var a=smoothstep(.0,.217,v.hide_in)
        var x=(268. if touch else 46.) if underway else cx-span*.5
        box(x,y-30.,span,60.,colour(NAVY,a),25,colour(BRASS,a*.51),1)
        middle(v.who,x+48.,y,22+large,colour(SUNNY,a),BOLD)
        line(Vector2(x+88.,y-12.),Vector2(x+88.,y+12.),colour(PARCH,a*.54))
        word(v.message,x+105.,y,n,colour(IVORY,a),BOLD)
func course_dial(v,x,y):
    var s=v.sea
    var dst=s.LANDING[s.target]-s.center
    var p=Vector2(x,y)
    var gap=s.center.distance_to(s.LANDING[s.target])
    var main="harbor"
    var hot=hover(main)
    box(x,y-49.,286.,98.,NAVY,26,colour(BRASS,.68),2,6)
    var dir=Vector2.UP.rotated(s.yaw-s.bearing(dst))
    var wind=s.yaw-s.wind
    var breeze=Vector2.UP.rotated(wind)
    var near=s.port==s.target
    var at=SUNNY if hot or near else IVORY
    word(v.destination(),x+79.,y-21.,25+large,at,SONG)
    word(("靠岸" if near else "%d 米"%ceili(gap)),x+179.,y-20.,20+large,SUNNY,BOLD)
    arrow(x+265.,y-20.,8.,PARCH)
    var quill=Vector2(x+95.,y+19.)
    dot(quill.x,quill.y,16.,GLASS)
    dot(quill.x,quill.y,16.,TIDE,1.3)
    line(quill-8.*breeze,quill+7.*breeze,IVORY,2.7)
    arrow(quill.x+7.*breeze.x,quill.y+7.*breeze.y,6.,IVORY,wind-PI*.5)
    var relative=cos(wind)
    var tack="摇桨" if not s.hoist else ("顶风" if relative<-.82 else ("顺风" if relative>.736 else "侧风"))
    word(tack,x+122.,y+19.,19+large,BRASS if s.headwind>.17 else TIDE)
    var starboard="%.1f 米/秒"%s.speed
    word(starboard,x+181.,y+19.,18+large/2,IVORY,REG)
    dot(x,y+3.,70.,SHADOW)
    dot(x,y,70.,Color("8b562e"))
    dot(x,y-1.,69.,BRASS)
    dot(x,y-1.,66.,PARCH)
    dot(x,y,64.,SEA_INK)
    dot(x,y,51.,GLASS)
    dot(x,y,50.,colour(TIDE,.54),1.1)
    for j in 36:
        var q1=Vector2.UP.rotated(TAU*j/36.+s.yaw)
        var d=8.5 if j%9==0 else (6.1 if j%3==0 else 3.3)
        line(p+q1*(61.-d),p+q1*61.,PARCH if j%3==0 else TIDE,2.2 if j%3==0 else 1.)
    if not near:
        var m=p+dir*54.
        for j in 3:
            var a=p+dir*(25.+8.*j)
            dot(a.x,a.y,1.9,PARCH)
        dot(m.x,m.y,10.,DARK)
        star(m.x,m.y,11.,SUNNY)
        star(m.x,m.y,6.,PARCH)
    else:
        dot(x,y,32.,PARCH,1.5)
    var sail=Vector2(x,y-3.)
    poly([sail+Vector2(0,-21),sail+Vector2(-12,19),sail+Vector2(0,12),sail+Vector2(12,19)],IVORY)
    poly([sail+Vector2(0,-16),sail+Vector2(-8,13),sail+Vector2(0,8),sail+Vector2(8,13)],SCARLET if not hot else HONEY)
    register(main,Rect2(x-72.,y-71.,359.,143.))
func at_sea(v):
    var s=v.sea
    course_dial(v,103.,99.)
    var auto=s.traveling
    var near=s.port!=-1
    var y=H-64.
    var title="自己开" if auto else "妈妈带路"
    var action=("靠岸 · "+v.PORTS[s.port]) if near else ("收帆" if s.hoist else "升帆")
    var small=large/2
    if touch:
        button("skipper",title,W-311.,y,189.,64.,2,"",22+large)
        button("cross",action,W-120.,y,184.,64.,3 if near else 1,"",22+small)
        button("stroke","划桨",W-105.,y-98.,149.,81.,0,"",26+large)
    else:
        button("skipper",title+shortcut("T","Y"),W-569.,y,214.,55.,2,"",21+large)
        button("stroke","划桨"+shortcut("空格","X"),W-360.,y,184.,55.,0,"",21+large)
        button("cross",action+shortcut("E","A"),W-145.,y,216.,55.,3 if near else 1,"",21+small)
        if g.prefs.hints and v.hide_in<=.0 and v.lens.style<2:
            var guidance="左摇杆掌舵与减速   ·   L3 换目的地" if pad else "A D  掌舵      S  减速      M  换目的地"
            if s.headwind>.769 and not auto:guidance="顶着风了。向左或向右转一点，按住"+(" X " if pad else "空格")+"划桨。"
            word(guidance,49.,y,21+small,IVORY,BOLD,LEFT,5,NAVY)
    if s.near_rocks and v.hide_in<=.0 and not auto and not near:
        middle("小心浅滩",cx,H-168.,23+large,SUNNY,BOLD,5,NAVY)
func shipping_mark(kind,x,y,r):
    var p=Vector2(x,y)
    if kind==0:
        var a=.714
        oval(x,y,r*.721,r*.937,HONEY,a)
        oval(x,y-r*.094,r*.672,r*.882,Color("ffda50"),a)
        oval(x-r*.263,y-r*.384,r*.164,r*.312,PARCH,a)
        oval(x+.08*r,y-.811*r,.421*r,.187*r,LEAF,.366)
    elif kind==1:
        box(x-r*.709,y-r*.616,1.418*r,r*1.413,CARD,r*.264,BLUE,2)
        box(x-r*.684,y-r*.886,1.368*r,r*.343,SEA_INK,r*.171)
        line(p+Vector2(-.688,-.303)*r,p+Vector2(.67,-.303)*r,HONEY,1.8)
        flower(x,y+r*.224,r*.393,BLUE,SUNNY)
func weights(items,x,y,w,h):
    var unit=w/float(Freight.ROOM)
    var filled=Freight.weight(items)
    var j=0
    for v in items:
        var kind=Freight.type_of(v)
        var n=Freight.SIZES[kind]
        var amount=n*unit
        var offset=x+j*unit
        box(offset+2.,y,amount-4.,h,SUNNY if not kind else TIDE,h*.22)
        for piece in range(1,n):
            var mark=offset+piece*unit
            line(Vector2(mark,y),Vector2(mark,y+h),Color("28525668"))
        j+=n
    while j<7:
        box(x+j*unit+2.,y,unit-4.,h,Color("b7b4915d"),h*.22,colour(LINE,.73),1)
        j+=1
func holds(x,y):
    var priced=Freight.open(b)
    var weight=Freight.weight(b.freight)
    var cost=Freight.price(Freight.quantity(b.freight),b.day)
    var small=large/2
    box(x,y,337.,112.,NAVY,27,BRASS if hover("harbor") else colour(BRASS,.613),2,5)
    skiff(x+36.,y+35.,23.,IVORY,SUNNY)
    word("装船"+shortcut("M","L3"),x+75.,y+34.,20+small,PARCH)
    word("%d / 7 斤"%weight,x+176.,y+34.,19+small,SUNNY if weight==7 else CARD)
    art("coin",x+264.,y+34.,12.,BRASS)
    word(str(cost),x+285.,y+34.,20+small,SUNNY)
    if priced:
        weights(b.freight,x+20.,y+62.,296.,27.)
    else:
        var info="早班船的货已经齐了" if not b.crates else "镇上的货还等着做点心"
        middle(info,x+170.,y+79.,20+small,TIDE)
    register("harbor",Rect2(x,y,337.,112.))
func island_pin(a,key):
    if key=="" or key==a.current or not g.prefs.hints:return
    var cam=g.lens.cam
    var beach=a.marker(key)
    var pt=cam.unproject_position(beach)
    var ahead=not cam.is_position_behind(beach)
    var way=beach-g.hero.body.position
    var dir=atan2(way.x,way.z)-g.lens.yaw
    var screen=Vector2(sin(dir),cos(dir))
    var near=a.destination!=""
    var id="grove@"+str(a.SITES.find(key))
    var distance=ceili(way.length())
    if distance<2:return
    var light=SUNNY if hover(id) or near else PARCH
    if ahead and pt.x>61. and pt.x<W-61. and pt.y>211. and pt.y<H-121.:
        pt.y-=45.
        if not g.prefs.reduced:pt.y+=3.*sin(now*3.)
        dot(pt.x,pt.y,22.,NAVY)
        dot(pt.x,pt.y,22.,light,1.7)
        if key=="kiosk":skiff(pt.x,pt.y,16.,CARD,SUNNY)
        elif key=="lark":art("pin",pt.x,pt.y,14.,light)
        else:shipping_mark(int(key=="brine"),pt.x,pt.y,14.)
        arrow(pt.x,pt.y+29.,9.,light,PI*.5,true)
        register(id,Rect2(pt-Vector2.ONE*29.,Vector2.ONE*58.))
    elif near or key=="kiosk":
        var t=minf((cx-76.)/maxf(.011,absf(screen.x)),(cy-201.)/maxf(.011,absf(screen.y)))
        pt=Vector2(cx,cy)+screen*t
        dot(pt.x,pt.y,21.,NAVY)
        dot(pt.x,pt.y,21.,light,1.4)
        arrow(pt.x,pt.y,11.,light,screen.angle(),true)
        register(id,Rect2(pt-Vector2.ONE*31.,Vector2.ONE*62.))
    else:return
    middle("%d 米"%distance,pt.x,pt.y-39.,18,IVORY,BOLD,5,UNDER)
func aground(a):
    holds(36.,32.)
    var y=H-63.
    var n=21+large/2
    var choice=a.primary()
    island_pin(a,choice)
    var site=a.current
    var interaction=a.label(site) if site else a.label(choice)
    var next=choice if site else ""
    var bottom=W-167.
    var rate=Freight.tariff(b.day)
    var look=a.destination!=""
    if not site and not look:interaction=interaction if choice=="lark" else ("去汽水铺" if choice=="kiosk" else "去"+interaction)
    if look:interaction="走向"+("汽水铺" if choice=="kiosk" else ("盐田" if choice=="brine" else ("码头" if choice=="lark" else "柠檬树")))
    if touch:
        button("cross",interaction,bottom,y,241.,65.,0,"",24+large)
        icon_button("jump","jump",W-94.,y-112.,44.,true)
        if next and next!=site:button("skipper",a.label(next),bottom-258.,y,224.,61.,2,"",n)
    else:
        button("cross",interaction+shortcut("E","A"),bottom,y,262.,60.,0,"",23+large)
        if next and next!=site:button("skipper",a.label(next)+shortcut("T","Y"),bottom-269.,y,242.,57.,2,"",n)
        if g.prefs.hints:
            var help="1 2 3  柠檬树    N  盐田    F  汽水铺    R  回船上"
            if pad:help="十字键选树与盐田    LB  回船上    L3  装船"
            word(help,48.,y,n,IVORY,BOLD,LEFT,4,NAVY)
    if Freight.open(b):
        var tip="柠檬 2 斤卖 %d    盐花 3 斤卖 %d"%rate
        tagged("harbor",tip,205.,177.,18+large/2)
        if b.freight:
            tagged("unload@-1","卸一件"+shortcut("X","R3"),124.,232.,19+large)
    if not a.destination and not site and b.soda and Freight.open(b) and not b.freight and a.elapsed>11. and v_silent() and g.prefs.hints:
        middle("点装船，看看早班船要什么。",cx,H-154.,21+large,IVORY,BOLD,4,NAVY)
func v_silent():
    return g.voyage.hide_in<=.0 and g.toast_time<=.0
func manifest(a):
    shade(.0,.0,W,H,Color("27382c17"),Color("0a2c35ae"),true)
    var x=W-575.
    var y=cy-362.
    var items=b.freight
    var kilos=Freight.weight(items)
    var qty=Freight.quantity(items)
    var fares=Freight.tariff(b.day)
    var open=Freight.open(b)
    var n=20+large/2
    var value=Freight.price(qty,b.day)
    var remain=Freight.ROOM-kilos
    register("harbor",Rect2(0.,.0,W,H))
    box(x,y,532.,724.,PARCH,23,LINE,3,18)
    register("block",Rect2(x,y,532.,724.))
    box(x+12.,y+12.,508.,700.,CLEAR,15,LINE,1)
    skiff(x+60.,y+60.,30.,SEA_INK,SCARLET)
    word("早班船的预订",x+115.,y+56.,36,SEA_INK,SONG)
    icon_button("harbor","back",x+475.,y+55.,25.)
    var info="能做几份就收几份。回港前可以换货。"
    if not open:info="点心收到了，明天还来找你们。" if not b.crates else "面包房还有一批货。回镇先去做点心吧。"
    word(info,x+38.,y+112.,n,MUD,REG,LEFT,0,UNDER,452.)
    for j in 2:
        var line_y=y+173.+j*82.
        box(x+31.,line_y-32.,470.,67.,CARD,17)
        shipping_mark(j,x+64.,line_y,21.)
        word(Freight.ORDERS[j],x+102.,line_y-2.,22+large,SEA_INK)
        word(["一篮  2 斤","一罐  3 斤"][j],x+239.,line_y,n,MUD)
        art("coin",x+416.,line_y,14.,HONEY)
        word("× %d"%fares[j],x+439.,line_y,n,RUST)
    var filled="已装  %d / 7 斤"%kilos
    word(filled,x+39.,y+332.,23+large,GREEN)
    var right="这趟可挣 %d 枚"%value if open else "已收单"
    word(right,x+492.,y+332.,n,RUST,BOLD,RIGHT,0,UNDER,255.)
    weights(items,x+34.,y+367.,463.,22.)
    for j in 3:
        var nx=x+110.+j*155.
        var pos=y+443.
        if j>=items.size():
            box(nx-69.,pos-36.,138.,72.,CLEAR,15,LINE,1)
            middle("空位",nx,pos,n,MUD,REG)
        else:
            var id=items[j]
            var key="unload@"+str(id)
            var kind=Freight.type_of(id)
            box(nx-69.,pos-36.,138.,72.,SUNNY if hover(key) else PALE,15,LINE,1)
            shipping_mark(kind,nx-34.,pos,22.)
            middle("卸下",nx+23.,pos,n,GREEN)
            register(key,Rect2(nx-69.,pos-36.,138.,72.))
    var subtitle="选一处走过去" if open else "今天想去哪儿？"
    if open and remain<2:subtitle="想换货的话，先卸下一件。"
    word(subtitle,x+39.,y+514.,n,MUD,REG)
    if open:
        for j in 4:
            var id=1 if j==3 else j+2
            var key="grove@"+str(id)
            var has=a.available(a.SITES[id])
            var room=remain>=Freight.SIZES[int(j==3)]
            var name="盐田" if j==3 else "树 "+str(j+1)
            button(key if has and room else "",name,x+92.+j*116.,y+568.,105.,54.,(0 if j<3 else 2) if has and room else 4,"",n)
    else:
        middle("今天可以在岛上慢慢逛。",x+266.,y+569.,22,GREEN,SONG)
    button("grove@5","汽水铺"+shortcut("F"),x+143.,y+656.,211.,65.,1,"",22+large)
    button("grove@0","回船上"+shortcut("R","LB"),x+377.,y+656.,223.,65.,3,"",22+large)
func one_more(fountain):
    var count=fountain.turns
    var prompt="一人一杯。"
    if count==0:prompt="给谁多放一片柠檬？"
    elif count==1:prompt="再往另一杯里放一片吗？"
    else:prompt="两片柠檬，两根吸管。"
    middle(prompt,cx,76.,31+large,IVORY,SONG,6,UNDER)
    for j in 2:
        var x=cx+(2.*j-1.)*326.
        var ready=fountain.selected(j)
        var name="小满" if not j else "妈妈"
        var action="已加一片" if ready else "多放一片"
        var hotkey="" if ready or pad else shortcut(str(j+1))
        var id="squeeze@"+str(j)
        var width=248.+24.*large/4.
        var y=H-152.
        var bg=SUNNY if hover(id) else PARCH
        box(x-width*.5,y-31.,width,62.,NAVY if ready else bg,31,LINE,2,6)
        shipping_mark(0,x-width*.5+36.,y,18.)
        middle(name+" · "+action+hotkey,x+20.,y,20+large,IVORY if ready else INK,BOLD,0,UNDER,width-61.)
        if not ready:register(id,Rect2(x-width*.5,y-31.,width,62.))
    button("cross","碰杯"+shortcut("E","A"),cx,H-71.,215.,63.,0,"",24+large)
    if pad and count<2:middle("X  加一片",cx,H-144.,22+large,IVORY,BOLD,4,UNDER)
