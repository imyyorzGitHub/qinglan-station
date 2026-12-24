extends RefCounted
## One physical rolling pin and two hands. Doing the next thing early
## always settles this animation before the next pointer hit test.
const Arm=preload("res://actors/cradle.gd")
const REST=Vector3(.0,.923,-.413)
const MAT=Vector3(.0,.892,-.383)
const DELAY=.354
const LENGTH=.589
var pin
var board
var dough
var local=false
var origin=Vector3.ZERO
var target=Vector3.ZERO
var clock=.0
var age=2.
var factor=.0
var spirit=.0
var look_time=.0
func setup(table,kit):
    board=table
    pin=kit.make("Rolling",board,REST,.0,.851)
func start(obj,from:Vector3,to:Vector3,provisional=false):
    settle()
    dough=obj
    local=provisional
    origin=from
    target=to
    age=.0
    look_time=.816
    obj.global_position=from
    obj.scale=Vector3.ONE*1.057
func settle():
    if is_instance_valid(dough):
        if local:
            dough.scale=Vector3.ONE*1.14
            dough.global_position=target
        else:
            dough.free()
    dough=null
    local=false
    age=2.
func leave(body):
    settle()
    body.at_pin=.0
    pin.position=REST
    pin.rotation=Vector3.ZERO
    factor=.0
    look_time=.0
    spirit=.0
func bake(dt):
    if not is_instance_valid(dough): return
    age+=dt
    if age>=LENGTH:
        settle()
        return
    var middle=board.to_global(MAT)
    var in_t=smoothstep(.0,.156,age)
    var out_t=smoothstep(.41,LENGTH,age)
    var flatten=smoothstep(.193,.367,age)*(1.-out_t)
    var lift=sin(PI*in_t)*.168+sin(PI*out_t)*.132
    dough.global_position=origin.lerp(middle,in_t).lerp(target,out_t)+Vector3.UP*lift
    var scale=lerpf(1.061,1.14,out_t) if local else (1.-smoothstep(.45,LENGTH,age))
    dough.scale=Vector3(1.+.251*flatten,1.-.529*flatten,1.+.257*flatten)*maxf(scale,.003)
    dough.rotation.y=lerpf(.04,.221,in_t)-.42*out_t
func forearm(body,side):
    var at=body.to_local(pin.to_global(Vector3(.251*side,.0,.0)))
    var up=Arm.RIGHT if side>0. else Arm.LEFT
    var palm=Basis(Vector3.RIGHT,-.332)*Basis(Vector3.UP,side*.162)*up
    var pad=Vector3(-.022*side,-.051,.009)
    var wrist=at+Vector3.UP*.013-palm*pad
    Arm.solve(body,side,wrist,palm,Vector3(.972*side,-.74,-.64),smoothstep(.0,1.,factor))
func step(dt,h,tracking):
    var body=h.body
    clock+=dt
    factor=minf(1.,factor+dt*3.41)
    look_time=maxf(.0,look_time-dt)
    bake(dt)
    var roll=smoothstep(.127,.389,age)
    var up=smoothstep(.008,.153,age)*(1.-smoothstep(.166,.378,age))
    var use_pin=smoothstep(.0,.149,age)*(1.-smoothstep(.406,.636,age))
    var push=use_pin*(roll*2.-1.)
    var lift=.076*up+.039*use_pin
    # The barrel rolls on the table, the handles stay in the palms.
    var delta=Vector3(.004*sin(clock*2.58),lift,.086*push+.006*sin(clock*1.79))
    var speed=1.-exp(-dt*33.)
    pin.position=pin.position.lerp(REST+delta,speed)
    pin.rotation.x=(pin.position.z-REST.z)/.035
    var work=.114+.10*use_pin+.347*maxf(.0,push)
    spirit=lerpf(spirit,work,1.-exp(-dt*12.))
    body.at_pin=factor*spirit
    if not tracking:
        var watch=clampf(look_time*2.8,.0,1.)
        var aim=board.to_global(Vector3(.062*cos(clock*1.74),1.229+.094*sin(clock*1.6),.72))
        if watch>.0:
            aim=aim.lerp(board.to_global(Vector3(.0,1.079,.025)),watch)
        h.focus=aim
    forearm(body,1.)
    forearm(body,-1.)
