extends RefCounted
## The same calculation engine drives the visible notebook, input validation,
## persisted drafts and integration tests.
const L=preload("res://core/linear.gd")
var spec:Dictionary
var values:Dictionary
var model:Dictionary={}
var row_issue:=-1

func setup(step:Dictionary,restore:Dictionary={}):
    spec=step
    model=L.CASES.get(step.get("model",""),{})
    if step.kind=="report" or step.kind=="range":
        model=model.duplicate(true)
        model.p=[2.15,3.2]
        model.tag="3.S2　变量表基准" if step.kind=="report" else "3.S1　单项范围"
        model.ref="表格由模型推导。基准最优收益 39.6，逐项变动时其余数据固定。" if step.kind=="report" else "基准最优收益 39.6。保持其他收益不变，只调整 D 的收益。"
    elif step.kind=="resource":
        model=model.duplicate(true)
        model.ref="表格由模型推导。基准最优收益 40.6，资源上限逐项变动。"
    elif step.has("start_p"):
        model=model.duplicate(true)
        model.p=step.start_p
    reset()
    if restore.keys().size()>0:
        var candidate:=values.duplicate(true)
        for key in values:
            if not restore.has(key):return
            if values[key] is Array:
                if not (restore[key] is Array) or restore[key].size()!=values[key].size():return
                for i in values[key].size():
                    var v=restore[key][i]
                    if not (v is float or v is int) or not is_finite(v) or v< -1. or v>99.:return
                    candidate[key][i]=int(v) if values[key][i] is int else float(v)
            elif values[key] is bool:
                candidate[key]=bool(restore[key])
            else:
                var x=restore[key]
                if not (x is float or x is int) or x< -1.0 or x>99.0:return
                candidate[key]=int(x) if values[key] is int else float(x)
        if candidate.has("items"):
            for j in candidate.items:
                if j<0 or j>2:return
        values=candidate

func numbers(x:Array)->Array:
    var a:=[]
    for v in x:a.append(float(v))
    return a

func reset():
    values={}
    row_issue=-1
    match spec.kind:
        "choice","report","resource":values={"answer":-1}
        "rows":
            var a:=[]
            for item in spec.rows:a.append(-1)
            values={"answers":a}
        "tickets":values={"items":[0,0,0,0]}
        "plot":values={"pt":[1.,1.],"memory":[-1.,-1.]}
        "transpose":values={"cells":[0,0,0,0,0,0,0,0,0,0,0]}
        "ledger":values={"x":numbers(model.x),"p":numbers(spec.get("start_p",model.p)),"direct":false}
        "range":values={"d":3.2,"low":-1.,"high":-1.}

func calc()->Dictionary:
    return L.read(model,values.x,values.p)

func point()->Dictionary:
    var x:float=values.pt[0]
    var y:float=values.pt[1]
    var c1:=2. if spec.mode=="edge" else 3.
    var z:float=c1*x+2*y
    return {"s1":4.-x-y,"s2":6.-2*x-y,"z":z,"c1":c1,
        "ok":x+y<=4.+L.EPS and 2*x+y<=6.+L.EPS and x>=0 and y>=0}

func sample_range()->Dictionary:
    var m:=model.duplicate(true)
    m.c[2]=values.d
    var prices:=[(7.5-values.d)/2.,values.d]
    var report:=L.read(m,m.x,prices)
    report["p"]=prices
    return report

func keep()->String:
    if spec.kind=="plot":
        var r:=point()
        if not r.ok:return "第一个点必须先满足预算和曝光限制。"
        if r.z<8.-L.EPS:return "这个点可行，但等收益线还可以向右上方平移。"
        values.memory=values.pt.duplicate()
    elif spec.kind=="ledger":
        var r:=calc()
        if not r.feasible:return "先检查两项资源用量。"
        if absf(values.x[2]-1.)>L.EPS or absf(values.x[0]-4.)>L.EPS or absf(values.x[3]-2.)>L.EPS:
            return "先保留 4A、2N，只把多出来的 1 份曝光交给 D，再记下方案。"
        values.direct=true
    return ""

