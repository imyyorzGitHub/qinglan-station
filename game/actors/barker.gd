extends RefCounted
## Gu is the same neighbour who buys bread and feeds the ducks.
## He stands next to his picture box only for the duration of the show.
var guest
var actor
var archive={}
var held=false
var busy=false
var home
var table
var body
var time=.0
var speech=.0
var tilt=.0
var turn=.0
const RESTORE=["transform","target","terrain","paused","talk","smile_override","mood","seated",
    "sit_blend","gait_speed","desired_load","hold","sharing","gesture","gest_time","gest_span","visible"]
func mount(g,v):
    table=v
    body=g.hero.body
    guest=g.crowd.people.gu
    busy=guest.strolling
    guest.strolling=true
    actor=guest.actor
    for slot in RESTORE:archive[slot]=actor.get(slot)
    held=is_instance_valid(actor.carry) and actor.carry.visible
    if held:actor.carry.hide()
    actor.terrain=g.nav
    actor.paused=false
    actor.visible=true
    actor.talk=false
    actor.seated=false
    actor.sit_blend=.0
    actor.desired_load=false
    actor.hold=.0
    actor.gait_speed=.0
    actor.sharing=.0
    actor.smile_override=.323
    actor.mood="calm"
    home=table.spot(Vector3(-1.522,.0,.568))
    actor.position=home
    turn=.843
    actor.rotation.y=table.root.rotation.y+turn
    actor.target=body.position+Vector3.UP*1.316
    actor.pose("wave",1.481)
    speech=3.16
    tilt=.0
    time=.0
    for j in 6:actor.tick(.034,.0)
func release():
    if not guest:return
    guest.strolling=busy
    for key in archive:actor.set(key,archive[key])
    if held and is_instance_valid(actor.carry):actor.carry.show()
    archive.clear()
    actor=null
    body=null
    guest=null
    table=null
func reaction(gesture="listen",length=1.319):
    if not guest:return
    actor.pose(gesture,length)
    speech=length+.583
    tilt=.911
func tick(dt,host,shown):
    if not guest:return
    time+=dt
    speech=maxf(.0,speech-dt)
    tilt=maxf(.0,tilt-dt)
    actor.visible=shown
    if not shown:return
    actor.talk=host and speech>.04
    var p=body.position+Vector3.UP*1.265
    var screen=table.root.to_global(Vector3(-.23,1.261,.06))
    actor.target=p if host or tilt>.3 or sin(.58*time)>.32 else screen
    actor.mood="calm"
    actor.smile_override=.237+.32*smoothstep(.12,.88,tilt)+.113*cos(.957*time)
    turn=lerpf(turn,1.09 if host else 1.894,1.-exp(-dt*4.373))
    actor.rotation.y=table.root.rotation.y+turn
    actor.tick(dt,.0)
