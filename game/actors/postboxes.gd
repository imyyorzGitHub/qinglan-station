extends RefCounted
## Each wicker box, parcel and moving flag remains in the street. The
## route planner sees exactly the footprint that the rider sees.
const Sheet=preload("res://systems/round_sheet.gd")
const Lane=preload("res://systems/postroad.gd")
const DEST=Vector3(.0,.75,.0)
const BAG=["外婆","阿穗","顾先生","妈妈","陶叔","阿浦"]
const SONG=[
    "外婆说，热面包正赶上换班。",
    "花铺的学徒们抢着出来收篮子。",
    "画室里，今天谁也没舍得迟到。",
    "那声汽笛是妈妈在跟你道早安。",
    "陶叔把扳手放下，先掰了一块。",
    "阿浦咬着甜卷，今天的信也要出发了。"]
var g
var b
var cycle
var road
var boxes=[]
var flags=[]
var labels=[]
var lots=[]
var spots=[]
var reserved=[]
var source=null
var umbrella:Node3D
var spot=-1
var id=-1
var arrived=false
var released=false
var origin=Vector3.ZERO
var destination=Vector3.ZERO
var playhead=.0
var duration=1.41
var billow=.0
var stamp=.0
var zoom=.0
var tick=.0
var yaw=.0
var who=-1
var phrases=.0
func setup(scene,pedal,route):
    g=scene
    b=g.book
    cycle=pedal
    road=route
func create():
    if boxes:return
    for i in 6:
        var p=road.addresses[i]
        var line=road.places[i]-p
        var face=atan2(line.x,line.z)
        var stand=g.town.kit.make("MorningDrop",g.town,p,face,1.,31.)
        boxes.append(stand)
        flags.append(g.town.kit.make("MilkFlag",stand,Vector3(.23,1.016,-.04)))
        labels.append(g.town.sign_text(stand,BAG[i],Vector3(.0,.79,.215),.089))
        lots.append(null)
        spots.append(null)
        stand.hide()
    umbrella=g.town.kit.make("Parasol",g.town)
    umbrella.hide()
func present():
    if b.run_sheet and not b.run_sheet[2]:create()
    for j in boxes.size():
        var active=b.run_sheet and not b.run_sheet[2] and b.run_sheet[0][j]>0
        if active and not spots[j]:
            var stand=boxes[j]
            spots[j]=g.nav.reserve(stand.position,Vector2(.268,.219),stand.rotation.y,1.)
        if not active and spots[j]:
            g.nav.release(spots[j])
            spots[j]=null
        boxes[j].visible=active
func restore():
    cancel()
    present()
    for i in boxes.size():
        if lots[i]:
            lots[i].hide()
            lots[i].queue_free()
            lots[i]=null
    cycle.unload()
    if not b.run_sheet or b.run_sheet[2]:return
    for j in 6:
        if not boxes[j].visible:continue
        var k=b.run_sheet[0][j]
        if Sheet.next(b,j):
            raise_flag(j,1.)
            cycle.sack(j,k)
        else:
            raise_flag(j,.0)
            var box=g.town.kit.make("LoafBag"+str(k),boxes[j],DEST)
            lots[j]=box
            if b.emblem and g.seal.art.canvas:
                g.seal.art.square(box,.101,Vector3(.0,.1743,.0614),g.seal.art.wrapping,false)
            else:g.town.kit.make("BushelSeal",box,Vector3(.0,.1743,.0609))
func raise_flag(i,height):
    var marker=flags[i]
    marker.position.y=.903+.097*height
    marker.rotation.z=(height-1.)*.517
func active():return spot>=0
func cancel():
    if umbrella:umbrella.hide()
    if is_instance_valid(source):source.visible=true
    source=null
    stamp=.0
    arrived=false
    released=false
    id=-1
    spot=-1
    who=-1
    playhead=.0
    phrases=.0
