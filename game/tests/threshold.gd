extends "res://tests/passage.gd"
## When the stairs are reached by walking, the transition can begin
## inside a simulation tick rather than inside an input event.
func run():
    flags=OS.get_cmdline_user_args()
    prefix="threshold"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):dt=1./float(opt.substr(4))
    await boot()
    var loft=g.loft
    var p=g.crowd.people.lan
    var home=g.quest.point("home")
    h.warp(g.land.at(home.x+1.53,home.z+5.62))
    p.actor.position=g.land.at(2.81,27.51)
    p.step=0
    p.travel(g.land,g.nav,Vector2(2.84,35.27),1.36)
    check(p.pacing(),"still in town")
    check(g.quest.seek("home",true),"go home")
    for j in ceili(9./dt):
        step(dt)
        if loft.active:break
    check(loft.active,"attic")
    await photo("arrival")
    for j in 4:
        check(loft.mother.position.is_equal_approx(Vector3(-1.347,.012,-1.194)),"mother "+str(loft.mother.position))
        check(loft.mother.terrain==null,"indoor feet")
        check(loft.mother.visible and loft.mother.get_child(0).visible,"mother in view")
        step(.679)
    await photo("room")
    var down=loft.mom_before.origin
    loft.leave(true)
    check(loft.mother.position.distance_to(down)<.061,"return to street")
    check(loft.mother.terrain==g.nav,"street")
    print("threshold ",checks," checks ",failures," failures")
    quit(1 if failures else 0)
