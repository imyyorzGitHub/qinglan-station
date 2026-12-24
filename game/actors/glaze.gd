extends RefCounted
## A second, optional use for produce from the yard. The committed
## business transaction is the hand-off, never the first drop of syrup.
const N=preload("res://systems/nectar.gd")
const Syrup=preload("res://actors/syrup.gd")
const Cradle=preload("res://actors/cradle.gd")
const COUNTER=1.968
const CLOSE=.497
const MOULDS=["心形","小花","漩涡"]
const SPOON=.134
const DIP=.713
const POUR=1.577
const END=.617
const LIMIT=.654
var paint=preload("res://actors/frosting.gd").new()
var g
var b
var kitchen
var kit
var man
var view
var spoon
var vessel
var cart
var trundles=[]
var pinions=[]
var roll_angle=.0
var wheel_yaw=.0
var clearance=1.
var amber
var bead
var syrup
var pos
var glass
var plate
var home
var floor_probe
var counter
var eye
var focus
var side=1.
var active=false
var stage=""
var customer=-1
var person=""
var index=-1
var recipe=-1
var item
var pattern=0
var need=0
var count=0
var age=.0
var time=.0
var cursor=Vector2.ZERO
var desired=Vector2.ZERO
var pointer=-1
var drawing=false
var auto=false
var samples=0
var error=.0
var where=""
var strokes=[]
var tip=Vector3.ZERO
var approach=Vector3.ZERO
var finish=Vector3.ZERO
var prize=0
var flowers=[]
var tray_started=false
func setup(game):
    g=game
    b=g.book
    man=g.hero.body
    kitchen=g.galley
    kit=g.town.kit
    view=g.lens
    paint.setup()
    spoon=kit.make("Dipper",g.town)
    bead=kit.make("Glazedrop",g.town)
    syrup=Syrup.make(g.town)
    cart=kit.make("Honeybus",g.town)
    vessel=kit.make("Honeyjar",cart,Vector3.UP*.0473,PI,1.217)
    var bee=kit.make("Bumble",cart,Vector3(.0,.077,-.098),PI,1.398)
    for model in [bee,vessel,spoon]:
        for child in model.get_children():
            if child is MeshInstance3D:child.material_override=kit.paint("Held")
    for side_x in [-1.,1.]:
        var wing=kit.make("Beefoil",bee,Vector3(side_x*.007,.012,.002))
        pinions.append(wing)
        for z in [-1.,1.]:
            trundles.append(kit.make("Tinywheel",cart,Vector3(side_x*.0566,.0139,z*.0573)))
    amber=kit.make("RawHoney",vessel)
    counter=kitchen.window_pos+Vector3(-.004,kitchen.SILL,-.128)
    cart.position=counter
    reset()
func idle():
    return g.mode=="counter" and not kitchen.sash.active and b.honey>0 and b.home
func ready():
    return idle() and b.phase==b.OPEN and g.crowd.can_serve() and g.quest.sold_time<=.0 and g.craft.pointer<0
func stock():
    return maxi(0,N.available(b)-count) if active else N.available(b)
func reset():
    if active:
        pointer=-1
        finish_pose()
    active=false
    pointer=-1
    stage=""
    tray_started=false
    cart.hide()
    vessel.hide()
    spoon.hide()
    bead.hide()
    syrup.hide()
    paint.clear()
    strokes=[]
    item=null
    flowers=[]
func measure(left):
    var level=clampf(left/3.,.0,1.)
    amber.visible=level>.001
    amber.position.y=.039+.072*level
    amber.scale=Vector3.ONE*lerpf(1.05,.721,smoothstep(.42,.99,level))
func tick(dt):
    if active:return
    var visible=idle() and N.available(b)>0
    cart.visible=visible
    vessel.visible=visible
    if visible:
        if not tray_started:
            tray_started=true
            age=.0
        age+=dt
        cart.position=counter
        cart.scale=Vector3.ONE*maxf(.003,smoothstep(.005,.342,age))
        wingbeat(.0)
        measure(N.available(b))
    else:tray_started=false

