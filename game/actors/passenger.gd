extends RefCounted
## One of the townspeople on the platform. The actual bodies cross the
## threshold on their own feet and sit down on the moving trailer.
const Slips=preload("res://systems/vouchers.gd")
const Arm=preload("res://actors/cradle.gd")
const MAN=6
const HEIGHT=.438
const STAND=1.793
const BOARD=4.492
const STN=1
var g
var car
var i=0
var key=""
var body
var person
var old={}
var height=1.
var ticket=0
var reach=.0
var selected=false
var slips=[]
var seat=-1
var speed=.0
var angle=.0
var mark=Vector3.ZERO
var old_yaw=.0
var sway=.0
var cool=.0
var pat=.0
var contact=.0
var platform_step=0
var invite=.0
var waved=.0
var lent=false
var lean_in=.0
var attention=Vector3.ZERO
func take(game,vehicle,who):
    g=game
    car=vehicle
    i=who
    key=Slips.KEYS[i] if i<MAN else "man"
    if i<MAN:
        person=g.crowd.people[key]
        body=person.actor
        old.strolling=person.strolling
        person.strolling=true
    else:body=g.hero.body
    height=body.scale.x
    old.position=body.transform
    old.platform=body.terrain
    old.head=body.hat_angle
    old.shown=body.visible
    old.idle=body.paused
    old.seated=body.seated
    old.face=body.smile_override
    old.look=body.target
    old.lean=body.tea_lean
    old.reach=body.tea_reach
    old.talk=body.talk
    old.pose=body.sit_blend
    body.terrain=null
    body.talk=false
    body.paused=false
    body.seated=false
    body.sit_blend=.0
    body.tea_lean=.0
    body.tea_reach=.0
    body.target=Vector3.ZERO
    body.smile_override=.17
    body.pose("",.02)
    for index in [1,2]:
        if i==MAN:break
        var ticket_obj=car.prop("SampleSlip"+str(index),Vector3.ZERO,1.,car.root)
        ticket_obj.hide()
        slips.append(ticket_obj)
    body.visible=i<MAN
    mark=car.windmill(spot())
    angle=PI
    body.position=mark
    body.rotation.y=PI+car.track.angle(car.track.stations[1])
    sway=1.86*float(i)+.474
func spot():
    var x=1.657-.903*i if i<MAN else -3.633
    var z=STAND+.067*cos(i*4.89) if i<MAN else 2.029
    return Vector3(x,.519,z)
func place(next,passing=false):
    if i==MAN:return
    # Once a coupon leaves, only the free-standing mesh should show.
    # Keep raised hands in place until the other coupon touches them.
    lent=not next and passing
    if next and ticket!=next:
        if not passing or not ticket:reach=.0
        ticket=next
        body.pose("listen",.613)
        cool=.68
    selected=next!=0
func connect_hand(side,point,power,angled=.0):
    if power<.0001:return
    var offset=Vector3(-.021*side,-.046,.014)
    var palm=Basis(Vector3.UP,side*angled)*(Arm.LEFT if side>.0 else Arm.RIGHT)
    Arm.solve(body,side,body.to_local(point)-palm*offset,palm,Vector3(side*.91,-.811,-.481),power)
    var suffix="L" if side>.0 else "R"
    body.fingers(side,suffix,.213+power*.313,.036)
    if power>.975:
        var tip=body.to_global(body.bone("Hand"+suffix)*offset)
        contact=maxf(contact,tip.distance_to(point))
func hold_card(dt,active=true):
    if i==MAN or ticket==0:return
    var up=selected and active
    reach=move_toward(reach,1. if up else .0,dt*(2.211 if up else 3.68))
    for n in 2:slips[n].visible=ticket==n+1 and not lent and reach>.009
    if reach<=.0:
        ticket=0
        lent=false
        return
    var note=slips[ticket-1]
    var k=smoothstep(.0,1.,reach)
    var rest=body.to_global(Vector3(.0,.964+.011*sin(sway)+.053*lean_in,.344+.053*lean_in))
    var basis=body.global_basis.orthonormalized()
    var where=rest+basis*Vector3(.034,.0,.41)*(1.-k)
    where.y-=.386*(1.-k)-.063*sin(PI*k)
    var lift=Basis(Vector3.RIGHT,.217)*Basis(Vector3.BACK,.026*sin(sway*.913)+.29*(1.-k))
    note.basis=basis*lift
    note.position=where
    note.scale=Vector3.ONE*(.628+.372*k)*(.91+.09*height)
    for sg in [-1.,1.]:
        var power=smoothstep(.149,.88,reach)
        connect_hand(sg,note.to_global(Vector3(sg*.088,-.018,-.016)),power,.04)
func attend(dt,focus,saying):
    if i==MAN:return
    sway+=dt
    cool=maxf(.0,cool-dt)
    var ready=reach if selected else .0
    pat=lerpf(pat,1. if focus else .0,1.-exp(-dt*6.77))
    body.position=mark+Vector3.UP*(.004*sin(sway)*pat)
    body.rotation.y=PI+car.track.angle(car.track.stations[STN])+.046*spot().x
    var eye=body.position+Vector3.UP*(1.323*height)
    var lens=g.lens.cam.position
    var point=lens if focus else eye+Vector3(.61*sin(sway),.24*sin(sway*.8),-2.77)
    if ready>.0 and cos(sway*.76)>.7 and not saying:
        point=body.to_global(Vector3(.0,.93,.422))
    if attention!=Vector3.ZERO:point=attention
    body.target=point
    body.smile_override=.163+.34*pat+.246*ready
    body.tea_lean=.072*pat+.052*ready+.072*lean_in
    body.talk=saying
    body.tick(dt,.0)
    hold_card(dt)
