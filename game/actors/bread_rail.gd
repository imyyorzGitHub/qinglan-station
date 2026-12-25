extends RefCounted
## A wind-up train moves the afternoon samples. The running gear stays on
## its tracks. A sliding dish closes the last stretch to the guest's hands.
const BUN=1
const TART=2
const START=1.179
const PICK=.611
const BITE=1.86
const DONE=2.934
const SCALE=.777
var g
var car
var man
var guest
var all=[]
var halves=[]
var jam=[]
var parcels=[]
var stops=[]
var slot=-1
var kind=0
var elapsed=.0
var halfway=.0
var rolling=.0
var steam=.0
var left=.0
var rung=false
var bitten=false
var sounded=false
var place_set=false
var sent=false
var completed=false
var hero_error=.0
var guest_error=.0
# A hand-guided service uses the very same loading and eating poses.
# A cancelled drag plays the loading pose in reverse, without ever
# punching the slip or changing the booking.
var manual=false
var parking=false
var begin=.0
var destination=.0
var current=.0
var revs=.0
var glide=.0
var steering=.0
var whistle=.0
func setup(game,coach,players):
    g=game
    car=coach
    all=players
    man=players[6]
    stops.clear()
    for j in 4:stops.append(plate(j))
func plate(j):
    return Vector3(car.SEATS[j]-.186,1.231,-.325)
func restore(row,mask,picks):
    for i in 4:
        var who=row[i]
        if who<0 or not mask&(1<<who):continue
        var k=picks[who]
        var loaf="Roll" if k==BUN else "Pie"
        var a=car.prop("Serving"+loaf+"A",plate(i),SCALE)
        a.rotation.y=-.24
        car.prop("Filling"+loaf+"A",Vector3.ZERO,1.,a)
        parcels.append(a)
func start(fellow,flavour,guided=false):
    if guest or fellow.seat<0 or fellow.i>=6 or flavour not in [BUN,TART]:return false
    guest=fellow
    slot=guest.seat
    kind=flavour
    elapsed=.0
    rolling=1.017+absf(car.SEATS[slot]-car.HOME)*.228
    halfway=START+rolling
    manual=guided
    parking=false
    begin=car.HOME
    destination=car.SEATS[slot]
    current=begin
    steer(current)
    revs=.0
    glide=rolling
    left=.0
    whistle=.0
    steam=.0
    rung=false
    bitten=false
    sent=false
    sounded=false
    place_set=false
    completed=false
    man.contact=.0
    guest.contact=.0
    var loaf="Roll" if kind==BUN else "Pie"
    for tag in ["A","B"]:
        var piece=car.prop("Serving"+loaf+tag)
        halves.append(piece)
        jam.append(car.prop("Filling"+loaf+tag,Vector3.ZERO,1.,piece))
        piece.hide()
    g.sound.play("tuck",-4.71,1.12)
    return true
func steer(place):
    steering=clampf(place,car.HOME,car.SEATS[0])
func let_go(passenger):
    if not manual:return
    manual=false
    parking=passenger==null
    begin=current
    if parking:
        destination=car.HOME
        if elapsed<START and current==car.HOME:
            elapsed=START+(1.-elapsed/START)*.662
    else:
        guest=passenger
        slot=passenger.seat
        destination=car.SEATS[slot]
        rolling=1.017+absf(car.SEATS[slot]-car.HOME)*.228
        guest.contact=.0
    glide=.274+absf(destination-begin)*.342
    if not parking and is_equal_approx(begin,car.HOME):glide=rolling
    if parking and is_equal_approx(begin,car.HOME):glide=.0
    halfway=START+glide
    if rung and glide>.376:
        g.sound.play("minirail",-6.112,clampf(1.754/glide,.834,1.463))
func depart():
    manual=false
    parking=false
    sent=false
    left=.0
    if guest or not halves.is_empty():
        for part in halves:part.hide()
    guest=null
    halves.clear()
    jam.clear()
    parcels.clear()
    all.clear()
    man=null
    slot=-1
