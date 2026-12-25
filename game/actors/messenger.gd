extends RefCounted
## The same pigeon, roll and leg ring stay on stage from one porch to
## the other. All timings here are in seconds. Books and quest state
## are changed by the caller only once the invitation has been read.
const UP=Vector3.UP
const Hop=preload("res://actors/hop.gd")
const Arc=preload("res://actors/post_arc.gd")
const Flight=preload("res://actors/crossing.gd")
const Reader=preload("res://actors/postboy.gd")
const Courier=preload("res://actors/tiny_post.gd")
const ZOOM=Vector3(-.27,.029,1.172)
const CHIN=Vector3(.022,1.131,.175)
const TOP=Vector3(.221,1.197,.204)
var post=Courier.new()
var hop=Hop.new()
var path=Arc.new()
var crossing=Flight.new()
var reader=Reader.new()
var g
var letter
var office
var hero
var pu
var bird
var lens
var point=Vector3.ZERO
var landing=false
var released=false
var stop=Transform3D.IDENTITY
var clock=.0
var close=false
var heading=Vector3.ZERO

func setup(game,writer):
    g=game
    lens=g.lens
    office=g.posthouse
    hero=g.hero.body
    pu=g.crowd.where("pu")
    bird=office.bird
    letter=writer
    post.setup(g,hero,letter)
    point=bird.position
    released=false
    landing=false
    clock=.0
    close=false

func frame(eye,at,fov,clip=.053,wide=1.636):
    lens.roll=.0
    lens.reference_width=wide
    lens.cam.near=clip
    lens.track(eye,at,fov)

func local(actor,offset,target,fov,clip=.053):
    var at=actor.to_global(target)
    frame(at+actor.global_basis.orthonormalized()*offset,at,fov,clip)

func pick(dt,t):
    var k=post.pick(dt,t)
    bird.look_at_point(hero.to_global(Courier.Falconer.HOME),dt)
    bird.pose(dt)
    if k<.319:
        letter.framing()
    else:
        var u=smoothstep(.319,1.,k)
        local(hero,Vector3(-.181,.023,1.436),Vector3(.037*u,1.027+.047*u,.174),34.)
    return k>=1.

func open_hand():
    post.landing(.0,.0,1.)
    var n=point.distance_to(post.arm.perch.origin)
    var height=clampf(.124+.136*n,.219,.577)
    hop.begin(bird,post.arm.perch,height,clampf(.56+.196*n,.74,1.192))
    post.landing(.0,.0,.0)

func summon(dt,t):
    var a=hop.arrival()
    var rise=clampf(t/(hop.REST+.581*hop.span),.0,1.)
    var press=smoothstep(-.03,.094,a)*(1.-smoothstep(.1,.281,a))
    var end=post.landing(dt,t,rise,press)
    var done=hop.move(dt,g.sound,end,-2.13)
    post.started=bird.to_global(Vector3(.0,.196,.036))
    var k=smoothstep(-.443,.291,a)
    var together=hero.to_local(bird.position)
    var focus=Vector3(.0,1.162,.19).lerp(together+Vector3.UP*.116,.493)
    focus=focus.lerp(TOP,k)
    var w=clampf(together.length()*.71+.697,1.672,2.972)
    local(hero,Vector3(-.368-.21*(1.-k),.054+.031*(1.-k),lerpf(w,1.233,k)),focus,lerpf(41.1,35.,k))
    if done:bird.perch_at(post.arm.perch)
    return done

func greet(dt,t,touch=.0):
    clock+=dt
    post.aglow=.361*touch
    post.waiting(dt,clock,landing,touch)
    var a=pu if landing else hero
    var m=.0 if g.prefs.reduced else .057*sin(clock*.92)
    var eye=Vector3(-.368+m+.101*touch,.054+.043*touch,1.233-.382*touch)
    local(a,eye,TOP.lerp(Vector3(.364,1.235,.287),touch*.64),35.)

func start_loading():
    post.tune=clock
    post.aglow=.0
    close=false

func load_ring(dt,t):
    var u=post.draw(dt,t)
    clock=post.tune+t
    var who=pu if landing else hero
    var w=smoothstep(.0,.667,u)*(1.-smoothstep(1.598,post.TRAVEL,u))
    var show_ring=u>.643 and u<1.574
    if not show_ring:
        var k=smoothstep(.0,.704,u)
        var eye=ZOOM.lerp(Vector3(-.368,.054,1.233),1.-k)
        eye.x+=.062*w
        eye.z-=.05*w
        local(who,eye,CHIN.lerp(TOP,1.-k),36.-1.61*w)
    else:
        var clip=office.carrier()
        frame(clip*Vector3(.124,.017,.061),clip.origin,42.3,.014)
    close=show_ring
    if t<post.TRAVEL:return false
    if not landing:post.stowed()
    return true

func dispatch():
    var target=crossing.prepare(g,letter.box1.code,post.arm.perch.origin)
    path.launch(crossing,hero,target)
    heading=target.basis.z

