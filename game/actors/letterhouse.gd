extends RefCounted
## On the western cliff the sorting room kept its old porthole. The
## pigeon loft shares the gable with it. The other perch fits a signpost.
const Bird=preload("res://actors/sugar.gd")
const STREET=Vector2(1.24,1.16)
const FLAP=Vector3(-2.53,3.172,3.269)
const SIGN="南风邮局"
const CORE=Vector3(.01233,.0,.0)
const JOINT=Vector3(.01233,.0,-.00564)
var g
var b
var kit
var yard
var front
var vane
var gate
var rail
var bird
var depot=Vector3.ZERO
var high=Vector3.ZERO
var stay=Vector3.ZERO
var capsule
var lid
var insert
var time=.0
var stamps=preload("res://actors/postage.gd").new()
var slots=[]
var pins=[]
var cages={}
var active=false
var taking_air=false
var home_id=0
var atop=Vector3.ZERO
var hop=preload("res://actors/hop.gd").new()
var linger=.0
var look=.0
var angle=.0
var marker

func setup(game):
    g=game
    b=g.book
    yard=g.yard
    yard.changed.connect(restore_boxes)
    var town=g.town
    kit=town.kit
    kit.read(preload("res://assets/props/aviary.glb"))
    var site=town.fronts[4]
    var base=g.land.at(site[1],site[2],-.038)
    front=kit.make("Windpost",town,base,site[3],site[4],46.)
    var label=town.sign_text(front,SIGN,Vector3(.0,2.654,2.934),.332)
    label.visibility_range_end=31.
    slots=stamps.hang(front)
    for i in 4:
        var pin=kit.make("Windpin",front,slots[i].position+Vector3(-.113,.135,.033),.0,1.,13.)
        pins.append(pin)
    var plate=town.sign_text(front,"07",Vector3(-2.18,1.58,2.631),.198)
    plate.visibility_range_end=13.
    gate=kit.make("Posthorn",front,FLAP,.0,1.,28.)
    vane=kit.make("Weathercock",front,Vector3(.0,6.429,1.61),.0,1.,54.)
    depot=front.to_global(Vector3(.0,4.651,2.728))
    high=front.to_global(Vector3(.0,6.973,2.733))
    var at=front.to_global(Vector3(-1.163,.0,3.917))
    stay=g.land.at(at.x,at.z)
    rail=kit.make("Crossing",town,g.land.at(STREET.x,STREET.y,1.98),.52,1.,26.)
    marker=town.signs[0]
    rail.reparent(marker)
    atop=rail.to_global(Vector3(.0,.019,.0))
    bird=Bird.new()
    town.add_child(bird)
    bird.hatch(g)
    capsule=kit.make("Airletter",bird)
    bird.packet=Node3D.new()
    bird.add_child(bird.packet)
    capsule.reparent(bird.packet,false)
    capsule.position=Vector3(.0,-.01615,.00672)
    capsule.rotation.x=-.402
    lid=kit.make("ClipWing",capsule,JOINT)
    insert=kit.make("PostCylinder",capsule,CORE)
    closure(1.,false)
    reset()
    restore_boxes()

func closure(openness,loaded=false):
    lid.rotation.y=-1.927*openness
    insert.visible=loaded

func carrier():
    return capsule.global_transform*Transform3D(Basis(Vector3.UP,.5*PI),CORE)

func reset():
    active=false
    taking_air=false
    home_id=0
    linger=.0
    look=.0
    time=.0
    angle=.54
    bird.perch_at(Transform3D(Basis(Vector3.UP,.54),atop))
    capsule.hide()
    closure(1.,false)
    proofs()

func proofs():
    for i in slots.size():
        slots[i].visible=b.postmarks[i]>0
        pins[i].visible=b.windmarks[i]>0

func receipt(text):
    var msg=b.Promise.reply(b)
    if not msg:return text
    proofs()
    if b.Promise.fit(b):
        g.sound.play("letter",-2.38,1.032,.173)
        g.sound.play("tinkle",-4.3,1.17,.698)
    return msg

