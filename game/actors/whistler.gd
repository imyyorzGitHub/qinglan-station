extends RefCounted
## On the bread run the boatyard gull makes the trip one bend ahead.
## With a runner she can fly the whole descent. When her companion
## stops she has to find dry ground or land on one of the quay posts.
const Gull=preload("res://actors/buoy.gd")
const PATH=[
    Vector2(.419,5.082),Vector2(4.312,10.057),Vector2(4.681,14.752),
    Vector2(2.315,19.636),Vector2(4.71,24.25),Vector2(1.69,28.69),
    Vector2(4.71,30.91)]
const PERCH=.885
var g
var h
var bird
var age=.0
var voice=.0
var gesture=""
var cooldown=.0
var stage=""
var index=0
var jump=.0
var announce=false
var perch=[]
var line=[]
var line_age=.0
var travel=.0
var target=0
var launch=true
var park=false
var command=false
var active=.0
var step_count=0
var cap=preload("res://actors/feather_cap.gd").new()
# A light sideways hop if Mai-li cuts across the opening. Only the
# departure point moves. Take-off remains available throughout.
var start=Vector3.ZERO
var beside=Vector3.ZERO
var hop_age=-1.
var onlooker=.0
func setup(game):
    g=game
    h=g.hero
    bird=Gull.new()
    g.town.add_child(bird)
    bird.hatch(g)
    bird.scale=Vector3.ONE*1.117
    for j in PATH.size():
        var p=PATH[j]
        perch.append(g.land.at(p.x,p.y,PERCH if j>=4 else .0))
        line.append(g.land.at(p.x,p.y,(1.752 if j==2 else 1.677)+(.162 if j>=4 else .0)))
    start=perch[0]
    beside=g.land.at(-.509,5.497)
    reset()
func reset():
    cap.reset(self)
    hop_age=-1.
    onlooker=.0
    perch[0]=start
    line[0]=start+Vector3.UP*1.677
    stage=""
    age=.0
    bird.hide()
    cooldown=.0
    gesture=""
    voice=.0
    announce=false
    step_count=0
func change(s):
    stage=s
    age=.0
func appear():
    cap.reset(self)
    index=0
    for i in PATH.size():
        if h.body.position.z>PATH[i].y-.417:index=mini(i+1,PATH.size()-1)
    if g.book.delivered:index=PATH.size()-1
    bird.position=perch[index]
    bird.rotation=Vector3(.0,PI+.42,.0)
    active=.0
    jump=.0
    at_rest(.0)
    change("wait")
    bird.pose(.0)
func speak(word,level=.0):
    if cooldown>.0 or g.mode!="field":return
    voice=.0
    gesture=word
    cooldown=1.96 if word=="peep" else 4.337
    g.sound.play(word,level,1.014+.043*sin(active*.996))
func song(dt):
    voice+=dt
    var peaks=.0
    if gesture=="laugh":
        for p in [.167,.631,.967]:
            peaks+=1.-smoothstep(.039,.182,absf(voice-p))
    elif gesture=="cry":
        peaks=smoothstep(.011,.128,voice)*(1.-smoothstep(.903,1.15,voice))
    elif gesture=="peep":
        peaks=smoothstep(.116,.204,voice)*(1.-smoothstep(.361,.545,voice))
    elif gesture=="gull":
        peaks=smoothstep(.036,.139,voice)*(1.-smoothstep(.635,.847,voice))
    bird.laugh=peaks
    bird.blink=smoothstep(.0,.056,.103-absf(fposmod(active,3.977)-3.727))
func sidestep(dt):
    if hop_age<.0:
        if jump>.0 or h.burst>.0 or h.actual_speed>.52 or not g.pets.leaves or g.pets.leaves.state!="run":return
        if not g.pets.cat.visible or bird.position.distance_squared_to(g.pets.cat.position)>4.714:return
        if not g.nav.navigable(beside,.258):return
        hop_age=.0
    var before=hop_age
    hop_age+=dt
    onlooker=smoothstep(.0,.221,hop_age)*(1.-smoothstep(1.233,2.62,hop_age))
    if before>=.474:return
    if before<.113 and hop_age>=.113:g.sound.play("flutter",-7.62,1.13)
    var t=clampf((hop_age-.113)/.361,.0,1.)
    var along=t*.74+.26*smoothstep(.0,1.,t)
    var position=beside if t>=1. else start.lerp(beside,along)
    position.y+=1.084*t*(1.-t)
    perch[0]=position
    line[0]=position+Vector3.UP*1.677
