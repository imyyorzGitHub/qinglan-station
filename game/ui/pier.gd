extends Control
## Physical and tabular presentations of the very same attempt. No separate
## copies of decisions or progress are maintained by this view.
const U=preload("res://ui/paper.gd")
const L=preload("res://core/linear.gd")
const Freight=preload("res://world/freight.gd")
const COLORS=[Color("#edac3b"),Color("#299579"),Color("#d55537"),Color("#7966ad")]
var sheet
var app
var a
var coupons:=false
var scene:Freight
var stats:=[]
var values:Dictionary={}
var chips:=[]
var rc_labels:=[]
var pass_cards:=[]
var packet_size:=1.
var price_step:=.05
var price_button:Button
var size_button:Button
var keep:Button
var explanation:Label
var foot:Panel
var advice:=false
var tally:Label
var report:Label
var index:=0

func build(workbook):
    sheet=workbook
    app=sheet.app
    a=sheet.a
    coupons=a.spec.kind=="tickets"
    var prefs=app.journal.prefs
    mouse_filter=Control.MOUSE_FILTER_STOP
    var scrim=U.fill(self,-1600,-1250,4640,3310,Color("#103c40"))
    scrim.mouse_filter=Control.MOUSE_FILTER_STOP
    U.panel(self,41,23,1358,764,U.PAPER,26,Color("#dfb464"),3,14)
    U.panel(self,49,31,1342,748,U.CLEAR,20,U.EDGE)
    U.button(self,"切换账本",64,45,168,48,sheet.close_pier,"soft",18,"book",21)
    U.text(self,"海风券摊" if coupons else "装车试排",258,33,159,41,25,U.DEEP,U.SERIF)
    U.text(self,"委托 %02d    第 %d / %d 步"%[sheet.m+1,sheet.s+1,sheet.task.steps.size()],258,72,165,25,15,U.MOSS,U.BOLD)
    U.fill(self,423,51,2,35,U.EDGE)
    U.text(self,a.spec.q,448,35,856,69,20,U.INK,U.BOLD,U.LEFT,true)
    U.circle(self,"close",1318,42,50,sheet.leave,"soft","离开委托")
    scene=Freight.new()
    U.place(self,scene,56,108,1328,360)
    scene.build(coupons,prefs.reduced,prefs.lite or app.cpu_view!=null,app.coast.materials.wood.get_shader_parameter("pigments"))
    U.line(self,56,106,1328,Color("#88764e"),2)
    U.line(self,56,468,1328,Color("#88764e"),2)
    if coupons:build_fair()
    else:build_rail()
    for i in 4:
        if not coupons and (i>=a.model.c.size() or a.spec.get("lock_x",false)):continue
        var top=241 if not coupons and i==0 else 191
        var tgt=U.button(self,"",73+i*332,top,298,459-top,activate.bind(i),"invisible",16,"",24)
        tgt.tooltip_text="切换"+L.USERS[i]+"的券" if coupons else "加装 "+L.LABELS[i]
    foot=U.panel(self,70,688,887,72,Color("#f3edd9"),13)
    explanation=U.text(foot,"",17,0,854,72,18,U.BODY,U.FACE,U.LEFT,true)
    U.button(self,"提示",970,696,132,56,toggle_hint,"soft",18,"tip")
    U.button(self,"核对方案",1116,692,250,63,sheet.validate,"primary",21,"tick",16)
    repaint()
    if sheet.m>=0 and app.journal.draft.has(app.journal.key(sheet.m,sheet.s)):
        display("已恢复试排。立体场景和账本中的数值保持同步。",true)

