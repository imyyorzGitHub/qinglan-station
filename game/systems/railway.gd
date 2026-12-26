extends RefCounted
## Grandma's half-coin railway. The price at each end controls both scales.
## The train on the beam pulls one wagon for each distinct market unlocked.
const Offer=preload("res://systems/offer.gd")
const STOCK="res://assets/props/railway.glb"
const DESK=Vector3(2.69,.842,-1.76)
const SHELF=Vector3(.0,3.862,-2.35)
const SPACE=.667
const END=6.84
var g
var desk:Node3D
var q=Offer.new()
var scales=[]
var rows=[]
var lamps=[]
var convoy=[]
var shelf=[]
var smoke=[]
var selected=0
var message=""
var timer=.0
var explained=false
var pass_time=0.
var moving=false
var old_badge=false
var lock=.0
var ride_length=.0
var drag_slot=-1
var drag_initial=0
var drag_y=.0
func lamp(a,where,parent):
    var pair=[a.prop("Waiting",where,.0,1.,parent),a.prop("Ready",where,.0,1.,parent)]
    lamps.append(pair)
func vehicle(a,key,where,size,parent):
    var coach=a.prop(key,where,.0,size,parent)
    var wheels=[]
    for side in [-1.,1.]:
        for x in ([-.24,.0,.23] if key=="Engine" else [-.175,.175]):
            wheels.append(a.prop("Trainwheel",Vector3(x,.109,.147*side),.0,1.,coach))
    return [coach,wheels]
func roll(rec,x):
    rec[0].position.x=x
    for wheel in rec[1]:
        wheel.rotation.z=-x/(.109*rec[0].scale.x)
func setup(a):
    g=a.g
    a.kit.read(STOCK)
    for name in ["Pie","Roll","Apricotgold","Dough"]:
        a.kit.parts[name]=g.town.kit.parts[name]
    desk=Node3D.new()
    desk.name="LittleStation"
    a.place.add_child(desk)
    desk.position=DESK
    for index in 2:
        var center=Vector3(SPACE*(index*2-1),.0,-.108)
        var base=a.prop("Weighpost",center,.0,1.,desk)
        var pivot=Vector3(.0,.68,.067)
        var arm=a.prop("Yoke",pivot,.0,1.,base)
        var meal=a.prop("Suspended",pivot,-.122,1.,base)
        var parts=a.prop("Suspended",pivot,.122,1.,base)
        a.prop(g.book.MODELS[index],Vector3(.0,-.401,.0),.234,1.16,meal,true)
        a.prop("Dough",Vector3(.0,-.391,.033),-.081,1.211,parts,true)
        a.prop("Apricotgold",Vector3(.068 if index==0 else .011,-.293,-.038),-.04,.997,parts,true)
        if index==0: a.prop("Apricotgold",Vector3(-.076,-.302,-.023),3.21,1.,parts,true)
        scales.append({"pivot":pivot,"arm":arm,"meal":meal,"parts":parts,"angle":.0,"speed":.0,"sway":.0})
        lamp(a,Vector3(.0,.1,.223),base)
        var deck=a.prop("Tariff",Vector3(center.x,.0,.458),.0,1.,desk)
        if index==0: a.prop("Dough",Vector3(-.18,.10,.0),-.163,1.53,deck,true)
        else: a.prop("Apricotgold",Vector3(-.18,.189,.0),-.61,1.37,deck,true)
        var coins=[]
        for j in 3:
            var y=.084+j*.031
            coins.append([a.prop("Fullcoin",Vector3(.18,y,.0),-.217*j,1.,deck),a.prop("Halfcoin",Vector3(.18,y,.0),-.217*j,1.,deck),y,.0])
        rows.append([deck,coins])
    var post=a.prop("Semaphore",Vector3(.0,.0,.324),.0,.774,desk)
    lamp(a,Vector3(.0,.467,.0),post)
    a.prop("Modelrail",Vector3(.0,.0,-.516),.0,1.,desk)
    for j in 6:
        var key="Engine" if j==0 else "Freight"+str(j-1)
        convoy.append(vehicle(a,key,Vector3(.0,.029,-.516),.486,desk))
        shelf.append(vehicle(a,key,SHELF,.964,a.place))
    for s in [-1,1]: a.prop("Tunnel",Vector3(s*3.26,3.832,-1.937),.0,1.,a.place)
    var mesh=SphereMesh.new()
    mesh.radial_segments=11
    mesh.rings=5
    var pigment=StandardMaterial3D.new()
    pigment.albedo_color=Color("fff6da")
    pigment.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mesh.material=pigment
    for j in 12:
        var puff=MeshInstance3D.new()
        puff.mesh=mesh
        puff.visible=false
        a.place.add_child(puff)
        smoke.append(puff)
