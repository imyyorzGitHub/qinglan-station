extends RefCounted
## Xiaoman writes right-handed. With the pad braced against the left thumb,
## all reach and contact targets below are measured in the paper's frame.
const Arm=preload("res://actors/cradle.gd")
const Case=preload("res://actors/writing_case.gd")
const SHAFT=Vector3(.41201166,.24133104,.87863856)
const TRIPOD=Vector3(.08684722,-.02317424,.0523678)
const PIANO=Vector3(.05913,-.03902,.052796)
const REST=Vector3(.145,-.072,.004)
const PRESS=[
    Vector3(-.15166,-.13191,.71945),Vector3(-.05876,-.0387,.60873),
    Vector3(-.01757,.03329,.59529),Vector3(.01022,.0432,1.44463),
    Vector3(-.24678,-.13301,.17607),Vector3(.24787,.00839,.03425)]
const HOLD=[
    Vector3(-.1299,.00565,.47404),Vector3(-.07557,.03933,.84982),
    Vector3(-.04007,-.12764,.88003),Vector3(-.01618,-.10287,1.13185),
    Vector3(-.05436,-.05696,.34986),Vector3(.1761,-.03674,.19395)]
const NAMES=["IndexR","IndexTipR","MiddleR","MiddleTipR","ThumbR","ThumbTipR"]
const UPSTROKE=Vector3(.0,.00018,.00003)
const GRAB=Vector3(.0355,.0,.00391)
const POLE=Vector3(-1.,-.531,-.255)
const PIN=Case.PIN
var g
var a
var box1=Case.new()
var page
var press=Basis.IDENTITY
var write=Basis.IDENTITY
var support=Basis.IDENTITY
var seat=Transform3D.IDENTITY
var guide=Vector3.ZERO
var look=Vector3.ZERO
var eye=Vector3.ZERO
var fov=34.
var tilt=.439
var age=.0
var part=.0
var drift=.0
var gap=.0
var left=.0
var near=.124
var relaxed=false
var finger_at=Vector2.INF
var reach=.0
var seconds=.0

static func axis(v):
    return Basis(v.normalized(),v.length())

func begin(game,code):
    g=game
    a=g.hero.body
    box1.setup(g)
    box1.show(code)
    box1.rise(.428)
    page=box1.page
    press=axis(Vector3(2.18073,.39767,-1.76131))
    write=axis(Vector3(1.18115,-.06838,-2.46138))
    support=axis(Vector3(-.84828,1.4783,1.62241))
    age=.0
    finger_at=Vector2.INF
    reach=.0
    drift=.0
    gap=.0
    left=.0
    relaxed=g.prefs.reduced
    move(.0,.0)

func finish():
    if not box1.ready:return
    box1.hide()
    g.lens.roll=.0
    if not is_instance_valid(a):return
    a.tea_lean=.0
    a.reading=.0
    a.tea_reach=.0
    a.hat_angle=.0
    a.smile_override=.0
    a.target=Vector3.ZERO

func tray(low=.0):
    var rocking=.0 if relaxed else 1.
    var down=smoothstep(.0,1.,low)
    var u=tilt+.018*sin(2.763*age)*rocking+.213*down
    var face=Basis(Vector3.LEFT,Vector3(.0,sin(u),cos(u)),Vector3(.0,cos(u),-sin(u)))
    var shift=Vector3(.0041*sin(2.19*age),.0047*sin(2.86*age),.0041*sin(2.53*age))
    var pt=Vector3(-.0067,.989,.332)+shift*rocking
    pt+=Vector3(.111,-.271,-.094)*down
    var yaw=.0165*cos(1.63*age)*rocking+.253*down
    seat=Transform3D(face*Basis(Vector3.BACK,yaw),pt)
    box1.root.global_transform=a.global_transform*seat

