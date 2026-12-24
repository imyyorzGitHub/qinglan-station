extends Control
## Interactive right page. Widgets edit a single Attempt object. The left page
## stays in view while the learner manipulates quantities, points and prices.
const U=preload("res://ui/paper.gd")
const L=preload("res://core/linear.gd")
const Plot=preload("res://ui/plot.gd")
const Attempt=preload("res://lessons/attempt.gd")
const W=830.
const H=410.
signal changed()
signal message(s:String,good:bool)
var a:Attempt
var step:Dictionary
var v:Dictionary
var refs:Dictionary
var panel:Control
var editor:Control
var entry:=""
var entry_label:Label
var edit_key:String
var edit_id:int
var title_col:=Color("#e8eddb")
var amount_increment:=1.
var price_increment:=.05

func setup(attempt:Attempt):
    a=attempt
    amount_increment=1.
    price_increment=.05
    step=a.spec
    v=a.values
    U.clear(self)
    panel=U.node(self,0,0,W,H)
    refs={}
    editor=null
    match step.kind:
        "choice":choices(12.,117.)
        "rows":rows()
        "tickets":tickets()
        "plot":plot()
        "transpose":transpose()
        "ledger":ledger()
        "range":interval()
        "report","resource":report()
    refresh()

func refresh():
    match step.kind:
        "choice","report","resource":
            for i in step.choices.size():
                var wrong:bool=v.answer==i and a.row_issue==i
                U.btn_style(refs.answers[i],"alert" if wrong else ("chosen" if v.answer==i else "paper"))
                refs.tokens[i].text="×" if wrong else ["A","B","C","D"][i]
                tone(refs.tokens[i],U.RED if wrong else U.MOSS)
        "rows":
            for i in refs.answers.size():
                for j in refs.answers[i].size():
                    var on:bool=v.answers[i]==j
                    U.btn_style(refs.answers[i][j],"alert" if on and a.row_issue==i else ("chosen" if on else "paper"),10)
        "tickets":paint_tickets()
        "plot":paint_plot()
        "transpose":paint_matrix()
        "ledger":paint_ledger()
        "range":paint_interval()

func update():
    a.row_issue=-1
    refresh()
    changed.emit()

func choices(top:float,rh:float):
    refs.answers=[]
    refs.tokens=[]
    for i in step.choices.size():
        var choose=func():
            v.answer=i
            update()
        var b=U.button(panel,"",0,top+i*rh,W,rh-12,choose,"paper",20,"",14)
        var d:=minf(rh-32.,40.)
        var p=U.panel(b,19,(b.size.y-d)*.5,d,d,Color("#e7ecda"),roundi(d*.5))
        refs.tokens.append(U.text(p,["A","B","C","D"][i],0,-1,d,d,19,U.MOSS,U.BOLD,U.MID))
        U.text(b,step.choices[i],76,0,W-92,rh-13,20 if rh>80 else 18,U.INK,U.BOLD,U.LEFT,true)
        refs.answers.append(b)

func rows():
    refs.answers=[]
    var n:int=step.rows.size()
    var rh:float=minf(128,404./n)
    for i in n:
        var row:Array=step.rows[i]
        var y:=i*rh+1.
        var opts:Array=row[1]
        var w:float=(W-12*(opts.size()-1))/opts.size()
        U.text(panel,row[0],3,y,W-5,32,19,U.BODY,U.BOLD)
        var buttons:=[]
        for j in opts.size():
            var b=U.button(panel,opts[j],j*(w+12),y+37,w,minf(59,rh-48),func():v.answers[i]=j;update(),"paper",19,"",10)
            buttons.append(b)
        refs.answers.append(buttons)

func headers(parent:Control,names:Array,edges:Array,y:float,height:float=38.,sz:int=17):
    U.panel(parent,0,y,W,height,title_col,9)
    for i in names.size():
        U.text(parent,names[i],edges[i],y,edges[i+1]-edges[i],height,sz,U.DEEP,U.BOLD,U.MID)