func sync():
    q.set_day(g.book)
    selected=0
    for s in scales.size():
        var pair=scales[s]
        pair.angle=incline(s)
        pair.speed=.0
        pair.sway=.0
        place_scale(pair)
    update_display(true)
    switch_train()
    stop()
func switch_train():
    var count=0
    for j in 6:
        var have=j==0 or (g.book.departures & (1<<(j-1)))!=0
        var x=.831-count*.359
        if have: count+=1
        convoy[j][0].visible=have
        roll(convoy[j],x)
        shelf[j][0].visible=false
    ride_length=(count-1)*.709
func car_count():
    return roundi(ride_length/.709)
func update_display(immediate=false):
    for i in 3:
        var legal=q.safe(i) if i!=2 else q.fair()
        lamps[i][1].visible=legal
        lamps[i][0].visible=not legal
    for i in 2:
        var n=q.part(i)
        for j in 3:
            var row=rows[i][1][j]
            var whole=n>=j*2+2
            var half=n==j*2+1
            if (whole and not row[0].visible) or (half and not row[1].visible): row[3]=.21
            if immediate: row[3]=.0
            row[0].visible=whole
            row[1].visible=half
func incline(index):
    var diff=q.difference(index)
    return -.368*tanh(diff*.473)
func place_scale(pair):
    var v=Vector3(.41*cos(pair.angle),.41*sin(pair.angle),.0)
    pair.arm.rotation.z=pair.angle
    pair.meal.position=pair.pivot-v
    pair.parts.position=pair.pivot+v
    pair.meal.rotation.z=pair.sway
    pair.parts.rotation.z=-pair.sway
func scales_step(dt):
    for i in 2:
        var pair=scales[i]
        var goal=incline(i)
        var steps=ceili(dt*83.)
        for n in steps:
            var d=dt/steps
            pair.speed+=((goal-pair.angle)*91.-pair.speed*8.31)*d
            pair.angle+=d*pair.speed
            pair.sway=lerpf(pair.sway,pair.speed*.068,1.-exp(-d*12.93))
        place_scale(pair)
        for row in rows[i][1]:
            if row[3]>.0:
                row[3]=maxf(.0,row[3]-dt)
                for j in 2: row[j].position.y=row[2]+.212*pow(row[3]/.21,1.86)

func begin():
    g.state("station")
    g.loft.pose(Vector3(2.69,2.22,.161),Vector3(2.69,1.141,-1.727),44.6,.0 if g.prefs.reduced else .61)
    if g.prefs.reduced: g.fade=.54
    selected=0
    drag_slot=-1
    explained=not g.flag("station")
    message=""
    timer=.0
    lock=.28
    g.sound.play("letter",-3.)
    g.save_game(false)
func adjust(index,delta):
    if moving: return
    selected=index
    if not q.set_price(index,q.part(index)+delta):
        g.sound.play("thud",-7.)
        return
    var old_light=lamps[2][1].visible
    g.book.quote=[q.flour,q.fruit]
    explained=true
    update_display()
    g.sound.play("coin",-8.7,1.2+q.part(index)*.049)
    if q.fair() and not old_light: g.sound.play("paid",-4.,1.13,.19)
    timer=.0
func offer_help():
    if moving: return
    message=q.observation(g.book)
    timer=4.38
    g.sound.play("letter",-5.,1.23)
func select(digit):
    selected=posmod(digit,2)
    g.sound.play("stamp",-7.,1.23)
func dispatch():
    if moving or lock>.0: return
    old_badge=g.book.departures&q.stamp!=0
    if not q.stamp_ticket(g.book):
        offer_help()
        return
    moving=true
    pass_time=.0
    timer=.0
    drag_slot=-1
    g.state("train")
    g.hero.body.pose("wave",1.97)
    g.save_game(false)
    g.sound.play("engine",3.6)
    g.sound.play("tinkle",-5.,1.37,.33)
    switch_train()
