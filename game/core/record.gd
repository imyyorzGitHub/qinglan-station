extends RefCounted
## Whitelist-based reader for save schema 1. No ResourceLoader, object decoding,
## script references, file paths or external calls can arrive through a backup.
const Attempt=preload("res://lessons/attempt.gd")
const MAX_BYTES:=131072
const SERIES:="qinglan-summer"
const VERSION:=1

static func number(x)->bool:
    return (x is int or x is float) and is_finite(x)

static func load_text(path:String)->String:
    var f=FileAccess.open(path,FileAccess.READ)
    if f==null or f.get_length()>MAX_BYTES:return ""
    return f.get_as_text()

static func parse(raw:String,book:Array,imported:bool=false)->Dictionary:
    if raw.length()>MAX_BYTES or raw.is_empty():return {}
    var json:=JSON.new()
    if json.parse(raw)!=OK:return {}
    var d=json.data
    if not d is Dictionary or d.get("schema")!=VERSION:return {}
    if d.get("series","" if imported else SERIES)!=SERIES:return {}
    var clean={"done":{},"part":{},"hints":{},"errors":{},"cats":{},"draft":{},"solved":{},"settings":{}}
    for key in ["done","part","draft","hints","errors","cats","settings","solved"]:
        if key!="solved" and not d.has(key):return {}
        if not d.get(key,{}) is Dictionary:return {}
    if not d.get("begun") is bool or not number(d.get("last")):return {}
    if d.last<0 or d.last>=book.size():return {}
    clean.last=int(d.last)
    clean.begun=d.begun
    clean.milestone=d.get("milestone",false)==true
    var pos=d.get("position")
    if not pos is Array or pos.size()!=2 or not number(pos[0]) or not number(pos[1]):return {}
    clean.position=Vector2(clampf(pos[0],-18.4,28.56),clampf(pos[1],.04,4.76))
    for k in ["sound","music","reduced","lite"]:
        if d.settings.get(k) is bool:clean.settings[k]=d.settings[k]
    if number(d.settings.get("volume")):clean.settings.volume=clampf(d.settings.volume,0.,1.)
    for i in 3:
        if d.cats.get(str(i))==true:clean.cats[str(i)]=true
    for m in book.size():
        var id=str(m)
        if d.done.has(id):
            if d.done[id]!=book[m].id:return {}
            clean.done[id]=book[m].id
        var part=d.part.get(id,0)
        if not number(part):return {}
        clean.part[id]=clampi(int(part),0,book[m].steps.size()-1)
        for s in book[m].steps.size():
            var key="%s.%s"%[m,s]
            var step:Dictionary=book[m].steps[s]
            var errs=d.errors.get(key,0)
            if number(errs) and errs>0:clean.errors[key]=clampi(int(errs),0,999999)
            if d.hints.get(key)==true:clean.hints[key]=true
            for slot in ["draft","solved"]:
                var candidate=d.get(slot,{}).get(key)
                if not candidate is Dictionary or candidate.is_empty():continue
                var a=Attempt.new()
                a.setup(step,candidate)
                if not meaningful(a):continue
                if slot=="solved" and not a.evaluate().is_empty():continue
                clean[slot][key]=a.values
    if clean.done.size()!=d.done.size():return {}
    return clean

static func meaningful(a:Attempt)->bool:
    var d:Dictionary=a.values
    match a.spec.kind:
        "rows":
            for i in d.answers.size():
                if d.answers[i]<-1 or d.answers[i]>=a.spec.rows[i][1].size():return false
        "choice","report","resource":
            if d.answer< -1 or d.answer>=a.spec.choices.size():return false
        "ledger":
            for k in ["x","p"]:
                for i in d[k].size():
                    var x=d[k][i]
                    if x<0 or x>99 or not is_finite(x):return false
                    if a.spec.get("lock_"+k,false) and not is_equal_approx(x,a.model[k][i]):return false
        "plot":
            for coord in d.pt:
                if coord<0. or coord>4.5:return false
            if d.memory!=[-1.,-1.]:
                var x=d.memory[0]
                var y=d.memory[1]
                if x<0 or y<0 or absf(x+y-4.)>.00001 or 2*x+y>6.00001:return false
        "range":
            if d.d<2. or d.d>4.:return false
            for x in [d.low,d.high]:
                if x!=-1. and (x<2. or x>4.):return false
        "transpose":
            for cell in d.cells:
                if cell<0 or cell>99:return false
    return true

