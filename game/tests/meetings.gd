extends "res://tests/foottraffic.gd"
## Passing is tested both with and without the optional exchange.
## Neighbours take exactly the same steps in the two runs.
const Cap=preload("res://actors/hat_tip.gd")
const PAIRS=[["pu","su"],["gu","lan"],["lan","pu"],["gu","su"],["su","lan"],["pu","gu"]]
var centre=Vector3(-11.,.0,4.)
var clock=0.
var touch=0
var worst=.0
var angle=.0
var prev={}
var arms=.0
var session=0

func road(pair,vector=Vector3.BACK,bias=.0):
    c.between.reset()
    prepare()
    alone(pair)
    var here=ground(centre)
    g.hero.warp(ground(here+Vector3(6.66,.0,.0)))
    c.now=.0
    for j in pair.size():
        var k=pair[j]
        var passenger=c.people[k]
        var a=passenger.actor
        a.paused=false
        a.scale=Vector3.ONE*c.SIZE[k]
        a.position=ground(centre+vector*2.58+vector.cross(Vector3.UP)*bias)
        a.rotation.y=atan2(-vector.x,-vector.z)
        passenger.face=a.rotation.y
        passenger.travel(g.land,g.nav,street(centre-vector*2.58+vector.cross(Vector3.UP)*bias),1.45+float(k=="pu")*.33)
        passenger.wait=12.
        passenger.traffic.history=Vector3.INF
        passenger.target=passenger.path[-1]
        a.gesture=""
        a.target=Vector3.ZERO
        a.talk=false
        a.terrain=g.nav
        a.head_x=.0
        a.head_y=.0
        a.gait_speed=.0
        a.phase=.36*float(j)
        for i in 46:a.tick(.043,.0)
        vector=-vector
    clock=.0
    prev={}

func fingers(k,a,m):
    var post=k=="pu"
    if not post and k!="lan":return
    var id="L" if post else "R"
    var hand=a.bone("Hand"+id)
    if k in prev:
        var speed=prev[k].distance_to(hand.origin)/step
        arms=maxf(arms,speed)
    prev[k]=hand.origin
    if not m or m.salute=="" or m.phase<.314 or m.phase>.644:return
    var elbow=a.bone("Fore"+id).origin
    var joint=rad_to_deg((hand.origin-elbow).angle_to(hand.basis*a.sk.get_bone_rest(a.index["Hand"+id]).origin))
    var visor=a.bone("Hat")*(Cap.FELT if post else Cap.VISOR)
    var tip=a.bone("IndexTip"+id)*(Cap.PAD if post else Cap.TIP)
    var thumb=a.bone("ThumbTip"+id)*Cap.THUMB
    var gap=visor.distance_to((tip+thumb)*.5 if post else tip)
    worst=maxf(worst,gap)
    angle=maxf(angle,joint)
    touch+=1

func show_pair(pair,dx):
    var a=c.where(pair[0])
    var b=c.where(pair[1])
    var point=a.position.lerp(b.position,.5)+Vector3.UP*(1.026+(.121 if "gu" in pair else .0))
    var delta=b.position-a.position
    var side=-1. if "other" in flags else 1.
    var lens=Vector3(side,.042,.315).normalized()*(2.686+.783*delta.length())
    g.lens.staging(point+lens,point,32.4,.0)
    g.town.kit.distance_models(point+lens,g.prefs.quality)
    g.town.read_signs(point+lens,point,.0)
    c.draw_crowd(g.lens)
    g.contacts.tick(g)
    g.ui.hide()
    await process_frame
    await RenderingServer.frame_post_draw
    var target=ProjectSettings.globalize_path("res://../build/"+prefix+"-"+pair[0]+pair[1]+str(dx)+".png")
    root.get_texture().get_image().save_png(target)