func lift(dt):
    clock+=dt
    var t=path.time+dt
    var rising=t-path.REST
    var hand=post.holding(dt,clock,true)
    var goal=path.snap_at(hand)
    var done=path.move(dt,g.sound,goal,-1.28)
    post.started=bird.to_global(Vector3(.0,.162,.031))
    var here=bird.position
    var k=clampf(rising/path.span,.0,1.)
    if rising<.251:
        var follow=smoothstep(.0,.33,rising)
        var y=hero.to_local(here)
        var aim=CHIN.lerp(y+UP*.141,.383+.374*follow)
        local(hero,Vector3(-.377,.068-.519*follow,1.254+.517*follow),aim,36.+8.18*follow)
    else:
        var rise=smoothstep(.223,.996,k)
        var up=lerpf(-.984,.5415,rise)
        var q=.0 if g.prefs.reduced else .582*(1.-rise)
        var dir=heading.rotated(UP,q)
        var push=lerpf(1.217,1.628,rise)
        var eye=here+UP*(up+.132)-dir*push
        var aim=here+UP*(.167+.061*rise)+heading*(.317*rise)
        frame(eye,aim,46.612+3.138*rise,.174+.16*rise,1.43)
    if done:
        post.release()
        crossing.begin()
        if path.arrival()>.00001:
            crossing.run(path.arrival(),Vector2.ZERO)
    return done

func expect():
    landing=true
    pu.position=office.stay
    pu.rotation.y=path.STAND
    pu.carry_object()
    pu.show()
    post.receive(pu)
    var hand=post.landing(.0,clock,1.,.0,true)
    path.arrive(crossing,office.stay,hand)
    post.landing(.0,clock,.0,.0,true)
    lens.roll=.0

func swoop(dt):
    clock+=dt
    var t=path.time+dt-path.REST
    var left=path.out-path.time-dt
    var raise=1.-smoothstep(.312,1.519,left)
    var end=post.landing(dt,clock,raise,path.impact(),true)
    var done=path.move(dt,g.sound,end,-.87)
    var at=bird.position
    post.started=at+UP*.158
    var stand=pu.position
    var axis=path.touch_yaw
    var drop=1.-clampf(left/path.DROP,.0,1.)
    if t<path.start_run-.066:
        # A three-quarter wide from the sea reveals the address as the
        # bird lines up. A high approach gets additional headroom.
        var sight=stand+UP*2.914
        var s=at.distance_to(sight)
        var y=lerpf(.436,.633,smoothstep(3.4,11.4,s))
        var aim=sight.lerp(at+UP*.116,y)
        var z=clampf(8.23+.713*s,9.,28.)
        var axis1=axis*Vector3(-.616,.329,.714).normalized()
        var eye=aim+axis1*z
        eye.y=maxf(eye.y,g.land.floor_y(eye.x,eye.z)+2.262)
        frame(eye,aim,43.1,.513,1.43)
    elif left>.487:
        var u=smoothstep(.0,.97,drop)
        var partner=stand+axis*Vector3(.143,.994,.133)
        var gaze=partner.lerp(at+UP*.161,.696-.282*u)
        var eye=gaze+axis*Vector3(-5.961+1.933*u,1.364-1.203*u,4.017-1.13*u)
        frame(eye,gaze,42.31-3.87*u,.213)
    else:
        var k=smoothstep(-.414,.318,-left)
        var face=pu.to_local(at+UP*.133)
        var aim=TOP.lerp(face,.442*(1.-k))
        var offset=Vector3(-.368,.054,1.233).lerp(Vector3(-.873,.164,2.293),1.-k)
        local(pu,offset,aim,35.+7.85*(1.-k))
    g.sound.soaring=lerpf(crossing.road.breeze,.0,smoothstep(.0,path.start_run+.34,t))
    crossing.company.scatter(dt,t,lens.shot_end)
    if done:
        bird.perch_at(post.arm.perch)
        crossing.end()
    return done

func upward():
    # Clear the edge of the ledge, then settle beneath the wind vane.
    stop=Transform3D(Basis(UP,office.front.rotation.y+.561),office.depot)
    hop.begin(bird,stop,.712,1.161)
    released=false
    reader.begin(g,post)

func read(dt,t,grin=.0,tuck=.0):
    clock+=dt
    var coming=t<.374
    if coming:
        post.landing(dt,clock,1.,.0,false)
        if hop.time<hop.REST:
            hop.start=post.arm.perch
            hop.a=hop.start.basis.get_rotation_quaternion()
        post.started=bird.position+UP*.182
    else:
        reader.step(dt,t-.374,grin,tuck)
    if not released:
        released=hop.move(dt,g.sound,stop,-3.18)
        if released:
            bird.perch_at(stop)
            office.capsule.hide()
    else:
        bird.noise(fposmod(t+1.393,6.417))
        bird.look_at_point(pu.to_global(Vector3(.0,1.34,.171)),dt)
        bird.pose(dt)
    var stage=t-.374
    if stage<.723:
        var h=smoothstep(.0,.716,stage)
        local(pu,Vector3(-.287,.032,1.258),Vector3(.036,1.095,.167),38.6-1.3*h)
    elif stage<3.433:
        var h=reader.frame.basis.orthonormalized()
        var at=pu.to_global(reader.frame.origin)
        var eye=at+pu.basis*h*Vector3(-.003,.016,.27+.014*sin(stage*1.71))
        frame(eye,at,34.3,.146)
    else:
        var h=.0 if g.prefs.reduced else smoothstep(3.4,6.6,stage)
        var eye=Vector3(.579-.176*h,.069,.88+.121*h)
        local(pu,eye,Vector3(.0,1.155,.162),37.)

func clear():
    if crossing.prepared:crossing.end()
    reader.clear()
    post.release()
    if office:office.capsule.hide()
    released=false
    landing=false
