extends RefCounted
## No stopwatch or scripted course. Each wrapped lunch makes one little
## sailor. Cross the stars in any order and the rest join the wake.
const Chart=preload("res://actors/chart.gd")
const PORT=Vector3(-21.98,.0,7.7)
const CENTER=Vector3(-17.04,3.055,7.51)
const LIMIT=Vector2(2.871,2.282)
const ANCHORS=[Vector2(-1.491,1.214),Vector2(.681,1.624),Vector2(1.726,-.761),Vector2(-.961,-1.446)]
var g
var events
var f:
    get: return events.get_ref()
var b
var kit
var mark
var friend
var facing=1.186
var meet_eye=Vector3(-18.616,4.533,9.37)
var meet_point=Vector3(-21.6,3.813,7.84)
var root
var apron
var toys=[]
var hulls=[]
var buoys=[]
var stars=[]
var recent=[]
var stamps=0
var position=Vector2.ZERO
var velocity=Vector2.ZERO
var heading=1.41
var tilt=.0
var breeze=.0
var recover=.0
var aiming=Vector2.INF
var wake=PackedVector4Array()
var steps=[]
var time=.0
var running=false
var post
var intro_eye=Vector3(-18.43,4.809,9.34)
var intro_target=Vector3(-21.38,3.983,7.88)
var overhead=Vector3(.217,6.84,4.083)
var view_target=Vector3(.0,.0,.5)
func craft(j,spot=Vector3.ZERO,yaw=.0,size=1.,span=.0):
    if j or not b.paper_ship:
        return kit.make("Fold"+str(j),root,spot,yaw,size,span)
    # Pu enlarges the pattern for the lead boat and fits a canvas
    # sail. The original belongs to the captain.
    var model=kit.make("Sailkit",root,spot,yaw,size,span)
    var sheet=Chart.finished(model,b.paper_ship-1,.691)
    sheet.name="Flagship"
    sheet.position.y=-.014
    sheet.rotation.y=PI*.5
    sheet.visibility_range_end=span
    return model

func setup(game,party,node):
    g=game
    events=weakref(party)
    b=g.book
    root=node
    kit=g.town.kit
    mark=g.land.at(-20.947,8.453)
    friend=g.land.at(-21.128,7.101)
    apron=kit.make("School",root,g.land.at(PORT.x,PORT.z),.0,1.,33.)
    post=kit.make("Toypost",root,g.land.at(-22.793,6.982),-.58,1.,42.)
    for j in 4:
        var x=PORT.x+.11+(j%2)*.472
        var z=PORT.z-.54+floorf(j*.5)*.419
        var toy=craft(j,g.land.at(x,z,.074),1.25-.28*j,.713,18.)
        toys.append(toy)
        var boat=craft(j)
        hulls.append(boat)
        var at=CENTER+Vector3(ANCHORS[j].x,.0,ANCHORS[j].y)
        var pole=kit.make("Afloat",root,at,.0,1.04,24.)
        buoys.append(pole)
        stars.append(kit.make("Sunstar",pole,Vector3.UP*.334,.2,1.23))
        pole.visible=false
        boat.visible=false
        wake.append(Vector4(.0,.0,.0,-1.))
        recent.append(.0)
        steps.append(Vector2.ZERO)
    purchases()
func purchases():
    for j in 4:
        toys[j].visible=not running and j<b.sold.size()
func words():
    if b.paper_ship:
        var painted=Chart.COLOURS[b.paper_ship-1][0]+"号"
        return [
            ["pu","船长借我看了她的小船。我拿包点心的蜡纸，照着折了只大的。","wave","pair"],
            ["man","是"+painted+"！咦，还多了一张帆。","surprise","face"],
            ["pu",("今天有四张纸，就有四艘船。" if b.tray.size()==4 else "今天有三张纸，就有三艘船。")+"船头碰一碰星星，叫它们跟你走。","laugh","pair"]]
    return [
        ["pu","我把包点心的蜡纸都收起来了。猜猜做了什么？","wave","pair"],
        ["man","一艘，两艘……有几份午饭，就有几艘小船！","surprise","face"],
        ["pu","四只都能下水啦！船头碰一碰星星，叫它们跟你走。" if b.tray.size()==4 else "今天只有三只。外婆把自己的点心分成两半啦。先去捞星星！","laugh","pair"]]
func start():
    stamps=0
    running=true
    time=.0
    aiming=Vector2.INF
    position=Vector2(-2.219,.086)
    velocity=Vector2.ZERO
    heading=1.317
    recover=.0
    breeze=.0
    tilt=.0
    for j in 4:
        buoys[j].visible=j<b.tray.size()
        stars[j].visible=true
        recent[j]=.0
        hulls[j].visible=j==0
        steps[j]=position
        wake[j]=Vector4(.0,.0,.0,-1.)
    purchases()
    trail(0,position,heading,.0)
    g.pets.pond.parade=true
    f.clear_view(CENTER,4.45)
    g.lens.staging(intro_eye,intro_target,43.2,.352)
    g.hero.body.pose("hand",1.473)
    g.hero.turn_to(CENTER,.1,true)
    g.sound.play("letter",-1.4,.943)