func tickets():
    headers(panel,["收件人","不发","晴日券　2 MOP","海风券　3 MOP"],[0,126,314,572,W],0)
    refs.cards=[]
    var mid:=[0,126,314,572,W]
    for i in 4:
        var y:=47.+i*62
        U.text(panel,L.USERS[i],0,y,125,51,22,U.INK,U.SERIF,U.MID)
        var buttons:=[]
        for j in 3:
            var label:String="—" if j==0 else ("无资格" if (i==1 and j==2) else "+%d  毛利"%L.VALUES[i][j])
            var b=U.button(panel,label,mid[j+1]+5,y,mid[j+2]-mid[j+1]-10,51,func():v.items[i]=j;update(),"paper",19,"",9)
            buttons.append(b)
        refs.cards.append(buttons)
    U.line(panel,0,303,W)
    refs.stats=[]
    for i in 4:
        var col:=W/4.
        U.text(panel,["已用预算","覆盖人数","海风券","增量毛利"][i],i*col,314,col,31,17,U.SOFT,U.FACE,U.MID)
        refs.stats.append(U.text(panel,"",col*i,343,col,49,27,U.MOSS,U.BOLD,U.MID))

func tone(l:Label,col:Color):
    l.add_theme_color_override("font_color",col)

func paint_tickets():
    var r:=L.tickets(v.items)
    for i in 4:
        for j in 3:
            var ok:bool=v.items[i]==j
            U.btn_style(refs.cards[i][j],"alert" if ok and i==1 and j==2 else ("chosen" if ok else "paper"),9)
    var nums:=["%d / 8"%r.budget,"%d / 3"%r.count,"%d / 2"%r.sea,"%d MOP"%r.revenue]
    for i in 4:
        refs.stats[i].text=nums[i]
        tone(refs.stats[i],U.RED if [r.budget>8,r.count<3,r.sea>2,not r.ok][i] else U.GREEN)

func plot():
    U.panel(panel,0,0,433,401,Color("#fffdf5"),11,U.EDGE)
    var graph:=Plot.new()
    U.place(panel,graph,0,4,428,387)
    graph.moved.connect(move_point)
    refs.graph=graph
    var x:=458
    refs.pos=U.text(panel,"",x,0,373,42,24,U.INK,U.BOLD)
    refs.status=U.text(panel,"",x+243,0,126,42,19,U.MOSS,U.BOLD,U.RIGHT)
    for j in 2:
        var y:=51+j*60
        var col:=Plot.BUDGET if j==0 else Plot.REACH
        U.panel(panel,x,y+6,14,14,col,4)
        U.text(panel,["预算","曝光"][j],x+22,y,56,26,17,col,U.BOLD)
        refs["left%d"%j]=U.text(panel,"",x+78,y,290,26,17,U.BODY,U.BOLD,U.RIGHT)
        refs["bar%d"%j]=U.bar(panel,x,y+34,368,8,0.,col)
    U.text(panel,"虚线上的收益",x,176,176,40,18,Color("#76588c"),U.BOLD)
    refs.z=U.text(panel,"",x+139,174,229,42,25,Color("#76588c"),U.BOLD,U.RIGHT)
    U.line(panel,x,225,367)
    U.text(panel,"跳到角点",x,234,350,29,17,U.SOFT)
    for j in 4:
        var pt:Vector2=[Vector2.ZERO,Vector2(3,0),Vector2(2,2),Vector2(0,4)][j]
        U.button(panel,"(%d,%d)"%[int(pt.x),int(pt.y)],x+94*j,271,85,44,move_point.bind(pt.x,pt.y),"paper",18,"",10)
    if step.mode=="edge":
        U.button(panel,"记下",x,337,121,51,memorize,"primary",19,"feather")
        refs.memory=U.text(panel,"未留样",x+130,339,238,46,19,U.MOSS,U.BOLD,U.RIGHT)
    else:
        U.text(panel,"点按或拖动网格。方向键可微调 0.1。",x,327,371,70,17,U.SOFT,U.FACE,U.LEFT,true)

func move_point(x:float,y:float):
    v.pt=[x,y]
    update()

func paint_plot():
    var r:=a.point()
    refs.graph.cursor=Vector2(v.pt[0],v.pt[1])
    refs.graph.memory=Vector2(v.memory[0],v.memory[1])
    refs.graph.weight=r.c1
    refs.graph.queue_redraw()
    refs.pos.text="(x, y) = "+L.vec(v.pt)
    refs.status.text="可行" if r.ok else "不可行"
    tone(refs.status,U.MOSS if r.ok else U.RED)
    for k in 2:
        var slack:float=r.s1 if k==0 else r.s2
        var total:float=4 if k==0 else 6
        refs["left%d"%k].text="%s / %d     余量 %s"%[L.fmt(total-slack),int(total),L.fmt(slack)]
        tone(refs["left%d"%k],U.RED if slack< -L.EPS else U.BODY)
        U.set_bar(refs["bar%d"%k],(total-slack)/total,U.RED if slack< -L.EPS else (Plot.BUDGET if k==0 else Plot.REACH))
    refs.z.text="z = "+L.fmt(r.z)
    if step.mode=="edge":
        refs.memory.text="第一点 "+L.vec(v.memory) if v.memory[0]>=0 else "第一点尚未记下"

