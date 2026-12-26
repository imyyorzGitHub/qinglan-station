extends "res://ui/lane.gd"
var camera
var first_t=.0
var focus=""
var last_mode=""
var display_marker=Vector2.ZERO
var mode_height=0.
var shot_delay=.0
var speech_area=Rect2()
func _draw():
    speech_area=Rect2()
    if g==null: return
    begin()
    if not g.loaded:
        loading()
        return
    camera=g.lens.cam
    q=g.quest
    b=g.book
    if g.modal=="" and g.mode in ["field","sit"] and hands.hidden:
        if g.fade>.001:box(.0,.0,W,H,colour(DARK,g.fade))
        return
    if g.modal=="":
        if g.mode in ["field","sit"] and g.visits.talk_time>0. and g.toast_time<=0.:
            aside()
        match g.mode:
            "title": cover()
            "field": roam()
            "sail","isle": boating()
            "chat": say()
            "film": film()
            "act","companion": companion()
            "prep": make_food()
            "bake": furnace()
            "counter": serve()
            "sluice": water()
            "chime": ribbon()
            "sit": seat()
            "tea": tea_service()
            "hive": honey_collect()
            "shade": poolside()
            "patio":picnic()
            "cater": cater()
            "party": after_hours()
            "parcel": postroad()
            "tram","depot": riding()
            "photo": viewfinder()
            "garden": decorate()
            "facade": fittings()
            "loft","station","train","window","basket","trunk","shelf","album": home()
            "signet":printing_bench()
            "cycle":bicycle()
            "post":to_pu()
            "stroll":evening_walk()
            "parlour":lamplight()
            "study":sitting()
            "kite":shore_play()
            "lantern":lantern_play()
            "fountain":soda_counter()
            "petals":arrange_flowers()
            "supper":dining_car()
        if g.trips.live>=0:trip_tab()
    elif g.modal==g.pocket.PANEL:
        miniature()
    elif g.modal=="breakfast":
        box(.0,.0,W,H,Color("092c2aab"))
        receipts()
    elif g.modal=="banquet":
        box(.0,.0,W,H,Color("092c2aab"))
        seating_chart()
    elif g.modal=="cargo":
        box(.0,.0,W,H,Color("092c2aab"))
        freight_book(false)
    else:
        menu_screen()
    flashes()
    if shot_delay>.0 and not g.prefs.reduced and g.modal=="":
        var depth=24.*smoothstep(.0,.196,shot_delay)
        box(.0,.0,W,depth,UNDER)
        box(.0,H-depth,W,depth,UNDER)
    if g.fade>.001: box(.0,.0,W,H,colour(DARK,g.fade))
    if last_mode!=g.mode: last_mode=g.mode
func loading():
    box(0,0,W,H,Color("17453f"))
    art("bell",cx,cy-42.+3.*cos(4.*now),43.,SUNNY,GREEN)
    middle("清晨，面包刚刚出炉",cx,cy+48,29,IVORY,SONG)
    for i in 3:
        var x=cx+(i-1)*25.
        dot(x,cy+104.+3.*sin(now*4.-i*.73),4.,SUNNY)
func cover():
    var anchor=W*.263
    var y=cy-24.
    shade(.0,.0,W*.716,H,Color("0a3531c4"),Color("0a353100"),true)
    shade(.0,0.,W,H*.32,Color("10272448"),Color("10272400"))
    shade(.0,H*.7,W,H*.3,CLEAR,Color("0c281f71"))
    var ta=clampf(g.elapsed*1.7,.0,1.)
    var dy=21.*pow(1.-ta,2)
    var swing=sin(now*1.19)*.061 if not g.prefs.reduced else .0
    draw_set_transform(Vector2(anchor,y-225.+dy),swing,Vector2.ONE)
    art("bell",.0,.0,32.,SUNNY,GREEN)
    canvas_reset()
    star(anchor-42.,y-235.+dy,5.74+1.4*sin(now*2.71),IVORY)
    star(anchor+42.,y-217.+dy,7.36+1.7*sin(now*2.19),SUNNY)
    middle("晴  岚  小  站",anchor,y-156.+dy,32,PARCH,SONG,5,Color("183d38c9"))
    for side in [-1,1]:
        line(Vector2(anchor+side*121.,y-154.+dy),Vector2(anchor+side*191.,y-154.+dy),SUNNY,1.8)
        star(anchor+side*197.,y-154.+dy,6.,SUNNY)
    var title="风铃面包房"
    var scale=clampf(W/1460.,1.,1.161)
    for j in 5:
        var angle=[-.115,-.021,.011,-.04,.081][j]
        var offset=[3.,-13.,-12.,-10.,-2.][j]
        var a=Vector2(anchor+(j-2)*124.*scale,y-54.+offset+dy)
        draw_set_transform(a,angle,Vector2.ONE*scale)
        var n=[142,141,128,135,134][j]
        middle(title[j],3.,6.,n,Color("693721"),PEN,12,Color("173b34d9"))
        middle(title[j],.0,.0,n,Color("fff5c9") if j!=1 else Color("ffdb7e"),PEN,5,Color("544227"))
    canvas_reset()
    var base=y+48.
    for s in [-1,1]: ear(anchor+141.*s,base+9.,1.04,SUNNY,s)
    middle("第一章   等风铃响",anchor,base+dy,30,LIGHT,SONG,6,Color("19352cce"))
    var resume=not g.saved.is_empty()
    var go=cy+167.+dy
    var label="继续旅程" if resume else "走进晴岚"
    var hot=hover("play")
    var bg=Color("ffe59a") if hot else PARCH
    var rw=337.+(12. if hot else .0)
    box(anchor-rw*.5,go-35.,rw,82.,Color("15312ee3"),41,PINE,2,12)
    box(anchor-rw*.5,go-40.,rw,80.,bg,40,Color("fff6cd"),3)
    box(anchor-rw*.5+7.,go-33.,rw-14.,66.,CLEAR,33,Color("b78646"),2)
    flower(anchor-rw*.5+45.,go,13.71,SCARLET,SUNNY)
    middle(label,anchor,go-1.,33,Color("184d43"),SONG)
    arrow(anchor+121.+2.7*sin(now*3.72),go,12.,RUST)
    register("play",Rect2(anchor-rw*.5,go-42.,rw,87.))
    var visit="一日试乘" if touch else "一日试乘    Y" if pad else "一日试乘    T"
    tagged("daypass",visit,anchor-78. if resume else anchor,go+87.,22+large/2)
    if resume:
        tagged("new","从头开始",anchor+89.,go+87.,22)
        middle("第 %d 天    ·    %s"%[int(g.saved.day),Book.FAIRS[(int(g.saved.day)-1)%5][0]],anchor,go+137,21,PARCH,BOLD,4,SHADOW)
    elif not touch:
        middle("按回车开始" if not pad else "按  A  开始",anchor,go+138,20,PARCH,BOLD,4,UNDER)
    tagged("ticketcase","回程票" if touch or pad else "J   回程票",W-246.,54.,21+large/2)
    icon_button("options","settings",W-59.,54.,28.)
    icon_button("setting@muted","mute" if g.prefs.muted else "audio",W-132.,54.,28.)
    var nose=camera.unproject_position(g.pets.face.global_position)
    register("doorstep",Rect2(nose-Vector2(64.,77.),Vector2(134.,165.)))
    if hover("doorstep") and not touch and g.film.doorstep.clock>3.2:
        var key="X" if pad else "C"
        toast_label("麦粒   "+key,nose.x,nose.y-93.,21+large)
    word("v"+g.VERSION,36.,H-29.,17,colour(IVORY,.87),REG,LEFT,3,SHADOW)
func bob(n):
    return .0 if g.prefs.reduced else sin(n)
func say():
    var f=g.film
    if f.porch.active:
        var step=f.porch
        shade(.0,H-142.,W,142.,CLEAR,Color("0a2e2b54"))
        if step.free<.0 and step.time>.361:
            var title="松开手" if step.dragged!=-1 else ("拨一拨风铃" if touch else ("A   拨一拨风铃" if pad else "E   拨一拨风铃"))
            # Keep the soles, the top tread and the kitten visible as
            # the opening camera comes in under the sign.
            var place=W-198.-maxf(.0,(W-1520.)*.13)
            button("next",title,place,H-79.+5.*(1.-smoothstep(.361,.631,step.time)),258.,60.,1,"bell",23+large)
        button("skip","跳过",W-89.,64.,121.,43.,2,"",20)
        return
    var n=31+large
    var lines=rows(f.line,906.,n,BOLD)
    var amount=1. if g.elapsed>.3 else smoothstep(.0,.29,g.elapsed)
    var line_y=H-(122. if lines.size()>1 else 102.)+13.*(1.-amount)
    var name_x=cx-433.
    var offset=42. if lines.size()>1 else 28.
    shade(.0,H-296.,W,296.,Color("0c191700"),Color("081d1ae8"))
    shade(.0,.0,W,129.,Color("102d304e"),Color("12292500"))
    box(.0,.0,W,21.,Color("091f1b"))
    box(.0,H-21.,W,21.,Color("091f1b"))
    var sw=measure(f.name,24)+65.
    var ly=line_y-58.
    spray(name_x-13.,ly-19.,sw,38.,Color("ffdf89"))
    flower(name_x+7.,ly,9.,RUST,IVORY)
    word(f.name,name_x+27.,ly-1.,24,DARK,BOLD)
    var count=f.visible_chars()
    for s in lines:
        if count>0:
            word(s.left(count),name_x,line_y,n,IVORY,BOLD,LEFT,6,Color("172721c2"))
        line_y+=45.+large
        count-=s.length()
    if f.palms.asking(f):
        var here=camera.unproject_position(f.palms.hand[1])
        var r=46.-12.*f.palms.scrub
        var t=now*.883
        for i in 6:
            var spin=i*PI/3.+(.0 if g.prefs.reduced else t*.621)
            var wing=Vector2.from_angle(spin)
            var speed=1. if g.prefs.reduced else .712+.26*sin(i*.819+t*6.4)
            draw_line(here+wing*r,here+wing*(r+8.*speed),Color("fff4bc"),3.,true)
        var mark="击掌"+shortcut("E","A")
        if f.palms.finger!=-1:mark="松开手" if f.palms.request>.288 else "往上划"
        button("next",mark,cx+387.,H-82.,181.,58.,1,"",23+large/2)
    elif f.visible_chars()==f.line.length() and not (f.palms.active and f.number==f.palms.LINE):
        var x=cx+463.
        arrow(x,H-65.+bob(now*4.1)*4.,13.,SUNNY,TAU*.25,true)
    register("next",Rect2(.0,90.,W,H-90.))
    var run_key="" if touch else ("Y  " if pad else "T  ")
    var run_name="自动播放中" if g.prefs.autoplay else "自动"
    button("setting@autoplay",run_key+run_name,W-242.,64.,160.,43.,0 if g.prefs.autoplay else 2,"",19)
    if f.audible():
        var again="重听" if touch else ("X  重听" if pad else "R  重听")
        button("listen_again",again,W-400.,64.,133.,43.,2,"",19)
    button("skip","跳过",W-89.,64.,121.,43.,2,"",20)
func film():
    var f=g.film
    if f.animation=="rest": return
    var t=clampf(minf(f.timer,f.duration-f.timer)*3.4,0.,1.)
    var h=t*43.
    box(0,0,W,h,Color("081f1b"))
    box(0,H-h,W,h,Color("081f1b"))
    if f.animation=="reunion" and f.timer>.043 and f.timer<1.68:
        var yell="小满！" if f.timer<.851 else "妈妈！"
        middle(yell,cx,H-105.,36+large,IVORY,SONG,7,SHADOW)
    if f.animation=="pocket":
        var pages=f.keepsake.book
        if f.keepsake.reading:
            var open=pages.unfolded and pages.opened>.963
            var text="看好了" if open else "翻开"
            if pages.pick<0:
                button("leaf",text+shortcut("E","A"),W-147.,H-89.,190.,58.,3,"",22+large/2)
                if not open and pages.clock<6.71:
                    toast_label("向左翻开妈妈的航海日记",cx,H-88.,21+large/2)
                elif open:
                    icon_button("capture","camera",65.,H-86.,28.)
                    button("hang","挂在阁楼"+shortcut("Q","RB"),194.,H-86.,175.,52.,2,"",21+large/2)
        elif f.timer>3.63 and f.timer<5.763:
            middle("去年那朵，我也带着呢。",cx,H-97.,31+large,IVORY,SONG,7,SHADOW)
    if f.animation=="end" and f.timer>.8:
        shade(.0,H-204.,W,201.,CLEAR,Color("0a242093"))
        middle("她终于把风铃声带回了家。",cx,H-100.,29+large,IVORY,SONG,6,SHADOW)
    if touch or hands.hovering=="skip": tagged("skip","跳过",W-89.,74.,20)
    else: register("skip",Rect2(W-169,22,161,82))
