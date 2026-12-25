extends "res://ui/nautical.gd"
## A job on the bread table. Only offer a calculation after the tray
## has changed hands, based on the quantities the player really ordered.
var sample_pair=Vector2i(-1,-1)
func cater():
    if hands.hidden:return
    var job=g.provisions
    if job.stage=="receipt":
        if job.drawer:
            box(.0,.0,W,H,Color("092c2aab"))
            freight_book(true)
        else:paid_ticket(job)
        return
    if job.stage=="deliver":
        var who=job.title
        var txt=job.line
        if job.age>2.44:
            who="小满"
            txt="你那份在船长室！" if job.qty.x and job.qty.y else "那我下回再多做一点！"
        var label=who+"　"+txt
        toast_label(label,cx,H-66.,22+large)
        tagged("packnow","略过"+shortcut("E","A"),W-106.,H-62.,18+large)
        return
    icon_button("back","back",55.,53.,29.)
    icon_button("pause","pause",W-52.,53.,28.)
    icon_button("capture","camera",W-125.,53.,28.)
    var work=job.stage in ["work","seal"]
    var tw=303. if not work else 268.
    box(106.,25.,tw,57.,NAVY,27,colour(BRASS,.644),2,5)
    skiff(139.,54.,21.,IVORY,BRASS)
    if not work:
        word("早班船",176.,53.,22+large,IVORY,SONG)
        word("装好  %d / %d"%[job.packed.size(),job.cap],281.,53.,19+large/2,SUNNY)
    else:
        var label=Freight.ORDERS[job.kind]
        word(label,172.,53.,22+large,IVORY)
        word("× %d"%job.left(job.kind),304.,53.,19+large/2,SUNNY)
    if job.cooking() or job.filled(1):
        var done=job.filled(1)
        var x=W-321.
        var heat=job.ticket[3]/Freight.OVEN
        var circle=x-85.
        box(x-116.,25.,232.,57.,PARCH,29,LINE,2,5)
        dot(circle,53.,21.,PINE)
        draw_arc(Vector2(circle,53.),16.,-PI*.5,TAU*heat-PI*.5,26,BRASS,3.46,true)
        var angle=sin(now*28.)*job.bell*.21
        draw_set_transform(Vector2(circle,53.),angle,Vector2.ONE)
        art("bell",.0,.0,10.,BRASS)
        canvas_reset()
        word("盐花酥",x-50.,53.,20+large/2,INK)
        var txt="好了" if done else "%d 秒"%ceili(Freight.OVEN-job.ticket[3])
        word(txt,x+91.,53.,20+large/2,RUST if done else GREEN,BOLD,RIGHT)
        if done:register("bench@1",Rect2(x-115.,25.,230.,56.))
    if work:
        operating(job)
        return
    var y=H-64.
    if job.completed():
        button("packnow","喊妈妈来拿"+shortcut("E","A"),cx,y,321.,64.,0,"bell",24+large)
        return
    var dragging=job.stage=="drag"
    var plating=job.stage in ["drag","place","restore"]
    var cooked=job.filled(0) or job.filled(1)
    var lens=g.lens.cam
    if cooked or dragging:
        var center=lens.unproject_position(job.tools.tray.global_position)
        var col=SUNNY if job.above else IVORY
        for dx in [-1,1]:
            for dy in [-1,1]:
                var p=center+Vector2(dx*187.,dy*69.)
                stem([p-Vector2(dx*31.,.0),p,p-Vector2(.0,dy*18.)],DARK,7.)
                stem([p-Vector2(dx*31.,.0),p,p-Vector2(.0,dy*18.)],col,4.)
        if dragging and job.above:
            star(center.x,center.y-99.,14.,SUNNY)
    var suggested=job.suggested()
    var h=21+large
    for i in 2:
        if job.qty[i]<=0:continue
        var side=2.*i-1.
        var x=cx+side*413.
        var name=job.label(i)
        var hotkey=shortcut(str(i+1),"←" if i==0 else "→")
        var count=job.left(i)
        var possible=job.usable(i) and not plating
        var ready=job.filled(i)
        if count==0:
            box(x-121.,y-26.,242.,52.,UNDER,27)
            art("check",x-78.,y,14.,SUNNY)
            middle(name,x+12.,y,21+large,IVORY)
            continue
        var cap=" ×%d"%count if not ready and not job.cooking() else ""
        if i==0 and not ready:cap=" ×%d"%count
        button("bench@"+str(i) if possible else "",name+cap+(hotkey if possible else ""),x,y,274.,61.,(3 if ready else 0) if possible else 4,"",23+large)
        if possible and g.prefs.hints:
            var p=lens.unproject_position(job.marker(i))
            p.y-=81. if ready else (125. if i else 81.)
            var hint="装盘" if ready else Freight.GOODS[i]
            tag_tool(hint,p,ready,i)
    var text=job.instruction()
    if dragging:text="松手装盘" if job.above else "移到托盘上"
    if not plating and suggested<0 and job.cooking():
        button("packnow","等铃响"+shortcut("E","A"),cx,y,211.,56.,1,"",22+large)
        return
    if g.prefs.hints and job.stage!="place":
        var n=19+large/2
        var size=minf(543.,measure(text,n)+38.)
        box(cx-.5*size,y-23.,size,46.,UNDER,23)
        middle(text,cx,y,n,IVORY,BOLD,0,UNDER,size-22.)
