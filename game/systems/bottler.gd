extends RefCounted
## A bulk order, by volume. The spring provides carbonated water. Only the
## two concentrates are scarce. One mark on a brass sleeve is a decilitre of
## finished drink. Its corresponding resource unit is a tenth of a scoop.
##
## Prices in the table are tenths of a coin per litre. Multiplying them by
## the rack's integer decilitres gives a bill in cents without any rounding.
## Keep every cent on file. At 10% commission each 1000 cents of turnover
## puts one whole coin in the bakery till, even across different boats.
const SYRUPS=["柠檬","花蜜"]
const DRINKS=["柠檬蜜","清柠","蜜露","双柠蜜"]
const BLENDS=[Vector2i(1,1),Vector2i(1,0),Vector2i(0,1),Vector2i(2,1),Vector2i(1,0),Vector2i(0,1)]
const EMPTY=[0,0,0,0]
const STOCK=[[8,6],[8,6],[8,6],[8,7],[8,7],[8,7],[8,7]]
const PRICES=[[50,20,15,0],[50,20,15,65],[50,20,15,75],[50,20,15,75],
    [50,20,30,75],[50,20,32,75],[50,21,34,75]]
const TRIPS=7
const CLASSIC=0
const LEMON=1
const NECTAR=2
const DOUBLE=3
const MAX_MARK=80
const CELLAR=1000
const BIG=1000000
static func show_scaled(ticks:int,scale:int)->String:
    var plain=absi(ticks)
    var decimal=plain%scale
    var digits=("-" if ticks<0 else "")+str(plain/scale)
    if decimal>0:
        var fraction=str(decimal+scale).substr(1)
        while fraction.ends_with("0"):fraction=fraction.left(fraction.length()-1)
        digits+="."+fraction
    return digits
static func amount(n):
    return show_scaled(n,10)
static func total(n):
    return show_scaled(n,100)
static func value(n):
    return show_scaled(n,1000)
static func number(s):
    return 3 if s==0 else 4
static func stock(s):
    return Vector2i(STOCK[s][0],STOCK[s][1])*10
static func cost(q):
    return Vector2i(q[0]+q[1]+2*q[3],q[0]+q[2]+q[3])
static func spare(s,q):
    return stock(s)-cost(q)
static func pay(s,q):
    var cents=0
    for j in 4:cents+=int(q[j])*PRICES[s][j]
    return cents
static func paid(cellar):
    return sales(cellar)/CELLAR
static func sales(cellar):
    var all=0
    for k in cellar.size():all+=pay(k,cellar[k])
    return all
static func possible(s,q):
    if s<0 or s>=TRIPS or not q is Array or q.size()!=4:return false
    for j in 4:
        var a=q[j]
        if not (a is int or a is float) or not is_finite(float(a)):return false
        if a<0 or a>MAX_MARK or a!=int(a) or (j>=number(s) and a!=0):return false
    var left=spare(s,q)
    return left.x>=0 and left.y>=0
static func legal(b):
    if not b.cellar:return b.wing==0
    if not b.home or b.cellar.size()>TRIPS or b.wing not in [0,1]:return false
    if b.cellar.size()<TRIPS and b.wing:return false
    for s in b.cellar.size():
        var q=b.cellar[s]
        if not possible(s,q) or pay(s,q)==0:return false
        for j in 4:q[j]=int(q[j])
    return true
static func turn_in(b,s,q):
    # The cooperative guarantees the highest invoice already agreed on a
    # route. A correction before summer ends can only pay its difference.
    if not b.home or not possible(s,q) or pay(s,q)==0 or s>b.cellar.size():return -1
    var previous=paid(b.cellar)
    if s==b.cellar.size():
        b.cellar.append(q.duplicate())
        if b.cellar.size()==TRIPS:b.wing=1
    elif pay(s,q)>=pay(s,b.cellar[s]):b.cellar[s]=q.duplicate()
    b.tender+=paid(b.cellar)-previous
    return paid(b.cellar)-previous
static func maximum(s,q,j):
    if j<0 or j>=number(s):return 0
    var a=BLENDS[j]
    var left=spare(s,q)+a*q[j]
    return mini(left.x/a.x if a.x else BIG,left.y/a.y if a.y else BIG)
static func dot(a:Vector2i,b:Vector2i)->int:
    return a.x*b.x+a.y*b.y
static func cross(a:Vector2i,b:Vector2i)->int:
    return a.x*b.y-a.y*b.x
static func rates(s):
    var r=[]
    for j in 4:r.append(PRICES[s][j]*10)
    return r+[0,0]
static func inverse(a:Vector2i,b:Vector2i):
    var det=cross(a,b)
    return [Vector2i(b.y,-b.x),Vector2i(-a.y,a.x),det]
static func solve(s):
    return certificate(s,rates(s),stock(s))
