extends RefCounted
## A second life for yesterday's post. The windmill on the station letterbox
## is the rider's own one. Turn it to find the colours still missing. A moth
## rests on a ticket only while its own addressee is actually holding it.
const Pin=preload("res://actors/morning_star.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const BLANK=Vector3.ZERO
const UP=Vector3.UP
const TURN=.837
const CENTRE=Vector3(1.411,1.731,.463)
var g
var root:Node3D
var rotor
var envelope:Node3D
var start=Vector3.ZERO
var guests=[]
var fold=[]
var shown=false
var out=false
var spinning=false
var mask=0
var complete=false
var elapsed=.0
var impulse=.0
var drag=Vector2.ZERO
var look=Basis.IDENTITY

class Butterfly:
    extends "res://actors/folded_letter.gd"
    var progress=.0
    var delay=.0
    var rest=.0
    var touched=false
    var nearest=.0
    var glance=.0
    var dock=Vector3.ZERO
    var shoulder=Vector3.ZERO

func build(t):
    if not t.b.vanes or t.replay:return
    g=t.g
    shown=true
    complete=t.b.vanes==Sheet.ALL
    mask=Sheet.ALL if complete else Sheet.ALL&~t.b.vanes
    elapsed=.0
    spinning=false
    out=false
    impulse=.0
    root=Node3D.new()
    root.name="ReturnLetters"
    t.car.root.add_child(root)
    var theta=t.track.angle(t.track.stations[1])
    look=Basis(UP,PI+theta)
    var axis=Basis(UP,theta+TURN)
    var axle=t.car.windmill(CENTRE)
    var origin=axle-axis*(Pin.BEAD+Basis(UP,Pin.YAW).z*.116)
    root.global_transform=Transform3D(axis,origin)
    rotor=Pin.new()
    rotor.setup(g,root)
    rotor.centre.scale=Vector3.ONE*.927
    envelope=t.car.prop("WindPost",Pin.CLIP,.85,root)
    envelope.rotation.y=Pin.YAW
    start=envelope.to_global(Vector3(.0,-.0914,.134))
    for i in 6:
        guests.append(t.people[i])
        if (mask&(1<<i))==0:
            fold.append(null)
            continue
        var m=Butterfly.new()
        fold.append(m)
        m.make(t.car.kit,root,i)

func stow():
    if root:root.hide()
    fold.clear()
    guests.clear()
    spinning=false
    shown=false
    out=false
    rotor=null
    envelope=null
    root=null
    g=null

func centre():
    return g.lens.cam.unproject_position(rotor.hub.global_position)

func held(i):
    var passenger=guests[i]
    if passenger.lent or not passenger.selected or not passenger.ticket or passenger.reach<.782:return null
    var note=passenger.slips[passenger.ticket-1]
    return note if note.visible else null

func catch_wind(t):
    if not shown or t.exchange.active() or t.busy() or t.drag!=-1:return
    out=not out
    elapsed=.0
    rotor.blow()
    impulse=.91
    if not out:
        t.say(6,"回来啦，藏好翅膀。",1.897)
    elif complete:
        t.say(6,"六种颜色都齐啦。今天大家一起飞吧！",3.937)
    else:
        t.say(6,"哪片还白着，纸蝶就去找谁。",3.639)
    g.sound.play("fold",-6.123,1.281)
    g.sound.play("flutter",-6.331,1.16 if out else .972,.184)
    for i in 6:
        if not fold[i]:continue
        var m=fold[i]
        m.delay=.061*i if out else .044*(5-i)
        if m.progress>.0 and m.progress<1.:m.delay=.0
        m.glance=.0
        m.touched=false

func begin(t,id,p):
    if not shown or t.exchange.active():return false
    catch_wind(t)
    spinning=true
    t.drag=id
    drag=p-centre()
    return true

func sweep(p):
    # Count angular travel about the spindle. Lift the right side for one
    # direction and pull it down to reverse. Ignore jitter near the hub.
    var v=p-centre()
    if minf(v.length(),drag.length())>14. and maxf(v.length(),drag.length())<159.:
        var a=drag.angle_to(v)
        if absf(a)>.001 and absf(a)<2.43:
            impulse=clampf(impulse+2.36*a,-5.41,5.41)
    drag=v

func attend():
    if not shown:return
    for i in 6:
        var m=fold[i]
        if not m or m.glance<=.0 or not m.trunk.visible:continue
        if guests[i].attention==BLANK:guests[i].attention=m.trunk.global_position

func step(dt):
    if not shown:return
    elapsed+=dt
    rotor.step(dt,.0)
    var force=clampf(impulse,-.61,.61) if g.prefs.reduced else impulse
    rotor.turn=wrapf(rotor.turn-force*dt*2.548,-PI,PI)
    rotor.centre.rotation.z=rotor.turn
    impulse*=exp(-dt*2.193)
    var quiet=g.prefs.reduced
    for i in 6:
        var m=fold[i]
        if not m:continue
        if m.delay>.0:
            m.delay=maxf(.0,m.delay-dt)
        else:
            var length=.853+.19*i if out else .713+.167*i
            m.progress=move_toward(m.progress,1. if out else .0,dt/length)
            if quiet:m.progress=1. if out else .0
        m.trunk.visible=m.progress>.0
        if m.trunk.visible:visit(i,m,dt,quiet)

func visit(i,m,dt,quiet):
    var actor=guests[i]
    var note=held(i)
    var u=m.progress
    var perched=out and u>=1. and note!=null
    var q=Pin.PAPER.quintic(.02,.989,u)
    var span=sin(q*PI)
    var tick=rotor.tick
    var beat=tick*4.41+i*1.683
    var lift=.017*cos(beat*1.38)+.012*sin(beat*.93) if not quiet else .0
    # Keep the approach along the slot, below the line of faces. Tilt up
    # beside the right shoulder, leaving both hands free to pass a slip.
    # The platform is a row in perspective. Leave the same amount of
    # negative space beside the bun and the captain's hat at either end.
    var target=actor.mark+UP*(actor.height*1.103+lift)
    var side=.359-.048*(i-2.5)+.015*sin(beat*.76)
    target+=look*Vector3(side,.045,.317)
    m.shoulder=target
    if note!=null:
        m.dock=note.to_global(Vector3(.004,.078,.011))
    var dock_rate=2.291 if perched else 3.632
    m.rest=move_toward(m.rest,1. if perched else .0,dt*dock_rate)
    if quiet:m.rest=1. if perched else .0
    var t=smoothstep(.0,1.,m.rest)
    var rest=target.lerp(m.dock,t)
    rest.y+=.132*sin(t*PI)
    var p=start.lerp(rest,q)
    var arc=-.289*sin(PI*q)+.078*sin(3.*PI*q+i*.531)
    var climb=.0 if quiet else span
    var lean=sin(q*TAU+.57*i)
    p+=look*Vector3(.042*lean*climb,climb*arc,.714*climb)
    var arriving=u>=1. and out
    m.glance=maxf(.0,m.glance-dt)
    if arriving and not m.touched:
        m.touched=true
        m.glance=.797
    if t>=1. and m.nearest<1.:m.glance=.733
    m.nearest=t
    var gliding=smoothstep(.0,.647,span)
    var flurry=sin(m.rest*PI)
    var energy=maxf(1.-t,flurry)
    var dip=m.flutter(dt,tick,quiet,energy,gliding)
    var bank=.062 if quiet else .174*sin(beat*.7)+.081
    if not quiet:bank+=clampf(-.782*span*(1. if out else -1.)+.127*lean*flurry,-.98,.98)
    var tilt=Basis(UP,(.014 if quiet else .183*sin(beat*.571))*(1.-t))
    var roll=Basis(Vector3.BACK,bank*(1.-.681*t))
    var head=Basis(Vector3.RIGHT,dip)
    var size=(1.37-.477*t+.243*gliding)*smoothstep(.0,.179,u)
    m.fly(p,look*tilt*roll*head,size)