func tag_tool(text,pos,a,i):
    var y=pos.y+(2.46*sin(now*3.471+i) if not g.prefs.reduced else .0)
    var col=SUNNY if a or hover("bench@"+str(i)) else IVORY
    arrow(pos.x,y+26.,9.,DARK,PI*.5,true)
    arrow(pos.x,y+24.,9.,col,PI*.5,true)
    box(pos.x-53.,y-19.,106.,38.,UNDER,19,colour(col,.714),1,4)
    shipping_mark(i,pos.x-28.,y,14.)
    middle(text,pos.x+14.,y,19+large/2,col)
    register("bench@"+str(i),Rect2(pos.x-53.,y-19.,106.,52.))
func operating(job):
    var k=job.kind
    var busy=job.stage=="work"
    var t=job.ticket[k+1]
    var y=H-71.
    var n=21+large/2
    var action="按住转动" if not k else "按住压下"
    var title=action+shortcut("空格","A")
    var r=clampf(t,.0,1.)
    var x=W-206.
    var tip="沿着轮子转两圈" if not k else "把木柄往下拉"
    var icon="turn" if not k else "dough"
    shade(.0,H-147.,W,147.,CLEAR,Color("142e2a93"))
    button("press_tool" if busy else "",title if busy else "拧紧了！" if not k else "合上啦！",x,y,289.,67.,0 if busy else 3,icon,24+large)
    var p=Vector2(71.,y)
    dot(p.x,p.y,41.,NAVY)
    dot(p.x,p.y,33.,colour(LINE,.383),4.)
    if r>.002:draw_arc(p,33.,-PI*.5,(r-.25)*TAU,42,SUNNY,4.67,true)
    middle("%d%%"%roundi(r*100.),p.x,p.y,19,IVORY)
    word(tip,137.,y,n,IVORY,BOLD,LEFT,5,UNDER)
    if not busy or not g.prefs.hints or job.age<.527:return
    var cam=g.lens.cam
    if k==0:
        var radius=.205
        var orbit=job.tools.spinner
        var sweep=.0 if g.prefs.reduced else now*2.091
        var strength=1.-.791*smoothstep(.012,.18,t)
        if t>.32 and job.warmup<=.0 and job.hands_id<0:strength=.574
        var col=colour(PARCH,strength)
        # Project an arc in the wheel's plane so fingers can trace the rim.
        for j in 3:
            var a=TAU*j/3.+sweep
            var steps=[]
            for i in 14:
                var v=Vector2.from_angle(a-(13-i)*.096)*radius
                steps.append(cam.unproject_position(orbit.get_parent().to_global(orbit.position+Vector3(v.x,-v.y,.021))))
            stem(steps,colour(UNDER,strength),4.4)
            stem(steps,col,2.27)
            arrow(steps[-1].x,steps[-1].y,9.7,col,(steps[-1]-steps[-2]).angle(),true)
    else:
        var center=cam.unproject_position(job.tools.handle())
        var start=center+Vector2(86.,-.0)
        var end=start+Vector2(-28.,103.-t*57.)
        line(start,end,UNDER,6.)
        line(start,end,PARCH,3.)
        arrow(end.x,end.y,17.,PARCH,(end-start).angle(),true)
