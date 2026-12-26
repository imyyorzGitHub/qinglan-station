extends RefCounted
## Residents have one place in the world. Even the buyer in the serving
## shot walks up the lane, waits their turn and leaves with their order.
const Crossroads=preload("res://actors/crossroads.gd")
const Sidewalk=preload("res://actors/sidewalk.gd")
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
const LINE=[Vector2(-1.601,-.977), Vector2(-.445,-.276),Vector2(-.17,.796),Vector2(-.23,1.93)]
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
    var snack
    var line=-1
    var screened=false
    var simulate=.0
    var lead=.0
    var calling_back=false
    var visiting=false
    var strolling=false
    var joining=false
    var scent=preload("res://actors/first_scent.gd").new()
    var aside=Sidewalk.new()
    var traffic=Crossroads.new()
    func travel(ground,routes,pos,rate=1.63,delay=0.):
        calling_back=false
        aside.cancel()
        traffic.reset()
        target=ground.at(pos.x,pos.y)
        cursor=0
        path=routes.route(actor.position,target)
        pace=rate
        # Another invitation can replace the destination while someone
        # is taking a parcel. Finish the exchange before walking away.
        lead=maxf(delay,lead if holding>3.37 and actor.gesture=="receive" else .0)
        wait=2.6+fposmod(step*2.51+actor.diversity*3.38,5.4)
    func pacing():
        return cursor<path.size()
var people={}
var printing
var smith
var stoop
var flowers
var painter
var town
var land
var hero
var nav
var book
var now=.0
var waiting=false
var lens_ref
func eclipses(p,pov,axis,depth,offset):
    # A torso can miss the view line while its cap fills half the frame,
    # especially at the top of a jump. Treat the traveller as a vertical
    # capsule, testing both the lens and the full line to Xiaoman.
    if depth<-.31 or depth>.936:return false
    var extra=.087 if not p.actor.item_spot.visible else .0
    var margin=.49+extra
    var tall=1.63*SIZE[p.name]
    var floor_y=p.actor.position.y-pov.y
    var flat=Vector2(offset.x,offset.z)
    var direction=Vector2(axis.x,axis.z)
    var t=clampf(flat.dot(direction)/maxf(.001,direction.length_squared()),.0,.911)
    var dy=clampf(t*axis.y-floor_y,.19,tall)+floor_y-t*axis.y
    var gap=(flat-direction*t).length_squared()+dy*dy
    var blind=clampf(.0,floor_y+.22,floor_y+tall)
    var inner=1.234+extra
    var close=flat.length_squared()+blind*blind<inner*inner and depth<.63
    if p.strolling:return (close or gap<margin*margin) and depth<.45
    return close or (depth>-.162 and depth<.889 and gap<margin*margin)

func draw_crowd(camera,host=null,watch=Vector3.INF):
    # Hide the entire character, including what they are holding. Leave
    # the resident's world transform and ongoing actions untouched.
    var pov=camera.cam.position
    var axis=hero.body.position+Vector3.UP*1.035-pov
    var sq=maxf(.001,axis.length_squared())
    for p in people.values():
        var v=p.actor
        if not v.visible: continue
        var d=v.position+Vector3.UP*1.04-pov
        var depth=axis.dot(d)/sq
        var block=camera.style=="follow" and eclipses(p,pov,axis,depth,d)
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
            # The rack, parcel or post box adds a second sightline.
            # Keep the existing test at the near plane even when a
            # neighbour beside the rider clears the distant subject.
            block=block or (along>-.237 and along<1.061 and Vector2(side.x,side.z).length_squared()<.683)
        p.screened=block
        v.get_child(0).visible=not block
        v.item_spot.visible=not block

var on_deck=false
var watching=""
var anchored=false
var serving=false
var stand_back=false
var checkout=.0
var buyer_age=.0
var trays=[]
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
    hero.body.voicing=false
    hero.body.talk=key=="man"
    for id in people:
        people[id].actor.voicing=false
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
        neighbor.actor.reply_pose=Vector4.ZERO
    hero.body.mood="calm"
    hero.body.reply_pose=Vector4.ZERO
