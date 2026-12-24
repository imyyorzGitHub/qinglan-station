extends RefCounted
## Two-resource LP. Vectors are always arranged as A, B, D, N.
## All validators check numerical evidence; example vectors are not answer keys.
const EPS := 0.00001
const LABELS := ["A","B","D","N"]
const COST := [[1,1],[1,0],[0,1],[2,1]]
const CASES := {
    "base":{"c":[5,2,1.5],"b":[8,6],"x":[6,2,0],"p":[2,3],"tag":"投放基线","ref":"A 与 B 各占一部分补贴。暂未开放 N。"},
    "quote":{"c":[5,2,1.5,6.5],"b":[8,6],"x":[6,2,0,0],"p":[2,3],"tag":"新渠道报价","ref":"沿用原分配与价格。只新增 N，单份收益 6.5。"},
    "raise":{"c":[5,2,1.5,7.5],"b":[8,6],"x":[6,2,0,0],"p":[2,3],"tag":"上调 N 的收益","ref":"原收益 34。只把 N 的单份收益从 6.5 提到 7.5。"},
    "reach":{"c":[5,2,1.5,7.5],"b":[8,7],"x":[4,0,0,2],"p":[2.5,2.5],"tag":"扩充曝光","ref":"曝光从 6 增至 7。扩容前做 4A 和 2N，收益 35。"},
    "idle":{"c":[5,2,1.5,7.5],"b":[8,7],"x":[5,1,0,1],"p":[2.5,2.5],"tag":"闲置的曝光","ref":"检查试排 (5,1,0,1)，已知最优上界 37.5。"},
    "full":{"c":[5,2,1.5,7.5],"b":[8,7],"x":[5,1,1,1],"p":[2.5,2.5],"tag":"资源恰好用满","ref":"检查试排 (5,1,1,1)，价格沿用 (2.5,2.5)。"},
    "changed":{"c":[5,2,3,7.5],"b":[8,7],"x":[6,0,0,1],"p":[2.5,2.5],"tag":"提高 D 的收益","ref":"旧方案收益 37.5。只把 D 从 1.5 提到 3。"},
    "single":{"c":[5,2,3.2,7.5],"b":[8,7],"x":[0,0,3,4],"p":[2.25,3],"tag":"3.S1　单项调价","ref":"D 从 3 升至 3.2。原分配收益 39，原价格 (2.25,3)。"},
    "joint":{"c":[5,2.1,3.4,7.5],"b":[8,7],"x":[0,0,3,4],"p":[2.15,3.2],"tag":"3.S2　联合调价","ref":"B 从 2 升至 2.1，D 从 3.2 升至 3.4。之前收益 39.6。"},
    "current":{"c":[5,2.1,3.4,7.5],"b":[8,7],"x":[0,8,7,0],"p":[2.1,3.4],"tag":"3.S3　当前基准","ref":"基准最优收益 40.6。仅改变资源上限，收益和单位消耗固定。"}
}

static func fmt(x:float,digits:int=3)->String:
    if absf(x)<EPS:return "0"
    # A small positive loss must not render as the zero-gap certificate.
    if digits==3 and absf(x)<.01:digits=6
    var s:=String.num(x,digits)
    if "." in s:
        while s.ends_with("0"):s=s.left(-1)
        if s.ends_with("."):s=s.left(-1)
    return s.replace("-","−")

static func signed(x:float)->String:
    return ("+" if x>EPS else "")+fmt(x)

static func vec(x:Array)->String:
    var s:=PackedStringArray()
    for t in x:s.append(fmt(t))
    return "("+", ".join(s)+")"

static func dot(a:Array,b:Array)->float:
    var s:=0.
    for i in a.size():s+=float(a[i])*float(b[i])
    return s

static func read(model:Dictionary,x:Array,p:Array)->Dictionary:
    var y:float=p[0]
    var q:float=p[1]
    var used:=[0.,0.]
    var dual:bool=y>=-EPS and q>=-EPS
    var feasible:=true
    var rc:=[]
    var cost:=[]
    var loss:=[]
    var short:=[]
    for i in model.c.size():
        for k in 2:used[k]+=x[i]*COST[i][k]
        if x[i]<-EPS:feasible=false
        var price:=dot(p,COST[i])
        cost.append(price)
        var r:float=model.c[i]-price
        rc.append(r)
        loss.append(-r*x[i])
        if r>EPS:
            dual=false
            short.append(LABELS[i])
    var slack:=[model.b[0]-used[0],model.b[1]-used[1]]
    if slack[0]<-EPS or slack[1]<-EPS:feasible=false
    var z:=dot(model.c,x)
    var w:=dot(model.b,p)
    var idle:=dot(slack,p)
    return {"used":used,"slack":slack,"z":z,"w":w,"feasible":feasible,"dual":dual,
        "rc":rc,"cost":cost,"short":short,"gap":w-z,"idle":idle,"loss":loss,
        "mix_gap":loss.reduce(func(a,b):return a+b,0.0),
        "certified":feasible and dual and absf(w-z)<EPS}