static func certificate(s,c,rhs):
    # Continuous certificate, including the two slack columns. There are
    # only 15 pairs. All determinants in these cases divide 10, so the
    # mechanical stops reach every vertex. Check exactness explicitly.
    var cols=[0,1,2,3,4,5]
    if s==0:cols.erase(3)
    for i in cols:
        for j in cols:
            if j<=i:continue
            var inv=inverse(BLENDS[i],BLENDS[j])
            var det=inv[2]
            if det==0:continue
            var u=dot(inv[0],rhs)
            var v=dot(inv[1],rhs)
            if u%det!=0 or v%det!=0 or u*det<0 or v*det<0:continue
            var y=inv[0]*c[i]+inv[1]*c[j]
            if y.x%det or y.y%det:continue
            y/=det
            var rc=[]
            var ok=true
            for k in 6:
                var gain=c[k]-dot(y,BLENDS[k])
                if gain>0 and k in cols:ok=false
                rc.append(gain)
            if not ok:continue
            var x=[0,0,0,0,0,0]
            x[i]=u/det
            x[j]=v/det
            var z=dot(rhs,y)/10
            var recipe=x.slice(0,4)
            var bill=0
            for k in 4:bill+=recipe[k]*c[k]
            if bill!=z*10:continue
            return {"route":s,"basis":[i,j],"inverse":inv,"recipe":recipe,"levels":x,
                "supply":rhs,"price":y,"reduced":rc,"upper":z,"columns":cols,"rates":c}
    return {}
static func gap(stamp,q):
    var s=stamp.route
    var left=stamp.supply-cost(q)
    var idle=left*stamp.price
    var lost=[]
    var full=idle.x+idle.y
    for k in 4:
        var loss=-stamp.reduced[k]*int(q[k])
        full+=loss
        lost.append(loss)
    # In thousandths. Multiplying by a decilitre must not round a half-cent.
    return {"unspent":left,"idle":idle,"mix":lost,"short":full}
static func intersect(interval,margin,derivative):
    if derivative>0.:interval.x=maxf(interval.x,-float(margin)/derivative)
    if derivative<0.:interval.y=minf(interval.y,-float(margin)/derivative)
    return interval
static func price_limits(stamp,k):
    # Vary one objective coefficient, holding the others fixed. The old
    # basis is still optimal while the new dual covers every free column.
    var bounds=Vector2(-INF,INF)
    if k not in stamp.columns:return Vector2(INF,-INF)
    var e=Vector2.ZERO
    var w=stamp.basis.find(k)
    if w>=0:e=Vector2(stamp.inverse[w])/stamp.inverse[2]
    for col in stamp.columns:
        var delta=e.dot(Vector2(BLENDS[col]))-(1. if k==col else .0)
        bounds=intersect(bounds,-stamp.reduced[col],delta)
    return (bounds+Vector2.ONE*stamp.rates[k])*.01
static func supply_limits(stamp,k):
    # Vary one reservoir in scoops. Keep both basic quantities nonnegative.
    var bounds=Vector2(-INF,INF)
    for j in 2:
        var by=float(stamp.inverse[j][k])/stamp.inverse[2]
        bounds=intersect(bounds,stamp.levels[stamp.basis[j]],by)
    return (bounds+Vector2.ONE*stamp.supply[k])*.1
static func what_if(stamp,index,ticks):
    # A rate notch is 0.1 coin/L. A supply notch is one scoop. Only this
    # page can ask about a bigger cart. Never copy these trials to the till.
    var s=stamp.route
    if (index<4 and index>=number(s)) or index<0 or index>5:return {}
    var supply=stamp.supply
    var c=stamp.rates.duplicate()
    var price=index<4
    var value0=c[index]/10 if price else supply[index-4]/10
    var at=clampi(value0+ticks,0,100 if price else 16)
    var moves=at-value0
    var gain=0
    var limits
    if price:
        c[index]=at*10
        gain=stamp.recipe[index]*moves
        limits=price_limits(stamp,index)
    else:
        supply[index-4]=at*10
        gain=stamp.price[index-4]*moves
        limits=supply_limits(stamp,index-4)
    var result=certificate(s,c,supply)
    var unit=at*(.1 if price else 1.)
    var inside=unit>=(limits.x-.0001) and unit<=(limits.y+.0001)
    # At a break point either basis may be returned. Prefer the original
    # blend if possible to show exactly where a new recipe is necessary.
    if inside:
        var x=EMPTY.duplicate()
        for k in 2:
            var j=stamp.basis[k]
            if j<4:x[j]=dot(stamp.inverse[k],supply)/stamp.inverse[2]
        result.recipe=x
    return {"before":value0,"at":at,"moves":moves,"limits":limits,"inside":inside,
        "predict":stamp.upper+gain,"exact":result.upper,"blend":result.recipe}
static func good_marks(cellar):
    var mask=0
    for k in cellar.size():
        if pay(k,cellar[k])==solve(k).upper:mask|=1<<k
    return mask
