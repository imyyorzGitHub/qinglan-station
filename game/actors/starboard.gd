extends RefCounted
## The two travellers sit on the rigid centre of the clockwork carriage.
## In turns the girl's shoulders and the cat's head seek the horizon. A
## small leather handle is fixed in carriage space, to her right.
const Grip=preload("res://actors/cradle.gd")
const HOLD=Vector3(-.69,2.756,2.266)
const DOWN=Basis(Vector3.DOWN,Vector3.FORWARD,Vector3.RIGHT)
const SOFT=Basis(Vector3.UP,Vector3.FORWARD,Vector3.LEFT)
const TRACE=Vector3(-.028,-.051,.009)
var girl
var cat
var ship
var keep=[]
var old=[]
var before=[]
var t=.0
var calm=.0
var glance=.0
var lens=Vector3.ZERO
var near=.0
var pet=.0
var turn=.0
var display=.0
var reach=.0
var palm=Vector3.ZERO
var tip=Vector3.ZERO
var greeting=.0
var greet_time=.0
func mount(g,q):
    if ship:return
    ship=q
    girl=g.hero.body
    cat=g.pets
    keep=[girl.global_transform,girl.target,girl.visible,girl.terrain,girl.talk,girl.hat_angle,
        girl.paused,girl.smile_override,girl.road_wind,girl.mood,girl.wind,girl.seated,
        girl.sit_blend,girl.tea_lean,girl.tea_reach,girl.wink]
    old=[cat.hugged,cat.waiting,cat.cat.visible]
    for o in [cat.cat,cat.back,cat.face,cat.tail,cat.stare]+cat.feet+cat.ears:
        before.append([o,o.transform,o.visible])
    cat.hugged=true
    cat.waiting=true
    cat.cat.visible=true
    girl.visible=true
    girl.talk=false
    girl.terrain=null
    girl.seated=true
    girl.sit_blend=1.
    girl.paused=false
    girl.mood="calm"
    girl.pose("",.05)
    girl.gait_speed=.0
    girl.crouch=.0
    t=.0
    calm=.0
    glance=.0
    near=.0
    pet=.0
    display=.0
    reach=.0
    turn=.0
    greeting=.0
    greet_time=.0
func dismount():
    if not ship:return
    RenderingServer.global_shader_parameter_set("paper_port",Vector4.ZERO)
    RenderingServer.global_shader_parameter_set("paper_starboard",Vector4.ZERO)
    girl.global_transform=keep[0]
    girl.target=keep[1]
    girl.visible=keep[2]
    girl.terrain=keep[3]
    girl.talk=keep[4]
    girl.hat_angle=keep[5]
    girl.paused=keep[6]
    girl.smile_override=keep[7]
    girl.road_wind=keep[8]
    girl.mood=keep[9]
    girl.wind=keep[10]
    girl.seated=keep[11]
    girl.sit_blend=keep[12]
    girl.tea_lean=keep[13]
    girl.tea_reach=keep[14]
    girl.wink=keep[15]
    girl.tick(.017,.0)
    cat.hugged=old[0]
    cat.waiting=old[1]
    cat.cat.visible=old[2]
    for a in before:
        a[0].transform=a[1]
        a[0].visible=a[2]
    keep.clear()
    before.clear()
    old.clear()
    ship=null
    cat=null
    girl=null
func watch(camera):
    lens=camera
    glance=2.51
func wave():
    greet_time=1.693
func petting():
    calm=3.875
func step(dt,heel,climb,bank,pace,rush):
    t+=dt
    greet_time=maxf(greet_time-dt,.0)
    glance=maxf(.0,glance-dt)
    calm=maxf(.0,calm-dt)
    var drift=1.-exp(-dt*5.11)
    greeting=smoothstep(.0,.372,greet_time)*(1.-smoothstep(1.297,1.693,greet_time))
    var idle=sin(.347*t-.624)
    var companion=maxf(smoothstep(.75,.961,idle),smoothstep(.0,.639,calm))
    near=lerpf(near,companion*(1.-.686*greeting),drift)
    pet=lerpf(pet,smoothstep(.678,.975,near)*(1.-greeting),1.-exp(-dt*7.3))
    display=lerpf(display,smoothstep(.621,.96,rush)*(1.-near),drift)
    reach=lerpf(reach,maxf(greeting,display)*(1.-.95*pet),1.-exp(-dt*11.6))
    turn=lerpf(turn,bank,drift)
    var deck=ship.whale.global_transform
    kitten(deck,heel,pace)
    var glance_at=smoothstep(.0,.321,glance)
    # Keep the sit bones planted. The belt and small cloth bag hang
    # between the back of the bench and the turned shoulder.
    var shoulder=.078+.197*near+.054*turn+.11*reach
    var hip=ship.PILOT+Vector3(.011+.022*near,-.489,-.019)
    girl.global_transform=deck*Transform3D(Basis(Vector3.BACK,-.184*heel-.044*near)*Basis(Vector3.UP,shoulder),hip)
    girl.road_wind=.11+.47*pace+.343*rush
    girl.wind=.38+.417*pace
    girl.tea_reach=.009+.008*sin(t*1.57)
    girl.tea_lean=.05+.141*rush-.07*climb+.063*near
    girl.hat_angle=-.076-.079*rush-.019*sin(3.47*t)+.011*cos(6.53*t)
    girl.smile_override=.623+.231*near+.17*reach+.042*cos(3.37*t)
    var look=deck*Vector3(3.87*turn+1.6*sin(.693*t),3.328+.82*cos(t*.838)+1.624*climb,7.196)
    look=look.lerp(cat.face.global_position,smoothstep(.36,.982,near))
    girl.target=look.lerp(lens,glance_at)
    girl.tick(dt,.0,.0,false,-heel*3.27)
    hands(deck)
    for side in [-.91,.91]:
        var p=deck*Vector3(side,3.05,2.86)
        var source=Vector4(p.x,p.y,p.z,.945+.044*sin(2.49*t+side))
        RenderingServer.global_shader_parameter_set("paper_port" if side>.0 else "paper_starboard",source)
    var axis=deck.basis.inverse()*cat.cat.global_basis.z
    ship.shade=Vector4(hip.x,hip.z,ship.GUEST.x-.105-.124*near,atan2(axis.x,axis.z))
