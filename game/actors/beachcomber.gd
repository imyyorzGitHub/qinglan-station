extends RefCounted
## The token is reserved once, immediately. A separate physical copy
## stays on the sand until the girl's fingertips have reached it. A menu
## or a jump can then take over without a second reward or a stuck pose.
const Cradle=preload("res://actors/cradle.gd")
const SPAN=.783
const CONTACT=.331
const RELEASE=.491
const FINGERS=Vector3(.016,-.078,.011)
var active=false
var age=.0
var approach=.0
var touching=false
var stride=Vector3.ZERO
var start=Vector3.ZERO
var spot=Vector3.ZERO
var from_yaw=.0
var to_yaw=.0
var token:Node3D
var initial=Transform3D.IDENTITY
var error=.0
var hits=0
var minimum=1.
var turn=0.
var palm_local=Vector3.ZERO

func clear(g):
    if not active:return
    active=false
    g.hero.plant_step=Vector3.INF
    g.hero.body.stoop_grade=.0
    if g.hero.body.gesture=="shore":g.hero.body.gesture=""
    if is_instance_valid(token):token.queue_free()
    token=null
func staging(g,base,d,fall):
    # A knee can meet a ridge between the shoes and the shell. Probe
    # that triangle before committing to a stance, on both sides of the
    # seam where the sand meets the promontory.
    var front=d.rotated(Vector3.UP,.386)
    var right=Vector3(-front.z,.0,front.x)
    var highest=.0
    var uneven=.0
    for z in [-.084,.0,.148,.209,.264,.341]:
        var expected=fall*(z/.407)
        for x in [-.083,.073,.117,.161]:
            var p=base+front*z+right*x
            var error=g.land.floor_y(p.x,p.z)-base.y-expected
            if x>.0 and z>.0:highest=maxf(highest,error)
            uneven=maxf(uneven,absf(error))
    return maxf(.0,highest-.009)*8.24+maxf(.0,uneven-.043)*3.719+maxf(.0,absf(fall)-.058)*3.748

func stand(g,where):
    var start_at=g.hero.body.position
    var diff=where-start_at
    diff.y=.0
    if diff.length_squared()<.0036:diff=g.hero.body.basis.z
    var axis=diff.normalized()
    var best=INF
    var here=start_at
    for j in 28:
        var yaw=(1. if j%2 else -1.)*float((j+1)/2)*PI/14.
        var d=axis.rotated(Vector3.UP,yaw)
        var attempt=where-d*.407
        var end=g.land.at(attempt.x,attempt.z)
        var fall=where.y-end.y
        if not g.nav.navigable(end,.241) or absf(fall)>.137:continue
        if not g.nav.navigable(start_at.lerp(end,.5),.229):continue
        var length=end.distance_to(start_at)
        var score=.093*length+.076*absf(yaw)+maxf(.0,length-1.035)*.572
        if score>=best:continue
        var gradient=staging(g,end,d,fall)
        score+=gradient+maxf(gradient-.293,.0)*4.039
        if score>=best:continue
        best=score
        here=end
        if j==0 and best<.068:break
    return here

func begin(g,index):
    clear(g)
    var h=g.hero
    var girl=h.body
    var idol=g.yard.shells[index]
    spot=g.yard.places[index]
    initial=idol.transform
    token=idol.duplicate(0)
    g.town.add_child(token)
    token.visible=true
    start=girl.position
    stride=stand(g,spot)
    girl.stoop_grade=clampf(spot.y-stride.y,-.142,.077)
    var axis=spot-stride
    from_yaw=girl.rotation.y
    to_yaw=atan2(axis.x,axis.z)+.386
    turn=wrapf(to_yaw-from_yaw,-PI,PI)
    var length=stride.distance_to(start)
    approach=clampf((length-.108)/2.95,.0,.577)
    approach=maxf(approach,absf(turn)*.079-.045)
    age=-approach
    active=true
    touching=false
    error=.0
    hits=0
    minimum=1.
    h.hold_still(approach+SPAN*.693)
    g.quest.cool=approach+SPAN*.857
    g.sound.play("coin",-5.,1.28,approach+SPAN*.493)
    g.reward("陶贝  +1")
    h.focus=spot

