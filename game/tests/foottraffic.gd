extends "res://tests/oncoming.gd"
## Exercise the same routes without a camera nearby. No one walking
## an errand may need a player intervention to resume their way home.
var legs={}
var now=.0
var crowded=0
var rec={}
var minimum=9.
var hit=0
var edges=0
var spins=0
var stiff=0
var earliest=99.
var latest=.0
var rush=false
var snap=[]
var passed=0
const NEIGHBORS=["pu","su","gu","lan","lin","tao"]
func prepare():
    g.book.home=true
    g.book.phase=c.Book.WAIT
    g.book.sold=[]
    c.checkout=.0
    c.serving=false
    c.waiting=false
    alone(NEIGHBORS)
    g.hero.warp(g.land.at(-13.,-12.))
    c.resume()
    now=.0
    for k in NEIGHBORS:
        var a=c.people[k]
        var spot=c.WALKS[k][0]
        a.actor.position=g.land.at(spot.x,spot.y)
        a.actor.rotation.y=c.ORIENTATION[k]
        a.face=c.ORIENTATION[k]
        a.wait=fmod((1+NEIGHBORS.find(k))*3.31,5.)+.66
        a.target=Vector3.ZERO
        a.holding=0.
        a.aside.cancel()
        a.traffic.history=Vector3.INF
        a.traffic.turning=Vector3.ZERO
        legs[k]=0
    c.settle_mother()
func samples(frames):
    for i in frames:
        var before={}
        var path={}
        for k in NEIGHBORS:
            var n=c.people[k]
            before[k]=n.actor.position
            path[k]=n.pacing()
        c.tick(step,x.position)
        now+=step
        for j in NEIGHBORS.size():
            var k=NEIGHBORS[j]
            var a=c.people[k]
            if not a.actor.visible:continue
            if path[k] and not a.pacing():legs[k]+=1
            var velocity=flat(a.actor.position-before[k])/step
            if velocity.dot(a.traffic.along)<-.861:
                spins+=1
                if "detail" in flags:print("reversed ",k," ",now," ",before[k]," ",a.traffic.along," ",velocity," toward ",a.path[a.cursor] if a.pacing() else a.target)
            if "trace" in flags and k in ["pu","lin","su","gu"] and now>=5.6 and now<=8.1:
                print(snappedf(now,.01)," ",k," ",before[k]," ",velocity," goal ",a.path[a.cursor] if a.pacing() else a.target)
            if (velocity-a.traffic.along).length()>=step*19.+.01:stiff+=1
            var gap=flat(a.actor.position-before[k]).length()
            var rate=gap/step
            if rate>speed:
                speed=rate
                snap=[k,now,before[k],a.actor.position]
            if gap>.0001 and g.nav.navigable(before[k],.201) and not g.nav.navigable(a.actor.position,.201):
                edges+=1
                if edges<4:print("edge ",k," ",now," ",before[k]," ",a.actor.position)
            for r in range(j):
                var who=NEIGHBORS[r]
                var b=c.people[who]
                if not b.actor.visible or absf(a.actor.position.y-b.actor.position.y)>.86:continue
                var sep=distance(flat(before[k]-before[who]),flat(a.actor.position-b.actor.position))
                if sep<minimum:
                    minimum=sep
                    record=[k,who,now,a.actor.position,b.actor.position,a.pacing(),b.pacing(),a.line,b.line]
                if sep<.531:
                    hit+=1
                    var id=k+"-"+who
                    if not rec.has(id) or sep<rec[id][0]:rec[id]=[sep,now,a.actor.position,b.actor.position,a.pacing(),b.pacing()]
                total+=1
func report(label):
    print(label," ",minimum," hits ",hit," edges ",edges," steps ",total," high ",speed," ",snap," ",legs)
    print("Closest ",record," reversals ",spins," sudden ",stiff)
    spins=0
    stiff=0
    for k in rec:print("  ",k,"  ",rec[k])
    check(minimum>.525 and edges<1 and speed<3.11,label)
    rec.clear()
    minimum=9.
    speed=.0
    edges=0
    hit=0
    record=[]