func statuses():
    var r=W-46.
    icon_button("pause","pause",r,50.,27.)
    icon_button("map","map",r-68.,50.,27.)
    icon_button("ledger","book",r-136.,50.,27.)
    var x=W-243.
    var shell=b.earned>0 or b.short_by()>0 or b.home or g.mode=="garden"
    var amount=str(b.tender)
    if b.delivered and not b.repaired: amount+=" / 10"
    var tw=measure(amount,23)+74.
    var extra=60.+measure(b.earned,22) if shell else 0.
    box(x-tw-extra,27.,tw+extra,46.,UNDER,23,Color("ffe6a975"),1,6)
    art("coin",x-tw-extra+28.,50.,19.)
    word(amount,x-tw-extra+53.,48.,23,IVORY)
    if shell:
        art("shell",x-extra+16.,50.,18.)
        word(str(b.earned),x-18.,48.,22,IVORY,BOLD,RIGHT)
    if b.water and b.phase==Book.WAIT and g.mode=="field":
        var py=104.
        box(x-179.,py-21.,179.,42.,UNDER,21)
        art("dough",x-152.,py,17.)
        word(str(b.dough()),x-126,py-1.,22)
        art("fruit",x-79.,py,17.)
        word("%d/6"%b.fruit(),x-59.,py-1.,21,Color("ffde77") if g.fruit.flash>.0 else IVORY)
    if g.trips.live>=0:
        tagged("pause","试乘" if touch or pad else "试乘   F2",W-95.,103.,19+large/2)
    elif g.saved_now>.0:
        var a=minf(1.,g.saved_now*2.67)
        art("check",W-122.,105.,13.8,colour(IVORY,a))
        word("已保存",W-35.,104.,17,colour(IVORY,a),BOLD,RIGHT,4,colour(UNDER,a))
func signpost():
    var hero=g.hero
    var navigating=hero.moving_to and not g.galley.rim.walking_out(g)
    var label=q.label if not navigating or q.auto_tag!="" else "朝选好的位置走"
    var primary=q.goal
    var tour=g.scout
    var walking=tour.active()
    var fetching=g.courier.active() and not navigating
    if fetching: label=g.courier.errand()
    if walking:
        label="麦粒在带路"
        if tour.phase=="sniff":label="麦粒闻到了什么？"
        elif tour.phase=="dig":label="麦粒找到了！"
        elif tour.waiting:label="麦粒在等我"
    var near=q.distance<1.86
    var tint=Color("ffed9a") if not navigating else Color("d9ffbd")
    var h=111.
    var text=label
    var name=23+large
    var span=clampf(measure(text,name,BOLD)+162.,365.,493.)
    var x=24.
    var y=19.
    shade(.0,.0,W,165.,Color("12343557"),Color("12343500"))
    shade(x-28.,y,span+38.,h-8.,Color("113b35ef"),Color("133b3500"),true)
    shade(x-28.,y+1.,span-16.,h-10.,Color("143832c3"),Color("14383200"),true)
    var pulse=1.8*bob(now*3.9)
    var a=x+36.
    var c=y+43.
    dot(a,c,30.,PINE)
    dot(a,c,27.5,SUNNY,1.7)
    var symbol="bell"
    if primary=="shell": symbol="shell"
    elif primary=="source": symbol="wind"
    elif primary.begins_with("apricot"): symbol="fruit"
    elif primary=="mill": symbol="dough"
    if navigating: symbol="pause"
    if walking:
        symbol="cat"
        near=false
    art(symbol,a,c+pulse,18.,tint,PINE)
    if near and not navigating: star(a+22.,c-22.,6.8,IVORY)
    var left=x+82.
    word(text,left,y+29.,name,tint if hover("guide") else IVORY,BOLD,LEFT,4,SHADOW,363.)
    var prompt="点此带路" if touch else "点此带路  ·  T"
    if pad: prompt="带路  Y"
    if navigating: prompt="轻点停下" if touch else "点此停下"
    elif q.current==primary: prompt="就在这里"
    var road="%d 米    "%maxi(0,roundi(q.distance)) if q.distance>2.1 else ""
    if fetching:
        prompt="也去帮忙" if g.courier.destination>0 else "回店等它"
        if not touch: prompt+="  ·  "+("Y" if pad else "T")
    if walking:
        road=""
        prompt=("停下等一等" if tour.accompanying else "跟着脚印走")+shortcut("T","Y")
    word(road+prompt,left,y+66.,19+int(large*.5),tint,BOLD,LEFT,4,SHADOW)
    register("guide",Rect2(4.,7.,span,h+6.))
    if walking:
        var end_walk="叫麦粒回来"+shortcut("C","↓")
        var length=measure(end_walk,19+large)+64.
        button("findit",end_walk,x+length*.5,y+122.,length,45.,2,"",19+large)
    elif g.fairs.open_today() and not navigating and g.banner_time<.09:
        var cmd="" if touch else "    "+("L3" if pad else "V")
        var task=g.fairs.invitation()+cmd
        var width_inv=measure(task,20+large)+81.
        button("invite",task,30.+width_inv*.5,145.,width_inv,45.,1,"wind",20+large)
    elif g.courier.offered() and not navigating and (g.courier.active() or g.hero.body.position.distance_to(g.courier.anchor)<7.6):
        var hint_key="" if touch else "    "+("L3" if pad else "N")
        var name_duck=g.courier.label()+hint_key
        var w=measure(name_duck,20+large)+79.
        button("courier",name_duck,30.+w*.5,145.,w,45.,1,"wind",20+large)
    elif g.prefs.hints and not navigating and q.idle_t>15. and not near:
        word(q.hint,x+9.,y+119.,19+int(large/2),PARCH,BOLD,LEFT,5,UNDER)
func marker():
    if q.goal=="" or q.current==q.goal or q.distance<1.76 or not g.prefs.hints: return
    if g.hero.moving_to or g.whistler.stage=="cap":return
    var point=q.marker(q.goal)
    if q.goal=="dock":
        # Leave Tao's hat clear of the star at the end of the jetty.
        point=g.crowd.where("tao").position+Vector3.UP*(2.182+minf(.972,q.distance*.039))
    var behind=camera.is_position_behind(point)
    var pt=camera.unproject_position(point)
    var visible_pin=not behind and pt.x>=63. and pt.x<=W-57. and pt.y>=147. and pt.y<H-166.
    var span=15.
    if not visible_pin:
        var v=point-g.hero.body.position
        var bearing=atan2(v.x,v.z)-g.lens.yaw
        var dir=Vector2(sin(bearing),cos(bearing))
        var radius=minf((cx-54.)/maxf(.001,absf(dir.x)),(cy-145.)/maxf(.001,absf(dir.y)))
        pt=Vector2(cx,cy)+dir*radius
        if speech_area.has_point(pt):return
        if pt.y<H-299. or absf(pt.x-cx)>445.:
            dot(pt.x,pt.y,23.,Color("183b33b6"))
            arrow(pt.x,pt.y,14.,SUNNY,dir.angle(),true)
            register("hint",Rect2(pt-Vector2.ONE*31,Vector2.ONE*62))
        return
    pt.y+=4.86*bob(now*3.67)
    if speech_area.has_point(pt):return
    var r=clampf(27.-q.distance*.242,14.,24.)
    dot(pt.x,pt.y,r*.96,Color("142d27b3"))
    dot(pt.x,pt.y,r*.928,SUNNY,2.2)
    star(pt.x,pt.y,r*.693,Color("ffe690"))
    arrow(pt.x,pt.y+r+9.,9.,SUNNY,PI*.5,true)
    register("guide",Rect2(pt-Vector2.ONE*32,Vector2.ONE*64))

func roam():
    var new_day=g.banner_time>.0
    var is_flying=g.hero.glide>.14
    var pilot=g.air.nearest
    if not new_day:
        if not is_flying and not g.scout.active():marker()
        if not is_flying or pilot<0: signpost()
    statuses()
    if not hands.hidden and not new_day:kitten_walk()
    if g.homing.boxes() and not is_flying:
        button("postal@yard","托白糖送信"+shortcut("F","L3"),W-166.,152.,241.,55.,3,"mail",21+large/2)
    if g.salon.nearby() and not is_flying:
        var below=g.homing.boxes() or g.provisions.useful()
        button("parlour@guide","等船的小客厅"+shortcut("6"),W-166.,222. if below else 152.,241.,55.,2 if b.cupful else 3,"bell",21+large/2)
    if g.patio.offered() and not is_flying:
        button("luncheon","摆长桌 · 请客"+shortcut("F","L3"),W-179.,153.,274.,60.,3,"sun",22+large/2)
    if g.provisions.useful() and not is_flying:
        tagged("canal","早班船的点心"+shortcut("O","R3"),W-147.,152.,19+large/2)
    if g.hero.glide>.04:
        var flight=g.hero.body.position-g.hero.jump_at
        var length=Vector2(flight.x,flight.z).length()
        if pilot>=0 and g.prefs.hints:
            var fly=g.air.boxes[pilot][0].position
            if not camera.is_position_behind(fly):
                var p=camera.unproject_position(fly+Vector3.UP*.86)
                if p.x>125. and p.x<W-125. and p.y>104. and p.y<H-130.:
                    var centre=camera.unproject_position(g.hero.body.position+Vector3.UP*1.22)
                    if absf(centre.x-p.x)<54.: p.x=centre.x+82.
                    star(p.x,p.y-16.+sin(now*3.7)*4.,15.,SUNNY)
                    star(p.x,p.y-16.+sin(now*3.7)*4.,8.,IVORY)
            var ready=g.hero.body.position.y>g.hero.UPDRAFTS[pilot].y+6.12
            var lift=g.air.lift
            var word1="接住风里的信    %d / 3"%b.wind_mail()
            if lift>=0:
                if ready: word1="出发！往信的方向飞"
                else: word1="按住跳跃，继续上升"
            toast_label(word1,cx,69.,22,true)
        else: toast_label("借风    %.1f 米"%length,cx,75.,22,true)
    var first=g.prefs.hints and g.whistler.stage!="cap" and (not "walk" in b.tutorial or b.seconds<34. and not b.delivered)
    var action=q.current
    if touch:
        var p=hands.base if hands.moving_id!=-1 else Vector2(162.,H-146.)
        dot(p.x,p.y,88.,Color("143e364d"))
        dot(p.x,p.y,83.,Color("fffae0b1"),2.2)
        var grab=p+hands.stick*57.
        dot(grab.x,grab.y,31.,Color("fff8dfcb"))
        dot(grab.x,grab.y,26.,Color("486754ad"),2.)
        icon_button("jump","jump",W-87.,H-101.,47.,false,"跳跃")
        icon_button("centre","turn",W-65.,H-237.,29.)
        icon_button("garden","garden",63.,197.,31.)
        street_camera(63.,279.,31.,false)
        if b.cat_friend: icon_button("cat","cat",62.,361.,31.)
        if action!="":
            var t=q.verb(action)
            button("interact",t,W-247.,H-178.,maxf(187.,measure(t,24)+58.),72.,3,"",24)
        if first and g.elapsed>2.38 and not g.hero.moving_to:
            toast_label("左侧拖动走路，右侧拖动看四周",cx,H-62.,20)
    else:
        if first and g.elapsed>1.31 and action=="":
            var y=H-52.
            var s="左摇杆  移动     右摇杆  视角     X  跳跃     Y  带路" if pad else "WASD  走路     Shift  跑     空格  跳     拖动  看四周     Q  寻路"
            toast_label(s,cx,y,21+large/2)
        if action!="":
            var label=q.verb(action)
            var w=measure(label,25+large)+134.
            var x=cx
            var y=H-108.
            box(x-w*.5,y-32.,w,64.,SUNNY if hover("interact") else Color("113e38ed"),32,Color("ffde92"),2,9)
            keycap("A" if pad else "E",x-w*.5+39.,y,22,true)
            word(label,x-w*.5+75.,y-1.,25+large,PINE if hover("interact") else IVORY)
            arrow(x+w*.5-28.,y-1.,9.,DARK if hover("interact") else SUNNY)
            register("interact",Rect2(x-w*.5,y-36.,w,72.))
        if first and action=="" and g.moments.finder.flight.available(g):
            street_camera(W-64.,H-69.,26.,true)
        if not first or action!="":
            icon_button("garden","garden",W-53.,H-69.,26.,false,"布置")
            street_camera(W-121.,H-69.,26.,true)
            if b.cat_friend: icon_button("cat","cat",W-189.,H-69.,26.,false,"麦粒")
            if g.prefs.hints and action=="" and g.whistler.stage!="cap":
                var s="按住跳跃，乘风而起" if q.wind_spot>=0 and g.hero.can_fly else ""
                if s=="": s="按住空格撑伞    ·    M  地图    B  手记" if not pad and g.hero.can_fly else "M  地图    B  手记    F1  操作"
                if pad: s="长按 X 撑伞     Y 带路     A 互动"
                word(s,36.,H-39.,18,IVORY,BOLD,LEFT,5,Color("183020dd"))