func begin(slot=-1):
    if not idle() or active or not ready():return
    var row=b.sold.size()
    if not N.can_give(b):
        g.tell("这位街坊想要 %d 勺，今天还剩 %d 勺。"%[N.orders(b.day)[row][0],stock()],2.31,"也可以直接递上原味点心。")
        return
    if slot>=0 and (slot>=b.tray.size() or slot in b.sold or b.tray[slot]!=b.order()):
        g.tell("先挑一份"+b.name_of(b.order())+"吧。")
        return
    index=slot if slot!=-1 else g.quest.selected_slot
    if index not in b.remaining_slots() or b.tray[index]!=b.order():
        for k in b.remaining_slots():
            if b.tray[k]==b.order():index=k;break
    g.hands.reset_press()
    g.toast_time=.0
    g.banner_time=.0
    customer=row
    person=g.crowd.ALIASES[g.crowd.order_key()]
    g.crowd.where(g.crowd.order_key()).talk=false
    item=kitchen.bread_slots[index]
    plate=item.global_position
    recipe=b.tray[index]
    need=N.orders(b.day)[customer][0]
    prize=N.orders(b.day)[customer][1]
    count=0
    time=.0
    error=.0
    samples=0
    pattern=(b.day+customer-2)%3
    drawing=false
    auto=false
    strokes=[]
    flowers=[]
    g.quest.selected_slot=index
    paint.prepare(item,recipe,need)
    side=-1. if index>=2 else 1.
    # The jar fits in the gap between two plates on the deep shop sill.
    clearance=1.
    glass=plate+Vector3(.300*side,.0,.056)
    glass.y=counter.y
    home=man.global_transform
    floor_probe=man.terrain
    man.terrain=null
    pos=g.land.at(plate.x-.091*side,plate.z+.33)
    pos.y=counter.y-.856
    focus=plate+Vector3(side*.044,.106,.0)
    eye=focus+Vector3(-.046*side,.659,-.637)
    active=true
    view.staging(eye,focus,32.44,.167 if g.prefs.reduced else .598)
    cart.show()
    vessel.show()
    cart.position=counter
    cart.scale=Vector3.ONE
    g.sound.play("ceramic",-5.91,1.32,.301)
    dip()
func dip():
    stage="dip"
    age=.0
    cursor=Vector2.ZERO
    drawing=false
    samples=0
    spoon.show()
    syrup.hide()
    bead.hide()
    approach=tip if count else glass+Vector3(side*.061,.296,.033)
func choose(k):
    if stage in ["dip","ready"]:pattern=posmod(k,MOULDS.size())
func confirm():
    if stage=="done":give()
    elif stage=="dip":
        auto=true
    elif stage=="ready":
        auto=true
        trace()
    elif stage=="draw" and drawing and paint.total>.003:
        seal()
func trace():
    stage="draw"
    drawing=false
    age=.0
    pointer=-1
    strokes.append(paint.begin())
    cursor=curve(.0)
    g.sound.play("drop",-5.8,1.33,.172)
func begin_manual():
    stage="draw"
    drawing=true
    auto=false
    age=.0
    strokes.append(paint.begin())
    g.sound.play("drop",-5.7,1.03)
func clear_touch():
    if pointer<0:return
    pointer=-1
    if drawing:cancel_stroke()
func drag_start(i,p):
    if stage!="ready" or pointer>=0:return
    var v=locate(p)
    if v.length()>1.49:return
    pointer=i
    cursor=v.limit_length()
    desired=cursor
    begin_manual()
    paint.draw(cursor)
func drag(p):
    if pointer!=-1 and drawing:
        desired=locate(p).limit_length()
        traverse(desired)
func release(p,cancelled=false):
    pointer=-1
    if not drawing:return
    if cancelled:
        cancel_stroke()
        return
    traverse(locate(p).limit_length())
    if paint.total<.009:
        cancel_stroke()
        confirm()
    else:seal()