func build_fair():
    for i in 4:
        var box=U.panel(self,73+332*i,122,298,55,Color("#113f3ef0"),19,Color("#fee8a7bc"),1,3)
        U.text(box,["预算","至少覆盖","海风券上限","增量毛利"][i],17,0,123,55,18,U.CREAM,U.BOLD)
        stats.append(U.text(box,"",116,0,163,55,22,U.SUN,U.BOLD,U.RIGHT))
        var left=73+i*332
        U.text(self,L.USERS[i],left,474,172,54,26,U.DEEP,U.SERIF)
        var tag=U.text(self,"",left+128,475,168,49,18,U.MOSS,U.BOLD,U.RIGHT)
        values["user"+str(i)]=tag
        var grp=[]
        for j in 3:
            var label=["不发","晴日券","海风券"][j]
            if j!=0:
                label+="\n"+("无资格" if i==1 and j==2 else "+%d 毛利"%L.VALUES[i][j])
            var b=U.button(self,label,left+[0,78,193][j],530,[69,106,105][j],72,choose.bind(i,j),"paper",17,"",12)
            grp.append(b)
        pass_cards.append(grp)
    U.line(self,71,615,1296)
    U.text(self,"一人至多一张    ·    晴日券 2 MOP    ·    海风券 3 MOP    ·    至少覆盖 3 人",76,621,895,53,19,U.BODY,U.BOLD)
    U.button(self,"查手记",1046,624,154,45,func():sheet.app.reference(sheet.m),"ghost",17,"book")
    U.button(self,"重置",1220,624,138,45,reset,"soft",17,"reset")

func build_rail():
    for k in 2:
        var panel=U.panel(self,71+k*661,121,637,58,Color("#123f42f4"),17,Color("#fce6a7bb"),1,3)
        stats.append(U.text(panel,"",18,0,214,58,19,U.CREAM,U.BOLD))
        var bars:=[]
        var count:int=int(a.model.b[k])
        var unit:float=386./count
        for j in count:
            var strip=U.panel(panel,231+j*unit,18,unit-5,22,Color("#fef4cf3a"),5)
            var chips_for_slot=[]
            for i in 4:
                chips_for_slot.append(U.panel(strip,0,0,1,22,COLORS[i],3))
            bars.append(chips_for_slot)
        chips.append(bars)
    for i in 4:
        var x=73+i*332
        if i>=a.model.c.size():
            U.text(self,"新渠道 N",x,494,298,50,22,U.SOFT,U.SERIF,U.MID)
            U.text(self,"本轮信件尚未开放",x,542,298,45,18,U.SOFT,U.FACE,U.MID)
            continue
        U.panel(self,x,481,42,37,COLORS[i],11)
        U.text(self,L.LABELS[i],x,481,42,37,22,U.INK if i==0 else U.CREAM,U.BOLD,U.MID)
        U.text(self,"收益 "+L.fmt(a.model.c[i]),x+57,479,120,39,19,U.INK,U.BOLD)
        rc_labels.append(U.text(self,"",x+166,479,130,39,18,U.MOSS,U.BOLD,U.RIGHT))
        U.text(self,"每份用  %d 补贴  ·  %d 曝光"%L.COST[i],x,519,298,32,17,U.BODY)
        counter("x",i,x,555,297,46,a.spec.get("lock_x",false))
    U.line(self,71,612,1297)
    for i in 2:
        var dx=73+303*i
        U.text(self,["补贴价 p","曝光价 q"][i],dx,621,91,54,18,U.BODY,U.BOLD)
        counter("p",i,dx+90,626,197,44,a.spec.get("lock_p",false))
    if a.spec.get("goal","")=="compare":
        keep=U.button(self,"记下直投",681,625,149,46,record,"primary",17,"feather")
    elif not a.spec.get("lock_p",false):
        price_button=U.button(self,"步长 0.05",681,625,140,46,change_step,"soft",17)
    else:U.text(self,"原价固定",681,625,140,46,18,U.SOFT,U.BOLD,U.MID)
    if not a.spec.get("lock_x",false):
        size_button=U.button(self,"每次 1 份",831,625,131,46,change_unit,"soft",17)
    tally=U.text(self,"",966,615,396,34,18,U.DEEP,U.BOLD,U.RIGHT)
    report=U.text(self,"",966,647,396,34,17,U.MOSS,U.BOLD,U.RIGHT)
    U.button(self,"重置",69,191,107,44,reset,"glass",16,"reset",20)