func prepare(g,dt):
    if not active:return
    var h=g.hero
    var girl=h.body
    var was=age
    age+=dt
    var t=age/SPAN
    if t>=1. or g.mode!="field" or not h.grounded or (t>.729 and girl.gesture not in ["shore",""]):
        clear(g)
        return
    if was<=.0 and age>.0:
        girl.pose("shore",SPAN)
        girl.gest_time=age-dt
    if t<.63:
        h.focus=spot+Vector3.UP*.091
        var step=smoothstep(-approach,.084,age)
        var heading=smoothstep(-approach,.213,age)
        var point=start.lerp(stride,step)
        h.plant_step=g.land.at(point.x,point.z)
        girl.rotation.y=from_yaw+turn*heading
func balance(girl,t):
    if not girl.desired_load or not is_instance_valid(girl.carry):return
    var k=smoothstep(-.051,.304,t)*(1.-smoothstep(.56,.91,t))
    if k<.001:return
    var left=girl.bone("ArmL").origin
    var tray=girl.vessel=="Pan"
    var center=left+Vector3(.258 if tray else .208,-.117,-.094)
    var pos=girl.item_spot
    pos.position=pos.position.lerp(center,k)
    pos.basis=pos.basis.slerp(Basis(Vector3.UP,-.317),k)
    var palm=Cradle.LEFT
    var where=pos.position+Vector3(-.044,-.004 if tray else -.041,.0)
    var pad=Vector3(-.022,-.046,.009)
    Cradle.solve(girl,1.,where-palm*pad,palm,Vector3(.637,-.731,-.321),k)
func press(g):
    if not active or age<.0:return
    var girl=g.hero.body
    var t=age/SPAN
    balance(girl,t)
    var grip=smoothstep(.022,CONTACT,t)*(1.-smoothstep(.73,.971,t))
    var lift=smoothstep(RELEASE,.763,t)
    var seat=girl.to_local(initial.origin)
    var pad=seat+Vector3(.0,.057,.0)
    var palm=Basis.from_euler(Vector3(-.409,.214,-.147)).slerp(Basis.from_euler(Vector3(-1.311,.612,-.164)),lift)
    var pocket=Vector3(-.276,.849,.173)
    var target=pad.lerp(pocket,lift)
    target.y+=.071*(1.-smoothstep(.169,CONTACT,t))
    target.z+=.063*sin(lift*PI)
    var pole=Vector3(-.526,-.313,-.749)
    girl.fingers(-1.,"R",.216*grip,.573*grip)
    Cradle.solve(girl,-1.,target-palm*FINGERS,palm,pole,grip)
    var contact=girl.bone("HandR")*FINGERS
    palm_local=contact
    var d=contact.distance_to(pad)
    minimum=minf(d,minimum)
    if t>=CONTACT-.001 and t<=RELEASE+.001:
        hits+=1
        error=maxf(error,d)
    if not touching and t>=CONTACT:
        touching=true
        g.life.fire(initial.origin+Vector3.UP*.046,6,.304,Color("ffe9a3"))
    if not touching:return
    var base=initial.basis.orthonormalized()
    var draw=smoothstep(CONTACT,.563,t)
    var anchor=girl.to_global(contact+Vector3(.0,-.057,.0))
    var angle=girl.basis*Basis.from_euler(Vector3(.983,.0,-.574))
    var p=initial.origin.lerp(anchor,draw)
    var away=smoothstep(.677,.984,t)
    p=p.lerp(girl.to_global(Vector3(-.211,.771,-.057)),away)
    token.position=p
    var size=initial.basis.get_scale().x*lerpf(1.,.747,lift)*(1.-away)
    token.visible=size>.053
    token.basis=base.slerp(angle,draw).scaled(Vector3.ONE*maxf(.031,size))