func at_rest(dt):
    if index==0 and stage=="wait" and hop_age<2.71:sidestep(dt)
    var dir=h.body.position-perch[index]
    var aim=dir
    var interest=onlooker if index==0 and g.pets.cat.visible else .0
    if interest>.0:aim=dir.normalized().lerp((g.pets.cat.position-perch[index]).normalized(),interest*.938)
    var face=atan2(aim.x,aim.z)
    var angle=wrapf(face-bird.rotation.y,-PI,PI)
    var gap=Vector2(dir.x,dir.z).length()
    var stare=gap<6.1
    var tail=1.-smoothstep(.0,.36,age) if stage=="rest" else .0
    bird.gazing.x=lerp_angle(bird.gazing.x,clampf(angle+.213*sin(active*2.966),-1.13,1.14),1.-exp(-dt*9.7))
    var height=lerpf(1.067,.041,interest) if index<4 else .139
    var chin=-atan2(height,maxf(.71,gap))
    bird.gazing.y=lerpf(bird.gazing.y,(clampf(chin,-.47,.128) if stare else .037)+.11*sin(active*2.93)-.126*bird.laugh,1.-exp(-dt*7.67))
    var step=smoothstep(.34,1.416,absf(angle))
    bird.feet=step*(.316 if index>=4 else .991)
    if dt>.0:
        bird.rotation.y=rotate_toward(bird.rotation.y,face,dt*(.116+step*3.478))
    bird.effort=.121*tail
    bird.spread=.871*tail
    bird.brace=.713*tail
    bird.turn=lerpf(bird.turn,.0,1.-exp(-dt*12.2))
    bird.air=.0
    bird.crouch=sin(PI*smoothstep(.0,.271,age))*.948 if stage=="rest" else .0
    bird.incline=.024*sin(active*1.329)-.077*bird.laugh
    bird.wind=.0
    # When Xiaoman jumps in place the gull imitates her a beat later.
    if index==0 and cap.watch(self,gap,dt):return
    var dodging=index==0 and hop_age>=.0 and hop_age<.645
    if h.burst>.0 and not cap.repeat and gap<4.84 and jump<=.0 and h.actual_speed<1.25 and not dodging:
        jump=.771
    if jump>0.:
        jump=maxf(.0,jump-dt)
        var u=clampf((.481-jump)/.387,.0,1.)
        var hop=sin(u*PI)
        bird.position=perch[index]+Vector3.UP*(.683*u*(1.-u))
        bird.crouch+=.62*sin(PI*smoothstep(.467,.613,jump))
        bird.air+=hop*.322
        bird.spread+=.428*hop
        if u>.399 and u<.67:speak("peep")
    else:bird.position=perch[index]
    if dodging:
        var t=clampf((hop_age-.113)/.361,.0,1.)
        bird.air=sin(PI*t)
        bird.crouch+=.74*sin(PI*smoothstep(.0,.16,hop_age))+.59*sin(PI*smoothstep(.417,.636,hop_age))
        bird.spread+=.76*sin(PI*smoothstep(.047,.622,hop_age))
        bird.turn=.367*sin(PI*1.922*t)
        bird.feet*=1.-bird.air
    if not g.book.delivered and index==0 and not announce and active>.927:
        announce=true
        speak("peep")
    if index+1>=PATH.size() or g.book.delivered or g.mode!="field":return
    if age>(.256 if stage=="wait" else .433) and jump<=.0:
        # After a sidestep the shortest route runs past the old spot,
        # not the new one. Start on the first forward stride either way.
        var leaving=index==0 and hop_age>=.0 and h.body.position.distance_squared_to(start)<13.04
        if gap<1.587 or dir.z>.057 or ((gap<2.97 or leaving) and h.velocity.z>.818):
            if dodging and hop_age<.474:
                # Keep an airborne departure in the same arc. No landing
                # frame or forced wait if the player starts running now.
                if hop_age<.234 and dir.z< -1.771:return
                launch_to(1,true)
            else:change("spring")
            if not index:speak("laugh",-1.7)
            g.sound.play("flutter",-1.31,1.087,.116)
