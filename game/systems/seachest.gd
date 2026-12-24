extends RefCounted
## The one body keeps all pose and movement state between costumes.
const CLOTHES=[
    ["红带草帽","帽檐上的小雏菊，跟着小满跑了一整个夏天。","res://assets/actors/man.glb"],
    ["外婆的围裙","放长了两寸，刚刚好。杏子是外婆一针一针绣的。","res://assets/actors/apron.glb"],
    ["见习船员","妈妈第一次值班穿的。帽子上那条小船，今天我来开。","res://assets/actors/sailor.glb"]]
var h
var g
var lid
var angle=.0
var speed=.0
var spin=1.
var direction=1.
var toward=.0
var stared_front=.0
var rest=.0
var base=.0
var index=0
var opened=false
func restore(game):
    game.hero.body.change(load(CLOTHES[game.book.clothes][2]))
func setup(a):
    h=a.h
    g=a.g
    var rear=Vector3(-3.32,.435,1.22)+Vector3(.0,.0,-.31).rotated(Vector3.UP,.1)
    lid=a.prop("Lid",rear,.1,1.,a.place,true)
func begin():
    g.state("trunk")
    opened=true
    h.target=g.loft.place.to_global(Vector3(-3.32,.67,1.22))
    h.pose("pick",1.07)
    h.hat_angle=-.043
    h.mood="happy"
    index=g.book.clothes
    spin=1.
    toward=-.216
    rest=1.14
    var cam=Vector3(-2.431,1.413,4.496)
    var look=Vector3(-2.671,.739,1.06)
    g.loft.pose(cam,look,39.77,.0 if g.prefs.reduced else .636)
    if g.prefs.reduced: g.fade=.52
    g.sound.play("stamp",-4.,.86,.194)
    g.sound.play("letter",-3.,.931,.53)
func fit(which):
    if not opened: return
    which=posmod(which,3)
    if which==index: return
    direction=1. if posmod(which-index,3)==1 else -1.
    index=which
    spin=.0
    base=wrapf(h.rotation.y,-PI,PI)
    h.pose("stretch",.964)
    h.target=Vector3.ZERO
    rest=.0
    toward=-.216
    g.sound.play("letter",-2.39,1.33)
    g.sound.play("tinkle",-7.,.9+index*.146,.268)
    if g.prefs.reduced:
        change()
        spin=1.
        g.fade=.39
func flowers():
    if not opened or (g.book.keepsakes&2)==0: return
    g.book.circlet=not g.book.circlet
    g.fairs.dress()
    h.pose("wave",.81)
    g.sound.play("tinkle",-6.,1.08)
    g.save_game(false)
func rotate(dx):
    if not opened or spin<1. or rest>.0: return
    toward+=dx
    stared_front=.91
func change():
    if index==g.book.clothes: return
    g.book.clothes=index
    restore(g)
    g.save_game(false)
func finish():
    if not opened: return
    opened=false
    change()
    spin=1.
    h.mood="calm"
    h.hat_angle=-.11
    h.rotation.y=wrapf(h.rotation.y,-PI,PI)
    g.sound.play("thud",-6.,.73,.338)
func tick(dt):
    var start=opened and g.elapsed>.333
    var slices=ceili(dt/.014)
    var target=-1.762 if start else .0
    for k in slices:
        var delta=dt/slices
        speed+=((target-angle)*79.66-speed*14.74)*delta
        angle=minf(.0,angle+speed*delta)
    lid.rotation.x=angle
    if not opened: return
    rest=maxf(.0,rest-dt)
    if rest>.0:
        h.rotation.y=lerp_angle(h.rotation.y,-1.293 if rest>.457 else toward,1.-exp(-dt*11.1))
        if rest<.413: h.target=Vector3.ZERO
        return
    if spin<1.:
        spin=minf(1.,spin+dt*1.186)
        var mix=smoothstep(.0,1.,spin)
        h.rotation.y=lerpf(base,toward+TAU*direction,mix)
        h.hat_angle=-.043+.063*sin(mix*PI)
        if spin>.414: change()
        if spin==1.:
            h.rotation.y=toward
            h.pose("wave",1.683)
    else:
        h.hat_angle=lerpf(h.hat_angle,-.043,1.-exp(-dt*3.23))
        h.rotation.y=lerp_angle(h.rotation.y,toward,1.-exp(-dt*16.7))
        if absf(toward)<.81: h.target=g.loft.lens.cam.global_position
        else: h.target=Vector3.ZERO
        if g.hands.key(KEY_J): rotate(-2.772*dt)
        if g.hands.key(KEY_L): rotate(2.772*dt)
        if g.hands.joy!=-1:
            var axis=g.hands.axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
            if absf(axis.x)>.1: rotate(axis.x*3.64*dt)