func flashes():
    if not g.modal.is_empty():
        if g.toast_time>0. and g.modal=="pause": toast_label(g.toast,cx,H-48.,21)
        return
    if g.mode in ["title","chat","film"]: return
    if g.banner_time>0. and (g.mode=="field" or (g.mode in ["isle","sail"] and not hands.hidden and not g.voyage.walk.shelves)):
        var a=minf(smoothstep(.0,.31,g.banner_time),smoothstep(.0,.46,g.quest_time-g.banner_time))
        var y=141.-(1.-a)*12.
        var w=minf(840.,maxf(measure(g.splash,56,PEN),measure(g.title_text,27,BOLD))+178.)
        shade(cx-w*.5,y-78.,w*.5,144.,Color("0f373200"),colour(Color("0f3732b7"),a),true)
        shade(cx,y-78.,w*.5,144.,colour(Color("0f3732b7"),a),Color("0f373200"),true)
        middle(g.splash,cx,y-24.,56,colour(PARCH,a),PEN,7,colour(UNDER,a))
        line(Vector2(cx-w*.371,y+12.),Vector2(cx+w*.371,y+12.),colour(SUNNY,a),1.6)
        for side in [-1.,1.]:
            star(cx+side*w*.389,y+12.,6.,colour(SUNNY,a))
        middle(g.title_text,cx,y+39.,27+large,colour(IVORY,a),BOLD,5,colour(UNDER,a),888.)
    if g.gain_time>0. and (g.mode in ["field","garden","act","sit"] or g.mode=="isle" and not (g.voyage.walk.shelves or hands.hidden)):
        var a=minf(smoothstep(.0,.31,g.gain_time),smoothstep(.0,.25,1.71-g.gain_time))
        var y=cy-128.-(1.65-g.gain_time)*21.5
        var x=cx
        if g.hero.moving_to: y-=25.
        if g.mode=="isle":y=H-93. if g.voyage.walk.action else 139.
        if g.lens.at_window: y=H*.171-(1.65-g.gain_time)*13.4
        if g.hero.glide>.1 or g.air.lift>=0 or g.mode=="sit": y=139.
        if g.mode=="field" and g.galley.rim.leaving:y=93.-(1.65-g.gain_time)*12.
        var tw=measure(g.gained,23+large)
        star(x-tw*.5-18.,y,11.,colour(SUNNY,a))
        star(x+tw*.5+18.,y-9.,6.,colour(SUNNY,a))
        middle(g.gained,x,y,23+large,colour(IVORY,a),BOLD,6,colour(UNDER,a))
    if g.toast_time>.0:
        var a=clampf(minf((g.toast_span-g.toast_time)*8.,g.toast_time*4.5),.0,1.)
        var y=H-193.
        if g.mode in ["prep","counter","sluice","bake"]: y=H*.241
        if g.mode=="garden": y=H*.31
        if g.mode=="isle" and g.voyage.walk.shelves:y=H-87.
        if g.mode=="sit": y=H-70.
        if g.mode=="depot": y=H-231.
        if g.mode=="photo": y=H-146.
        var n=22+large
        var tw=minf(962.,maxf(measure(g.toast,n),measure(g.detail,n-2))+64.)
        var anchor=W*.294 if g.mode=="isle" and g.voyage.walk.shelves else cx
        var height1=54 if g.detail=="" else 86
        box(anchor-tw*.5,y-27.,tw,height1,colour(Color("11332fe6"),a),26,colour(LINE,a*.52),1)
        middle(g.toast,anchor,y-1.,n,colour(IVORY,a),BOLD,0,UNDER,tw-36.)
        if g.detail!="": middle(g.detail,anchor,y+32.,n-2,colour(SUNNY,a),REG)
func scatter_flour(f):
    var extra=clampi(large,0,5)
    var n=20+extra
    var row=b.tray.size()
    var title=b.GOODS[b.tray[f.slot]]
    if f.exiting:return
    edge_buttons()
    icon_button("floret@take","camera",W-54.,52.,27.)
    tagged("floret@pin",("Q  " if not touch and not pad else "")+"挂相片",W-165.,52.,n)
    if row>1:
        tagged("floret@left","上一只" if touch else ("LB   " if pad else "A   ")+"上一只",118.,H*.53,n)
        tagged("floret@right","下一只" if touch else ("RB   " if pad else "D   ")+"下一只",W-118.,H*.53,n)
    var w=220.+2.*extra
    box(cx-w*.5,20.,w,54.,UNDER,27,colour(PARCH,.53),1,6)
    middle(title+"     %d / %d"%[f.slot+1,row],cx,46.,n+2,IVORY,BOLD)
    var mark=f.mark(g)
    if f.touchable:
        for i in 4:
            var p=f.project(g,f.home(i))
            var chosen=f.choice==i and (pad or f.pointer in [0,1,2,3])
            if not touch and not pad:
                dot(p.x,p.y-83.,16.,UNDER)
                middle(str(i+1),p.x,p.y-84.,19,IVORY,BOLD)
            if chosen:arrow(p.x,p.y+80.,13.,SUNNY,-PI*.5,true)
        if f.pointer>=0 and f.pointer<5 and f.swept:
            for j in 5:
                var p=f.project(g,f.landing(g,j))
                var lit=f.close_to and j==f.hover
                dot(p.x,p.y,9. if lit else 6.,UNDER)
                dot(p.x,p.y,6. if lit else 4.,SUNNY if lit else IVORY)
    shade(.0,H-169.,W,169.,Color("30260900"),Color("2f1b12ae"))
    var line1="用面皮边角捏朵花，拖到点心上"
    if pad:line1="左右选花   A  贴上   上下挪位置"
    elif not touch:line1="拖到点心上，或按 1 到 4 选面花"
    if mark:
        var name1=f.Stamp.NAMES[mark-1]
        if not pad:line1=name1+"   ·   "+("点一下挪位置，左右滑动换点心" if row>1 and touch else "点一下或左右拖动，换个位置" if touch else "拖动面花，或按 W S 挪位置")
        else:line1=name1+"   ·   "+line1
    elif not f.first and touch:line1="在铜模上轻点，或把面花拖过来"
    middle(line1,cx,H-122.,n+2,PARCH,BOLD,5,UNDER,W-126.)
    var ok=("Y    " if pad else "" if touch else "E    ")+"放回烤盘"
    button("floret@done",ok,cx,H-61.,257.,57.,3 if mark else 1,"",23+extra)
    if f.gestures or mark:tagged("floret@undo",("X  " if pad else "" if touch else "Z  ")+"撤销",118.,H-61.,n)
    if mark and not pad:tagged("floret@bare",("X  " if not touch else "")+"取下来",W-118.,H-61.,n)
func by_hand():
    var m=g.galley.handmade
    if m.state==m.flowers.CODE:
        scatter_flour(m.flowers)
        return
    shade(.0,.0,W,111.,Color("25221388"),Color("192d2c00"))
    edge_buttons()
    var loom=m.lace
    if m.state=="assemble":
        var drawing=loom.taking and not loom.rolled and not loom.assist
        var label=("" if touch else "Y   " if pad else "E   ")+("小满接手" if drawing else "装盘")
        button("finishknead",label,W-134.,56.,197.,49.,2,"",21)
        if drawing:
            weave_ribbon(loom)
        elif not loom.taking and m.local_time<loom.onset(m)-.081:
            button("handmode",("" if touch else "RB   " if pad else "F   ")+"我来试试",217.,56.,197.,49.,0,"",21)
        return
    var extra=clampi(large,0,6)
    shade(.0,H-175.,W,175.,Color("30260900"),Color("2f1b12af"))
    if m.state=="press":
        var label="小满来擀" if touch else "Y   小满来擀" if pad else "E   小满来擀"
        if m.auto:
            label="正在擀"+(b.GOODS[m.waiting] if m.waiting>=0 else "面皮")
            toast_label(label,W-143.,56.,21)
        else:button("finishknead",label,W-143.,56.,212.,49.,2,"",21)
        var line1="上下推拉擀面杖，也可以按住" if touch else "按住 A 擀开面团" if pad else "上下推拉擀面杖，或按住空格"
        if not m.auto:
            middle(line1,cx,H-57.,24+extra,IVORY,BOLD,5,UNDER)
        var x=cx-132.
        for i in 7:
            var y=H-111.
            var e=m.lanes[i]
            box(x-1.,y-1.,36.,17.,UNDER,8)
            box(x+2.,y+2.,30.,11.,MUD,6)
            box(x+2.,y+2.,30.*e,11.,MINT if e>.932 else SUNNY,6)
            x+=39.
        return
    var t="还有 %d 颗杏，拖到面皮上试试"%b.fruit() if b.fruit()>1 else "最后一颗杏，刚好卷进甜卷里"
    if pad:t="还有 %d 颗杏，想放几颗？"%b.fruit()
    if loom.chosen>=0:
        t="再放一颗编成派，或轻点面皮卷起来" if b.fruit()>1 else "轻点面皮，把这颗杏卷进去"
    elif loom.manual:t="亲手做一份，想放几颗杏？"
    middle(t,cx,55.,24+extra,IVORY,BOLD,5,UNDER,W-547.)
    var label=("" if touch else "RB   " if pad else "F   ")+("小满来做" if loom.manual else "亲手做")
    button("handmode",label,W-147.,56.,211.,53.,3 if loom.manual else 2,"",21+extra)
    if loom.drag>=0:
        var drop=loom.center(g)
        var near=loom.here.distance_to(drop)<loom.unit(g)*.19
        var span=loom.unit(g)
        var edge=drop+Vector2(.0,.177)*span
        for side in [-1.,1.]:
            var pts=[]
            for j in 14:
                var u=.22+j/14.
                pts.append(edge+Vector2(.183*sin(u)*side,-.111*(1.-cos(u)))*span)
            stem(pts,colour(UNDER,.66),6.31)
            stem(pts,SUNNY if near else IVORY,3.81)
            var dot_at=pts[0]
            dot(dot_at.x,dot_at.y,4.,SUNNY if near else IVORY)
    for i in 2:
        var x=cx+(i-.5)*448.
        var ready=b.room(i)
        var key=["A","X"][i] if pad else str(i+1)
        var s=("" if touch else key+"    ")+(["再加一颗   ·   编成派","就这一颗   ·   卷起来"] if loom.chosen>=0 else ["两颗杏   ·   编成派","一颗杏   ·   做甜卷"])[i]
        button("mix@"+str(i) if ready else "",s,x,H-76.,393.,77.,1 if ready else 4,"fruit" if ready else "",23+extra)
func weave_ribbon(loom):
    var step=2 if loom.recipe==1 else loom.row
    var axis=loom.prompt_axis()
    var title=["向上拉开面带","向右编进第二层","向下卷起杏酱"][step]
    var key=["W","D","S"][step]
    var hint="拖动面皮，或按住不放" if touch else "推动摇杆，或按住 A" if pad else "拖动、按 "+key+" 或按住空格"
    shade(.0,H-164.,W,164.,Color("2f140700"),Color("2c1b0bc4"))
    var extra=clampi(large,0,5)
    middle(title,cx,H-92.,27+extra,IVORY,BOLD,4,UNDER)
    middle(hint,cx,H-49.,21+extra,PARCH,BOLD,4,UNDER)
    var mark=Vector2(maxf(107.,cx-291.),H-84.)
    dot(mark.x,mark.y,43.,UNDER)
    dot(mark.x,mark.y,40.,LINE,2.)
    if loom.reach>.001:draw_arc(mark,40.,-PI*.5,TAU*loom.reach-PI*.5,44,SUNNY,5.,true)
    var shift=.0 if g.prefs.reduced else 4.21*sin(now*4.87)
    var to=mark+axis*(17.+shift)
    line(mark+axis*(-17.+shift),to,SUNNY,4.42)
    arrow(to.x,to.y,14.,SUNNY,axis.angle())
    if loom.recipe==0:
        for i in 2:
            var length1=66.
            var px=cx+191.+i*77.
            box(px,H-91.,length1+4.,14.,UNDER,7)
            box(px+2.,H-89.,length1,10.,Color("855637"),5)
            box(px+2.,H-89.,length1*maxf(.0,loom.cuts[i]),10.,MINT if i<step else SUNNY,5)
# The marker is on the ledge below a pastry, not over the pastry.
# A pastry can have four different decorations to tell apart.
func till_marks(t):
    if not t.ready_to_use(g) or g.craft.moving:return
    var choose=t.arm>=0
    var readback=t.study>.0 and not choose
    var shortfall=b.close_tray() and t.rate.gap()>0 and not t.rate.promised
    var wave=.0 if g.prefs.reduced else sin(t.time*6.4)
    var scale=minf(H,W*9./16.)/810.
    if shortfall or readback or choose:
        for j in 10:
            var match_row=t.owner[j]==t.watched if readback else j==t.arm if choose else t.rate.missing[j]>0
            if not match_row:continue
            var p=t.center(camera,j)
            var cy=p.y-scale*(39.1+wave*2.6)
            var accent=SUNNY if readback or choose else Color("82eefa") if t.split_sun(j) else IVORY
            var r=8.14 if readback or choose else 6.14
            star(p.x,cy,r+3.,DARK)
            star(p.x,cy,r,accent)
    if not choose and not readback:return
    for j in b.tray.size():
        var id="sort@"+str(j)
        if choose:
            if not t.eligible(b,j):continue
        elif j!=t.watched:continue
        var p=camera.unproject_position(g.galley.tray_point(j))
        var cy=p.y+68.*scale
        var hot=readback or ((pad or not touch) and t.cursor==j) or hover(id)
        var pts=[]
        for n in 49:
            var a=n*TAU/48.
            pts.append(p+Vector2(47.3*cos(a),14.+36.2*sin(a))*scale)
        stem(pts,UNDER,5.83 if hot else 4.)
        stem(pts,SUNNY if hot else IVORY,3.45 if hot else 2.)
        if readback:
            var parts=3-b.tray[j]
            box(p.x-parts*13.-4.,cy-13.,parts*26.+8.,29.,UNDER,14,IVORY,1,3)
            for n in parts:
                art("dough" if n==0 else "fruit",p.x+(n-(parts-1)*.5)*26.,cy,10.87)
        elif touch or pad:
            dot(p.x,cy,15.13 if hot else 12.7,UNDER)
            art("check" if hot else "fruit" if t.arm>=4 else "dough",p.x,cy,10.,SUNNY)
        else:keycap(str(j+1),p.x,cy,18,true,hot)
        if choose:register(id,Rect2(p.x-45.,p.y-29.,90.,cy-p.y+54.))
func till_hint(t):
    var n=20+large/2
    var msg=""
    if t.arm>=0:
        if t.first_roll()>=0:msg="找到另一半，把两只卷合成派"
        elif t.arm<4:msg="挑只派，分成两个卷"
        else:msg="挑个卷，加杏子做成派"
        var missing=t.warning(b)
        if missing!="":msg="这样做，"+missing
        if pad:msg+="   左右选    A 确认    B 放回"
        elif touch:msg+="   再点亮着的格子放回"
        else:msg+=("   1 – 3" if t.arm<4 else "   1 – 4")+"   Esc 放回"
    else:
        var lead="拨木盒" if touch else "↓   拨木盒" if pad else "F   拨木盒"
        if t.rate.ticketed:
            msg=(t.rate.hint(b) if b.close_tray() else t.rate.sign())+"   ·   "+lead
        elif t.mask==t.WHOLE:msg="十格十枚，都用上啦   ·   "+lead
        else:msg=("还剩一份面团" if b.dough()>0 else "还剩%d颗杏子"%b.fruit())+"   ·   "+lead
    button("shutters",msg,cx,130.,measure(msg,n)+70.,48.,2,"turn",n)
