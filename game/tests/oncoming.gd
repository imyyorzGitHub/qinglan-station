extends "res://tests/porch.gd"
## Run two continuous tracks over the real paths. Test not only the
## endpoints but also the closest approach inside each video frame.
var c
var best=12.
var record=[]
var total=0
var count=0
var danger=0
var fastest=.0
var drift=.0
var histogram=[]
var stalled=0

func flat(v:Vector3):
    return Vector3(v.x,.0,v.z)
func distance(before:Vector3,after:Vector3):
    var dir=after-before
    return (before+dir*clampf(-before.dot(dir)/maxf(.000001,dir.length_squared()),.0,1.)).length()
func ground(pt):
    return g.land.at(pt.x,pt.z)
func street(pt):
    return Vector2(pt.x,pt.z)
func alone(names):
    for k in c.people:
        var passer=c.people[k]
        var v=passer.actor
        v.visible=k in names
        v.paused="draw" not in flags
        passer.line=-1
        passer.wait=120.
        passer.greeting=.0
        passer.step=0
        passer.speed=.0
        passer.path.clear()
        passer.visiting=false
        passer.lead=.0
        passer.focus=Vector3.ZERO
        passer.cursor=0
        v.pose("",.09)
func passby(place,mid,dir,bias,moving,fast,reverse=false,locked=false,guide=false):
    var side=Vector3(dir.z,.0,-dir.x)
    var left=ground(mid-dir*4.75+side*bias)
    var right=ground(mid+dir*3.99+side*bias)
    var road=ground(mid)
    if not g.nav.navigable(road,.224) or not g.nav.navigable(left) or not g.nav.navigable(right) or not g.nav.clear_line(street(left),street(right)):return
    var who="pu" if not locked else "lin"
    alone([who])
    var passer=c.people[who]
    var person=passer.actor
    person.position=road
    person.rotation.y=atan2(-dir.x,-dir.z)
    passer.face=person.rotation.y
    passer.visiting=locked
    if moving:passer.travel(g.land,g.nav,street(left-side*bias),1.81)
    g.hero.warp(left,atan2(dir.x,dir.z))
    g.hero.halt=.0
    if guide:g.hero.go(right)
    var stick=Vector2.ZERO if guide else street(dir)
    var data=[place,int(1./step),bias,moving,fast,reverse,locked,guide]
    var coast=true
    var closest=12.
    var worst=[]
    var done=false
    var forward=true
    var speed=.0
    for frame in ceili(7.75/step):
        var initial=person.position
        var earlier=x.position
        g.hero.tick(step,stick,.0,fast,false,true,c)
        c.tick(step,x.position)
        var dist=distance(flat(initial-earlier),flat(person.position-x.position))
        var rate=flat(person.position-initial).length()/step
        speed=maxf(speed,rate)
        fastest=maxf(fastest,rate)
        if not g.nav.navigable(person.position,.2) and g.nav.navigable(initial,.2):
            coast=false
        if dist<closest:
            worst=[data,frame,x.position,person.position,rate,coast]
            closest=dist
        if "trace" in flags:print("t=%.3f  "%(frame*step),x.position,"  ",person.position,"  ",dist,"  ",rate," yaw ",person.rotation.y)
        total+=1
        var along=dir.dot(x.position-mid)
        if not locked:
            drift=maxf(drift,absf(side.dot(x.position-left)))
        if along>3.21:
            if not reverse:
                done=true
                break
            forward=false
            stick=-street(dir)
        if not forward and along<-3.21:
            done=true
            break
    if closest<best:
        best=closest
        record=worst
    if closest<.548 or not coast or not done:
        if danger<6 or "more" in flags:print("close ",closest," end ",done," peak ",speed," ",worst)
        danger+=1
    if not done:stalled+=1
    count+=1
    histogram.append(closest)
func run():
    flags=OS.get_cmdline_user_args()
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
    c=g.crowd
    f=g.film
    g.hero.spawned="draw" in flags
    c.resume()
    c.stoop=null
    c.smith=null
    c.flowers=null
    c.painter=null
    for hz in [10,15,30,60]:
        step=1./hz
        if "trace" in flags:
            if hz==15:passby("pier",Vector3(3.2,.0,25.8),Vector3.BACK,.0,true,true)
            continue
        for fast in [false,true]:
            for moving in [false,true]:
                for bias in [.0,.14,-.21,.45,-.715]:
                    passby("pier",Vector3(3.2,.0,25.8),Vector3.FORWARD,bias,moving,fast)
                    passby("pier",Vector3(3.2,.0,25.8),Vector3.BACK,bias,moving,fast,true)
                    passby("slope",Vector3(3.2,.0,14.),Vector3.BACK,bias,moving,fast)
                    passby("town",Vector3(-11.,.0,4.),Vector3.BACK,bias,moving,fast)
                    passby("hill",Vector3(16.,.0,18.29),Vector3.RIGHT,bias,moving,fast)
                    passby("mill",Vector3(-19.,.0,5.31),Vector3.RIGHT,bias,moving,fast)
        print("walk ",hz," Hz  ",count,"  ",total," min ",best," close ",danger," stalled ",stalled," peak ",fastest," drift ",drift)
        await process_frame
    outcome("incoming")
    if "trace" not in flags:
        best=12.
        danger=0
        count=0
        histogram.clear()
        for hz in [10,15,30,60]:
            step=1./hz
            for bias in [.0,.125,-.31,.441,-.513]:
                for guide in [false,true]:
                    passby("stoop",Vector3(3.2,.0,25.8),Vector3.FORWARD,bias,false,true,false,true,guide)
                    passby("bench",Vector3(3.2,.0,14.),Vector3.BACK,bias,false,true,false,true,guide)
                    passby("map",Vector3(-11.,.0,4.),Vector3.BACK,bias,false,false,false,true,guide)
        outcome("posts")
    g.sound.stop_all()
    print("ONCOMING ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
func outcome(label):
    histogram.sort()
    print(label," ",count," min ",best," p10 ",histogram[int(count*.1)]," p50 ",histogram[count>>1]," close ",danger," stalled ",stalled," peak ",fastest," drift ",drift," frames ",total)
    print("at ",record)
    check(danger==0 and best>.548 and fastest<3.82 and stalled==0,"residents")
