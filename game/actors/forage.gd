extends RefCounted
## Shoulder, wrist and fingertip fixtures on the island. The pin in each
## object is its actual point of contact. Reach errors are measured after IK.
const Arm=preload("res://actors/cradle.gd")
const TIME=2.71
const RIM=Vector3(.0,.21,.0)
const HANDLE=Vector3(.0,.232,.0)
const BOWL=Vector3(.0,-.0239,.1711)
var g
var body
var shore
var slot=-1
var base=Transform3D.IDENTITY
var held
var root
var lid
var spoon
var spoonful
var crystals=[]
var low=.0
var records={}
var view=Vector3.ZERO
var target=Vector3.ZERO
var last=.0
var kettle=Vector3.ZERO
func begin(game,id):
    g=game
    body=g.hero.body
    shore=g.town.isle
    root=Node3D.new()
    g.town.add_child(root)
    root.name="Harvest"
    slot=id
    last=.0
    records.clear()
    var k=g.town.kit
    if slot<3:
        shore.following=id
        base=shore.stands[id]
        held=k.make("LittleCreel",root)
        g.sound.play("pat",-4.,1.08,.719)
        g.sound.play("sprinkle",-9.,1.129,1.493)
    else:
        base=Transform3D(Basis(Vector3.UP,PI*.5),g.land.at(23.973,112.436))
        low=shore.salt.position.y+.286-base.origin.y
        kettle=Vector3(.116,low,.34)
        held=k.make("PotMouth",root)
        lid=k.make("PotTop",root)
        spoon=k.make("Saltspoon",root)
        spoonful=k.make("Crystal",spoon,BOWL)
        for j in 9:
            var s=k.make("Crystal",root,Vector3.ZERO,.731*j,.221+.037*(j%3))
            s.hide()
            crystals.append(s)
        body.pose("pick",2.237)
        g.sound.play("pat",-7.,.909,.461)
        g.sound.play("sprinkle",-3.,1.038,1.228)
        g.sound.play("china",-7.,1.216,2.038)
    root.transform=base
    body.transform=base
    body.target=shore.gnarl[slot] if slot<3 else base*kettle
    var goal=base*(Vector3(.0,1.046,.18) if slot<3 else Vector3(.0,.637,.216))
    var arm=Vector3(-1.972,.382,.207) if slot<3 else Vector3(-1.513,.678,1.273)
    var focus=40.3
    if slot==1:arm=Vector3(-1.981,.571,.262)
    if slot==2:arm=Vector3(-2.004,.187,.207)
    var vp=goal+body.basis*arm
    vp.y=maxf(vp.y,g.land.floor_y(vp.x,vp.z)+.378)
    view=vp
    target=goal
    g.lens.staging(vp,goal,focus,.547)
    step(.0,.001)
func grip(label,s,spot,palm,amount,curl=.38,open=.0):
    if amount<=.0:return
    var suffix="L" if s>.0 else "R"
    var pole=Vector3(s*(.72+open),-.849,-.371)
    var pad=Vector3(-.021*s,-.053,.011)
    Arm.solve(body,s,spot-palm*pad,palm,pole,amount)
    body.fingers(s,suffix,.217+amount*curl,.038)
    if amount>=.999:
        var error=(body.bone("Hand"+suffix)*pad).distance_to(spot)
        var prior=records.get(label,[.0,.0])
        if error>prior[0]:records[label]=[error,last]
func step(t,dt):
    last=t
    if slot<3: pluck(t,dt)
    else: gather(t,dt)
func pluck(t,dt):
    var into=smoothstep(.0,.624,t)
    var reach=smoothstep(.197,.678,t)
    var twist=smoothstep(.687,.881,t)
    var fall=smoothstep(.884,1.541,t)
    var detach=smoothstep(.839,.961,t)
    var rise=smoothstep(1.662,2.106,t)
    var give=smoothstep(2.248,TIME,t)
    var let_go=smoothstep(1.323,1.613,t)
    var bounce=sin(fall*PI)
    var blink=sin(smoothstep(.783,1.437,t)*TAU)
    var fruit=shore.stash[slot]
    var bare=shore.twigs[slot]
    var stem=shore.stem[slot]
    var draw=Vector3(.018,-.048,-.027)*twist
    var angle=.084*detach*blink
    var wave=draw*(1.-detach)+Vector3(.004,.071,-.011)*detach*blink
    bare.transform=stem
    bare.position+=base.basis*wave
    var drop=Vector3(.209,.557,.158).lerp(Vector3(.163,.604,.286),into)
    drop+=Vector3(-.108,.136,.034)*rise
    drop+=Vector3(.0,.028*sin(t*5.4)*sin(t*PI/TIME),.0)
    held.basis=Basis(Vector3.UP,1.784-.661*fall-.739*rise)*Basis(Vector3.BACK,-.112*(1.-rise))
    held.position=drop.lerp(Vector3(.171,.57,.146),give)
    var place=held.transform*Vector3(-.034,.181,.033)
    var fresh=shore.FRUIT+draw
    var pos=fresh.lerp(place,fall)+Vector3(-.087,.034,.067)*bounce
    fruit.position=base*pos
    fruit.basis=base.basis*Basis(Vector3.UP,twist*1.112+angle)*Basis(Vector3.BACK,-.407*fall)
    body.tea_lean=.03+.074*reach*(1.-fall)+.094*fall-.126*rise
    body.tea_reach=.031*reach*(1.-rise)
    body.smile_override=.277+.633*rise
    body.target=base*pos.lerp(Vector3(.0,1.147,.513),rise*.429)
    body.tick(dt,.0)
    var palm=Basis(Vector3.RIGHT,-.349-.31*fall)*Basis(Vector3.UP,.689*fall)*Arm.RIGHT
    var right=pos+Vector3(-.027,-.027,-.036).lerp(Vector3(-.023,.052,-.017),fall)
    var left=held.transform*HANDLE
    grip("stem",-1.,right,palm,reach*(1.-let_go),.411)
    grip("handle",1.,left,Basis(Vector3.RIGHT,-.317)*Arm.LEFT,into*(1.-give),.616)
    if not g.prefs.reduced and give>.0:
        var shrink=Vector3.ONE*(1.-give*.99)
        held.scale=shrink
        fruit.scale=shrink
        fruit.position=base*held.transform*Vector3(-.034,.181,.033)