func set_place(row):
    seat=row.find(i) if i<MAN else 4
    selected=false
    body.visible=true
    body.target=Vector3.ZERO
    body.talk=false
    body.smile_override=.36
    body.tea_lean=.0
    var p=spot()
    body.position=car.windmill(p)
    old_yaw=body.rotation.y
    if seat<0:
        body.pose("wave",2.647)
func waypoint(t):
    # Step off the white line, cross the sill, slip between two stools
    # then turn and ease sideways into the seat. Keep one lane free for
    # Xiaoman until the passenger beside her is clear of the gangway.
    var p=spot()
    var initial=p
    if seat<0:
        p.z+=smoothstep(.0,1.02,t)*.839
        p.x-=.112*smoothstep(.1,1.24,t)
        return p
    var x=car.SEATS[seat]
    var gap=x+(.462 if i==MAN else -.423)
    var side=smoothstep(.12,1.53,t)
    p.x=lerpf(initial.x,gap,side)
    p.z=lerpf(initial.z,1.224,smoothstep(.0,.84,t))
    if i==MAN:p.z+=.278*sin(PI*side)
    p.z=lerpf(p.z,-.179,smoothstep(1.174,2.256,t))
    p.y=lerpf(initial.y,car.STEP,smoothstep(1.18,1.54,t))
    p.x=lerpf(p.x,x,smoothstep(2.031,2.687,t))
    p.z=lerpf(p.z,car.ROW,smoothstep(2.591,3.003,t))
    p.y=lerpf(p.y,car.SEAT_Y-HEIGHT*height,smoothstep(2.559,2.964,t))
    return p
func walk(dt,age):
    var delay=.934 if i==MAN else (.089*(3-seat) if seat>=0 else .0)
    var t=age-delay
    var p=waypoint(t)
    var to=car.windmill(p)
    var length=body.position.distance_to(to)
    speed=move_toward(speed,minf(2.71,length/maxf(.001,dt)),dt*14.2)
    var sample=waypoint(t+.141)-waypoint(t-.029)
    if seat<0 or t>1.813:sample=Vector3.FORWARD
    var heading=PI if sample.length_squared()<.001 else atan2(sample.x,sample.z)
    angle=lerp_angle(angle,heading,1.-exp(-dt*(6.9 if t<1.1 else 11.)))
    body.position=to
    body.rotation.y=angle+car.track.angle(car.track.stations[STN])
    var target=car.windmill(Vector3(p.x,.983,p.z-2.593))
    body.target=target if seat>=0 else car.world(Vector3(-1.7,1.84,.226))
    if t>=2.519 and seat>=0:body.seated=true
    var bias=1.-smoothstep(2.24,2.826,t)
    var turn=wrapf(body.rotation.y-old_yaw,-PI,PI)/maxf(.001,dt)
    body.tea_lean=smoothstep(2.32,2.59,t)*(1.-smoothstep(2.621,3.091,t))*.289
    body.tick(dt,speed*bias,.0,false,clampf(turn,-3.24,3.24))
    old_yaw=body.rotation.y
    hold_card(dt,false)
    if i==MAN and speed>.09 and body.step_side!=platform_step:
        platform_step=body.step_side
        g.sound.play("walk2" if platform_step>0 else "walk3",-5.78,1.156)
func ridden(dt,target,talking,lean=.0,shift=.0,pleasure=.0):
    if seat<0:
        body.tick(dt,.0)
        return
    sway+=dt
    body.seated=true
    body.sit_blend=1.
    var x=car.SEATS[seat]
    var pos=Vector3(x,car.SEAT_Y-HEIGHT*height,car.ROW)
    body.position=car.world(pos)
    body.rotation.y=car.car.rotation.y+PI
    if target!=Vector3.ZERO:body.target=target
    else:
        var base=Vector3(x+1.3*sin(sway*.753),1.71+.44*cos(sway*.71),-3.03)
        if sin(sway*.61)>.719:base=Vector3(car.x,1.361,-.574)
        body.target=car.world(base)
    body.talk=talking
    body.smile_override=.28+.09*sin(sway*.83)+.581*pleasure
    body.tea_lean=lean
    body.tea_reach=shift
    if i==MAN:body.hat_angle=-.13*lean
    body.tick(dt,.0)
func show_coupon(dt,k,present,nearby):
    if i==MAN or seat<0 or k==0:return
    invite=move_toward(invite,1. if present else .0,dt*(2.933 if present else 5.008))
    var note=slips[k-1]
    note.visible=invite>.024
    if not note.visible:return
    waved=lerpf(waved,1. if nearby else .0,1.-exp(-dt*9.41))
    var lift=smoothstep(.0,1.,invite)
    var up=.064*lift+.031*waved+.009*sin(sway*6.68)
    var z=-.176-.041*sin(PI*lift)
    note.position=car.world(Vector3(car.SEATS[seat]+.019*sin(sway),maxf(1.236,car.SEAT_Y+.387*height)+up,z))
    note.basis=body.global_basis.orthonormalized()*Basis(Vector3.RIGHT,.197)*Basis(Vector3.BACK,.077*sin(sway*3.78))
    note.scale=Vector3.ONE*(.19+.811*lift)
    for sg in [-1.,1.]:
        connect_hand(sg,note.to_global(Vector3(sg*.088,-.018,-.016)),smoothstep(.0,.946,invite),.04)
func leave():
    body.transform=old.position
    body.terrain=old.platform
    body.hat_angle=old.head
    body.visible=old.shown
    body.paused=old.idle
    body.seated=old.seated
    body.smile_override=old.face
    body.target=old.look
    body.tea_lean=old.lean
    body.tea_reach=old.reach
    body.talk=old.talk
    body.sit_blend=old.pose
    body.pose("",.017)
    if person:person.strolling=old.strolling
