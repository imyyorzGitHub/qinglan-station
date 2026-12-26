extends SceneTree
## Exhaust the integral vessels and sample fractional stops at every
## detent. Check both directions without relying on a solver's advice.
const Link=preload("res://systems/coupler.gd")
const Syrup=preload("res://systems/bottler.gd")
var c=Link.new()
var checks=0
var failed=0
var turned=0
var dry=0
var visited=0
var labels={}
var reachable=0
var seen=[]
func test(ok,what):
    checks+=1
    if ok:return
    if failed<7:printerr("FAIL ",what," order ",c.order," notch ",c.notch," loose ",c.loose," ",c.stock)
    failed+=1
func batch(q):
    visited+=1
    var s=c.order
    var invoice=Syrup.pay(s,q)
    c.notch=0
    for rank in c.count():
        c.notch=rank
        for mask in 4:
            if mask&1 and not c.accepts(0) or mask&2 and not c.accepts(1):continue
            c.loose=mask
            c.refresh(q)
            for side in 2:
                var to=c.move_to(side)
                var from=c.sides[1-side]
                var meets=true
                for k in from:
                    if c.stock[k]<from.count(k)*c.unit:meets=false
                test(meets==not to.is_empty(),"capacity")
                if not meets:
                    dry+=1
                    if dry%13==0:test(c.reason(side)!="","shortage")
                    continue
                turned+=1
                test(Syrup.possible(s,to) and to!=q,"changed")
                test(Syrup.pay(s,to)-invoice==c.gain(side),"price")
                if turned%17==0:
                    test(c.reason(side)=="","spare")
                    labels[c.caption(side)]=true
                var before=c.stock.duplicate()
                c.refresh(to)
                for k in 6:
                    var diff=c.sides[side].count(k)-from.count(k)
                    test(c.stock[k]-before[k]==c.unit*diff,"account "+str(k))
                test(c.move_to(1-side)==q,"opposite")
                c.refresh(q)

func link(s,q,notch,mask,side,amount,next):
    c.open(s,q)
    c.notch=notch
    c.loose=mask
    c.refresh(q)
    var sum1=Syrup.pay(s,q)
    var old=c.gain(side)
    for i in amount:
        q=c.move_to(side)
        if not q:
            test(false,"cannot continue")
            return
        c.refresh(q)
    test(q==next,"expected "+str(next))
    test(Syrup.pay(s,next)==sum1+amount*old,"net change")

func story():
    var old=[60,20,0,0]
    c.open(1,old)
    test(c.notch==1 and c.loose==0 and c.gain(1)==-50,"letter")
    c.open(2,old)
    test(c.notch==1 and c.loose==0 and c.gain(1)==50,"flower boat")
    link(2,old,1,0,1,2,[40,0,0,20])
    c.open(3,[40,0,0,20])
    test(c.notch==2 and c.loose==2 and c.gain(1)==250,"extra honey")
    link(3,[40,0,0,20],2,2,1,1,[60,0,0,10])
    link(3,[40,0,10,20],2,0,1,1,[60,0,0,10])
    link(4,[60,0,0,10],2,0,0,3,[0,0,30,40])
    c.open(5,[0,0,30,40])
    test(c.loose==0 and c.gain(1)==-70,"dearer nectar stays")
    c.open(6,[0,0,30,40])
    test(c.loose==0 and c.gain(1)==10,"combined prices")
    link(6,[0,0,30,40],3,0,1,4,[0,80,70,0])
    c.open(0,[0,0,0,0])
    c.dial(1,[0,0,0,0])
    test(c.notch==0 and c.loose==3,"no early syrup")
    c.toggle(1,[0,0,0,0])
    test(c.move_to(1).is_empty(),"no loose with disabled spoon")
    c.dial(-1,[0,0,0,0])
    test(c.move_to(1)==[10,0,0,0],"spare to first A")
    c.size_step([0,0,0,0])
    test(c.move_to(1)==[1,0,0,0],"smallest unit")

func run():
    var args=OS.get_cmdline_user_args()
    story()
    var rng=RandomNumberGenerator.new()
    rng.seed=758846
    for s in 7:
        c.open(s,Syrup.EMPTY)
        var limit=7 if s<3 else 8
        for n in (1 if not s else 5):
            for a in mini(9-2*n,limit-n):
                for b in (9-a-2*n):
                    for d in (limit-a-n):
                        batch([a*10,b*10,d*10,n*10])
        c.unit=1
        for z in (310 if "more" in args else 63):
            var q=Syrup.EMPTY.duplicate()
            var i=rng.randi_range(0,Syrup.number(s)-1)
            for j in Syrup.number(s):
                i=(i+1)%Syrup.number(s)
                q[i]=rng.randi_range(0,Syrup.maximum(s,q,i))
            batch(q)
    print("MATCH ",visited," recipes, ",turned," exchanges, ",dry," shortages, ",labels.size()," labels, ",checks," checks, ",failed," failures")
    quit(1 if failed else 0)
func _initialize():call_deferred("run")
