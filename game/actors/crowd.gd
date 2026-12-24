extends RefCounted
## Residents have one place in the world. Even the buyer in the serving
## shot walks up the lane, waits their turn and leaves with their order.
const Actor=preload("res://actors/performer.gd")
const Book=preload("res://systems/bakery.gd")
const FACES={
    "lin":preload("res://assets/actors/lin.glb"),
    "tao":preload("res://assets/actors/tao.glb"),
    "lan":preload("res://assets/actors/lan.glb"),
    "gu":preload("res://assets/actors/gu.glb"),
    "su":preload("res://assets/actors/su.glb"),
    "pu":preload("res://assets/actors/pu.glb")}
const ALIASES={"lin":"外婆","tao":"陶叔","lan":"妈妈","gu":"顾先生","su":"阿穗","pu":"阿浦","man":"小满","cat":"麦粒"}
const SIZE={"lin":.99,"tao":1.173,"lan":1.167,"su":1.048,"pu":.896,"gu":1.164}
const CUSTOMERS=["pu","su","gu","lin"]
const LINE=[Vector2(-1.46,-.963), Vector2(-.445,-.276),Vector2(-.17,.796),Vector2(-.23,1.93)]
const WALKS={
    "lin":[Vector2(-4.16,-1.49)],
    "tao":[Vector2(3.94,34.014)],
    "lan":[Vector2(2.84,35.27),Vector2(2.81,27.51),Vector2(3.35,17.2),Vector2(-.79,6.79),Vector2(-.825,.741)],
    "su":[Vector2(7.56,-.39),Vector2(-3.68,2.6),Vector2(-11.17,-.13),Vector2(-11.66,5.13),Vector2(-4.79,8.26),Vector2(6.78,8.19)],
    "pu":[Vector2(1.33,5.48),Vector2(5.46,-.63),Vector2(10.7,1.13),Vector2(8.91,8.16),Vector2(3.54,16.21),Vector2(-2.26,11.34)],
    "gu":[Vector2(3.76,10.),Vector2(8.11,14.04),Vector2(1.87,17.24),Vector2(-3.44,8.9),Vector2(-3.06,3.58),Vector2(4.76,3.19)]
    }
const ORIENTATION={"lin":.56,"tao":-2.6,"lan":-2.58,"gu":1.11,"su":-1.73,"pu":-.4}
class Neighbor:
    var actor
    var name:String
    var path:=PackedVector3Array()
    var cursor=0
    var step=0
    var wait=1.
    var speed=0.
    var pace=1.68
    var face=.0
    var greeting=0.
    var focus=Vector3.ZERO
    var target=Vector3.ZERO
    var holding=0.
    var line=-1
    var simulate=.0
    var lead=.0
    var visiting=false
    var strolling=false
    var joining=false
    func travel(ground,routes,pos,rate=1.63,delay=0.):
        target=ground.at(pos.x,pos.y)
        cursor=0
        path=routes.route(actor.position,target)
        pace=rate
        lead=delay
        wait=2.6+fposmod(step*2.51+actor.diversity*3.38,5.4)
    func pacing():
        return cursor<path.size()
var people={}
var town
var land
var hero
var nav
var book
var now=.0
var waiting=false
var lens_ref
func draw_crowd(camera,host=null,watch=Vector3.INF):
    # A passer-by can walk behind the camera. Fade their rig only while
    # standing in the short gap between Xiaoman and the following lens.
    var pov=camera.cam.position
    var axis=hero.body.position+Vector3.UP*1.035-pov
    var sq=maxf(.001,axis.length_squared())
    for p in people.values():
        var v=p.actor
        if not v.visible: continue
        var d=v.position+Vector3.UP*1.04-pov
        var depth=axis.dot(d)/sq
        var block=camera.style=="follow" and depth>-.162 and depth<.889 and (d-axis*depth).length_squared()<.287
        if p.strolling:
            # A walking companion can approach from behind. Keep
            # her on screen while the follow camera moves to one side.
            block=block and depth<.45
        if host!=null and p!=host and camera.style=="frame":
            # Keep late arrivals outside an over-the-shoulder shot.
            var local=camera.cam.to_local(v.position+Vector3.UP*(.87 if p.name=="pu" else 1.11))
            var behind=hero.body.position.distance_to(pov)
            var opt=minf(2.28,maxf(.971,behind*.783))
            block=(-local.z<opt or (depth<.79 and absf(local.x)<.91 and -local.z<3.61)) and -local.z>-.431
        if watch!=Vector3.INF:
            var front=watch-pov
            var off=v.position+Vector3.UP*.714-pov
            var along=front.dot(off)/maxf(.001,front.length_squared())
            var side=off-front*along
            block=along>-.237 and along<1.061 and Vector2(side.x,side.z).length_squared()<.683
        v.get_child(0).visible=not block
        v.item_spot.visible=not block