func memorize():
    var why:=a.keep()
    if why!="":message.emit(why,false)
    else:
        update()
        if step.kind=="ledger":message.emit("已记下 36.5。现在可以改变原分配，试着让收益再高一些。",true)
        else:message.emit("第一个最优点已经记下。再移到另一个不同的最优点。",true)

func transpose():
    # Columns are intentionally not the same as the 2x2 graphical example.
    var columns:=[0.,230.,430.,630.,830.]
    headers(panel,["原问题","动作 1","动作 2","动作 3"],columns,0,33)
    var grid:=[["补贴消耗","1","2","3"],["曝光消耗","2","1","1"],["每份收益","6","5","4"]]
    for j in 3:
        for i in 4:
            U.text(panel,grid[j][i],columns[i],36+j*29,columns[i+1]-columns[i],29,18,U.MOSS if j==2 else U.BODY,U.BOLD if i>0 else U.FACE,U.MID)
    U.line(panel,0,132,W)
    refs.cells=[]
    for j in 3:
        var y=145+j*55
        U.text(panel,"动作 %d"%(j+1),9,y,95,43,18,U.BODY,U.BOLD)
        for i in 3:
            var id=j*3+i
            var t:float=[154.,372.,601.][i]
            var b=U.button(panel,"",t,y,119,44,open_number.bind("cells",id),"paper",21,"",9)
            refs.cells.append(b)
            U.text(panel,["p   +","q   ≥",""][i],t+131,y,97,43,21,U.INK,U.BOLD)
        U.text(panel,"MOP",732,y+1,91,42,16,U.SOFT)
    U.text(panel,"最小化",8,315,110,45,18,U.MOSS,U.BOLD)
    for i in 2:
        var t:=154+218*i
        refs.cells.append(U.button(panel,"",t,315,119,45,open_number.bind("cells",9+i),"paper",21,"",9))
        U.text(panel,"p   +" if i==0 else "q",t+131,315,78,44,21,U.INK,U.BOLD)
    U.text(panel,"p, q ≥ 0",605,315,216,44,20,U.MOSS,U.BOLD)
    U.text(panel,"点空格填数字。每种资源对应一个价格，每个动作对应一条约束。",6,371,W,32,17,U.SOFT)

func paint_matrix():
    for i in 11:
        var cell=refs.cells[i]
        cell.text=str(v.cells[i]) if v.cells[i]!=0 else "?"
        U.btn_style(cell,"alert" if a.row_issue==i else ("chosen" if v.cells[i]!=0 else "paper"),9)

func stepper(x:float,y:float,w:float,kind:String,index:int,lock:bool=false):
    var h:=42.
    var key:=kind+str(index)
    if lock:
        refs[key]=U.text(panel,"",x,y,w,h,22,U.SOFT,U.BOLD,U.MID)
        return
    refs[key+"minus"]=U.button(panel,"",x,y,41,h,bump.bind(kind,index,-1.),"soft",18,"minus",10)
    refs[key]=U.button(panel,"",x+46,y,w-92,h,open_number.bind(kind,index),"paper",20,"",9)
    refs[key+"plus"]=U.button(panel,"",x+w-41,y,41,h,bump.bind(kind,index,1.),"soft",18,"plus",10)

func bump(k:String,i:int,d:float):
    var increment:=amount_increment if k=="x" else price_increment
    var next:=clampf(v[k][i]+d*increment,0.,99.)
    v[k][i]=snappedf(next,.001)
    update()

