extends RefCounted
## Physical stock and baked goods. All shop furniture stays in the world
## while the camera changes. Individual tray slots can be picked directly.
const Floret=preload("res://actors/trimmings.gd")
const Book=preload("res://systems/bakery.gd")
# Surface of the five counter planks (97 cm + half the plank thickness).
const SILL=.989
const PAN_SIZE=.705
const SLOTS=[Vector3(-.339,.035,0.),Vector3(-.113,.035,0.),Vector3(.113,.035,0.),Vector3(.339,.035,0.)]
var shop
var town
var land
var hero
var kit
var oven_spot
var counter_screen
var table_spot
var window_spot
var pan
var layer
var d_stack
var a_stack
var slices=[]
var empty_slots=[]
var ingredients=[]
var setup_items=[]
var fire:MeshInstance3D
var elapsed=0.
var temp=.098
var browning=.0
var in_zone=.0
var time_in_oven=.0
var golden=.0
var swing=.0
var cooked=.0
var counter_wish=0.
var table_pos=Vector3.ZERO
var oven_pos=Vector3.ZERO
var window_pos=Vector3.ZERO
var moving=[]
var bread_slots=[]
var saucers=[]
var shaping=.0
var hour_hand
var minute_hand
var handmade=preload("res://actors/handmade.gd").new()
var mould=preload("res://actors/biscuit_mould.gd").new()
var exchange=preload("res://actors/pastry_exchange.gd").new()
var rolling=preload("res://systems/rolling.gd").new()
var rim=preload("res://actors/tray_turn.gd").new()
var transfer=preload("res://actors/oven_shift.gd").new()
var draught=preload("res://actors/stoking.gd").new()
var oven_target
var table_target
var working=false
var cash_register=preload("res://actors/till.gd").new()
var sash=preload("res://actors/shutters.gd").new()
var pastry_mat:ShaderMaterial
var examples=[]
func warm_piece(node:Node3D):
    for child in node.get_children():
        if child is MeshInstance3D: child.material_override=pastry_mat
    return node

func setup(village,player,book):
    town=village
    land=town.land
    kit=town.kit
    hero=player
    shop=book
    pastry_mat=ShaderMaterial.new()
    pastry_mat.shader=preload("res://shaders/pastry.gdshader")
    table_spot=town.table
    oven_spot=town.oven
    window_spot=town.bakery
    table_pos=table_spot.position
    oven_pos=oven_spot.position+Vector3(.081,0.,.91)
    window_pos=window_spot.position+Vector3(2.59,0.,3.75)
    var axis=Vector3(2.3429,1.81381,3.0342)
    hour_hand=kit.make("Shortneedle",window_spot,axis,.0,1.,19.)
    minute_hand=kit.make("Longneedle",window_spot,axis+Vector3.BACK*.009,.0,1.,19.)
    layer=Node3D.new()
    layer.name="Pastry"
    town.add_child(layer)
    table_target=table_pos+Vector3.UP*.909
    oven_target=oven_pos+Vector3(0.,.838,.047)
    d_stack=kit.make("Board",table_spot,Vector3(-.863,.877,-.043),-.16,1.04)
    a_stack=kit.make("Basket",table_spot,Vector3(.842,.885,-.091),.11,1.134)
    rolling.setup(table_spot,kit)
    kit.read(Floret.FILE)
    handmade.setup(kit,table_spot)
    kit.make("Plate",table_spot,Vector3(-.897,.89,.314),-.11,.891)
    kit.make("Plate",table_spot,Vector3(.885,.89,.314),.12,.891)
    examples.append(kit.make("Pie",table_spot,Vector3(-.897,.914,.314),-.11,.917))
    examples.append(kit.make("Roll",table_spot,Vector3(.885,.914,.314),.12,1.))
    fire=MeshInstance3D.new()
    var flame=QuadMesh.new()
    var mat=ShaderMaterial.new()
    flame.size=Vector2(.827,.534)
    mat.shader=preload("res://shaders/oven.gdshader")
    fire.mesh=flame
    fire.material_override=mat
    fire.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    oven_spot.add_child(fire)
    fire.position=Vector3(.0,1.109,.878)
    draught.setup(self)
    fire.visible=false
    town.hatch.visible=true
    cash_register.setup(self)
    sash.setup(self)
    refresh()
    swing=counter_wish
    move_awning()
