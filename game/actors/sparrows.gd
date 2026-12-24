extends RefCounted
## The little flock lives at fixed corners of the town. They look up
## first, then spring away, and return only when the cat has gone.
const Tit=preload("res://actors/tit.gd")
const BOOK=preload("res://systems/bakery.gd")
const FLOCKS=[
    [.81,3.96,1.24,1.16,1.99],
    [1.69,4.36,5.96,7.26,1.99],
    [2.31,3.86,.64,-.26,3.33],
    [3.87,16.72,5.72,21.48,3.33],
    [2.93,17.18,1.08,20.65,1.99],
    [-11.48,-1.34,-11.98,-4.1,1.99],
    [-10.91,-.11,-9.78,1.56,3.33],
    [4.53,-4.96,4.96,-6.32,1.99],
    [23.4,18.21,21.05,16.79,3.33]]
class Titmouse:
    var body
    var spot=Vector3.ZERO
    var home=Vector3.ZERO
    var base=Vector3.ZERO
    var start=Vector3.ZERO
    var end=Vector3.ZERO
    var dest=Vector3.ZERO
    var age=.0
    var duration=1.
    var tilt=.0
    var motion="forage"
    var calm=.0
    var delay=.0
    var bearing=.0
    var size=.0
    var turn=.0
    var mind=.0
    var foot=.0
    var alert=.0
    var peck=.0
    var phase=.0
var g
var h
var birds=[]
var time=.0
var recent=.0
var visitor
var food
var feeding=.0
var stage="wait"
var palm=Vector3.ZERO
var last=Vector3.ZERO
var clock=.0
var elapsed=.0
var departure=Vector3.ZERO
var landing=Vector3.ZERO
var route=Vector3.ZERO
var look=Vector3.ZERO
var rng=RandomNumberGenerator.new()
func setup(game):
    g=game
    h=g.hero.body
    var kit=g.town.kit
    kit.read(preload("res://assets/nature/tit.glb"))
    rng.seed=88149
    for j in FLOCKS.size():
        var p=FLOCKS[j]
        var b=Titmouse.new()
        b.body=Tit.new()
        b.phase=j*31.241
        b.spot=g.land.at(p[0],p[1])
        for x in g.town.obstacles:
            if absf(p[2]-x[0])<.001 and absf(p[3]-x[1])<.001:
                b.home=Vector3(p[2],x[8]+p[4],p[3])
                break
        assert(b.home!=Vector3.ZERO,"Missing lamp or sign")
        b.size=rng.randf_range(.967,1.274)
        b.body.hatch(kit,g.town,b.size,b.phase)
        b.body.visible=false
        b.base=b.spot
        b.body.position=b.base
        b.body.rotation.y=rng.randf_range(-PI,PI)
        birds.append(b)
    visitor=Tit.new()
    visitor.hatch(kit,g.town,.984,.22)
    visitor.visible=false
    food=kit.make("Crust",g.town)
    food.visible=false
func invite():
    if stage!="wait" or g.mode!="sit" or g.modal!="" or not g.book.first_bake.size(): return
    stage="call"
    clock=.0
    elapsed=.0
    feeding=.0
    g.sound.play("pat",-5.,1.34)
    g.toast_time=0.
    h.target=h.to_global(Vector3(-.273,.89,.512))
    if not g.prefs.reduced:
        # The lens stays under the player's control during the visit.
        var a=h.rotation.y
        g.lens.goal_pitch=.096
        g.lens.goal_yaw=a+(.416 if g.yard.sharing else .643)
        g.lens.goal_radius=2.253
        g.lens.blend(1.28)
func wing(sound="flutter",quieter=.0):
    if g.mode not in ["field","garden","photo","sit"] or recent>.0: return
    recent=.526
    g.sound.play(sound,quieter,rng.randf_range(.94,1.137))
func alarm(loc):
    var v=loc-h.position
    var c=g.pets.cat.position-loc
    var d=1.057+clampf(g.hero.actual_speed*.225,.0,1.22)
    if v.length_squared()<d*d or (g.pets.cat.visible and c.length_squared()<2.087): return true
    for p in g.crowd.people.values():
        if p.actor.visible and p.actor.position.distance_squared_to(loc)<.79: return true
    return false
func begin(b,state,goal):
    b.motion=state
    b.age=.0
    b.start=b.body.position
    b.end=goal
    b.duration=rng.randf_range(.212,.302) if state=="hop" else clampf(.554+b.start.distance_to(b.end)*.194,.81,1.65)
    b.tilt=rng.randf_range(-1.,1.)
    b.turn=b.body.rotation.y
    if state=="land": b.duration*=1.17
