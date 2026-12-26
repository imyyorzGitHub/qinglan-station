extends "res://ui/ledger.gd"
## A little railway atlas. Permanent place names live on the watercolour,
## invitations in the right-hand margin. The walking line uses the same
## points as the path followed outside.
const Foldout=preload("res://systems/atlas_page.gd")
const LAGOON=Color("166177")
const TERRA=Color("be4d2d")
const HARVEST=Color("dea44c")
const GOLD_LINEN=Color("fff5db")
var folio=Foldout.new()
var map_labels=[]
var map_bounds=[]
var map_signature=[]
var map_houses={}

func map_key(p):
    if folio.folded or not folio.paper().has_point(p):return ""
    var best=INF
    var who=""
    for h in map_houses:
        var place=map_houses[h]
        var d=(p-place[0])/place[1]
        var n=d.length_squared()
        if n<1. and n<best:
            best=n
            who=h
    return who

func open_map():
    folio.enter(g)
    map_signature.clear()
    map_houses.clear()

func map_step(dir):
    if g.modal!="map":return ""
    var key=hands.tab
    var action="map_flag" if folio.flag!=Vector3.INF else "itinerary"
    if key=="":return action
    var start=Vector2.INF
    for t in hits:
        if t[1]==key:
            start=t[0].get_center()
            break
    if start==Vector2.INF:return action
    var best=""
    var cost=INF
    for t in hits:
        if t[1] in ["","block",key]:continue
        var d=t[0].get_center()-start
        var along=d.dot(dir)
        var across=absf(d.cross(dir))
        if along<=.5:continue
        var value=along+.6*across+1.2*across*across/along
        if value<cost:
            cost=value
            best=t[1]
    return best if best!="" else key

func fit_chart(area):
    if not folio.paper().grow(-7.).encloses(area):return false
    for earlier in map_bounds:
        if area.intersects(earlier):return false
    return true

func lettering(loc,target,kitty):
    var state=[folio.centre,loc,target,kitty,large,b.delivered]
    if state==map_signature:return
    map_signature=state
    map_bounds.clear()
    map_labels.clear()
    map_houses.clear()
    for pos in [loc,target,kitty]:
        if pos!=Vector2.INF:map_bounds.append(Rect2(pos-Vector2(20.,20.),Vector2(40.,40.)))
    map_bounds.append(Rect2(folio.centre+Vector2(-339.,-346.),Vector2(75.,95.)))
    if b.delivered:
        for j in 3:
            var p=folio.at(g.hero.UPDRAFTS[j])
            map_bounds.append(Rect2(p-Vector2(24.,24.),Vector2(48.,48.)))
    # These ellipses are the painted silhouettes, never the walking targets.
    var art_sites={"home":[-34.,-41.,46.,37.],"source":[-146.,-157.,19.,22.],"light":[198.,110.,22.,38.],
        "mill":[-172.,-86.,39.,28.],"tower":[51.,-154.,32.,37.],"apricot1":[-134.,4.,42.,21.],
        "dock":[26.,223.,23.,64.],"platform0":[-249.,-13.,23.,24.],
        "platform1":[10.,-233.,23.,16.],"platform2":[252.,99.,24.,25.],
        "petals":[119.,-31.,31.,32.],"postoffice":[-217.,72.,32.,27.]}
    for key in art_sites:
        var id=folio.label(key)
        if id not in folio.catalogue:continue
        var t=art_sites[key]
        map_houses[id]=[folio.centre+Vector2(t[0],t[1]),Vector2(t[2],t[3])]
    for row in folio.names:
        var station=row[0].begins_with("platform")
        var id=folio.label(row[0])
        var pref=folio.centre+Vector2(row[2],row[3])
        var n=19+large/2 if station else 23+large/2
        var span=measure(row[1],n,SONG)+(38. if station else 24.)
        var half=Vector2(span*.5,22.)
        var nearest=pref
        var cost=INF
        for u in range(-7,8):
            for v in range(-6,7):
                var shift=Vector2(u*15.,v*16.)
                var spend=shift.length_squared()
                if spend>=cost:continue
                var at=pref+shift
                if not fit_chart(Rect2(at-half,half*2.)):continue
                nearest=at
                cost=spend
        var rect=Rect2(nearest-half,half*2.)
        map_labels.append([id,row[0],row[1],nearest,n,rect,station])
        map_bounds.append(rect.grow(4.))