func gather(t,dt):
    var grip_r=smoothstep(.037,.58,t)
    var dip=smoothstep(.48,.72,t)
    var lift=smoothstep(.671,1.237,t)
    var tilt=smoothstep(1.197,1.42,t)
    var put=smoothstep(1.534,1.897,t)
    var seal=smoothstep(1.593,2.043,t)
    var handoff=smoothstep(1.759,1.96,t)
    var rise=smoothstep(1.634,2.283,t)
    var display_jar=smoothstep(2.041,2.317,t)
    var give=smoothstep(2.422,TIME,t)
    var start=Vector3(-.18,low+.044,.49)
    var salt=start.lerp(Vector3(-.155,low+.023,.511),dip)
    salt=salt.lerp(kettle+Vector3(-.003,.323,.0),lift)+Vector3(-.009,.068,.038)*sin(lift*PI)
    salt=salt.lerp(start,put)
    var spoon_angle=.382+.67*tilt*(1.-put)
    var rot=Basis(Vector3.UP,1.414*lift*(1.-put))*Basis(Vector3.RIGHT,spoon_angle)
    spoon.transform=Transform3D(rot,salt-rot*BOWL)
    var toss=smoothstep(1.231,1.497,t)
    spoonful.scale=Vector3.ONE*maxf(.01,(.201+.799*dip)*(1.-toss))
    spoonful.visible=toss<.998
    for j in crystals.size():
        var delay=t-1.226-j*.025
        crystals[j].visible=delay>.0 and delay<.176
        if not crystals[j].visible:continue
        var d=clampf(delay/.176,.0,1.)
        var p=salt+Vector3(.024*cos(j*1.731),.0,.036*sin(j*1.216))
        crystals[j].position=p.lerp(kettle+Vector3(.0,.179,.0),d*d)
    var jar_goal=Vector3(.048,.489,.322)
    held.position=kettle.lerp(jar_goal,rise)+Vector3(.0,.044,.038)*sin(rise*PI)
    held.position+=Vector3(-.047,.131,-.033)*display_jar
    held.basis=Basis(Vector3.UP,-.512*display_jar)
    var at_lid=Vector3(.292,low+.041,.305)
    lid.position=at_lid.lerp(held.position+RIM,seal)+Vector3(.0,.197,.037)*sin(seal*PI)
    lid.rotation.y=-.416*seal
    var up=lift*(1.-put)
    var height=smoothstep(.061,.576,t)*(1.-smoothstep(1.581,1.873,t))
    body.crouch=.737*height
    var eye_shift=Vector3.UP*(.294*(1.-smoothstep(.0,.616,t))+.347*rise)
    g.lens.track(view+eye_shift*.796,target+eye_shift,40.3)
    body.tea_reach=.033*up
    body.tea_lean=.078*up+.136*seal*(1.-rise)
    body.target=base*salt.lerp(held.position+RIM,put)
    body.smile_override=.793*rise
    body.tick(dt,.0)
    var close=Basis(Vector3.RIGHT,.29)*Arm.RIGHT
    var right_at=held.position+Vector3(-.079,.123,-.036)
    var palm=Basis(Vector3.UP,1.19*up)*Basis(Vector3.RIGHT,.423+spoon_angle*.51)*Arm.RIGHT
    var left_at=lid.position+Vector3(.0,.061,.0)
    grip("spoon",-1.,spoon.position,palm,grip_r*(1.-handoff),.611)
    grip("lid",1.,left_at,Basis(Vector3.RIGHT,.617-.467*rise)*Arm.LEFT,smoothstep(1.211,1.573,t)*(1.-give),.461)
    grip("jar",-1.,right_at,close,smoothstep(1.917,2.243,t)*(1.-give),.394)
    if give>.0 and not g.prefs.reduced:
        held.scale=Vector3.ONE*maxf(.01,1.-give)
        lid.scale=held.scale
        lid.position=held.position+RIM*held.scale.y
func done():
    if is_instance_valid(root):root.queue_free()
    root=null
    crystals.clear()
    if not body:return
    if slot<3:
        shore.stash[slot].hide()
        shore.following=-1
    body.tea_lean=.0
    body.tea_reach=.0
    body.crouch=.0
    body.smile_override=.0
    body.pose("",.1)
