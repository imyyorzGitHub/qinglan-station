extends RefCounted
## Board on the same side of the hull in either harbour. The pier is
## higher in town, so each jump starts at the actual top of the planks.
const HOP=2.684
const EXIT=3.317
var mother_from=Vector3.ZERO
var mother_rest=Vector3.ZERO
var mother_jump=Vector3.ZERO
var mother_turn=Vector3.ZERO
var exit_mother=Vector3.ZERO
var exit_cat=Vector3.ZERO
var exit_face=.0
var cat_facing=.0
var mother_at=false
var landing=Vector3.ZERO
var previous=Vector3.ZERO
var cat_from=Vector3.ZERO
var start_yaw=.0
var center=Vector2.ZERO
var arriving=0
var yaw=.0
var original=Transform3D.IDENTITY
var anchor=Vector3.ZERO
var boot_at=0
var cat_at=0
var start=Vector3.ZERO
func setup(g,side):
    var sea=g.voyage.sea
    var p=sea.BOARD[side]
    landing=g.land.at(p.x,p.y)
    previous=g.hero.body.position
    start=previous
    start_yaw=g.hero.body.rotation.y
    cat_from=g.pets.cat.position
    center=sea.MOOR[side]
    yaw=sea.HEAD[side]
    arriving=side
    original=Transform3D(Basis(Vector3.UP,yaw),Vector3(center.x,.069,center.y))
    var margin=1.902 if side==0 else 1.696
    anchor=original*Vector3(-margin,.0,-.451 if side==0 else -.619)
    anchor.y=landing.y
    # At home turn inland around the coppersmith's post and the barrel.
    # Stay north of the kitten's landing until the second jump is over.
    mother_from=original*Vector3(.0,-.044,.477)
    mother_jump=on_pier(g,-1.998 if side==0 else -1.854,.428)
    if side==0:
        mother_turn=on_pier(g,-2.917,.226)
        mother_rest=on_pier(g,-3.369,-.157)
        exit_mother=on_pier(g,-4.017,-.076)
    else:
        mother_turn=on_pier(g,-2.448,.209)
        mother_rest=on_pier(g,-2.513,-1.223)
        exit_mother=on_pier(g,-2.279,-1.662)
    exit_cat=on_pier(g,-2.899 if side==0 else -2.043,1.236)
    cat_facing=yaw+PI
    exit_face=-PI*.5 if side==0 else .0
    mother_at=false
    boot_at=0
    cat_at=0
func on_pier(g,x,z):
    var p=original*Vector3(x,.0,z)
    return g.land.at(p.x,p.z)
func leap(first,last,k,duration):
    # Constant acceleration between surfaces of different heights. Only
    # ease the horizontal approach, without hanging at the top of the arc.
    var p=first.lerp(last,lerpf(k,smoothstep(.0,1.,k),.19))
    p.y=lerpf(first.y,last.y,k)+4.905*duration*duration*k*(1.-k)
    return p
func alight(g,ship,dt,t):
    var m=ship.captain
    var stand=smoothstep(.021,.179,t)
    var step=clampf((t-.202)/.217,.0,1.)
    var walking=clampf((t-.426)/.534,.0,1.)
    var air=step>.0 and step<1.
    var press=sin(PI*smoothstep(.113,.237,t))
    var feet=ship.hull.to_global(ship.ROW.lerp(Vector3(-.391,.415,.446),stand))
    var p=leap(feet,mother_jump,step,.217*EXIT)
    var face=yaw+lerp_angle(PI,-.5*PI,smoothstep(.029,.208,t))
    if walking>.0:
        var u=lerpf(walking,smoothstep(.0,1.,walking),.378)
        p=mother_jump.bezier_interpolate(mother_turn,mother_rest,exit_mother,u)
        var direction=mother_jump.bezier_interpolate(mother_turn,mother_rest,exit_mother,u+.036)-p
        face=lerp_angle(face,atan2(direction.x,direction.z),smoothstep(.0,.37,u))
        face=lerp_angle(face,exit_face,smoothstep(.677,1.,u))
    var level=ship.hull.basis*Basis(Vector3.UP,PI)*Basis(Vector3.BACK,ship.hull.rotation.z*.58)
    m.transform=Transform3D(level.slerp(Basis(Vector3.UP,face),stand),p).scaled_local(Vector3.ONE*1.167)
    m.seated=t<.072
    m.smile_override=.693*(1.-smoothstep(.821,1.,t))
    m.tea_lean=.087*(1.-stand)+.314*press+.212*sin(stand*PI)
    m.tea_reach=.039*stand*(1.-step)
    m.target=ship.pilot.position+Vector3.UP*1.188 if t<.095 else Vector3.ZERO
    var rate=(p-mother_from)/maxf(.001,dt)
    m.tick(dt,minf(3.36,Vector2(rate.x,rate.z).length())*stand,rate.y,air)
    mother_from=p
    if step>=1. and not mother_at:
        g.sound.play("thud",-4.36,.923)
        mother_at=true