func compass(at):
    var x=at.x
    var y=at.y
    dot(x,y,26.,Color("11425560"))
    dot(x,y,24.,Color("fff1c9e8"),1.7)
    dot(x,y,20.,Color("fff1c9b1"),1.1)
    for j in 8:
        var v=Vector2.UP.rotated(j*PI*.25)
        var w=Vector2(-v.y,v.x)
        var reach=34. if j==0 else 28. if j%2==0 else 16.
        var size1=5.1 if j%2==0 else 2.86
        poly([at-w*size1,at+v*reach,at+w*size1],GOLD_LINEN)
        poly([at,at+v*reach,at+w*size1],SCARLET if j==0 else INK)
    dot(x,y,5.3,INK)
    dot(x,y,3.38,HONEY)
    middle("北",x,y-46.,17,IVORY,SONG,3,UNDER)

func track_map():
    if folio.track.size()<2 or folio.length<.72:return
    var ink=LAGOON if folio.target=="flag" else SCARLET
    var points=folio.track
    stem(points,Color("683d2585"),6.)
    stem(points,Color("ffe897"),4.3)
    stem(points,ink,2.16)
    var dt=.0 if g.prefs.reduced else fposmod(now*2.63,1.47)
    while dt<folio.length:
        var p=folio.dot_at(dt)
        dot(p.x,p.y,3.42,IVORY)
        dot(p.x,p.y,2.4,ink)
        dt+=1.47

func shore_lights():
    if g.prefs.reduced:return
    for j in 19:
        var p=Vector2(-334.+fposmod(67.88*j,667.),-326.+fposmod(113.74*j,121.))
        if j%2==0:p.y+=548.
        if absf(p.x)<215.:p.x=220.*(1. if j%2 else -1.)+sin(j*657.)*63.
        p+=folio.centre
        var f=smoothstep(.48,1.,sin(now*(1.659+.049*j)+j*2.36))
        if f>.06:star(p.x,p.y,maxf(1.1,f*(3.1+.83*(j%3))),colour(IVORY,f))

func chart_labels():
    for row in map_labels:
        var hot=hover(row[0])
        var selected=folio.mark==row[1]
        var at=row[3]
        var n=row[4]
        var rect=row[5]
        var station=row[6]
        # A passer-by can stand anywhere. While one is highlighted, leave
        # their marker clear without letting hover move the hit areas.
        if folio.under in folio.catalogue and not hot and rect.grow(14.).has_point(folio.at(folio.where)):
            register(row[0],rect)
            continue
        var x=at.x
        var y=at.y
        if selected or hot:
            var fill=SUNNY if hot else GREEN
            box(rect.position.x,y-18.,rect.size.x,36.,fill,18,IVORY,1,4)
        if station:
            var u=x-rect.size.x*.5+13.
            dot(u,y,5.87,IVORY)
            dot(u,y,4.13,SCARLET)
            x+=7.
        if selected or hot:
            middle(row[2],x,y-1.,n,INK if hot else IVORY,SONG)
        else:
            middle(row[2],x,y-.8,n,LAGOON if station else INK,SONG,6,GOLD_LINEN)
        register(row[0],rect)
    if b.delivered:
        for j in 3:
            var id="wind@"+str(j)
            var p=folio.at(g.hero.UPDRAFTS[j])
            var r=19.8 if hover(id) else 17.3
            dot(p.x,p.y+2.,r+1.3,Color("16382a67"))
            dot(p.x,p.y,r+.8,IVORY)
            dot(p.x,p.y,r-1.,LAGOON if not hover(id) else TERRA)
            art("wind",p.x,p.y,11.91,IVORY)
            if j+5 not in b.letters:
                dot(p.x+13.,p.y-13.,5.83,IVORY)
                dot(p.x+13.,p.y-13.,4.46,HONEY)
            register(id,Rect2(p-Vector2.ONE*23.,Vector2.ONE*46.))