func old_recipe(iron):
    var cards=iron.cards
    var rec=cards.current()
    var many=cards.recipes.size()>1
    var ready=iron.phase=="ready" and not iron.latched
    var n=22+large/2
    shade(.0,.0,W,189.,Color("112e2bd2"),Color("192d2c00"))
    shade(.0,H-234.,W,234.,Color("13292300"),Color("142e2cd5"))
    edge_buttons()
    word("外婆的花模",109.,51.,29+large/2,PARCH,SONG,LEFT,4,UNDER)
    var old="第 %d 天   %s"%( [rec.day,rec.past] )
    var left=rec.before
    var right=rec.today
    var pin=iron.swallow
    if pin.sky>.0:draw_set_transform(Vector2(.0,-107.*smoothstep(.0,1.,pin.sky)),.0,Vector2.ONE)
    box(cx-345.,17.,690.,69.,Color("103934ef"),39,Color("ffd899"),2,5)
    word(old,cx-306.,50.,n,IVORY,REG,LEFT,0,UNDER,174.)
    word("%d 枚"%left,cx-46.,50.,n+3,PARCH,BOLD,RIGHT)
    arrow(cx,52.,13.,SUNNY,.0,true)
    word("今天   "+b.fair()[0],cx+38.,50.,n,IVORY,REG)
    var ink=SUNNY if left==right else Color("c3ef97") if right>left else Color("ffb083")
    word("%d 枚"%right,cx+300.,49.,n+6,ink,BOLD,RIGHT)
    if pin.sky>.0:canvas_reset()
    if many:
        word("旧配方   %d  /  %d"%[cards.at+1,cards.recipes.size()],W-48.,51.,n,PARCH,REG,RIGHT,4,UNDER)
    var name1="杏派 %d 只    甜卷 %d 只"%[rec.x,rec.y]
    if rec.warning!="":name1+="    ·    "+rec.warning
    elif Mailbag.pending(b):name1+="    ·    预订齐啦"
    if ready and iron.turn<=.0 and iron.travel<.006:
        if iron.motion=="bird":
            name1="把小海燕拖到点心上" if pin.aiming<0 else "松手，在第 %d 只印上海燕"%(pin.aiming+1)
            if pin.aiming==pin.index and pin.index>=0:name1="松手，取下燕子印"
        elif pin.notice>.0:name1=pin.hint
        elif not touch and iron.age>1.415:
            var tag="X  " if pad else "F  "
            tag+="小海燕" if pin.index<0 else "换一只" if pin.index+1<rec.pieces.size() else "收回"
            var at=iron.point(g,pin.HOME+Vector3.RIGHT*.156)
            if not pad:register("mould_pin",Rect2(at.x-8.,at.y-27.,measure(tag,19+large/2)+18.,48.))
            word(tag,at.x,at.y-4.,19+large/2,SUNNY if hover("mould_pin") else PARCH,BOLD,LEFT,4,UNDER)
    toast_label(name1,cx,H-160.,n+1,rec.warning!="" and pin.notice<=.0 and iron.motion!="bird")
    if ready:
        if many:
            var a="往左翻" if touch else "←   往左翻"
            var d="往右翻" if touch else "往右翻   →"
            button("mould_prev",a,cx-354.,H-77.,206.,61.,2,"",n)
            button("mould_next",d,cx+354.,H-77.,206.,61.,2,"",n)
        var prompt="朝下拉，或点这里压一炉" if touch else "往下拉    ·    A   压一炉" if pad else "朝下拖    ·    E   压一炉"
        if iron.motion=="stamp":prompt="松手，照着压一炉" if iron.want>.676 else "再往下拉一点"
        elif iron.motion=="turn" and many:prompt="松手换一炉" if absf(iron.want)>.457 else "向左或向右滑"
        button("mould_go",prompt,cx,H-77.,408.,73.,3,"",23+large/2)
    else:
        var note="压好以后，点心还能改" if not iron.pressed else "还可以挪一挪、换一换"
        middle(note,cx,H-79.,n,IVORY,BOLD,4,UNDER)

func make_food():
    if g.galley.mould.active:
        old_recipe(g.galley.mould)
        return
    if g.galley.handmade.active:
        by_hand()
        return
    shade(.0,.0,W,135.,Color("132f2dc4"),Color("192d2c00"))
    shade(.0,H-213.,W,213.,Color("17251f00"),Color("142b29cf"))
    edge_buttons()
    icon_button("ledger","book",W-56.,52.,28.)
    word("今日   "+b.fair()[0],109.,49.,25+large,PARCH,SONG,LEFT,5,UNDER)
    word("小满手记",W-104.,50.,19+large,IVORY,BOLD,RIGHT,4,SHADOW)
    var total=b.projected()
    var title="修铃还差 %d 枚"%maxi(0,10-total) if b.day==1 and total<10 else "够修风铃啦！" if b.day==1 else "今天能卖出多少？"
    if Mailbag.pending(b):
        prep_invitation(b)
        if Mailbag.fit(b):title="给阿浦他们的，齐啦！"
        elif not Mailbag.can_finish(b):title="还差预订，撤回或照常卖"
        else:
            var missing=Mailbag.short(b)
            var a=("杏派 %d"%missing.x) if missing.x else ""
            var c=("甜卷 %d"%missing.y) if missing.y else ""
            title="预订还差   "+a+("   " if a and c else "")+c
    var forecast=g.craft.plan
    var show_drop=not forecast.is_empty()
    var rhs=forecast.amount if show_drop else total
    var extra=61. if show_drop else .0
    var after_color=SUNNY if rhs<=total else Color("b6ff94")
    box(cx-151.-extra,16.,302.+2*extra,72.,Color("0e443def"),36,Color("ffd892"),2,6)
    art("coin",cx-111.-extra,51.,25.)
    word("预计收入",cx-74.-extra,49.,23+large,IVORY)
    if show_drop:
        word("%d"%total,cx+35.,50.,26,PARCH,BOLD,RIGHT)
        arrow(cx+56.,50.,12.,IVORY,.0,true)
    word("%d"%rhs,cx+83.+extra,49.,35,after_color,BOLD,RIGHT)
    word("枚",cx+91.+extra,50.,22,after_color)
    var kitch=g.galley
    # The lens fits the whole workbench on tall displays. Keep the
    # handles next to the actual roller, clear of the ingredient bins.
    var board_height=minf(H,W*9./16.)
    if b.room(1) and kitch.shaping<=.0 and not kitch.exchange.stand and not g.craft.moving and not g.lens.still_moving() and not is_instance_valid(kitch.rolling.dough):
        var p=camera.unproject_position(kitch.rolling.pin.global_position)
        var tag="亲手擀" if touch else "L3   亲手擀" if pad else "空格   亲手擀"
        var tip=p+Vector2(-.268*board_height,-26.-3.*sin(g.elapsed*2.958))
        var arrow_at=p+Vector2(-.119*board_height,.0)
        line(tip+Vector2(51.,4.),arrow_at,IVORY,2.)
        dot(arrow_at.x,arrow_at.y,5.6,IVORY)
        dot(arrow_at.x,arrow_at.y,3.1,SUNNY)
        tagged("knead",tag,tip.x,tip.y,19+large/2)
        register("knead",Rect2(p.x-.141*board_height,p.y-25.,.282*board_height,54.))
    if kitch.mould.available(g) and not g.lens.still_moving():
        var press_at=camera.unproject_position(kitch.rolling.pin.global_position)
        var label_at=press_at+Vector2(.268*board_height,-26.-3.*sin(g.elapsed*2.958))
        var knot=press_at+Vector2(.119*board_height,.0)
        line(label_at+Vector2(-47.,4.),knot,IVORY,2.)
        dot(knot.x,knot.y,5.6,IVORY)
        dot(knot.x,knot.y,3.1,SUNNY)
        tagged("mould",("↑   " if pad else "" if touch else "Q   ")+"外婆的花模",label_at.x,label_at.y,19+large/2)
    if kitch.handmade.flowers.available(g) and not kitch.exchange.stand and not g.lens.still_moving():
        var p=camera.unproject_position(kitch.rolling.pin.global_position)
        var tip=p+Vector2(.268*board_height,-26.-3.*sin(g.elapsed*2.958))
        var arrow_at=p+Vector2(.119*board_height,.0)
        line(tip+Vector2(-47.,4.),arrow_at,IVORY,2.)
        dot(arrow_at.x,arrow_at.y,5.6,IVORY)
        dot(arrow_at.x,arrow_at.y,3.1,SUNNY)
        tagged("frills",("R3   " if pad else "" if touch else "V   ")+"捏面花",tip.x,tip.y,19+large/2)
    for k in 2:
        var resource=(b.dough()-int(g.craft.placed)) if k==0 else b.fruit()
        var max_n=4 if k==0 else 6
        var x=cx+(1 if k==1 else -1)*minf(H*.53,cx-174.)
        var y=H*.361
        var c=Color("17483be0") if resource>0 else Color("653728db")
        box(x-113.,y-26.,226.,51.,c,26,Color("fff4c8cb"),1,5)
        art(["dough","fruit"][k],x-81.,y,19.)
        word(["面团","杏子"][k],x-50.,y-1.,23+large,PARCH)
        var next=forecast.left[k] if show_drop else resource
        if next!=resource:
            word(str(resource),x+25.,y-1.,22,IVORY,BOLD,RIGHT)
            arrow(x+44.,y,9.1,IVORY,.0,true)
            word(str(next),x+86.,y-1.,25,SUNNY,BOLD,RIGHT)
        else: word("%d / %d"%[resource,max_n],x+86.,y-1.,24,IVORY,BOLD,RIGHT)
        for j in max_n:
            var px=x+(j-(max_n-1)*.5)*24.
            dot(px,y+25.,8.,DARK)
            dot(px,y+25.,5.24,IVORY if j<resource else Color("537971"))
            if j<resource and k==1: dot(px,y+25.,5.36,SUNNY)
            if j>=next and j<resource: line(Vector2(px-5.,y+30.),Vector2(px+5.,y+20.),SCARLET,2.63)
            if j<next and j>=resource: dot(px,y+25.,5.4,MINT)
        var top=H-148.
        x=cx+(1 if k==1 else -1)*minf(H*.548,cx-217.)
        var id="mix@"+str(k)
        var ready=b.room(k)
        var edge=SUNNY if hover(id) else LINE if ready else Color("c9b68d")
        var card=Color("fff8df") if ready else Color("e8d8bd")
        if hover(id) and ready: card=Color("ffea9b")
        var r=Rect2(x-190.,top,380.,115.)
        box(x-190.,top+4.,380.,115.,Color("322721ae"),24)
        box(x-190.,top,380.,115.,card,24,edge,3,7)
        var head=b.GOODS[k]
        var key=("A" if k==0 else "X") if pad else str(k+1)
        if not touch:
            keycap(key,x-155.,top+35.,21,false,hover(id))
            word(head,x-125.,top+32.,31+large,PINE,SONG)
        else:
            art("sprout",x-151.,top+34.,18.,LEAF)
            word("做"+head,x-124.,top+33.,29+large,PINE,SONG)
        art("coin",x+71.,top+32.,18.)
        word("%d 枚"%b.price(k),x+159.,top+31.,23+large,RUST,BOLD,RIGHT)
        line(Vector2(x-157.,top+58.),Vector2(x+157.,top+58.),LINE,1.7)
        var need="面团 1 份    杏子 %d 颗"%(2-k)
        word(need,x-158.,top+83.,21+large,INK if ready else MUD)
        if ready: arrow(x+151.,top+83.,10.,RUST)
        else: word("不足",x+165.,top+84.,20,RUST,BOLD,RIGHT)
        register(id,r.grow(4.))
    var good=b.close_tray()
    var t=g.craft.tally
    var ty=H-174. if t.shown else H-181.
    if t.shown and t.rate.ticketed and not Mailbag.pending(b):
        title="车票上的整车原料值 %d 枚"%(t.rate.upper>>1)
        if good:
            title="和整车原料卖得一样多" if not t.rate.gap() else "比整车原料少 %d 枚"%(t.rate.gap()>>1)
    if g.craft.last_dough():title="RB   分一只杏派" if pad else "点一只杏派，分成两卷"
    elif g.craft.placed:title="再加一颗杏，做成甜卷"
    if show_drop and rhs!=total: title="松手后多 %d 枚"%(rhs-total) if rhs>total else "松手后少 %d 枚"%(total-rhs)
    var warn=forecast.get("order","")!=""
    if warn:title=forecast.order
    middle(title,cx,ty,23+large,SUNNY if warn else IVORY,BOLD,5,UNDER)
    if not b.tray.is_empty() or g.craft.placed:
        var key="退格" if not pad else "LB"
        var redo="撤回上一个" if touch else key+"  撤回"
        button("undo",redo,cx,H-128.,208.,43.,2,"turn",19+large)
    var pack="收起烤盘" if touch or (t.arm>=0 and not pad) else "收盘   "+("Y" if pad else "E")
    button("pack",pack if good else "还可以再做",cx,H-60.,298.,66.,3 if good else 4,"check" if good else "",24+large)
    for j in b.tray.size():
        var p=camera.unproject_position(g.galley.tray_point(j))
        var id="sort@"+str(j)
        register(id,Rect2(p-Vector2(46.,46.),Vector2(92.,99.)))
        if hover(id) and not g.craft.moving and not kitch.exchange.stand and t.arm<0:
            var badge=p+Vector2(30.,-29.)
            if g.craft.last_dough():
                dot(badge.x,badge.y,15.,LEAF)
                word("分",badge.x,badge.y-1.,17,IVORY,BOLD,CENTER)
            elif g.craft.last_time<=.0:
                dot(badge.x,badge.y,15.,RUST)
                art("close",badge.x,badge.y,10.)
    if t.shown:till_marks(t)
    if g.craft.moving and g.craft.target>=0:
        var at=camera.unproject_position(g.galley.tray_point(g.craft.target))
        dot(at.x,at.y,56.,SUNNY,3.)
    if g.toast_time<=0.:
        if g.craft.moving:
            toast_label(g.craft.subtitle,cx,136.,21,true)
        elif g.craft.last_time>0.:
            toast_label(g.craft.last,cx,136.,21,true)
        elif t.ready_to_use(g) and (t.arm>=0 or good and (t.rate.gap()>0 or pad or g.prefs.hints) or t.rate.ticketed and b.tray.is_empty() and g.prefs.hints):
            till_hint(t)
        elif g.craft.shortcut()!="" and (b.close_tray() or b.tray.size()>=2) and not g.craft.placed and (pad or not g.prefs.hints or b.fruit()==0):
            var split=g.craft.shortcut()=="split"
            var text="用剩下的面团，把杏派分成两卷" if split else "两卷合成一派，收回一份面团"
            if Mailbag.pending(b):
                var next=Mailbag.placed(b)+(Vector2i(-1,2) if split else Vector2i(1,-2))
                var missing=Mailbag.warning(Mailbag.pending(b),next.x,next.y)
                if missing!="":text=("分成卷，" if split else "合成派，")+missing
            var prefix="" if touch else "RB    " if pad else "R    "
            var n=20+large/2
            button("pair",prefix+text,cx,132.,measure(prefix+text,n)+87.,49.,2,"turn",n)
        elif g.prefs.hints and not pad and g.elapsed>1.1:
            var how="把面团和杏子拖进盘里，也可以点下方食谱"
            if Book.ROLL in b.tray and b.fruit()>0: how="往甜卷上再拖一颗杏，试试改成杏派"
            elif Book.PIE in b.tray: how="把杏派拖到杏篮退一颗杏，点一下则全部退回"
            if g.craft.last_dough():how="把面团拖到一只派上，分到两颗杏子"
            elif g.craft.placed: how="把杏篮里的果子拖到面团上"
            elif b.tray.count(Book.PIE)==2 and b.dough()>=1: how="把面团拖到杏派上，能分出两个甜卷"
            middle(how,cx,127.,20+large/2,IVORY,BOLD,5,UNDER)