func ledger():
    var n:int=a.model.c.size()
    var edges:=[0.,78.,232.,329.,540.,694.,830.]
    headers(panel,["动作","补贴 / 曝光","收益","投放份数","资源估值","RC"],edges,0.,34,17)
    refs.cost=[]
    refs.rc=[]
    for i in n:
        var y:=39.+i*48.
        U.panel(panel,20,y+4,36,34,[Color("#f5e2b8"),Color("#d3e7de"),Color("#eedbd2"),Color("#dedee9")][i],10)
        U.text(panel,L.LABELS[i],18,y,40,41,19,U.INK,U.BOLD,U.MID)
        U.text(panel,"%d   /   %d"%L.COST[i],78,y,154,41,20,U.BODY,U.FACE,U.MID)
        U.text(panel,L.fmt(a.model.c[i]),232,y,97,41,20,U.INK,U.BOLD,U.MID)
        stepper(334,y,201,"x",i,step.get("lock_x",false))
        refs.cost.append(U.text(panel,"",540,y,154,41,20,U.INK,U.BOLD,U.MID))
        refs.rc.append(U.text(panel,"",694,y,136,41,19,U.MOSS,U.BOLD,U.MID))
    if n==3:U.text(panel,"用正投入的动作反推定价，再检查未投入动作是否也被覆盖。",0,181,W,43,17,U.SOFT,U.FACE,U.MID)
    U.line(panel,3,235,W-6)
    var lock=step.get("lock_p",false)
    for i in 2:
        var left:=8+i*306
        U.text(panel,["补贴价 p","曝光价 q"][i],left,245,98,43,18,U.INK,U.BOLD)
        stepper(left+94,245,195,"p",i,lock)
    if step.get("goal","")=="compare":
        refs.capture=U.button(panel,"记下直投",621,243,206,47,memorize,"primary",17,"feather")
    elif step.get("show_gap",false):
        refs.split=U.text(panel,"",620,237,210,57,17,U.RUST,U.BOLD,U.RIGHT,true)
    elif not lock:
        refs.pace=U.button(panel,"价格步长  0.05",621,245,206,43,cycle_price,"soft",17)
    else:
        U.text(panel,"沿用原价",620,245,208,43,17,U.SOFT,U.BOLD,U.RIGHT)
    refs.bars=[]
    refs.used=[]
    for i in 2:
        var x:=6+i*421
        refs.used.append(U.text(panel,"",x,298,398,28,17,U.BODY,U.BOLD))
        refs.bars.append(U.bar(panel,x,330,396,8,.0))
    U.panel(panel,0,351,W,54,U.DEEP,11)
    refs.value=U.text(panel,"",19,351,218,53,20,U.CREAM,U.BOLD)
    refs.upper=U.text(panel,"",237,351,312,53,18,U.CREAM,U.BOLD,U.MID)
    refs.gap=U.text(panel,"",555,351,256,53,19,U.SUN,U.BOLD,U.RIGHT)

func cycle_price():
    price_increment=.5 if price_increment<.1 else .05
    refs.pace.text="价格步长  "+L.fmt(price_increment)

func paint_ledger():
    var r:=a.calc()
    for k in ["x","p"]:
        for i in v[k].size():
            var key:String=k+str(i)
            refs[key].text=L.fmt(v[k][i])
            if refs.has(key+"minus"):
                refs[key+"minus"].disabled=v[k][i]<.0001
                refs[key+"plus"].disabled=v[k][i]>98.9999
    for i in a.model.c.size():
        refs.cost[i].text=L.fmt(r.cost[i])
        refs.rc[i].text=L.signed(r.rc[i])
        tone(refs.cost[i],U.RED if r.rc[i]>.0001 else U.BODY)
        tone(refs.rc[i],U.RED if r.rc[i]>.0001 else (U.RUST if r.loss[i]>.0001 else U.GREEN))
    for k in 2:
        refs.used[k].text="%s  %s / %s       余量  %s"%[["补贴","曝光"][k],L.fmt(r.used[k]),L.fmt(a.model.b[k]),L.fmt(r.slack[k])]
        var invalid:bool=r.slack[k]< -L.EPS
        tone(refs.used[k],U.RED if invalid else U.BODY)
        U.set_bar(refs.bars[k],r.used[k]/a.model.b[k],U.RED if invalid else [Plot.BUDGET,Plot.REACH][k])
    refs.value.text="收益 z   "+L.fmt(r.z)
    refs.upper.text="合法上界 W   "+L.fmt(r.w) if r.dual else "报价未覆盖  "+"、".join(r.short)
    refs.gap.text="间隙  "+L.fmt(r.gap)
    var forced=step.get("goal","")=="trial"
    if forced:refs.upper.text="原方案   34"
    if not r.feasible:refs.gap.text="超出资源上限"
    elif forced:refs.gap.text="相对原单  "+L.signed(r.z-34.) if absf(v.x[3]-1.)<L.EPS else "须试投 1 份 N"
    elif not r.dual:refs.gap.text="暂无合法上界"
    elif r.certified:refs.gap.text="已达界    ✓"
    if refs.has("capture"):
        refs.capture.text="　 直投 36.5" if v.direct else "　 记下直投"
        refs.capture.disabled=v.direct
    if refs.has("split"):
        refs.split.text="闲置 %s    配置 %s"%[L.fmt(r.idle),L.fmt(r.mix_gap)] if r.feasible else "先满足资源上限"