func finish_shaping():
    # Dragging a pastry after its short input lock should lift the whole
    # pastry, even if the apricots were still in flight to its plate.
    rolling.settle()
    exchange.clear()
    handmade.set_down()
    for piece in moving:
        if is_instance_valid(piece[0]): piece[0].free()
        if is_instance_valid(piece[4]): piece[4].scale=Vector3(.89,.69,.89)
    moving.clear()
func refresh():
    finish_shaping()
    for thing in setup_items:
        if is_instance_valid(thing): thing.free()
    setup_items.clear()
    ingredients.clear()
    slices.clear()
    empty_slots.clear()
    bread_slots.clear()
    saucers.clear()
    if is_instance_valid(pan): pan.free()
    pan=null
    # One copy of each ingredient. Neither basket is the worktop.
    var in_transit=shop.carried_home | (shop.delivery[3] if shop.delivery else 0)
    var count=0 if shop.phase>=Book.PACKED or in_transit&64 else shop.dough()
    for i in 4:
        var prefix="Dough"
        var loc=Vector3(-.974+(i%2)*.222,.927,-.158+floor(i/2.)*.231)
        var f=kit.make(prefix,table_spot,loc,i*.264,1.11)
        f.visible=i<count
        if counter_screen:counter_screen.attach(f)
        ingredients.append(f)
        setup_items.append(f)
    var layer_count=shop.fruit()
    for i in range(6):
        if in_transit&(1<<i): layer_count-=1
    for i in range(6):
        var theta=TAU*i/5.
        var x=.842+.151*sin(theta) if i<5 else .842
        var z=-.09+.151*cos(theta) if i<5 else -.09
        var y=1.082 if i<5 else 1.159
        var f=kit.make("Apricotgold",table_spot,Vector3(x,y,z),theta,.99)
        f.visible=i<layer_count
        if counter_screen:counter_screen.attach(f)
        ingredients.append(f)
        setup_items.append(f)
    if shop.phase< Book.PACKED:
        pan=kit.make("Pan",layer,table_target)
        for i in shop.tray.size():
            var roll=kit.make(Book.MODELS[shop.tray[i]],pan,SLOTS[i],.037*float(i%2),.89)
            warm_piece(roll)
            Floret.mount(shop,kit,roll,i,pastry_mat)
            roll.scale.y=.69
            slices.append(roll)
        for j in range(shop.tray.size(),4):
            var plate=kit.make("Plate",pan,SLOTS[j],0.,.56)
            plate.scale.y=.37
            empty_slots.append(plate)
        if counter_screen:counter_screen.attach(pan)
    if shop.phase in [Book.OPEN,Book.CLOSED] and not shop.outdoor:
        for i in 4:
            var p=Vector3(1.686+i*.6,SILL,3.75)
            var plate=kit.make("Plate",window_spot,p,0.,1.36)
            setup_items.append(plate)
            saucers.append(plate)
            if i>=shop.tray.size(): continue
            # Keep both batches of the same recipe distinguishable, even
            # on a tall roll. The window looks back into the square.
            var turn=.3*i
            if shop.trimmings[i]:
                var angle=Floret.ANGLES[floori((shop.trimmings[i]-1)*.25)]
                turn=PI+.177*(i-1.5)-.416*angle
            var good=kit.make(Book.MODELS[shop.tray[i]],plate,Vector3(0,.022,0),turn,.97)
            Floret.mount(shop,kit,good,i)
            good.visible=not shop.sold.has(i)
            if shop.day==1 and shop.paper_ship and good.visible:
                preload("res://actors/chart.gd").stow(good,shop.paper_ship-1)
            bread_slots.append(good)
    counter_wish=1. if shop.phase in [Book.OPEN,Book.CLOSED] and not shop.outdoor else .108