func paid_ticket(job):
    shade(.0,.0,W,H,Color("163a2f04"),Color("122f37ac"),true)
    var x=W-531.
    var y=cy-313.
    var center=x+235.
    var n=20+large/2
    var rates=Freight.tariff(job.sale_day)
    box(x,y,470.,626.,PARCH,26,LINE,3,21)
    box(x+12.,y+12.,446.,602.,CLEAR,18,LINE,1)
    skiff(x+57.,y+68.,28.,SEA_INK,HONEY)
    word("早班船已签收",x+111.,y+61.,33,PINE,SONG)
    middle("晴岚港    ·    第 %d 天的预订"%job.sale_day,center,y+123.,n,MUD)
    for j in 2:
        var yy=y+183.+59.*j
        shipping_mark(j,x+49.,yy,18.)
        word(Freight.ORDERS[j],x+83.,yy,22+large/2,INK)
        word("%d 份 × %d"%[job.qty[j],rates[j]],x+226.,yy,n,MUD)
        word("%d 枚"%(job.qty[j]*rates[j]),x+427.,yy,n,GREEN,BOLD,RIGHT)
    for j in 30:
        var u=x+36.+j*13.487
        line(Vector2(u,y+289.),Vector2(u+7.61,y+289.),LINE,2.)
    art("coin",x+62.,y+345.,23.,HONEY)
    word("+ %d"%job.cash,x+99.,y+342.,41,RUST)
    word("现有 %d 枚"%b.tender,x+426.,y+347.,n,GREEN,BOLD,RIGHT)
    var text="明天船上的客人会换一批，价钱也会变。"
    if job.overlap>.18:text="趁着烘烤的工夫，你摇了 %.1f 秒榨汁机。"%job.overlap
    elif job.qty.x and job.qty.y:text="下回烤酥的时候，腾出手就能榨汁。"
    middle(text,center,y+415.,n,INK,REG,0,UNDER,392.)
    button("tally","再试试装船"+shortcut("B","Y"),center,y+481.,369.,55.,1,"",21+large)
    button("packnow","收好钱袋"+shortcut("E","A"),center,y+557.,369.,58.,0,"",23+large)
func try_hold(pair):
    sample_pair=Vector2i(clampi(pair.x,0,3),clampi(pair.y,0,2))
    g.sound.play("pat",-7.,.936+.061*sample_pair.x)
