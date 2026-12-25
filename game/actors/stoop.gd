extends RefCounted
## Ordinary work in the lane. The broom has a real resting place by
## the wall and one flexible joint where the woven fan meets the cane.
const Arm=preload("res://actors/cradle.gd")
const Litter=preload("res://actors/fallen.gd")
const YAW=.335
const SHOULDER=Vector3(-.154,1.137,.393)
const PEG=Vector3(-.597,.016,.059)
const BEATS=[1.063,1.222,1.13,1.367,1.107,1.193]
const HEAD=.304
const HANG=Vector3(.158,.962,-.125)
var g
var home
var cane:Node3D
var sheaf:Node3D
var root:Node3D
var leaves=Litter.new()
var working=false
var at_rest=true
var age=.0
var time=.0
var tucked=.0
var busy=.0
var interest=.0
var in_stroke=false
var weight=.0
var linger=.0
var cycle=0
var which=0
var count=0
var end_of_bristles=Vector3.ZERO
var first=Vector3.INF
var last=Vector3.INF
var flick=Vector2.ZERO
var bend=Vector2.ZERO
var touchpoint=Vector3.INF
var error=.0
var high=.0
var grips=0
var last_sound=-1.
var focus=Vector3.ZERO

func build(scene):
    g=scene
    var land=g.land
    var mark=g.Crowd.WALKS.lin[0]
    home=land.at(mark.x,mark.y)
    var kit=g.town.kit
    kit.read(preload("res://assets/props/broom.glb"))
    root=Node3D.new()
    root.name="ByTheStep"
    g.town.add_child(root)
    root.transform=Transform3D(Basis(Vector3.UP,YAW),home)
    cane=kit.make("Reedstaff",root,Vector3.ZERO,.0,1.,16.)
    sheaf=kit.make("Sundaystraw",root,Vector3.ZERO,.0,1.,16.)
    leaves.setup(g,root)
    reset()

func reset():
    rest()
    leaves.reset()
    count=0
    time=.0
    age=.0
    cycle=0
    which=0
    interest=.0
    first=Vector3.INF
    last=Vector3.INF
    error=.0
    grips=0
    high=.0
    last_sound=-1.

func rest():
    if working:
        var v=g.crowd.where("lin")
        v.tea_lean=.0
        v.tea_reach=.0
        v.smile_override=.0
    working=false
    interest=.0
    busy=.0
    tucked=.0
    weight=.0
    linger=.0
    in_stroke=false
    bend=Vector2.ZERO
    flick=Vector2.ZERO
    arrange(PEG,HANG.normalized(),.0,.0)
    at_rest=true

func eligible(p,far,engaged):
    if engaged or p.visiting or p.joining or p.strolling or p.pacing() or p.line>=0 or p.lead>.0 or p.holding>.0:return false
    var v=p.actor
    if is_instance_valid(v.carry) or v.position.distance_squared_to(home)>.016 or far>289.:return false
    if g.book.phase!=g.book.WAIT or g.crowd.serving or g.crowd.waiting:return false
    if g.rain.rain>.045 or g.hour>.647 or g.loft.active:return false
    return g.mode in ["field","photo","companion","garden","sit","cycle"]

func duty(p,dt,far,gap,engaged):
    if not eligible(p,far,engaged):
        if working:rest()
        return false
    var v=p.actor
    if not working:
        p.face=YAW
        v.rotation.y=lerp_angle(v.rotation.y,YAW,1.-exp(-dt*6.16))
        if absf(angle_difference(v.rotation.y,YAW))>.139:return false
        working=true
        at_rest=false
        v.pose("",.11)
        age=.0
        linger=.0
        first=Vector3.INF
        last=Vector3.INF
    v.rotation.y=YAW
    v.position=home
    p.greeting=3.62
    time+=dt
    tucked=minf(1.,tucked+dt*1.117)
    # Ask the body to rock onto the leading foot. If a visitor steps into
    # reach, she raises the head of the broom to let them through.
    var foot=root.to_local(g.hero.body.position)
    var coming=foot.z<1.032 and foot.z>-.568 and absf(foot.x-.232)<.887 and gap<1.463
    var close=coming or leaves.watch>.0 or leaves.state in ["watch","spring"]
    interest=move_toward(interest,1. if close else .0,dt*(4.24 if close else 1.681))
    busy=smoothstep(.218,.982,tucked)
    advance(dt,far)
    var gaze=g.crowd.eye("man")
    if leaves.kitten>0.:gaze=g.pets.cat.position+Vector3.UP*.388
    var passing=smoothstep(.269,.821,interest)
    var turn=.726*smoothstep(1.13,1.88,linger)
    var concern=maxf(passing,turn)
    focus=root.to_global(end_of_bristles+Vector3(.0,.427,.543)).lerp(gaze,concern)
    v.tea_lean=(.208+.043*weight-.071*concern)*busy
    v.tea_reach=.01*weight
    v.smile_override=smoothstep(.303,.731,interest)*(.367+.361*sin(time*2.739)) if leaves.watch>.0 else .0
    return true