func locate(p):
    var camera=view.cam
    var origin=camera.project_ray_origin(p)
    var ray=camera.project_ray_normal(p)
    if ray.y>=-.003:return Vector2.INF
    var y=plate.y+(.119 if recipe==0 else .157)
    var local=Vector3.ZERO
    for i in 3:
        local=item.to_local(origin+ray*((y-origin.y)/ray.y))
        var q=Vector2(local.x,local.z)
        if q.length()>.124:break
        y=item.to_global(paint.sample(q)).y
    return Vector2(local.x,local.z)/paint.radius
func local_path(p):
    var v=item.global_basis.orthonormalized().inverse()*Vector3(-p.x,.0,-p.y)
    return Vector2(v.x,v.z)
func curve(t):
    var a=t*TAU
    var q=Vector2.ZERO
    var small=1.-count*.27
    if pattern==0:
        var c=sin(a)
        var h=.8125*cos(a)-.3125*cos(2.*a)-.125*cos(3.*a)-.0625*cos(4.*a)
        q=Vector2(c*c*c,h+.126)*(.879*small)
    elif pattern==1:
        q=Vector2(sin(a),cos(a))*((.619+.295*cos(5.*a))*small)
    else:
        a*=1.811-.304*(need-1)
        a+=TAU*count/need
        q=Vector2(sin(a),cos(a))*(.097+.834*t)
    return local_path(q)
func steer(dt):
    var h=g.hands
    if pointer!=-1 or auto:return
    var v=Vector2(float(h.key(KEY_D))-float(h.key(KEY_A)),float(h.key(KEY_W))-float(h.key(KEY_S)))
    if h.joy>=0:v+=Vector2(1.,-1.)*h.axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
    if v.length()>.01:
        if stage=="ready":begin_manual()
        if drawing:traverse((cursor+local_path(v.limit_length())*dt*2.51).limit_length())
func traverse(to):
    if not drawing:return
    cursor=to
    paint.draw(cursor)
    if paint.total>=LIMIT:seal()
func cancel_stroke():
    if not drawing:return
    var stroke=strokes.pop_back()
    stroke.queue_free()
    paint.sequence-=1
    drawing=false
    stage="ready"
    pointer=-1
    age=.0
    syrup.hide()
func seal():
    if stage!="draw":return
    paint.flush()
    stage="lift"
    drawing=false
    pointer=-1
    age=.0
    finish=tip
    syrup.hide()
    g.sound.play("tinkle",-7.17,1.07+.093*count)
    g.life.fire(paint.contact(cursor),6,.157,Color("ffe377"))
    count+=1
func redo():
    if not active or stage=="give":return
    for mark in strokes:
        if is_instance_valid(mark):mark.queue_free()
    strokes=[]
    flowers=[]
    paint.prepare(item,recipe,need)
    view.staging(eye,focus,32.44,.173 if g.prefs.reduced else .46)
    pointer=-1
    count=0
    auto=false
    dip()
    g.sound.play("china",-6.6,1.14)
func give():
    if not active or stage!="done" or count!=need:return
    stage="give"
    age=.0
    kitchen.counter_camera(view,.152 if g.prefs.reduced else END)
    view.cam.near=CLOSE
    g.sound.play("slide",-8.13,1.22)
func finish_pose():
    man.hat_angle=.0
    man.tea_reach=.0
    man.tea_lean=.0
    man.smile_override=.0
    man.global_transform=home
    man.terrain=floor_probe
    g.hero.focus=g.crowd.eye(g.crowd.order_key())
    view.cam.near=COUNTER
    g.hands.reset_press()
func cancel():
    if not active:return
    for mark in strokes:
        if is_instance_valid(mark):mark.queue_free()
    reset()
    kitchen.counter_camera(view)
    g.fade=.351
    g.sound.play("ceramic",-6.88,.88)
func deliver():
    # Keep the syrup and blossoms attached to this very mesh when it is
    # reparented to the paper wrapping in Passover.assign().
    reset()
    kitchen.counter_camera(view)
    g.quest.serve(index,null,true)
func wingbeat(speed):
    var tilt=.46+.137*cos(g.clock*4.822)+speed*.583*sin(g.clock*28.88)
    pinions[0].basis=Basis(Vector3.BACK,-tilt)*Basis.from_scale(Vector3(-1.,1.,1.))
    pinions[1].rotation.z=tilt
