extends "res://ui/leaves.gd"
## The loft lives above the bakery. Keep the objects, and the children's
## movements, readable behind a small number of context-dependent controls.
func dialogue_line(a,y):
    if a.still<=.0: return
    var t=minf(smoothstep(.0,.197,a.still),smoothstep(.0,.227,a.span-a.still))
    y+=8.*(1.-t)
    var n=23+large
    var max_width=W-166.
    var w=minf(max_width,measure(a.line,n)+162.)
    box(cx-.5*w,y-26.,w,54.,colour(UNDER,t*.97),27,colour(PARCH,t*.52),1,4)
    word(a.name,cx-w*.5+29.,y,n,colour(SUNNY,t),SONG)
    dot(cx-w*.5+99.,y,3.,colour(PALE,t))
    word(a.line,cx-w*.5+118.,y,n,colour(IVORY,t),BOLD,LEFT,0,CLEAR,w-143.)
func home():
    var a=g.loft
    var rail=a.rail
    var end=H-54.
    if g.mode=="album":
        photo_wall()
        return
    if g.mode=="shelf":
        curios(a.gifts)
        return
    if g.mode=="station":
        railway(rail)
        return
    if g.mode=="train":
        if g.elapsed>1.14 and g.elapsed<6.47:
            var s="第 %d 节车厢     ·     %s"%( [rail.car_count(),b.fair()[0]] )
            if rail.old_badge: s="晴岚小站     ·     %s"%b.fair()[0]
            box(.0,H-126.,W,126.,Color("16312838"))
            shade(0.,H-178.,W,178.,CLEAR,Color("123733ed"))
            middle(s,cx,H-87.,23+large,IVORY,SONG,4,SHADOW)
            var caption="四份面团和六颗杏子，合起来刚好 %s 枚。"%rail.q.price(rail.q.budget)
            if g.elapsed>3.94: caption="每种面包都不比原料贵。这一炉，至多收 %s 枚。"%rail.q.price(rail.q.budget)
            middle(caption,cx,H-39.,24+large,SUNNY,BOLD,4,UNDER)
        tagged("back","跳过",W-82.,51.,20)
        return
    if g.mode=="trunk":
        outfit(a.chest)
        return
    if g.mode!="loft":
        edge_buttons()
        icon_button("capture","camera",W-57.,57.,29.)
        if g.mode=="window":
            if g.elapsed<4.46:
                middle("风从海上来，带着一点烤面包的香气。",cx,H-109.,24+large,IVORY,SONG,5,UNDER)
        if g.mode!="basket": button("back","起身" if touch else "起身  ·  "+("B" if pad else "Esc"),cx,H-47.,196.,49.,2,"",21)
        return
    button("back","下楼",95.,51.,128.,51.,2,"back",21)
    if g.salon.available():button("parlour@guide","一楼客厅"+shortcut("6"),274.,51.,191.,51.,2,"bell",21)
    icon_button("pause","pause",W-51.,51.)
    icon_button("ledger","book",W-119.,51.)
    icon_button("capture","camera",W-187.,51.)
    var walk=a.stroll
    var view=g.lens.cam
    for place in ["bed","station","shelf","window","mother","basket","trunk","album","signet"]:
        if a.close>.13: break
        if place=="bed" and b.phase!=b.CLOSED: continue
        var via=walk.action==place
        var on=walk.closest==place and walk.action==""
        var chip="attic@"+place
        var raised=hover(chip) or via
        var spot=walk.LOOK[place]
        if place=="bed": spot+=Vector3(.15,.38,.0)
        if place=="station": spot.y+=.38
        if place=="album":spot.y+=.516
        if place=="shelf": spot+=Vector3(.159,.829,.0)
        if place=="window": spot.y+=.33
        if place=="mother": spot.y+=.69
        if place=="basket": spot.y+=.311
        var p=view.unproject_position(a.place.to_global(spot))
        if p.x<.0 or p.x>W or p.y<103. or p.y>H-106.: continue
        if not via and not on and place in ["window","basket","mother"] and not raised:
            if walk.HERE[place].distance_to(walk.coord(a.h))>2.04: continue
            star(p.x,p.y,8.5+1.6*sin(now*3.4),IVORY)
            register(chip,Rect2(p.x-29.,p.y-29.,58.,58.))
            continue
        var label={"signet":"印章匣","album":"相框","bed":"休息","station":"小火车","shelf":"纪念架","window":"看海","mother":"妈妈","basket":"麦粒","trunk":"海员箱"}[place]
        p.y+=.0 if g.prefs.reduced else sin(now*2.43)*2.4
        var w=measure(label,19)+52.
        p.x=clampf(p.x,16.+w*.5,W-16.-w*.5)
        var ink=IVORY if not raised and not on else DARK
        var fill=UNDER if ink==IVORY else SUNNY
        box(p.x-w*.5,p.y-19.,w,38.,fill,19,colour(IVORY,.79),1,4)
        poly([Vector2(p.x-6.,p.y+18.),Vector2(p.x,p.y+25.),Vector2(p.x+6.,p.y+18.)],fill)
        flower(p.x-w*.5+18.,p.y,7.7,SUNNY if ink==IVORY else SCARLET,INK if ink==IVORY else CARD)
        middle(label,p.x+10.,p.y-.5,19,ink)
        register(chip,Rect2(p.x-w*.5-4.,p.y-28.,w+8.,61.))
    if touch:
        var pos=hands.base if hands.moving_id!=-1 else Vector2(134.,H-135.)
        dot(pos.x,pos.y,81.,Color("143e3640"))
        dot(pos.x,pos.y,77.,Color("fffbdcaa"),2.)
        pos+=hands.stick*51.
        dot(pos.x,pos.y,29.,Color("fff8dfbd"))
    if walk.closest!="" and walk.action=="" and a.close<.13:
        var text=a.label(walk.closest)
        var prefix="" if touch else ("A   " if pad else "E   ")
        button("room_use",prefix+text,W-151.,end-14.,232.,65.,3,"",23+large/2)
    if a.still>.0:
        dialogue_line(a,H-147. if not touch else H-221.)
    if not touch and g.prefs.hints:
        var hint="点家具走过去    ·    I  印章匣    R  小火车    V  纪念架    T  床边    C  麦粒" if not pad else "A  互动    ·    Y  床边    ·    LB  小火车    ·    RB  纪念架    ·    L3  印章匣"
        word(hint,36.,H-41.,19,IVORY,BOLD,LEFT,5,UNDER)