func move_awning():
    town.awning.scale.z=maxf(.012,swing)
    town.awning.scale.y=maxf(.11,swing)
    sash.rest(clampf((swing-.108)/.892,.0,1.))
func prep_camera(lens,time=.56):
    var spot=table_pos+Vector3(0,1.098,-.051)
    lens.staging(table_pos+Vector3(0.,2.257,1.99),spot,43.,time)
func bake_camera(lens,time=.59):
    lens.staging(oven_pos+Vector3(-.018,1.306,2.767),oven_pos+Vector3(.493,.963,.167),35.5,time)
func counter_camera(lens,time=.0):
    # The counter shot looks out to the square from behind the shelves.
    lens.cam.near=1.968
    lens.staging(window_pos+Vector3(.0,2.256,-2.191),window_pos+Vector3(.076,1.361,.18),40.91,time)
func tray_point(slot:int):
    return table_target+SLOTS[slot]+Vector3.UP*.074
func give_tray():
    var tray=kit.make("Pan",null,Vector3.ZERO,0.,PAN_SIZE)
    for j in shop.tray.size():
        var bun=kit.make(Book.MODELS[shop.tray[j]],tray,SLOTS[j],.13*j,.86)
        Floret.mount(shop,kit,bun,j,pastry_mat if shop.phase==Book.PACKED else null)
        if shop.phase==Book.PACKED:
            warm_piece(bun)
            bun.scale.y=.68
    hero.body.carry_object(tray)
func mixing(k,placed=false,drop=Vector3.INF):
    if shaping>0.: return false
    if not shop.add(k): return false
    refresh()
    shaping=.29
    var last=slices[-1]
    last.scale=Vector3.ONE*.001
    handmade.quick(self,k,last,placed)
    var q=last.global_position
    var point=q if placed else ingredients[shop.dough()].global_position
    if not placed:
        rolling.start(kit.make("Dough",layer,point),point,q)
    else:
        moving.append([kit.make("Dough",layer,q),q,q,.0,last])
    for j in (2 if k==0 else 1):
        var origin=ingredients[4+shop.fruit()+j].global_position
        if drop!=Vector3.INF and j==0: origin=drop
        var packet=kit.make("Apricotgold",layer,origin,.19)
        moving.append([packet,origin,q,j*.047-(.0 if placed else rolling.DELAY),last])
        if not placed: packet.hide()
    return true
func adjust(i=-1):
    if shaping>0.: return false
    if not shop.remove(i): return false
    rolling.look_time=.48
    refresh()
    shaping=.112
    return true
func open_oven():
    working=true
    draught.enter()
    if not is_instance_valid(hero.body.carry) or hero.body.vessel!="Pan": give_tray()
    pan=hero.body.carry
    pan.reparent(layer,true)
    hero.body.carry=null
    for good in pan.get_children():
        if good is Node3D and good.get_meta("model","") in ["Roll","Pie"]:
            slices.append(good)
    pastry_mat.set_shader_parameter("browning",.0)
    temp=.123
    browning=.0
    time_in_oven=.0
    in_zone=.0
    cooked=.0
    golden=.0
func heating(dt,holding,lever=-1.):
    # Maintaining an amber glow shortens the bake and earns extra smiles.
    # Patience also works. Ingredients never burn or vanish.
    time_in_oven+=dt
    var net=.57 if holding else -.293
    if lever>=.0:
        # Keep the digital extremes exact. A short slack band in the
        # centre lets someone hold a good oven without fighting jitter.
        net=.57*clampf((lever-.549)/.451,.0,1.)-.293*clampf((.451-lever)/.451,.0,1.)
    temp=clampf(temp+dt*net,.124,1.)
    var good=temp>=.437 and temp<=.757
    in_zone=lerpf(in_zone,1. if good else 0.,1.-exp(-dt*12.))
    if good: golden+=dt
    browning=minf(1.,browning+dt*(.063+.17*in_zone+.022*temp))
    return browning>=1.