var on_deck=false
var watching=""
var anchored=false
var serving=false
var stand_back=false
var checkout=.0
var buyer_age=.0
var transfer=[]
var light_work=false
var runner:Node3D
func setup(village,paths,player,ledger):
    town=village
    land=town.land
    hero=player
    nav=paths
    book=ledger
    for k in FACES:
        var p=Neighbor.new()
        p.name=k
        p.actor=Actor.new()
        p.actor.name=k.capitalize()
        town.add_child(p.actor)
        p.actor.dress(FACES[k],true,people.size()+.45)
        p.actor.scale=Vector3.ONE*SIZE[k]
        p.face=ORIENTATION[k]
        p.actor.rotation.y=p.face
        var spot=WALKS[k][0]
        p.actor.position=land.at(spot.x,spot.y)
        p.actor.visible=k!="lan" or book.home
        p.wait=fmod(people.size()*3.31,5.)+.66
        people[k]=p
    if book.home:
        settle_mother()
    if book.phase in [Book.PACKED,Book.BAKED,Book.OPEN]:
        invite(true)
    if book.phase==Book.OPEN: next_in_line(true)
func where(key):
    return people[key].actor if people.has(key) else hero.body
func eye(key):
    return where(key).position+Vector3.UP*(1.339*SIZE.get(key,1.))
func say(key):
    watching=key
    hero.body.talk=key=="man"
    for id in people:
        people[id].actor.talk=id==key
func meet(key):
    anchored=true
    watching=key
    if people.has(key):
        people[key].focus=eye("man")
func resume():
    anchored=false
    say("")
    for neighbor in people.values():
        neighbor.focus=Vector3.ZERO
        neighbor.actor.mood="calm"
    hero.body.mood="calm"
func settle_mother():
    var p=people.lan
    p.actor.visible=true
    p.joining=false
    p.actor.position=land.at(-.825,.741)
    p.path.clear()
    p.step=4
    p.wait=9.2
    p.face=.75
func order_key():
    var k=book.sold.size()
    if k>=book.tray.size(): return ""
    return CUSTOMERS[k]
func invite(instant=false):
    if waiting: return
    waiting=true
    for j in book.tray.size():
        if j<book.sold.size(): continue
        var person=people[CUSTOMERS[j]]
        move_up(person,j-book.sold.size(),instant,false)
func move_up(p,index,instant,front):
    p.line=index
    var pt=LINE[index]
    if index==0 and not front: pt=Vector2(-1.25,.82)
    if index!=0 and not front: pt+=Vector2(.81,1.57)
    p.face=PI if index==0 else (-2.16 if index==1 else -2.89)
    if instant:
        p.actor.position=land.at(pt.x,pt.y)
        p.actor.rotation.y=p.face
        p.path.clear()
        p.speed=.0
        p.wait=1.5
    else:
        p.travel(land,nav,pt,2.62 if not front else 2.37,.066*index+(.64 if checkout>0. else 0.))
func next_in_line(instant=false):
    serving=true
    buyer_age=.0
    invite(instant)
    for j in range(book.sold.size(),book.tray.size()):
        move_up(people[CUSTOMERS[j]],j-book.sold.size(),instant,true)
func can_serve():
    if book.phase!=Book.OPEN or order_key()=="" or checkout>.0: return false
    var p=people[order_key()]
    return not p.pacing() and p.line==0 and serving
func cancel_line():
    waiting=false
    serving=false
    for k in CUSTOMERS:
        var p=people[k]
        if p.line<0: continue
        p.line=-1
        p.travel(land,nav,WALKS[k][0])
        p.step=0
        p.face=ORIENTATION[k]
func collect(key,good,origin=null):
    var p=people[key]
    hand_off(p,good)
    if origin!=null:
        var coins=[]
        for j in book.price(good):
            var c=town.kit.make("Coin",town,eye(key),PI*.85,.03)
            coins.append(c)
        var thanks=town.kit.make("Heart",town,eye(key),PI,.016)
        transfer.append([p,origin,coins,thanks,.0])
        p.actor.carry.scale=Vector3.ONE*.01