func kitten(deck,heel,pace):
    var f=1.-.84*near
    var yaw=sin(.681*t-.711)*.27*f-.668*near+.057*turn
    var shift=Vector3(-.105-.124*near,.0,-.069+.041*near)
    cat.cat.global_transform=deck*Transform3D(Basis(Vector3.UP,yaw),ship.GUEST+shift)
    var bob=cos(t*3.668)
    cat.back.position.y=.205+.0045*bob-.022*pet
    cat.back.rotation=Vector3(.045*cos(t*2.322)-.042-.08*greeting,-.109*near,-heel*.313)
    var tilt=.052*sin(t*2.707)+.079*near-.056*greeting
    var swivel=-.441*near+(.542*sin(t*.871)+.384*turn)*f
    if glance>.0:
        var toward=cat.cat.to_local(lens)
        swivel=lerpf(swivel,clampf(atan2(toward.x,toward.z),-1.,1.),smoothstep(.0,.52,glance))
    cat.face.rotation=Vector3(-.065+.114*bob-.184*near-.231*greeting,swivel,tilt-.227*heel)
    cat.tail.rotation=Vector3(.241+.131*cos(t*2.387)-.05*pace,-1.37-.31*sin(t*2.17),.476*cos(t*1.69))
    cat.mien.desire=smoothstep(.319,.651,pet)
    cat.mien.love=pet
    cat.mien.fleck=near*.68
    cat.mien.attention=lens if near>.317 else Vector3.INF
    for j in cat.ears.size():cat.ears[j].rotation.z=(1. if j==0 else -1.)*(.053+.227*pow(maxf(.0,sin(t*4.11+j*1.46)),9.)+.22*pet)
    for j in cat.feet.size():
        var left=1. if j<2 else -1.
        var paw=sin(t*6.786)*left
        var stride=.014*(1.-absf(near*2.-1.))
        cat.feet[j].rotation.x=paw*stride*7.
        cat.feet[j].position.y=(.206 if j%2==0 else .21)+maxf(.0,paw)*stride
func hands(deck):
    var relative=girl.global_basis.inverse()*deck.basis
    var grip=relative*Basis(Vector3.RIGHT,.217)*DOWN
    var spot=girl.to_local(deck*HOLD)
    var pad=Vector3(.028,-.051,.009)
    Grip.solve(girl,-1.,spot-grip*pad,grip,Vector3(-.77,-.841,-.569),1.)
    girl.fingers(-1.,"R",.756,.041)
    palm=girl.to_global(girl.bone("HandR")*pad)
    # Her free hand rests on her lap, finds the cat between the ears,
    # then dips into the slipstream each time the whale calls.
    var lap=Vector3(.099,.655,.226)
    var base=Basis(Vector3.UP,-.273)*Basis(Vector3.RIGHT,.034)*SOFT
    var stroke=cat.face.to_global(Vector3(-.012,.102,.038+.067*cos(t*5.738)))
    var head=girl.to_local(stroke)
    var softly=relative*Basis(Vector3.UP,.965)*Basis(Vector3.RIGHT,.17)*SOFT
    var target=lap.lerp(head,pet)
    target.y+=.077*sin(PI*pet)
    var flutter=sin(6.93*t)
    var airborne=Vector3(.563-.158*greeting,.963+.043*flutter+.221*greeting,.086+.068*cos(t*5.14))
    var lifted=Basis(Vector3.BACK,.087+.93*greeting+.15*flutter)*Basis(Vector3.UP,1.361)*SOFT
    var palm_basis=base.slerp(softly,pet).slerp(lifted,reach)
    target=target.lerp(airborne,reach)
    Grip.solve(girl,1.,target-palm_basis*TRACE,palm_basis,Vector3(.615,-.873,-.484),1.)
    girl.fingers(1.,"L",.195-.186*reach,.041+.074*reach)
    tip=girl.to_global(girl.bone("HandL")*TRACE)
