extends Node3D
## The wheelbase and suspension match the four hubs in art/courier.py.
const MODEL=preload("res://assets/props/courier.glb")
const CONTACT=[Vector3(-.241,.125,.248),Vector3(.241,.125,.248),Vector3(-.241,.125,-.272),Vector3(.241,.125,-.272)]
const NEST=[Vector3(-.104,.461,-.091),Vector3(.113,.46,-.096),Vector3(-.172,.46,-.235),
    Vector3(-.167,.473,-.361),Vector3(-.177,.569,-.299),Vector3(-.138,.57,-.16)]
var g
var root
var body
var head
var jaw
var awake
var asleep
var key
var sacks
var fruit=[]
var wings=[]
var hubs=[]
var petals=[]
var spring_age=-1.
const BRIM=[Vector3(-.066,.173,.182),Vector3(-.105,.178,.163)]
var age=.0
var flash=.0
var flap=.0
var jump=.0
var velocity=.0
var crank=.0
var spin=.0
var readying=false
var turning=.0
var landing=.0
var nap=false
var greet=.0
var progress=.0
func build(game):
    g=game
    name="EggYolk"
    var kit=g.town.kit
    kit.read(MODEL)
    root=Node3D.new()
    add_child(root)
    body=kit.make("Pudding",root)
    head=kit.make("Caper",body,Vector3(0.,.575,.22))
    awake=kit.make("Lustre",head)
    asleep=kit.make("Dream",head)
    jaw=kit.make("Mandible",head,Vector3(0.,-.043,.189))
    key=kit.make("Winder",body,Vector3(0.,.31,-.516))
    for s in [-1,1]:
        wings.append(kit.make("QuackL" if s<0 else "QuackR",body,Vector3(.256*s,.29,.15)))
    for p in CONTACT:
        hubs.append(kit.make("Seedwheel",root,p))
    sacks=kit.make("Sack",body,Vector3(.069,.271,-.29),-.21,.54)
    for j in 6:
        fruit.append(kit.make("Apricotgold",body,NEST[j],.714*j,.9))
    if not kit.parts.has("Sigh"): kit.read(game.fairs.PRESSED)
    for i in 2:
        petals.append(kit.make("Sigh",head,BRIM[i],0.,1.61))
        petals[i].hide()
    for part in find_children("*","MeshInstance3D",true,false):
        part.material_override=kit.paint("Held")
        part.lod_bias=1.24
        part.visibility_range_end=27.
    show_items(0)
    nap=true
    visible=false
func petal_time(when):
    spring_age=when
    for i in 2:
        var p=petals[i]
        p.visible=spring_age>=0.
        if not p.visible: continue
        var t=clampf((spring_age-.118*i)/.97,0.,1.)
        var f=1.-t
        p.position=BRIM[i]+Vector3(f*(sin(t*8.+4.1*i)*.199-.051),f*.655,(.23+i*.12)*f*cos(t*4.2))
        p.rotation=Vector3(.625+.221*i+1.39*f,(3.014-.956*i)+f*9.,.528-i*.736+f*3.1)
func show_items(bits):
    sacks.visible=bits&64!=0
    for i in 6: fruit[i].visible=bits&(1<<i)!=0
func load_position(item):
    if item==6: return sacks.global_position
    return fruit[item].global_position
func salute(strength=.61):
    flap=maxf(flap,strength)
    flash=.8
    greet=1.14
func leap(strength=2.33):
    if jump>.01 or velocity>.1: return false
    velocity=strength
    flap=1.
    return true