func caddy_at(t):
    if absf(glass.x-counter.x)<.04:return counter.lerp(glass,t)
    # Turn through the two gaps. The rim of every ceramic plate is
    # 20.1 cm from its centre and the tray has a nine-centimetre skirt.
    var here=counter.lerp(glass,smoothstep(.19,.659,t))
    var behind=kitchen.window_pos.z-.358
    var pull=smoothstep(.0,.231,t)
    here.z=lerpf(lerpf(counter.z,behind,pull),glass.z,smoothstep(.618,.981,t))
    return here
func drive(t):
    var here=caddy_at(t)
    var delta=here-cart.position
    var gap=delta.length()
    if gap>.00001:
        wheel_yaw=atan2(delta.x,delta.z)
        roll_angle+=gap/.0139
        var swivel=Basis(Vector3.UP,wheel_yaw)
        for tire in trundles:tire.basis=swivel*Basis(Vector3.RIGHT,roll_angle)
    for dish in kitchen.saucers:
        clearance=minf(clearance,dish.global_position.distance_to(here))
    cart.position=here
    wingbeat(minf(1.,gap*38.))
func travel():
    var ease=.179 if g.prefs.reduced else .598
    var in_shot=smoothstep(.0,ease,time)
    var back=smoothstep(.0,.152 if g.prefs.reduced else END,age) if stage=="give" else .0
    var t=in_shot*(1.-back)
    view.cam.near=lerpf(COUNTER,CLOSE,t)
    drive(t)
    var hold=smoothstep(.057,ease,time)*(1.-back)
    var lean=.076*smoothstep(.05,.423,age)*(1.-smoothstep(.45+(.26 if not count else .0),.84+(.24 if not count else .0),age)) if stage=="dip" else 0.
    var station=home.origin.lerp(pos+Vector3(side*lean,.0,.0),hold)
    var dist=man.position.distance_to(station)
    man.position=station
    man.rotation.y=lerp_angle(home.basis.get_euler().y,PI,hold)
    man.hat_angle=.0
    man.hat_angle=-.267*hold
    man.tea_reach=.046*hold
    man.tea_lean=.062*hold
    man.smile_override=(.34+.563*(smoothstep(.0,.37,age) if stage=="done" else .0))*hold
    man.target=plate+Vector3.UP*.272
    return dist
func operate(head,axis,amount,speed):
    var grip=head-axis*SPOON
    var who=-side
    var suffix="R" if who<.0 else "L"
    var spot=man.to_local(grip)
    var base=man.bone("Arm"+suffix).origin
    var aim=(spot-base).normalized()
    var twist=Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.UP,-who*1.107)
    var pad=Vector3(-who*.019,-.051,.009)
    var palm=Basis(Quaternion((twist*pad).normalized(),aim))*twist
    var wrist=spot-palm*pad
    var pole=Vector3(who*.971,-.38,-.15)
    Cradle.solve(man,who,wrist,palm,pole,amount)
    man.fingers(who,suffix,.38+.743*amount,.033)
    # Move the entire dipper with the hand during the pickup instead of
    # shearing the arm. At full extension check contact on the grip.
    var here=man.to_global(man.bone("Hand"+suffix)*pad)
    if amount>=.9999 and grip.distance_to(here)>error:
        error=grip.distance_to(here)
        where=str(stage," ",age," shoulder ",base," aim ",spot," head ",head-plate," pos ",man.position-plate," length ",spot.distance_to(base))
    var pivot=here
    var roll=speed*1.7+time*.78
    spoon.global_transform=Transform3D(Basis(Quaternion(Vector3.BACK,axis))*Basis(Vector3.BACK,roll),pivot)
    tip=head
    var extent=clampf(amount*.97+.051,.005,1.)
    spoon.scale=Vector3.ONE*extent
    spoon.visible=extent>.088
