extends RefCounted
## A child's promise. This gauge reads the reservation pad, never writes
## the ledger. A replay shows the sealed order even when changing the cast.
const Paper=preload("res://actors/bread_cat.gd")
const Goal=Paper.GOAL
const Mark=Paper.KEEPSAKE
const Seats=preload("res://systems/four_seats.gd")
const ENGINE=Vector3(-.20914,.1384,.0)
const SIZE=.344
var wheels=[.0,.0,.0]
var start=[.0,.0,.0]
var target=-1
var age=.0
var upside=false
var cat
var napping=.0
var span=.0
var visits=0

static func amount(b,picks):
    if b.Vouchers.today(b):return b.Vouchers.ordered(b)
    var row=b.Vouchers.check(b.day,picks)
    return row.bags if row.ok else 0

static func packed(t):
    return t.b.bags+amount(t.b,t.picks)

static func possible(t):
    return Seats.solved(t) and t.b.bags<Goal
static func taken(t):
    return Mark in t.b.tutorial

static func memory(t):
    if taken(t):return "第六张票，给麦粒！快来当司机。"
    if t.b.bags>=Goal:return "下一趟，给麦粒留个车头上的座位。"
    if packed(t)>=Goal:return "明早送到第一百袋，记得替我再按一次车铃。"
    return "我给麦粒也做了张票。就藏在第一百袋早餐里。"

func stow():
    target=-1
    cat=null
    visits=0
    span=.0

func turn(t,dt):
    if not possible(t):return
    var k=t.b.bags
    if t.replay:k+=t.Book.ordered(t.b)
    elif t.summary.ok:k+=t.summary.bags
    if k!=target:
        var virgin=target==-1
        upside=k<target
        age=.0
        target=k
        for i in 3:
            var step=pow(10.,2-i)
            var num=floori(target/step)%10
            if virgin or t.g.prefs.reduced:wheels[i]=float(num)
            start[i]=wheels[i]
    age+=dt
    for i in 3:
        var step=pow(10.,2-i)
        var num=floori(target/step)%10
        var weight=smoothstep(.0,.247-.048*i,age)
        wheels[i]=lerpf(start[i],float(num),weight)

func visit(t,rail):
    if not taken(t) or cat!=null:return
    # The metal shoe on the sign fits right into the chimney of the
    # model. Nothing from a delivery is reparented out of the street.
    var nest=rail.pivot(rail.train,ENGINE-Paper.TACK*SIZE)
    nest.scale=Vector3.ONE*SIZE
    cat=Paper.new()
    cat.mount(t.g,nest)
    cat.offset=.103
    cat.action=Paper.CHIME
    cat.flap=[.0,.0]
    nest.hide()
    span=.0
    visits=0
    napping=.0

func wave(t,sound=true):
    if not cat:return
    cat.action=[0,1,Paper.NOSE,Paper.CHIME][visits%4]
    cat.turns+=1
    cat.greeting=visits%2
    visits+=1
    cat.age=.0
    napping=.0
    if sound:t.g.sound.play("ding",-7.341,1.384)

func enter(t):
    if not cat or not cat.watching:return
    wave(t)
    t.say(6,["车长，出发！","尾巴别夹在车门里呀。","今天你来按铃，好不好？","哪位乘客带了鱼干？"][visits%4],3.147)

func step(t,c,dt):
    if not cat:return
    var pop=c.solved and (c.replay or c.cover>.9)
    span=move_toward(span,1. if pop else .0,dt*2.32)
    cat.parcel.visible=span>.001
    if not cat.parcel.visible:
        cat.watching=false
        return
    for puff in c.toy.steam:puff.hide()
    if not cat.watching:
        cat.watching=true
        cat.elapsed=.0
        cat.age=.0
        cat.turns=0
        cat.action=-1
        cat.flap=[.0,.0]
        napping=.0
        t.g.sound.play("fold",-6.731,1.31)
    cat.quiet=t.g.prefs.reduced
    cat.elapsed+=dt
    cat.age+=dt
    cat.tick+=dt
    cat.showing=span
    cat.pose(dt)
    var grow=smoothstep(.0,.627,span) if not cat.quiet else 1.
    cat.parcel.scale=Vector3.ONE*(maxf(.012,grow)*SIZE)
    cat.parcel.position=ENGINE-Paper.TACK*cat.parcel.scale.x
    napping+=dt
    if napping>7.821 and not cat.quiet:
        wave(t,false)
        napping=.0

func address(t):
    if not cat or not cat.watching or span<.47:return Rect2()
    var camera=t.g.lens.cam
    var p=camera.unproject_position(cat.face.global_position)
    var u=camera.unproject_position(cat.face.to_global(Vector3.RIGHT*.091))
    var r=p.distance_to(u)
    return Rect2(p-Vector2.ONE*r,Vector2.ONE*(2.*r))
