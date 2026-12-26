extends RefCounted
## One physical rolling pin and two hands. Doing the next thing early
## always settles this animation before the next pointer hit test.
const Arm=preload("res://actors/cradle.gd")
const REST=Vector3(.0,.923,-.413)
const MAT=Vector3(.0,.894,-.406)
const DELAY=.354
const LENGTH=.589
var pin
var board
var dough
var local=false
var origin=Vector3.ZERO
var in_hand:Basis
var target=Vector3.ZERO
var clock=.0
var age=2.
var factor=.0
var spirit=.0
var look_time=.0
var force=.0
func setup(table,kit):
    board=table
    pin=kit.make("Rolling",board,REST,.0,.851)
func start(obj,from:Vector3,to:Vector3,provisional=false,held=null):
    settle()
    dough=obj
    local=provisional
    origin=from
    target=to
    age=.0
    look_time=.816
    obj.global_position=from
    obj.scale=Vector3.ONE*1.057
    if held!=null:obj.global_transform=held
    in_hand=obj.basis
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
    force=.0
func position_on_board(t):
    var middle=board.to_global(MAT)
    var arriving=smoothstep(.0,.156,t)
    var leaving=smoothstep(.41,LENGTH,t)
    var lift=sin(PI*arriving)*.168+sin(PI*leaving)*.132
    return origin.lerp(middle,arriving).lerp(target,leaving)+Vector3.UP*lift
func catch_dough(camera,p):
    if not local or not is_instance_valid(dough):return false
    # The hand can aim just before a frame is presented. Remember the
    # part of this particular arc that the player could still be seeing.
    var radius=clampf(camera.get_viewport().get_visible_rect().size.y*.065,36.,58.)
    for back in 6:
        var world=position_on_board(maxf(.0,age-.031*back))
        var point=camera.unproject_position(world+Vector3.UP*.045)
        if point.distance_squared_to(p)<radius*radius:return true
    return false
func bake(dt):
    if not is_instance_valid(dough): return
    age+=dt
    if age>=LENGTH:
        settle()
        return
    var in_t=smoothstep(.0,.156,age)
    var out_t=smoothstep(.41,LENGTH,age)
    var flatten=smoothstep(.193,.367,age)*(1.-out_t)
    dough.global_position=position_on_board(age)
    var scale=lerpf(1.061,1.14,out_t) if local else (1.-smoothstep(.45,LENGTH,age))
    dough.scale=Vector3(1.+.251*flatten,1.-.529*flatten,1.+.257*flatten)*maxf(scale,.003)
    dough.rotation.y=lerpf(.04,.221,in_t)-.42*out_t
    if in_t<1.:
        var next=dough.basis
        var turn=in_hand.orthonormalized().slerp(next.orthonormalized(),in_t)
        dough.basis=turn.scaled_local(in_hand.get_scale().lerp(next.get_scale(),in_t))
func forearm(body,side,release_lift=.0):
    var at=body.to_local(pin.to_global(Vector3(.251*side,.0,.0)))
    var up=Arm.RIGHT if side>0. else Arm.LEFT
    var palm=Basis(Vector3.RIGHT,.031)*Basis(Vector3.UP,side*.07)*up
    var pad=Vector3(-.022*side,-.051,.009)
    var wrist=at+Vector3.UP*(.013+release_lift)-palm*pad
    var weight=smoothstep(.0,1.,factor)
    Arm.solve(body,side,wrist,palm,Vector3(side,.087,-.493),weight)
    var which=0 if side>0. else 1
    body.fingers(side,"L" if side>0. else "R",lerpf(body.grip[which],.82+.083*force,weight),.026-.016*weight)
func step(dt,h,tracking):
    var body=h.body
    clock+=dt
    factor=minf(1.,factor+dt*3.41)
    look_time=maxf(.0,look_time-dt)
    bake(dt)
    var roll=smoothstep(.141,.393,age)
    var use_pin=smoothstep(.0,.146,age)*(1.-smoothstep(.406,.639,age))
    var push=use_pin*(roll*2.-1.)
    var speed=1.-exp(-dt*30.)
    var dz=.066*push+.005*sin(clock*1.79)
    var along=lerpf(pin.position.z,REST.z+dz,speed)
    force=smoothstep(.103,.211,age)*(1.-smoothstep(.402,.492,age))
    var height=REST.y
    if is_instance_valid(dough):
        # A roller tangent to the flattened dough. Sample the profile and
        # the round barrel together, so the edges pass under it smoothly.
        var thickness=.0
        var rz=.085*dough.scale.z
        var ry=.05*dough.scale.y
        for i in range(-5,6):
            var t=.191*i
            var z=along+t*.0349
            var ratio=clampf((z-MAT.z)/maxf(rz,.012),-1.,1.)
            var surf=.037*dough.scale.y+ry*sqrt(1.-ratio*ratio)
            thickness=maxf(thickness,surf+.0349*sqrt(1.-t*t))
        height=lerpf(height,MAT.y+thickness-.0027,force)
        height+=.095*smoothstep(.008,.081,age)*(1.-smoothstep(.093,.211,age))
    var ex=1. if age>.16 and age<.404 else speed
    pin.position=Vector3(.004*sin(clock*2.58),lerpf(pin.position.y,height,ex),along)
    pin.rotation.x=(along-REST.z)/.0349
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
