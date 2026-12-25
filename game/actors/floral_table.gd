extends RefCounted
## Six enamel dishes, a cork pad, two hands, four actual spools of ribbon.
## All targeting is in the bench's tilted frame, including the animated
## bloom following a finger part way across the board.
const Pin=preload("res://actors/corsage.gd")
const Hands=preload("res://actors/tie.gd")
const Posy=Pin.Posy
const REST=Hands.PIN
const LAND=.886
const END=1.238
var g
var table
var kit
var mat
var board=Pin.new()
var palms=Hands.new()
var dishes=[]
var active=false
var ghost=-1
var paper
var drawer=[]
var bindings=[]
var hero
var base
var model
var from_place=Vector3.ZERO
var towards=Vector3.ZERO
var slot=-1
var load_clock=.0
var holding=-1
var touch=Vector3.ZERO
var reach_side=1
func setup(game,plan):
    g=game
    kit=g.town.kit
    hero=g.hero.body
    model=plan
    table=g.town.petal_bench
    base=Node3D.new()
    base.name="Wax"
    table.add_child(base)
    # Even when the shop is closed, the dishes show what can be made here.
    for j in 6:
        var bowl=kit.make("Tissue"+str(j),table,piece(j),.0,1.051,7.7)
        dishes.append(bowl)
func piece(j):
    return Vector3(.30946 if j>=3 else -.30946,.0278+.0047*int(j==2),.15023*(j%3-1)+(.019 if j==3 else .0))
func spool(i):
    return Vector3(.4547,.082,-.1564+i*.1083)
func inside(x,y,z):
    return table.to_global(Vector3(x,y,z))
func photo(i):
    return g.lens.cam.unproject_position(table.to_global(i))
func screen(i):
    return g.lens.cam.unproject_position(board.heads[i].global_position)
func cast(p,h):
    var origin=table.to_local(g.lens.cam.project_ray_origin(p))
    var direction=table.global_basis.inverse()*g.lens.cam.project_ray_normal(p)
    return origin+direction*((h-origin.y)/minf(-.001,direction.y))
func flower_at(p):
    for i in range(5,-1,-1):
        var v=cast(p,.039)-piece(i)
        if Vector2(v.x,v.z).length()<.0692:return i
    return -1
func spool_at(p):
    for i in 4:
        var v=cast(p,.074)-spool(i)
        if Vector2(v.x,v.z).length()<.0521:return i
    return -1
func stem_at(p):
    var closest=-1
    var best=INF
    for i in range(board.heads.size()-1,-1,-1):
        var head=board.heads[i]
        var aim=photo(board.root.position+head.position)
        var near=photo(board.root.position+head.position+Vector3.RIGHT*.05)
        var dist=aim.distance_to(p)/maxf(.1,near.distance_to(aim))
        if dist<1.11 and dist<best:
            closest=i
            best=dist
    return closest
func hit_pin(p):
    var v=cast(p,.067)-REST
    return absf(v.x)<.071 and absf(v.z)<.057
func work(p):
    var anchor=cast(p,.081)
    return Vector2(anchor.x,REST.z-anchor.z)
func fit():
    return maxf(1.,1.597/maxf(1.1,g.ui.width()/g.ui.height()))
func open():
    if not mat:
        mat=Pin.paint(0)
        board.make(kit,base,true)
        palms.setup(kit,base)
        paper=board.paper
        for i in 6:
            Pin.recolour(dishes[i],paper)
            var part=kit.make("Tissue"+str(i),base)
            Pin.recolour(part,paper)
            drawer.append(part)
            part.hide()
    for chunk in table.get_children():
        if chunk is MeshInstance3D:
            bindings.append([chunk,chunk.material_override])
            chunk.material_override=mat
    base.show()
    active=true
    refresh()
    view(.0)
    clean()
func clean():
    slot=-1
    holding=-1
    ghost=-1
    for part in drawer:part.hide()
    palms.clear()
    board.root.transform=Transform3D(Basis.IDENTITY,REST)
    if board.bow:
        board.bow.rotation.y=.0
        board.bow.scale=Vector3.ONE
    if active:refresh()
func lens(top,width,lift):
    var dest=inside(.0,.843,.304)
    var aim=inside(.0,.042,-.011)
    var fov=rad_to_deg(atan(tan(deg_to_rad(19.437))*fit()))*2.
    if lift:
        var k=smoothstep(.0,.962,top)
        dest=dest.lerp(inside(.028,.583,.286),k)
        aim=aim.lerp(inside(.0,.124,.009),k)
        fov=lerpf(fov,37.4,k)
    if width>-.001:g.lens.staging(dest,aim,fov,width)
    else:g.lens.track(dest,aim,fov)
func view(seconds=.321):
    lens(.0,seconds,false)
func close():
    if not active:return
    active=false
    palms.clear()
    for rec in bindings:rec[0].material_override=rec[1]
    bindings.clear()
    base.hide()
    for i in 6:
        dishes[i].position=piece(i)
        dishes[i].rotation=Vector3.ZERO
        dishes[i].scale=Vector3.ONE*1.051
func refresh():
    board.dress(model.colour,model.flowers)
    board.bow.hide()
    bow_pose()
    shadow()