func restore_boxes():
    var live={}
    for j in yard.pieces.size():
        if b.purchases[j][0]!=4:continue
        var node=yard.pieces[j]
        if yard.by_flowers(node.position):
            var key=node.get_instance_id()
            if not key in cages:
                cages[key]=kit.make("Letterstand",node,Vector3(.0,1.484,.222),.0,1.,19.)
            live[key]=true
    for key in cages.keys():
        if not key in live:
            if is_instance_valid(cages[key]):cages[key].queue_free()
            cages.erase(key)

func point(key):
    if not key or not key in cages or not is_instance_valid(cages[key]):return atop
    return cages[key].to_global(Vector3(.0,.007,.0))

func yaw(key):
    if key and key in cages and is_instance_valid(cages[key]):return cages[key].global_rotation.y
    return .54

func nest(key):
    return Transform3D(Basis(Vector3.UP,yaw(key)),point(key))

func close_perch(q):
    # Remember the last one until another is closer. No circling between
    # two flower beds while a child is standing on the bisector.
    if not home_id in cages or not b.home:home_id=0
    var at=point(home_id)
    var best=Vector2(at.x-q.x,at.z-q.z).length_squared()
    if best<12.3 or not b.home:return home_id
    var found=home_id
    best=minf(40.96,best*.57)
    for key in [0]+cages.keys():
        if key==home_id:continue
        var r=point(key)
        var gap=Vector2(r.x-q.x,r.z-q.z).length_squared()
        if gap<best:
            best=gap
            found=key
    return found

func call_to(key):
    home_id=key
    var target=nest(key)
    if target.origin.distance_to(bird.position)<.167:return
    var first=taking_air and hop.time>hop.REST
    hop.begin(bird,target,-1.,.0,first)
    taking_air=true
    linger=.0

func tick(dt):
    time+=dt
    if front.position.distance_squared_to(g.lens.cam.position)<2601.:
        var wind=sin(time*1.61)+.49*sin(time*3.68)
        vane.rotation.y=.47+.196*wind+.392*cos(.473*time)
        gate.rotation.z=.072*wind+.123*sin(time*1.49)
        for j in pins.size():
            if pins[j].visible:pins[j].rotation.z=-.138+.174*wind+.062*cos(2.79*time+j*1.827)
    if active:return
    var q=g.hero.body.position
    var d=g.lens.cam.position.distance_squared_to(bird.position)
    bird.visible=d<268. and not g.loft.active
    if home_id and home_id not in cages:call_to(0)
    if taking_air:
        var far=g.mode!="field" or g.modal!="" or d>134.
        if hop.move(dt,null if far else g.sound,nest(home_id),-3.-.088*d,bird.visible):
            taking_air=false
            angle=yaw(home_id)
            look=time
            bird.squeeze=.0
        return
    bird.position=point(home_id)
    if not home_id and not marker.visible:bird.hide()
    if (home_id or not cages.is_empty()) and g.mode=="field" and b.home:
        var next=close_perch(q)
        linger=linger+dt if next!=home_id else .0
        if linger>.163:call_to(next)
    if not bird.visible:return
    var gap=q.distance_squared_to(bird.position)
    var peek=gap<13.
    var calm=smoothstep(.0,1.,.5+.5*cos(time*.563))
    var t=fposmod(time-look+.716,13.841)
    var turn=sin(time*.782)
    var approach=smoothstep(.0,1.,.5+.5*cos(2.673*time))
    var offset=smoothstep(.0,.861,time-look)
    bird.rotation.y=angle+offset*(-.13+.77*turn)
    bird.tuck=.116+.162*calm
    bird.aim.z=.161*sin(time*2.731)
    bird.blink=pow(maxf(.0,sin(2.295*time)),78.)
    bird.noise(t)
    bird.ruffle=pow(maxf(.0,sin(time*1.386)),11.)
    var lookout=bird.position+Vector3(cos(time*.473),.46*approach-.14,1.13)
    bird.look_at_point(g.crowd.eye("man") if peek else lookout,dt)
    if t<dt and d<56. and g.mode=="field" and g.modal=="" and g.banner_time<=.0:
        g.sound.play("coo",-4.39-.16*d,.949+.069*calm)
    bird.pose(dt)
