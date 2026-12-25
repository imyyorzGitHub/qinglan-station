extends RefCounted
## The little brass clasp travels on the moving ankle. A rolled letter
## changes carrier twice. In between, the proof on the wing is a light
## mesh. Only the close shot needs every graphite line and paper fold.
const Hand=preload("res://actors/cradle.gd")
const Desk=preload("res://actors/penmanship.gd")
const Falconer=preload("res://actors/falconer.gd")
const PINCH=[
    Vector3(.11428,-.11406,.66809),Vector3(-.05006,-.07706,1.04058),
    Vector3(.12132,-.13858,.85641),Vector3(-.0185,-.09108,1.13519),
    Vector3(-.24564,-.42103,.18983),Vector3(.34643,-.09043,.16181)]
const DIRECTION=Vector3(1.15313,2.26477,.65233)
const PLACE=Vector3(.01382858,.0,.08285307)
const STOW=Vector3(-.154,1.041,.253)
const PICK=.881
const TRAVEL=2.196
const TOUCH=.976
const CATCH=1.294
const UNDO=TRAVEL-CATCH
var g
var a
var bird
var shelf
var arm=Falconer.new()
var page
var desk
var in_hand=Transform3D.IDENTITY
var pincher=Basis.IDENTITY
var max_gap=.0
var max_tip=.0
var max_load=.0
var tune=.0
var taken=false
var issued=false
var started=Vector3.ZERO
var aglow=.0

func setup(game,sender,writer):
    g=game
    a=sender
    desk=writer
    page=writer.page
    shelf=g.posthouse
    bird=shelf.bird
    bird.show()
    shelf.capsule.show()
    shelf.closure(.0)
    arm.setup(a,bird)
    pincher=Desk.axis(DIRECTION)
    tune=.0
    aglow=.0
    max_gap=.0
    max_tip=.0
    max_load=.0
    taken=false
    issued=false
    started=a.to_global(Falconer.HOME+Falconer.HEAD)

func receive(pu):
    a=pu
    arm.setup(pu,bird)
    shelf.closure(.0,true)
    tune=.0
    aglow=.0
    started=a.to_global(Falconer.HOME+Falconer.HEAD)
    page.node.hide()

func grip_hand(side,firm=1.,opening=.0):
    # A narrow gap between the index and the other fingers allows
    # the coiled letter to turn in the pinch as we close the clip.
    a.fingers(side,"L" if side>0. else "R",.915-.353*opening,.052,.0,.18*firm)
    for j in 6:
        var v=Desk.PRESS[j].lerp(PINCH[j],firm)
        v.z*=1.-.492*opening
        v.y*=1.-.29*opening
        v.x*=1.-.24*opening
        var name1=Desk.NAMES[j]
        if side>0.:name1=name1.trim_suffix("R")+"L"
        a.rot(name1,v.x,-side*v.y,-side*v.z)

func around(swing):
    return Basis(Vector3.UP,swing)*Basis(Vector3.BACK,PI)

func pinch(point,spin,amount=1.,release=.0,swing=.132):
    grip_hand(-1.,1.,release)
    var basis=spin.orthonormalized()*around(swing)
    var wrist=point+basis*PLACE
    Hand.solve(a,-1.,wrist,basis*pincher,Desk.POLE,amount)
    if amount>=1.:
        var hand=a.bone("HandR")
        max_gap=maxf(max_gap,hand.origin.distance_to(wrist))
        var true_at=hand*(pincher.inverse()*(-PLACE))
        max_tip=maxf(max_tip,true_at.distance_to(point))

func rest(t):
    var breath=Vector3(.004*sin(3.1*t),.004*cos(2.48*t),.004*sin(3.36*t))
    var spin=Basis(Vector3.UP,-1.98+.072*sin(t*2.186))*Basis(Vector3.RIGHT,-.232+.106*sin(2.584*t))
    return Transform3D(spin.scaled(Vector3.ONE/a.scale.x),STOW+breath)

func mount(frame):
    in_hand=frame
    page.node.global_transform=a.global_transform*frame*Transform3D(Basis.IDENTITY,-page.axis())