func chart_hero(p):
    var v=Vector2(sin(g.hero.body.rotation.y),cos(g.hero.body.rotation.y))
    var r=12.4
    dot(p.x,p.y+1.67,r+3.,Color("4d301f70"))
    poly([p+v*23.,p+v.rotated(1.16)*13.,p+v.rotated(-1.16)*13.],CARD)
    dot(p.x,p.y,r+1.26,CARD)
    poly([p+v*20.2,p+v.rotated(.94)*11.,p+v.rotated(-.94)*11.],SCARLET)
    dot(p.x,p.y,r-1.28,SCARLET)
    dot(p.x,p.y,4.,PARCH)

func my_island():
    var rect=folio.paper()
    var o=rect.position
    draw_texture_rect(Foldout.CARD,rect,false)
    shore_lights()
    if not folio.folded:
        var home=folio.at(g.hero.body.position)
        var goal=folio.at(q.goal_spot(q.goal))
        var pet_at=folio.at(g.pets.cat.position) if b.cat_friend else Vector2.INF
        lettering(home,goal,pet_at)
        for part in g.yard.pieces:
            var p=folio.at(part.position)
            dot(p.x,p.y,3.46,CARD)
            dot(p.x,p.y,2.39,SCARLET)
        for i in g.yard.shells.size():
            if not g.yard.shells[i].visible:continue
            var p=folio.at(g.yard.places[i])
            dot(p.x,p.y,5.4,IVORY)
            dot(p.x,p.y,4.1,TERRA)
            dot(p.x,p.y,2.28,SUNNY)
        if pet_at!=Vector2.INF and pet_at.distance_to(home)>26.:
            art("cat",pet_at.x,pet_at.y,10.77,SCARLET,CARD)
        track_map()
        chart_labels()
        var at=folio.at(folio.where)
        var bob=.0 if g.prefs.reduced else sin(now*3.8)
        if folio.flag!=Vector3.INF:
            var p=folio.at(folio.flag)
            dot(p.x,p.y,5.,LAGOON)
            dot(p.x,p.y,3.,CARD)
            art("pin",p.x,p.y-15.2,15.,LAGOON,GOLD_LINEN)
        if folio.target!="flag" and not folio.target.begins_with("air"):
            dot(at.x,at.y,16.+bob*1.6,Color("79522360"),4.7)
            dot(at.x,at.y,16.+bob*1.6,GOLD_LINEN,2.4)
            star(at.x,at.y,16.,INK)
            star(at.x,at.y,12.8,SUNNY)
        chart_hero(home)
        compass(o+Vector2(56.,71.))
    box(o.x-1.,o.y-1.,Foldout.EDGE+2.,Foldout.EDGE+2.,CLEAR,4,MUD,2)
    box(o.x+5.,o.y+5.,Foldout.EDGE-10.,Foldout.EDGE-10.,CLEAR,3,Color("ffeeccbf"),1)