func garnish():
    var top=.0
    for j in 3:
        var p=Vector2(cos(j*2.01),-sin(j*2.01))*.047
        top+=paint.sample(p).y
    var flower=kit.make("Gilded",item,Vector3(.0,top/3.+.0081,.0))
    flower.scale=Vector3.ONE*.01
    flowers.append(flower)
    strokes.append(flower)
func step(dt):
    time+=dt
    age+=dt
    var distance=travel()
    man.tick(dt,minf(3.97,distance/maxf(.001,dt))*(1.-smoothstep(.272,.531,time)) if stage!="give" else distance/maxf(.001,dt))
    RenderingServer.global_shader_parameter_set("girl_position",man.position)
    if stage=="give":
        if age>=(.167 if g.prefs.reduced else END):deliver()
        return
    var stream=.0
    var hold=1.
    var steeps=.0
    var turn=.0
    var sink=vessel.global_position+Vector3.UP*.124
    var axis=Vector3(.184*side,-.565,-.806).normalized()
    var above=plate+Vector3.UP*(.225 if recipe==0 else .273)
    var head=above
    var honey=stock()*1.
    var t=age
    if stage in ["ready","draw"]:steer(dt)
    match stage:
        "dip":
            var wait=.0 if count>0 else .275
            var dip=smoothstep(wait+.0,wait+.378,t)
            var up=smoothstep(wait+.396,wait+DIP,t)
            if not count:hold=smoothstep(.107,wait+.343,t)
            head=approach.lerp(sink,dip)
            head.y+=.046*sin(dip*PI)
            head=head.lerp(above,up)
            head.y+=.081*sin(up*PI)
            steeps=dip*(1.-up)
            axis=axis.lerp(Vector3(.0,-1.,.0),smoothstep(.026,.665,steeps)).normalized()
            if t>=wait+.358 and t-dt<wait+.358:g.sound.play("glug",-7.9,1.42)
            if t>=wait+DIP:
                stage="ready"
                age=.0
                if auto:trace()
        "ready":
            head.y+=sin(time*4.51)*.007
            head.x+=.008*cos(time*2.43)
        "draw":
            t=age
            if auto:
                var progress=clampf((t-.209)/POUR,.0,1.)
                var goal=roundi(progress*159.)
                while samples<=goal:
                    cursor=curve(float(samples)/159.)
                    paint.draw(cursor)
                    samples+=1
                turn=progress
            var ratio=smoothstep(.0,.188,t)
            var target=paint.contact(cursor)
            head=above.lerp(target+Vector3.UP*.106,ratio)
            stream=ratio
            if drawing:turn=paint.total*1.84
            honey-=.95*clampf(turn,.0,1.)
            paint.flush()
            if auto and samples>=160:seal()
        "lift":
            var lift=smoothstep(.0,.354,t)
            head=finish.lerp(above+Vector3(.0,.072,.0),lift)
            if count>=need:
                hold=1.-lift
                if flowers.is_empty():garnish()
                flowers[-1].scale=Vector3.ONE*maxf(.001,lift*(1.13-.13*lift))
            if t>.381:
                if count<need:dip()
                else:
                    stage="done"
                    age=.0
                    var see=plate+Vector3(-side*.128,.733,-.89)
                    var at=plate+Vector3(.0,.196,.043)
                    view.staging(see,at,37.87,.239 if g.prefs.reduced else .714)
        "done":
            hold=.0
    measure(honey)
    if hold>.001:operate(head,axis,hold,turn)
    else:spoon.hide()
    var base=head+Vector3.DOWN*.022
    var reach=clampf((stream-.25)*1.46,.0,1.)
    var width=(.00579+.00081*sin(time*18.93))*reach
    if reach>.02 and stage=="draw":
        var low=base.lerp(paint.contact(cursor),reach)
        Syrup.pour(syrup,base,low,width)
    else:syrup.hide()
    var show=hold*(1.-steeps)*(.561+.174*sin(time*8.87))
    bead.visible=show>.006 and stage not in ["done","lift"] and not (stage=="dip" and t<DIP*.69)
    if bead.visible:
        bead.global_position=base
        bead.scale=Vector3(show,show*1.24,show)