func railway(rail):
    var offer=rail.q
    var total=offer.truck()
    var s=offer.price(total)
    var ready=offer.fair()
    shade(.0,.0,W,163.,Color("1d2116b3"),CLEAR)
    shade(.0,H-161.,W,161.,CLEAR,Color("251f13be"))
    button("back","离开",95.,51.,132.,53.,2,"back",21)
    button("advice","问妈妈",W-104.,51.,144.,53.,1,"",21)
    var cap=offer.price(offer.budget)
    var top=52.
    var w=698.
    box(cx-w*.5,top-30.,w,61.,Color("124739ef"),30,Color("ffe4a9"),2,8)
    word("车站收货",cx-316.,top,23,IVORY,SONG)
    art("dough",cx-181.,top,20.,PARCH)
    word("4 份",cx-152.,top,22,SUNNY)
    art("fruit",cx-48.,top,17.,PARCH)
    word("6 颗",cx-21.,top,22,SUNNY)
    line(Vector2(cx+62.,top-16.),Vector2(cx+62.,top+16.),LINE,1.4)
    var ink=PINE if offer.enough() else IVORY
    box(cx+84.,top-23.,254.,47.,SUNNY if offer.enough() else SCARLET,24)
    art("coin",cx+115.,top,14.7,ink,PARCH)
    word("货款   %s / %s 枚"%[s,cap],cx+142.,top,22,ink)
    var view=g.lens.cam
    for index in 2:
        var label=b.GOODS[index]
        var led=offer.safe(index)
        var due=offer.price(offer.prices[index])
        var paid=offer.price(offer.offer(index))
        var p=view.unproject_position(rail.scales[index].arm.global_position)
        var x=p.x
        var y=p.y-H*.146
        if y<129.: y=129.
        var c=GREEN if led else RUST
        var title="%s %s 枚     原料 %s 枚"%[label,due,paid]
        var n=22+large/2
        var ww=measure(title,n)+84.
        box(x-ww*.5,y-24.,ww,49.,PARCH,25,c,2,6)
        dot(x-ww*.5+25.,y,16.5,c)
        if led: art("check",x-ww*.5+25.,y,10.3,PARCH)
        else: middle("!",x-ww*.5+25.,y-1.,23,IVORY)
        middle(title,x+13.,y,n,c)
        var lower=view.unproject_position(rail.rows[index][0].global_position)
        var v=clampf(lower.y+H*.122,H-92.,H-79.)
        x=clampf(lower.x,207.,W-207.)
        var pick=rail.selected==index and not touch
        box(x-172.,v-32.,344.,64.,PARCH,32,SUNNY if pick else LINE,3 if pick else 1,5)
        button("sub@"+str(index),"−",x-139.,v,58.,58.,0 if offer.part(index)>0 else 4,"",31)
        button("add@"+str(index),"+",x+139.,v,58.,58.,0 if offer.part(index)<6 else 4,"",31)
        var what=["面团","杏子"][index]
        var price=offer.price(offer.part(index))
        if pick: flower(x-88.,v,9.6,SCARLET,SUNNY)
        middle(what+"    "+price+" 枚",x+7.,v,23+large/2,PINE)
        register("price@"+str(index),Rect2(x-98.,v-32.,203.,64.))
    var launch="发车" if ready else "试发车"
    button("train",launch+("" if touch else "   "+("A" if pad else "E")),cx,H-71.,204.,60.,3 if ready else 2,"play",24)
    var sub=""
    if offer.fair(): sub="两盏绿灯，货款也正好。"
    elif not offer.enough(): sub="超出预算 "+offer.price(total-offer.budget)+" 枚。少付一点呢？"
    elif not rail.explained: sub="给原料标价。每盘原料至少值左边的面包钱，货款别超预算。"
    elif touch: sub="上下拖动秤前的食材，每次调半枚。两边都够换面包就能亮灯。"
    elif pad: sub="左右选原料，上下调半枚。原料够换面包就会亮灯。"
    else: sub="左右键选原料，上下键调半枚。每盘原料都要够换面包。"
    if rail.timer>.0: sub="妈妈    "+rail.message
    var line_y=H-22.
    var size_=19+large/2
    box(cx-measure(sub,size_)*.5-29.,line_y-18.,measure(sub,size_)+58.,38.,UNDER,18)
    middle(sub,cx,line_y-1.,size_,SUNNY if ready or rail.timer>0. else PARCH)