func stop():
    running=false
    for j in 4:
        buoys[j].visible=false
        hulls[j].visible=false
        wake[j]=Vector4(.0,.0,.0,-1.)
    g.town.race.mats[2].set_shader_parameter("fleet",wake)
    g.pets.pond.parade=false
    if f.guest:f.guest.actor.smile_override=.0
    g.hero.body.smile_override=.0
    g.pets.pond.ships=[]
    purchases()
func clear():
    stop()
func ambient(dt):
    post.get_child(0).rotation.z=.011*sin(f.sparkle*.91)
    if not running: return
    for j in 4:
        if not buoys[j].visible: continue
        var a=f.sparkle*2.61+j
        buoys[j].position.y=CENTER.y-.021+.018*sin(a)
        buoys[j].rotation.x=.09*cos(a)
        stars[j].position.y=.346+.036*sin(a)
        stars[j].rotation.y=.551*sin(a*1.25)+.192
        stars[j].rotation.z=.131*cos(a*.971)
    if g.mode=="party" and f.stage!="meet":
        var dest=hulls[0].position
        g.hero.focus=dest
        f.guest.actor.target=dest
func key(code):
    if code in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] and recover<=.0:
        breeze=.618
        recover=1.51
        g.hero.body.pose("wave",1.32)
        g.sound.play("slide",-5.3,1.12)
func look(p,_drag):
    if time<.59: return
    var cam=g.lens.cam
    var dir=cam.project_ray_normal(p)
    if dir.y>-.061: return
    var origin=cam.project_ray_origin(p)
    var spot=origin+dir*((CENTER.y-origin.y)/dir.y)-CENTER
    var place=Vector2(spot.x,spot.z)
    var shortest=99.
    for j in b.tray.size():
        if not buoys[j].visible: continue
        var d=cam.unproject_position(buoys[j].position+Vector3.UP*.257).distance_to(p)
        if d<85. and d<shortest:
            place=ANCHORS[j]
            shortest=d
    aiming=(place/LIMIT).limit_length(.99)*LIMIT
func release(cancelled):
    if cancelled: aiming=Vector2.INF
func ground(point):
    return CENTER+Vector3(point.x,.0,point.y)
func trail(index:int,here:Vector2,theta:float,speed:float):
    var boat=hulls[index]
    var small=.82 if index>0 else 1.111
    if index>0:
        recent[index]=minf(1.,recent[index])
        small*=maxf(.003,smoothstep(.0,.473,recent[index]))
    var wobble=time*4.23+.781*index
    boat.position=ground(here)+Vector3.UP*(.011*sin(wobble)+.024*cos(wobble*.379))
    boat.scale=Vector3.ONE*small
    boat.rotation=Vector3(.061*cos(wobble)-.061*minf(1.,speed),theta,tilt*.39+.089*sin(wobble))
    wake[index]=Vector4(boat.position.x,boat.position.z,theta,speed)
func lead(dt):
    var physical=g.hands.movement()
    var cam=g.lens.cam.basis
    var vector=Vector2(cam.x.x,cam.x.z).normalized()
    var steer=Vector2.ZERO
    if physical.length_squared()>.025:
        steer=vector*physical.x+vector.orthogonal()*physical.y
        aiming=Vector2.INF
    elif aiming.is_finite():
        var target=aiming-position
        steer=(target*2.273).limit_length()
        if target.length()<.041:
            aiming=Vector2.INF
            steer=Vector2.ZERO
    var target_speed=1.512+1.322*smoothstep(.0,.48,breeze)
    var change=.0
    if steer.length_squared()>.001:
        change=angle_difference(heading,atan2(steer.x,steer.y))
    elif breeze>.051: steer=Vector2(sin(heading),cos(heading))
    heading+=change*(1.-exp(-dt*9.47))
    tilt=lerpf(tilt,clampf(-change*.61,-.351,.351),1.-exp(-dt*6.87))
    var front=Vector2(sin(heading),cos(heading))
    var move=front*target_speed*steer.length()*clampf(.29+.71*front.dot(steer.normalized()),.0,1.)
    velocity=velocity.lerp(move,1.-exp(-dt*(5.25 if steer!=Vector2.ZERO else 4.3)))
    if steer==Vector2.ZERO and velocity.length_squared()<.00011: velocity=Vector2.ZERO
    position+=velocity*dt
    var uv=position/LIMIT
    if uv.length_squared()>1.:
        position=uv.normalized()*LIMIT
        var normal=(uv/LIMIT).normalized()
        velocity-=1.122*maxf(.0,velocity.dot(normal))*normal
    trail(0,position,heading,velocity.length())
    steps[0]=position
    for j in b.tray.size():
        if not buoys[j].visible or position.distance_squared_to(ANCHORS[j])>.187: continue
        buoys[j].visible=false
        stamps+=1
        if stamps<b.tray.size():
            hulls[stamps].visible=true
            steps[stamps]=position
            recent[stamps]=.0
            hulls[stamps].rotation.y=heading
        if aiming.is_finite() and aiming.distance_to(ANCHORS[j])<.19: aiming=Vector2.INF
        g.sound.play("coin",-3.1,.966+.061*stamps)
        g.life.fire(buoys[j].position+Vector3.UP*.207,13,.532)
        if stamps==b.tray.size(): f.finish()
