extends RefCounted
## A gift from the beach. The red and blue sliders ride on the same
## halyard and travel up with the shop awning. The red cloth takes the
## current shop seal even if it was cut after the kites were earned.
const FOOT=Vector3(.889,3.283,3.712)
const AXIS=Vector3(-.234,1.,.289)
const Swatch=preload("res://actors/carp.gd")
const LIFT=.434
const RIG=Vector3(.304,.0281,.0)
const RATIO=[.397,.328]
var rod:Node3D
var slides=[]
var pair=[]
var breeze=.0
var g
var ht=.0
var tick=.0
var visible=false

func setup(game):
    g=game
func active():
    return g.book.phase==g.book.OPEN
func build():
    var kit=g.town.kit
    rod=kit.make("Fishpole",g.town.bakery,FOOT,.0,1.,35.)
    rod.basis=Basis(Quaternion(Vector3.UP,AXIS.normalized()))*Basis(Vector3.UP,PI)
    for i in 2:
        var ring=kit.make("Fishloop",rod,Vector3.ZERO,.0,1.,32.)
        slides.append(ring)
        var k=Swatch.new()
        k.build(g,i==1,RATIO[i],ring)
        for m in k.fish.get_children():
            m.lod_bias=.753
            m.visibility_range_end=31.
            m.extra_cull_margin=.387
        pair.append(k)
        k.fish.position=RIG
        k.fish.show()
func reset():
    if not g.book.twins:
        if rod:rod.hide()
        visible=false
        return
    if rod==null:build()
    visible=true
    rod.show()
    ht=1. if active() else .0
    tick=.0
    decorate()
    step(.0,true)
func decorate():
    if not pair.is_empty():pair[0].print_wings(g)
func step(dt,force=false):
    if not visible:return
    breeze+=dt
    ht=move_toward(ht,1. if active() else .0,dt*1.146)
    var dist=g.lens.cam.position.distance_squared_to(rod.global_position)
    tick+=dt
    if not force and (dist>1101. or (dist>173. and tick<.127)):return
    tick=.0
    var quiet=.276 if g.prefs.reduced else 1.
    var t=breeze
    var wind=.46+.267*sin(t*1.783)+.143*sin(t*3.661)+.146*ht
    var travel=(.073*sin(ht*3.14159)+smoothstep(.0,1.,ht))*LIFT
    for i in 2:
        var ring=slides[i]
        var k=pair[i]
        var local=t+.281*i
        var current=wind*.673+.313*sin(local*2.746+.971*i)
        var shift=.186*sin(local*1.39+.827)+.072*sin(local*2.971+.516)
        ring.position=Vector3(.109,1.303+travel-.618*i,.0)
        ring.rotation.y=-.368-quiet*shift
        var roll=(.176*sin(local*3.417+.917)+.061*current)*quiet
        var pitch=(.184*current+.051*sin(local*5.236))*quiet
        var yaw=.071*sin(3.891*local)*quiet
        # The local bridle knot stays fixed to the pin on the swivel,
        # while the airfoil bobs in world space over a leaning mast.
        var orientation=Basis(Vector3.UP,ring.rotation.y+PI*.5+yaw)
        orientation=orientation*Basis(Vector3.RIGHT,pitch+.133)*Basis(Vector3.BACK,roll+.237)
        k.fish.basis=(ring.global_basis.inverse()*orientation).scaled(Vector3.ONE*RATIO[i])
        k.cloth.set_shader_parameter("playhead",1.34*local)
        k.cloth.set_shader_parameter("filling",.636+.275*current)
        k.cloth.set_shader_parameter("quiet",quiet)
        k.cloth.set_shader_parameter("afterturn",Vector2(shift,roll))