func wheels(dt,metres):
    var floors=PackedFloat32Array()
    var tilt=basis.orthonormalized()
    for p in CONTACT:
        var spot=position+tilt*p
        floors.append(clampf(g.land.floor_y(spot.x,spot.z)-position.y,-.15,.14))
    var slope=clampf(atan2((floors[0]+floors[1]-floors[2]-floors[3])*.5,.52),-.317,.317)
    var cross_slope=clampf(atan2((floors[1]+floors[3]-floors[0]-floors[2])*.5,.482),-.254,.254)
    var mean=(floors[0]+floors[1]+floors[2]+floors[3])*.25
    var soften=1.-exp(-dt*17.)
    root.rotation.x=lerpf(root.rotation.x,-slope,soften)
    root.rotation.z=lerpf(root.rotation.z,cross_slope,soften)
    root.position.y=lerpf(root.position.y-jump,mean,soften)+jump
    var attached=1.-smoothstep(.0,.12,jump)
    for i in hubs.size():
        var obj=hubs[i]
        var repeat=.241 if i==0 or i==2 else -.241
        var roll=metres+repeat*turning
        obj.rotation.x=wrapf(obj.rotation.x+roll/.125,-PI,PI)
        # Pitch and roll displace the contact point in plan. Sample at
        # the rotated hub, not the old point on the other side of a lip.
        var at=global_transform*(root.transform*CONTACT[i])
        var surface=g.land.floor_y(at.x,at.z)
        var separation=surface+.125-(at.y-jump)
        var correction=clampf(separation/maxf(.81,root.basis.y.y),-.104,.104)
        # Moving a hub upwards on a bank also shifts its horizontal
        # contact. Refine the sample once, except at the very edge of
        # a tread where the tyre itself still spans the join.
        var q=at+root.global_basis.y*correction
        var raised=g.land.floor_y(q.x,q.z)
        if absf(raised-surface)<.136:
            correction=clampf(correction+(raised-surface)/maxf(.81,root.basis.y.y),-.108,.108)
        obj.position.y=.125+correction*attached
        if i<2: obj.rotation.y=lerpf(obj.rotation.y,clampf(turning/maxf(dt,.005)*.075,-.361,.361),soften)
func animate(dt,metres=.0,turn=.0,rolling=false):
    if not visible: return
    age+=dt
    if spring_age>=.0 and spring_age<1.3: petal_time(spring_age+dt)
    var speed=metres/maxf(dt,.002)
    var weight=clampf(speed/3.,.0,1.)
    progress=wrapf(progress+metres*12.,-PI,PI)
    var before=jump
    velocity-=dt*9.81
    jump=maxf(.0,jump+dt*velocity)
    if jump<=.0:
        if before>.001: landing=.229
        velocity=.0
    root.position.y+=jump-before
    turning=turn
    wheels(dt,metres)
    landing=maxf(0.,landing-dt)
    flash=maxf(.0,flash-dt)
    flap=maxf(.0,flap-dt)
    greet=maxf(.0,greet-dt)
    var beat=sin(age*3.27)
    var soft=maxf(.0,sin(landing*PI/.229))
    body.position.y=.0037*beat+.008*weight*sin(progress)-soft*.018
    body.rotation.z=lerpf(body.rotation.z,clampf(-turning/maxf(.002,dt)*.019,-.137,.137)+.049*weight*sin(progress*.5),1.-exp(-dt*11.))
    var glance=.126*sin(age*1.12)
    var delta=g.hero.body.global_position-global_position
    if not rolling and not nap and delta.length_squared()<7.:
        var far_side=wrapf(atan2(delta.x,delta.z)-rotation.y,-PI,PI)
        glance=clampf(far_side,-.671,.671)
    var ease=1.-exp(-dt*7.6)
    head.rotation.y=lerpf(head.rotation.y,glance+clampf(turning*1.78,-.26,.26),ease)
    head.rotation.x=lerpf(head.rotation.x,(.274 if nap else -.127)+weight*.151+.066*beat+.157*flap*sin(age*16.)+velocity*.043,ease)
    head.rotation.z=.063*sin(age*1.81)+.21*sin(greet*PI/1.14)
    var blink=fmod(age,3.78)<.104 or fmod(age,7.56)>7.181 and fmod(age,7.56)<7.289
    asleep.visible=blink or nap
    awake.visible=not asleep.visible
    jaw.rotation.x=.031+(maxf(.0,sin(flash*19.1))*.374 if flash>.0 else .0)
    for i in 2:
        var flutter=(.12+weight*.16+.43*flap)*(.5+.5*cos(age*(6.1+7.2*flap)))
        wings[i].rotation.z=(1. if i else -1.)*(flutter+.184*flap)
        wings[i].rotation.x=.13*beat+.386*flap
    spin=wrapf(spin-metres*.277,-PI,PI)
    key.rotation.z=-.28+spin+crank
func shadow():
    if not visible or g.life.point.distance_squared_to(position)>99.: return
    g.life.contact(position,.373,.527,rotation.y,clampf(1.-jump,.31,1.)*.91)
    if flash>.1: g.life.mote(head.global_position+Vector3.UP*.439,.14,Color("ffdf6e"),flash,1.,age*5.1)