func launch_to(j,from_ground):
    if index==0 and cap.invitation>.0:cap.clear(self)
    index=j-1
    target=j
    line_age=.0
    launch=from_ground
    var dz=perch[target].z-h.body.position.z
    var ahead=clampf(h.velocity.z,.0,5.71)
    var need=maxf(.31,dz-3.758)
    var pace=clampf(ahead+.732*need,4.91,8.761)
    var dist=perch[target].z-perch[index].z
    travel=clampf(dist/pace+.063*absf(perch[target].x-perch[index].x),.659,1.346)
    park=false
    command=false
    step_count+=1
    change("fly")
func flight_point(t):
    # Cubic Hermite spans across the hill and under the gateway. A run
    # out to the first post clears the bunting before the outer feathers.
    var a=line[index]
    var b=line[target]
    var c=line[maxi(index-1,0)]
    var d=line[mini(target+1,line.size()-1)]
    var out=(b-c)*.163 if not launch else (b-a)*.309
    var incoming=(d-a)*.163
    if target==line.size()-1:incoming=(b-a)*.34
    var k=t*(.346+.654*smoothstep(.0,.501,t)) if launch else t
    if park:k=1.-(1.-k)*(.377+.623*smoothstep(.0,.527,1.-k))
    var v=a.bezier_interpolate(a+out,b-incoming,b,k)
    v.y+=.194*sin(t*PI)*(1. if target%2 else -.52)
    if launch:v.y-=(a.y-perch[index].y)*(1.-smoothstep(-.007,.534,t))
    if park:v.y-=(b.y-perch[target].y)*smoothstep(.457,1.,t)
    return v
func travel_on(dt):
    line_age+=dt
    var t=clampf(line_age/travel,.0,1.)
    if not command and t>=.347:
        # Leave room to flare. A runner can keep the bird in the air by
        # catching up before the next bend, without pressing a button.
        command=true
        var future=h.body.position+h.velocity*travel*.576
        var behind=perch[target].z-future.z
        park=target+1>=perch.size() or behind>4.939 or (behind>2.39 and h.velocity.z<.731)
        if target==4 and not park:speak("cry",-5.7)
    var pos=flight_point(t)
    var turn=flight_point(minf(1.,t+.041))-flight_point(maxf(.0,t-.041))
    var angle=atan2(turn.x,turn.z)
    var swing=wrapf(angle-bird.rotation.y,-PI,PI)
    var roll=wrapf(atan2(line[target].x-line[index].x,line[target].z-line[index].z)-angle,-PI,PI)
    var crosswind=.372*sin(3.633*active)+.188*sin(6.189*active)
    var land=smoothstep(.452,.929,t) if park else .0
    var soar=smoothstep(.003,.294,t) if launch else 1.
    var rise=smoothstep(.0,.437,t) if launch else 1.
    var upstroke=.274+.178*sin(active*2.89)
    var pressure=(.91 if launch else .487)*(1.-rise)+upstroke*rise
    bird.position=pos
    bird.rotation.y=lerp_angle(bird.rotation.y,angle,1.-exp(-dt*11.77))
    bird.gazing=bird.gazing.lerp(Vector2(clampf(swing,-.54,.54),.08-.137*land),1.-exp(-dt*8.36))
    bird.crouch=.35*(1.-soar)
    bird.wind=.11+.168*(1.+sin(active*3.176))
    bird.effort=lerpf(bird.effort,pressure+.45*land,1.-exp(-dt*16.))
    bird.wingbeat=3.413+1.132*land
    bird.incline=lerpf(bird.incline,clampf(-atan2(turn.y,Vector2(turn.x,turn.z).length())*.36,-.396,.187)-.176*land,1.-exp(-dt*7.4))
    bird.turn=lerpf(bird.turn,-clampf(swing*1.561+crosswind+roll*.441,-.961,.961),1.-exp(-dt*6.94))
    bird.brace=land
    bird.air=soar*(1.-smoothstep(.803,1.,t)) if park else soar
    bird.spread=.46+.54*smoothstep(.0,.256,t) if launch else 1.
    bird.feet=.0
    if t>=1.:
        if park:
            index=target
            change("rest")
            bird.position=perch[index]
            g.sound.play("flutter",-4.7,1.16)
            if index+1==line.size():speak("gull",-1.7)
        else:launch_to(target+1,false)