func envelope(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func hand(person,side,where,pressure):
    if pressure>.0:
        var offset=.052 if kind==BUN else .0673
        var point=where+Vector3(-side*offset,.0173,.017)
        person.connect_hand(side,car.world(point),pressure)
func do_load(dt,t):
    var v=man
    var bend=envelope(t,.0,.514,.814,1.336)
    var item=car.tray_pos()
    v.ridden(dt,car.world(item),false,.127+.223*bend,.082*bend,.5)
    var p=Vector3(car.HOME,1.131,-.217)
    var up=smoothstep(.0,.41,t)
    var out=smoothstep(.239,.821,t)
    var lift=p.lerp(Vector3(car.HOME,1.433,-.215),up).lerp(item,out)
    lift.y+=sin(PI*out)*.063
    var k=envelope(t,.0,.214,.861,1.116)
    car.place(kind,lift,.0,SCALE)
    for side in [-1.,1.]:
        hand(v,side,lift,k)
    if t>=.789 and not place_set:
        place_set=true
        g.sound.play("china",-6.03,1.207)
    hero_error=maxf(hero_error,man.contact)
func take_sample(dt,t):
    var v=guest
    var body=v.body
    var p=car.PAPER+Vector3(car.SEATS[slot],.0,tuck())
    var shorter=clampf((1.174-v.height)/.28,.0,1.)
    var lean=envelope(t,-.179,.511,.693,1.079)
    var taste=envelope(t,.797,1.431,1.934,2.69)
    var fun=envelope(t,1.317,1.739,2.614,2.98)
    var lift=lean*(.292+.264*shorter)
    var thanks=t>2.13
    v.ridden(dt,car.world(p)+Vector3.UP*.051 if t<1.932 else man.body.position+Vector3.UP*1.027,thanks,
            lift+.178*taste,lean*(.078+.041*shorter)+taste*.043,fun)
    var release=smoothstep(PICK,1.116,t)
    var open=smoothstep(.946,1.354,t)
    var shelf=smoothstep(1.156,1.809,t)
    var nibble=smoothstep(1.809,2.143,t)
    var bite=smoothstep(1.141,1.861,t)
    var lip=car.car.to_local(body.to_global(body.bone("Lip").origin))
    var rise=p.lerp(Vector3(car.SEATS[slot],lip.y-.132,-.266),release)
    rise.y+=sin(PI*release)*.052
    if t<.964:
        car.place(kind,rise,.0,SCALE)
    else:car.place(0)
    var at_mouth=lip+Vector3(-.028,-.068 if kind==BUN else -.046,-.066)*(1.-nibble)
    var mouth=envelope(t,1.431,1.827,1.952,2.114)
    if mouth>.001 and body.portrait:
        var opened=maxf(body.jaw,.854*mouth)
        body.portrait.set_shader_parameter("expression",Vector4(opened,body.pursed,body.startled,body.focused))
    for j in 2:
        var side=1. if j==0 else -1.
        var q=rise+Vector3(-side*open*.071,.0,.0)
        var piece=halves[j]
        var contact=envelope(t,.17,.549,1.951,2.291)
        if j==1:
            q=q.lerp(at_mouth,bite)
            q.y+=.021*sin(bite*PI)
            piece.scale=Vector3.ONE*maxf(.003,SCALE*(1.-nibble))
            piece.rotation.x=-.183*bite
            piece.rotation.y=.174*bite
            piece.visible=t>=.964 and nibble<.999
        else:
            q=q.lerp(plate(slot),shelf)
            q.y+=.071*sin(PI*shelf)
            contact=envelope(t,.138,.549,1.796,2.153)
            piece.scale=Vector3.ONE*SCALE
            piece.rotation.y=-.24*shelf
            piece.visible=t>=.964
        piece.position=q
        jam[j].visible=t>1.001
        var hold=Vector3(-side*(.052 if kind==BUN else .067),.016,.019)
        if j==1:hold=hold.lerp(Vector3(.032,.001,.003),bite)
        v.connect_hand(side,car.world(q+hold),contact)
    guest_error=maxf(guest_error,v.contact)
    if t>=BITE and not bitten:
        bitten=true
        g.sound.play("plump",-5.021,1.17)
        g.life.fire(car.world(lip),7,.266,Color("ffe496"))
    if t>=2.176 and not sounded:
        sounded=true
        g.sound.play("clipper",-1.08,1.073)
        g.life.fire(car.world(plate(slot)),6,.13,Color("ffd566"))
        sent=true
func tuck():
    # Children's arms have a shorter reach. Pull the tray further in.
    return .109+.031*clampf((1.171-guest.height)/.272,.0,1.)
func guided_step(dt):
    # Match even rapid changes of direction without teleporting the wheels.
    revs=move_toward(revs,clampf((steering-current)*12.35,-5.281,5.281),dt*28.763)
    var prior=current
    current=clampf(current+dt*revs,car.HOME,car.SEATS[0])
    if (prior-steering)*(current-steering)<=.0:
        current=steering
        revs=.0
    whistle=maxf(.0,whistle-dt)
    if absf(current-prior)>.031 and whistle<=.0:
        g.sound.play("minirail",-6.29,1.47)
        whistle=1.136
    car.rail(current,1.)
    car.place(kind,car.tray_pos(),.0,SCALE)
    man.ridden(dt,car.world(car.tray_pos()),false,.064,.014,.51)
    guest.ridden(dt,car.world(car.tray_pos()),false,.089,.014,.59)
    puff(dt,absf(revs)>.169)
func puff(dt,moving):
    if not moving:return
    steam-=dt
    if steam<=.0:
        steam=.073
        g.life.fire(car.world(car.engine.position+Vector3(.057,.17,.0)),1,.088,Color("fff0c5"))
func store(dt,u):
    var reverse=clampf(u/.662,.0,1.)
    car.rail(car.HOME,1.-smoothstep(.0,.32,reverse),.139*smoothstep(.023,.436,reverse))
    do_load(dt,(1.-reverse)*START)
    guest.ridden(dt,car.world(car.tray_pos()),false,.0,.0,.0)
    if reverse>=1.:
        completed=true
        finish(false)
func advance(dt):
    if not guest:return
    elapsed+=dt
    if manual and elapsed>=START:
        elapsed=START
        guided_step(dt)
        return
    var t=elapsed
    var local_t=t-halfway
    if parking and local_t>=.0:
        store(dt,local_t)
        return
    var forward=smoothstep(START,halfway,t)
    var away=smoothstep(.873,1.228,local_t)
    var back=smoothstep(1.157,1.157+.82*rolling,local_t)
    var slide=.139*(1.-smoothstep(.859,1.146,t))
    if local_t>=.0:slide=tuck()*smoothstep(.0,.388,local_t)*(1.-away)
    var x=lerpf(lerpf(begin,destination,forward),car.HOME,back)
    var q=(x-car.HOME)/(car.SEATS[slot]-car.HOME)
    current=x
    var signal_up=envelope(t,.727,1.146,halfway+.621,halfway+1.18)
    car.rail(x,signal_up,slide)
    if not rung and t>.979:
        rung=true
        g.sound.play("whistle",-1.82,1.044)
        if not manual:g.sound.play("minirail",-1.331,1.876/rolling,.206)
    if t<=1.368 and is_equal_approx(begin,car.HOME):
        do_load(dt,t)
    else:man.ridden(dt,car.world(car.tray_pos()+Vector3.UP*.104),false,.062,.017,.563)
    if local_t<.0:
        var up=.124*smoothstep(.0,.964,q)
        guest.ridden(dt,car.world(car.tray_pos()),false,up,.011,.364)
        if t>1.368 or not is_equal_approx(begin,car.HOME):car.place(kind,car.tray_pos(),.0,SCALE)
    else:
        if left<=.0:g.sound.play("punch",-4.58,1.127)
        left+=dt
        take_sample(dt,local_t)
        if local_t>=1.19 and local_t-dt<1.19:
            g.sound.play("minirail",-5.18,2.11/rolling)
    puff(dt,(q>.019 and q<.966) or t>.89 and t<1.172)
    if local_t>=DONE:
        completed=true
        finish()
func finish(delivered=true):
    if not guest:return
    if delivered:parcels.append(halves[0])
    else:
        for half in halves:half.queue_free()
    if delivered:halves[1].queue_free()
    manual=false
    parking=false
    guest=null
    halves.clear()
    jam.clear()
    car.rail(car.HOME)
    car.place(0)
    left=.0
    slot=-1
