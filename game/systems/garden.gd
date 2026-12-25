extends RefCounted
## Decorations are persistent pieces of the world. Every placement checks
## its footprint, player clearance, terrain, access and the cost together.
const Calendar=preload("res://systems/venues.gd")
const Book=preload("res://systems/bakery.gd")
const SHORES=[Vector2(-2.46,24.69),Vector2(8.46,24.43),Vector2(-6.63,23.39),
    Vector2(11.31,24.86),Vector2(-11.1,24.16),Vector2(16.54,24.23),
    Vector2(-16.31,24.59),Vector2(-19.47,24.28),Vector2(18.89,23.94)]
const BOX=[Vector2(.816,.264),Vector2(.236,.236),Vector2(.236,.236),Vector2(.236,.236),Vector2(.34,.36),Vector2(.297,.297),Vector2(.89,.441),Vector2(.396,.421)]
const TALL=[.91,.97,1.,1.,1.41,2.32,1.09,1.16]
const EXTRA=[.211,.22,.22,.22,.139,.46,.193,.197]
const SCALARS=[1.,.86,.86,.86,.91,1.,1.,1.]
const DECOR_TIPS=[
    "旁边种上花，画画的客人也会来。","清早开的小雏菊，能把白蝴蝶引来。",
    "鲜红的虞美人，远远就能看见。","紫穗花开了，能等到黄色的蝴蝶。",
    "立在常走的小路旁，街坊会给你写信。","给海边的小院留一片阴凉。",
    "找个能看见海的地方，放好后到桌旁请妈妈喝茶。",
    "在蜂箱旁种不同的花，浇过水，每种能得一勺蜜。"]
signal changed
var town
var book
var hero
var nav
var kit
var land
var life
var pets
var guests
var lens
var shells=[]
var places=[]
var pieces=[]
var stamps=[]
var ghost
var selected=1
var angle=.0
var layout=false
var aim=Vector3.INF
var pin=Vector3.ZERO
var time=.0
var marker:MeshInstance3D
var valid=false
var message=""
var pointer=Vector2.INF
var pickup=.0
var fresh=-1
var spot=-1
var pop=.0
var sit_at=-1
var standing
var tucked=.0
var sharing=false
var undo_time=.0
var old_height=.0
var old_dist=.0
var bounds=[]
var last_pt=Vector3.INF
var update=.0
var shell_near=-1
var tide_pool=Vector2.INF
func setup(village,mover,paths,ledger,camera,pollen,animals,crowd):
    town=village
    land=town.land
    kit=town.kit
    book=ledger
    nav=paths
    hero=mover
    lens=camera
    life=pollen
    pets=animals
    guests=crowd
    life.yard=weakref(self)
    kit.read(preload("res://assets/props/veranda.glb"))
    kit.read(preload("res://assets/props/honeysuckle.glb"))
    for j in SHORES.size():
        var p=SHORES[j]
        var center=land.at(p.x,p.y)
        if not nav.navigable(center,.42): center=nav.snap(center)
        var obj=kit.make("Shell",town,center+Vector3.UP*.022,j*3.1,1.173,35.)
        obj.rotation.x=-.076
        shells.append(obj)
        places.append(center)
    marker=MeshInstance3D.new()
    var mesh=CylinderMesh.new()
    mesh.top_radius=1.
    mesh.bottom_radius=1.
    mesh.radial_segments=36
    mesh.height=.034
    marker.mesh=mesh
    marker.name="Footprint"
    var color=StandardMaterial3D.new()
    color.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    color.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    marker.material_override=color
    marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    marker.visible=false
    town.add_child(marker)
    restore()
func restore():
    for j in shells.size(): shells[j].visible=not bool(book.shell_bits & (1<<j))
    for p in pieces: p.free()
    for s in stamps: nav.release(s)
    pieces.clear()
    stamps.clear()
    for rec in book.purchases:
        var p=land.at(rec[1],rec[2])
        var k=int(rec[0])
        stamps.append(nav.reserve(p,BOX[k]*SCALARS[k],rec[3],TALL[k]))
        pieces.append(kit.make(Book.TREASURES[k],town,p,rec[3],SCALARS[k],46.))
    pets.refresh_flowers()
    changed.emit()
func find_shell():
    var best=INF
    var found=-1
    for j in shells.size():
        if not shells[j].visible: continue
        var cost=hero.body.position.distance_squared_to(places[j])
        if cost<best:
            best=cost
            found=j
    return found
func pick_up(j):
    if not book.shell(j): return false
    shells[j].visible=false
    return true
func enter():
    if layout: return
    old_height=lens.goal_pitch
    old_dist=lens.goal_radius
    lens.goal_pitch=.64
    lens.goal_radius=5.12
    hero.hold_still(.1)
    layout=true
    angle=snappedf(lens.yaw,PI*.25)
    pointer=Vector2.INF
    aim=Vector3.INF
    select(selected)
    marker.visible=true
