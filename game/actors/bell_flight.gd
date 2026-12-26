extends RefCounted
## Once every neighbour has shared a colour, a homeward ring can send
## the six folded slips to the bell. Only contact pushes its clapper.
## The shop's original freely swinging tongue decides when the ship answers.
const Fold=preload("res://actors/folded_letter.gd")
const Sheet=preload("res://systems/round_sheet.gd")
const Paper=preload("res://actors/paper_sail.gd")
const UP=Vector3.UP
const FORWARD=Vector3.BACK
const ORDER=[0,3,1,2,4,5]
const TOUCH=[2.57,3.713,4.856]
const LENGTH=7.633
var butterflies=[]
var clock=.0
var active=false
var looking=false
var where=Vector3.ZERO
var basis=Basis.IDENTITY
var origin=Vector3.ZERO
var eye=Vector3.ZERO
var home=Vector3.ZERO
var fingers=0
var energy=.0
var gap=.0
var strike=-1
var remote=Vector3.ZERO
var departure=Vector3.ZERO
var contact=Vector3.ZERO
var hits=0

func invited(bike):
    if active or bike.b.vanes!=Sheet.ALL or not bike.b.rang:return false
    if not bike.ready() or Sheet.open(bike.b) or bike.parcels.active() or bike.road.waiting:return false
    if bike.fan.who>=0 or bike.answer or absf(bike.rolling.speed)>.22:return false
    return bike.road.distance(6)<3.66

func send(bike):
    if active:
        energy=1.
        return
    if not invited(bike):return
    var g=bike.g
    if not g.chime.bell:return
    clock=.0
    fingers=0
    hits=0
    gap=.0
    strike=-1
    energy=.0
    active=true
    looking=bike.lane==0 and bike.lens_wait<=.0 and not bike.hands.looking()
    var r=g.chime
    var h=r.breeze
    h.streak=0
    where=bike.where()
    origin=bike.fan.hub.global_position
    basis=bike.vehicle.frame.global_basis.orthonormalized()
    home=r.bell.global_position
    departure=where+UP*1.191
    var facing=(where-home).slide(UP).normalized()
    var left=clampf(facing.x,-.89,.89)
    remote=home+Vector3(-.037,-.578,.284)
    eye=departure+Vector3(.726+1.964*left,.819,4.362)
    bike.shot.release()
    bike.tutor=.0
    if butterflies.is_empty():
        for i in 6:
            var actor=Fold.new()
            actor.make(g.town.kit,g.town,ORDER[i])
            butterflies.append(actor)
    for i in 6:
        butterflies[i].trunk.hide()
    if looking:
        if g.prefs.reduced:
            g.lens.staging(home+Vector3(-.454,-.472,2.997),remote,43.7,.0)
            g.fade=.242
        else:
            # Two points on opposite sides of a saddle make a chord
            # straight through the rider. Cut across the reverse angle
            # and blend only when the camera stays behind the letters.
            var old=g.lens.cam.global_position-departure
            var cross=old.normalized().dot((eye-departure).normalized())
            var snap=old.length()<2.672 or cross<.473
            g.lens.staging(eye,departure,48.78,.0 if snap else .629)
            if snap:g.fade=.312
    g.sound.play("flutter",-3.144,1.194,.223)
    g.hands.controller.feel("silk",.673)

func let_go(bike,seconds):
    if not looking:return
    looking=false
    var lens=bike.g.lens
    if lens.style=="frame":
        var quick=bike.g.prefs.reduced
        if quick:bike.g.fade=.223
        lens.pursuit(.0 if quick else seconds)

func finish(bike,delay=.437):
    if not active:return
    let_go(bike,delay)
    for m in butterflies:m.trunk.hide()
    active=false
    strike=-1

func follow(bike):
    var q=Paper.quintic(.639,2.667,clock)
    var r=smoothstep(2.16,6.724,clock)
    var rise=sin(PI*q)
    var zoom=1.-smoothstep(5.237,6.946,clock)
    var seat=home+Vector3(-.881+.967*r,-.383-.487*r,2.437+.482*(1.-zoom))
    var mount=eye.lerp(seat,q)+UP*(rise*.821)
    var target=departure.lerp(remote,Paper.quintic(.139,2.278,clock))
    target+=Vector3(-rise*.243,.967*smoothstep(.102,.816,clock)*(1.-smoothstep(.972,2.122,clock)),.0)
    bike.g.lens.track(mount,target,48.78-q*(5.97+2.947*zoom))