func interval():
    U.text(panel,"D 的单份收益",4,4,244,37,20,U.BODY,U.BOLD)
    refs.c=U.text(panel,"",263,0,338,48,27,U.MOSS,U.BOLD,U.MID)
    refs.flag=U.text(panel,"",554,2,271,42,18,U.MOSS,U.BOLD,U.RIGHT)
    var slide:=HSlider.new()
    slide.min_value=2.
    slide.max_value=4.
    slide.step=.05
    slide.value=v.d
    U.style_slider(slide)
    U.place(panel,slide,54,49,722,40)
    refs.slider=slide
    slide.value_changed.connect(func(val):v.d=snappedf(val,.01);update())
    U.button(panel,"",0,47,43,42,func():slide.value-=.05,"paper",18,"minus")
    U.button(panel,"",787,47,43,42,func():slide.value+=.05,"paper",18,"plus")
    for i in 5:U.text(panel,L.fmt(2+i*.5),46+i*173,89,45,26,15,U.SOFT,U.BOLD,U.MID)
    U.panel(panel,0,128,W,100,Color("#f4ebd5"),12)
    refs.prices=U.text(panel,"",12,136,806,35,20,U.INK,U.BOLD,U.MID)
    refs.test_a=U.text(panel,"",10,175,407,41,18,U.BODY,U.BOLD,U.MID)
    refs.test_b=U.text(panel,"",416,175,405,41,18,U.BODY,U.BOLD,U.MID)
    refs.eq=U.text(panel,"",2,237,W-4,48,20,U.BODY,U.BOLD,U.MID)
    refs.low=U.button(panel,"",0,302,401,58,func():v.low=v.d;update(),"paper",20)
    refs.high=U.button(panel,"",429,302,401,58,func():v.high=v.d;update(),"paper",20)
    U.text(panel,"按钮记录滑块现在的值。请记录两个临界点，包含端点。",0,373,W,31,17,U.SOFT,U.FACE,U.MID)

func paint_interval():
    var r:=a.sample_range()
    refs.c.text="c_D = "+L.fmt(v.d)
    refs.flag.text="原份数仍最优" if r.certified else "覆盖失效"
    tone(refs.flag,U.MOSS if r.certified else U.RED)
    refs.prices.text="由正投入定价     p = (7.5 − c_D) / 2 = %s       q = %s"%[L.fmt(r.p[0]),L.fmt(r.p[1])]
    for i in 2:
        var ref=refs.test_a if i==0 else refs.test_b
        var ok:bool=r.rc[i]<L.EPS
        ref.text=["A    p + q = ","B    p = "][i]+L.fmt(r.cost[i])+("  ≥  " if ok else "  <  ")+L.fmt(a.model.c[i])
        tone(ref,U.GREEN if ok else U.RED)
    refs.eq.text="原方案收益 %s       %s %s"%[L.fmt(r.z),"合法上界" if r.dual else "失效的估值",L.fmt(r.w)]
    refs.low.text="记下下端     "+(L.fmt(v.low) if v.low>=0 else "—")
    refs.high.text="记下上端     "+(L.fmt(v.high) if v.high>=0 else "—")
    U.btn_style(refs.low,"chosen" if v.low>=0 else "paper")
    U.btn_style(refs.high,"chosen" if v.high>=0 else "paper")