func follow(dt):
    var array=[]
    for j in b.tray.size():
        var boat=hulls[j]
        if not boat.visible: continue
        if j>0:
            recent[j]+=dt
            var d=steps[j-1]-steps[j]
            var desired=.683 if j==1 else .582
            var turn=atan2(d.x,d.y) if d.length()>.1 else hulls[j-1].rotation.y
            turn=lerp_angle(boat.rotation.y,turn,1.-exp(-dt*7.4))
            var dist=d.length()-desired
            var delta=d.normalized()*dist if d.length()>.07 else -Vector2(sin(turn),cos(turn))*desired
            delta=delta.limit_length(2.74*dt)
            steps[j]=((steps[j]+delta)/LIMIT).limit_length(1.048)*LIMIT
            trail(j,steps[j],turn,delta.length()/maxf(dt,.001))
        array.append(steps[j])
    for j in b.tray.size():
        if buoys[j].visible: array.append(ANCHORS[j])
    g.pets.pond.ships=array
    g.town.race.mats[2].set_shader_parameter("fleet",wake)
func play(dt):
    time+=dt
    recover=maxf(.0,recover-dt)
    breeze=maxf(.0,breeze-dt)
    var move=smoothstep(.38,1.51,time)
    if g.prefs.reduced: move=1.
    g.lens.track(intro_eye.lerp(CENTER+overhead,move),intro_target.lerp(CENTER+view_target,move),lerpf(43.2,42.86,move))
    var n=maxi(1,ceili(dt/.024))
    for i in n:
        if time>.511 and f.stage=="play": lead(dt/n)
        follow(dt/n)
func celebrate(dt):
    var a=f.age
    time+=dt
    # When the hulls reach the bank the two stand still long enough to
    # exchange a look. The last cheer stays in the waterside shot.
    var girl=g.hero.body
    var kid=f.guest.actor
    var glance=smoothstep(1.671,2.322,a)*(1.-smoothstep(3.177,3.885,a))
    g.hero.focus=hulls[0].position.lerp(g.crowd.eye("pu"),glance)
    kid.target=hulls[0].position.lerp(g.crowd.eye("man"),glance)
    kid.smile_override=.281+.694*glance
    girl.smile_override=.236+.629*glance
    if a-dt<2.176 and a>=2.176:kid.pose("wave",1.473)
    if a-dt<2.592 and a>=2.592:girl.pose("cheer",1.312)
    var k=smoothstep(.036,1.87,a)
    if not g.prefs.reduced: f.clear_view(CENTER,lerpf(4.45,.0,smoothstep(.57,1.,k)))
    var angle=.63*a-.94
    var dest=Vector2(.391*cos(angle),.837*sin(angle))
    var dir=dest-position
    heading=lerp_angle(heading,atan2(dir.x,dir.y),1.-exp(-dt*3.4))
    velocity=velocity.lerp(dir.limit_length(1.186),1.-exp(-dt*3.04))
    position+=velocity*dt
    steps[0]=position
    tilt=lerpf(tilt,.0,dt*3.)
    trail(0,position,heading,velocity.length())
    follow(dt)
    var eye=CENTER+Vector3(2.86,.918,.551)
    var target=CENTER+Vector3(-.814,.512,.026)
    if g.prefs.reduced: return
    g.lens.track((CENTER+overhead).lerp(eye,k),(CENTER+view_target).lerp(target,k),lerpf(42.86,42.18,k))
func draw():
    if not running: return
    for p in buoys:
        if p.visible:
            g.life.mote(p.position+Vector3.UP*.36,.823,Color("ffb62e"),.478+.11*sin(time*3.21))
    if aiming.is_finite() and f.stage=="play":
        var pos=ground(aiming)
        g.life.mote(pos,.44,Color("fffabf"),.748,5.)
    var pos=hulls[0].position
    var u=Vector3(sin(heading),.0,cos(heading))
    for j in 2:
        var step=fposmod((time*2.32+j*.5),1.)
        var at=pos-u*(.227+.42*step)
        g.life.mote(at,.38+step*.611,Color("e9fff9"),(.37-.34*step)*velocity.length(),5.,.0)
