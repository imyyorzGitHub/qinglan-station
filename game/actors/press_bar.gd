extends RefCounted
## The taster is a bottle from this order. The plates are pneumatic
## settings until the pawl drops. From then on, fill and cap it once.
const Press=preload("res://assets/props/pressure.glb")
const Paint=preload("res://actors/corsage.gd")
const POS=Vector3(1.199,.884,.676)
const DIR=-1.016
const HUB=Vector3(.213,.2118,-.02157)
const BAR=Vector3(.0909,.0,.14)
const HEEL=Vector3(.0,.0323,.0)
const MOULD=Vector3(.0,.225,.0)
const RAD=Vector3(.0,.2306,.0)
const KNUCKLES=[Vector3(-2.413,3.378,-.021),Vector3(-.679,3.378,-.021),Vector3(.986,3.378,-.021),Vector3(2.513,3.378,-.021),Vector3(-1.19,3.573,5.036)]
const DOWNSWING=1.227
const RELEASE=.863
var a
var g
var machine
var handle
var needle
var head
var flask
var cap
var skin
var glass
var left
var right
var thumb
var fingers=[]
var emblem
var bare
var on=false
var syrup=0
var clock=.0
var pinged=false
var released=false
var water=.0
var tension=.0
var grip=.0
var previous=.0
var last_start=-1.
func make_one(key,where,p=Vector3.ZERO):
    var prop=a.piece(key,where,p)
    if key in ["PumpPalm","BottlePalm","BottleThumb"] or key.begins_with("PumpKnuckle"):
        Paint.recolour(prop,skin)
    return prop
func setup(frame):
    if machine:return
    a=frame
    g=a.g
    skin=Paint.paint(2)
    if not a.kit.parts.has("FizzyBottle"):a.kit.read(Press)
    machine=make_one("PressDais",a.root,POS)
    machine.rotation.y=DIR
    handle=make_one("PumpArm",machine,HUB)
    needle=make_one("PressNeedle",machine,Vector3(.1468,.23833,.0594))
    head=make_one("PressStem",machine,Vector3(.0,.2816,.0))
    flask=make_one("FizzyBottle",a.root,POS+HEEL)
    glass=ShaderMaterial.new()
    glass.shader=a.Lenses
    glass.set_shader_parameter("factor",.18)
    glass.set_shader_parameter("bottle",true)
    glass.set_shader_parameter("seed",.764)
    for k in flask.get_children():
        if k is MeshInstance3D and k.name=="Glass":k.material_override=glass
    cap=make_one("CrownLid",flask,MOULD)
    bare=a.line(flask,"晴岚",Vector3(.0,.0627,.0452),.0168,"0c575a",true)
    left=make_one("BottlePalm",machine)
    right=make_one("PumpPalm",machine)
    thumb=make_one("BottleThumb",left,Vector3(-.07286,.01784,.04061))
    for j in 5:
        fingers.append(make_one("PumpKnuckle"+str(j),right,KNUCKLES[j]*.01))
    clear()
func clear():
    on=false
    if not machine:return
    flask.hide()
    machine.hide()
func label():
    var custom=g.book.emblem and g.seal.art.canvas
    if custom and not emblem:
        var printer=g.seal.art
        emblem=printer.square(flask,.044,Vector3(.0,.06237,.04584),printer.wrapping,false)
    bare.visible=not custom
    if emblem:emblem.visible=custom
func choose(frame,q):
    setup(frame)
    syrup=q.find(q.max())
    var pigment=Color(a.GLOW[syrup])
    var top=Color(a.HALO[syrup])
    glass.set_shader_parameter("concentrate",Vector3(pigment.r,pigment.g,pigment.b))
    glass.set_shader_parameter("light_top",Vector3(top.r,top.g,top.b))
    label()
    flask.transform=machine.transform*Transform3D(Basis.IDENTITY,HEEL)
    cap.hide()
    flask.show()
    clock=.0
    released=false
    pinged=false
    tension=.0
    previous=.0
    last_start=-1.
    water=.0
    grip=.0
func mount(frame,q):
    choose(frame,q)
    on=true
    machine.show()
    pose(.0,.0,.0)
    zoom(.0,true)