func furnace():
    var stove=g.galley
    if stove.transfer.returning: return
    edge_buttons()
    if stove.transfer.active: return
    shade(0.,H-236.,W,236.,Color("14241f00"),Color("132922d8"))
    var hot=stove.in_zone>.54
    var speed="慢慢烤" if not hot else "香气冒出来了！"
    if stove.temp>.76: speed="先松手，歇一歇"
    var mid=maxf(367.,cx-minf(W*.157,H*.218))
    var r=Rect2(mid-243.,26.,486.,57.)
    box(r.position.x,r.position.y,r.size.x,r.size.y,UNDER,29,Color("ffeda0c8"),2)
    word("烘烤",mid-207.,54.,22+large,IVORY)
    box(mid-129.,46.,335.,16.,Color("0c302f"),8,Color("ffda8a73"),1)
    box(mid-129.,46.,335.*stove.browning,16.,SUNNY,8)
    star(mid-129.+335.*stove.browning,54.,10.,IVORY)
    var y=H-144.
    var span=minf(574.,.472*W)
    var x=mid-span*.5
    middle(speed,mid,y-54.,27+large,SUNNY if hot else IVORY,BOLD,5,UNDER)
    box(x-7.,y-13.,span+14.,35.,Color("4d3028"),19,Color("ffda94"),2,8)
    box(x,y-6.,span,21.,Color("c1623c"),10)
    box(x,y-6.,span*.578,21.,Color("749ead"),10)
    box(x+span*.437,y-6.,span*.32,21.,Color("ffcf60"),6)
    var pos=x+span*stove.temp
    dot(pos,y+4.,19.,Color("8b502c"))
    dot(pos,y+4.,16.,IVORY)
    dot(pos,y+4.,9.1,SUNNY if hot else RUST)
    arrow(pos,y-26.,9.,PARCH,TAU*.25,true)
    word("温",x-30.,y+4.,20,IVORY,BOLD,RIGHT,4,SHADOW)
    word("旺",x+span+26.,y+4.,20,IVORY,BOLD,LEFT,4,SHADOW)
    var hint="划动扇风或按住这里，让火候留在金色区"
    if not touch:hint="按住空格送风，松手降温，留在金色区"
    if pad:
        var force=hands.controller.fire()
        if force<=.0:hint="按住 A 或扣扳机扇风，松手降温"
        elif hands.fanning() or force>.549:hint="扇风中    ·    扳机松到一半可以保温"
        elif force>=.451:hint="正在保温    ·    让火候留在金色区"
        else:hint="火在变小    ·    往下压一点就能升温"
    button("fan",hint,mid,H-61.,581.,69.,3 if hands.fanning() or stove.draught.force>.0 else 2,"wind",22+large)
    if hot:
        for i in 3:
            var t=fposmod(now*.8+float(i)/3.,1.)
            star(pos-45.+i*33.,y-18.-t*54.,6.,colour(SUNNY,1.-t))
func first_mouthful():
    if hands.hidden:return
    var act=g.taste
    var cust=act.watching
    var t=cust.time-cust.lag
    var go="继续营业" if b.phase!=Book.CLOSED else "收摊"
    var refresh=cust.time<3.126+cust.lag and cust.steam>.046
    var n=20+large
    tagged("crumb@serve",go if touch else ("A   " if pad else "E   ")+go,W-115.,56.,n)
    icon_button("crumb@shoot","camera",53.,53.,28.)
    if touch:icon_button("crumb@hide","hide",274.,53.,24.)
    tagged("crumb@pin","挂相片" if touch else ("RB   " if pad else "Q   ")+"挂相片",164.,54.,n)
    if t>=.07 and t<2.63 and b.sold and b.flower_at(b.sold[-1]):
        toast_label(g.quest.last_name+"   "+g.quest.welcome,cx,68.,21+large)
    if refresh and t<2.91:
        var action="给点心扇扇风" if touch else ("按住 X  " if pad else "按住空格  ")+"给点心扇扇风"
        button("crumb@fan",action,cx,H-66.,335.,59.,3 if act.intensity>.17 else 1,"wind",n)
func folded_letter():
    if hands.hidden:return
    var w=g.skiff
    var done=w.mark==w.LAST
    var size=20+large
    var auto_label="自己来" if w.auto else "帮我折"
    edge_buttons()
    icon_button("skiff@shoot","camera",W-54.,54.,27.)
    icon_button("skiff@hide","hide",W-123.,54.,24.)
    tagged("skiff@pin","挂相片" if touch else ("RB  " if pad else "Q  ")+"挂相片",W-232.,54.,size)
    var panel_w=286.
    box(cx-panel_w*.5,22.,panel_w,78.,UNDER,27,colour(PARCH,.43),1,6)
    middle(w.LABEL,cx,49.,26+large,IVORY,SONG)
    for k in 7:
        var x=cx+27.*(k-3.)
        if k==w.mark:star(x,79.,8.,SUNNY,1.+now*1.1)
        else:dot(x,79.,5.6 if k<w.mark else 4.,SUNNY if k<w.mark else Color("9eab92"))
    var name1=w.Chart.COLOURS[w.paper][0]
    var guide="换张纸" if touch else ("左右  " if pad else "R  ")+name1
    var y_pos=H-62.
    tagged("skiff@ink",guide,W-115.,y_pos,size)
    var undo="上一步" if touch else ("LB  " if pad else "Z  ")+"上一步"
    if w.pos>.01:tagged("skiff@previous",undo,118.,y_pos,size)
    if not done:
        tagged("skiff@pass",auto_label if touch else ("Y  " if pad else "T  ")+auto_label,118.,y_pos-62.,size)
    var key0="" if touch else "A  " if pad else "E  "
    var label=key0+("放在点心旁边" if done else w.STEPS[w.mark])
    button("skiff@fold",label,cx,y_pos,351.,63.,3 if done else 1,"",23+large)
    if done:
        return
    if not w.auto:
        var hint="跟着箭头划动，也可以点一下" if touch else ("按住 X 连续折" if pad else "顺着折痕拖动，或按住空格连续折")
        middle(hint,cx,y_pos-59.,size,IVORY,BOLD,5,UNDER)
    if w.finger==-1 and w.aim==w.pos and w.pause<=.0 and not w.auto and not w.back and w.a.age>.5:
        var p=Vector2.ZERO
        var ph=.521 if g.prefs.reduced else smoothstep(.0,.842,fposmod(now,1.21))
        var arrows=1 if w.mark in [0,2,4] else 2
        for side in arrows:
            var dir=w.AXES[w.mark]
            if arrows==1:
                p=camera.unproject_position((w.a.at[0]+w.a.at[1])*.5)
            else:
                p=camera.unproject_position(w.a.at[side])
                if side==0:dir.x*=-1.
            p+=dir*(12.+ph*31.)
            var tip=p+dir*36.
            line(p,tip,UNDER,10.)
            line(p,tip,SUNNY,5.)
            arrow(tip.x,tip.y,16.,UNDER,dir.angle(),true)
            arrow(tip.x,tip.y,12.,SUNNY,dir.angle(),true)

func serve():
    if g.skiff.active:
        folded_letter()
        return
    if g.taste.active:
        first_mouthful()
        return
    if g.glaze.active:
        glaze_station()
        return
    if g.galley.sash.active:
        roll_window()
        return
    if b.phase!=Book.CLOSED:edge_buttons()
    shade(0.,H-172.,W,172.,Color("1c291e00"),Color("151f1cbc"))
    var spoken=q.sold_time>.0
    var client=g.crowd.order_key()
    var pen=IVORY
    var n=23+large
    var name1="街坊"
    var say1="我闻到了面包香……"
    var c=q.sold_time
    var ready=g.crowd.can_serve() and not spoken
    if spoken:
        say1=q.welcome
        name1=q.last_name
    elif ready:
        name1=g.crowd.ALIASES[client]
        say1=Tale.customers(client,b.order(),b)
    var span=measure(say1,n)
    var x=cx-12.
    var y=76.+bob(now*2.63)*1.91
    var w=maxf(319.,span+151.)
    var parcel=g.skiff.parcel
    var blurb=spoken or ready
    if parcel:
        if g.skiff.time>.849:
            var start=cx-.5*(measure(say1,26+large)+measure(name1,22+large)+38.)
            word(name1,start,H-72.,22+large,SUNNY,SONG,LEFT,5,UNDER)
            word(say1,start+measure(name1,22+large)+38.,H-72.,26+large,IVORY,BOLD,LEFT,5,UNDER)
    elif blurb:
        var l=x-w*.5
        poly([Vector2(x-46.,y+27.),Vector2(x-8.,y+32.),Vector2(x+4.,y+64.)],IVORY)
        box(l,y-37.,w,74.,IVORY,36,Color("f5d28a"),2,5)
        word(name1,l+24.,y-1.,n,RUST,SONG)
        line(Vector2(l+110.,y-18.),Vector2(l+110.,y+19.),LINE,2.)
        word(say1,l+129.,y-1.,n,INK,BOLD)
        if Mailbag.invited(b,q.last_key if spoken else client):
            postage(Mailbag.pending(b)-1,l-13.,y-11.,51.,1.,-.163,false)
    elif b.phase!=Book.CLOSED:
        toast_label("客人来啦",cx,y,22)
    var money_x=W-127.
    box(money_x-95.,30.,191.,54.,UNDER,26,Color("ffde8abc"),1)
    art("coin",money_x-63.,57.,19.6)
    var cash=str(b.tender)+(" / 10" if b.day==1 else "   枚")
    word(cash,money_x+67.,56.,24,SUNNY,BOLD,RIGHT)
    if spoken:
        middle("+ %d  枚"%q.last_price,money_x,109.-(1.36-minf(c,1.36))*18.,26,SUNNY,BOLD,5,UNDER)
    for j in b.tray.size():
        if b.sold.has(j): continue
        var pos=camera.unproject_position(g.galley.hand_positions(j))
        var id="sell@"+str(j)
        var type=b.tray[j]
        var pick=hover(id) or ((pad or not touch and hands.key(KEY_LEFT)) and q.selected_slot==j)
        var title=b.GOODS[type] if touch or pad else "%d   %s"%[b.tray.size()-j,b.GOODS[type]]
        var py=clampf(pos.y+167.,cy+225.,cy+284.)
        var bw=minf(164.,W*.148)
        button(id,title,pos.x,py,bw,54.,3 if pick else 1,"",22+large)
        register(id,Rect2(pos.x-bw*.65,pos.y-64.,bw*1.3,154.))
    if g.glaze.idle():small_order()
    if g.skiff.offered():
        var key0="" if touch else "L3   " if pad else "V   "
        var label_text="换一只纸船" if b.paper_ship else "给妈妈折只船"
        button("skiff@open",key0+label_text,151.,148.,253.,57.,3,"wind",20+large)
    if not spoken and g.taste.available():
        var label_text="趁热尝尝" if g.taste.invited else "请他尝尝"
        if not g.taste.invited and client in ["su","lin"]:label_text="请她尝尝"
        var left_key="" if touch else ("L3   " if pad else "V   ")
        button("crumb@try",left_key+label_text,127.,148.,201.,54.,3 if g.taste.invited else 1,"wind",20+large)
    if not spoken and b.phase==Book.OPEN:
        var how="点选点心，或把它拖到客人手里" if touch else "把点心拖给客人，也可以点击或按数字键"
        if g.glaze.idle() and b.Nectar.available(b)>0:
            how="点选点心送原味，也可以把它拖到蜜罐旁。"
        if g.craft.moving: how=g.craft.subtitle
        if pad: how="左右选择柜台上的点心，按 A 递给客人"
        middle(how,cx,H-47.,21+large,IVORY,BOLD,5,UNDER)
    elif b.phase==Book.CLOSED and not parcel:
        middle("这一炉卖完啦！",cx,H-70.,36+large,SUNNY,SONG,6,UNDER)