func outfit(c):
    var rail=W-205.
    var p=g.lens.cam.unproject_position(c.h.global_position+Vector3.UP*.87)
    var hue=["376280","cf4633","21486c"]
    var text="左右选衣服   ·   拖动或按住 J / L 转身"
    if touch: text="点选衣服，拖动小满就能转身"
    if pad: text="方向键选衣服   ·   右摇杆转身"
    shade(.0,.0,W,H*.23,Color("10382bac"),CLEAR)
    shade(.0,H-161.,W,161.,CLEAR,Color("102c28c3"))
    edge_buttons()
    icon_button("capture","camera",W-56.,53.,29.)
    middle(text,cx,52.,20+large/2,IVORY,BOLD,5,UNDER)
    for i in 3:
        var which="dress@"+str(i)
        var point=Vector2(rail,cy-138.+86.*i)
        var hot=hover(which)
        var chosen=c.index==i
        var bg=SUNNY if chosen else IVORY if hot else UNDER
        var pen=INK if chosen or hot else IVORY
        var x=point.x-(14. if chosen else .0)
        box(x-138.,point.y-32.,276.,64.,bg,32,PARCH,2,6)
        dot(x-97.,point.y,19.,Color(hue[i]))
        dot(x-97.,point.y,16.,colour(PARCH,.64),1.4)
        if chosen: art("check",x-97.,point.y,11.4,IVORY)
        word(c.CLOTHES[i][0],x-58.,point.y,24+large/2,pen)
        if not touch and not pad: middle(str(i+1),x+101.,point.y,18,colour(pen,.71))
        register(which,Rect2(x-140.,point.y-35.,280.,70.))
    if (b.keepsakes&2)!=0:
        var label="收起花环" if b.circlet else "戴上花环"
        button("circlet",label+("" if touch else ("   Y" if pad else "   R")),rail,cy+105.,253.,58.,2,"",22)
    button("back","就穿这套" if touch else "就穿这套    "+("A" if pad else "E"),rail,cy+(180. if (b.keepsakes&2)!=0 else 145.),259.,66.,0,"",23)
    if c.spin<1. and not g.prefs.reduced:
        for j in 17:
            var t=fposmod(c.spin*.73+j*.71,1.)
            var angle=j*2.399+c.spin*2.
            var pos=p+Vector2(cos(angle)*H*.163,(t-.5)*H*.54)
            star(pos.x,pos.y,13.*sin(PI*t)*sin(PI*c.spin),IVORY if j%2 else SUNNY,angle)
    var caption=c.CLOTHES[c.index][1]
    var w=measure(caption,23+large/2)+73.
    box(cx-w*.5,H-87.,w,57.,UNDER,29,LINE,1,5)
    middle(caption,cx,H-58.,23+large/2,IVORY,SONG)