func counter(code:String,i:int,x:float,y:float,w:float,h:float,lock:bool):
    var ref=code+str(i)
    if lock:
        values[ref]=U.text(self,"",x,y,w,h,22,U.MOSS,U.BOLD,U.MID)
        return
    values[ref+"m"]=U.button(self,"",x,y,46,h,add_amount.bind(code,i,-1.),"soft",18,"minus")
    values[ref]=U.button(self,"",x+52,y,w-104,h,open_number.bind(code,i),"paper",21)
    values[ref+"p"]=U.button(self,"",x+w-46,y,46,h,add_amount.bind(code,i,1.),"soft",18,"plus")

func open_number(k:String,i:int):
    sheet.desk.open_number(k,i,self)

func activate(i:int):
    if coupons:choose(i,(int(a.values.items[i])+1)%3)
    else:add_amount("x",i,1.)

func add_amount(k:String,i:int,d:float):
    if (k=="x" and a.spec.get("lock_x",false)) or (k=="p" and a.spec.get("lock_p",false)):return
    if i>=a.values[k].size():return
    var delta:float=d*(packet_size if k=="x" else price_step)
    a.values[k][i]=snappedf(clampf(float(a.values[k][i])+delta,0.,99.),.001)
    sheet.desk.update()

func choose(i:int,j:int):
    a.values.items[i]=j
    sheet.desk.update()
    app.sfx("letter")

func change_step():
    price_step=.05 if price_step==.5 else .5
    price_button.text="步长 "+L.fmt(price_step)

func change_unit():
    packet_size=.5 if packet_size==1. else 1.
    size_button.text="每次 "+L.fmt(packet_size)+" 份"

func record():
    var err=a.keep()
    if err=="":sheet.desk.update()
    else:display(err)

func reset():
    advice=false
    if size_button and packet_size!=1.:change_unit()
    if price_button and price_step!=.05:change_step()
    sheet.reset()
    repaint()

func toggle_hint():
    advice=not advice
    if advice:
        app.journal.hint(sheet.m,sheet.s)
        app.sfx("letter")
        hint_message()
    else:repaint()

func hint_message():
    display(a.spec.hint,true,false)
    foot.add_theme_stylebox_override("panel",U.box(Color("#f9e7b6"),13))
    explanation.add_theme_color_override("font_color",Color("#704f23"))

func display(msg:String,ok:bool=false,normal:bool=false):
    explanation.text=msg
    explanation.add_theme_color_override("font_color",U.BODY if normal else (U.MOSS if ok else U.RED))
    foot.add_theme_stylebox_override("panel",U.box(Color("#f3edd9") if normal else Color("#e6efde" if ok else "#fae1d4"),13))

func repaint():
    if coupons:paint_coupons()
    else:paint_train()
    if advice:hint_message()

func paint_coupons():
    scene.paint(a.values.items)
    var r:=L.tickets(a.values.items)
    for i in 4:
        var selected:int=a.values.items[i]
        for j in 3:
            U.btn_style(pass_cards[i][j],"alert" if selected==j and i==1 and j==2 else ("chosen" if selected==j else "paper"))
        var bad=i==1 and selected==2
        var ref:Label=values["user"+str(i)]
        ref.text="没有资格" if bad else L.GIFTS[selected]
        ref.add_theme_color_override("font_color",U.RED if bad else U.MOSS)
        stats[i].text=["%d / 8 MOP"%r.budget,"%d / 3 人"%r.count,"%d / 2 张"%r.sea,"%d MOP"%r.revenue][i]
        var alert:bool=[r.budget>8,r.count<3,r.sea>2,not r.ok][i]
        stats[i].add_theme_color_override("font_color",Color("#ffb491") if alert else U.SUN)
    if r.count==0:display("点居民或券面分配优惠券。每格显示该居民收到这张券后增加的毛利。",true,true)
    elif r.ok:display("这份名单可以执行。换一换收券人，看看在同样的预算下还能多赚多少。",true)
    else:display("，".join(r.conflicts)+"。")

