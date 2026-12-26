extends RefCounted
## The view of one transaction. The ledger already knows the result.
## Read the same motion backwards to rejoin two rolls. The sugar, dough,
## and trays all stay in the worktop's 3-D scene, even on an early exit.
const Baker=preload("res://actors/handmade.gd")
const SKIN=preload("res://shaders/shortcrust.gdshader")
const DURATION=.836
const SINGLE=.637
var stand:Node3D
var age=.0
var reverse=false
var paired=false
var time=.0
var reveal=[]
var slide=[]
var pie_node:Node3D
var roll_nodes=[]
var lattice:Node3D
var spirals=[]
var dough
var apricots=[]
var shades=[]
var plate:Node3D
var plate_scale=Vector3.ONE
var pantry:Transform3D
var pie_at:Transform3D
var buns=[]
var base=Vector3.ZERO

func clear():
    if not is_instance_valid(stand):return
    for node in reveal:
        if is_instance_valid(node):node.show()
    for row in slide:
        if is_instance_valid(row[0]):row[0].position=row[2]
    if is_instance_valid(plate):plate.scale=plate_scale
    stand.free()
    plate=null
    stand=null
    reveal.clear()
    slide.clear()
    spirals.clear()
    roll_nodes.clear()
    apricots.clear()
    buns.clear()
    pie_node=null
    lattice=null
    dough=null

func skin(k,key,index):
    var mat=shades[index]
    var obj=k.kit.make(key,stand)
    for piece in obj.get_children():
        if piece is MeshInstance3D:
            piece.material_override=mat
            piece.extra_cull_margin=.29
    return obj

func pair(g,which,other,held):
    # One shared pastry slot. The last roll gets the dough, or gives
    # it up. When removing an earlier slot, its neighbours slide left.
    var k=g.galley
    var joining=other>=0
    var selected=other if joining else which
    var end=selected-1 if joining and which<selected else selected
    prepare(g,selected,end,which if joining else -1,true,joining,held,false)
    k.shaping=.341

func change(g,index,adding,held,fruit_in_hand):
    prepare(g,index,index,-1,false,adding,held,fruit_in_hand)
    g.galley.shaping=.227

func prepare(g,before,after,removed,two,joining,held,fruit_in_hand):
    var k=g.galley
    k.finish_shaping()
    if g.prefs.reduced:
        k.refresh()
        return
    # Keep the outgoing pastries (including their hand-cut ornaments)
    # until the incoming ones are ready. Refresh is allowed to free the pan.
    var display=Node3D.new()
    display.name="TwoApricots"
    k.layer.add_child(display)
    var main=k.slices[before]
    main.reparent(display)
    var other
    if removed>=0:
        other=k.slices[removed]
        other.reparent(display)
    if two and not joining:
        plate=k.empty_slots[0]
        plate.reparent(display)
    k.refresh()
    if two:
        if joining:plate=k.empty_slots[0]
        plate_scale=plate.scale
    stand=display
    paired=two
    reverse=joining
    age=.0
    time=DURATION if paired else SINGLE
    if shades.is_empty():
        for kind in [1,2,2]:
            var mat=ShaderMaterial.new()
            mat.shader=SKIN
            mat.set_shader_parameter("method",kind)
            shades.append(mat)
    var result=k.slices[after]
    reveal.append(result)
    var pan_side=g.book.dough() if paired else g.book.fruit()
    var adds_back=reverse if paired else not reverse
    var stack=k.ingredients[(0 if paired else 4)+pan_side-(1 if adds_back else 0)]
    pantry=stack.global_transform
    if adds_back:
        reveal.append(stack)
        stack.hide()
    pie_node=result if reverse else main
    roll_nodes.append(main if reverse else result)
    if paired:
        roll_nodes.append(other if reverse else k.slices[-1])
        if not reverse:reveal.append(k.slices[-1])
        dough=k.kit.make("Dough",stand)
    if held!=null:
        if paired and reverse:other.global_transform=held
        elif paired or fruit_in_hand:pantry=held
        else:main.global_transform=held
    pie_at=pie_node.global_transform
    lattice=skin(k,"Braiding",0)
    for j in roll_nodes.size():
        var roll=roll_nodes[j]
        buns.append(roll.global_transform)
        spirals.append(skin(k,"Spiral",j+1))
    for j in 2:
        apricots.append(k.kit.make("Apricotgold",stand))
    if removed>=0:
        for j in range(removed,k.slices.size()):
            if j==after:continue
            var obj=k.slices[j]
            slide.append([obj,k.SLOTS[j+1],obj.position])
    base=result.global_position
    show_step(1. if reverse else .0)