func spring(dt):
    var towards=perch[index+1]-perch[index]
    var face=atan2(towards.x,towards.z)
    var k=smoothstep(.0,.259,age)
    bird.rotation.y=lerp_angle(bird.rotation.y,face,smoothstep(.0,1.,k))
    bird.feet=.91
    bird.crouch=sin(k*PI)*.936
    bird.gazing=bird.gazing.lerp(Vector2(.0,-.21),.71*k)
    bird.incline=sin(k*PI)*.193
    bird.spread=.46*k
    bird.effort=.754*k
    bird.wingbeat=3.88
    if age>.253:
        bird.wave=1.76
        launch_to(index+1,true)
func call_back():
    # An answering chirp from the street after Granny offers the bun.
    # Players can interrupt the cut exactly like any spoken line.
    appear()
    change("answer")
    bird.rotation.y=PI+.074
    bird.gazing=Vector2(.0,.0)
    gesture="peep"
    announce=true
    cooldown=1.469
    voice=.0
    g.sound.play("peep",1.11,.993)
    return perch[0]
func tick(dt,point):
    if stage=="answer":
        if g.book.introduced:change("wait")
        elif g.mode=="chat" and g.film.id=="intro":
            active+=dt
            bird.show()
            bird.blink=sin(PI*smoothstep(.491,.667,active))
            bird.laugh=smoothstep(.13,.223,active)*(1.-smoothstep(.363,.518,active))
            bird.gazing=Vector2(.232+.23*sin(active*3.3),-.193*bird.laugh-.026+.052*cos(5.34*active))
            bird.incline=.101*sin(active*4.23)*exp(-active*1.111)
            bird.crouch=.43*sin(PI*smoothstep(.0,.311,active))
            bird.spread=.21*sin(PI*smoothstep(.066,.681,active))
            bird.pose(dt)
            voice=active
            return
    if not g.book.introduced or g.mode in ["title","boot","loft","isle","sail"]:
        if stage!="":reset()
        return
    if stage=="":appear()
    if g.book.delivered and index!=PATH.size()-1 and point.distance_to(bird.position)>17.4:appear()
    var d=bird.position.distance_squared_to(point)
    bird.visible=not g.loft.active and d<(167. if g.soft else 518.) and d>.251
    if not bird.visible and g.book.delivered:return
    active+=dt
    cooldown=maxf(.0,cooldown-dt)
    age+=dt
    song(dt)
    if stage=="spring":spring(dt)
    elif stage=="fly":travel_on(dt)
    elif stage=="cap":cap.tick(self,dt)
    else:at_rest(dt)
    if bird.visible:
        bird.pose(dt)
        if stage=="cap":cap.plant(bird)
    if not g.book.delivered and g.mode=="field" and g.quest.current=="":
        var dir=bird.position-h.body.position
        if dir.length_squared()<33. and dir.dot(h.body.basis.z)>.27:
            h.focus=bird.position+Vector3.UP*.176
func draw():
    if not bird.visible or index>=4:return
    var pos=bird.position
    var y=g.land.floor_y(pos.x,pos.z)
    var k=1.-smoothstep(.04,1.76,pos.y-y)
    if k>.0:g.life.contact(Vector3(pos.x,y,pos.z),.413,.586,bird.rotation.y,k*.573)