func badge(kind,p):
    var x=p.x
    var y=p.y
    match kind:
        "boat":
            poly([p+Vector2(-18.,5.),p+Vector2(17.,5.),p+Vector2(10.,13.),p+Vector2(-11.,13.)],LAGOON)
            line(p+Vector2(-2.,-15.),p+Vector2(-2.,7.),PINE,2.)
            poly([p+Vector2(-5.,-11.),p+Vector2(-5.,2.),p+Vector2(-16.,2.)],HONEY)
            poly([p+Vector2(1.,-14.),p+Vector2(1.,2.),p+Vector2(14.,2.)],TERRA)
        "bike":
            for i in [-1.,1.]:
                dot(x+10.*i,y+6.,6.4,LAGOON,2.)
            stem([p+Vector2(-10.,6.),p+Vector2(-4.,-5.),p+Vector2(2.,6.),p+Vector2(-10.,6.)],SCARLET,2.)
            stem([p+Vector2(2.,6.),p+Vector2(7.,-4.),p+Vector2(-4.,-4.),p+Vector2(-6.,-9.)],SCARLET,2.)
            stem([p+Vector2(10.,6.),p+Vector2(5.,-11.),p+Vector2(10.,-11.)],LAGOON,2.)
            line(p+Vector2(-10.,-10.),p+Vector2(-2.,-10.),MUD,3.)
        "kite":
            stem([p+Vector2(-3.,4.),p+Vector2(-3.,12.),p+Vector2(-11.,10.),p+Vector2(-15.,14.)],TERRA,1.8)
            for i in [-1.,1.]:
                poly([p+Vector2(6.,-16.),p+Vector2(-3.,9.),p+Vector2(3.+12.*i,-5.+i*4.)],HONEY if i<.0 else SCARLET)
            line(p+Vector2(6.,-16.),p+Vector2(-3.,9.),IVORY,1.76)
        "pencil":
            line(p+Vector2(-8.,5.),p+Vector2(8.,-11.),PINE,8.)
            line(p+Vector2(-8.,5.),p+Vector2(8.,-11.),HONEY,4.)
            poly([p+Vector2(-14.,11.),p+Vector2(-5.,8.),p+Vector2(-11.,2.)],MUD)
            line(p+Vector2(7.,-15.),p+Vector2(12.,-10.),SCARLET,4.)
            stem([p+Vector2(-6.,13.),p+Vector2(4.,8.),p+Vector2(2.,13.),p+Vector2(15.,9.)],LAGOON,1.9)
        "post":
            box(x-9.,y-11.,18.,22.,LAGOON,4)
            oval(x,y-9.,9.,5.,LAGOON)
            box(x-12.,y+10.,24.,4.,PINE,2)
            box(x-5.,y-6.,10.,3.,GOLD_LINEN)
            art("mail",x,y+3.,5.,SUNNY,LAGOON)
        "soda":
            box(x-3.8,y-15.,7.6,11.,LAGOON,2)
            box(x-7.,y-7.,14.,21.,LAGOON,4)
            box(x-7.2,y-1.,14.4,9.,HONEY,2)
            box(x-5.,y-15.,10.,3.5,SCARLET,1)
            line(p+Vector2(-4.,-6.),p+Vector2(-4.,-1.),CARD,2.)
            dot(x+11.,y-8.,2.,LAGOON)
            dot(x+13.,y-14.,2.27,LAGOON,1.18)
        "umbrella":
            draw_arc(p+Vector2(.0,1.),15.,PI,TAU,20,LAGOON,3.,true)
            line(p,p+Vector2(.0,11.),TERRA,2.5)
            draw_arc(p+Vector2(-3.,11.),3.,.0,PI,12,TERRA,2.52,true)
            for i in 3:oval(x-10.+i*10.,y-2.,6.,5.,LAGOON)
            flower(x,y-8.,6.,IVORY,HONEY)
        "theatre":
            box(x-15.,y-10.,30.,21.,TERRA,4)
            box(x-8.,y-7.,16.,18.,PINE,4)
            box(x-17.,y+9.,34.,4.,MUD,2)
            box(x-16.,y-13.,32.,4.,HONEY,2)
            star(x,y,7.,SUNNY)
        "lamp":
            dot(x,y-7.,7.,TERRA,2.)
            box(x-10.,y-6.,20.,16.,SUNNY,6,TERRA,2)
            line(Vector2(x,y-4.),Vector2(x,y+7.),HONEY,2.5)
            star(x,y+1.,5.3,IVORY)
            box(x-10.,y-10.,20.,4.,TERRA,2)
            box(x-13.,y+9.,26.,5.,TERRA,2)
        "mail":
            art("mail",x,y,16.,LAGOON,IVORY)
            box(x+5.,y+1.,8.,10.,TERRA,1,CARD,1)
        "flower":
            flower(x,y,15.,TERRA,HONEY)
        "tenant":
            art(kind,x,y,16.,HONEY,TERRA)
        _:art(kind,x,y,15.,HARVEST,TERRA)