func leave():
    if not layout: return
    layout=false
    marker.visible=false
    if is_instance_valid(ghost): ghost.free()
    ghost=null
    lens.goal_pitch=old_height
    lens.goal_radius=old_dist
func select(k):
    selected=posmod(k,Book.TREASURES.size() if book.home else Book.TABLE)
    if not layout: return
    if is_instance_valid(ghost): ghost.free()
    ghost=kit.make(Book.TREASURES[selected],town,hero.body.position,angle,SCALARS[selected])
    for m in ghost.get_children():
        m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var box=BOX[selected]*SCALARS[selected]
    marker.scale=Vector3(box.x+.17,1.,box.y+.17)
    last_pt=Vector3.INF
    point_to()
func rotate(by=1):
    angle=wrapf(angle+PI*.25*by,-PI,PI)
    last_pt=Vector3.INF
func point_to():
    var from=hero.body.position
    var look=Vector3.FORWARD.rotated(Vector3.UP,lens.yaw)
    var center=from+look*1.83
    if aim!=Vector3.INF: center=aim
    elif pointer!=Vector2.INF:
        var p=nav.cast_ground(lens.cam.project_ray_origin(pointer),lens.cam.project_ray_normal(pointer),18.)
        if p!=Vector3.INF: center=p
    var x=snappedf(center.x,.125)
    var z=snappedf(center.z,.125)
    pin=land.at(x,z)
    if last_pt!=pin or update<.0:
        message=reason(pin)
        valid=message.is_empty()
        marker.material_override.albedo_color=Color(.31,.98,.77,.55) if valid else Color(1.,.28,.173,.54)
        last_pt=pin
        update=.139
    ghost.position=pin+Vector3.UP*(.052+.026*sin(time*4.79))
    ghost.rotation.y=angle
    marker.position=pin+Vector3.UP*.042
    marker.rotation.y=angle
func reason(p,stand=Vector3.INF):
    var reach=(hero.body.position if stand==Vector3.INF else stand).distance_to(p)
    var box=BOX[selected]*SCALARS[selected]
    var r=box.length()
    if selected==Book.HIVE:
        if not book.home: return "等妈妈的船靠岸，再来接蜜蜂吧"
        if book.hive_at()>=0: return "蜂箱已经安好了，可以先收回来"
    if selected==Book.TABLE:
        if not book.home:return "等妈妈回家了再来喝茶吧"
        if book.table_at()>=0:return "折桌已经摆好了，想换地方可以先收回"
    if p.y<.24 or absf(p.x)>36. or absf(p.z)>34.: return "要放在干燥的地面上"
    if Vector2(p.x,p.z).distance_to(tide_pool)<1.709+r:return "给寄居蟹留一块沙滩吧"
    if town.line.nearby(p.x,p.z,1.71+r) or town.line.station_zone(p.x,p.z,r+.51): return "给小电车和等车的人留条路吧"
    if reach>5.81: return "走近一点再放吧"
    if reach<.43+r: return "给自己留一点地方"
    if p.z>21.3 and absf(p.x-3.2)<2.: return "码头得留出一条路"
    if absf(p.x+16.93)<4.31 and p.z>4.27 and p.z<10.82: return "这儿是小鸭的池塘"
    var reserved=Calendar.room(p,r)
    if reserved!="": return reserved
    if absf(p.x+16.55)<1.56 and p.z>=-17.4 and p.z<=5.03: return "得让水渠畅通"
    if p.x> -9.59 and p.x<.67 and p.z<2.69 and p.z> -2.53: return "留出面包房的门口吧"
    for landmark in town.landmarks.values():
        if landmark.distance_squared_to(p)<pow(1.21+r,2.): return "这里常有人经过"
    for v in hero.UPDRAFTS:
        if Vector2(v.x-p.x,v.z-p.z).length()<1.87: return "别挡住上升气流啦"
    for a in places:
        if p.distance_squared_to(a)<pow(.69+r,2.): return "这儿有陶贝"
    for who in guests.people.values():
        if who.actor.visible and who.actor.position.distance_to(p)<.41+r: return "等街坊走过去吧"
    if pets.cat.position.distance_to(p)<.33+r: return "麦粒还在这里"
    for j in pieces.size():
        var k=book.purchases[j][0]
        var other=BOX[k].length()*.88
        var distance=r+other+.113
        if k==5 and selected==5: distance=2.84
        if pieces[j].position.distance_to(p)<distance: return "摆得太近啦"
    if nav.inside(p.x,p.z,r+EXTRA[selected]): return "附近有东西挡着"
    for v in [Vector2(-1.,-1.),Vector2(1.,-1.),Vector2(1.,1.),Vector2(-1.,1.)]:
        var q=p+Vector3(box.x*v.x,0.,box.y*v.y).rotated(Vector3.UP,angle)
        if land.road(q.x,q.z)>.81: return "往小路旁边挪一挪"
        if absf(land.floor_y(q.x,q.z)-p.y)>.119: return "这块地太斜了"
    if book.purchases.size()>=Book.LIMIT: return "小院满了，可以收回几件"
    if book.yard_funds()<Book.COSTS[selected]: return "海滩上还藏着陶贝" if not book.home else "去捡陶贝或再开一天店吧"
    return ""
