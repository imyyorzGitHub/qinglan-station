extends RefCounted
## A pickup or set-down is split exactly at first/last contact with
## the table. The two half strokes can also be chained during a walk.
const Plan=preload("res://systems/lamps.gd")
const Service=preload("res://actors/tea_service.gd")
const Arm=preload("res://actors/cradle.gd")
const PAD=Vector3(.022,-.054,.005)
const LOBBY=Vector2(.439,1.913)
const NOWHERE=-11
const RACK=-1
const LEFT=-1.584
const RIGHT=1.584
const BACK=-.497
const KERB=1.662
const TURN=Vector2(.136,1.622)
const BOW=Vector3(-.267,1.017,.301)
var g
var v
var task=""
var delay=.0
var age=.0
var hand=-1
var taking=-1
var origin=RACK
var dest=NOWHERE
var path=[]
var velocity=Vector2.ZERO
var face=.0
var speed=.0
var last=.0
var swing=Vector2.ZERO
var inertia=Vector2.ZERO
var rise=.0
var contact=0
var worst=.0
var err={}
var steps=.0
var goal=Vector2.ZERO

static func loc(p:Vector3):
    return Vector2(p.x,p.z)
static func coord(slot,index):
    return Service.shelf(index) if slot<0 else Service.at_pad(slot)
static func turn(slot):
    if slot<0:return .0
    if slot in [2,6]:return -2.146 if slot==2 else 2.566
    if slot<2:return -PI*.5
    if slot>6:return PI*.5
    return PI
static func stand(slot,index=0):
    if slot==2:return Vector2(LEFT,BACK)
    if slot==6:return Vector2(RIGHT,BACK)
    var angle=turn(slot)
    var offset=Vector3(.145,.0,-(.492 if slot<0 else .449 if slot not in [3,4,5] else .421))
    return loc(coord(slot,index)+Basis(Vector3.UP,angle)*offset)

static func clamp_point(p):
    var point=p.clamp(Vector2(LEFT,BACK),Vector2(RIGHT,2.603))
    if point.x<.102 and point.y>KERB:
        if point.y-KERB<.102-point.x:point.y=KERB
        else:point.x=.102
    return point

func setup(game):
    g=game
    v=g.hero.body
    task=""
    age=.0
    steps=.0
    hand=-1
    taking=-1
    dest=NOWHERE
    velocity=Vector2.ZERO
    path.clear()
    swing=Vector2.ZERO
    inertia=Vector2.ZERO
    worst=.0
    err.clear()
    face=v.rotation.y
    contact=0
    rise=.0
    speed=.0

func move(where,what="walk"):
    task=what
    age=.0
    var p=loc(v.position)
    var q=clamp_point(where)
    goal=q
    path.clear()
    if (p.y>KERB and q.x<.102) or (q.y>KERB and p.x<.102):
        path.append(TURN)
    path.append(q)

func occupied():
    return task in ["reach","place"]

func stop():
    path.clear()
    velocity=Vector2.ZERO
    task=""
    dest=NOWHERE
    age=.0

func fetch(index,slot,end=NOWHERE):
    if occupied() or hand>=0:return false
    taking=index
    origin=slot
    dest=end
    move(stand(origin,taking),"fetch")
    return true

func deliver(slot):
    dest=slot
    if hand>=0 and task!="reach":
        move(stand(slot,hand),"carry")