func settle_mother():
    var p=people.lan
    p.actor.visible=true
    p.joining=false
    p.actor.position=land.at(-.825,.741)
    p.path.clear()
    p.step=4
    p.wait=9.2
    p.face=.75
func in_line(index):
    return CUSTOMERS[index if not book.lunch_count else book.Lunch.queue(book)[index]]
func order_key():
    var k=book.sold.size()
    if k>=book.tray.size(): return ""
    return in_line(k)
func invite(instant=false):
    if waiting: return
    waiting=true
    for j in book.tray.size():
        if j<book.sold.size(): continue
        var person=people[in_line(j)]
        move_up(person,j-book.sold.size(),instant,false)
func queue_point(index,front):
    var pt=LINE[index]
    # Leave one carrying lane between the counter and the waiting
    # postman. He takes the last steps only when the shutter opens.
    if not front:pt=Vector2(-1.74,1.731) if index==0 else pt+Vector2(.81,1.57)
    var preferred=land.at(pt.x,pt.y)
    # The stalls change from one morning to the next. Before opening,
    # a customer at the edge of the market may need one step to the
    # left. A loaded slot and an ordinary invitation use the same spot.
    if nav.navigable(preferred,.324):return pt
    for span in [.321,.517,.72]:
        for offset in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
            var step=pt+offset*span
            if not nav.navigable(land.at(step.x,step.y),.324):continue
            var clear=true
            for other in people.values():
                if other.line<0 or other.line>=index:continue
                var point=other.target if other.pacing() else other.actor.position
                if Vector2(point.x,point.z).distance_squared_to(step)<.676:
                    clear=false
                    break
            if clear:return step
    var free=nav.snap(preferred)
    return Vector2(free.x,free.z)
func move_up(p,index,instant,front):
    p.line=index
    var pt=queue_point(index,front)
    p.face=PI if index==0 else (-2.16 if index==1 else -2.89)
    if instant:
        p.actor.position=land.at(pt.x,pt.y)
        p.actor.rotation.y=p.face
        p.path.clear()
        p.speed=.0
        p.wait=1.5
    else:
        var pos=p.actor.position
        var distance=pt.distance_to(Vector2(pos.x,pos.z))
        var speed=2.37 if front else 2.62
        # Someone still at the other end of town can hurry through
        # the open part of the lane, then slow down near the counter.
        if index==0:speed=maxf(speed,2.37+.686*smoothstep(4.,12.7,distance))
        if p.name=="lin":speed=minf(speed,1.692)
        p.travel(land,nav,pt,speed,.086*index+(.978 if checkout>0. else 0.))
        if front and distance>2.16:p.traffic.plan(self,p,true)
func next_in_line(instant=false):
    serving=true
    buyer_age=.0
    invite(instant)
    for j in range(book.sold.size(),book.tray.size()):
        move_up(people[in_line(j)],j-book.sold.size(),instant,true)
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
const Passover=preload("res://actors/passover.gd")
func collect(key,good,origin=null,item=null):
    var p=people[key]
    hand_off(p)
    var present=Passover.new()
    present.assign(self,p,good,origin,item)
    transfer.append(present)
    return present
func hand_off(p):
    var key=p.name
    p.actor.pose("receive",1.11)
    p.actor.smile_override=.87
    p.actor.talk=false
    p.holding=4.4
    p.line=-1
    p.focus=Vector3.ZERO
    p.face=-.53
    checkout=.99
    if key=="lin":
        p.travel(land,nav,WALKS.lin[0],1.44,.917)
        p.face=ORIENTATION.lin
    else:
        # The postman heads for the post office, the florist turns
        # toward the garden, and the painter eats under a tree.
        var end={"pu":Vector2(-2.23,5.72),"su":Vector2(-4.714,3.61),"gu":Vector2(-3.197,3.86)}
        p.travel(land,nav,end[key],2.02,.935)
    if book.phase==Book.OPEN: next_in_line()
    else:
        waiting=false
        serving=false
