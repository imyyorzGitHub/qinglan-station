extends "res://tests/passage.gd"
const Gull=preload("res://actors/buoy.gd")
var bird
func take(title,view,at=Vector3(.0,.176,.0),fov=35.):
    g.lens.staging(bird.position+view,bird.position+at,fov,.0)
    g.lens.tick(.01)
    bird.pose(.0)
    check(bird.joint("Brow").origin.is_finite(),"head")
    await photo(title)
func run():
    flags=OS.get_cmdline_user_args()
    prefix="buoy"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
    await boot()
    bird=Gull.new()
    g.town.add_child(bird)
    bird.hatch(g)
    g.ui.visible=false
    g.land.daylight(.51)
    g.town.kit.distance_models(Vector3(4.,2.,28.),2)
    bird.position=g.land.at(3.67,30.642)
    await take("side",Vector3(.785,.35,.249))
    await take("front",Vector3(-.14,.31,.735))
    bird.laugh=.976
    bird.gazing=Vector2(-.511,-.061)
    await take("talk",Vector3(-.597,.43,.347),Vector3(.0,.215,.01))
    bird.laugh=.0
    bird.blink=1.
    await take("back",Vector3(.518,.42,-.612))
    await take("sleep",Vector3(.427,.32,.327),Vector3(.0,.255,.092))
    bird.blink=.0
    bird.gazing=Vector2(.221,.03)
    bird.spread=.376
    bird.crouch=.85
    await take("fan",Vector3(.647,.537,.956))
    bird.position.y+=1.244
    bird.crouch=.0
    bird.spread=1.
    bird.air=1.
    bird.effort=.0
    await take("soar",Vector3(.664,.619,1.237))
    await take("up",Vector3(.217,1.557,-.753))
    bird.wind=.671
    bird.turn=.576
    await take("turn",Vector3(-.222,.353,-1.337))
    bird.brace=.969
    bird.turn=-.137
    bird.wind=.1
    bird.effort=.687
    bird.wave=1.37
    await take("brake",Vector3(-.713,.251,1.464),Vector3(.0,.34,.0))
    bird.brace=.03
    bird.wave=-1.31
    await take("down",Vector3(.594,.016,1.313))
    print(checks," checks ",failures," failures")
    quit(1 if failures else 0)