func curios(a):
    if a.hidden: return
    shade(.0,.0,W,161.,Color("181d1cbc"),CLEAR)
    shade(.0,H-216.,W,216.,CLEAR,Color("132124e6"))
    edge_buttons()
    icon_button("capture","camera",W-53.,52.,28.)
    if g.elapsed<.116: return
    var i=a.choice
    var name=g.fairs.MEMENTO[i+1]
    var title="小满的纪念架"
    if a.held: title=name if not a.gold(i) else name+"   ·   金边纪念章"
    elif b.keepsakes>0:
        var count=0
        for j in 4: count+=int(a.exists(j))
        title+="    %d / 4"%count
    middle(title,cx,63.,39+large,IVORY,PEN,5,UNDER)
    var extra="" if touch else "    "+("A" if pad else "E")
    if not a.held:
        for j in 4:
            var p=g.lens.cam.unproject_position(a.room.place.to_global(a.pedestal(j)))
            var id="souvenir@"+str(j)
            var hot=i==j or hover(id)
            var s=g.fairs.MEMENTO[j+1] if a.exists(j) else b.FAIRS[j+1][0]
            if not touch and not pad: s=str(j+1)+"    "+s
            var k=minf(218.,.221*W)
            var w=minf(k,measure(s,21)+46.)
            var y=clampf(p.y+.219*H,317.,H-190.)
            var tint=SUNNY if hot else UNDER
            var ink=DARK if hot else PARCH if a.exists(j) else PALE
            box(p.x-w*.5,y-23.,w,46.,tint,23,colour(PARCH,.66),1,4)
            middle(s,p.x,y,21,ink,BOLD,0,UNDER,w-20.)
            if hot:
                var shift=5.*sin(24.*a.slant) if a.slant>.0 and not g.prefs.reduced else .0
                arrow(p.x+shift,p.y-.178*H,14.,SUNNY,PI*.5,true)
            register(id,Rect2(p.x-k*.5,p.y-.146*H,k,y-p.y+.146*H+27.))
        middle(a.remark(),cx,H-120.,25+large,IVORY,SONG,5,UNDER,W-154.)
        if a.exists(i):
            button("fiddle","拿起来看"+extra,cx,H-56.,258.,54.,0,"",22+large/2)
        else:
            middle("收店后去赴约    ·    五天过完，节日会再来",cx,H-54.,21+large,SUNNY,BOLD,4,UNDER,W-176.)
    else:
        var activity=a.ACTION[i]
        if i==3 and a.lit: activity="吹熄它"
        if not touch and g.prefs.hints:
            middle("左摇杆转动" if pad else "拖动看看背面     ·     H   隐藏界面",cx,120.,20,IVORY,BOLD,4,UNDER)
        for side in [-1.,1.]:
            var name_turn="look_left" if side<.0 else "look_right"
            var x=cx+side*minf(.334*W,377.)
            var y=cy-.067*H
            dot(x,y,34.,SUNNY if hover(name_turn) else UNDER)
            dot(x,y,33.,IVORY,1.74)
            arrow(x,y,12.6,DARK if hover(name_turn) else IVORY,PI if side<.0 else .0)
            register(name_turn,Rect2(x-39.,y-39.,78.,78.))
        middle(a.remark(),cx,H-123.,25+large,IVORY,SONG,5,UNDER,W-154.)
        button("back","放回去"+("" if touch else "    "+("B" if pad else "Esc")),cx-127.,H-57.,211.,55.,2,"",22+large/2)
        button("fiddle",activity+extra,cx+116.,H-57.,239.,56.,3,"",23+large/2)

func photo_wall():
    if hands.hidden:return
    var a=g.prints
    var x=a.selection
    button("back","后退" if a.close else "回房间",121.,62.,166.,55.,2,"back",21+large)
    if a.records[x]:
        var key="   P" if not touch and not pad else ""
        button("copy","保存照片"+key,W-157.,62.,224.,55.,1,"camera",20+large)
    if not a.close and g.elapsed>.62:
        for i in 3:
            var site=a.frames[i].global_position
            var at=g.lens.cam.unproject_position(site+Vector3.DOWN*.34)
            var id="print@"+str(i)
            var hot=x==i or hover(id)
            var r=21. if hot else 17.
            dot(at.x,at.y,r,SUNNY if hot else UNDER)
            middle(str(i+1),at.x,at.y,21 if hot else 18,DARK if hot else IVORY)
            register(id,Rect2(at.x-49.,at.y-41.,98.,82.))
    var mask=a.caption(x) if a.records[x] else ("拍一张喜欢的照片，选「挂在阁楼」" if touch else a.DEFAULT_NOTE)
    var w=measure(mask,22+large)+78.
    var y=H-64.
    box(cx-.5*w,y-28.,w,56.,UNDER,28,IVORY,1,4)
    middle(mask,cx,y,22+large,IVORY)
    button("frame@-1","‹",cx-.5*w-52.,y,64.,55.,1,"",29)
    button("frame@1","›",cx+.5*w+52.,y,64.,55.,1,"",29)
    var hint="收起" if a.close else "凑近看"
    button("inspect",hint+("" if touch else ("  A" if pad else "  E")),W-137.,y,178.,55.,3,"",22+large)