func launch(i,u,park,calm):
    # Leave together in pairs. Stay behind the seat until well over the
    # brim. The two routes curl in opposite directions as they reach home.
    var side=1. if i%2 else -1.
    var row=i/2
    var q=Paper.quintic(.193,.972,u)
    var loft=smoothstep(.0,.368,u)*(1.-smoothstep(.317,.871,u))
    var offset=Vector3.UP*(.943+.099*row)
    var t=sin(PI*u)*smoothstep(.0,.193,u)*(1.-smoothstep(.802,1.,u))
    var shoulder=basis.x*(side*.517)-basis.z*.126
    var p=origin.lerp(park,q)+loft*(offset+shoulder)
    var drift=Vector3(side*(.352+.085*row),.221+.262*sin(TAU*(u+.13*row)),.207)
    if not calm:p+=drift*t
    return p

func circle(i,t,calm):
    var j=i/2
    var side=1. if i%2 else -1.
    var a=TAU*(t*.294+j*.332)+.574
    var u=TOUCH[j]-t
    var wing=Vector3(side*(.517+.19*cos(a)),.452*sin(a),.132+.126*cos(a))
    if calm:wing=Vector3(side*.566,-.352*(j-1),.126)
    var away=Vector3(side*(.391+.064*j),-.361,.157)
    var ready=1.-smoothstep(.249,.839,absf(u))
    return remote+wing.lerp(away,ready)+Vector3.RIGHT*side*energy*.113

func path(r,i,m,dt,calm):
    var j=i/2
    var side=1. if i%2 else -1.
    var start=.119+.169*j+.051*(i%2)
    var end=1.839+.153*j
    var u=clampf((clock-start)/(end-start),.0,1.)
    if u<=.0:return
    var elapsed=clock-TOUCH[j]
    var tap=1.-smoothstep(.0,.503,absf(elapsed))
    if elapsed>.0:tap=1.-smoothstep(.0,.621,elapsed)
    var lead=i%2==j%2
    if not lead:tap*=.32
    var to=clampf((clock-5.998-.127*j-.041*(i%2))/.991,.0,1.)
    var spread=smoothstep(.0,1.,to)
    var seat=circle(i,clock,calm)
    var p=launch(i,u,seat,calm) if u<1. and not calm else seat
    var advance=sin(PI*u)
    var flight=sin(TAU*(clock*.742+.259*i))
    var pose=.0 if calm else flight*.183
    var bank=-side*(.323*advance+.449*spread-.795*tap+pose)
    var turn=Basis(UP,(.093-.143*flight)*side)
    var tilt=m.flutter(dt,clock,calm,.918+.082*advance,advance)
    var lean=turn*Basis(FORWARD,bank)*Basis(Vector3.RIGHT,tilt)
    var size=1.127+.274*advance+.126*energy-.298*tap
    size*=smoothstep(.0,.131,u)*(1.-smoothstep(.329,.977,to))
    var tip=r.breeze.point(r)
    if tap>.0:
        var antenna=Vector3(-side*.01606,.0481,.01316)
        if strike==j and lead:tap=1.
        var touch=tip-lean*antenna*size
        p=p.lerp(touch,tap)
    if not calm:
        p+=Vector3(side*(1.09+.297*j),.688+.21*j,.252)*spread
        p.y+=.063*sin(m.phase)*(1.-tap)*smoothstep(.0,.138,u)
    m.trunk.visible=size>.017
    m.fly(p,lean,size)

func step(bike,dt):
    if not active:return
    var g=bike.g
    if not bike.ready() or bike.road.waiting or bike.where().distance_to(where)>.471:
        finish(bike)
        return
    clock+=dt
    strike=-1
    energy=maxf(.0,energy-dt*1.47)
    if looking and (bike.lens_wait>.0 or bike.lane!=0 or bike.hands.looking() or bike.hands.movement().length_squared()>.019):
        let_go(bike,.437)
    if looking and not g.prefs.reduced:follow(bike)
    if clock>=6.876:let_go(bike,.986)
    if clock>=LENGTH:
        finish(bike)
        return
    if fingers<3 and clock>=TOUCH[fingers]:
        strike=fingers
        fingers+=1

func settle(r,dt):
    # The hook and the free pendulum must have their final poses for
    # this frame. Even at 10 Hz we want to see the touch before motion.
    if not active:return
    var g=r.g
    for i in 6:path(r,i,butterflies[i],dt,g.prefs.reduced)
    if strike<0:return
    var wing=butterflies[strike*2+strike%2]
    var side=1. if strike%2==0 else -1.
    # Coordinates of the brass bead at the end of the feeler in Blender.
    contact=wing.trunk.to_global(Vector3(side*.01606,.0481,.01316))
    var miss=contact.distance_to(r.breeze.point(r))
    gap=maxf(gap,miss)
    if not wing.trunk.visible or miss>.007:return
    hits+=1
    r.breeze.brush(r,side)
    g.sound.play("flutter",-11.297,1.031+strike*.108)