func arc(a,b,t,side,height):
    var v=b-a
    var p=a.lerp(b,1.-pow(1.-t,1.37))
    var s=sin(t*PI)
    p+=Vector3(v.z,0.,-v.x).normalized()*s*side
    p.y+=s*height
    return p
func glide(b,dt):
    var t=clampf(b.age/b.duration,.0,1.)
    var hover=b.motion=="hop"
    var n=.0
    var peak=.0
    if hover:
        n=.046*b.tilt
        peak=.107
    else:
        n=.506*b.tilt
        peak=.973 if b.motion=="rise" else .64
    var pos=arc(b.start,b.end,t,n,peak)
    var next=arc(b.start,b.end,minf(1.,t+.023),n,peak)
    var dir=(next-pos).normalized()
    var activity=smoothstep(.0,.112,t)*(1.-smoothstep(.81,1.,t))
    if hover:
        b.body.rotation.x=.137*sin(PI*t)
        b.body.rotation.y=lerp_angle(b.turn,b.bearing,smoothstep(.0,.87,t))
        b.body.pose(dt,.024*activity,0.,.0,.0,activity)
    else:
        b.body.rotation.y=lerp_angle(b.body.rotation.y,atan2(dir.x,dir.z) if t<.9 else b.bearing,1.-exp(-dt*16.))
        b.body.rotation.x=clampf(-dir.y*.729,-.597,.527)*activity
        b.body.rotation.z=.349*sin(PI*t)*b.tilt
        var soar=smoothstep(.41,.59,t)*(1.-smoothstep(.69,.82,t))
        b.body.pose(dt,activity,.0,soar,.0,.0)
    b.body.position=pos
    if t>=1.:
        b.base=b.end
        b.motion="watch" if b.motion=="rise" else "forage"
        b.age=.0
        b.calm=.0
        b.delay=3.61+rng.randf()*5.91 if b.motion=="watch" else .811+rng.randf()*1.4
        b.mind=.0
        b.peck=.0
func tick_one(b,dt):
    var bird=b.body
    var p=bird.position
    b.age+=dt
    if b.motion=="startled":
        if b.age>.055+.126*abs(sin(b.phase)):
            begin(b,"rise",b.home)
            if p.distance_squared_to(h.position)<33.: wing("flutter",-1.3)
        bird.pose(dt,.0,.0,.0,.31,.41)
        return
    if b.motion not in ["forage","watch"]:
        glide(b,dt)
        return
    var ground=b.motion=="forage"
    b.delay-=dt
    b.mind-=dt
    b.foot-=dt
    var v=h.position-p
    var gazing=v.length_squared()<6.08 and ground and fposmod(time+b.phase,5.3)>.89
    if ground and alarm(p):
        b.motion="startled"
        b.age=.0
        return
    if not ground:
        if b.delay<=.0 and not alarm(b.spot) and b.spot.distance_squared_to(h.position)>6.38:
            begin(b,"land",b.spot)
            return
    elif b.delay<=.0:
        b.delay=1.191+rng.randf_range(.28,3.1)
        var a=rng.randf_range(.0,TAU)
        var u=p+Vector3(sin(a),.0,cos(a))*.256
        var q=g.land.at(u.x,u.z)
        if not alarm(q) and q.distance_squared_to(b.spot)<.71 and absf(q.y-p.y)<.1 and g.nav.navigable(q,.114):
            b.bearing=a
            begin(b,"hop",q)
            return
    if b.mind<=.0:
        b.bearing=bird.rotation.y+rng.randf_range(-2.1,2.1)
        b.mind=rng.randf_range(.91,3.97)
    var aim=atan2(v.x,v.z) if gazing else b.bearing
    var twist=clampf(wrapf(aim-bird.rotation.y,-PI,PI),-.68,.68)
    var pc=fposmod(time+b.phase,2.984)
    var want=.0
    if pc<.51:
        want=pow(abs(sin(pc*TAU/.51)),1.731)
    if not ground or gazing: want=.0
    b.peck=lerpf(b.peck,want,1.-exp(-dt*94.))
    bird.rotation.y=lerp_angle(bird.rotation.y,aim,1.-exp(-dt*3.87))
    bird.pose(dt,.0,b.peck,.0,twist,.0)
func perch():
    return h.to_global(h.bone("HandR")*Vector3(.021,-.001,.0))