func walk(p,dt):
    if not p.strolling and not p.joining:p.traffic.bypass(self,p,dt)
    var v=p.actor
    var d=p.path[p.cursor]-v.position
    d.y=0.
    var dist=d.length()
    var end=p.cursor==p.path.size()-1
    var speed=minf(p.pace,sqrt(dist*15.)) if end else p.pace
    p.speed=move_toward(p.speed,speed,dt*7.3)
    if dist>.012:
        var delta=d.normalized()*minf(dist,dt*p.speed)
        if not p.strolling and not p.joining and dt>.0001:
            var step=p.traffic.choose(self,p,delta/dt,dt)
            delta=p.traffic.stride(self,p,(step*dt).limit_length(dist))
        v.position=land.at(v.position.x+delta.x,v.position.z+delta.z)
        if delta.length_squared()>.000001:
            v.rotation.y=lerp_angle(v.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*10.6))
    if dist<(.068 if end else .19):
        p.cursor+=1
        if not p.pacing() and p.line==0:
            v.pose("wave",1.11)
        elif not p.pacing() and p.line>=1:
            v.pose("listen",1.2)
func passing(v,bike,dt):
    # Predict the two contacts of a passing bicycle about a second
    # ahead. A walker near its path can take a step aside and wave.
    if not bike or bike.speed<.46:return Vector3.ZERO
    var a=v.position-bike.position
    var t=a.dot(bike.v_forward)
    if t<-.37 or t>1.51+minf(5.401,bike.speed*1.076):return Vector3.ZERO
    var time=clampf(t/maxf(.847,bike.speed),.0,1.)
    var angle=clampf(bike.swing*time*.424,-.486,.486)
    var ahead=bike.v_forward.rotated(Vector3.UP,angle)
    var dx=Vector3(ahead.z,.0,-ahead.x)
    var across=dx.dot(a)
    if absf(across)>1.17:return Vector3.ZERO
    var margin=lerpf(.69,1.124,smoothstep(.56,3.4,bike.speed))
    var side=1. if across>=.0 else -1.
    var need=margin-absf(across)
    if need<=.0:return Vector3.ZERO
    var gap=dx*side*minf(need,dt*(1.93+.917*(1.-time)))
    var p=v.position+dx*side*minf(need,.491)
    if nav.navigable(p,.263):return gap
    if absf(across)<.238 and nav.navigable(v.position-dx*side*.571,.281):return -gap
    return Vector3.ZERO
func may_move(p):
    return not serving and p.line<0 and not anchored and p.holding<=0. and (not p.visiting or p.pacing()) and not p.joining and not p.strolling and p.name not in ["tao","lin"]
var between=preload("res://actors/neighbours.gd").new()
var walking=false
var reply=""
var answer_delay=.0
var answered=.0
var addressee=""

func greet(p):
    var a=p.actor
    if p.greeting>.0 or a.gesture!="" or p.holding>.0 or anchored:return
    if walking and not a.desired_load and not a.seated and p.name in ["pu","lan"]:
        if p.name=="pu":a.pose("tip",1.63)
        else:a.pose("salute",1.392)
    else:
        a.pose("wave" if p.name!="tao" else "listen",1.42)
    between.greet_child(p)
    p.greeting=10.2
    if walking and reply.is_empty() and answered<=.0 and p.name in ["pu","su","lan"]:
        reply=p.name
        answer_delay=.308