func finish_bake(cancelled=false):
    working=false
    var quality=3 if golden>=2.95 else (2 if golden>=1. else 1)
    var ready=not cancelled and shop.bake(quality)
    for good in slices:
        good.scale=Vector3(.86,.86 if ready else .68,.86)
        if ready:
            Floret.tint(good,kit.paint("Pastry"))
            for child in good.get_children():
                if child is MeshInstance3D: child.material_override=kit.paint("Pastry")
    # Both palms are on the rim on this frame. Attaching a new prop
    # normally estimates a board from the empty palms. Here it would
    # move the very same pan a second time at the end of the reach.
    var seat=hero.body.item_spot.transform
    pan.get_parent().remove_child(pan)
    hero.body.carry_object(pan)
    hero.body.item_spot.transform=seat
    pan=null
    refresh()
func tick(dt):
    cash_register.tick(dt)
    exchange.tick(dt)
    handmade.quick_step(dt)
    elapsed+=dt
    handmade.move_pan(self,dt)
    var hour=5.81+land.hour_of_day*13.76
    hour_hand.rotation.z=-hour*(TAU/12.)
    minute_hand.rotation.z=-fposmod(hour,1.)*TAU
    shaping=maxf(.0,shaping-dt)
    var t=elapsed
    if not sash.active and swing!=counter_wish:
        swing=move_toward(swing,counter_wish,dt*1.31)
        move_awning()
    pastry_mat.set_shader_parameter("browning",browning if working else .0)
    pastry_mat.set_shader_parameter("hearth",cooked)
    if not moving.is_empty():
        for r in moving.duplicate():
            var packet=r[0]
            if not is_instance_valid(packet):
                moving.erase(r)
                continue
            r[3]+=dt
            if r[3]<.0: continue
            packet.show()
            var k=clampf(r[3]/.29,0.,1.)
            var jump=.052 if r[1]==r[2] else .317 if r[1].distance_to(r[2])>.41 else .117
            packet.global_position=r[1].lerp(r[2],smoothstep(.0,1.,k))+Vector3.UP*(sin(k*PI)*jump)
            packet.rotate_y(dt*7.)
            packet.scale=Vector3.ONE*maxf(.011,1.-smoothstep(.67,1.,k))
            if is_instance_valid(r[4]): r[4].scale=Vector3(1.,.763,1.)*maxf(.01,.91*smoothstep(.44,.942,k))
            if k>=1.:
                packet.free()
                moving.erase(r)
    var desired=1. if working else 0.
    cooked=move_toward(cooked,desired,dt*2.44)
    town.hatch.position.x=sin(cooked*1.31)*.568
    town.hatch.position.z=.904+.171*sin(PI*cooked)
    town.hatch.rotation.y=1.56*cooked
    if working:
        if not transfer.active:
            pan.position=oven_target+Vector3(.00566,.0,.062745)
            pan.rotation.y=PI+.09
        for i in slices.size():
            var bread=slices[i]
            var rise=smoothstep(.0,.941,browning+.047*sin(1.36*i))
            var puff=.013*sin(3.1*time_in_oven+1.51*i)*rise
            bread.scale.y=.68+.181*rise+puff
            bread.scale.x=.86+.033*rise-.22*puff
            bread.scale.z=.86+.033*rise-.18*puff
    fire.visible=working
    if working:
        fire.material_override.set_shader_parameter("roll",elapsed)
        fire.material_override.set_shader_parameter("heat",temp)
func hand_positions(i):
    return window_pos+Vector3(-.9+i*.6,1.18,.07)
func pick_bun(lens,point,selling=false,ratio=1.):
    var dist=69.*ratio
    var pick=-1
    for i in shop.tray.size():
        if selling and shop.sold.has(i): continue
        var p=hand_positions(i) if selling else tray_point(i)
        var d=lens.cam.unproject_position(p).distance_to(point)
        if d<dist: dist=d;pick=i
    return pick