func pass_goods(dt):
    for entry in transfer.duplicate():
        var p=entry[0]
        var target=p.actor.item_spot
        var origin=entry[1]
        entry[4]+=dt
        var age=entry[4]
        if age<.44 and is_instance_valid(p.actor.carry):
            var a=smoothstep(.031,.37,age)
            var arc=Vector3.UP*(.18*sin(a*PI))
            p.actor.carry.position=target.to_local(origin)*(1.-a)+arc
            p.actor.carry.scale=Vector3.ONE*lerpf(1.34,.91,a)
        elif is_instance_valid(p.actor.carry):
            p.actor.carry.position=Vector3.ZERO
            p.actor.carry.scale=Vector3.ONE*.91
        var head=eye(p.name)
        var thanks=entry[3]
        var coin_pos=land.at(-.393,-1.772,1.18)
        thanks.position=head+Vector3(.27,lerpf(.23,.86,minf(1.,age*.85)),.0)
        var love=smoothstep(.15,.51,age)*(1.-smoothstep(.85,1.29,age))
        thanks.scale=Vector3.ONE*maxf(.001,love*1.25)
        thanks.rotation.z=.29*sin(age*6.3)
        for j in entry[2].size():
            var coin=entry[2][j]
            var cash=smoothstep(.19,.85,age-j*.071)
            coin.scale=Vector3.ONE*maxf(.001,.71*smoothstep(.0,.16,cash)*(1.-smoothstep(.87,1.,cash)))
            coin.position=(head-Vector3.UP*.244).lerp(coin_pos,cash)+Vector3.UP*(.534*sin(cash*PI))
            coin.rotation=Vector3(1.58*cash*cash,-.51+9.71*cash,.16*sin(age*5.2))
        if age>1.31:
            for c in entry[2]: c.free()
            thanks.free()
            transfer.erase(entry)
func hand_off(p,good):
    var key=p.name
    p.actor.pose("taste",1.43)
    p.actor.carry_object(town.kit.make(Book.MODELS[good],null,Vector3.ZERO,0.,.91))
    p.actor.smile_override=.87
    p.actor.talk=false
    p.holding=4.4
    p.line=-1
    p.focus=Vector3.ZERO
    p.face=-.53
    checkout=.99
    if key=="lin":
        p.travel(land,nav,WALKS.lin[0],1.44,.58)
        p.face=ORIENTATION.lin
    else:
        p.travel(land,nav,Vector2(-3.45,3.83),2.02,.84)
    if book.phase==Book.OPEN: next_in_line()
    else:
        waiting=false
        serving=false
func walk(p,dt):
    var v=p.actor
    var d=p.path[p.cursor]-v.position
    d.y=0.
    var dist=d.length()
    var end=p.cursor==p.path.size()-1
    var speed=minf(p.pace,sqrt(dist*15.)) if end else p.pace
    p.speed=move_toward(p.speed,speed,dt*7.3)
    if dist>.012:
        var delta=d.normalized()*minf(dist,dt*p.speed)
        v.position=land.at(v.position.x+delta.x,v.position.z+delta.z)
        v.rotation.y=lerp_angle(v.rotation.y,atan2(d.x,d.z),1.-exp(-dt*10.6))
    if dist<(.068 if end else .19):
        p.cursor+=1
        if not p.pacing() and p.line==0:
            v.pose("wave",1.11)
        elif not p.pacing() and p.line>=1:
            v.pose("listen",1.2)