func errands():
    prepare()
    samples(ceili((360 if "long" in flags else 120)/step))
    report("errands")
    for who in ["pu","su","gu","lan"]:check(legs[who]>=3,who+" still moving")
func counter(idle):
    prepare()
    var dx=ceili(idle/step)
    if dx>0:samples(dx)
    rec.clear()
    minimum=9.
    speed=.0
    edges=0
    hit=0
    g.book.tray=[1,0,1,0]
    g.book.phase=c.Book.PACKED
    c.invite("load" in flags)
    for j in 4:
        var p=c.people[c.in_line(j)]
        var at=p.actor.position if "load" in flags else p.target
        check(g.nav.navigable(at,.292),"waiting before shutters "+p.name)
    samples(ceili((.541 if rush else 6.5)/step))
    g.book.bake(3)
    g.book.set_out()
    c.next_in_line()
    var last=now
    for j in 4:
        var start1=now
        var due=now+9.
        while not c.can_serve() and now<due:samples(1)
        if not c.can_serve():
            print("Blocked at ",idle," customer ",j)
            for name1 in NEIGHBORS:
                var a=c.people[name1]
                print(name1," ",a.actor.position," ",a.pacing()," line ",a.line," ",a.path[a.cursor] if a.pacing() else a.target)
            check(false,"buyer overdue")
            break
        if j==0:earliest=minf(earliest,now-start1)
        else:latest=maxf(latest,now-start1)
        samples(ceili((.063 if rush else .87)/step))
        var customer=c.people[c.order_key()]
        g.book.record_sale(j)
        c.hand_off(customer)
    print("Sales in ",now-last," s")
    samples(ceili(9.19/step))
    report("queue %.1f"%idle)
func cross():
    var options=[["pu","su"],["lan","gu"],["pu","su","lan","gu"]]
    var middle=Vector3(-11.,.0,4.)
    for pair in options:
        prepare()
        alone(pair)
        for j in pair.size():
            var person=c.people[pair[j]]
            var arm=[Vector3.BACK,Vector3.FORWARD,Vector3.RIGHT,Vector3.LEFT][j]
            person.actor.position=ground(middle+arm*2.54)
            person.actor.rotation.y=atan2(-arm.x,-arm.z)
            person.wait=20.
            var to=ground(middle-arm*2.54)
            if not g.nav.clear_line(street(person.actor.position),street(to)):print("nonlinear ",pair[j])
            person.travel(g.land,g.nav,street(to),1.76)
            person.wait=20.
        samples(ceili(7.21/step))
        for k in pair:
            if c.people[k].pacing():print("stuck ",k," ",c.people[k].actor.position," ",c.people[k].target)
            check(not c.people[k].pacing(),k+" blocked")
        report("cross "+" ".join(pair))
func run():
    flags=OS.get_cmdline_user_args()
    for z in flags:
        if z.begins_with("fps="):step=1./float(z.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    x=g.hero.body
    f=g.film
    c=g.crowd
    c.stoop=null
    c.smith=null
    c.flowers=null
    c.painter=null
    rush="rush" in flags
    if "market" in flags:
        g.book.day=4
        g.book.home=true
        g.fairs.prepare()
    if "trade" not in flags:
        cross()
        errands()
        await process_frame
    if "cross" not in flags:
        var checks=[.0,9.76,18.,34.6,51.9]
        if "many" in flags:
            for i in 32:checks.append(fmod(6.19*i+1.45,74.))
        if "trace" in flags:checks=[.0,3.]
        for arg in flags:
            if arg.begins_with("at="):checks=[float(arg.substr(3))]
        for idle in checks:
            counter(idle)
            await process_frame
    g.sound.stop_all()
    print("first available ",earliest," longest wait ",latest)
    print("FOOTTRAFFIC ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
