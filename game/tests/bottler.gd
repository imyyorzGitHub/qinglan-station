extends SceneTree
## Cross-check the price certificate against the physical measuring stops.
## The invoice has two units of precision. The gap needs three.
const B=preload("res://systems/bottler.gd")
const Book=preload("res://systems/bakery.gd")
const ANSWERS=[
    [[60,20,0,0],3400,Vector2i(200,300)],[[60,20,0,0],3400,Vector2i(200,300)],
    [[40,0,0,20],3500,Vector2i(250,250)],[[60,0,0,10],3750,Vector2i(250,250)],
    [[0,0,30,40],3900,Vector2i(225,300)],[[0,0,30,40],3960,Vector2i(215,320)],
    [[0,80,70,0],4060,Vector2i(210,340)]]
var calls=0
var bad=0
var best=0
var samples=0
func check(truth,reason):
    calls+=1
    if truth:return
    if bad<5:printerr("FAIL ",reason)
    bad+=1
func weigh(s,cert,q):
    samples+=1
    var gap=B.gap(cert,q)
    var z=B.pay(s,q)
    check(gap.short==10*(cert.upper-z) and z<=cert.upper,q)
    if z>best:best=z
func vary(s,cert):
    for j in cert.columns:
        var c=cert.rates.duplicate()
        var rhs=cert.supply
        var offset=c[j]/10 if j<4 else rhs[j-4]/10
        for step_by in range(-offset-1,(102 if j<4 else 18)-offset):
            var trial=B.what_if(cert,j,step_by)
            if j<4:c[j]=trial.at*10
            else:rhs[j-4]=trial.at*10
            var oracle=B.certificate(s,c,rhs)
            check(oracle.supply==rhs and oracle.upper==trial.exact,"best recalculated")
            var cost=B.cost(trial.blend)
            var total=0
            for n in 4:total+=c[n]*trial.blend[n]
            check(cost.x<=rhs.x and cost.y<=rhs.y and trial.blend.min()>=0 and total==trial.exact*10,"valid blend")
            check((trial.predict==trial.exact)==trial.inside,[s,j,step_by,trial])
            check(trial.at==offset+trial.moves,"change of scale")
            if j<4:check(trial.predict<=trial.exact,"old feasible quantities")
            else:check(trial.predict>=trial.exact,"old covering prices")
func pier():
    var b=Book.new()
    b.introduced=true
    b.delivered=true
    b.water=true
    b.milled=true
    b.gates=[0,2,0]
    for j in 3:
        b.shake(j)
        b.gather(2*j)
        b.gather(2*j+1)
    for n in [0,0,1,1]:b.add(n)
    b.pack()
    b.bake(2)
    b.set_out()
    while b.phase==b.OPEN:
        for j in b.remaining_slots():
            if b.tray[j]==b.order():
                b.sell(j)
                break
    b.mend()
    b.rang=true
    b.home=true
    return b
func reload(b):
    return Book.new().restore(JSON.parse_string(JSON.stringify(b.save_data())))
func _initialize():
    var rng=RandomNumberGenerator.new()
    rng.seed=81477
    var b=pier()
    check(reload(b),"first day")
    var old=b.save_data()
    for k in ["cellar","wing"]:old.erase(k)
    check(Book.new().restore(old),"old saves")
    check(B.turn_in(b,1,[60,20,0,0])==-1,"skip")
    check(B.turn_in(b,0,B.EMPTY)==-1,"empty")
    check(B.turn_in(b,0,[0,0,0,1])==-1,"closed")
    for j in 7:
        var cert=B.solve(j)
        if cert.is_empty():
            printerr("FAIL no price certificate ",j)
            quit(1)
            return
        vary(j,cert)
        var expected=ANSWERS[j]
        check(cert.recipe==expected[0] and cert.price==expected[2] and cert.upper==expected[1],expected)
        best=0
        samples=0
        for a in range(0,81,5):
            for lemon in range(0,81-a,5):
                for honey in range(0,B.STOCK[j][1]*10+1-a,5):
                    for n in range(0,41 if j>0 else 1,5):
                        var q=[a,lemon,honey,n]
                        var fits=a+lemon+2*n<=80 and a+honey+n<=B.STOCK[j][1]*10
                        check(B.possible(j,q)==fits,q)
                        if fits:weigh(j,cert,q)
        check(best==cert.upper,"reachable")
        for n in 1053:
            var q=[0,0,0,0]
            for t in 9:
                var which=rng.randi_range(0,B.number(j)-1)
                q[which]=rng.randi_range(0,B.maximum(j,q,which))
            check(B.possible(j,q),q)
            weigh(j,cert,q)
        var rate=B.price_limits(cert,2)
        var r0=B.supply_limits(cert,0)
        var r1=B.supply_limits(cert,1)
        print("Boat ",j+1," checked ",samples," fills · ",cert.recipe," ceiling ",best," rates ",cert.price," D ",rate," single tanks ",r0," ",r1)
        for i in B.number(j):
            var r=B.price_limits(cert,i)
            var c=B.PRICES[j][i]*.1
            check(r.x<=c+.00001 and r.y>=c-.00001,"current price")
        if j==3:
            check(absf(rate.y-2.5)<.001,"last low honey price")
            check(r0.distance_to(Vector2(7,14))<.001 and r1.distance_to(Vector2(4,8))<.001,"supply limits")
        if j==5:
            var rp=B.price_limits(cert,1)
            check(absf(rp.y-2.15)<.001 and absf(rate.y-3.5)<.001,"separate changes")
        check(B.turn_in(b,j,[1,0,0,0])>=0 and reload(b),"one pour")
        check(B.turn_in(b,j,cert.recipe)>=0,"adjust")
        check(b.tender==B.paid(b.cellar) and reload(b),"receipt")
        var before=b.tender
        check(B.turn_in(b,j,cert.recipe)==0 and B.turn_in(b,j,[0,0,1,0])==0 and before==b.tender,"duplicates")
    check(B.good_marks(b.cellar)==127 and b.tender==25,"finished")
    check(b.wing==1,"received canopy")
    var fake=b.save_data()
    fake.cellar.pop_back()
    fake.tender=B.paid(fake.cellar)
    check(not b.restore(fake),"no early canopy")
    check(b.dawn() and reload(b),"parasol")
    var data=b.save_data()
    data.tender+=1
    check(not b.restore(data),"extra coin")
    for row in [null,[],[2,1],[2,2,2,"1"],[0,0,.1,1],[0,0,0,1],[0,-1,0,0],[INF,0,0,0]]:
        var q=b.save_data()
        q.cellar[0]=row
        check(not b.restore(q),"reject")
    check(B.amount(28)=="2.8" and B.total(3600)=="36" and B.value(3955)=="3.955","units")
    print("Bottler ",calls," checks ",bad," failures")
    quit(int(bad!=0))
