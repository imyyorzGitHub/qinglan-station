extends "res://tests/porcelain.gd"
## Walk eight rigs around the cutaway and photograph seat and cup
## contact. Sample a real carry, a salutation and one unhurried sip.
const Visitor=preload("res://actors/tea_guest.gd")
var closest=99.
var pair=[]
var order=[3,4,2,5,6,1,0,7]
var frames=0
var seen={}
var family=Vector3(.0,2.697,5.78)

func group():
    h.body.reparent(room.root,false)
    h.body.show()
    h.body.carry_object()
    for i in 8:
        if i==0:room.omit(g.sands.kid)
        elif i!=7:room.omit(g.crowd.where(Plan.WHO[i]))
        var n=Visitor.new()
        n.build(g,room,i)
        people.append(n)
    var turn=[.0,.211]
    for i in order:
        var who=0 if i<4 else 1
        people[i].come(turn[who] if i!=7 else 4.)
        turn[who]+=1.173
    room.service.arrange([1,4,7])
    room.service.trolley.hide()

func watch():
    for a in 8:
        var first=people[a]
        if not first.v.visible:continue
        for j in range(a+1,8):
            var last=people[j]
            if not last.v.visible:continue
            var d=first.v.position.distance_to(last.v.position)
            if d<closest:
                closest=d
                pair=[a,j,first.v.position,last.v.position,first.now]
        check(first.v.position.is_finite(),"rig location")

func capture(topic,v=Vector3.INF,at=Vector3.ZERO,ang=44.):
    if topic in seen or DisplayServer.get_name()=="headless":return
    seen[topic]=true
    if v==Vector3.INF:
        v=family
        at=Vector3(.0,1.19,.272)
        ang=47.
    await lens(topic,v,at,ang)

func individual(code,i,at_cup=false):
    var n=people[i]
    var aim=n.v.transform*n.v.bone("Lip").origin
    var centre=aim.lerp(n.s.cups[i].position,.436)
    var frame=Basis(Vector3.UP,n.normal)
    var eye=centre+frame*Vector3(-.623,.176,.576)
    if at_cup:
        centre=n.s.cups[i].position+Vector3.UP*.066
        eye=centre+frame*Vector3(-.586,.177,.497)
    await capture(code,eye,centre,43.)

func loop():
    for k in ceili(10./dt):
        frames+=1
        var timer=dt*k
        var done=true
        for n in people:
            n.tick(dt,Vector3(.21,1.368,1.65),family)
            if not n.sat():done=false
            if n.i==4 and n.state=="chair":
                if n.t>.158:await capture("grasp",Vector3(1.891,1.629,-.34),Vector3(.741,.948,-1.971),43.)
                if n.t>.374:await capture("chair",Vector3(-.191,1.369,-.113),Vector3(.618,1.042,-1.961),46.)
                if n.t>.736:await capture("sidle",Vector3(1.3,1.511,-.192),Vector3(.57,1.076,-1.641),47.)
                if n.t>.969:await capture("down",Vector3(-.091,1.76,-.38),Vector3(.57,.91,-1.81),51.)
        if k%5==0:room.light(dt*5.,Vector3.ONE*88.)
        if timer>.961:await capture("entrance")
        if timer>2.6:await capture("round")
        if timer>4.11:await capture("bustle")
        if timer>5.64:await capture("lobby")
        watch()
        if done:break
    for n in people:
        check(n.sat(),"sat "+str(n.i))
        n.salut()
    var worst=.0
    for k in ceili(6.6/dt):
        var timer=k*dt
        for n in people:
            n.tick(dt,Vector3(.21,1.368,1.61),family,smoothstep(4.376,5.218,timer))
            worst=maxf(worst,n.cup_error)
        if k%5==0:room.light(dt*5.,Vector3.ONE*88.)
        if timer>.111:await capture("stay")
        if timer>.453:
            for i in [0,1,2,4,7]:await individual("grip"+str(i),i,true)
        if timer>1.29:
            await capture("toast")
            for i in [0,4,7]:await individual("lift"+str(i),i)
        if timer>2.926:
            await capture("drink")
            for i in range(8):await individual("sip"+str(i),i)
        if timer>5.616:await capture("picture")
    for n in people:
        print(Plan.NAMES[n.i]," palm ",snappedf(n.cup_error,.0001)," ",n.where if n.cup_error>.003 else ""," lips ",snappedf(n.sip_error,.0001))
        check(n.sip_error<.009 and n.contact_t>2,"at lip")
    print("Nearest ",closest," m ",pair,". Hands ",worst," over ",frames," steps. ",checks," checks.")
    if "observe" not in flags:
        check(worst<.008,"handle in hand")
        check(closest>.491,"aisle separation")

func run():
    await prepare()
    group()
    await loop()
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(failures>0))