func path_to_visitor():
    # Pick a gap on the side of the bench the player faces. If she put it
    # between buildings an approach through the sky still works.
    var target=perch()
    var best=.0
    var way=Vector3(-1.,6.4,.41)
    for k in [-.91,-1.26,.45,1.07,-1.64,1.39,.0]:
        var aim=Vector3(sin(k),0.,cos(k)).rotated(Vector3.UP,h.rotation.y)
        var free=.0
        for i in range(2,20):
            var p=target+aim*(i*.33)
            if g.nav.inside(p.x,p.z,.24): break
            free=i*.33
        var score=free*(1.12 if k<-.52 else 1.)
        if score>best:
            best=score
            way=aim*free+Vector3.UP*4.276
    return way
func lift():
    if stage=="leave" or stage=="wait": return
    if visitor.visible:
        stage="leave"
        clock=.0
        last=visitor.position
        departure=last+route
        wing("flap")
    else:
        stage="wait"
    food.visible=false
    h.target=Vector3.ZERO
    h.smile_override=.0
func share(dt):
    if g.mode!="sit": lift()
    clock+=dt
    elapsed+=dt
    var welcome=stage not in ["leave","wait"]
    feeding=move_toward(feeding,1. if welcome else .0,dt*(1.29 if welcome else 2.819))
    h.sharing=smoothstep(.0,1.,feeding)
    if stage=="wait": return
    if welcome:
        food.visible=clock>.471 or stage!="call"
        palm=perch()
        food.global_position=h.to_global(h.bone("HandR")*Vector3(.011,-.076,.0))
        food.scale=Vector3.ONE*clampf((7.51-elapsed)*.31,.013,1.)
        h.target=food.global_position if not visitor.visible else visitor.position+Vector3.UP*.196
    if stage=="call" and clock>=.924:
        route=path_to_visitor()
        landing=palm+route
        visitor.position=landing
        visitor.visible=true
        stage="alight"
        clock=.0
    if stage in ["alight","leave"]:
        var inc=stage=="alight"
        var t=clampf(clock/(1.417 if inc else 1.371),.0,1.)
        var start=landing if inc else last
        var end=palm if inc else departure
        var p=arc(start,end,t,.341 if inc else -.316,.628 if inc else 1.4)
        var v=(end-start).normalized()
        var a=atan2(v.x,v.z)
        var on=1.-smoothstep(.829,1.,t) if inc else smoothstep(.0,.106,t)
        var k=smoothstep(.46,1.,t)
        visitor.position=p
        if inc: visitor.rotation.y=lerp_angle(a,h.rotation.y+.42,k)
        else: visitor.rotation.y=lerp_angle(visitor.rotation.y,a,1.-exp(-dt*20.))
        visitor.rotation.x=(.31-.57*k)*on if inc else -.641*on
        visitor.rotation.z=.443*on*sin(PI*t)
        visitor.pose(dt,on,.0,.16,.0,.0)
        if inc and t>.44 and t-dt/1.417<=.44: wing()
        if t>=1.:
            clock=.0
            visitor.visible=inc
            stage="palm" if inc else "wait"
    elif stage=="palm":
        visitor.position=palm
        var pick=fposmod(clock,2.61)
        var peck=pow(abs(sin((pick-.94)*TAU/.838)),2.6) if pick>=.94 and pick<1.778 and elapsed<7.65 else .0
        var turn=smoothstep(.33,.966,pick)*(1.-smoothstep(1.78,2.43,pick))
        if elapsed>7.7: turn=.0
        visitor.rotation.y=lerp_angle(visitor.rotation.y,h.rotation.y+.49*(1.-turn),1.-exp(-14.*dt))
        visitor.pose(dt,.0,peck,.0,.63*(1.-turn),.0)
        if clock<=3.3: h.smile_override=smoothstep(.043,.193,clock)*(1.-smoothstep(1.12,1.396,clock))*.98
        if elapsed>8.413: lift()
func tick(dt,point):
    time+=dt
    recent-=dt
    if stage!="wait" or feeding>.0: share(dt)
    for b in birds:
        var near=b.body.position.distance_squared_to(point)
        b.body.visible=near<(92. if g.soft else 314.) and near>.175
        if b.body.visible or b.motion not in ["forage","watch"]: tick_one(b,dt)
func draw():
    for b in birds:
        if not b.body.visible: continue
        var y=b.body.position.y-g.land.floor_y(b.body.position.x,b.body.position.z)
        if y<.411: g.life.contact(b.body.position,.279*b.size,.377*b.size,b.body.rotation.y,.385*(1.-smoothstep(.0,.33,y)))