func board(t):
    var rate=clampf((t-1.03)/4.93,.0,1.)
    var length=ride_length+6.52
    var pos=-3.26+length*rate
    var count=0
    for j in 6:
        var train=shelf[j]
        if not convoy[j][0].visible:
            train[0].visible=false
            continue
        var x=pos-.709*count
        train[0].visible=absf(x)<3.21
        roll(train,x)
        count+=1
    for i in smoke.size():
        var puff=smoke[i]
        var age=fposmod(t*.997+i*.08333,1.)
        var swing=sin(i*5.921+age*1.27)
        var x=pos+.23-(length/4.93-.33)*age+.036*cos(i*3.79)
        puff.visible=absf(x)<2.7 and t>1.28 and t<6.19
        if not puff.visible: continue
        puff.position=SHELF+Vector3(x,.548+age*.47+.057*swing,.033*sin(i*2.67+age*4.1))
        puff.scale=Vector3(1.18,.92,1.)*(.14+.049*swing+.236*age)*smoothstep(.0,.126,age)*(1.-smoothstep(.49,.996,age))
    return pos
func travel(t):
    var pos=board(t)
    var count=0
    for j in 6:
        var train=convoy[j]
        if not train[0].visible: continue
        var u=smoothstep(.25,1.34,t)
        roll(train,lerpf(.83,1.13,u)-.359*float(count))
        count+=1
    if t<.29: return
    var x=clampf(pos-ride_length*.5,-1.54,1.54)
    var cam=Vector3(x*.713,4.29,-.107)
    var look=Vector3(x*.846,4.04,-2.36)
    if g.prefs.reduced:
        cam=Vector3(.0,4.066,1.782)
        look=Vector3(.0,4.097,-2.36)
    if g.elapsed<1. or not g.lens.still_moving():
        g.lens.track(g.loft.place.to_global(cam),g.loft.place.to_global(look),49.)
func stop():
    moving=false
    pass_time=.0
    drag_slot=-1
    for rec in shelf: rec[0].visible=false
    for puff in smoke: puff.visible=false
func return_to_room():
    var ride=moving
    stop()
    switch_train()
    g.loft.resume(.64)
    if ride:
        var result="又跑了一圈。" if old_badge else "第 %d 节车厢挂上了！"%car_count()
        if car_count()==5 and not old_badge: result="五节车厢，全都到站。"
        if car_count()==1 and not old_badge:
            var when="明早" if g.book.phase==g.book.CLOSED else "今天"
            result="听，楼下的发条鸭醒啦！"+when+"让它去取货吧。"
        g.loft.say("妈妈",result+"  "+receipt(),7.1)
        g.loft.mother.pose("wave",1.72)
        g.sound.play("tinkle",-3.)
    g.save_game(false)
func receipt():
    var plain="%s 枚，正好是今天卖面包的上限。"%q.price(q.truck())
    if g.book.phase==g.book.WAIT:
        return "一车 %s 枚，楼下的小木盒也跟着换价啦。"%q.price(q.truck())
    if g.book.phase==g.book.CLOSED and g.book.projected()*2<q.truck():
        return "今天卖了 %d 枚，最多原来能卖 %s 枚。"%[g.book.projected(),q.price(q.truck())]
    return plain
func tick(dt):
    lock=maxf(.0,lock-dt)
    timer=maxf(.0,timer-dt)
    if moving:
        var old=pass_time
        pass_time+=dt
        if old<.29 and pass_time>=.29:
            if g.prefs.reduced: g.fade=1.
            g.loft.pose(Vector3(-1.08,4.29,-.107),Vector3(-1.303,4.04,-2.36),49.,.0 if g.prefs.reduced else .91)
        travel(pass_time)
        if pass_time>=END: return_to_room()
    scales_step(dt)
var drag_id=-1
func hit_scale(p):
    var view=g.lens.cam
    var best=-1
    var r=view.get_viewport().get_visible_rect().size.y*.142
    for i in 2:
        var projected=view.unproject_position(rows[i][0].to_global(Vector3(.0,.137,.0)))
        var delta=(projected-p)/Vector2(1.428,.916)
        if delta.length()<r:
            r=delta.length()
            best=i
    return best
func traffic_light(p):
    var view=g.lens.cam
    var projected=view.unproject_position(lamps[2][0].global_position)
    return p.distance_to(projected)<view.get_viewport().get_visible_rect().size.y*.104
func drag_price(p):
    var step_size=maxf(23.,g.ui.height()*.069)
    var n=clampi(roundi((drag_y-p.y)/step_size)+drag_initial,0,6)
    var delta=n-q.part(drag_slot)
    if delta!=0: adjust(drag_slot,delta)
func drop_price(cancelled,dragged):
    if cancelled:
        var delta=drag_initial-q.part(drag_slot)
        if delta!=0: adjust(drag_slot,delta)
    elif not dragged: adjust(drag_slot,1 if q.part(drag_slot)<6 else -6)
    drag_slot=-1