func balance(g,dt,age,boarding):
    var ship=g.voyage.ship
    var t=clampf(age/(HOP if boarding else EXIT),.0,1.)
    var a=t if boarding else 1.-t
    var step=smoothstep(.012,.31,a)
    var length=HOP if boarding else EXIT
    var flight=clampf((a-.329)/(.727/length),.0,1.)
    var settle=smoothstep(.641,.979,a)
    var height=sin(PI*smoothstep(.191,.357,a)) if boarding else sin(PI*smoothstep(.586,.714,a))
    var stand=ship.hull.to_global(ship.SEAT+Vector3(-.107,.422,.006))
    var from=start if boarding else landing
    var pos=leap(from.lerp(anchor,step),stand,flight,.727)
    var toe=sin(PI*flight)
    pos=pos.lerp(ship.hull.to_global(ship.SEAT),settle)
    if boarding:ship.serve(dt,.0,.0,.0,.0,true)
    else:alight(g,ship,dt,t)
    var h=ship.pilot
    var at_hop=flight>.01 and flight<.957
    var along=anchor-from
    var face=atan2(along.x,along.z)
    if not boarding:face+=PI
    if boarding:
        face=lerp_angle(start_yaw,face,smoothstep(.0,.134,t))
    face=lerp_angle(face,yaw+(PI*.5 if boarding else -PI*.5),smoothstep(.156,.357,a))
    face=lerp_angle(face,yaw+.071,smoothstep(.516 if boarding else .524,.766,a))
    if not boarding:face=lerp_angle(face,exit_face,smoothstep(.864,.999,t))
    var level=ship.hull.basis*Basis(Vector3.FORWARD,ship.hull.rotation.z*.56)*Basis(Vector3.UP,.071)
    h.transform=Transform3D(Basis(Vector3.UP,face).slerp(level,settle),pos)
    h.seated=a>.713
    h.target=ship.captain.to_global(Vector3(.0,1.26,.0)) if a>.612 else Vector3.ZERO
    h.tea_lean=.18*height+.15*sin(settle*PI)+.06*settle
    h.tea_reach=.03*settle
    h.hat_angle=-.227*toe
    h.smile_override=.507
    var speed=Vector2(previous.x-pos.x,previous.z-pos.z).length()/maxf(dt,.002)
    var up=clampf((pos.y-previous.y)/maxf(dt,.002),-3.6,3.6)
    h.tick(dt,minf(3.94,speed)*(1.-settle),up,at_hop)
    previous=pos
    if settle>.56:ship.steady(smoothstep(.56,.933,settle))
    var step_now=0 if t<(.267 if boarding else .324) else (1 if t<(.601 if boarding else .671) else 2)
    if step_now>boot_at:
        boot_at=step_now
        g.sound.play("thud",-3.61 if step_now==2 else -7.,1.167)
    if g.book.cat_friend:
        ship.kitten(dt,.0,.0)
        bound(g,ship,t,boarding)
