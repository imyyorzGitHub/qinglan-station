extends "res://tests/porch.gd"
## Check both children: pose solver, offset grasp and eye lines.
const Bird=preload("res://actors/sugar.gd")
const Arm=preload("res://actors/falconer.gd")
var bird
var arm
var origin
var actor
func hold(t,reach=.0):
    actor.target=arm.look()
    actor.tick(.033,.0)
    arm.rock(t,.56*cos(t*3.46),1.,reach)
    arm.settle()
    arm.sit(.033,t)
func view(tag,offset,target=Vector3(.183,1.194,.164),zoom=34.):
    var frame=actor.basis.orthonormalized()
    await shot(actor.name+tag,frame*offset,actor.to_global(target)-p.stage,zoom)
func guest(tag):
    actor=g.crowd.where(tag)
    actor.position=origin
    actor.rotation.y=.479
    actor.carry_object()
    actor.target=actor.to_global(Arm.HOME+Arm.HEAD)
    actor.hat_angle=-.156
    arm.setup(actor,bird)
    arm.rock(.0)
    for j in 31:hold(j*.033)
    print(actor.name," gap ",arm.max_gap," palm ",arm.pad_gap," shoulder ",actor.bone("ArmL").origin," hand ",actor.bone("HandL").origin)
    await view("front",Vector3(.192,.02,1.316))
    await view("three",Vector3(-.371,.033,1.343))
    await view("jacket",Vector3(-.371,.066,.832),Vector3(.0,.895,.035),37.2)
    await view("bag",Vector3(-.711,.161,-.156),Vector3(-.16,.752,.067),42.)
    await view("hat",Vector3(-.096,.321,.691),Vector3(.0,1.502,.086),33.)
    await view("tall",Vector3(-.237,.021,2.813),Vector3(.051,.857,.1),37.7)
    await view("side",Vector3(-.583,.071,.921))
    await view("bird",Vector3(.08,.026,.462),Vector3(.338,1.214,.324),39.)
    await view("contact",Vector3(.021,.003,.189),Vector3(.355,1.109,.338),28.)
    await view("above",Vector3(.121,.647,.213),Vector3(.249,1.138,.247),42.)
    for j in 54:hold(1.+j*.033,smoothstep(1.,44.,j))
    await view("close",Vector3(.306,.083,.793))
    await view("palm",Vector3(.529,.034,.414),Vector3(.242,1.123,.274),27.)
    await view("smile",Vector3(-.122,-.002,.829))
    print(actor.name," all ",arm.max_gap," pad ",arm.pad_gap)
    check(arm.max_gap<.0007 and arm.pad_gap<.0007,"reach")
    if "run" in flags:
        bird.hide()
        actor.hat_angle=.0
        actor.target=actor.to_global(Vector3(.0,1.39,9.))
        for i in 43:
            actor.tick(.033,3.846)
            if i in [20,24,28,32,36,40]:
                await view("run"+str(i),Vector3(.82*sin(i*.857),.0,2.751),Vector3(.0,.913,.0),38.)
        bird.show()
    actor.hide()
func run():
    flags=OS.get_cmdline_user_args()
    prefix="perch"
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    f.skip()
    g.advance(.04)
    g.ui.hide()
    g.fade=.0
    g.lens.cam.near=.021
    origin=g.land.at(-4.13,2.67)
    p.stage=origin
    bird=Bird.new()
    g.town.add_child(bird)
    bird.hatch(g)
    arm=Arm.new()
    if "only" not in flags:await guest("man")
    await guest("pu")
    print("Contacts ",calls," checks ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(1 if bad else 0)
