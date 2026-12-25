extends RefCounted
## Table, folding sign and four independent place settings. Locations
## are in the tabletop's coordinates so a planted garden can move lunch
## to another open patch without changing any blocking.
const Plan=preload("res://systems/luncheon.gd")
const WORKSHOP=preload("res://assets/props/terrace.glb")
const SHADE=Vector3(-1.621,.0,-1.087)
const CHAIRS=[Vector3(-1.575,.0,.017),Vector3(-.533,.0,-.838),Vector3(.533,.0,-.838),Vector3(1.575,.0,.017)]
const YAW=[PI*.5,.0,.0,-PI*.5]
const PLATE=[Vector3(-1.017,.7651,.017),Vector3(-.533,.759,-.298),Vector3(.533,.759,-.298),Vector3(1.017,.7651,.017)]
const HEIGHTS=[.418,.467,.418,.467]
const SIGN=Vector3(.771,.0,1.167)
var g
var kit
var stand
var root
var fabric
var linen
var brolly
var seats=[]
var plates=[]
var blooms=[]
var badges=[]
var tints=[]
var loads=[]
var site=-1
var age=0.
var occupants=[.0,.0,.0,.0]
var pull=[.0,.0,.0,.0]
var mark=[.0,.0,.0,.0]
var glow=[.0,.0,.0,.0]
var flare=.0
var animated=false
var earned=-1
var stitched=.0
func setup(game):
    g=game
    kit=g.town.kit
    if not kit.parts.has("Refectory"):kit.read(WORKSHOP)
    root=Node3D.new()
    root.name="GrandmasLuncheon"
    root.hide()
    g.town.add_child(root)
    stand=kit.make("LunchSign",g.town)
    stand.hide()
    fabric=kit.paint("Picnic")
func weave(key,parent,pos,turn,mat):
    var obj=kit.make(key,parent,pos,turn)
    for part in obj.get_children():part.material_override=mat
    return obj
func ready_site(where):
    if site!=where:
        var location=Plan.PLACES[where]
        site=where
        root.position=g.town.land.at(location.x,location.y)
        root.rotation.y=location.z
        stand.position=floor_at(SIGN)
        stand.rotation.y=root.rotation.y-.376
        for mat in [fabric,linen,brolly]+tints:
            if mat!=null:
                mat.set_shader_parameter("canopy",world(SHADE))
                mat.set_shader_parameter("mat_origin",Vector4(root.position.x,root.position.z,cos(location.z),sin(location.z)))
func world(local:Vector3):
    return root.global_transform*local
func floor_at(local:Vector3):
    var p=world(local)
    return g.town.land.at(p.x,p.z)
func chair(index:int,dist=.0):
    return world(CHAIRS[index]-Vector3(sin(YAW[index]),0.,cos(YAW[index]))*dist)
func back(index:int):
    return root.rotation.y+YAW[index]
func bake():
    linen=fabric.duplicate()
    brolly=fabric.duplicate()
    kit.make("Refectory",root)
    weave("Napery",root,Vector3.ZERO,.0,linen)
    weave("Ombrelle",root,SHADE,.0,brolly)
    for i in 4:
        var tint=fabric.duplicate()
        tints.append(tint)
        var seat=weave("Bowback",root,CHAIRS[i],YAW[i],tint)
        seats.append(seat)
        if i%2:
            weave("Cushion",seat,Vector3(.0,.41666,.0),.0,tint)
        else:weave("Garland",seat,Vector3.ZERO,.0,tint)
        var mat=weave("Service",root,PLATE[i],YAW[i]+PI,tint)
        plates.append(mat)
    for p in [Vector3(-.765,.762,.342),Vector3(.197,.762,-.157)]:
        blooms.append(kit.make("Marigolds",root,p,-.611 if p.x<0 else 1.717))
    for i in 5:
        badges.append(kit.make("Sampler"+str(i),root,Vector3((i-2)*.284,.657,.549),.0,.887))
func lay_table(where:int,immediate=false):
    ready_site(where)
    if not seats:bake()
    stand.hide()
    root.show()
    animated=not immediate and not g.prefs.reduced
    earned=-1
    age=1.4 if not animated else .0
    for i in 4:
        pull[i]=.0
        mark[i]=.0
        glow[i]=.0
    flare=.0
    dress(.0)
func decorate(badge:int):
    earned=badge
    stitched=.0
    flare=.67
func strike():
    root.hide()
    stand.hide()
    for loaf in loads:
        if is_instance_valid(loaf):loaf.queue_free()
    loads.clear()
func bread(i,recipe):
    var obj=kit.make(g.book.MODELS[recipe],plates[i],Vector3(.0,.019,.0),-.317,.86)
    loads.append(obj)
    return obj
func light(i,f):
    mark[i]=f
func dress(dt):
    if not root.visible:return
    age+=dt
    var swish=smoothstep(.23,.891,age)
    flare=maxf(.0,flare-dt)
    brolly.set_shader_parameter("unfurl",swish)
    linen.set_shader_parameter("ripple",.0 if not animated else maxf(.0,1.-age))
    stitched+=dt
    for i in 5:
        var exists=bool(g.book.patches&(1<<i))
        var badge=badges[i]
        badge.visible=exists and age>.37
        if exists and earned==i:
            var f=smoothstep(.0,.428,stitched)
            badge.scale=Vector3.ONE*(.888*f+.537*sin(PI*f)) if not g.prefs.reduced else Vector3.ONE*.887
            badge.position.z=.549+(.0 if g.prefs.reduced else .229*(1.-f))
    for i in 4:
        var seat=seats[i]
        var settle=1.-smoothstep(.051*i,.412+i*.053,age)
        seat.position=CHAIRS[i]-Vector3(sin(YAW[i]),.0,cos(YAW[i]))*(pull[i]+.39*settle)
        seat.rotation.y=YAW[i]+.094*settle
        plates[i].position=PLATE[i]+Vector3.UP*.177*settle
        plates[i].rotation.x=settle*.117
        glow[i]=lerpf(glow[i],mark[i],1.-exp(-dt*12.))
        tints[i].set_shader_parameter("invited",glow[i])
        tints[i].set_shader_parameter("shade_weight",occupants[i])
        occupants[i]=.0
    for i in 2:
        var settle=1.-smoothstep(.216*i,.673+i*.11,age)
        blooms[i].rotation.z=settle*.16*sin(age*11.)
func shadows():
    if stand.visible:g.life.contact(stand.position,.43,.374,stand.rotation.y,.66)
    if not root.visible:return
    var yaw=root.rotation.y
    g.life.contact(root.position,1.791,.813,yaw,.996)
    for item in seats:g.life.contact(item.global_position,.384,.357,item.global_rotation.y,.763)
    g.life.contact(world(SHADE),.486,.467,yaw,.873)
    if g.soft:g.life.contact(world(SHADE),1.711,1.693,yaw,.764)
