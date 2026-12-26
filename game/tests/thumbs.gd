extends "res://tests/lifter.gd"
## Isolated wrist, pad and wood clearances for both sides of the baking sheet.
const GameActor=preload("res://actors/performer.gd")
const Traveler=preload("res://actors/traveler.gd")
const Galley=preload("res://systems/kitchen.gd")
func exercise(hz,phase):
    step=1./hz
    previous.clear()
    x.clock=phase
    x.position=Vector3(.0,.0,-.802)
    x.hold=1.
    x.at_pin=.111
    for j in 19:x.tick(step,.0)
    last=x.position
    speed=.0
    var n=ceili(rim.TAKE*hz)
    for j in n+1:
        var u=float(j)/n
        rim.t=u*rim.TAKE
        rim.lean(x,u)
        var old=x.position
        x.position.z=-.802-.149*smoothstep(.656,.992,u)
        x.hat_angle=-.336*(1.-smoothstep(.491,1.,u))
        x.backwards=true
        x.tick(step,x.position.distance_to(old)/step)
        x.backwards=false
        rim.lift(g,u)
        observe("lift"+str(hz),true)
    print("rate ",hz," clock ",phase," hands ",touches," gap %.3f pin %.2f fore %.2f fingers %.2f bottom %.2f wrist %.2f speed %.2f"%[arm_error*1000.,roller*1000.,inner*1000.,palm_clear*1000.,tips*1000.,wrist,fastest])
func run():
    flags=OS.get_cmdline_user_args()
    k=Galley.new()
    g={"galley":k,"hero":Traveler.new(),"mode":"isolated","elapsed":.0}
    f={"number":0}
    k.hero=g.hero
    x=GameActor.new()
    k.hero.body=x
    root.add_child(x)
    x.dress(Traveler.GIRL)
    x.target=Vector3(.0,1.146,.32)
    var item=Node3D.new()
    item.set_meta("model","Pan")
    item.scale=Vector3.ONE*k.PAN_SIZE
    x.carry_object(item)
    k.table_target=Vector3.UP*.909
    k.rolling.board=Node3D.new()
    k.rolling.pin=Node3D.new()
    root.add_child(k.rolling.board)
    k.rolling.board.add_child(k.rolling.pin)
    k.rolling.pin.position=k.rolling.REST
    k.rolling.pin.scale=Vector3.ONE*.851
    rim=k.rim
    if "sweep" in flags:
        for hz in [10,12,15,24,30,45,60,90,120]:
            for phase in [1.13,2.47,17.1,38.51,129.711]:exercise(hz,phase)
    else:exercise(36,1.7)
    print("motion ",worst)
    check_hands()
    print("HANDS ",calls," checks ",bad," failures")
    k.rolling.board.free()
    x.free()
    quit(1 if bad else 0)