func water():
    var race=g.town.race
    edge_buttons()
    shade(0.,H-131.,W,131.,Color("15292500"),Color("152925c3"))
    var x=186.
    var y=151.
    box(26.,y-36.,320.,136.,Color("103f38e8"),25,Color("ffe49ea1"),1,8)
    word("把山泉引到磨坊",56.,y-4.,26,IVORY,SONG)
    for j in 3:
        var px=64.+j*48.
        dot(px,y+38.,14.,TIDE if race.connected>j else Color("315452"))
        if race.connected>j: art("check",px,y+38.,12.,PINE)
        else: dot(px,y+38.,12.,PARCH,1.67)
    word("已接通 %d 段"%race.connected,319.,y+39.,18,PARCH,BOLD,RIGHT)
    word("看着叶子，顺水找漏口。",54.,y+77.,18+large/2,Color("f6dfa6"),REG)
    if g.elapsed>.32:
        for j in 3:
            var pt=race.blocks[j].global_position+Vector3.UP*.28
            var loc=camera.unproject_position(pt)
            var id="gate@"+str(j)
            var hot=hover(id) or q.shelf==j and pad or q.dial.gate==j
            var c=SUNNY if hot else UNDER
            var face=PINE if hot else IVORY
            var off=Vector2(-59.,-50.) if j==0 else Vector2(65.,-52.) if j==1 else Vector2(74.,11.)
            var p=loc+off
            dot(p.x,p.y+2.,25.,Color("2d281c89"))
            dot(p.x,p.y,24.,c)
            dot(p.x,p.y,23.,SUNNY if not hot else PARCH,2.)
            if touch: art("turn",p.x,p.y,15.,face)
            else: middle(str(j+1),p.x,p.y-1.,22,face)
            register(id,Rect2(p.x-29.,p.y-29.,58.,58.))
    var subtitle="顺着圆盘转动木槽，也可以轻点" if touch else "拖着圆盘转，也可点按或用 1、2、3    ·    右键反转"
    if pad: subtitle="左右换一段，按 A 转动木槽"
    toast_label(subtitle,cx,H-54.,23+large)
func aside():
    var a=g.visits
    if a.speaker in g.crowd.people and g.crowd.people[a.speaker].screened:return
    var who=g.crowd.eye(a.speaker)+Vector3.UP*.519
    if camera.is_position_behind(who): return
    var at=camera.unproject_position(who)
    if at.x<.0 or at.x>W or at.y>H: return
    var message=a.small_line
    var n=21+large
    var width=measure(message,n)+56.
    var x=clampf(at.x,width*.5+61.,W-width*.5-61.)
    var y=clampf(at.y-36.,134.,H-277.)
    if g.mode=="sit": y=H-63.
    speech_area=Rect2(x-width*.5,y-29.,width,58.).grow(42.)
    var opacity=smoothstep(.0,.32,a.talk_time)
    box(x-width*.5,y-29.,width,58.,colour(IVORY,opacity),28,colour(LINE,opacity),2,5)
    middle(message,x,y-1.,n,colour(INK,opacity),BOLD)
func seat():
    var crumbs=not b.first_bake.is_empty() and g.birds.stage=="wait"
    if (g.elapsed>(6.31 if crumbs else 3.44) or g.birds.stage!="wait") and not hover("back") and not hover("capture") and not hover("seeds"):
        register("back",Rect2(W-222.,H-136.,211.,128.))
        register("capture",Rect2(22.,H-131.,131.,115.))
        if crumbs: register("seeds",Rect2(32.,19.,217.,75.))
        return
    if crumbs:
        var label="喂山雀" if touch else "喂山雀   "+("Y" if pad else "F")
        button("seeds",label,143.,58.,204.,55.,1,"dough",21+large)
    button("back","起身",W-131.,H-70.,157.,55.,2,"",23)
    icon_button("capture","camera",69.,H-70.,31.)
    hang_button(236.,H-70.)
func street_camera(x,y,r,labels):
    var now=g.moments.pose==g.moments.LETTER or g.moments.finder.pair.opportunity(g)!="" or g.moments.finder.flight.available(g)
    if now:
        var glow=.714 if g.prefs.reduced else .5+.5*sin(g.clock*7.38)
        dot(x,y,r+3.9+2.6*glow,colour(SUNNY,.64+.192*glow))
    var label=""
    if labels:
        label=("→ 抓拍" if pad else "P 抓拍") if now else "相机"
    icon_button("photo","camera",x,y,r,now,label)

func viewfinder():
    if hands.hidden:return
    var d=39.
    var m=g.moments
    for qx in [-1,1]:
        for qy in [-1,1]:
            var p=Vector2(cx+qx*(cx-d),cy+qy*(cy-d))
            stem([p-Vector2(0.,41.*qy),p,p-Vector2(41.*qx,0.)],IVORY,3.)
    var finder=m.finder
    var close=finder.active
    var label="点人或小动物对焦   ·   轻点空处隐藏按钮" if touch else ("右摇杆环视    ·    左摇杆变焦    ·    A 拍照" if pad else "点人或小动物对焦    ·    滚轮变焦    ·    H 隐藏    ·    空格拍照")
    if close:label=finder.caption()
    var showing=not close and m.chosen==m.LETTER
    var paper=close and finder.focus.family==finder.PAPER
    if paper and m.post.address and finder.extent>.74:
        label+="    ·    "+("左摇杆放大邮票" if pad else "点邮票放大")
    if paper:toast_label(label,cx,78.,23+large)
    elif not showing:middle(label,cx,76.,23+large,IVORY,BOLD,5,UNDER)
    if close or showing or finder.preferred:
        var title="看邮票" if showing else ("拍小满" if close else "拍"+finder.preferred.label)
        if finder.flight.active:title="拍小满" if finder.flight.inherited else "原视角"
        var icon="cat" if not showing and not close and finder.preferred.key=="cat" else "focus"
        var key="" if touch else ("  R3" if pad else "  V")
        button("subject",title+key,169.,78.,215.,53.,2,icon,21+large)
    if m.iris.offered:
        var lab=m.iris.LABELS[m.iris.stop]+("" if touch else ("  L3" if pad else "  B"))
        icon_button("iris","iris",87.,cy,30.,false,lab)
    var motion="继续" if finder.frozen else "定格"
    if finder.flight.active:motion="继续飞" if finder.flight.opening else "继续"
    var hot="" if touch else ("  LB" if pad else "  C")
    button("still",motion+hot,W-157.,78.,177.,53.,3 if finder.frozen else 2,"play" if finder.frozen else "pause",21+large)
    if finder.blink>.0 and not g.prefs.reduced:
        var a=smoothstep(.0,.33,finder.blink)
        var dy=73.+43.*a
        for i in [-1.,1.]:
            for j in [-1.,1.]:
                var p=Vector2(cx+dy*i,cy+dy*j)
                stem([p-Vector2(.0,20.*j),p,p-Vector2(20.*i,.0)],colour(SUNNY,a),3.)
    var pose=("X    " if pad else ("F    " if not touch else ""))+(("换一位" if finder.options.size()>1 else "变焦") if close else m.NAMES[m.chosen])
    var shot=("Y    " if pad else ("R    " if not touch else ""))+("找正面" if close else ("看风景" if m.close else "拍正面"))
    if paper:
        shot=("Y    " if pad else ("R    " if not touch else ""))+("看蜡印" if m.post.address else "看邮票")
        var next="换封信" if m.post.leaves.size()>1 else ("放大" if finder.extent>.72 else "缩小")
        pose=("X    " if pad else ("F    " if not touch else ""))+next
    if finder.pair.framed:shot=("Y    " if pad else ("R    " if not touch else ""))+"换一侧"
    if finder.flight.active:
        shot=("Y    " if pad else ("R    " if not touch else ""))+"换一侧"
        pose=("X    " if pad else ("F    " if not touch else ""))+finder.flight.LABELS[(finder.flight.setting+1)%3]
    hang_button(166.,H-85.)
    icon_button("capture","camera",cx,H-86.,44.,true)
    button("portrait",shot,cx-196.,H-85.,203.,56.,1,"turn",20+large)
    button("pose",pose,cx+196.,H-85.,211.,56.,2,"",21+large)
    button("back","返回",W-139.,H-85.,127.,54.,2,"",21+large)
    if not close:
        var n=6 if m.sweet else 5
        if m.has_letter():n+=1
        var which=n-1 if m.chosen==m.LETTER else m.chosen
        for i in n:
            dot(cx+196.+(i-float(n-1)*.5)*14.,H-45.,4.3 if i==which else 3.,SUNNY if i==which else IVORY)
    if touch:
        icon_button("zoom-in","star",W-79.,cy-54.,29.,false,"拉近")
        icon_button("zoom-out","wind",W-79.,cy+54.,29.,false,"拉远")
func decorate():
    var yard=g.yard
    var names=Book.NAMES
    var n=yard.selected
    var cost=Book.COSTS[n]
    edge_buttons()
    var budget=b.yard_funds()
    var label="可用陶贝  %d"%budget if not b.home else "陶贝与贝币  %d"%budget
    var price="外婆的礼物" if n==Book.TABLE else ("阿穗的礼物" if n==Book.HIVE else "用去 %d 枚"%cost)
    button("remove","收回附近",W-157.,53.,204.,55.,2,"turn",22)
    if b.home:
        var name1="装扮店面"+("" if touch else ("  RB" if pad else "  V"))
        button("dressing",name1,W-383.,53.,214.,55.,3 if b.rosettes else 2,"",22)
    box(104.,23.,300.,61.,Color("153d34ed"),31,Color("fbdda78d"),1)
    art("shell",137.,54.,19.)
    word(label,168.,51.,22,IVORY)
    word("%d / %d"%[b.purchases.size(),b.LIMIT],446.,50.,21,IVORY,BOLD,LEFT,5,UNDER)
    var place=g.bees.caption()
    var suggest=yard.DECOR_TIPS[n] if place=="" else place
    middle(suggest,cx,121.,21+large,PARCH,BOLD,5,UNDER)
    var y=H-76.
    var touch_pad=minf(H*.124,106.) if touch else 0.
    var choices=Book.TREASURES.size() if b.home else Book.TABLE
    var dx=minf(187.,(W-81.-touch_pad*2.)/float(choices))
    var sw=dx-9.
    var px=cx+touch_pad
    shade(.0,H-211.,W,211.,Color("0d211600"),Color("0d261fcc"))
    for k in choices:
        var id="select@"+str(k)
        var x=px+(k-(choices-1)*.5)*dx
        var ty=y-(13. if k==n else .0)
        var a=SUNNY if k==n else IVORY if hover(id) else Color("153d35e5")
        var c=DARK if k==n or hover(id) else PARCH
        box(x-sw*.5,ty-45.,sw,91.,a,19,Color("ffdf8bb5"),2,4)
        middle(names[k],x,ty-17.,21+large,c,BOLD,0,UNDER,sw-18.)
        var tint=[Color("65acc1"),IVORY,SCARLET,Color("b899e9"),SCARLET,Color("e2ae54"),Color("ff8760"),Color("ffba37")][k]
        if k in [1,2,3]: flower(x-23.,ty+18.,14.,tint,HONEY)
        else: art(["garden","","","","mail","sun","heart","star"][k],x-23.,ty+18.,14.,tint,a)
        middle("赠" if k in [Book.TABLE,Book.HIVE] else str(Book.COSTS[k]),x+16.,ty+16.,23,c)
        register(id,Rect2(x-sw*.5,ty-49.,sw,101.))
    var state="放下   ·   "+price if yard.valid else yard.message
    var amount=clampf(measure(state,23)+85.,246.,444.)
    var offset=px+56.
    button("plant",state,offset,H-196.,amount,61.,3 if yard.valid else 4,"check" if yard.valid else "",23+large/2)
    icon_button("rotate","turn",offset-amount*.5-51.,H-196.,29.)
    if not touch:
        var s="移动鼠标预览     E  放下     R  旋转     X  收回     G  返回"
        if pad: s="方向键切换     A  放下     左肩键旋转     B  返回"
        middle(s,px,H-260.,19+large,IVORY,BOLD,5,UNDER)
    else:
        var p=hands.base if hands.moving_id!=-1 else Vector2(126.,H-129.)
        dot(p.x,p.y,78.,Color("143e3653"))
        dot(p.x,p.y,72.,Color("fffae0a1"),2.2)
        var touch_stick=p+hands.stick*53.
        dot(touch_stick.x,touch_stick.y,28.,IVORY)