func wave_back(dt):
    answered=maxf(.0,answered-dt)
    var a=hero.body
    if walking and a.gesture=="wave" and answered>2.96 and not addressee.is_empty():
        var sight=eye(addressee)-a.position
        if a.basis.z.dot(sight)>.046:hero.focus=eye(addressee)
    if reply.is_empty():return
    if not walking or anchored or serving or a.gesture!="" or a.talk or not hero.grounded or a.desired_load or a.hold>.02 or a.seated:
        reply=""
        return
    answer_delay-=dt
    if answer_delay>.0:return
    var friend=where(reply)
    var toward=friend.position-a.position
    if toward.length_squared()<13.56 and (a.basis.z.dot(toward)>-.42 or hero.actual_speed<.32):
        a.pose("wave",1.04)
        answered=4.34
        addressee=reply
        hero.focus=eye(reply)
    elif answer_delay>-.43 and hero.velocity.dot(toward)>.1:
        # She may still be a stride too far away. Give the same window
        # to a fast runner, a slow walk, and a low-refresh display.
        return
    reply=""

func tick(dt,point:Vector3,bike=null,street=false,destination=""):
    walking=street
    wave_back(dt)
    var hailed=destination.trim_prefix("say_") if street and hero.moving_to and destination.begins_with("say_") else ""
    now+=dt
    checkout=maxf(.0,checkout-dt)
    var girl=hero.body.position
    if can_serve(): buyer_age+=dt
    for n in people.values():n.traffic.track(n.actor.position,dt)
    between.tick(dt,self,hailed,point)
    for k in people:
        var p=people[k]
        var v=p.actor
        v.oven_glance=Vector4.ZERO
        v.inhale=.0
        if not v.visible or p.strolling:
            if p.scent.looked:p.scent.leave()
            if k=="su" and flowers and flowers.working:flowers.stop()
            if k=="gu" and painter and painter.working and not painter.hold:painter.stop()
            if k=="lin" and stoop and stoop.working:stoop.rest()
            continue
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
        var at_start=v.position
        var far=v.position.distance_squared_to(point)
        var gap=v.position.distance_squared_to(girl)
        p.greeting-=dt
        var on_hold=anchored and (p.focus!=Vector3.ZERO or v.talk)
        var moving=false
        # A friend coming back to the window will take those last two
        # steps even after entering the ordinary greeting radius.
        if p.calling_back and (gap<2.377 or not p.pacing()):
            p.cursor=p.path.size()
            p.calling_back=false
        var attention=gap<8.61 and p.line<0 and not serving and not p.calling_back and not (p.pacing() and k=="lin")
        var tween=1.-exp(-dt*5.)
        if p.holding>0.:
            p.holding=maxf(.0,p.holding-dt)
            v.smile_override=smoothstep(3.22,3.791,p.holding)*(1.-smoothstep(3.828,4.07,p.holding))
            if p.holding==.0: v.carry_object()
        var hammering=k=="tao" and smith and smith.duty(p,dt,far,gap,on_hold)
        var sweeping=k=="lin" and stoop and stoop.duty(p,dt,far,gap,on_hold)
        var mobile=may_move(p)
        var waiting_for_child=k==hailed and p.line<0 and not p.visiting and not p.joining and not anchored
        var yielding=mobile and (not waiting_for_child or p.aside.active()) and bike==null and p.lead<=.0 and p.aside.advance(self,p,dt)
        var beside=p.line==0 and not serving and not anchored and p.aside.active()
        if beside:yielding=p.aside.advance(self,p,dt,true)
        if not yielding:p.aside.cancel()
        if yielding:
            moving=true
        elif hammering:
            v.target=smith.looking()
        elif sweeping:
            v.target=stoop.focus
        elif p.visiting:
            if p.lead>.0:
                if p.holding>0. and v.gesture=="receive":
                    v.rotation.y=lerp_angle(v.rotation.y,-1.867,1.-exp(-dt*10.1))
                p.lead-=dt
            elif p.pacing():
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
            if p.holding>0. and v.gesture=="receive":
                v.rotation.y=lerp_angle(v.rotation.y,-1.867,1.-exp(-dt*10.1))
            p.lead-=dt
        elif waiting_for_child or (k=="gu" and painter and painter.called() and painter.available()):
            # Tapping someone on an errand calls out to them. Their
            # original route is still there if Xiaoman turns away.
            v.target=eye("man")
            if gap<30.25:greet(p)
            var turn=girl-v.position
            v.rotation.y=lerp_angle(v.rotation.y,atan2(turn.x,turn.z),tween)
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
                greet(p)
            elif p.line>=0:
                v.target=land.at(-1.67,-1.74,1.31)
                if not serving and walking and p.scent.turn>.0:
                    var turn_to=clampf(angle_difference(face,p.scent.angle),-.836,.836)
                    face+=turn_to*p.scent.turn*.916
                if serving and p.line==0:
                    face=-2.342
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
        if mobile and not yielding:
            # Local yielding is limited to the walkable ground. A visitor
            # gives a passing child room without changing their destination.
            var step=passing(v,bike,dt)
            if step.length_squared()>.00001:
                v.position=land.at(v.position.x+step.x,v.position.z+step.z)
                p.speed=maxf(p.speed,step.length()/maxf(.01,dt))
                if not moving:
                    v.rotation.y=lerp_angle(v.rotation.y,atan2(step.x,step.z),1.-exp(-dt*12.71))
                v.target=eye("man")
            var correction=Vector3.ZERO
            var delta=v.position-girl
            if hero.body.visible and absf(delta.y)<.87:
                delta.y=.0
                var distance=delta.length()
                if distance<.74:
                    if distance<.023:delta=Vector3.RIGHT.rotated(Vector3.UP,p.face)
                    correction+=delta.normalized()*(.74-distance)
            if is_instance_valid(runner) and runner.visible and absf(runner.position.y-v.position.y)<.87:
                var duck_gap=v.position-runner.position
                duck_gap.y=.0
                var distance=duck_gap.length()
                if distance<.94:
                    if distance<.014: duck_gap=Vector3.RIGHT.rotated(Vector3.UP,p.face)
                    correction+=duck_gap.normalized()*(.94-distance)*1.12
            if correction.length_squared()>.0002:
                var give=v.position+(correction*minf(1.,dt*10.41)).limit_length(dt*2.02)
                if nav.navigable(give,.21):
                    v.position=land.at(give.x,give.z)
                    moving=true
        p.simulate+=dt
        var delay=.0
        if far>310.: delay=.084
        if far>620.: delay=.164
        if far>1100.: delay=.236
        if light_work and far>72.: delay=.128
        if p.simulate>=delay or v.talk:
            v.terrain=nav if far<169. or v.talk else null
            if k=="gu" and painter:painter.prepare(p.simulate,far)
            if k=="su" and flowers:flowers.prepare(p,p.simulate,far)
            if p.snack:p.snack.prepare()
            if yielding:v.aside=p.aside
            var gait=p.speed
            if moving and dt>.0001:
                var footstep=v.position-at_start
                footstep.y=.0
                gait=footstep.length()/dt
            if k in between.looks or k in between.lowering:v.meeting=between.pose_for(p)
            var smell=p.scent
            smell.glimpse(self,p,p.simulate,not ((yielding and not beside) or sweeping or hammering or trays.is_empty()))
            if not (yielding or sweeping or hammering) and p.line>0:smell.overhear(self,p)
            var was_talking=v.talk
            if smell.voice>.447:
                v.talk=true
                v.target=smell.aim
            v.tick(p.simulate,.0 if yielding else gait/v.scale.x)
            v.talk=was_talking
            if smell.pointing>.001:smell.point(v)
            v.meeting=null
            v.aside=null
            if p.snack:p.snack.direct()
            if k=="su" and flowers:flowers.direct(v)
            if k=="gu" and painter:painter.direct()
            if hammering:smith.direct(v)
            if sweeping:stoop.direct(v)
            p.simulate=.0
    for sale in transfer.duplicate():
        if sale.pose(self,dt): transfer.erase(sale)