func pick(dt,t):
    var k=clampf(t/PICK,.0,1.)
    var hold=smoothstep(.0,.306,k)
    var draw=smoothstep(.289,.958,k)
    var low=smoothstep(.435,1.,k)
    if not taken:
        page.node.reparent(g.town,true)
        page.node.show()
        taken=true
    desk.age+=dt
    desk.tray(low)
    desk.box1.root.visible=k<.999
    var from=desk.seat*Transform3D(Basis.IDENTITY,Desk.PIN+page.axis())
    var now=from.interpolate_with(rest(.0),draw)
    now.origin+=from.basis.z*.0036*hold*(1.-draw)
    now.origin+=Vector3(.0,.068,.033)*sin(PI*draw)
    mount(now)
    var greeting=k*.865
    a.hat_angle=-.171+.028*greeting
    a.reading=.721*(1.-k)
    a.smile_override=.277-.141*k
    a.tea_lean=.0
    a.reading=.097*(1.-low)
    a.tea_reach=.008*(1.-low)
    a.target=a.to_global(now.origin)
    a.tick(dt,.0)
    desk.brace(1.-smoothstep(.716,1.,k))
    var grip=now.basis*around(.276+.723*sin(PI*draw)-.144*draw)
    var wrist=now.origin+grip*PLACE
    var start=desk.seat*(Desk.PIN+page.contact()+Desk.PIANO)
    var reach=start.lerp(wrist,hold)+desk.seat.basis*Vector3(.009,.0,.034)*sin(PI*hold)
    var basis=(desk.seat.basis*desk.press).slerp(grip*pincher,hold)
    grip_hand(-1.,hold,.452*sin(PI*hold))
    var hinge=Desk.POLE.lerp(Vector3(-.561,1.141,-.122),hold*(1.-smoothstep(.0,.921,draw)))
    Hand.solve(a,-1.,reach,basis,hinge,1.)
    var hand=a.bone("HandR")
    max_gap=maxf(max_gap,hand.origin.distance_to(reach))
    if hold>.999:
        var true_at=hand*(pincher.inverse()*(-PLACE))
        max_tip=maxf(max_tip,now.origin.distance_to(true_at))
    return k

func raising(t,rise,impact,load1):
    var x=.0043*sin(2.77*t)
    var y=.0051*sin(2.691*t)
    var z=.0062*cos(2.182*t)
    var hold=Vector3(x,y,z)
    hold+=Vector3(-.004,-.039,.014)*impact
    hold+=Vector3(-.204,-.091,-.057)*load1
    var roll=.031*cos(t*4.131)+.053*load1
    return arm.wrist(hold,roll,rise,load1*.945)

func move_arm(dt,t,rise,impact=.0,load1=.0):
    a.hat_angle=-.146
    a.reading=.0
    a.target=started
    a.smile_override=.158+aglow
    a.tea_lean=.0
    a.reading=.042*load1
    a.tea_reach=.006*load1
    a.tick(dt,.0)
    var e=raising(t,rise,impact,load1)
    started=arm.look()
    return e

func landing(dt,t,rise,impact=.0,delivery=false):
    var e=move_arm(dt,t,rise,impact)
    if not delivery:
        var at=rest(t)
        mount(at)
        pinch(at.origin,at.basis)
    return e

func waiting(dt,t,delivery=false,look=.0):
    landing(dt,t,1.,.0,delivery)
    arm.settle()
    arm.sit(dt,t)
    if look>.0:
        bird.aim.x-=.856*look
        bird.aim.y+=.59*look
        bird.blink=maxf(bird.blink,.94*smoothstep(.52,1.,look))
        bird.peck=.25*look
        bird.pose(.0)
        bird.peck=.0

func draw(dt,t):
    # t=0 until the arm is fully raised. Then the pigeon rests beside
    # the wrist, allowing a pinch at its outer ankle. Reverse for Pu.
    var back=issued
    var u=clampf(TRAVEL-t if back else t,.0,TRAVEL)
    var reach=smoothstep(.0,.781,u)*(1.-smoothstep(1.472,TRAVEL,u))
    var travel=smoothstep(.16,TOUCH,u)
    var cover=smoothstep(1.131,CATCH,u)
    var retreat=smoothstep(TOUCH+.061,1.861,u)
    var opened=smoothstep(.29,.794,u)*(1.-cover)
    var visible=u<CATCH-.001
    var contact=1.-retreat
    var age=tune+t
    move_arm(dt,age,1.,.0,reach)
    arm.settle()
    arm.sit(dt,age)
    bird.aim.y+=.39*reach
    bird.aim.x+=.293*reach
    bird.tuck=.196*reach
    bird.pose(.0)
    var hinge=shelf.carrier()
    var dest=a.global_transform.affine_inverse()*hinge
    var home=rest(age)
    var slip=home.interpolate_with(dest,travel)
    var side=dest.basis.z.normalized()
    slip.origin+=side*(.056*sin(PI*travel))+Vector3(.0,-.049,.026)*sin(PI*travel)
    page.node.visible=visible
    shelf.closure(opened,not visible)
    mount(slip)
    if travel>=1. and visible:
        var hold=page.node.to_global(page.axis())
        max_load=maxf(max_load,hold.distance_to(hinge.origin))
    var hand=slip.origin+side*(.075*retreat)+Vector3(-.126,-.137,-.041)*retreat
    var support=slip.basis.orthonormalized().slerp(home.basis.orthonormalized(),retreat*.483)
    var grip=1.-smoothstep(1.385,TRAVEL,u)
    pinch(hand,support,grip,1.-contact,.132-.644*travel)
    started=arm.look().lerp(hinge.origin,.813*reach)
    return u

func stowed():
    issued=true
    page.node.hide()
    shelf.closure(.0,true)

func holding(dt,t,departing=false):
    var e=move_arm(dt,t,1.)
    if not departing:
        arm.settle()
        arm.sit(dt,t)
    return e

func release():
    if not a:return
    a.tea_lean=.0
    a.reading=.0
    a.tea_reach=.0
    a.hat_angle=.0
    a.target=Vector3.ZERO
    a.smile_override=.0
    a.talk=false
    a=null