func ribbon():
    var r=g.chime
    if r.step!=r.ANSWER: edge_buttons()
    shade(.0,H-130.,W,130.,Color("18251500"),Color("1825158e"))
    var inset=97.
    var y=51.
    if r.step==r.TIE:
        var p=r.eye()
        var q=r.disc()
        if not r.lifting:
            var play=smoothstep(.14,1.26,r.elapsed)
            dot(p.x,p.y,24.+5.*cos(now*4.),colour(SUNNY,play*.29))
            dot(p.x,p.y,21.+4.*cos(now*4.),colour(IVORY,play*.95),2.6)
            if q.distance_to(p)>84.:
                for j in 5:
                    var v=fposmod(now*.58+j/5.,1.)
                    var pt=q.lerp(p,v)
                    dot(pt.x,pt.y,3.61,colour(PARCH,sin(PI*v)*play))
        toast_label("杏花……朝着海。",inset+119.,y,23,true)
        var task="把铜片往上拖，挂回铃里"
        if pad: task="按 A 把铜片挂回铃里"
        elif not touch: task+="    ·    空格"
        toast_label(task,cx,H-45.,21)
    elif r.step==r.PULL:
        box(inset,y-25.,174.,50.,UNDER,26.,Color("ffeab67e"),1.,6.)
        for j in 3:
            var glow=(r.pulse if j==r.count-1 else .0)
            var x=inset+36.+51.*j
            art("bell",x,y,17.+glow*4.,SUNNY if j<r.count else Color("759b8e"),UNDER)
            if glow>0.: dot(x,y,22.+(1.-glow)*23.,colour(PARCH,glow),2.1)
        var task="拉动红纸带，响三声"
        if pad: task="按 A 拉动纸带，响三声"
        elif not touch: task+="    ·    空格"
        toast_label(task,cx,H-45.,21)
        if r.drag_id==-1 and r.cooldown<.08 and r.age>.6:
            var tag=r.ribbon()
            var way=Vector2(r.side,0.)
            var glow=.58+.34*sin(now*4.3)
            var tip=tag+way*(91.+8.*sin(now*4.3))
            var colour_=colour(IVORY,glow)
            line(tag+way*45.,tip,colour_,3.)
            for k in [-1,1]:
                line(tip,tip-way*13.+Vector2.UP*9.*k,colour_,3.3)
    else:
        middle("第三声，飘过了防波堤。",cx,H-67.,27+large,PARCH,SONG,4,DARK)


func riding():
    var car=g.tram
    var rail=g.town.line
    if hands.hidden or car.stage in ["step","down","leap","fix","call"]: return
    var y=H-66.
    var names=rail.STOPS
    if g.mode=="depot":
        shade(.0,H-271.,W,271.,Color("14342b00"),Color("102f2ad6"))
        var note=""
        if b.wind_car:
            var j=0
            for i in 3:
                if i==car.here: continue
                var option="去"+names[i]
                if not touch and not pad: option=str(i+1)+"   "+option
                button("ride@"+str(i),option,cx-139.+j*278.,y,253.,62.,3 if car.dest==i else 1,"",23+large)
                j+=1
            if g.supper.ready():
                var text="试吃餐车" if not g.supper.Book.today(b) else "再坐餐车"
                button("diner",text+shortcut("F","Y"),W*.119,y,206.,61.,3,"",22+large/2)
            note="纸鸢号    ·    "+names[car.here]+" 站"
            if not touch: note+="      "+("方向键选择  A 上车" if pad else "左右选择  E 上车")
        elif car.here!=1:
            note="站牌上贴着一张便条，纸鸢号正在风车坡等新风叶。"
            button("join","去风车坡站" if touch else "去风车坡站    "+("A" if pad else "E"),cx,y,305.,62.,1,"pin",23+large)
        else:
            note="风叶不见了，车头上就剩一根光秃秃的轴。"
            if b.day>1:
                note="陶叔磨好了新风叶，料钱要八枚贝币。   手上有 %d 枚"%b.tender
                var price="装上风叶    −8"
                if not touch: price=("Y    " if pad else "R    ")+price
                button("repair",price,cx,y,314.,62.,3 if b.tender>=b.SERVICE_COST else 4,"coin",23+large)
            else:
                note="妈妈会带一片风叶回来。到时候，纸鸢号又能跑啦。"
                y+=59.
        middle(note,cx,y-84.,25+large,IVORY,BOLD,5,UNDER)
        button("back","离开",W-116.,H-66.,153.,54.,2,"",22)
        return
    var amount=clampf((car.distance-car.begin_at)/(car.end_at-car.begin_at),.0,1.)
    var span=206.
    var sx=121.
    var top=59.
    box(30.,top-25.,390.,50.,Color("09342ee1"),25,Color("e5cd9980"),1)
    middle(names[car.here],sx-43.,top-1.,19,IVORY)
    middle(names[car.dest],sx+span+43.,top-1.,19,IVORY)
    line(Vector2(sx,top),Vector2(sx+span,top),TIDE,2.)
    line(Vector2(sx,top),Vector2(sx+span*amount,top),SUNNY,3.)
    for i in 3:
        var part=(rail.stations[i]-car.begin_at)/(car.end_at-car.begin_at)
        if part>=.0 and part<=1.: dot(sx+span*part,top,5.3,IVORY)
    dot(sx+span*amount,top,9.,PINE)
    dot(sx+span*amount,top,6.8,HONEY)
    button("back","直接到站",W-132.,top,180.,50.,2,"",20)
    hang_button(W-349.,top)
    var size=23+large
    var text="看车窗" if car.pov else "看前方"
    var s0="摇铃"
    var s1="跳下车"
    if not touch:
        text+=("   Y" if pad else "   R")
        s0+=("   A" if pad else "   E")
        s1+=("   X" if pad else "   空格")
    icon_button("capture","camera",68.,y,31.)
    button("forward",text,229.,y,206.,57.,2,"turn",size)
    button("signal",s0,W-410.,y,178.,57.,2,"bell",size)
    if g.hero.can_fly: button("disembark",s1,W-172.,y,256.,59.,1,"wind",size)
    if touch and not car.pov:
        icon_button("zoom-in","star",W-68.,cy-52.,29.,false,"拉近")
        icon_button("zoom-out","wind",W-68.,cy+52.,29.,false,"拉远")
    if car.age<4.9:
        var tip="拖动环视，轻点隐藏界面" if touch else ("右摇杆环视" if pad else "拖动环视   ·   滚轮变焦   ·   H 隐藏")
        middle(tip,cx,y,19,IVORY,BOLD,5,UNDER)


func after_hours():
    var f=g.fairs
    var ev=f.program
    if f.hidden or ev==null: return
    icon_button("back","back",49.,52.,27.)
    icon_button("festival_photo","camera",W-49.,52.,27.)
    if f.stage=="meet":
        toast_label("和"+g.crowd.ALIASES[f.guest.name]+"在"+f.label()+"碰头",cx,H-72.,23)
        return
    if f.stage=="celebrate":
        if f.age<.69: return
        if f.season==4 and f.age<6.14:
            if f.age<.97: return
            if f.age<3.451: toast_label("妈妈，明年我也想去海上值一回夜。",cx,H-67.,24+large)
            else: toast_label("好呀。我们给外婆留一盏灯。",cx,H-67.,24+large,true)
            return
        shade(.0,.0,W,168.,Color("163734a2"),CLEAR)
        var text="小满的收藏  ·  "+f.MEMENTO[f.season]
        if f.season==1: text="小小的船队  ·  %d 艘蜡纸船"%b.tray.size()
        if f.season==2: text="把春天戴在帽子上"
        if f.season==3: text="风又回到集市啦"
        if f.season==4: text="今夜，岸上有人醒着"
        middle(text,cx,62.,45+large,PARCH,PEN,6,UNDER)
        var line="带回阁楼  ·  "+f.MEMENTO[f.season]
        if f.season==2: line="杏核珠 %d 颗   ·   在海员箱换戴花环"%ev.total
        if f.season==3: line="%d 架风车    ·    带回阁楼一架小的"%ev.mechanism.active.size()
        if f.season==4: line="港口亮了 %d 盏灯   ·   带一盏星灯回阁楼"%ev.lit
        if f.win: line+="    ✦    金边纪念章"
        middle(line,cx,121.,21+large,SUNNY,BOLD,4,UNDER)
        if f.age>1.17:
            var loop_key="" if touch else "    "+("Y" if pad else "R")
            var leave_key="" if touch else "    "+("A" if pad else "E")
            button("again","再玩一次"+loop_key,cx-132.,H-66.,224.,59.,2,"",23)
            button("party","回小镇"+leave_key,cx+131.,H-66.,228.,59.,0,"check",23)
        return
    if f.age<.667: return
    if f.season==1:
        var total=b.tray.size()
        var width_slot=194.+38.*total
        box(cx-width_slot*.5,22.,width_slot,58.,UNDER,29,Color("ffe4a9c2"),2,4)
        word("纸船野餐",cx-width_slot*.5+29.,50.,25+large,IVORY)
        for j in total:
            var x=cx-width_slot*.5+176.+j*38.
            star(x,50.,15.,SUNNY if j<ev.stamps else Color("527268"),.17*sin(now*2.81+j))
        if f.age<5.4 or ev.stamps==0:
            var action="方向键或 WASD 把船开到星星旁边"
            if touch: action="点水面或拖动，开到星星旁边"
            elif pad: action="拨左摇杆，把船开到星星旁边"
            toast_label(action,cx,H-51.,21+large)
        var ready=ev.recover<.01
        var label="鼓风" if ready else "接风"
        var hot="" if touch else "  "+("A" if pad else "空格")
        button("party",label+hot,W-141.,H-65.,207.,62.,0 if not ready else 3,"wind",22+large)
        if ev.aiming.is_finite():
            var p=camera.unproject_position(ev.ground(ev.aiming))
            dot(p.x,p.y,14.+2.94*sin(now*8.41),IVORY,2.1)
            star(p.x,p.y,6.,SUNNY)

    if f.season==2:
        var w=181.+36.*ev.total
        box(cx-.5*w,22.,w,58.,UNDER,29,Color("ffe4a9c2"),2,4)
        word("杏花树下",cx-w*.5+27.,50.,25+large,IVORY)
        for j in ev.total:
            var x=cx-w*.5+161.+36.*j
            var scale=13.86
            if ev.gathered==j+1: scale+=5.*sin(ev.pulse*PI)
            flower(x,51.,scale,Color("ffa69a") if j<ev.gathered else Color("6d877b"),SUNNY if j<ev.gathered else Color("435f56"))
        if ev.pulse>.26 and ev.catch_caption!="":
            middle(ev.catch_caption,cx,115.-18.*(1.-ev.pulse),24+large,SUNNY,BOLD,5,UNDER)
        if f.age<7.3 or ev.gathered==0:
            var msg="走到金圈里，用篮子接花"
            if touch: msg="点花朵或金圈，跑去接住它"
            elif pad: msg="拨左摇杆，跑到金圈里接花"
            toast_label(msg,cx,H-51.,21+large)
        var hot="" if touch else "  "+("A" if pad else "空格")
        button("party","跳起"+hot,W-141.,H-65.,207.,62.,3,"flower",22+large)

    if f.season==3:
        var m=ev.mechanism
        var key="  " if touch else ("  Y" if pad else "  R")
        var unkey="" if touch else ("  X" if pad else "  Z")
        var total=m.active.size()
        var status="风车  %d / %d"%( [m.count,total] )
        var desc="铜轮还剩 %d 枚"%m.left()
        var w=404.
        box(cx-w*.5,18.,w,55.,UNDER,28,Color("ffe4a9c2"),2,4)
        middle(status,cx-95.,46.,23+large/2,IVORY)
        dot(cx-7.,46.,3.,SUNNY)
        middle(desc,cx+85.,46.,23+large/2,SUNNY)
        button("gear_tip","问顾先生"+key,W-126.,H-61.,202.,58.,2,"",21+large/2)
        button("gear_back","退一步"+unkey,116.,H-61.,186.,58.,2,"",21+large/2)
        var help="把红轮和风车连起来"
        if ev.reminder>.0: help=ev.tip
        elif ev.flying: help="转起来啦！"
        elif touch: help="点空轴装轮子，点铜轮能取下"
        elif pad: help="方向键选轴    A  装上或取下"
        else: help="点轴装卸铜轮    ·    也可用方向键和 E"
        toast_label(help,cx,H-48.,21+large/2)

    if f.season==4:
        if ev.stage<0: return
        var sky=ev.caster
        box(cx-177.,22.,354.,57.,UNDER,28,Color("ffe4a9b5"),2,4)
        word("长夏星图",cx-149.,50.,25+large/2,IVORY)
        for j in 3:
            star(cx+8.+55.*j,50.,15.,SUNNY if j<ev.count else TIDE if j==ev.count else Color("557571"),.154*cos(now*3.+j))
        if sky.solved:
            var text=sky.VIEWS[ev.stage][2]
            if sky.found>.24: toast_label(text,cx,H-52.,23+large,true)
            return
        if sky.time<.48: return
        var c=["ffca58","80efff"]
        for i in 2:
            var d=camera.unproject_position(sky.front if i==0 else sky.rear)
            var ring=18.+4.*cos(now*4.21)-5.*i
            dot(d.x,d.y,ring,colour(Color(c[i]),.914),1.81)
            if i==0:
                for j in 4:
                    var v=Vector2.RIGHT.rotated(j*PI*.5)
                    line(d+v*(ring+4.),d+v*(ring+9.),SUNNY,2.)
        var text="拖动星图，让金星和蓝星重合"
        if pad: text="用左摇杆，让金星和蓝星重合"
        elif not touch: text="用方向键或拖动，让金星和蓝星重合"
        if sky.time<6.7: toast_label(text,cx,H-53.,21+large/2)
        if sky.time>4.17:
            var hot="" if touch else "  "+("A" if pad else "E")
            button("party","和妈妈一起"+hot,W-144.,H-68.,226.,58.,2,"",21+large/2)


