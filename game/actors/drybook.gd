extends RefCounted
## Two page blocks pivot on a common spine. Both the captain's hands and
## the camera use this transform, so the cover stays under the thumb.
const Pocket=preload("res://assets/props/lastsummer.glb")
const Paper=preload("res://actors/corsage.gd")
const Lettering=preload("res://assets/fonts/brush.ttf")
const PRINT=preload("res://assets/fonts/text.otf")
var root:Node3D
var port
var page
var label
var opened=.0
var pick=-1
var origin=Vector2.ZERO
var current=.0
var goal=.0
var catching=false
var grip_hold=.0
var unfolded=false
var quiet=false
var focus=false
var body
var clock=.0
var touched=false
var aim=Vector3.ZERO
func line(parent,written,x,y,height,size,color,hand=true,cover=false):
    var text=Label3D.new()
    text.text=written
    text.font=Lettering if hand else PRINT
    text.font_size=124
    text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    text.pixel_size=size/124.
    text.modulate=Color(color)
    text.outline_size=0
    text.position=Vector3(x,height,y)
    text.basis=Basis(Vector3.BACK,PI if cover else .0)*Basis(Vector3.RIGHT,-PI*.5)
    parent.add_child(text)
    return text
func bind(kit,parent):
    if not kit.parts.has("LogPort"):kit.read(Pocket)
    root=Node3D.new()
    parent.add_child(root)
    root.name="SeaJournal"
    page=kit.make("LogStarboard",root)
    port=kit.make("LogPort",root)
    var ink=Paper.paint(1)
    Paper.recolour(page,ink)
    Paper.recolour(port,ink,Paper.paint(3))
    line(port,"航海日记",-.0668,-.039,-.0178,.0182,"ffdc83",true,true)
    line(port,"晴 岚 号",-.0668,-.062,-.0178,.0088,"ffecbd",false,true)
    line(port,"七月　归航",-.067,-.078,.00031,.0121,"723b22")
    line(port,"晴岚",-.031,-.025,.00187,.0081,"613929")
    line(port,"柠檬屿",-.079,.019,.00104,.0073,"65422a")
    line(port,"长湾",-.05,.069,.00119,.0078,"6d432b")
    label=line(page,"小满送的",.065,.052,.00136,.01086,"84411c")
    label.rotate_y(-.12)
    line(page,"七月十九日",.066,.079,.00087,.00713,"804d33",false)
    show_open(.0)
    root.hide()
func show_open(v):
    opened=v
    port.rotation.z=-PI+.045+v*(PI-.093)
    page.rotation.z=.024
    port.position.y=.0018*(1.-v)
func pickup(lite):
    quiet=lite
    pick=-1
    focus=false
    clock=.0
    catching=false
    current=.0
    goal=.0
    unfolded=false
    touched=false
    show_open(.0)
func cancel():
    pick=-1
    if catching:goal=1.
func begin(i,p):
    if pick>=0:return
    pick=i
    origin=p
    current=opened
    grip_hold=.0
func pull(i,p,width):
    if i!=pick:return
    grip_hold=(origin.x-p.x)/maxf(127.,width*.318)
    if absf(grip_hold)>.017:touched=true
    goal=clampf(current+grip_hold,.0,1.)
func lift(i,abandon):
    if i!=pick:return
    pick=-1
    if abandon:goal=1. if current>.5 else .0
    elif absf(grip_hold)<.037:goal=1. if current<.5 else .0
    else:goal=1. if goal>.33 else .0
func open():
    pick=-1
    goal=1.
func tick(game,dt):
    clock+=dt
    var old=opened
    var push=lerpf(old,goal,1.-exp(-dt*31.))
    var rate=1.497 if pick<0 else 7.138
    var v=move_toward(old,push,rate*dt)
    if absf(goal-v)<.0018 or quiet and pick<0:v=goal
    if old<.053 and v>=.053:
        game.sound.play("notepaper",-4.,.848)
        game.sound.play("fold",-5.,.914,.14)
    if old<.969 and v>=.969:
        game.sound.play("letter",-3.,.919)
        if not unfolded:game.sound.play("tinkle",-1.,.881,.43)
        unfolded=true
        clock=.0
    if old>.957 and v<=.957:game.sound.play("tuck",-3.,.913)
    show_open(v)
func downstage(time):
    var k=smoothstep(.0,1.,opened)
    var x=.064*(1.-k)
    var up=.016*(1.-k)
    var d=.461+.004*k
    var breath=.0 if quiet else .004*cos(time*1.36)
    var at=Vector3(x,up,.0004)
    var eye=Vector3(x+.008+breath,d+breath,.058+.008*k)
    return [root.to_global(eye),root.to_global(at),32.34]