func pass_them(pair,vector,bias,enabled=true,film=false):
    road(pair,vector,bias)
    if not enabled:c.between.scan=20.
    var j=0
    var begin={}
    var first={}
    var nods={}
    var grins={}
    var stamp=.0
    var duel=.0
    var trace=[]
    for i in ceili(5.93/step):
        clock+=step
        c.tick(step,ground(centre),null,true)
        var together=0
        for k in pair:
            var a=c.where(k)
            trace.append(a.position)
            var m=c.between.looks.get(k)
            fingers(k,a,m)
            if not m:continue
            if m.seen and not k in begin:begin[k]=clock
            if m.salute!="" and k not in first:first[k]=clock
            if m.nod>.124:nods[k]=clock
            if m.smile>.304:grins[k]=clock
            if m.attention>.49:together+=1
            check(a.meeting==null,"transient pose")
            check(not a.talk and not a.gesture,"free hands")
        if together==2:duel+=step
        if enabled and film and clock>stamp and stamp<2.17:
            stamp=clock+.169
            if DisplayServer.get_name()!="headless":await show_pair(pair,j)
            j+=1
    if enabled:
        check(c.between.count==1,"paired "+str([pair,vector,bias,c.between.count]))
        check(begin.size()==2 and absf(begin.values()[1]-begin.values()[0])>.073,"call and response "+str([pair,begin]))
        check(nods.size()+first.size()==2 and grins.size()==2,"expression "+str([pair,first,nods,grins]))
        check(duel>.18 and duel<2.52,"shared look "+str([pair,duel]))
        session+=1
    check(c.between.looks.is_empty(),"resumed")
    for k in pair:check(not c.people[k].pacing(),"arrival")
    return trace

func interference():
    var pair=PAIRS[0]
    for stop in ["back","duel","sale","wait","walk","stroll","vanish","pose","hello","basket","first"]:
        road(pair)
        var p=c.people.pu
        if stop=="back":
            p.actor.rotation.y=.0
            p.path.clear()
            p.face=.0
        if stop=="duel":c.anchored=true
        if stop=="sale":c.serving=true
        if stop=="wait":c.waiting=true
        if stop=="stroll":p.strolling=true
        if stop=="vanish":p.actor.hide()
        if stop=="pose":p.actor.pose("listen",1.76)
        if stop=="hello":p.actor.talk=true
        if stop=="basket":p.actor.desired_load=true
        if stop=="first":g.hero.warp(g.land.at(-10.21,5.65))
        for i in 6:
            c.tick(.022,ground(centre),null,stop!="walk")
        check(c.between.count==0,"guard "+stop)
        p.actor.talk=false
        p.actor.desired_load=false
        p.strolling=false
    for stop in ["call","pan","end","close","sale"]:
        road(pair)
        for i in 18:c.tick(.03,ground(centre),null,true)
        check(c.between.looks.size()==2,"recognition before "+stop)
        if stop=="call":
            g.hero.moving_to=true
        if stop=="sale":c.serving=true
        if stop=="close":g.hero.warp(g.land.at(-10.21,5.65))
        c.tick(.03,ground(centre)+(Vector3.LEFT*31. if stop=="pan" else Vector3.ZERO),null,stop!="end","say_pu" if stop=="call" else "")
        g.hero.moving_to=false
        check(c.between.looks.is_empty(),"player first "+stop)
    road(pair)
    var a=c.people.pu
    var b=c.people.su
    var found=false
    var dir=Vector3(.0,.0,4.23)
    for i in range(-15,16):
        for j in range(16):
            var on=ground(Vector3(i+.066,.0,float(j)-3.))
            var off=ground(on+dir)
            if not g.nav.navigable(on) or not g.nav.navigable(off) or absf(on.y-off.y)>.822:continue
            if g.nav.inside(on.x,on.z+.5*dir.z,.04):
                a.actor.position=on
                b.actor.position=off
                a.actor.rotation.y=.0
                b.actor.rotation.y=PI
                a.traffic.along=dir*.38
                b.traffic.along=-dir*.38
                found=true
                check(not c.between.recognise(c,a,b),"walls")
                break
        if found:break
    check(found,"crossed wall")

