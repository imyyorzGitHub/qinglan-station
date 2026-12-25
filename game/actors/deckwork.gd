extends RefCounted
## Board on the same side of the hull in either harbour. The pier is
## higher in town, so each jump starts at the actual top of the planks.
const HOP=2.684
const EXIT=2.684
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
    var margin=1.833 if side==0 else 1.564
    anchor=original*Vector3(-margin,.0,-.871)
    anchor.y=landing.y
    boot_at=0
    cat_at=0
func balance(g,dt,age,boarding):
    var ship=g.voyage.ship
    var t=clampf(age/(HOP if boarding else EXIT),.0,1.)
    var a=t if boarding else 1.-t
    var step=smoothstep(.0,.277,a)
    var flight=smoothstep(.276,.616,a)
    var settle=smoothstep(.681,.967,a)
    var height=smoothstep(.153,.263,a)*(1.-smoothstep(.263,.319,a))
    var stand=ship.hull.to_global(ship.SEAT+Vector3(-.107,.422,.006))
    var from=start if boarding else landing
    var pos=from.lerp(anchor,step).lerp(stand,flight)
    var toe=sin(PI*flight)
    pos.y+=.382*toe
    pos=pos.lerp(ship.hull.to_global(ship.SEAT),settle)
    ship.serve(dt,.0,.0,.0,.0,true)
    var h=ship.pilot
    var at_hop=flight>.01 and flight<.957
    var along=anchor-from
    var face=atan2(along.x,along.z)
    if not boarding:face+=PI
    if boarding:
        face=lerp_angle(start_yaw,face,smoothstep(.0,.134,t))
    face=lerp_angle(face,yaw+(PI*.5 if boarding else -PI*.5),smoothstep(.156,.357,a))
    face=lerp_angle(face,yaw+.071,smoothstep(.438,.781,a))
    var level=ship.hull.basis*Basis(Vector3.FORWARD,ship.hull.rotation.z*.56)*Basis(Vector3.UP,.071)
    h.transform=Transform3D(Basis(Vector3.UP,face).slerp(level,settle),pos)
    h.seated=a>.713
    h.target=ship.captain.to_global(Vector3(.0,1.26,.0)) if a>.612 else Vector3.ZERO
    h.tea_lean=.18*height+.15*sin(settle*PI)+.06*settle
    h.tea_reach=.03*settle
    h.hat_angle=-.227*toe
    h.smile_override=.507
    var speed=previous.distance_to(pos)/maxf(dt,.002)
    var up=clampf((pos.y-previous.y)/maxf(dt,.002),-3.6,3.6)
    h.tick(dt,minf(3.94,speed)*(1.-settle),up,at_hop)
    previous=pos
    if settle>.56:ship.steady(smoothstep(.56,.933,settle))
    var step_now=0 if t<.232 else (1 if t<.619 else 2)
    if step_now>boot_at:
        boot_at=step_now
        g.sound.play("thud",-3.61 if step_now==2 else -7.,1.167)
    if g.book.cat_friend:
        ship.kitten(dt,.0,.0)
        var k=smoothstep(.127,.606,t) if boarding else 1.-smoothstep(.536,.934,t)
        var last=ship.cat.cat.global_transform
        var vacated=landing+original.basis*Vector3(.0,.0,1.587)
        var where=cat_from if boarding and cat_from.distance_to(landing)<3.36 else vacated
        var r=lerp_angle(yaw+(PI*.5 if boarding else -PI*.5),last.basis.get_euler().y,smoothstep(.487,1.,k))
        var end=where.lerp(last.origin,k)+Vector3.UP*(.564*sin(PI*k))
        ship.cat.cat.transform=Transform3D(Basis(Vector3.UP,r).slerp(last.basis,smoothstep(.71,1.,k)),end)
        if t>(.611 if boarding else .939) and not cat_at:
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