func let_fly(i):
    if active() or not Sheet.next(b,i):return false
    id=cycle.numbers.find(i)
    if id<0:return false
    spot=i
    source=cycle.bags[id]
    playhead=.0
    arrived=false
    released=false
    origin=source.global_position
    destination=boxes[i].to_global(DEST)
    yaw=source.global_rotation.y
    billow=clampf(.973+.228*origin.distance_to(destination),1.294,2.073)
    duration=1.164+minf(.186*origin.distance_to(destination),.881)
    g.sound.play("fold",-3.42,1.021)
    g.sound.play("flutter",-4.13,1.461,.173)
    umbrella.show()
    umbrella.scale=Vector3.ONE*.002
    umbrella.position=origin+Vector3.UP*.37
    return true
func progress():
    return clampf(playhead/duration,.0,1.)
func stamp_here():
    var i=spot
    var pos=boxes[i].position
    if not Sheet.mark(b,i):
        cancel()
        return -1
    arrived=true
    who=i
    phrases=3.29
    stamp=.0
    g.life.fire(pos+Vector3.UP*.918,18,.39,Color("ffd871"))
    g.sound.play("tuck",-2.683,1.23)
    if i==3:
        g.sound.play("horn",-10.686,1.277,.041)
    elif i==5:g.sound.play("clipper",-6.395,1.111,.047)
    else:g.sound.play("tinkle",-6.437,1.05+.044*i,.156)
    source.hide()
    # Detach a delivered package from the moving rack permanently.
    source.reparent(boxes[i],false)
    source.transform=Transform3D(Basis.IDENTITY,DEST)
    source.show()
    lots[i]=source
    cycle.numbers.remove_at(id)
    cycle.bags.remove_at(id)
    cycle.wrappers.remove_at(id)
    cycle.tags.remove_at(id)
    var t=cycle.homes.pop_at(id)
    cycle.homes.append(t)
    source=null
    umbrella.hide()
    id=-1
    spot=-1
    return i
func step(dt):
    tick+=dt
    phrases=maxf(.0,phrases-dt)
    for j in boxes.size():
        if not boxes[j].visible:continue
        var standing=Sheet.next(b,j)>0
        flags[j].rotation.y=.131*sin(4.31*tick+j)+.083*sin(6.13*tick)
        raise_flag(j,1. if standing else 1.-smoothstep(.0,.631,stamp) if j==who else .0)
    stamp+=dt
    if not active():return -1
    playhead+=dt
    var u=progress()
    var arc=smoothstep(.09,.957,u)
    var open=smoothstep(.0,.303,u)*(1.-smoothstep(.872,1.,u))
    var takeoff=smoothstep(.0,.18,u)
    var lift=sin(PI*u)
    if u>=1.:return stamp_here()
    var pivot=origin.lerp(destination,arc)
    pivot.y+=lift*billow-.064*smoothstep(.88,.949,u)*(1.-smoothstep(.957,1.,u))
    pivot.x+=.181*lift*sin(TAU*u)
    var turn=lerp_angle(yaw,boxes[spot].rotation.y,arc)
    var sail=Basis(Vector3.UP,turn-.311*lift)*Basis(Vector3.BACK,.244*lift*sin(2.71*TAU*u))
    source.global_transform=Transform3D(sail,pivot)
    umbrella.global_transform=Transform3D(sail*Basis(Vector3.RIGHT,-.123*lift)*Basis(Vector3.UP,TAU*u),pivot+sail*Vector3.UP*.391)
    umbrella.scale=Vector3.ONE*maxf(.002,.36*open)
    return -1
func draw():
    var birds=g.life
    for i in boxes.size():
        var bin=boxes[i]
        if not bin.visible:continue
        birds.contact(bin.position,.583,.587,bin.rotation.y,.376)
        if Sheet.next(b,i)>0 and bin.position.distance_squared_to(birds.point)<184.:
            var point=bin.position+Vector3.UP*(1.417+.084*sin(tick*2.8+i))
            birds.mote(point,.153,Color("ffda72"),.817,1.,tick*.93)
func praise():
    if who==-1 or phrases<=.0:return ""
    if who==5 and b.run_sheet and b.run_sheet[0][5]==2:return "圆圆的杏派，配一枚圆圆的邮戳。"
    return SONG[who]