func interruptions():
    var peak=.0
    var tries=0
    var record1=[]
    for pair in PAIRS.slice(0,2):
        var who="pu" if pair[0]=="pu" else "lan"
        var name1="HandL" if who=="pu" else "HandR"
        var child_angle=PI*.319
        for j in 8:
            road(pair)
            var v=c.where(who)
            var start=false
            for i in ceili(3./step):
                c.tick(step,ground(centre),null,true)
                if who not in c.between.looks:continue
                var m=c.between.looks[who]
                if m.salute!="" and m.phase>.079+.104*j:
                    start=true
                    break
            check(start,"had begun "+who+str(j))
            var hand=v.bone(name1).origin
            var where=v.position+v.basis.z.rotated(Vector3.UP,child_angle)*2.41
            var guest=j%2==1
            if guest:g.hero.warp(ground(where))
            for i in ceili(1.92/step):
                c.tick(step,ground(centre),null,guest)
                var offset=v.bone(name1).origin
                var rate=hand.distance_to(offset)/step
                if rate>peak:
                    record1=[who,step,j,i,v.gesture]
                    peak=rate
                hand=offset
                if i==0:check(c.between.looks.is_empty(),"no waiting")
            check(c.between.lowering.is_empty(),"free again")
            tries+=1
    print("Passing interruption ",tries," peak ",peak," at ",record1)
    check(peak<7.704,"interrupted hand speed "+str([peak,record1]))

func naturally(second):
    c.between.reset()
    prepare()
    c.people.lan.actor.visible=second
    g.book.home=second
    g.hero.warp(g.land.at(-3.131,1.63))
    var first=c.between.count
    var ids={}
    for id in NEIGHBORS:
        var actor=c.people[id]
        actor.wait=fmod(c.people.keys().find(id)*3.31,5.)+.66
        actor.actor.paused="real" not in flags
        actor.actor.gesture=""
    if "town" in flags:g.hero.warp(g.land.at(-4.81,-1.17))
    if "hill" in flags:g.hero.warp(g.land.at(9.61,4.19))
    if "pier" in flags:g.hero.warp(g.land.at(3.74,20.39))
    if "road" in flags:g.hero.warp(g.land.at(-7.02,-1.693))
    for i in 1950:
        c.tick(.077,g.hero.body.position,null,true)
        if c.between.count>first:
            first=c.between.count
            var k=c.between.looks.keys()[0]
            var team=k+"-"+c.between.looks[k].friend
            ids[team]=ids.get(team,0)+1
            if "report" in flags:print("Join ",i*.077," ",team," at ",c.where(k).position)
    print("Town ",second," ",first," in 150 s ",ids)
    check(first>0,"not a posed encounter")
    check(first<21,"nobody waves forever")

func run():
    flags=OS.get_cmdline_user_args()
    for z in flags:
        if z.begins_with("fps="):step=1./float(z.substr(4))
        if z.begins_with("prefix="):prefix=z.substr(7)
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
    if "water" in flags:
        g.book.water=true
        g.book.gates=[0,2,0]
        g.sync()
        g.town.green.irrigate(1.)
    if "props" not in flags:
        c.flowers=null
        c.painter=null
    g.book.delivered=true
    g.hands.hidden=true
    g.fade=.0
    for pair in PAIRS:
        if "street" in flags:break
        if "quick" in flags and not pair in PAIRS.slice(0,2):continue
        if "only" in flags and pair[0]+pair[1] not in flags:continue
        var pattern=[.0,.453,-.517] if "both" in flags else [.0]
        for lane in pattern:
            var quiet=await pass_them(pair,Vector3.BACK,lane,false)
            var hello=await pass_them(pair,Vector3.BACK,lane,true,"pictures" in flags and lane==.0)
            check(quiet==hello,"same steps")
    print("Meetings ",session," max wrist ",angle," hat ",worst," counts ",touch," peak ",arms)
    if session:
        check(touch>=6 and worst<.0013,"touch visor")
        check(angle<43.1,"wrist")
        check(arms<7.461,"arm speed")
        interference()
        if "interrupt" in flags:interruptions()
    naturally(false)
    naturally(true)
    g.sound.stop_all()
    print("MEETINGS ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
