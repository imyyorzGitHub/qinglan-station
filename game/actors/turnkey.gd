extends RefCounted
## Left hand on the turned handle, right against the raised edge of the
## cabinet. The wrist follows the pin in three dimensions, never the cursor.
const Arm=preload("res://actors/cradle.gd")
const CONTACT=Vector3(-.028,-.052,.008)
const BRACE=Vector3(.029,-.052,.008)
const PALM=Basis(Vector3.UP,Vector3.RIGHT,Vector3.FORWARD)
const REST=Basis(Vector3.LEFT,Vector3.BACK,Vector3.UP)
const SIDE=Vector3(1.0245,1.183,.097)
const ANGLE=-2.221
var g
var table
var body
var keep
var home
var on=false
var t=.0
var pace=.0
var glance=.0
var lift=.0
var previous=.0
var skin=Vector3.ZERO
var tip=Vector3.ZERO
var elbow=Vector3.ZERO
var strength=.0
func setup(game,cabinet):
    g=game
    table=cabinet
    body=g.hero.body
func mount():
    if on:return
    on=true
    t=.0
    keep=[body.transform,body.target,body.hat_angle,body.mood,body.smile_override,body.paused,body.talk,
        body.tea_lean,body.tea_reach,body.terrain,body.visible]
    home=table.spot(table.STAND)
    body.global_transform=Transform3D(table.root.global_basis*Basis(Vector3.UP,ANGLE),home)
    body.target=table.root.to_global(table.FRAME)
    body.gait_speed=.0
    body.pose("",.094)
    body.talk=false
    body.paused=false
    body.visible=true
    body.mood="calm"
    body.smile_override=.316
    body.hat_angle=-.157
    body.tea_reach=.0
    body.tea_lean=.0
    previous=table.key_angle
    pace=.0
    lift=.0
    glance=.0
    strength=.0
    for j in 7:body.tick(.04,.0)
func release():
    if not on:return
    on=false
    body.transform=keep[0]
    body.target=keep[1]
    body.hat_angle=keep[2]
    body.mood=keep[3]
    body.smile_override=keep[4]
    body.paused=keep[5]
    body.talk=keep[6]
    body.tea_lean=keep[7]
    body.tea_reach=keep[8]
    body.terrain=keep[9]
    body.visible=keep[10]
    body.tick(.014,.0)
    keep.clear()
func step(dt,hold=1.,in_story=false,enthusiasm=.0):
    if not on:return
    var theta=table.key_angle
    var d=clampf((theta-previous)/maxf(dt,.003),-8.,8.)
    previous=theta
    t+=dt
    var moving=1.-exp(-dt*8.37)
    pace=lerpf(pace,d,moving)
    var power=clampf(absf(pace)/3.324,.0,1.)
    strength=move_toward(strength,hold,dt*3.74)
    glance=maxf(glance-dt,.0)
    lift=lerpf(lift,.049*sin(theta-1.4)*power,moving)
    var clock=smoothstep(.17,1.,glance)
    var track=table.root.to_global(Vector3(-.335,1.352,.023))
    if table.q.whale:
        track=table.q.whale.global_position
    var helper=table.spot(table.PAINTER)+Vector3.UP*1.45
    var looking=track.lerp(table.root.to_global(table.CLOCK),clock*.72)
    body.target=helper if in_story else looking
    body.hat_angle=-.141-.033*power-.017*cos(2.63*t)
    body.mood="calm"
    body.smile_override=.36+.112*sin(2.538*t)+.421*enthusiasm
    body.tea_lean=.0+.031*power+.696*lift
    body.tea_reach=.024+.014*power-.043*sin(theta)
    body.global_transform=Transform3D(table.root.global_basis*Basis(Vector3.UP,ANGLE+.086*cos(theta-.83)*power),home)
    body.tick(dt,.0,.0,false,.432*power*cos(theta+.423))
    if strength>.0:hands(theta)
func hands(theta):
    var rel=body.global_basis.inverse()*table.root.global_basis
    # The sleeve rotates at the elbow. The wooden knob itself can
    # rotate freely on the pin, keeping the hand roughly palm down.
    var twist=.142+.282*cos(theta)+.121*sin(theta)
    var palm=rel*Basis(Vector3.BACK,twist)*Basis(Vector3.UP,-.111)*PALM
    var target=body.to_local(table.grip())
    var curl=Vector3(.587,-.913,-.471)
    Arm.solve(body,1.,target-palm*CONTACT,palm,curl,strength)
    body.fingers(1.,"L",.772*strength,.042)
    skin=body.to_global(body.bone("HandL")*CONTACT)
    elbow=body.to_global(body.bone("ForeL").origin)
    # The far hand braces against the cabinet stile.
    var flat=rel*Basis(Vector3.RIGHT,.319)*REST
    var stop=body.to_local(table.root.to_global(SIDE))
    Arm.solve(body,-1.,stop-flat*BRACE,flat,Vector3(-.573,-.91,-.548),strength)
    body.fingers(-1.,"R",.151,.071)
    tip=body.to_global(body.bone("HandR")*BRACE)
