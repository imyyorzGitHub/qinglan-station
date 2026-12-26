extends RefCounted
## Small lives of the island. The ducks follow the filling pond, the gulls
## bank over the quay and Mai-li follows a familiar pair of boots.
const CAT_WALK=[Vector2(-3.76,1.69),Vector2(-5.79,1.23),Vector2(-7.89,2.24),Vector2(-4.54,3.41),
    Vector2(-.41,2.81),Vector2(3.98,3.04),Vector2(4.41,6.14),Vector2(-1.29,6.44)]
var town
var hero
var land
var paths
var kit
var book
var cat:Node3D
var runner:Node3D
var neighbors={}
var boots=preload("res://actors/passing_boots.gd").new()
var outside=false
var bakery=preload("res://actors/baker_cat.gd").new()
var back:Node3D
var face:Node3D
var forehead:ShaderMaterial
var tail:Node3D
var chime:Node3D
var bell_swing=Vector2.ZERO
var bell_momentum=Vector2.ZERO
var old_collar=Vector3.INF
var last_velocity=Vector3.ZERO
var ears=[]
var stare:Node3D
var mien=preload("res://actors/kitten.gd").new()
var feet=[]
var pond=preload("res://actors/pond.gd").new()
var lakes=[]
var gulls=[]
var moths=[]
var time=.0
var pat=.0
var watch=.0
var soles=preload("res://actors/softfeet.gd").new()
var leaves
var leading=false
var lead_speed=.0
var lead_nod=.0
var lead_face=Vector3.INF
var speed=.0
var delay=6.4
var stop=0
var route=PackedVector3Array()
var next=0
var checking=.0
var together=false
var waiting=false
var listen=.0
var source=Vector3.ZERO
var hugged=false
var avoid=false
var comfort=.0
var visited=Vector3.ZERO
var weight=.0
var near=false
var butterfly_spots=[]
var perch=.0
var perched=.0
var at_seat=false
var wanders=true
var hand=Vector3.ZERO
var chirp=.0
var splash_t=.0
var lag=.0
var low=false
func setup(village,player,nav,ledger):
    hero=player
    town=village
    land=town.land
    kit=town.kit
    book=ledger
    paths=nav
    cat=Node3D.new()
    cat.name="MaiLi"
    village.add_child(cat)
    cat.position=land.at(CAT_WALK[0].x,CAT_WALK[0].y)
    cat.rotation.y=-.91
    back=kit.make("Wheat",cat,Vector3.UP*.207)
    chime=kit.make("Buckwheat",back,Vector3(.0,.065,.234))
    face=kit.make("Kitten",back,Vector3(0,.142,.188))
    forehead=kit.paint("Marmalade").duplicate()
    for piece in face.get_children():
        if piece is MeshInstance3D:piece.material_override=forehead
    tail=kit.make("Plume",back,Vector3(.0,.033,-.152))
    stare=kit.make("Stare",face)
    mien.setup(cat)
    for s in [-1,1]:
        var key="L" if s==1 else "R"
        var ear=kit.make("Ear"+key,face,Vector3(.083*s,.091,-.006))
        ears.append(ear)
        feet.append(kit.make("Paw",cat,Vector3(.056*s,.206,.114)))
        feet.append(kit.make("Hind",cat,Vector3(.062*s,.21,-.119)))
    soles.setup(cat,land,feet)
    pond.setup(town,hero)
    lakes=pond.family
    for j in 12:
        var g=kit.make("Gull",town,Vector3.ZERO,.0,.87+.25*sin(j*2.1))
        gulls.append([g,kit.make("SailL",g),kit.make("SailR",g)])
    for j in range(21):
        var pos=[[-9.7,.07],[.66,-1.73],[3.01,11.1],[-10.69,-9.4],[-11.78,2.48],[-19.5,-6.12],[-19.77,7.61],[21.07,15.92],[9.11,-.06],[-4.76,6.04],[10.88,10.12],[8.09,-12.95],[14.6,-1.19],[-.58,-14.7],[2.16,19.81],[-1.7,4.27],[-6.47,1.74],[-1.42,1.19],[12.97,6.81],[5.2,2.76],[-16.1,2.54]][j]
        var h=Node3D.new()
        town.add_child(h)
        h.name="Butterfly"
        var kind="Butter" if j%3!=1 else "Sulphur"
        var loc=land.at(pos[0],pos[1])
        var unit=[h,kit.make(kind+"L",h),kit.make(kind+"R",h),loc,j==17 or j==18 or j==19 or j==20]
        moths.append(unit)
        if unit[4]: butterfly_spots.append(unit)
    refresh_flowers()
    tick(.01,hero.body.position)