const L=preload("res://core/linear.gd")
static func outcome(step:Dictionary,answer:Dictionary)->String:
    var a=Attempt.new()
    a.setup(step,answer)
    if not a.evaluate().is_empty():return ""
    var d=a.values
    var lines=PackedStringArray()
    match step.kind:
        "ledger":
            var r=a.calc()
            var names=", ".join(L.LABELS.slice(0,a.model.c.size()))
            lines.append("按 "+names+" 排列，投入 "+L.vec(d.x)+"，资源上限 "+L.vec(a.model.b)+"，使用量 "+L.vec(r.used)+"。")
            lines.append("收益 "+L.fmt(r.z)+"，报价 "+L.vec(d.p)+"，检验数 "+L.vec(r.rc)+"。")
            if step.get("goal","")=="trial":lines.append("本单额外固定 N 的投放量，按试投条件核对。")
            elif r.certified:lines.append("合法上界 "+L.fmt(r.w)+"，与可行收益相等。")
        "tickets":
            for i in 4:lines.append(L.USERS[i]+"选择"+L.GIFTS[d.items[i]]+"。")
            var z=L.tickets(d.items)
            lines.append("用去 %d MOP，增量毛利为 %d MOP。"%[z.budget,z.revenue])
        "choice","resource","report":lines.append(step.choices[d.answer])
        "plot":
            if step.mode=="edge":lines.append("先记下 "+L.vec(d.memory)+"。")
            lines.append("选点 "+L.vec(d.pt)+"，收益 "+L.fmt(a.point().z)+"。")
        "range":lines.append("记录的区间为 ["+L.fmt(d.low)+", "+L.fmt(d.high)+"]。")
        "rows":
            for i in d.answers.size():
                var row=step.rows[i]
                lines.append("\n- "+row[0]+"　→　"+row[1][d.answers[i]])
        "transpose":
            for i in 3:
                lines.append("%dp + %dq ≥ %d。"%d.cells.slice(i*3,i*3+3))
            lines.append("最小化 %dp + %dq。"%d.cells.slice(9))
    return "".join(lines)

static func digest(journal,book:Array)->String:
    var lines=PackedStringArray(["# 晴岚小站　海风集市复盘","",
        "生成于 "+Time.get_date_string_from_system()+"，本地邮戳 %d / %d，猫咪来信 %d / 3。"%[journal.total(),book.size(),journal.cats.size()],"",
        "下表只记录本机游戏。提示按不同步骤计，重试按未通过的提交次数计。已核对的步骤保留最近一次通过时的答案。正式课程仍停在 3.S3 资源约束表导入。","",
        "| 委托 | 主题 | 提示步数 | 重试次数 | 邮戳 |","|---|---|---:|---:|---|"])
    var notes:=PackedStringArray()
    for m in book.size():
        var mission:Dictionary=book[m]
        var n=journal.stats(book,m)
        lines.append("| %02d %s | %s | %d | %d | %s |"%[m+1,mission.name,mission.topic,n[0],n[1],"已收集" if journal.done(m) else "待完成"])
        var header=false
        for s in mission.steps.size():
            var key=journal.key(m,s)
            if not journal.solved.has(key):continue
            var step=mission.steps[s]
            var verdict=outcome(step,journal.solved[key])
            if verdict=="":continue
            if not header:
                notes.append("\n## %02d　%s\n"%[m+1,mission.name])
                header=true
            notes.append("### %d　%s\n"%( [s+1,step.q] ))
            notes.append("**已验证的选择**　"+verdict+"\n")
            notes.append("**核对依据**　"+step.why+"\n")
    lines.append_array(notes)
    lines.append("\n## 留给下一次\n\n3.S3 资源联合变化题保留为待答信。本手记不改变正式课程进度。\n")
    return "\n".join(lines)