func shadow():
    var clouds=board.shadows(table)
    if slot>=0 and not board.heads[slot].visible:
        if ghost>=0 and load_clock>.25:
            var p=drawer[ghost].position
            clouds[slot]=Vector4(p.x,p.z,p.y,.042)
        else:clouds[slot]=Vector4.ZERO
    if holding>=0 and holding<clouds.size():
        var q=touch
        clouds[holding]=Vector4(q.x,q.z,q.y,.043)
    mat.set_shader_parameter("sprays",clouds)
    var at=base.to_local(board.bow.global_position)
    mat.set_shader_parameter("bow",Vector4(at.x,at.z,at.y,.051 if board.bow.visible else .0))
    mat.set_shader_parameter("grip",palms.shadows[0])
    mat.set_shader_parameter("grip2",palms.shadows[1])
func focus(i,j,dt):
    var v=Vector2(-4.,-4.)
    if i>=0:v=Vector2(piece(i).x,piece(i).z)
    if j>=0:v=Vector2(spool(j).x,spool(j).z)
    mat.set_shader_parameter("glance",v)
    for k in 6:
        var bud=dishes[k]
        var show=i==k and slot<0 and ghost<0
        var r=1.-exp(-dt*14.31) if not g.prefs.reduced else 1.
        bud.position=bud.position.lerp(piece(k)+Vector3.UP*(.011 if show else .0),r)
        var target=.107 if show and not g.prefs.reduced else .0
        bud.rotation.y=lerp_angle(bud.rotation.y,target,r)
        bud.scale=bud.scale.lerp(Vector3.ONE*(1.161 if show else 1.051),r)
func bow_pose():
    board.bow.hide()
    if model.flowers:palms.loose(Posy.THREAD[model.colour])
    else:
        for piece_of_silk in palms.silk:piece_of_silk.hide()
func move_to(n,start):
    slot=n
    if g.prefs.reduced:
        slot=-1
        return
    load_clock=.0
    holding=-1
    from_place=start
    towards=board.heads[n].position
    reach_side=1 if start.x>.0 else 0
    board.heads[slot].hide()
    board.wires[slot].hide()
func loose(which):
    ghost=which
    drawer[which].show()
func direct(i,v,part=-1):
    if ghost<0:loose(i)
    holding=part
    touch=v
    reach_side=1 if v.x>=.0 else 0
    from_place=v
    if holding>=0:
        board.heads[holding].hide()
        board.wires[holding].hide()
func release():
    if ghost>=0:drawer[ghost].hide()
    if holding>=0 and holding<board.heads.size():
        board.heads[holding].show()
        board.wires[holding].show()
    ghost=-1
    holding=-1
    palms.clear()
func land_bloom():
    if slot>=0 and slot<board.heads.size():
        board.heads[slot].show()
        board.wires[slot].show()
        board.adjust(slot,model.flowers[slot])
    release()
    slot=-1
func edge_offset(type):
    var offset=Vector3(.029*(reach_side*2.-1.),.006,.022)
    if type==3:offset*=.29
    return offset
func arranging(dt):
    palms.clear()
    if slot<0:
        if ghost>=0:
            var current=drawer[ghost]
            current.position=current.position.lerp(touch,1.-exp(-dt*43.)) if current.visible and current.position.distance_to(touch)<.167 else touch
            current.rotation=Vector3(.12,.138*sin(g.clock*3.471),-.041)
            if not g.prefs.reduced:palms.provide(reach_side,current.position+edge_offset(ghost),1.)
            shadow()
        return
    load_clock+=dt
    if load_clock>=END:
        land_bloom()
        shadow()
        return
    var lift=smoothstep(.0,.284,load_clock)
    var move=smoothstep(.273,LAND,load_clock)
    var lower=smoothstep(LAND-.01,END,load_clock)
    var target=towards+board.root.position
    var arc=from_place.lerp(target,move)
    arc.y+=sin(move*PI)*.089
    if load_clock<LAND:
        if ghost<0:loose(model.flowers[slot][0])
        var port=drawer[ghost]
        port.position=arc
        port.basis=Basis.IDENTITY.slerp(Pin.facing(model.flowers[slot]),move).scaled(Vector3.ONE*lerpf(1.07,Pin.SIZE[ghost],move))
        if move>.717:
            board.wires[slot].show()
            board.aim(slot,arc-board.root.position,port.basis,1.)
    else:
        if ghost>=0:
            drawer[ghost].hide()
            ghost=-1
            board.heads[slot].show()
            board.wires[slot].show()
            board.adjust(slot,model.flowers[slot])
            g.sound.play("fold",-8.,1.17)
        var head=board.heads[slot]
        head.position.y=towards.y-.0041*sin(TAU*lower)*(1.-lower)
    palms.provide(reach_side,arc+edge_offset(model.flowers[slot][0]),lift*(1.-lower))
    shadow()
func tying(t):
    palms.clear()
    var finish=palms.tie(board,t,g.prefs.reduced,Posy.THREAD[model.colour])
    if finish>.001:
        palms.present(board,t,finish,g.prefs.reduced)
        lens(finish,-1.,true)
    shadow()
func reveal(t):
    palms.clear()
    palms.present(board,t+Hands.FULL,1.,g.prefs.reduced)
    board.bow.show()
    board.bow.scale=Vector3.ONE
    lens(1.,-1.,true)
    shadow()
