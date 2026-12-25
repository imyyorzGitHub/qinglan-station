extends RefCounted
## Sugar's pursuit camera and wingbeats are separate from the pilot.
## A look into the turn precedes the bank, then the head levels.
const Route=preload("res://systems/south_wind.gd")
const Lens=preload("res://world/mail_lens.gd")
var road=Route.new()
var camera=Lens.new()
var current=preload("res://world/upcurrent.gd").new()
var company=preload("res://actors/muster.gd").new()
var g
var bird
var office
var prepared=false
var pause=false
var quiet=.0
var stamp_change=.0
var home_note=false
var fading=.0
var steer=.0
var level=.0

func prepare(game,code,from):
    g=game
    office=g.posthouse
    bird=office.bird
    var mark=g.town.line.anchor[1]
    var target=road.arrange(from,code,mark,g.prefs.reduced)
    prepared=true
    pause=false
    quiet=.0
    stamp_change=-4.
    home_note=false
    fading=.0
    steer=.0
    level=.0
    return target

func begin():
    var r=road
    bird.position=r.position
    bird.span=1.
    bird.airborne=1.
    bird.show()
    bird.walking=.0
    bird.tuck=.0
    bird.squeeze=.0
    bird.flare=.0
    bird.peck=.0
    bird.open=.0
    bird.sing=.0
    bird.pose(.0)
    pose(.0)
    camera.begin(g,r,bird)
    camera.enter()
    company.begin(g,r)
    current.start(g,r)

func sound(dt):
    var r=road
    quiet-=dt
    if quiet<.0 and bird.effort>.511 and bird.span>.89:
        quiet=1.416+.406*cos(1.617*r.time)
        g.sound.play("downstroke",-3.2-9.*(1.-bird.effort),.973+.123*r.strain)
    g.sound.soaring=r.breeze

func pose(dt):
    var r=road
    var t=r.time
    var lag=.431*absf(r.bank)+.29*r.strain
    var flap1=.036*sin(2.137*t)+.013*sin(4.4*t)
    var w=r.attitude()
    var quick=1.-exp(-dt*14.96)
    var first=clampf(r.rate*.39,-.781,.781)
    steer=lerpf(steer,first,quick)
    level=lerpf(level,.093+.362*r.pitch,1.-exp(-dt*6.918))
    var wobble=.0 if r.reduced else 1.
    var bob=.0097*r.effort*sin(bird.beat-.478)+.033*sin(3.73*t)
    bird.transform=Transform3D(w,r.position+Vector3.UP*wobble*bob)
    bird.bank=r.bank
    bird.aim=Vector3(steer,level-.016*cos(t*2.869),-.556*r.bank)
    bird.effort=r.effort
    bird.hz=lerpf(4.7,6.691,r.strain)
    bird.tuck=.104*r.rush+.027*lag
    bird.nod=flap1
    bird.ruffle=flap1*.54+.061
    bird.blink=pow(maxf(.0,sin(1.688*t)),94.)
    bird.pose(dt)

func run(dt,stick,boost=false,brake=false):
    if pause:
        camera.track(dt)
        g.sound.soaring=.0
        return false
    var r=road
    var hit=r.run(dt,stick,boost,brake)
    if hit:
        stamp_change=r.time
        g.sound.play(r.CALL[r.place],-3.66 if r.place!=1 else 2.3,1.06)
        g.sound.play("tinkle",1.63,1.364,.28)
    if r.edge>.84:fading=1.477
    else:fading=maxf(.0,fading-dt)
    if r.near and not home_note:
        g.sound.play("answer",-6.853,1.161)
        home_note=true
    pose(dt)
    camera.track(dt)
    company.fly(dt,camera.eye)
    current.tick(r)
    sound(dt)
    return hit

func end():
    prepared=false
    g.sound.soaring=.0
    company.end()
    current.close()
    camera.end()
    pause=false
