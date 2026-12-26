extends RefCounted
## People recognise each other even when Xiaoman is not between them.
## A shared look is opportunistic. It has no authority over the walkers'
## waypoints, dialogue, passing distance, or the order queue.
const WALKERS=["pu","su","gu","lan"]
const STEP=.085
const CLEARANCE=3.053
const RADIUS=5.56
var scan=.0
var looks={}
var lowering={}
var next={}
var clock=.0
var count=0

class Meeting:
    var friend=""
    var age=.0
    var delay=.0
    var duration=1.86
    var phase=.0
    var timing=.0
    var salute=""
    var style=""
    var eye=Vector3.ZERO
    var attention=.0
    var smile=.0
    var lean=.0
    var nod=.0
    var incline=.0
    var lift=.0
    var held=.0
    var seen=false
    var unwind=.0
    var turn=1.
    var leave=false
    var turns=0

    func set_up(who,other,wait,across,seconds,distance,number):
        friend=other
        turn=signf(across) if absf(across)>.06 else 1.
        turns=number
        delay=wait
        # Start when there is time to lower the arm before two sleeves
        # could brush. For a late recognition a nod is quicker.
        var spare=seconds-wait
        var bright=(number+int(wait>.0))%3
        if spare>1.15 and (who=="pu" or who=="lan") and (bright!=2 or distance>4.47):
            style="tip" if who=="pu" else "salute"
        duration=clampf(seconds+.266,1.21,2.13)
        timing=clampf(spare*.819,1.114,1.516)
        duration=maxf(duration,delay+.193+(timing if style!="" else .882))
        held=.077+.051*bright

    static func pulse(t,rise,top,over,end):
        return smoothstep(rise,top,t)*(1.-smoothstep(over,end,t))

    func advance(dt,c,p):
        age+=dt
        var friend_eye=c.eye(friend)
        var v=p.actor
        var relative=v.to_local(friend_eye)-Vector3.UP*1.34
        var lens=Vector2(relative.x,relative.z)
        var facing=lens.normalized().y
        # Never sweep around the back of the head when we have passed.
        if (facing<-.06 and age>.246) or lens.length_squared()<.404:leave=true
        if not leave:eye=friend_eye
        var t=age-delay
        var eager=smoothstep(-.042,.133,t)
        var horizon=1.-smoothstep(duration-.446,duration,age)
        var look=eager*horizon*(.582+.418*smoothstep(.122,.568,t))
        if leave:look=.0
        attention=lerpf(attention,look,1.-exp(-dt*19.))
        if attention>.48:seen=true
        var second=turns%3==1 or p.name=="su"
        smile=pulse(t,.086,.402,.583,duration-delay)*(.464 if second else .359)
        lift=.511*pulse(t,.019,.147,.198,.392)
        phase=clampf((t-.127)/timing,.0,1.)
        salute=style if phase>.0 and phase<1. else ""
        if style.is_empty():
            var deep=.233 if p.name=="gu" else .188
            var dip=pulse(t,.173,.352,.373+held,.666)
            var back=pulse(t,.66,.789,.826,1.063) if second else .0
            nod=-.083*lift+deep*(dip+.432*back)
            lean=.052*dip+.019*back
            incline=turn*(.088*pulse(t,.024,.322,.61,1.143)+.023*back)
        return age<duration

    # A change of destination or a passing child can cut the look short.
    # Turn back through the lift if the fingers have not reached the cap.
    func lower(dt):
        var fade=exp(-dt*15.9)
        smile*=fade
        lift*=fade
        attention=.0
        lean*=fade
        incline*=fade
        nod*=fade
        if salute!="":
            if unwind==.0:unwind=-1. if phase<.398 else 1.
            phase=clampf(phase+unwind*dt/minf(1.142,timing),.0,1.)
            if phase<=.0 or phase>=1.:salute=""
        return not salute.is_empty() or lift+smile+absf(nod)+absf(incline)>.009

func yield_to_child(c,who):
    if who in looks and c.people[who].actor.visible:lowering[who]=looks[who]
    looks.erase(who)

