extends RefCounted
## The ferry's tools are bolted to a removable top on the existing table.
## Everything below uses metres in the coordinate frame of the oilcloth.
const KIT=preload("res://assets/props/firstferry.glb")
const Tonic=preload("res://actors/tonic.gd")
const LEFT=Vector3(-.739,.008,.016)
const RIGHT=Vector3(.758,.008,.043)
const HUB=Vector3(.211,.297,-.217)
const KNOB=Vector3(.142,.0,-.208)
const BRACE=Vector3(.196,.16,.0)
const HANDLE=Vector3(-.196,.0,-.393)
const THERMOMETER=Vector3(.0,.0813,.247)
const PULP=Vector3(-.067,.309,-.051)
const BOTTOM=Vector3(-.067,.0337,.274)
const DROP=Vector3(-.067,.24,.274)
const SPREAD=-1.828
const TRAY=Vector3(.0,.013,.179)
const BISCUIT=Vector3(.0,.14,.0)
const RIM=Vector3(.0,.011,.0)
const GLASS_SIZE=1.173
const SLOT_WIDTH=.22
const VIEWS=[
    [Vector3(-.016,1.306,2.013),Vector3(.0,.202,.0),42.17],
    [Vector3(.922,.871,.697),Vector3(-.676,.276,-.093),38.5],
    [Vector3(.733,1.046,.69),Vector3(.747,.16,-.021),43.92],
    [Vector3(.363,.847,.916),Vector3(.0,.101,.138),36.43],
    [Vector3(-1.917,.886,1.),Vector3(-.691,.251,-.146),39.3],
    [Vector3(.361,.821,1.46),Vector3(.766,.225,.0),37.9]]
var g
var kit
var galley
var root
var table
var spinner
var press
var iron
var lid
var redhand
var cookies
var batter
var piston
var fruit
var basket
var jars=[]
var sip
var tray
var stowed=[]
var hidden=[]
var angle=.0
var flow=.0
var previous=.0
var plate
func setup(game):
    g=game
    kit=g.town.kit
    galley=g.galley
    table=galley.table_spot
    if not kit.parts.has("Leverpress"):kit.read(KIT)
func assemble():
    if is_instance_valid(root):return
    for item in table.get_children():
        if item is MeshInstance3D:continue
        if item.visible:
            item.hide()
            hidden.append(item)
    galley.layer.hide()
    root=Node3D.new()
    root.name="Provisions"
    root.position=Vector3(.0,.887,.0)
    table.add_child(root)
    kit.make("Doily",root)
    tray=kit.make("Lunchbox",root,TRAY)
    press=kit.make("Leverpress",root,LEFT)
    spinner=kit.make("Rotor",press,HUB)
    piston=kit.make("Piston",press,PULP+Vector3.UP*.093)
    fruit=kit.make("Skin",press,PULP)
    basket=kit.make("LittleCreel",root,Vector3(-1.104,.011,.254),-.367,1.011)
    for j in 2:
        var x=1.119-.061*j
        var o=kit.make("Flake",root,Vector3(x,.009,.308+.145*j),-.963+j*.441,.774)
        jars.append(o)
    kit.make("Pomona",root,Vector3(-.987,.084,.413),.711,.879)
    kit.make("Rind",root,Vector3(-1.121,.026,.431),.189,1.491).rotate_x(1.32)
    kit.make("Ticket",root,Vector3(.017,.016,-.182),-.23,1.214)
    iron=kit.make("CastIron",root,RIGHT)
    redhand=kit.make("Redhand",iron,THERMOMETER)
    lid=kit.make("CastTop",iron,BRACE)
    batter=kit.make("Rawbutter",iron,BISCUIT)
    cookies=kit.make("Seacake",iron,BISCUIT)
    sip=Tonic.new()
    sip.setup(kit,press)
    sip.cup.position=BOTTOM
    sip.cup.scale=Vector3.ONE*GLASS_SIZE
    plate=kit.make("Scallopplate",root,Vector3(.231,.011,-.221))
    flow=.0
    previous=.0
    refresh_juice(.0,.0,.0,.0,.0)
    refresh_mould(.0,.0,false)
func clear():
    for item in hidden:
        if is_instance_valid(item):item.show()
    hidden.clear()
    galley.layer.show()
    if is_instance_valid(root):root.queue_free()
    root=null
    jars.clear()
    stowed.clear()
    sip=null
func view(id,duration=.449):
    var cam=VIEWS[id]
    g.lens.staging(root.to_global(cam[0]),root.to_global(cam[1]),cam[2],duration)
func refresh_juice(step,crank,fill,garnish,dt):
    angle=crank
    var f=clampf(fill,.0,1.)
    spinner.rotation.z=-angle
    piston.position=PULP+Vector3.UP*(.093-.076*step)
    piston.rotation.y=-TAU*step*3.37
    fruit.scale.y=maxf(.176,1.-.811*step)
    fruit.scale.x=1.+step*.074
    fruit.scale.z=fruit.scale.x
    sip.show_liquid(f,garnish)
    if garnish<.999 and sip.straw.visible:
        # The straw comes in from the front, clear of the curved spout.
        var slide=1.-smoothstep(.0,.61,garnish)
        sip.straw.position=Vector3(.104,.387,.106)*slide
        sip.straw.rotation.x=-.237*slide
    var pumping=step>previous and dt>.0 and step<1.
    previous=step
    flow=move_toward(flow,1. if pumping else .0,dt*(14. if pumping else 5.77))
    var stream=smoothstep(.0,.11,step)*(1.-smoothstep(.863,1.,f))*flow
    sip.sparkle(dt,f,stream)
    var p=sip.cup.to_local(press.to_global(DROP))
    var jet=sip.jet
    jet.position=p
    jet.scale.y=maxf(.001,(p.y-.008-.129*f)*10.)
func refresh_mould(shut,heat,ready):
    lid.rotation.z=SPREAD*(1.-shut)
    redhand.rotation.z=lerpf(2.19,-2.19,heat)
    batter.visible=not ready
    cookies.visible=ready
    var shrink=.989-.511*shut
    batter.scale.y=shrink
    cookies.scale.y=shrink
func handle():
    return lid.to_global(HANDLE)
func knob():
    return spinner.to_global(KNOB)
func place(i,total):
    return Vector3((i-(total-1)*.5)*SLOT_WIDTH,.047,.0)
func portion(parent,kind,index,total):
    var base=Node3D.new()
    parent.add_child(base)
    base.name="Serving"+str(index)
    base.position=place(index,total)
    if kind==1:
        kit.make("Scallopplate",base)
        kit.make("Seacake",base,RIM,.067-index*.114,.586)
    else:
        var drink=Tonic.new()
        drink.setup(kit,base,false)
        drink.cup.scale=Vector3.ONE*GLASS_SIZE
        drink.cup.rotation.y=.236*index-.179
    return base
func pack(kind,total):
    var item=portion(tray,kind,stowed.size(),total)
    stowed.append(item)
    return item