func paint_train():
    scene.paint(a.values.x)
    var r:Dictionary=a.calc()
    for k in ["x","p"]:
        for i in a.values[k].size():
            var num:float=a.values[k][i]
            var id:String=k+str(i)
            var editable:bool=values.has(id+"m")
            values[id].text=L.fmt(num)+(" 份" if k=="x" else "")+("" if editable else "   固定")
            if editable:
                values[id+"m"].disabled=num<.0001
                values[id+"p"].disabled=num>98.9999
    for i in a.model.c.size():
        rc_labels[i].text="RC "+L.signed(r.rc[i])
        rc_labels[i].add_theme_color_override("font_color",U.RED if r.rc[i]>L.EPS else U.MOSS)
    for k in 2:
        var slot_width:float=386./float(a.model.b[k])-5.
        var used:float=r.used[k]
        var overflow:bool=r.slack[k]<-L.EPS
        stats[k].text=["补贴  ","曝光  "][k]+L.fmt(used)+" / "+L.fmt(a.model.b[k])+("   超 "+L.fmt(-r.slack[k]) if overflow else "   余 "+L.fmt(r.slack[k]))
        stats[k].add_theme_color_override("font_color",Color("#ffa179") if overflow else U.CREAM)
        for j in chips[k].size():
            var cursor:=0.
            for i in 4:
                var start=clampf(cursor-j,0.,1.)
                if i<a.model.c.size():cursor+=a.values.x[i]*L.COST[i][k]
                var end=clampf(cursor-j,0.,1.)
                var segment:Panel=chips[k][j][i]
                segment.visible=end-start>.00001
                segment.position.x=slot_width*start
                segment.size.x=slot_width*(end-start)
    var forced=a.spec.get("goal","")=="trial"
    tally.text="收益  "+L.fmt(r.z)+"      "+("原方案 34" if forced else (("合法上界  "+L.fmt(r.w)) if r.dual else "未覆盖  "+"、".join(r.short)))
    report.text="间隙  "+L.fmt(r.gap)
    if not r.feasible:report.text="资源不足，暂不能发车"
    elif forced:report.text="相对原单  "+L.signed(r.z-34.) if absf(a.values.x[3]-1.)<L.EPS else "须试投 1 份 N"
    elif not r.dual:report.text="这组报价还不能证明上界"
    elif r.certified:report.text="已达界，数量与报价相符"
    elif a.spec.get("show_gap",false):report.text="闲置 "+L.fmt(r.idle)+"    配置损失 "+L.fmt(r.mix_gap)
    report.add_theme_color_override("font_color",U.MOSS if r.feasible and r.dual else U.RED)
    if keep:
        keep.disabled=a.values.direct
        keep.text="　 已记下" if a.values.direct else "　 记下直投"
    if not r.feasible:
        var problems:=[]
        for k in 2:
            if r.slack[k]<-L.EPS:problems.append(["补贴","曝光"][k]+"超出 "+L.fmt(-r.slack[k])+" 份")
        display("，".join(problems)+"。每车最多画 8 箱，统计按实际份数计算。")
    elif a.spec.get("lock_x",false):display("份数已固定。调节补贴价和曝光价，观察哪些动作的 RC 变成零。",true,true)
    elif keep and a.values.direct:display("直投得到 36.5。再试试用旧动作腾出资源，寻找更好的方案。",true)
    else:display("点车厢加货，点数字输入小数。每箱代表一份，顶栏按车厢颜色显示资源占用。",true,true)

func handle(event:InputEventKey)->bool:
    if event.keycode==KEY_ESCAPE or event.keycode==KEY_V:
        sheet.close_pier()
        return true
    if event.keycode==KEY_H:
        toggle_hint()
        return true
    if event.keycode>=KEY_1 and event.keycode<=KEY_4:
        var n=event.keycode-KEY_1
        if coupons:activate(n)
        else:add_amount("x",n,-1. if event.shift_pressed else 1.)
        return true
    return false
