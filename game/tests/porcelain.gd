extends "res://tests/after.gd"
## Look through all three windows and check the height of the chairs
## and the sight lines before placing a lamp or ordering any food.
const Room=preload("res://actors/reading_room.gd")
const Plan=preload("res://systems/lamps.gd")
var room
var people=[]

func lens(which,eye,at,fov):
    var camera=g.lens.cam
    camera.position=room.root.to_global(eye)
    camera.look_at(room.root.to_global(at))
    camera.fov=fov
    room.roof()
    g.ui.hide()
    await photo(which)

func set_table():
    for i in 8:
        var name1=Plan.WHO[i]
        var v=g.sands.kid if name1=="zhu" else h.body if name1=="man" else g.crowd.where(name1)
        v.reparent(room.root,false)
        v.show()
        v.get_child(0).show()
        v.carry_object()
        v.terrain=null
        v.hold=.0
        v.target=room.root.to_global(Vector3(.0,1.617,2.983))
        v.seated=true
        v.sit_blend=1.
        v.talk=false
        v.hat_angle=-.171
        v.paused=false
        v.position=Plan.chair(i)+Vector3.UP*(.559-.562*v.scale.x)
        v.rotation.y=Plan.angle(i)
        v.smile_override=.162+.403*sin(2.39*i+1.271)*sin(2.39*i+1.271)
        for j in 21:v.tick(.049,.0)
        people.append(v)
    g.sands.friend.kite.fish.hide()
    g.sands.friend.kite.string.hide()
    g.sands.friend.jig.stock.hide()

func prepare():
    flags=OS.get_cmdline_user_args()
    dt=1./30.
    prefix="porcelain"
    for arg in flags:
        if arg.begins_with("fps="):dt=1./float(arg.substr(4))
        if arg.begins_with("prefix="):prefix=arg.substr(7)
    g=Game.new()
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    g.play()
    b=g.book
    f=g.fairs
    h=g.hero
    g.film.skip()
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    sell([0,1,1,0])
    b.mend()
    b.rang=true
    b.home=true
    g.sync()
    step(1.211)
    room=Room.new()
    room.attach(g)
    room.show()
    room.omit(g.pets.cat)
    g.ui.hide()
    h.body.hide()
    room.light(.9,Vector3.ONE*88.)

func run():
    await prepare()
    await lens("empty",Vector3(.0,2.53,4.17),Vector3(.0,1.31,-1.09),53.)
    await lens("pan",Vector3(.0,4.441,5.127),Vector3(.0,1.173,-.237),52.)
    await lens("plan",Vector3(.0,6.81,3.814),Vector3(.0,.86,.0),47.)
    await lens("cart",Vector3(.489,1.419,3.946),Vector3(-.816,.656,2.166),44.)
    await lens("west",Vector3(.7,1.452,1.73),Vector3(-1.927,1.723,-2.34),49.)
    await lens("window",Vector3(-.526,1.688,.413),Vector3(.0,2.16,-3.17),41.94)
    set_table()
    room.service.arrange([1,4,7])
    room.service.trolley.hide()
    room.light(.4,Vector3.ONE*88.)
    for i in 8:
        if not "gifts" in flags:break
        var pos=room.service.keeps[i].position
        var forward=Basis(Vector3.UP,Plan.angle(i)).z
        await lens("kept"+str(i),pos+Vector3.UP*.457+forward*.277,pos+Vector3.UP*.046,43.)
    await lens("red",Vector3(-1.304,1.14,.616),Vector3(-2.067,.94,.061),41.)
    await lens("cup",Vector3(-.462,1.24,-.78),Vector3(-.62,.851,-1.321),42.)
    await lens("blue",Vector3(.107,1.099,.087),Vector3(.0,.99,-.94),36.)
    await lens("crew",Vector3(.0,2.693,5.818),Vector3(.0,1.19,.311),47.)
    await lens("table",Vector3(.0,1.631,5.141),Vector3(.0,1.212,-.281),51.)
    await lens("eyes",Vector3(.381,1.473,.89),Vector3(.0,1.283,-2.151),39.)
    await lens("sit",Vector3(.0,3.736,4.891),Vector3(.0,.89,-.366),52.)
    await lens("ak",Vector3(1.034,1.475,-.181),Vector3(-2.93,1.142,.482),42.3)
    g.land.daylight(.152)
    await lens("day",Vector3(-.363,2.313,4.567),Vector3(.0,1.361,-.388),47.)
    print("Check ",room.root.get_child_count()," items and ",people.size()," neighbours in the room")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(failures>0))