func greet_child(p):
    if not p.name in lowering:return
    var m=lowering[p.name]
    var a=p.actor
    # If the same hand is already at the visor just turn to Xiaoman.
    if m.salute!="" and a.gesture==m.salute:a.gest_time=a.gest_span*m.phase
    lowering.erase(p.name)

func pose_for(p):
    if p.actor.talk or p.actor.gesture!="" or p.actor.desired_load or p.actor.hold>.03:
        lowering.erase(p.name)
        return null
    if p.name in looks:return looks[p.name]
    return lowering.get(p.name)

func reset():
    looks.clear()
    lowering.clear()
    next.clear()
    clock=.0
    scan=.0
    count=0

func willing(c,p,hailed,camera):
    if p.name==hailed or not p.actor.visible or p.joining or p.strolling or p.visiting:return false
    if p.line>=0 or p.holding>.0 or p.lead>.0 or p.aside.active():return false
    var a=p.actor
    if a.talk or a.gesture!="" or a.desired_load or a.hold>.024 or a.seated:return false
    if a.position.distance_squared_to(camera)>391.:return false
    if a.position.distance_squared_to(c.hero.body.position)<CLEARANCE*CLEARANCE:return false
    if p.name=="lan" and (c.on_deck or not c.book.home):return false
    if p.name=="su" and c.flowers and c.flowers.age>=.0:return false
    return true

func recognise(c,p,q):
    var a=p.actor
    var b=q.actor
    var sight=b.position-a.position
    if absf(sight.y)>.934:return false
    sight.y=.0
    var sq=sight.length_squared()
    if sq<4.829 or sq>RADIUS*RADIUS:return false
    var gap=sqrt(sq)
    var dir=sight/gap
    var i=dir.dot(a.basis.z.normalized())
    var j=-dir.dot(b.basis.z.normalized())
    if i<.171 or j<.171:return false
    var approach=p.traffic.along-q.traffic.along
    var rate=approach.dot(dir)
    if rate<.731:return false
    var seconds=sight.dot(approach)/approach.length_squared()
    if seconds<.721 or seconds>3.344:return false
    if (sight-approach*seconds).length_squared()>9.644:return false
    if not c.nav.clear_line(Vector2(a.position.x,a.position.z),Vector2(b.position.x,b.position.z)):return false
    var lead=i+.116*sin(clock*1.617)>=j
    var wait=clampf(.046+.064*gap,.206,.364)
    var u=Meeting.new()
    var v=Meeting.new()
    count+=1
    u.set_up(p.name,q.name,.0 if lead else wait,dir.dot(a.basis.x),seconds,gap,count)
    v.set_up(q.name,p.name,wait if lead else .0,-dir.dot(b.basis.x),seconds,gap,count)
    looks[p.name]=u
    looks[q.name]=v
    next[p.name]=clock+7.576
    next[q.name]=clock+7.576
    return true

func tick(dt,c,hailed,point):
    clock+=dt
    if not lowering.is_empty():
        for k in lowering.keys():
            if not lowering[k].lower(dt):lowering.erase(k)
    if not c.walking or c.serving or c.anchored or c.waiting:
        if not looks.is_empty():
            for who in looks.keys():yield_to_child(c,who)
        return
    scan-=dt
    if scan<=.0:
        scan=STEP
        for i in WALKERS.size()-1:
            var who=WALKERS[i]
            if who in looks or clock<next.get(who,.0):continue
            var p=c.people[who]
            if not willing(c,p,hailed,point):continue
            for j in range(i+1,WALKERS.size()):
                var k=WALKERS[j]
                if k in looks or clock<next.get(k,.0):continue
                var q=c.people[k]
                if willing(c,q,hailed,point) and recognise(c,p,q):break
    if looks.is_empty():return
    for who in looks.keys():
        if who not in looks:continue
        var m=looks[who]
        var p=c.people[who]
        if not willing(c,p,hailed,point) or not willing(c,c.people[m.friend],hailed,point):
            yield_to_child(c,who)
            yield_to_child(c,m.friend)
        elif not m.advance(dt,c,p):looks.erase(who)