func refresh_flowers():
    var flowers=[]
    for row in book.purchases:
        if row[0] in [1,2,3]: flowers.append(land.at(row[1],row[2]))
    for j in butterfly_spots.size():
        var spot=butterfly_spots[j]
        if j<flowers.size():
            spot[3]=flowers[j]
            spot[4]=false
        else: spot[4]=true
func trail(dest):
    route=paths.route(cat.position,dest)
    next=0
    visited=dest
func caress():
    bakery.caress()
    watch=1.94
    route.clear()
    speed=.0
    book.pet_today=true
    book.cat_friend=true
    together=true
    delay=3.7
func call_over():
    if not book.cat_friend: return
    together=not together
    if together: checking=.0
    else: route.clear()
    delay=4.
func paws(dt):
    var d=hero.body.position-cat.position
    d.y=0.
    var gap=d.length()
    near=gap<1.74
    delay-=dt
    checking-=dt
    watch=maxf(.0,watch-dt)
    pat=move_toward(pat,1. if watch>.33 and not bakery.greet else .0,dt*3.22)
    var look=gap<3.21
    var rate=.0
    var playing=leaves and leaves.chase
    var circle=bakery.side_step(self,dt)
    if watch>0.:
        var turn=lerpf(.91,7.73,smoothstep(.0,.224,bakery.time_to_go)) if bakery.greet else 9.
        cat.rotation.y=lerp_angle(cat.rotation.y,atan2(d.x,d.z),1.-exp(-dt*turn))
    elif waiting:
        rate=.0
    elif leading:
        if lead_face.is_finite():
            var v=lead_face-cat.position
            cat.rotation.y=lerp_angle(cat.rotation.y,atan2(v.x,v.z),1.-exp(-dt*7.446))
    elif playing:
        rate=leaves.trot(dt)
    elif together and not avoid:
        if gap>2.43 and checking<0. and hero.grounded and (hero.body.position.distance_to(visited)>.81 or next>=route.size()):
            checking=.52
            trail(hero.body.position)
        if gap<1.26: route.clear()
    elif delay<=.0 and next>=route.size() and not look and wanders:
        stop=(stop+1)%CAT_WALK.size()
        trail(land.at(CAT_WALK[stop].x,CAT_WALK[stop].y))
        delay=3.01+abs(sin(time*2.3))*7.01
    var walk=not playing and next<route.size() and watch<=.0 and not waiting and (not leading or lead_speed>.005) and (at_seat or together or not near)
    var delta=Vector3.ZERO
    var intended=Vector3.ZERO
    if circle!=Vector3.ZERO:
        intended=circle/maxf(.001,dt)
    elif walk:
        delta=route[next]-cat.position
        delta.y=0.
        rate=clampf((gap-1.22)*1.39,.97,5.08) if together or at_seat else 1.42
        if leading:rate=lead_speed
        if next==route.size()-1: rate=minf(rate,sqrt(delta.length()*9.99))
        intended=delta.normalized()*rate
    var shift_away=Vector3.INF
    if outside and not waiting and not playing and not leading and not avoid and not at_seat and watch<=.0 and pat<.005:
        shift_away=boots.step(dt,hero,paths,cat.position,intended)
    else:boots.reset()
    if shift_away.is_finite():
        # The old route began on the other side of a corner. Let the
        # usual follow behaviour find a fresh route from the safe spot.
        route.clear()
        checking=.0
        var pos=cat.position+shift_away
        cat.position=land.at(pos.x,pos.z)
        rate=shift_away.length()/maxf(dt,.001)
        if rate>.06:
            cat.rotation.y=lerp_angle(cat.rotation.y,atan2(shift_away.x,shift_away.z),1.-exp(-dt*19.3))
        else:
            cat.rotation.y=lerp_angle(cat.rotation.y,atan2(d.x,d.z),1.-exp(-dt*7.9))
    elif circle!=Vector3.ZERO:
        var pos=cat.position+circle
        cat.position=land.at(pos.x,pos.z)
        rate=intended.length()
        var face_angle=atan2(circle.x,circle.z)
        cat.rotation.y=lerp_angle(cat.rotation.y,face_angle,1.-exp(-dt*12.3))
    elif walk:
        var pos=cat.position+delta.normalized()*minf(dt*rate,delta.length())
        cat.position=land.at(pos.x,pos.z)
        cat.rotation.y=lerp_angle(cat.rotation.y,atan2(delta.x,delta.z),1.-exp(-dt*11.))
        if delta.length()<.112: next+=1
    elif not playing and near and not waiting and not avoid and not leading and listen<.19 and bakery.clock<.0:
        cat.rotation.y=lerp_angle(cat.rotation.y,atan2(d.x,d.z),1.-exp(-dt*5.7))
    if is_instance_valid(runner) and runner.visible and not waiting and not avoid and watch<=.0 and not at_seat:
        var gap_runner=cat.position-runner.position
        gap_runner.y=.0
        var distance=gap_runner.length()
        if distance<.946 and absf(cat.position.y-runner.position.y)<.81:
            var away=gap_runner.normalized() if distance>.02 else runner.basis.x
            var shift=away*minf(dt*2.16,.95-distance)
            var test=cat.position+shift
            if paths.navigable(test,.22) and land.floor_y(test.x,test.z)>cat.position.y-.24:
                cat.position=land.at(test.x,test.z)
                rate=maxf(rate,shift.length()/maxf(dt,.002))
                cat.rotation.y=lerp_angle(cat.rotation.y,atan2(shift.x,shift.z),1.-exp(-dt*11.))
    speed=move_toward(speed,rate,dt*13.)
    var p=time
    var free=watch<=.0 and pat<.001 and not waiting and (not playing or leaves.state in ["run","stalk"])
    var lift=Vector3.ZERO
    listen=maxf(.0,listen-dt)
    var alert=.0
    if free and not playing and not leading and listen>.0 and speed<.31:
        alert=smoothstep(.0,.41,listen)*(1.-smoothstep(.84,1.16,listen))
    if bakery.greet:free=true
    if free:lift=soles.follow(speed,dt)
    else:soles.rest()
    var gait=soles.gait if free else .0
    var gallop=soles.bound if free else .0
    var stride=soles.phase*TAU
    back.position.y=.207+.0033*sin(p*2.97)+lift.x+.043*pat
    back.rotation=Vector3(lift.y-.23*pat,.039*gait*sin(stride),lift.z+.037*sin(p*3.11)*pat)
    var wanted=-.438 if look else -.054
    if speed>.28: wanted=.03
    if alert>.0:
        var ray=source-face.global_position
        var tilt=-atan2(ray.y,Vector2(ray.x,ray.z).length())
        wanted=lerpf(wanted,clampf(tilt,-.79,.11),alert)
        cat.rotation.y=lerp_angle(cat.rotation.y,atan2(ray.x,ray.z),1.-exp(-dt*6.8*alert))
    face.rotation.x=lerp_angle(face.rotation.x,wanted+lead_nod+pat*.24+.087*sin(p*2.7),1.-exp(-dt*6.))
    face.rotation.z=.055*sin(p*2.12)+.152*pat*cos(p*8.4)+.187*alert
    face.rotation.y=.16*sin(p*.937)*(1.-pat)+.068*sin(p*7.84)*pat
    tail.rotation=Vector3(.194+.153*cos(p*3.31)-.86*gait,.62*sin(p*2.6),.369*cos(p*2.83))
    for j in ears.size():
        ears[j].rotation.z=(1 if j==0 else -1)*(.03+.29*pat-.13*alert+.14*pow(maxf(0.,sin(p*4.63+j*2.)),9.))
    mien.desire=smoothstep(.067,.489,pat)
    mien.attention=hero.body.to_global(Vector3(.0,1.219,.096)) if look else Vector3.INF
    if alert>.31:mien.attention=source
    mien.love=maxf(pat,.481 if together else .0)
    mien.fleck=maxf(gallop*.44,.671 if leading else .0)
    for j in feet.size():
        var front=j%2==0
        var leg=feet[j]
        leg.rotation=Vector3.RIGHT*(-.29*pat if front else .0)
        leg.position.y=.206+.034*pat if front else .21
    if free:soles.pose(lift.x)
    if playing:leaves.pose()
