extends RefCounted
## The bamboo body and the rotating barrel are two separate pieces.
## The left hand supports the axle while the right winds, then swings
## freely again when the girl breaks into a run.
const Arm=preload("res://actors/cradle.gd")
const Gear=preload("res://systems/downwind.gd")
const GUIDE=Vector3(.0,.0987,.0518)
const LEFT=Vector3(.117,.0,.0)
const RIGHT=Vector3(-.109,.0441,.0)
const HOLDERS=[Basis(Vector3.DOWN,Vector3.FORWARD,Vector3.RIGHT),
    Basis(Vector3.UP,Vector3.FORWARD,Vector3.LEFT)]
var stock:Node3D
var wheel:Node3D
var who
var gear
var turns=.0
var grasp=1.
var lean=.0
var height=.0
var lead=.0
var driving=.0
var tension=.0
var free=false
var count=0
var max_gap=.0
var gap=.0
var planned=Transform3D.IDENTITY

func build(g,body,kite):
    who=body
    gear=kite.flight
    stock=g.town.kit.make("Carpstock",body)
    wheel=g.town.kit.make("Carpwheel",stock)
    stock.hide()
func take():
    stock.show()
    max_gap=.0
    count=0
    turns=.0
    gap=.0
    grasp=1.
    lean=.0
    lead=.0
    height=.0
    driving=.0
    tension=.0
    free=false
    plan(.0)
func leave():
    stock.hide()
func pin():
    return stock.to_global(GUIDE)
func plan(dt,raise_by=.0):
    # Start with the two moving shoulders, not the root of the actor.
    # The housing follows breath, the recoil of the line and every step.
    var left=who.bone("ArmL").origin
    var right=who.bone("ArmR").origin
    var chest=who.bone("Chest").basis.orthonormalized()
    var middle=(left+right)*.5
    var flow=gear.knot-who.global_position
    var relative=(who.global_basis.orthonormalized().inverse()*flow).normalized()
    var speed=smoothstep(.631,4.636,who.gait_speed)
    var held=smoothstep(.13,.737,absf(gear.pace))
    var aiming=.0 if free else 1.-speed*(1.-held)*(1.-who.airborne*.34)
    var k=1.-exp(-dt*9.71)
    grasp=move_toward(grasp,aiming,dt*(5.974 if aiming>.5 else 2.982))
    driving=lerpf(driving,held,k)
    tension=lerpf(tension,smoothstep(2.,42.,gear.pull),k)
    lead=lerpf(lead,relative.x,1.-exp(-dt*6.))
    lean=lerpf(lean,speed,k)
    height=lerpf(height,raise_by,k)
    var carry=.5+.49*sin(who.clock*2.317+.46)
    var up=.111*height+.041*tension-.013*driving+.022*carry
    up+=.051*who.airborne+.021*lean*sin(TAU*2.*who.phase-.7)
    var loose=1.-smoothstep(.0,.966,grasp)
    var angle=.229*lead-.209*loose+.096*lean*sin(TAU*who.phase)
    var tilt=.167+.131*tension+.061*carry+.038*driving*cos(turns)
    var root=Vector3(.018+.081*lead+.083*loose,-.063+up,.32+.014*tension-.04*height)
    var axis=chest*Basis(Vector3.UP,angle)*Basis(Vector3.BACK,-.094*lead+.164*loose)*Basis(Vector3.RIGHT,tilt)
    planned=Transform3D(axis,middle+chest*root)
    stock.transform=planned
    return pin()

func hands(force=1.):
    turns=gear.spindle
    wheel.rotation.x=turns
    gap=.0
    for i in 2:
        var side=-1. if i==0 else 1.
        var name="R" if i==0 else "L"
        var amount=force if i==1 else smoothstep(.0,.912,grasp)*force
        if amount<.0001:continue
        var handle=wheel.transform*RIGHT if i==0 else LEFT
        var pad=Vector3(-side*(.0252 if i==0 else .0272),-.051,.009)
        var point=stock.transform*handle
        var twist=(-.317-.162*sin(turns-.26)) if i==0 else -.226
        var palm=stock.basis*Basis(Vector3.RIGHT,twist)*HOLDERS[i]
        var down=Vector3(side*.623,-.974,-.657)
        var pole=down+Vector3(.361*lead,.164*lean,.0)
        Arm.solve(who,side,point-palm*pad,palm,pole,amount)
        who.fingers(side,name,(.938 if i==1 else .976)*amount,.051)
        if amount>.9999:
            var error=who.to_global(who.bone("Hand"+name)*pad).distance_to(stock.to_global(handle))
            gap=maxf(gap,error)
            count+=1
    max_gap=maxf(max_gap,gap)