func evaluate()->String:
    row_issue=-1
    match spec.kind:
        "rows":
            for i in spec.rows.size():
                if values.answers[i]==-1:
                    row_issue=i
                    return "第 %d 行还没选。请给每一行都选一个答案。"%(i+1)
            for i in spec.rows.size():
                if values.answers[i]!=spec.rows[i][2]:
                    row_issue=i
                    return "第 %d 行　%s"%[i+1,spec.rows[i][3]]
        "choice","report","resource":
            if values.answer<0:return "先选一条你愿意交给站长的结论。"
            if values.answer!=spec.answer:
                row_issue=values.answer
                var notes:Array=spec.get("feedback",[])
                return notes[values.answer] if values.answer<notes.size() else spec.hint
        "tickets":
            var report:=L.tickets(values.items)
            if not report.ok:return "，".join(report.conflicts)+"。"
            if report.revenue<L.best_tickets().revenue:return "这批券可发，另有收益更高的方案。比较谁换成海风券最划算。"
        "transpose":
            var key:=[1,2,6,2,1,5,3,1,4,12,10]
            for i in key.size():
                if key[i]!=values.cells[i]:
                    row_issue=i
                    if i>=9:return "最小化目标里，每种资源单价要乘上这种资源的供应上限。"
                    if i%3==2:return "第 %d 条右端填对应动作的单份收益。"%(int(i/3.)+1)
                    return "第 %d 条对应原表第 %d 列，沿着这列由上到下读资源消耗。"%[int(i/3.)+1,int(i/3.)+1]
        "plot":
            var r:=point()
            if not r.ok:
                if r.s1< -L.EPS:return "超出预算 %s 份。将点移到预算线下方或线上。"%L.fmt(-r.s1)
                return "超出曝光 %s 份。向左或向下移动一点。"%L.fmt(-r.s2)
            match spec.mode:
                "slack":
                    if absf(r.s1)>L.EPS:return "预算还剩 %s 份，先让第一条约束取等号。"%L.fmt(r.s1)
                    if absf(r.s2-1.)>L.EPS:return "当前曝光余量是 %s。沿预算边界移动，直到余量是 1。"%L.fmt(r.s2)
                "best":
                    if r.z<10.-L.EPS:return "收益为 %s。试着沿等收益线的法向往右上方推进，直到最后一个接触点。"%L.fmt(r.z)
                "edge":
                    if values.memory[0]<0:return "先用「记下」保存第一个最优点。"
                    if r.z<8.-L.EPS:return "第二个点也要达到与第一个点相同的最高收益。"
                    if absf(values.pt[0]-values.memory[0])<L.EPS:return "请再选同一条最优边上的另一个点。"
        "ledger":
            var r:=calc()
            if not r.feasible:
                if r.slack[0]< -L.EPS:return "补贴超出 %s 份。优先检查每份 N 占用的两份补贴。"%L.fmt(-r.slack[0])
                return "曝光超出 %s 份。先减掉一部分耗用曝光的动作。"%L.fmt(-r.slack[1])
            if spec.get("goal","")=="trial":
                if absf(values.x[3]-1)>L.EPS:return "这次须恰好试投 1 份 N。它需要 2 份补贴和 1 份曝光。"
                if r.z<33.5-L.EPS:return "资源够用，但还能少放弃一些收益。先保留尽可能多的 A。"
                return ""
            if spec.get("goal","")=="compare" and not values.direct:return "先记下直接投 D 的结果，再比较撤换方案。"
            if not r.dual:
                var first:int=L.LABELS.find(r.short[0])
                return "%s 的资源估值 %s 小于收益 %s。这组报价暂时不能当作上界。"%[r.short[0],L.fmt(r.cost[first]),L.fmt(model.c[first])]
            if not r.certified:
                if r.idle>L.EPS:return "仍有价值 %s 的资源闲置。检查正价格对应的资源是否用满。"%L.fmt(r.idle)
                for i in r.loss.size():
                    if r.loss[i]>L.EPS:
                        if spec.get("lock_x",false):return "%s 还在投入，估值却高于收益。试着让它的覆盖条件取等号。"%L.LABELS[i]
                        return "%s 有正投入，但估值偏高。可调整份数或报价，消除 %s 的缺口。"%[L.LABELS[i],L.fmt(r.loss[i])]
                return "还相差 %s。合法上界不一定最紧，需要让上下两边相遇。"%L.fmt(r.gap)
        "range":
            if values.low<0 or values.high<0:return "请分别记下区间的两端，移动滑块不会覆盖已经记录的数。"
            if absf(values.low-2.5)>L.EPS:return "核对下端。向左试到 A 刚好被覆盖，再低一点就会失效。"
            if absf(values.high-3.5)>L.EPS:return "核对上端。向右试到 B 刚好被覆盖，再高一点就会失效。"
        _:return "未识别的题型。"
    return ""