func sky():
    for i in gulls.size():
        var body=gulls[i][0]
        var south=i<8
        var rate=.241 if south else -.178
        var angle=(time*rate+floor(i/4.)*2.67+i*.117)
        var gust=sin(time*.72+i*1.02)
        var r=12.5+i%4*1.33
        var x=2.44+cos(angle)*r*1.36
        var y=(6.6 if south else 12.6)+1.3*sin(angle*.74)+sin(time*1.26+i)*.4+(i%3)*.78
        var z=(32.76 if south else -4.46)+sin(angle)*r*.641
        body.position=Vector3(x,y,z)
        body.rotation.y=atan2(-1.36*sin(angle)*rate,.641*cos(angle)*rate)
        body.rotation.z=-.26*signf(rate)+.16*gust
        var flap=gust*.1+.19+.57*smoothstep(-.11,.69,gust)*sin(time*8.83+i*3.92)
        gulls[i][1].rotation.z=flap
        gulls[i][2].rotation.z=-flap
func butterflies(point):
    for i in moths.size():
        var rec=moths[i]
        var spot=rec[3]
        var dist=spot.distance_squared_to(point)
        var o=rec[0]
        o.visible=not rec[4] and dist<(80. if low else 304.)
        if not o.visible: continue
        var p=time*(1.04+.41*sin(4.2*i))+i*17.5
        var r=1. if i<17 else .53
        var x=spot.x+r*sin(.73*p+2.)+r*.32*sin(p*2.11)
        var z=spot.z+r*cos(.91*p)+r*.29*sin(p*1.79)
        var y=.83+.28*sin(p*1.2)+.13*sin(p*2.1)+.06*cos(6.1*p)+.5*maxf(0.,sin(p*.41))
        o.position=land.at(x,z,y)
        if hugged:
            var pupil=hero.body.position+Vector3.UP*1.128
            var line=Geometry3D.get_closest_point_to_segment(o.position,pupil,point)
            o.position.y+=.913*(1.-smoothstep(.49,1.092,line.distance_to(o.position)))
        o.rotation=Vector3(.27*cos(p*2.1),-p*1.7,.41*sin(p))
        var wing=.37+.93*cos(time*27.13+i*1.6)
        if i==17:
            if perched>.0:
                var brim=hero.body.to_global(hero.body.bone("Hat")*Vector3(-.228,-.009,.171))
                var float_up=Vector3.UP*(.552*sin(PI*perched))
                o.position=o.position.lerp(brim,perched)+float_up
                var orient=hero.body.rotation.y-.57
                o.rotation=Vector3(lerpf(o.rotation.x,-.086,perched),lerp_angle(o.rotation.y,orient,perched),lerpf(o.rotation.z,.052,perched))
                var rest=.777+.331*cos(time*6.53)
                wing=lerpf(wing,rest,smoothstep(.78,1.,perched))
                o.scale=Vector3.ONE*(1.+.389*perched)
            else: o.scale=Vector3.ONE
        rec[1].rotation.z=wing
        rec[2].rotation.z=-wing