func invitation_row(row,x,y):
    var id=row[0]
    var hot=hover(id)
    var key=row[4] if pad else "" if touch else row[3]
    var c=SUNNY if hot else Color("f5e8c9") if id=="place@fair" else Color("fffcf1")
    box(x,y-22.,242.,44.,c,12,Color("dba353") if hot else Color("ecd6b1"),1,2)
    badge(row[2],Vector2(x+27.,y))
    var w=140. if key!="" else 174.
    word(row[1],x+57.,y-1.,21+large/2,PINE,BOLD,LEFT,0,UNDER,w)
    if key!="":
        var k=maxf(29.,measure(key,17)+10.)
        box(x+219.-k*.5,y-13.,k,26.,Color("efdfbc") if not hot else GOLD_LINEN,7)
        middle(key,x+219.,y-1.,17,MUD)
    register(id,Rect2(x,y-23.,242.,46.))

func map_footer(x):
    var y=cy+325.
    var d=folio.extra.size()
    art("pin",x+10.,y,12.9,SCARLET,CARD)
    word("小满",x+29.,y,17+large/2,MUD)
    star(x+112.,y,11.8,HONEY)
    word("目的地",x+129.,y,17+large/2,MUD)
    if b.delivered:
        art("wind",x+222.,y,12.87,LAGOON)
        word("风口",x+241.,y,17+large/2,MUD)
    var id="map_clean"
    var c=SUNNY if hover(id) else GREEN if folio.folded else PALE
    var title="显示地名" if folio.folded else "隐藏地名"
    box(x+334.,y-20.,164.,40.,c,20,LINE,1)
    middle(title+shortcut("H"),x+416.,y-1.,18+large/2,CARD if c==GREEN else PINE)
    register(id,Rect2(x+332.,y-22.,168.,44.))
    var n=(d+1)/2
    var space=6-n
    if space<=0:return
    var msg="点地名就能出发。在小路上点一下，也可以放一枚自己的图钉。"
    if b.delivered:
        msg="风里的信   %d / 3    点蓝色的风口，撑伞去接信。"%b.wind_mail()
        if b.day>1:
            msg="点站名去乘车，半路也可以跳下。" if b.wind_car else "风车坡站需要一副新风叶，带 8 枚贝币去吧。"
    if space==1:
        middle(msg,x+249.,cy+266.,18+large/2,MUD,REG,0,UNDER,486.)
    elif space>=2:
        var y1=cy+282.-space*49.
        var h=space*49.
        var dt=h*.5+y1
        if space>=4:
            var texture1=load(ALBUM[0])
            var s=Vector2(196.,110.)
            var o=Vector2(x+15.,dt-57.)
            box(o.x-8.,o.y-8.,s.x+16.,s.y+25.,IVORY,2,LINE,1,5)
            draw_texture_rect(texture1,Rect2(o,s),false)
            var ink=Color("eecc7ac4")
            box(o.x+71.,o.y-15.,57.,19.,ink,2)
            var note="风里的信" if b.delivered else "晴岚港"
            word(note,x+244.,dt-49.,28+large,GREEN,SONG)
            if b.delivered:msg=msg.trim_prefix("风里的信   ")
            para(msg,x+245.,dt-4.,242.,19+large/2,MUD,REG,29.)
        else:para(msg,x+15.,dt-11.,464.,19+large/2,MUD,REG,30.)