func tick(dt,point:Vector3):
    now+=dt
    checkout=maxf(.0,checkout-dt)
    if not transfer.is_empty(): pass_goods(dt)
    var girl=hero.body.position
    if can_serve(): buyer_age+=dt
    for k in people:
        var p=people[k]
        var v=p.actor
        if not v.visible or p.strolling: continue
        if k=="lan" and on_deck:
            # The deck bobs and rolls. Feet, torso, hand and hat all inherit it.
            v.terrain=null
            v.transform=town.ferry.transform*Transform3D(Basis(Vector3.UP,PI-.216).scaled(Vector3.ONE*SIZE.lan),Vector3(1.918,1.271,-.524))
            v.target=town.ferry.to_global(Vector3(3.75,2.74,-9.3))
            v.tick(dt,.0)
            continue
        if k=="lan" and not book.home and not anchored:
            v.terrain=nav
            var delta=girl-v.position
            if delta.length_squared()<148.:
                v.rotation.y=lerp_angle(v.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*5.3))
                v.target=eye("man")
                p.greeting-=dt
                if p.greeting<=.0:
                    v.pose("wave",2.09)
                    p.greeting=6.23
            v.tick(dt,.0)
            continue
        var far=v.position.distance_squared_to(point)
        var gap=v.position.distance_squared_to(girl)
        p.greeting-=dt
        var on_hold=anchored and (p.focus!=Vector3.ZERO or v.talk)
        var moving=false
        var attention=gap<8.61 and p.line<0 and not serving and not (p.pacing() and k=="lin")
        var tween=1.-exp(-dt*5.)
        if p.holding>0.:
            p.holding=maxf(.0,p.holding-dt)
            v.smile_override=smoothstep(3.22,4.,p.holding)
            if p.holding==.0: v.carry_object()
        if p.visiting:
            if p.pacing():
                walk(p,dt)
                moving=true
            else:
                v.rotation.y=lerp_angle(v.rotation.y,p.face,1.-exp(-dt*8.))
        elif on_hold:
            v.target=p.focus
            if v.target!=Vector3.ZERO and not stand_back:
                var vec=v.target-v.position
                v.rotation.y=lerp_angle(v.rotation.y,atan2(vec.x,vec.z),tween)
        elif p.lead>0.:
            p.lead-=dt
        elif p.pacing() and (not attention or p.line>=0 or p.holding>.0 or k=="lan" or waiting):
            walk(p,dt)
            moving=true
            v.target=Vector3.ZERO
        else:
            var face=p.face
            if attention:
                v.target=eye("man")
                var turn=girl-v.position
                face=atan2(turn.x,turn.z)
                if p.greeting<0. and v.gesture=="" and p.holding<=0. and not anchored:
                    v.pose("wave" if k!="tao" else "listen",1.42)
                    p.greeting=10.2
            elif p.line>=0:
                v.target=land.at(-1.67,-1.74,1.31)
                if serving and p.line==0:
                    face=-2.86
                    var pay=smoothstep(.41,1.57,buyer_age)*(1.-smoothstep(2.39,3.74,buyer_age))
                    var toward=land.at(-2.04,-1.71,1.43)
                    v.target=toward.lerp(eye("man"),pay*.82)
                    v.talk=buyer_age>.17 and buyer_age<1.81 and not anchored
            else:
                v.target=Vector3.ZERO
                p.wait-=dt
                if p.wait<.0 and not p.pacing() and not (anchored and k=="lan"):
                    if k not in ["lin","tao"]:
                        p.step=(p.step+1)%WALKS[k].size()
                        p.travel(land,nav,WALKS[k][p.step],1.81 if k=="pu" else 1.43)
                        p.face=ORIENTATION[k]+.68*sin(now)
                    else:
                        v.pose("work" if k=="tao" else ("listen" if sin(now)>.0 else "wave"),1.76)
                        p.wait=5.7
            v.rotation.y=lerp_angle(v.rotation.y,face,tween)
        if not moving: p.speed=move_toward(p.speed,.0,dt*12.)
        if not serving and p.line<0 and not anchored and p.holding<=0. and (not p.visiting or p.pacing()) and not p.joining and k not in ["tao","lin"]:
            # Local yielding is limited to the walkable ground. A visitor
            # gives a passing child room without changing their destination.
            var correction=Vector3.ZERO
            for other in [hero.body,people.gu.actor,people.su.actor,people.pu.actor,people.lan.actor,people.lin.actor]:
                if v==other or not other.visible: continue
                var delta=v.position-other.position
                if absf(delta.y)>.87: continue
                delta.y=.0
                var margin=.74 if other==hero.body else .602
                var distance=delta.length()
                if distance>margin: continue
                if distance<.023: delta=Vector3.RIGHT.rotated(Vector3.UP,p.face)
                var weight=1. if other==hero.body else .54
                correction+=delta.normalized()*(margin-distance)*weight
            if is_instance_valid(runner) and runner.visible and absf(runner.position.y-v.position.y)<.87:
                var duck_gap=v.position-runner.position
                duck_gap.y=.0
                var distance=duck_gap.length()
                if distance<.94:
                    if distance<.014: duck_gap=Vector3.RIGHT.rotated(Vector3.UP,p.face)
                    correction+=duck_gap.normalized()*(.94-distance)*1.12
            if correction.length_squared()>.0002:
                var give=v.position+correction*minf(1.,dt*10.41)
                if nav.navigable(give,.21):
                    v.position=land.at(give.x,give.z)
        p.simulate+=dt
        var delay=.0
        if far>310.: delay=.084
        if far>620.: delay=.164
        if far>1100.: delay=.236
        if light_work and far>72.: delay=.128
        if p.simulate>=delay or v.talk:
            v.terrain=nav if far<169. or v.talk else null
            v.tick(p.simulate,p.speed/v.scale.x)
            p.simulate=.0