func walk(dt,stick,fast):
    var p=loc(v.position)
    var old=p
    if stick.length_squared()>.016 and not occupied() and task!="join":
        path.clear()
        task=""
        dest=NOWHERE
    if occupied():
        velocity=Vector2.ZERO
    elif not path.is_empty():
        var target=path[0]
        var diff=target-p
        var cap=3.381 if hand<0 else 2.877
        if path.size()==1:cap=minf(cap,sqrt(33.*diff.length()))
        var pace=move_toward(velocity.length(),cap,dt*18.6)
        velocity=diff.normalized()*pace
        p=p.move_toward(target,pace*dt)
        if p.distance_to(target)<.001:
            p=path.pop_front()
            if path.is_empty():
                if task in ["fetch","carry"]:
                    task="reach" if task=="fetch" else "place"
                    face=turn(origin if task=="reach" else dest)
                    contact=0
                    delay=minf(.192,absf(angle_difference(v.rotation.y,face))*.061)
                else:task="" if task!="join" else "present"
                age=.0
                velocity=Vector2.ZERO
    else:
        var cap=3.283 if fast else 2.53
        if hand>=0:cap*=.842
        velocity=velocity.move_toward(stick*cap,dt*16.63)
        var delta=velocity*dt
        var n=maxi(1,ceili(delta.length()/.073))
        for j in n:
            var qx=clamp_point(p+Vector2(delta.x/n,.0))
            if absf(qx.y-p.y)<.0001:p=qx
            var qz=clamp_point(p+Vector2(.0,delta.y/n))
            if absf(qz.x-p.x)<.0001:p=qz
    var dx=p-old
    if dx.length_squared()>.000001 and not occupied():face=atan2(dx.x,dx.y)
    if task in ["fetch","carry"] and path.size()==1:
        var d=p.distance_to(path[0])
        face=lerp_angle(face,turn(origin if task=="fetch" else dest),1.-smoothstep(.0,.344,d))
    speed=dx.length()/maxf(.0001,dt)
    v.position=Plan.xyz(p,.009)
    last=v.rotation.y
    var turn_rate=15.811 if occupied() else 10.37
    var max_angle=(5.76 if hand>=0 else 8.711)*dt
    v.rotation.y=wrapf(last+clampf(angle_difference(last,face)*(1.-exp(-dt*turn_rate)),-max_angle,max_angle),-PI,PI)
    var unit=angle_difference(last,v.rotation.y)/maxf(dt,.0001)
    var input=Vector2(clampf(unit,-4.,4.)*.042,(speed-v.gait_speed)*.038)
    # Two damped axes. Keep the pendulum stable even at 8 Hz.
    var cycles=maxi(1,ceili(dt/.012))
    for j in cycles:
        inertia+=((input-swing)*64.-inertia*6.56)*dt/cycles
        swing+=inertia*dt/cycles
    if g.prefs.reduced:swing*=.39
    return unit

func deck(slot,index):
    var at=coord(slot,index)
    var yaw=(1-index)*.167 if slot<0 else Service.aligned(slot)
    return Transform3D(Basis(Vector3.UP,yaw),at)

func held_pose(dt):
    var sway=smoothstep(.0,2.622,speed)
    var stride=sin(v.phase*TAU)
    var carry=BOW+Vector3(-.018*sway*stride,.012*cos(v.clock*2.4)+.023*stride*sway,.026*sway*stride)
    var at=v.transform*carry
    var rim=maxf(smoothstep(1.339,1.641,absf(at.x)),1.-smoothstep(-.589,-.252,at.z))
    if at.x<.016:rim=maxf(rim,smoothstep(1.504,1.875,at.z))
    rise=move_toward(rise,rim,dt*9.71)
    at.y+=.228*rise
    var lamp_basis=Basis(Vector3.UP,v.rotation.y-.044+.093*stride*sway)*Basis(Vector3.BACK,swing.x)*Basis(Vector3.RIGHT,swing.y+.041*stride*sway)
    return Transform3D(lamp_basis,at-lamp_basis*Service.HANDLE)

func meet(parked,moving,u):
    # Lift vertically out of the brass lip before coming forward. Two
    # turns that differ by 180 degrees hold the same transverse handle.
    var a=parked*Service.HANDLE
    var b=moving*Service.HANDLE
    var orient=moving.basis
    if parked.basis.x.dot(orient.x)<.0:orient=orient*Basis(Vector3.UP,PI)
    var amount=smoothstep(.063,1.,u)
    var twist=parked.basis.slerp(orient,amount)
    var grip=a.lerp(b,amount)
    grip.y=lerpf(a.y,b.y,u)+sin(u*PI)*.069
    return Transform3D(twist,grip-twist*Service.HANDLE)