## Enumerate intersections, including both nonnegativity boundaries, for a
## bounded two-dimensional standard-form LP. The drawing uses these same points.
static func corners(lines:Array,lower:bool=false)->Array:
    var all:=lines.duplicate()
    all.append([1,0,0])
    all.append([0,1,0])
    var points:=[]
    for i in all.size():
        var a:Array=all[i]
        for j in i:
            var b:Array=all[j]
            var det:float=a[0]*b[1]-a[1]*b[0]
            if absf(det)<EPS:continue
            var x:float=(a[2]*b[1]-a[1]*b[2])/det
            var y:float=(a[0]*b[2]-a[2]*b[0])/det
            if x < -EPS or y < -EPS:continue
            var ok:=true
            for c in lines:
                var residual:float=x*c[0]+y*c[1]-c[2]
                if (residual<-EPS if lower else residual>EPS):ok=false
            var v:=Vector2(x,y)
            for pt in points:
                if pt.distance_to(v)<EPS:ok=false
            if ok:points.append(v)
    if points.size()>1:
        var center:=Vector2.ZERO
        for pt in points:center+=pt
        center/=points.size()
        points.sort_custom(func(a,b):return (a-center).angle()<(b-center).angle())
    return points

## Solve a bounded nonnegative packing model with two resources by enumerating
## primal bases, including the two slack columns, and dual vertices independently.
static func solve(model:Dictionary)->Dictionary:
    var n:int=model.c.size()
    var cols:=COST.slice(0,n)
    cols.append([1,0])
    cols.append([0,1])
    var best:=-INF
    var best_x:=[]
    var b:Array=model.b
    for i in n+2:
        for j in i:
            var a:Array=cols[i]
            var d:Array=cols[j]
            var det:float=a[0]*d[1]-a[1]*d[0]
            if absf(det)<EPS:continue
            var v:float=(b[0]*d[1]-b[1]*d[0])/det
            var u:float=(a[0]*b[1]-a[1]*b[0])/det
            if minf(v,u)<-EPS:continue
            var x:=[]
            x.resize(n)
            x.fill(0.)
            if i<n:x[i]=v
            if j<n:x[j]=u
            var val:=dot(x,model.c)
            if val>best+EPS:
                best=val
                best_x=x
    var lines:=[]
    for i in n:lines.append([COST[i][0],COST[i][1],model.c[i]])
    var dual_min:=INF
    var prices:=[]
    for point in corners(lines,true):
        var w:float=point.x*b[0]+point.y*b[1]
        if w<dual_min-EPS:
            prices=[point.x,point.y]
            dual_min=w
    return {"x":best_x,"z":best,"p":prices,"w":dual_min}

const GIFT_COST:=[0,2,3]
const VALUES:=[[0,5,8],[0,4,0],[0,6,6],[0,3,7]]
const USERS:=["阿禾","阿芹","小满","阿远"]
const GIFTS:=["不发","晴日券","海风券"]
static func tickets(items:Array)->Dictionary:
    var revenue:=0
    var budget:=0
    var sea:=0
    var count:=0
    var conflicts:=[]
    for i in 4:
        var j:int=items[i]
        revenue+=VALUES[i][j]
        budget+=GIFT_COST[j]
        if j==2:sea+=1
        if j>0:count+=1
    if items[1]==2:conflicts.append("阿芹没有海风券资格")
    if sea>2:conflicts.append("海风券只能发 2 张")
    if budget>8:conflicts.append("预算超出 %d MOP"%(budget-8))
    if count<3:conflicts.append("还需覆盖 %d 人"%(3-count))
    return {"revenue":revenue,"budget":budget,"sea":sea,"count":count,"conflicts":conflicts,"ok":conflicts.is_empty()}

static func best_tickets()->Dictionary:
    var best:={"revenue":-1}
    for k in range(81):
        var items:=[k%3,int(k/3.)%3,int(k/9.)%3,int(k/27.)%3]
        var report:=tickets(items)
        if report.ok and report.revenue>best.revenue:
            best=report
            best["items"]=items
    return best