func tea_service():
    if hands.hidden:return
    var a=g.tea
    var table=a.service
    var close=a.running and a.task<2 and a.t>.536 and a.t<3.274
    if not close:
        button("back","起身",94.,54.,128.,52.,2,"back",21+large/2)
        icon_button("capture","camera",W-56.,54.,30.)
        icon_button("clear_tea","hide",W-139.,54.,25.,false,"")
        if a.saying=="" and a.can_act():hang_button(W-296.,54.)
    if a.saying!="":
        var line=a.saying
        var n=24+large
        var w=minf(W-362.,measure(line,n,BOLD)+103.)
        var x=cx-w*.5
        var y=54.
        box(x,y-27.,w,55.,Color("123b36da"),28,Color("ffecb373"),1,2)
        var actor="妈妈" if a.speaker==1 else "小满"
        word(actor,x+21.,y-1.,19+large/2,SUNNY,BOLD)
        middle(line,cx+26.,y-1.,n,IVORY,BOLD,0,UNDER,w-84.)
    if not a.can_act():return
    var at=camera.unproject_position(table.focus(a.task))
    var size=25.+3.*cos(now*5.89)
    var pos=at+Vector2(.0,-size-15.)
    if not a.running and a.task<4:
        draw_circle(pos,13.,Color("274435a7"))
        star(pos.x,pos.y,11.,SUNNY,now*.17)
    var cmd="" if touch else "    "+("A" if pad else "E")
    var caption=("接着倒" if a.running else a.label())+cmd
    var wide=maxf(233.,measure(caption,24+large/2)+80.)
    button("pour",caption,cx,H-66.,wide,60.,3,"heart" if a.task==2 else "",24+large/2)
    if a.can_launch():
        var note="吹纸船" if touch else ("LB  " if pad else "F  ")+"吹纸船"
        tagged("teasail",note,122.,H-66.,20+large/2)
    if a.task==2:
        var txt="换句话" if touch else "换句话  "+("Y" if pad else "R")
        button("toast",txt,cx+wide*.5+106.,H-66.,163.,53.,2,"turn",20+large/2)
    if a.task<2 and not a.running and a.age>2.031 and a.wind_time<.0:
        var txt=("把壶拖向蓝杯子" if a.task==0 else "把红杯子推向妈妈") if not pad else "按住 A，松开停下"
        if not touch and not pad:txt+="    ·    也可以按住 E"
        middle(txt,cx,H-129.,20+large/2,IVORY,BOLD,4,UNDER)

func roll_window():
    var o=g.galley.sash
    button("back","略过" if touch else "略过  "+("B" if pad else "Esc"),W-106.,48.,148.,47.,2,"",19+large/2)
    var note="一起开窗，说好了的。" if 10 in b.letters else "小满，我来拉右边！"
    if o.joined and o.t<1.784:
        middle("妈妈　"+note,cx,H-74.,24+large,IVORY,SONG,5,UNDER)
    elif o.t>1.448 and o.t<3.868:
        var hint="向下拖动，帮小满拉一把" if touch else "按住 "+("A" if pad else "E")+"，拉起橱窗"
        if o.speed<1.14:
            middle(hint,cx,H-65.,22+large,IVORY,BOLD,5,UNDER)
        else:
            var knot=camera.unproject_position(o.grips[0].global_position)
            star(knot.x-21.,knot.y-14.,8.,SUNNY,now*1.46)
    elif o.joined and o.t>3.868:middle("妈妈　开店喽！",cx,H-72.,25+large,IVORY,SONG,5,UNDER)

func honey_collect():
    var v=g.bees
    var sc=v.scouts
    edge_buttons()
    if v.stage in ["approach","water"]: return
    var flowers=v.Nectar.jars(sc.ready())
    var saved=v.Nectar.jars(v.Nectar.budget(b))
    var hint="每种花能接一勺蜜"
    var action="再去找花"
    var how="" if touch else ("   A" if pad else "   E")
    var label="明早" if b.phase==b.CLOSED else "今天"
    box(W-354.,26.,322.,58.,UNDER,28,Color("ffdf8c94"),1,4)
    for j in 3:
        var x=W-324.+j*34.
        var present=(v.Nectar.budget(b)&(1<<j))!=0
        var picked=(sc.ready()&(1<<j))!=0
        var col=Color(sc.COLORS[j]) if present or picked else Color("b1c6ac63")
        flower(x,54.,13.1,col,HONEY)
    word(label+"的蜜   "+str(saved)+" / 3",W-219.,53.,22+large/2,IVORY)
    match v.stage:
        "done":
            hint="开店时，把蜜淋在喜欢的点心上吧。"
            action="接好啦  ·  %d 勺"%saved
        "watch":
            if flowers:
                action="拧开龙头  ·  接 %d 勺"%flowers
                hint="看，蜜蜂给小屋点灯了。"
                var p=camera.unproject_position(sc.tap.global_position)
                register("gather_honey",Rect2(p-Vector2(65.,63.),Vector2(130.,126.)))
            elif saved==3:
                hint="三勺都装好啦，留给"+label+"的客人。"
                action="收好罐子"
            elif sc.bed==0: hint="金圈里种些花，蜜蜂就有地方去了。"
            elif sc.bed!=sc.have:
                if sc.returning():
                    hint="等它把花粉带回小屋……"
                    action="等一等" if v.waiting<.01 else "蜜蜂在路上"
                else:hint="花枝有点蔫，过去浇浇水吧。"
            else:
                hint="这种蜜已经接过啦，再种点别的花吧。"
        "draw":
            hint="亮晶晶的，像一罐落日。"
            action="关小龙头" if v.armed else "继续接蜜"
            if v.till>=3.:return
    shade(.0,H-162.,W,162.,Color("09282100"),Color("09282199"))
    middle(hint,cx,H-127.,21+large,IVORY,BOLD,5,UNDER)
    button("gather_honey",action+how,cx,H-62.,maxf(254.,measure(action+how,22+large)+81.),61.,3,"",22+large)

func companion():
    if hands.hidden:return
    var c=g.pal
    var menu=not touch
    var ok="  A" if pad else ("  E" if menu else "")
    var pet="  X" if pad else ("  空格" if menu else "")
    if c.phase=="pat":
        if c.age<.29:return
        var offset=1.-smoothstep(.29,.55,c.age)
        var y=H-63.+offset*116.
        if c.can_lift:
            button("liftcat","抱起来"+ok,W-133.,y,195.,58.,2,"",22+large)
            button("caress","挠耳朵"+pet,W-349.,y,201.,58.,1,"",22+large)
            if g.scout.permitted():
                button("findit","你带路"+shortcut("X","Y"),W-572.,y,206.,58.,1,"",22+large)
        else:
            button("caress","挠耳朵"+pet,W-133.,y,201.,58.,1,"",22+large)
        return
    if c.phase!="walk":return
    if touch and not c.front:
        var base=hands.base if hands.moving_id!=-1 else Vector2(157.,H-151.)
        dot(base.x,base.y,78.,Color("153f4328"))
        dot(base.x,base.y,75.,Color("fff7d99c"),2.)
        var knob=base+hands.stick*55.
        dot(knob.x,knob.y,31.,Color("fff7d9bb"))
    var key="  Y" if pad else ("  R" if menu else "")
    if c.front:
        hang_button(163.,69.)
        var prompt="眨眨眼"+shortcut("F","LB")
        if c.blink_time<.0:
            button("blink",prompt,164.,H-65.,199.,57.,2,"heart",21+large)
    icon_button("capture","camera",W-85.,79.,34.)
    button("back","放下"+ok,W-128.,H-65.,177.,57.,2,"",22+large)
    button("caress","蹭蹭"+pet,W-326.,H-65.,195.,57.,1,"",22+large)
    button("catcam",("走走" if c.front else "合影")+key,W-528.,H-65.,175.,57.,1,"",22+large)

func hang_button(x,y):
    var key="" if touch else ("  RB" if pad else "  Q")
    button("hang","挂在阁楼"+key,x,y,206.,57.,2,"",21+large)

func kitten_walk():
    var tour=g.scout
    var waiting=not tour.hint.is_empty()
    if not tour.active() and not waiting:return
    var pos=g.pets.cat.position+Vector3.UP*.843
    var away=camera.is_position_behind(pos)
    var p=camera.unproject_position(pos)
    var cone=Vector2(cx,cy)
    var edge=Vector2(cx-(149. if touch else 95.),cy-167.)
    if waiting and (away or not Rect2(118.,154.,W-236.,H-342.).has_point(p)):return
    if away or not Rect2(cone-edge,edge*2.).has_point(p):
        var dir=camera.global_transform.basis.inverse()*(pos-camera.position)
        var h=Vector2(dir.x,dir.z).normalized()
        if h==Vector2.ZERO:h=Vector2.DOWN
        var loc=cone+h/maxf(absf(h.x)/edge.x,absf(h.y)/edge.y)
        dot(loc.x,loc.y,25.,UNDER)
        dot(loc.x,loc.y,24.,SUNNY,1.)
        art("cat",loc.x,loc.y,14.,IVORY,Color("de8527"))
        var m=loc+h*34.
        arrow(m.x,m.y,9.,UNDER,h.angle(),true)
        arrow(m.x,m.y,7.,SUNNY,h.angle(),true)
        return
    if not g.prefs.reduced:p.y+=3.31*sin(now*4.6)
    var ink=Color("154d3e")
    if waiting:
        var mark=tour.hint
        var msg="跟上"+shortcut("X","↓")
        var r=Rect2(p.x-77.,p.y-35.,154.,56.)
        box(r.position.x,r.position.y,r.size.x,r.size.y,IVORY,24,ink,2.,4.)
        dot(p.x-13.,p.y+26.,7.,IVORY)
        dot(p.x-23.,p.y+37.,3.4,IVORY)
        art(mark.icon,p.x-48.,p.y-7.,17.,ink,HONEY)
        middle(msg,p.x+21.,p.y-9.,21+large/2,ink)
        register("findit",r)
    elif tour.waiting or tour.phase=="dig":
        var item=tour.goal
        dot(p.x,p.y,21.,UNDER)
        dot(p.x,p.y,20.,SUNNY,1.6)
        if tour.phase=="dig":art(item.icon,p.x,p.y,13.,IVORY,HONEY)
        else:middle("!",p.x,p.y-2.,27,SUNNY,BOLD)
    else:
        var q1=p+Vector2(.0,13.)
        arrow(q1.x,q1.y,11.,UNDER,PI*.5,true)
        arrow(q1.x,q1.y-2.,8.,SUNNY,PI*.5,true)

func poolside():
    var bay=g.cove
    var plan=bay.q
    if hands.hidden:return
    var motion=plan.stage in ["inspect","change","refuse","welcome"]
    icon_button("back","back",52.,54.,30.)
    if motion and bay.speak<=.0:return
    if not motion:
        box(99.,26.,234.,57.,UNDER,27,Color("ffdf975c"),1.49,3.)
        art("tenant",132.,54.,19.,IVORY,Color("fc754c"))
        word("搬家日",165.,53.,22+large/2,IVORY)
        for i in 3:
            dot(254.+29.*i,55.,9.4,Color("92b7a4") if i>=plan.reached else Color("fed775"))
            if i<plan.reached:art("check",254.+29.*i,54.,6.3,INK)
        icon_button("capture","camera",W-54.,54.,30.)
        if bay.finished:hang_button(W-212.,54.)
    var y=H-61.
    if bay.finished:
        button("unshade","再看一次"+shortcut("R","Y"),cx-129.,y,224.,57.,1,"",22+large)
        button("movein","起身"+shortcut("E","A"),cx+131.,y,219.,57.,3,"",22+large)
    elif plan.available() and bay.clock>=bay.locked:
        if not touch:
            if plan.actor<0:
                var tip="摇杆移动伞影，A 招呼小蟹" if pad else "按数字选一只，或拖动伞影"
                var w=measure(tip,21+large/2,BOLD)+56.
                box(cx-w*.5,y-26.,w,54.,UNDER,26)
                middle(tip,cx,y-2.,21+large/2,IVORY,BOLD)
            else:
                button("unshade","松手"+shortcut("R","Y"),cx-132.,y,162.,56.,2,"",21+large/2)
                button("movein","往空壳去"+shortcut("E","A"),cx+96.,y,246.,58.,3,"",22+large)
        else:
            if plan.actor<0:
                button("movein","点一只小蟹，拖动伞影",cx,y,332.,54.,2,"",21+large/2)
            else:
                button("unshade","松手",cx-99.,y,133.,57.,2,"",22+large/2)
                button("movein","往空壳去",cx+91.,y,201.,59.,3,"",22+large)
        if bay.lens_shift<.24:
            for i in 3:
                if not plan.eligible(i):continue
                var point=bay.scene.location(plan.points[i],.127)
                var pic=camera.unproject_position(point)
                if not touch and not pad and plan.actor<0:
                    var p=camera.unproject_position(point+Vector3.UP*(.162+.046*i))
                    var r=20.
                    dot(p.x,p.y,r+1.,UNDER)
                    dot(p.x,p.y,r,Color("ffe3a2"),1.61)
                    middle(str(i+1),p.x,p.y-1.,23,IVORY,BOLD)
                    register("shelter@"+str(i),Rect2(p.x-31.,p.y-31.,62.,62.))
                if i==plan.actor and plan.stage=="curious":
                    art("heart",pic.x,pic.y-61.,14.,Color("ff5947"))
            if plan.actor>=0 or (plan.quiet>4.6 and g.prefs.hints):
                var p=camera.unproject_position(bay.scene.location(plan.space(),.223))
                p.y-=19.+4.1*bob(now*4.11)
                var tint=Color("fff3c1")
                dot(p.x,p.y,21.,UNDER)
                art("shell",p.x,p.y,14.)
                arrow(p.x,p.y+25.,8.,tint,PI*.5,true)
    if bay.speak>.0:
        var font=21+large/2
        var w=measure(bay.say,font,BOLD)+63.
        var pos=H-79. if motion or bay.clock<bay.locked else H-134.
        box(cx-w*.5,pos-24.,w,55.,Color("153732f4"),24,Color("e1d79aab"),1.6,2.)
        middle(bay.say,cx,pos+1.,font,IVORY,BOLD)