func freight_book(in_shop):
    if b.last_run.is_empty():return
    var day=b.last_run[0]
    var receipt=Vector2i(b.last_run[1],b.last_run[2])
    var value=Freight.price(receipt,day)
    var card=Freight.tariff(day)
    var pick=receipt if sample_pair.x<0 else sample_pair
    var amt=Freight.size_of(pick)
    var answer=Freight.ways(day)
    var best=answer[0]
    var fee=Freight.price(pick,day)
    var n=20+large/2
    leaf(1184.,686.)
    var x=cx-526.
    var y=cy-265.
    var right=cx+66.
    skiff(x+24.,y+3.,28.,SEA_INK,HONEY)
    word("要是换种装法呢？",x+75.,y,36,PINE,SONG)
    word("第 %d 天   ·   早班船"%day,cx+518.,y,22+large/2,MUD,REG,RIGHT)
    line(Vector2(x,y+49.),Vector2(cx+521.,y+49.),LINE,2.)
    word("船还能载 7 斤，只能整篮、整罐地装。",x,y+96.,23+large/2,INK)
    var gap=104.
    var rise=82.
    var left=x+144.
    for j in 3:
        var at=y+190.+rise*(2-j)
        word("%d 罐"%j,left-64.,at,21+large/2,SEA_INK,BOLD,RIGHT)
        for i in 4:
            var v=Vector2i(i,j)
            var xx=left+i*gap
            var amount=Freight.size_of(v)
            var permitted=amount<=7
            var key="loadtest@"+str(i+4*j)
            var active=v==pick
            var high=v in answer[1]
            var paper_col=GREEN if active and permitted else RUST if active else SUNNY if hover(key) else PALE if permitted else Color("eadbd1")
            var edge=INK if active else HONEY if high else LINE if permitted else Color("dfc6b9")
            box(xx-46.,at-33.,92.,66.,paper_col,12,edge,3 if high else 1)
            var label="%d 枚"%Freight.price(v,day) if permitted else "超 %d 斤"%(amount-7)
            middle(label,xx,at,n,IVORY if active else GREEN if high else INK if permitted else RUST)
            if high:star(xx+36.,at-22.,13.,HONEY)
            if v==receipt:dot(xx-32.,at-22.,6.,SCARLET if not active or permitted else SUNNY)
            register(key,Rect2(xx-46.,at-33.,92.,66.))
    shipping_mark(1,x+28.,y+153.,16.)
    shipping_mark(0,x+36.,y+418.,16.)
    for i in 4:middle("%d 篮"%i,left+i*gap,y+418.,n,SEA_INK)
    dot(x+21.,y+478.,6.,SCARLET)
    word("这趟装法",x+45.,y+477.,n,MUD)
    star(x+199.,y+478.,11.,HONEY)
    word("这天最高",x+221.,y+477.,n,MUD)
    var tip="点格子换货，只在手记里试。"
    if not pad and not touch:tip="点格子或按方向键换货，只在手记里试。"
    word(tip,x,y+545.,n,GREEN,REG)
    line(Vector2(cx,y+83.),Vector2(cx,y+555.),LINE,1.4)
    field_label(right,y+99.,445.,"试装中","%d / 7 斤"%amt)
    for j in 2:
        var yy=y+175.+j*51.
        shipping_mark(j,right+17.,yy,18.)
        var kinds=["篮","罐"]
        word("%s %d %s"%[Freight.GOODS[j],pick[j],kinds[j]],right+54.,yy,n,INK)
        word("每%s %d 斤，卖 %d 枚"%[kinds[j],Freight.SIZES[j],card[j]],right+443.,yy,n,MUD,REG,RIGHT)
    var list=[]
    for j in pick.x:list.append(j)
    for j in pick.y:list.append(3+j)
    var width=432.*7./maxi(amt,7)
    weights(list,right,y+266.,width,23.)
    if amt>7:
        box(right+width+1.,y+265.,431.-width,25.,colour(SCARLET,.58),4)
        line(Vector2(right+width,y+259.),Vector2(right+width,y+297.),RUST,2.3)
        arrow(right+width,y+257.,7.3,RUST,PI*.5,true)
    var line1="能挣 %d 枚"%fee
    if amt>7:line1="装不下，多了 %d 斤"%(amt-7)
    elif best==fee:line1="能挣 %d 枚，已经最多了！"%fee
    middle(line1,right+220.,y+336.,26+large,GREEN if amt<=7 else RUST,SONG)
    word("这趟拿到 %d 枚，最多可以拿到 %d 枚。"%[value,best],right,y+402.,n,INK)
    var insight="哪一件换下来，可以腾出两篮的位置？"
    if day%5==0:insight="两种装法一样值钱，吃水却不同。"
    elif day%5==3:insight="留一斤空位，反倒能多挣一枚。"
    elif day%5==4:insight="两罐盐花比装满七斤更值钱。"
    else:insight="两罐盐花装完，余下一斤装不进一篮。"
    word(insight,right,y+449.,n,MUD,REG)
    button("tally" if in_shop else "back","收起手记"+shortcut("Esc","B"),right+226.,y+539.,312.,57.,0,"",22+large)