func clasp(prop,power,index,which):
    if power<.001:return
    var lamp=prop.transform
    var handle=lamp*Service.HANDLE
    var twist=v.transform.basis.inverse()*lamp.basis
    if twist.x.x<.0:twist*=Basis(Vector3.UP,PI)
    var palm=twist*Basis(Vector3.BACK,PI)*Basis(Vector3.RIGHT,-.057)*Arm.RIGHT
    var ask=v.transform.affine_inverse()*handle-palm*PAD
    # Keep the shoulder moving with the step. Where its sway shortens
    # the arc, the hanging light follows the wrist without stretching.
    var start=v.bone("ArmR").origin
    var span=v.sk.get_bone_rest(v.index.ForeR).origin.length()+v.sk.get_bone_rest(v.index.HandR).origin.length()
    var delta=ask-start
    if hand>=0 and delta.length()>span-.001:
        var short=delta.limit_length(span-.001)-delta
        var shift=v.transform.basis*short
        var height=lamp.origin.y
        var minimum=.788 if absf(lamp.origin.x)>1.701 or lamp.origin.z<-.627 else .688 if lamp.origin.z>1.809 and lamp.origin.x<.027 else .0
        shift.y=maxf(shift.y,minf(.0,minimum-height))
        handle+=shift
        ask+=v.transform.basis.inverse()*shift
        prop.position+=shift
    Arm.solve(v,-1.,ask,palm,Vector3(-.784,-.917,-.377),power)
    v.fingers(-1.,"R",.126+.787*power,.026)
    if power>.998:
        var actual=v.transform*(v.bone("HandR")*PAD)
        var d=actual.distance_to(handle)
        worst=maxf(d,worst)
        if d>err.get(which,[.0])[0]:
            err[which]=[d,age,index,handle,actual,v.position,v.rotation.y]

func animate(dt,s,stick=Vector2.ZERO,fast=false,attention=Vector3.ZERO):
    age+=dt
    steps-=dt
    var turn_rate=walk(dt,stick,fast)
    var grip=1. if hand>=0 else .0
    var use=hand
    var label="walking"
    var pose=held_pose(dt)
    var result=""
    var slot=origin if task=="reach" else dest
    var bend=.0
    var focus=attention
    var t=age-delay
    if occupied():
        var touch=task=="reach"
        use=taking
        var local=deck(slot,use)
        var reach=smoothstep(.026,.318,t) if touch else 1.-smoothstep(.471,.793,t)
        var u=smoothstep(.302,.718,t) if touch else 1.-smoothstep(.021,.465,t)
        if touch:grip=smoothstep(.091,.294,t)
        else:grip=1.-smoothstep(.514,.732,t)
        bend=reach*(1.-smoothstep(.073,.938,u))
        pose=meet(local,pose,u)
        label=task+str(slot)
        if touch and t>=.237 and contact==0:
            contact=1
            g.sound.play("bail" if use!=1 else "bail2",-.4,1.018-.091*use)
        if touch and t>=.314 and contact<2:
            contact=2
            hand=use
            s.wicks[use]=.0
            result="lift"
            if origin>=0:g.sound.play("switch",-3.1,.826)
        elif not touch and t>=.465 and contact==0:
            contact=1
            hand=-1
            s.wicks[use]=1. if slot>=0 else .0
            result="set"
            g.sound.play("shaker",-.9,.897+.044*use)
            if slot>=0:
                g.sound.play("spark",-1.,1.128-.148*use,.048)
                g.sound.play("hello",-5.6,.949+.059*use,.329)
        if touch and t>.734:
            task=""
            if dest!=NOWHERE:deliver(dest)
        elif not touch and t>.788:
            task=""
            dest=NOWHERE
    if use>=0:
        s.lamps[use].transform=pose
        focus=pose*(Vector3.UP*.236)
    if not occupied() and velocity.length_squared()>.01:
        var where=v.position+v.transform.basis.z*2.271+Vector3.UP*1.05
        focus=where.lerp(focus,.146) if use>=0 else where
    v.target=v.get_parent().to_global(focus) if focus!=Vector3.ZERO else Vector3.ZERO
    v.tea_lean=bend*(.424 if slot in [2,6] else .183)
    v.tea_reach=bend*(.195 if slot in [2,6] else .079)
    v.hat_angle=-.144-.143*grip-.049*bend
    v.tick(dt,speed,.0,false,turn_rate)
    if use>=0:clasp(s.lamps[use],grip,use,label)
    if v.step_side!=0 and steps<.0 and speed>.35:
        g.sound.play("walk"+str(1+((g.sound.foot+1)%4)),-3.,.945+v.step_side*.049)
        g.sound.foot+=1
        steps=.153
    return result