func brace(amount=1.):
    # Settle the thumb on the wooden rim. The index and middle
    # fingertips brace it from below without pinching the web.
    a.fingers(1.,"L",.53358,.057)
    a.rot("ThumbL",-.441,-.487,-.35)
    a.rot("ThumbTipL",.14096,-.68788,-.45442)
    var wrist=seat*Vector3(-.19390851,-.00740323,-.0168352)
    Arm.solve(a,1.,wrist,seat.basis*support,Vector3(1.,-.771,-.44),amount)
    if amount>.999:left=maxf(left,a.bone("HandL").origin.distance_to(wrist))

func fingers(amount,opening=.0):
    var s=1.-opening*.49
    a.fingers(-1.,"R",.915*s,.052)
    for j in 6:
        var r=PRESS[j].lerp(HOLD[j],amount)*s
        a.rot(NAMES[j],r.x,r.y,r.z)

func solve(there,palm,strength=1.):
    var at=seat*there
    Arm.solve(a,-1.,at,seat.basis*palm,POLE,strength)
    if strength>.999:
        var miss=a.bone("HandR").origin.distance_to(at)
        gap=maxf(gap,miss)

func tap(at,open=.0,turn=.0,strength=1.):
    var spin=Basis(Vector3.BACK,turn)
    var up=Vector3(.0,.0,.0163)*open
    fingers(.0,open)
    solve(at+spin*PIANO+up,spin*press,strength)

func slide(p,q,u,h):
    return p.lerp(q,u)+Vector3.BACK*h*sin(PI*u)

func pen(u,hold):
    # A signature is brisker than the elbow. Let the wrist describe a
    # smoothed curve while the pencil pivots around its actual graphite.
    var script1=page.script1
    var t=u*script1.duration
    var lead=page.write(u,hold*(1.-smoothstep(.0,.006,page.lead.z)))
    var rest=box1.SHAFT
    var on=rest+GRAB
    var to=PIN+lead+UPSTROKE
    var avg=(script1.journey(t-.072)+script1.journey(t+.072)+script1.journey(t-.035)+script1.journey(t+.035))*.25
    var delay=(avg-lead).limit_length(.0063)
    var natural=-.364-.126*sin(.821*t)+.381*lead.x
    var spin=Basis(Vector3.BACK,natural)
    var finger=spin*TRIPOD
    var bend=Basis(Quaternion(finger.normalized(),(finger+delay*.754).normalized()))
    var wrist=bend*spin*write
    var stem=(bend*spin*SHAFT).normalized()
    var basis=Basis(Quaternion(Vector3.RIGHT,stem))*Case.flat(Vector3.ZERO).basis
    var pos=slide(rest,to,hold,.0451)
    var s=box1.pencil
    s.transform=Transform3D(Case.flat(rest).basis.slerp(basis,hold),pos)
    var anchor=slide(on+PIANO,to+bend*finger,hold,.0451)
    fingers(hold)
    solve(anchor,press.slerp(wrist,hold))
    if hold>.9999:
        var hand=a.bone("HandR")
        var approx=hand*(write.inverse()*(-TRIPOD))
        drift=maxf(drift,approx.distance_to(seat*pos))
    guide=pos

func address():
    var i=box1.code-1
    return box1.stocks[i].position+Vector3(.0056,-.0046,.0005)

func follow(dt,cursor):
    finger_at=cursor
    if cursor!=Vector2.INF:
        reach=move_toward(reach,1.,dt*5.49)
    elif box1.loose==Vector3.INF:
        reach=move_toward(reach,.0,dt*5.49)
    var held=reach>=1. and (cursor!=Vector2.INF or box1.loose!=Vector3.INF)
    move(dt,1. if held else minf(.99999,reach))

func drop():
    var from=reach
    if box1.loose!=Vector3.INF:
        box1.release=box1.loose
        box1.loose=Vector3.INF
        from=1.
    reach=.0
    finger_at=Vector2.INF
    return from