func bound(g,ship,t,boarding):
    var cat=ship.cat
    var last=cat.cat.global_transform
    var start_at=.164 if boarding else .478
    var time=.818 if boarding else .771
    var duration=HOP if boarding else EXIT
    var u=clampf((t-start_at)*duration/time,.0,1.)
    var k=u if boarding else 1.-u
    var where=exit_cat
    var remote=original.affine_inverse()*cat_from
    if boarding and remote.z>.34 and remote.x< -1.62 and remote.x> -3.43 and cat_from.distance_to(exit_cat)<1.169:
        where=cat_from
    var end=leap(where,last.origin,k,time)
    var dir=last.origin-where
    var r=atan2(dir.x,dir.z)+(.0 if boarding else PI)
    var twist=smoothstep(.531,1.,k)
    if not boarding:r=lerp_angle(r,cat_facing,smoothstep(.749,.993,t))
    var tilt=-.478*sin(TAU*u)
    var rise=sin(PI*u)
    var crouch=sin(PI*smoothstep(start_at-.107,start_at+.022,t))+sin(PI*smoothstep(start_at+time/duration-.015,start_at+time/duration+.084,t))
    var rot=Basis(Vector3.UP,r).slerp(last.basis,twist)*Basis(Vector3.RIGHT,tilt)
    cat.cat.transform=Transform3D(rot,end)
    cat.back.position.y-=.068*crouch
    cat.face.rotation.x-=.811*tilt
    cat.tail.rotation.x-=rise*.652
    for j in cat.feet.size():
        cat.feet[j].rotation.x=(.764 if j%2==0 else -.981)*rise-.46*crouch
        cat.feet[j].position.y-=.067*crouch
    if u>=1. and not cat_at:
        cat_at=1
        g.sound.play("pat",-3.,1.166)
func path(sea,k,t):
    var a=sea.MOOR[k]
    var d=sea.GATES[k]
    var b=a+sea.vector(sea.HEAD[k])*(2.001 if k==0 else 1.713)
    var c=d-(sea.GATES[1-k]-d).normalized()*(2.337 if k==0 else 2.014)
    return a.bezier_interpolate(b,c,d,t)
func out(g,dt,t):
    var q=g.voyage
    var ship=q.ship
    var sea=q.sea
    var u=clampf(t,.0,1.)
    var k=u*u*(1.68-.68*u)
    var pos=path(sea,arriving,k)
    var dir=path(sea,arriving,k+.003)-pos
    var angle=sea.bearing(dir)
    var stride=smoothstep(.0,.34,u)
    var canvas=smoothstep(.123,.713,u)
    var oars=1.-smoothstep(.29,.642,u)
    var reach=sea.desired()*smoothstep(.047,.491,u)
    ship.clock(dt,pos,angle,stride*1.874,.0,sea.wind,canvas*sea.fill,reach,canvas,.0,.0,oars)
    ship.serve(dt,.0,stride,.0,1.-smoothstep(.002,.19,oars))
    ship.kitten(dt,stride,.0)
    g.sound.under_way=.567*stride
func home(g,dt,t):
    var q=g.voyage
    var ship=q.ship
    var sea=q.sea
    var u=clampf(t,.0,1.)
    var turn=smoothstep(.0,.471,u)
    var from=center
    var gate=sea.LANDING[arriving]
    var forward=sea.vector(sea.HEAD[arriving])
    var park=gate+forward*.473
    var pos=from.lerp(park,turn)
    var closing=smoothstep(.342,1.,u)
    pos=pos.lerp(sea.MOOR[arriving]+forward*(1.-closing)*.913,closing)
    var angle=lerp_angle(yaw,sea.HEAD[arriving],smoothstep(.0,.647,u))
    var canvas=sea.reef*(1.-smoothstep(.0,.441,u))
    var secure=smoothstep(.147,.498,u)
    var stride=1.-smoothstep(.24,1.,u)
    ship.clock(dt,pos,angle,stride*1.544,.0,sea.wind,canvas*sea.fill,sea.trim*canvas,canvas,.0,.0,secure)
    ship.serve(dt,.0,stride,.0,1.-smoothstep(.003,.218,secure))
    ship.kitten(dt,stride,.0)
    g.sound.under_way=.44*stride