func advance(dt,far):
    var period=BEATS[which]
    var old=age
    if tucked>=.999:
        if linger>.0:
            linger=maxf(.0,linger-dt)
        else:
            age+=dt*(1.-smoothstep(.16,.963,interest))
    if age>=period:
        age-=period
        old=-.031
        which=(which+1)%BEATS.size()
        period=BEATS[which]
        cycle+=1
        if cycle%3==0:linger=2.263 if cycle%6==0 else .864
    var t=age/period
    var u=smoothstep(.078,.549,t)
    var v=smoothstep(.596,.997,t)
    var stroke=u-v
    var press=smoothstep(.008,.153,t)*(1.-smoothstep(.391,.546,t))*(1.-interest)
    var reach=.034*cos(float(which)*4.69)
    weight=press*busy
    var raised=smoothstep(.0,.972,interest)
    var center=Vector3(.695+reach-.748*stroke,.0,.493+stroke*.163+.027*sin(stroke*PI))
    center.y=.014+.086*sin(PI*v)+.041*(1.-press)+.031*smoothstep(.0,.611,linger)
    center=center.lerp(Vector3(-.241,.065,.369),raised)
    var aim=SHOULDER+Vector3(.147*stroke,.026*(1.-press),.032*stroke+.021*sin(t*TAU))
    var axis=(aim.lerp(Vector3(-.075,1.181,.36),raised)-center).normalized()
    # Pass through the handle at the peg, with two slightly staggered hands.
    if busy<1.:
        var final=center+axis*(HEAD+.885)
        var swing=sin(PI*busy)
        var reach_back=PEG+HANG.normalized()*(HEAD+.885)
        var upper=reach_back.lerp(final,busy)
        upper.x-=.141*swing
        upper.z+=.198*swing
        axis=HANG.normalized().slerp(axis,busy)
        center=upper-axis*(HEAD+.885)
        center.y=maxf(.016,center.y)+.036*swing
    var omega=Vector2(1.,-.207)*(press*(.437+.563*sin(PI*stroke))*.041)
    # Damped flex. Small substeps bound the energy of the spring when a
    # software renderer delivers a long frame.
    var n=maxi(1,ceili(dt*104.))
    var h=dt/n
    for j in n:
        flick+=((omega-bend)*516.-flick*23.7)*h
        bend+=flick*h
    arrange(center,axis,press,busy)
    if old/period<.098 and t>=.098 and time-last_sound>.679:
        count+=1
        last_sound=time
        if far<109.:
            g.sound.play("broom"+str(1+(which*2+cycle/3)%3),-13.2-10.6*smoothstep(3.,98.,far),.964+.059*sin(cycle*4.08))
    in_stroke=weight>.283
    var now=root.to_global(end_of_bristles)
    first=last if last.is_finite() else now
    last=now

func arrange(center,axis,press,progress):
    var world=root.to_global(center)
    center.y+=g.land.floor_y(world.x,world.z)-home.y
    var head=center+axis*(HEAD-.017*press)
    var angle=-.207+progress*(.261-.966*axis.z)
    var width=Vector3(cos(angle),.0,-sin(angle))
    var bent=Vector3(bend.x,.0,bend.y)
    end_of_bristles=center+bent
    # The handle and apron of straw share a knot. Shearing the bristles
    # against the paving keeps the whole cut edge level even on a hard pull.
    var along=(head-end_of_bristles)/HEAD
    var flat=width.slide(axis).normalized()
    var pin=flat.cross(axis).normalized()
    sheaf.transform=Transform3D(Basis(width,along,pin),head)
    cane.transform=Transform3D(Basis(flat,axis,pin),head)
    touchpoint=root.to_global(end_of_bristles)

func direct(v):
    error=.0
    for j in 2:
        var s=-1. if j==0 else 1.
        var side="R" if j==0 else "L"
        var arm=smoothstep(.0,.216,tucked) if j==0 else smoothstep(.563,.986,tucked)
        if arm<.001:continue
        var reach=.885 if not j else .701
        var point=cane.to_global(Vector3.UP*reach)
        var handle=(v.global_basis.inverse()*cane.global_basis).orthonormalized()
        var y=handle.y
        var z=Vector3.FORWARD.slide(y).normalized()
        var grip=Basis(z.cross(y).normalized(),z,y)*Basis(Vector3.BACK,.139*s)
        var pad=Vector3(-s*.0223,-.0472,.0063)
        var target=v.to_local(point)-grip*pad
        Arm.solve(v,s,target,grip,Vector3(s*.76,-.927,-.61),arm)
        v.fingers(s,side,.942*arm,.07)
        if arm>.99999:
            grips+=1
            var delta=v.to_global(v.bone("Hand"+side)*pad).distance_to(point)
            error=maxf(error,delta)
            high=maxf(high,delta)