func build():
    point_to()
    if not valid: return false
    var stamp=nav.reserve(pin,BOX[selected]*SCALARS[selected],angle,TALL[selected])
    if not nav.preserved(hero.body.position):
        nav.release(stamp)
        message="换个地方吧，小路不能堵住"
        return false
    if not book.place(selected,pin,angle):
        nav.release(stamp)
        return false
    stamps.append(stamp)
    pieces.append(kit.make(Book.TREASURES[selected],town,pin,angle,SCALARS[selected],46.))
    fresh=pieces.size()-1
    pop=.0
    last_pt=Vector3.INF
    life.fire(pin+Vector3.UP*.26,24,1.13)
    life.impact(pin,14)
    hero.turn_to(pin,.0,true)
    hero.body.pose("plant",.89)
    pets.refresh_flowers()
    changed.emit()
    return true
func closest(reach=2.24):
    var best=reach*reach
    var found=-1
    for j in pieces.size():
        var gap=hero.body.position.distance_squared_to(pieces[j].position)
        if gap<best:
            best=gap
            found=j
    return found
func remove_piece(j):
    if j<0 or j>=pieces.size(): return false
    var p=pieces[j]
    if not book.take_back(j): return false
    life.fire(p.position+Vector3.UP*.44,11,.81)
    nav.release(stamps[j])
    stamps.remove_at(j)
    p.free()
    pieces.remove_at(j)
    fresh=-1
    last_pt=Vector3.INF
    pets.refresh_flowers()
    changed.emit()
    return true
func by_flowers(pos):
    for j in pieces.size():
        if book.purchases[j][0] in [1,2,3] and pos.distance_squared_to(pieces[j].position)<9.61: return true
    return false
func has_item(k):
    for row in book.purchases:
        if row[0]==k: return true
    return false
func sit(j):
    sit_at=j
    standing=hero.body.position
    var node=pieces[j]
    sharing=by_flowers(node.position)
    tucked=-.316 if sharing else .0
    hero.warp(node.position+Vector3(tucked,-.018,.059).rotated(Vector3.UP,node.rotation.y),node.rotation.y)
    hero.body.seated=true
    lens.snap_angle(node.rotation.y+(.42 if sharing else .67),.209,3.23)
    lens.pursuit(.81)
    if by_flowers(node.position):
        pets.together=false
        var p=node.position+Vector3(-.647,0.,.827).rotated(Vector3.UP,node.rotation.y)
        pets.trail(land.at(p.x,p.z))
        pets.delay=40.
        pets.at_seat=true
func rise():
    if sit_at<0: return
    hero.body.seated=false
    hero.warp(standing,hero.body.rotation.y)
    hero.hold_still(.23)
    sit_at=-1
    sharing=false
    pets.at_seat=false
    pets.together=book.cat_friend
func lights(fx):
    for neighbor in guests.people.values(): fx.beneath(neighbor.actor)
    for j in pieces.size():
        var node=pieces[j]
        var k=book.purchases[j][0]
        var pos=node.position
        if k==0: fx.contact(pos,2.21,1.16,node.rotation.y,.361)
        elif k==Book.TABLE:
            fx.contact(pos,1.46,1.22,node.rotation.y,.362)
            for side in [-1,1]:
                var stool=node.to_global(Vector3(.654*side,.0,-.061))
                fx.contact(stool,.751,.759,node.rotation.y,.41)
        elif k==4: fx.contact(pos,.86,.73,node.rotation.y,.36)
        elif k==5: fx.contact(pos,1.47,1.47,.0,.38)
        else: fx.contact(pos,.783,.79,.0,.62)
    for j in range(shells.size()):
        var shell=shells[j]
        if not shell.visible: continue
        var p=shell.position
        if p.distance_squared_to(fx.point)>334.: continue
        var f=sin(3.57*time+j*1.461)
        fx.contact(p-Vector3.UP*.023,.341,.246,shell.rotation.y,.514)
        fx.mote(p+Vector3.UP*.09,.321,Color(1.,.92,.55),.71+.28*f,.0)
        fx.mote(p+Vector3(.0,.242+.072*f,.0),.144+.073*f,Color(1.,1.,.97),.8+.197*f,1.,f*.49)
    if layout:
        var col=Color("abffd3") if valid else Color("f65436")
        fx.mote(pin+Vector3.UP*.089,BOX[selected].length()*2.42,col,.91,5.,time)
func tick(dt):
    time+=dt
    update-=dt
    if layout: point_to()
    if fresh>=0 and fresh<pieces.size():
        pop=minf(1.,pop+dt*2.77)
        var v=SCALARS[book.purchases[fresh][0]]
        pieces[fresh].scale=Vector3.ONE*v*maxf(.016,smoothstep(.0,.5,pop)+sin(PI*pop)*.226)
        if pop>=1.: fresh=-1