func collar(dt):
    mien.after_pose(dt)
    var distance=chime.global_position-old_collar
    old_collar=chime.global_position
    if distance.length()>.714 or dt<.00001:
        last_velocity=Vector3.ZERO
        return
    var delta_v=last_velocity-distance/dt
    last_velocity=distance/dt
    var acceleration=chime.get_parent().global_basis.inverse()*delta_v
    bell_momentum+=Vector2(-acceleration.z,acceleration.x).limit_length(1.61)*4.291
    var pose=Vector2(-back.rotation.x-.321,-back.rotation.z)
    var n=ceili(dt/.0143)
    var d=dt/n
    for i in n:
        bell_momentum+=((pose-bell_swing)*184.-bell_momentum*8.73)*d
        bell_swing+=bell_momentum*d
        bell_swing=bell_swing.clamp(Vector2(-.916,-.66),Vector2(.252,.66))
    chime.rotation=Vector3(bell_swing.x,.21*bell_swing.y,bell_swing.y)
func tick(dt,point):
    forehead.set_shader_parameter("flour_dab",1. if book.flour_dab==2 else .0)
    time+=dt
    perched=move_toward(perched,perch,dt*.977)
    bakery.release(self)
    if not hugged:paws(dt)
    else:soles.rest()
    bakery.advance(self,dt)
    lag+=dt
    if lag<.037 and low: return
    pond.tick(lag,point)
    lag=0.
    sky()
    butterflies(point)