func map_info(x):
    var m=x+249.
    var y=cy-316.
    middle("晴岚岛",m,y,49,PINE,PEN)
    for side in [-1.,1.]:ear(m+side*111.,y+6.,1.,HARVEST,side)
    var day="第 %d 天    ·    %s"%[b.day,["清晨","上午","午后","傍晚"][clampi(int(g.hour*4.),0,3)]]
    middle(day,m,y+52.,21+large/2,MUD,SONG)
    var planned=folio.flag!=Vector3.INF
    var selected=folio.under in folio.catalogue
    box(x,cy-231.,498.,165.,Color("f7ebcb"),21,Color("e4c996"),1)
    var anchor=x+24.
    var c=GREEN if planned or selected else TERRA
    var length1="%d 米"%roundi(folio.length) if folio.length>1.1 else "就在这儿"
    var help=folio.title
    word(help,anchor,cy-196.,27+large,c,BOLD,LEFT,0,UNDER,326.)
    var free=planned or folio.move_bad
    if free:
        var id="map_clear"
        box(x+385.,cy-215.,94.,42.,SUNNY if hover(id) else CARD,21,LINE,1)
        middle("撤下",x+432.,cy-195.,19,INK)
        register(id,Rect2(x+385.,cy-215.,94.,42.))
    else:
        word(length1,x+471.,cy-196.,19+large/2,MUD,SONG,RIGHT)
    word(folio.tip,anchor,cy-157.,20+large/2,MUD,REG,LEFT,0,UNDER,450.)
    var name1="map_flag" if planned else "itinerary"
    var caption="去图钉处   "+length1 if planned else "沿路走过去"
    if not selected:
        button(name1,caption+shortcut("E","A"),m,cy-105.,365.,54.,0,"pin",22+large/2)
    else:
        var help1="松手出发" if touch else "按 A 出发" if pad else "按 E 出发" if hands.tab else "点击出发"
        middle(help1,m,cy-105.,21+large/2,GREEN,SONG)
        # Keep keyboard focus order and the size of the primary target
        # steady while a hovered neighbourhood shows its distance.
        register(name1,Rect2(m-184.5,cy-136.,369.,62.))
    var h=cy-35.
    var label="小镇的邀请" if folio.extra else "沿着海风走"
    word(label,x+3.,h,24+large/2,GREEN,SONG)
    var gift=g.pocket.available()
    var end=x+(247. if gift else 494.)
    line(Vector2(x+151.,h+1.),Vector2(end-1.,h+1.),LINE,1.43)
    star(end,h,6.,HARVEST)
    if gift:
        button("miniport","航海八音盒"+shortcut("F","START"),x+388.,h-2.,212.,43.,0,"bell",19+large/2)
    var j=0
    var compact=folio.extra.size()>12
    for row in folio.extra:
        invitation_row(row,x+256.*(j%2),cy+(6. if compact else 15.)+(46. if compact else 51.)*(j/2))
        j+=1
    map_footer(x)

func atlas():
    if folio.g==null:open_map()
    folio.centre=Vector2(cx-282.,cy)
    var hot=hands.active if hands.active else over
    if not hot and not pad and not touch:hot=map_key(hands.pointer)
    if hot in map_houses:over=hot
    folio.details(hot)
    leaf(1326.,759.,Color("fff9e9"))
    var x=cx+92.
    shade(x-9.,cy-365.,11.,730.,CLEAR,Color("7956261e"),true)
    shade(x+2.,cy-365.,21.,730.,Color("79562620"),CLEAR,true)
    line(Vector2(x,cy-362.),Vector2(x,cy+362.),Color("c6a37478"),2.4)
    my_island()
    map_info(x+32.)