func tick(dt):
    if not is_instance_valid(stand):return
    age+=dt
    if age>=time:
        clear()
        return
    var t=age/time
    for row in slide:
        var v=smoothstep(.23,.76,t)
        row[0].position=row[1].lerp(row[2],v)+Vector3.UP*(.016*sin(PI*v))
    show_step(1.-t if reverse else t)

func show_step(t):
    # Follow an incoming item from the exact release transform. On the
    # way out, both apricots make separate, staggered parabolic arcs.
    var opening=smoothstep(.034,.391,t)
    pie_node.visible=t<=.034
    lattice.visible=t>.034 and t<.402
    # If the player is holding a pie over the basket, leave the loose
    # fruit there. Keep the crust high enough to clear the other pies.
    var travel=smoothstep(.072,.423,t)
    var over_tray=minf(.223,pie_at.origin.distance_to(base)*.255)
    var home=pie_at.origin.lerp(base,travel)+Vector3.UP*(4.*over_tray*travel*(1.-travel))
    lattice.global_transform=pie_at
    lattice.global_position=home
    lattice.scale=lattice.scale.lerp(Vector3(.89,.69,.89),opening)*(1.-.969*smoothstep(.263,.402,t))
    shades[0].set_shader_parameter("stage",1.-opening)
    if paired:
        if reverse:plate.scale=plate_scale*maxf(.01,1.-smoothstep(.717,.968,t))
        else:plate.scale=plate_scale*maxf(.01,1.-smoothstep(.231,.447,t))
        var end=buns[1].origin
        var u=smoothstep(.0,.457,t)
        var press=smoothstep(.292,.484,t)
        var amount=1.-smoothstep(.399,.523,t)
        dough.visible=amount>.0
        if dough.visible:
            var hop=clampf(pantry.origin.distance_to(end)*.192,.044,.188)
            dough.global_transform=pantry
            dough.global_position=pantry.origin.lerp(end,u)+Vector3.UP*(4.*hop*u*(1.-u))
            dough.scale=dough.scale.lerp(Vector3(1.015,.46,1.128),press)*amount
            dough.rotate_y(.39*sin(PI*u))
    for j in 2:
        var ball=apricots[j]
        var loose=j==1 and not paired
        var launch=.153+.053*j
        var land=.432+.119*j
        var u=smoothstep(launch,land,t)
        var p=(pie_at.origin if loose else home)+Vector3(.042 if j else -.042,.044,.0)
        var goal=pantry.origin if loose else buns[j].origin+Vector3.UP*.037
        var radius=.699*smoothstep(launch-.012,launch+.084,t)
        if loose:radius=lerpf(radius,pantry.basis.get_scale().x,smoothstep(.26,.94,u))
        else:radius*=1.-smoothstep(.748,1.,u)
        ball.visible=radius>.003
        if ball.visible:
            var height=.113 if j==0 else .177 if paired else .236
            ball.global_position=p.lerp(goal,u)+Vector3.UP*(4.*height*u*(1.-u))
            ball.scale=Vector3.ONE*radius
            ball.rotation=Vector3(.31+.44*j,3.13*u,.93-3.98*u)
            if loose and u>.751:
                ball.basis=ball.basis.orthonormalized().slerp(pantry.basis.orthonormalized(),smoothstep(.751,1.,u)).scaled(Vector3.ONE*radius)
        if loose:continue
        # Same dough, jam and laminated spiral as at the rolling pin.
        var a=clampf((t-.257-.117*j)/.61,.0,1.)
        var wind=minf(1.,a*1.133)
        var curl=smoothstep(.68,.948,a)
        var show=a>.0 and a<.95
        roll_nodes[j].visible=a>=.95
        spirals[j].visible=show
        if show:
            var start=home if j==0 else dough.global_position if dough.visible else buns[1].origin
            var target_at=start.lerp(buns[j].origin,smoothstep(.0,.325,a))
            var grow=.236+.764*smoothstep(.0,.219,a)
            shades[j+1].set_shader_parameter("stage",wind)
            spirals[j].transform=Baker.spiral_at(target_at,wind,curl,grow)