func work():
    var s=part
    var t=part-floorf(part)
    var k=smoothstep(.0,1.,t)
    var top=address()
    var target=PIN+page.PRINT+Vector3(.0056,-.0046,.0005)
    var ledge=Case.SHAFT+GRAB
    var first=PIN+Vector3(.0163,page.H*.471,.0)
    var second=PIN+Vector3(-.013,-page.H*.471,.0)
    var last=PIN+Vector3(-page.W*.5,-.001,page.CORE*2.)
    var finger=REST
    var opening=.0
    var turn=.0
    guide=top
    if s==1. and reach>=1.:
        guide=box1.lifting(seconds,finger_at)
        finger=guide+Vector3(.0056,-.0046,.0005)
    elif s<1.:
        opening=1.-k
        finger=slide(REST,top,k,.0411)
    elif s<2.:
        guide=box1.seal(t)
        finger=guide+Vector3(.0056,-.0046,.0005)
        turn=.216*sin(PI*t)
    elif s<3.:
        var r=smoothstep(.149,1.,t)
        guide=target.lerp(ledge,k)
        finger=slide(target,ledge,r,.056)
        opening=.513*sin(PI*r)
        turn=-.163*sin(PI*r)
    elif s<4.:
        pen(.0,k)
        return
    elif s<5.:
        pen(t,1.)
        return
    elif s<6.:
        pen(1.,1.-k)
        return
    elif s<7.:
        guide=PIN
        finger=slide(ledge,REST,k,.049)
        opening=k
    elif s<8.:
        guide=first
        finger=slide(REST,first,k,.054)
        opening=1.-k
    elif s<9.:
        finger=page.contact()
        finger+=PIN
        guide=finger
    elif s<10.:
        var start=PIN+page.where(.0163,page.H*.471)
        finger=slide(start,second,k,.033)
        guide=finger
        opening=.29*sin(PI*k)
    elif s<11.:
        finger=PIN+page.contact()
        guide=finger
    elif s<12.:
        var start=PIN+page.where(-.013,-page.H*.471)
        finger=slide(start,last,k,.046)
        guide=finger
        opening=.323*sin(PI*k)
        turn=-.226*k
    elif s<=13.:
        finger=PIN+page.contact()
        guide=finger
        turn=-.226*(1.-page.twist)
    tap(finger,opening,turn)

func move(dt,where):
    age+=dt
    seconds=dt
    part=where
    tray()
    box1.rise(dt)
    if part<1.:box1.seal(.0)
    if part>=2.:box1.seal(1.)
    var prog=clampf((where-4.),.0,1.)
    var roll=clampf(where-8.,.0,1.)+clampf(where-10.,.0,1.)+clampf(where-12.,.0,1.)
    page.roll(roll)
    if where<1.:page.stamp.hide()
    if where<3. or where>=6.:
        box1.pencil.transform=Case.flat(Case.SHAFT)
        page.write(prog,.0)
    a.target=box1.root.to_global(guide)
    a.tea_lean=.097
    a.reading=.721
    a.tea_reach=.008
    a.smile_override=.121+.163*smoothstep(4.962,5.991,where)
    a.hat_angle=-.171
    a.tick(dt,.0)
    brace()
    work()
    framing()

func framing():
    var f=smoothstep(1.755,4.,part)*(1.-smoothstep(11.661,13.,part))
    var h=smoothstep(11.764,13.,part)
    if relaxed:h=.0
    var d=.5 if relaxed else 1.
    var focus=Vector3(-.004,.0,.0)
    focus=focus.lerp(PIN+Vector3(.0,.001,.0),f*d)
    focus=focus.lerp(PIN+Vector3(.055,.0,.0),h)
    var offset=Vector3(-.021,-.019,.405)
    offset=offset.lerp(Vector3(-.119,-.048,.22),f*d)
    offset=offset.lerp(Vector3(-.101,-.043,.131),h)
    look=box1.root.to_global(focus)
    eye=look+box1.root.global_basis*offset
    fov=33.4+1.72*f+1.73*h
    var axis1=Basis.looking_at(look-eye,Vector3.UP).inverse()*box1.root.global_basis.y
    g.lens.roll=atan2(-axis1.x,axis1.y)+.013+.069*d*f
    near=maxf(.013,offset.length()-.157)
    g.lens.cam.near=near
    g.lens.track(eye,look,fov)