func colour(level,motion):
    glass.set_shader_parameter("clock",.0 if g.prefs.reduced else clock)
    glass.set_shader_parameter("motion",motion if not g.prefs.reduced else .0)
    glass.set_shader_parameter("level",level)
func zoom(t,instant=false):
    var p=.0 if g.prefs.reduced else smoothstep(.0,1.,t)
    var eye=Vector3(.041-.072*p,.217-.014*p,.699-.046*p)
    var target=Vector3(.111-.041*p,.179+.002*p,.041)
    a.shot(machine.transform*eye,machine.transform*target,37.833-2.613*p,instant)
func pose(dt,pressure,after):
    clock+=dt
    var forward=smoothstep(.0,1.,pressure)
    var free=smoothstep(.073,.823,after)
    var handoff=smoothstep(.369,.816,after)
    var down=forward*(1.-free)
    var squeeze=clampf(sin((.633+forward*.452)*PI),.0,1.)
    var now=clampf(pressure,.0,1.)
    handle.rotation.x=lerpf(-.708,.769,down)
    var twitch=.0 if g.prefs.reduced else .076*sin(34.*clock)*squeeze
    needle.rotation.z=2.18-4.37*(forward+sin(forward*PI)*.098)*(1.-free)+twitch
    # Three operations under one lever. Clamp the rim, let the liquid
    # rise, then crimp. The pressure head leaves the crown on its seat.
    var seat=smoothstep(.0,.117,now)
    var crown=smoothstep(.864,.983,now)
    var brake=1.-smoothstep(.073,.433,after)
    head.position.y=.289-(.0271*seat+.0068*crown)*brake
    var flow=smoothstep(.11,.896,now)
    water=flow
    var froth=sin(flow*PI)*.91+.333*flow*(1.-free)
    colour(flow*.846,.823*froth)
    if pressure>.079 and not pinged and clock-last_start>.437:
        pinged=true
        last_start=clock
        g.sound.play("glug",-5.7,1.263)
        g.sound.play("fizz",-9.72,.967,.167)
    if previous>.13 and pressure<.108:pinged=false
    if now>.921 and not released:
        g.sound.play("cog3",-4.,1.261)
        released=true
    if now<.749:released=false
    cap.visible=now>.91
    cap.position=MOULD+Vector3.UP*.0126*(1.-crown)
    if after>.124 and previous>=1. and not cap.has_meta("popped"):
        cap.set_meta("popped",true)
        if not g.prefs.reduced:g.life.fire(flask.to_global(RAD),13,.237,Color("fff8ad"))
    if now<.11 and cap.has_meta("popped"):cap.remove_meta("popped")
    previous=pressure
    var brace=smoothstep(.022,.549,clock)
    var curl=smoothstep(.012,.438,clock)
    var eat=smoothstep(.0,.261,pressure)
    brace=maxf(brace,eat)
    curl=maxf(curl,eat)
    var reach=smoothstep(.098,.519,clock)
    var coact=maxf(smoothstep(.212,.61,clock),eat)*(1.-handoff)
    var ext=1.-maxf(reach,eat)
    var floaty=0. if g.prefs.reduced else .00073*sin(3.23*clock)
    left.position=HEEL+Vector3(-.235*(1.-brace),.091+.035*sin(PI*brace)+floaty,.156*(1.-brace))
    left.rotation.y=-.213*(1.-brace)
    thumb.rotation.y=.561*(1.-curl)
    right.position=HUB+handle.basis*BAR+Vector3(.049*(1.-coact)+.133*handoff,.122*ext+.048*handoff+floaty,.162*ext+.231*handoff)
    right.rotation.x=.243-.481*down+.142*ext-.21*handoff
    right.rotation.z=.119*(1.-coact)
    for j in 5:
        var open=1.-smoothstep(.0,1.-j*.048,coact)
        var finger=fingers[j]
        finger.rotation.x=(.456 if j==4 else .751)*open+.024*squeeze
        finger.rotation.z=-.126*open if j==4 else (.129-.092*j)*open
    tension=down
    grip=coact
func unclip():
    if not machine:return
    on=false
    machine.hide()
    cap.show()
    cap.position=MOULD
    flask.show()
    colour(.846,.401)
func outside(dt,p:Transform3D,w=.17):
    if not flask:return
    clock+=dt
    flask.global_transform=p
    colour(.846,w)
