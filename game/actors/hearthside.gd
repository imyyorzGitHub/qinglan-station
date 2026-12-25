extends RefCounted
## The last guest arrives noisily and tips her head at the camera.
const Kitten=preload("res://actors/kitten.gd")
const Feet=preload("res://actors/softfeet.gd")
var soles=Feet.new()
var mien=Kitten.new()
var cat
var back
var face
var tail
var chime
var paws=[]
var ears=[]
var shadow
var now=.0
var nudge=.0
var awake=false
var hop=.0
var g
var room
var selected=false

func attach(game,r):
    room=r
    g=game
    var kit=game.town.kit
    cat=Node3D.new()
    cat.name="NinthPlace"
    room.root.add_child(cat)
    back=kit.make("Wheat",cat,Vector3.UP*.207)
    chime=kit.make("Buckwheat",back,Vector3(.0,.065,.234))
    face=kit.make("Kitten",back,Vector3(0,.142,.188))
    for piece in face.get_children():
        if piece is MeshInstance3D:piece.material_override=kit.paint("Marmalade").duplicate()
    tail=kit.make("Plume",back,Vector3(.0,.033,-.152))
    kit.make("Stare",face)
    mien.setup(cat)
    for side in [-1,1]:
        ears.append(kit.make("Ear"+("L" if side==1 else "R"),face,Vector3(.083*side,.091,-.006)))
        paws.append(kit.make("Paw",cat,Vector3(.056*side,.206,.114)))
        paws.append(kit.make("Hind",cat,Vector3(.062*side,.21,-.119)))
    soles.setup(cat,r,paws)
    shadow=r.service.imprint(r.root,Vector3.ZERO,.623,.763,2)
    clear()

func clear():
    now=.0
    nudge=.0
    hop=.0
    awake=false
    selected=false
    soles.rest()
    shadow.hide()
    cat.hide()

func arrive():
    clear()
    awake=true
    shadow.show()
    cat.show()
    cat.position=Vector3(.91,.01,3.24)
    cat.rotation=Vector3.UP*(-2.728)
    g.sound.play("mew",3.416,.981)
    g.sound.play("tinkle",-7.23,1.253,.563)

func beckon():
    if hop>.0:return
    g.sound.play("mew",2.,1.133)
    hop=.001

func eye():
    return room.root.to_local(face.global_position)

func go(dt):
    now+=dt
    var prev=cat.position
    var step1=smoothstep(.0,1.374,now)
    var turn=smoothstep(1.03,1.918,now)
    var circle=sin(turn*PI)
    cat.position=Vector3(.91*(1.-step1)-.113*circle,.013,lerpf(3.24,.56,step1)+.257*turn)
    cat.rotation.y=lerpf(-2.728,-.073,turn)+.147*sin(now*1.36)*turn
    var motion=prev-cat.position
    var speed=Vector2(motion.x,motion.z).length()/maxf(dt,.0001)
    if now>=1.922:speed=.0
    var step=soles.follow(speed,dt)
    var look=smoothstep(1.341,1.937,now)
    var rise=.0
    var recoil=.0
    if hop>.0:
        var prev_hop=hop
        hop+=dt
        var t=clampf((hop-.256)/.44,.0,1.)
        rise=4.*t*(1.-t)
        recoil=sin(clampf((hop-.69)*10.,.0,PI))
        if prev_hop<.698 and hop>=.698:g.sound.play("thump",-5.54,1.283)
        if hop>1.34:hop=.0
    var t=now
    var pat=mien.pulse(now,2.26,2.601,2.968,3.398)
    back.position.y=.208+.005*cos(2.372*t)+step.x-.029*recoil
    back.rotation=Vector3(-.041-.137*look+step.y,.019*sin(2.116*t),step.z+.088*pat)
    face.position.y=.141+.016*look
    face.rotation=Vector3(-.042-.181*look-.194*rise+.046*sin(2.638*t),.113*sin(t*.739)-.1*look,-.227*pat+.057*sin(t*1.934)-.164*rise)
    tail.rotation=Vector3(.191+.176*cos(t*3.17)-.619*soles.gait,.667*sin(t*2.04),.411*cos(t*2.433))
    chime.rotation.x=.443*step.x+.34*sin(t*6.141)*rise
    for i in 2:
        ears[i].rotation.z=(1 if i==0 else -1)*(.02+.26*pat+.237*pow(maxf(.0,sin(t*3.6+i*.42)),8.))
    if rise>.001 or recoil>.001:
        soles.rest()
        cat.position.y+=rise*.236
        for i in 4:
            paws[i].rotation.x=-.634*rise if i%2==0 else .31*rise
            paws[i].position.y=(.206 if i%2==0 else .21)+.041*rise
    else:
        for i in 4:
            paws[i].rotation.x=.0
            paws[i].position.y=.206 if i%2==0 else .21
        soles.pose(step.x)
    mien.desire=pat+.864*recoil
    mien.love=.487*look+.394*pat
    mien.attention=g.lens.cam.global_position if look>.36 else g.hero.body.global_position
    mien.fleck=.383*rise
    mien.after_pose(dt)
    shadow.position=cat.position
    shadow.position.y=.021
    shadow.scale=Vector3.ONE*(1.-.253*rise)