func report():
    var coeff:bool=step.kind=="report"
    var cols=[0,119,267,388,509,669,W]
    var heads=["动作","投入份数","收益","RC","允许增加","允许减少"] if coeff else ["资源","上限","余量","影子价","允许增加","允许减少"]
    headers(panel,heads,cols,0,33)
    var lines=[
        ["A","0","5","−0.35","0.35","∞"],["B","0","2","−0.15","0.15","∞"],
        ["D","3","3.2","0","0.3","0.7"],["N","4","7.5","0","∞","0.3"]
    ] if coeff else [["补贴","8","0","2.1","∞","8"],["曝光","7","0","3.4","∞","7"]]
    var rh:=34 if coeff else 49
    for j in lines.size():
        if j%2==1:U.panel(panel,0,34+j*rh,W,rh,Color("#f6efdc"),5)
        for i in heads.size():
            U.text(panel,lines[j][i],cols[i],34+j*rh,cols[i+1]-cols[i],rh,18,U.INK if i<4 else U.MOSS,U.BOLD if i==0 or i>=4 else U.FACE,U.MID)
    U.text(panel,"收到电报　B 收益升至 2.1，D 收益升至 3.4。" if coeff else "B 和 D 分别单独消耗一种资源，且没有额外上限。表中 ∞ 表示可增加量没有有限上界。",0,173 if coeff else 132,W,35 if coeff else 72,17,U.RUST,U.BOLD,U.MID,true)
    choices(211,67)

# Large touch targets and keyboard entry share the same validation path.
func open_number(key:String,id:int,host:Control=null):
    close_number()
    edit_key=key
    edit_id=id
    entry=""
    editor=U.node(self,-6,-5,W+12,H+10) if not host else U.node(host,299,195,W+12,H+10)
    var shade=U.fill(editor,-1900,-1450,4640,3400,Color("#092a324d") if not host else Color("#092a328e"))
    shade.mouse_filter=Control.MOUSE_FILTER_STOP
    editor.mouse_filter=Control.MOUSE_FILTER_STOP
    U.panel(editor,0,0,W+12,H+10,Color("#173d3de4"),13)
    var label:String
    if key=="p":label="补贴价 p" if id==0 else "曝光价 q"
    elif key=="x":label=L.LABELS[id]+" 的投放份数"
    elif id>=9:label="目标系数 "+("p" if id==9 else "q")
    else:label="动作 %d 的%s"%[int(id/3.)+1,["补贴用量","曝光用量","收益"][id%3]]
    U.text(editor,label,36,45,365,46,25,U.PAPER,U.SERIF)
    U.text(editor,"原值   "+L.fmt(v[key][id]),36,104,355,42,19,U.SUN,U.BOLD)
    U.panel(editor,36,162,343,77,U.PAPER,13)
    entry_label=U.text(editor,"",51,164,313,71,30,U.DEEP,U.BOLD,U.RIGHT)
    U.note(editor,"点数字或用键盘输入。\n"+("本格填写非负整数。" if key=="cells" else "可输入小数，最多三位。"),36,255,343,74,17,U.PAPER)
    U.button(editor,"取消",35,335,129,53,close_number,"dark",18)
    U.button(editor,"确认",179,335,201,53,commit_number,"gold",19,"tick")
    var keys=["7","8","9","4","5","6","1","2","3",".","0","退格"]
    for j in 12:
        var b=U.button(editor,keys[j],417+(j%3)*133,30+int(j/3.)*92,119,77,type_number.bind(keys[j]),"milk",22)
        if key=="cells" and keys[j]==".":b.disabled=true
    entry_label.text="—"

func type_number(k:String):
    if k=="退格":entry=entry.left(-1)
    elif k==".":
        if edit_key!="cells" and "." not in entry:
            entry=("0" if entry=="" else entry)+"."
    elif k.is_valid_int() and k.length()==1:
        if "." in entry and entry.get_slice(".",1).length()>=3:return
        if "." not in entry and entry.length()>=2:return
        if entry=="0":entry=""
        if (entry+k).to_float()>99.:return
        entry+=k
    entry_label.text=entry if entry!="" else "—"

func commit_number():
    if entry!="":
        if edit_key=="cells":v[edit_key][edit_id]=int(entry)
        else:v[edit_key][edit_id]=float(entry)
    close_number()
    update()

func close_number():
    if is_instance_valid(editor):
        editor.get_parent().remove_child(editor)
        editor.queue_free()
    editor=null

func key_event(event:InputEventKey)->bool:
    if not is_instance_valid(editor) or not event.pressed:return false
    match event.keycode:
        KEY_ESCAPE:close_number()
        KEY_BACKSPACE,KEY_DELETE:type_number("退格")
        KEY_ENTER,KEY_KP_ENTER:commit_number()
        KEY_PERIOD,KEY_KP_PERIOD:type_number(".")
        _:
            if event.unicode>=48 and event.unicode<=57:type_number(char(event.unicode))
            elif event.keycode>=KEY_KP_0 and event.keycode<=KEY_KP_9:type_number(str(event.keycode-KEY_KP_0))
    return true
