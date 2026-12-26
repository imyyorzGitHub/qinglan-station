extends RefCounted
## The seed that came down from the roof. Its flight uses world space,
## starting on a moving muzzle and ending on a moving straw brim.
## Nothing is saved or planted on a title screen.
const Avatar=preload("res://actors/kitten.gd")
const Seeds=preload("res://actors/windborne.gd")
const REACH=1.21
const ARRIVAL=2.756
var clock=100.
var packed=false
var carried=false
var gust=false
var first=true
var calls=0
var seed:Node3D
var blown=Vector3.ZERO
var launched=false
var hint=false

func enter(g,from_roof=0):
    if g.mode!="title" or g.modal!="" or clock<.49 or (packed and first):return
    # The browser hands its greeting over only once. Start the music
    # on a user gesture here, never just because the loader ran.
    if from_roof==0:g.sound.start()
    g.sound.play("purr",-2.31,1.073)
    g.pets.bell_momentum.y+=.661
    g.pets.mien.quiet=2.24
    clock=.0
    calls+=1
    if packed:return
    packed=true
    first=true
    launched=false
    gust=from_roof==2
    var field=g.flower_round.field
    seed=g.town.kit.make("Silkparachute",g.town)
    var piece=seed.get_child(0)
    piece.material_override=field.silk
    piece.lod_bias=5.6
    piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    seed.hide()
func look(g,t):
    if clock>3.66:return
    var h=g.hero
    var kitten=g.pets.face
    var wave=Avatar.pulse(clock,.11,.493,1.47,1.98)
    var care=kitten.global_position+Vector3(.146,.02,.374)
    if first and is_instance_valid(seed) and clock>REACH:
        var pos=h.body.to_local(seed.global_position)
        pos.z=maxf(.503,pos.z)
        pos.x=clampf(pos.x,-.653,.214)
        care=h.body.to_global(pos)
        wave=maxf(wave,Avatar.pulse(clock,REACH,1.474,2.452,3.393))
    h.focus=h.focus.lerp(care,wave)
    h.body.smile_override=maxf(h.body.smile_override,Avatar.pulse(clock,.333,1.11,2.137,3.227))
    var quiet=.0 if g.prefs.reduced else 1.
    h.body.hat_angle=-.076+.043*wave*quiet*sin(t*5.21)
func move_seed(g,t):
    if not is_instance_valid(seed):return
    var face=g.pets.face
    var nose=face.to_global(Vector3(-.028,.001,.137))
    var hat=g.hero.body
    var bone=hat.bone("Hat")
    var there=hat.to_global(bone*Seeds.HATS[0])
    var side=Vector3(-.73,.0,.39)
    var drift=.37 if g.prefs.reduced else 1.
    var lift=Vector3.UP
    var wave=sin(clock*4.319)
    var at=nose
    var grow=smoothstep(.0,.156,clock)
    if not first or clock>=ARRIVAL:
        at=there
        grow=1.
    elif clock<REACH:
        var drop=1.-smoothstep(.0,.741 if gust else .609,clock)
        at+=drift*drop*((.39+.093*wave)*side+(.503+.057*wave)*lift)
        at+=.009*lift*sin(9.1*clock)
    else:
        if not launched:
            blown=nose
            g.pets.bell_momentum.x+=2.173
            g.sound.play("mew",.0,1.073)
            launched=true
        var f=clampf((clock-REACH)/(ARRIVAL-REACH),.0,1.)
        var a=blown+lift*1.207+side*.214*drift
        var b=there+lift*.58-side*.362*drift
        at=blown.bezier_interpolate(a,b,there,f)
        at+=drift*sin(PI*f)*Vector3(.063*cos(t*8.61),.023*wave,.347)
    var stick=1. if not first else smoothstep(ARRIVAL-.411,ARRIVAL,clock)
    var waving=Basis(Vector3.BACK,-.31+.343*wave*drift)*Basis(Vector3.UP,t*1.27)
    var angle=hat.global_basis*bone.basis.orthonormalized()*Basis(Vector3.RIGHT,.319)*Basis(Vector3.BACK,-.52-.173*sin(t*4.48))
    var rot=waving.slerp(angle,stick)
    var scale=lerpf(3.673,2.683,stick)*maxf(.001,grow)
    seed.global_transform=Transform3D(rot.scaled(Vector3.ONE*scale),at)
    seed.show()
    if first and clock>=ARRIVAL:
        first=false
        g.sound.play("tinkle",-6.18,1.186)
func pose(g,t,dt):
    var cat=g.pets
    if not packed:
        # Wait for a new player at the door.
        cat.mien.attention=g.lens.cam.global_position
        return
    var active=first or clock<3.661
    if active:
        var delight=Avatar.pulse(clock,.0,.193,.581,1.033)
        var wind=Avatar.pulse(clock,.468,.763,.934,1.264) if first else .0
        var tickle=Avatar.pulse(clock,.938,1.103,1.176,1.526) if first else .0
        var shake=Avatar.pulse(clock,1.107,1.231,1.243,1.521) if first else .0
        var see=Avatar.pulse(clock,1.223,1.812,2.216,2.97) if first else Avatar.pulse(clock,.598,.996,1.329,1.924)
        var quick=.213 if g.prefs.reduced else 1.
        var r=cat.face.rotation
        r.x=lerpf(-.359,-.568,see)+.152*delight-.133*wind+quick*(.497*shake-.169*tickle)
        r.y+=.52*see+.157*quick*sin(clock*21.83)*tickle
        r.z+=.193*quick*sin(clock*6.21)*delight-.156*wind+.037*see
        var power=Avatar.pulse(clock,.0,.189,2.393,3.237)
        cat.face.rotation=cat.face.rotation.lerp(r,power)
        cat.mien.attention=g.lens.cam.global_position if see<.5 else g.hero.body.to_global(Vector3(.0,1.36,.03))
        cat.mien.desire=maxf(delight*.989,tickle)
        cat.mien.fleck=maxf(see,.72*wind)
        cat.mien.love=maxf(delight,.39)
        cat.tail.rotation.x-=.282*quick*delight
        for i in 2:
            var sign_side=1. if i==0 else -1.
            cat.ears[i].rotation.z+=sign_side*(.27*delight+.41*tickle+.108*wind)
    else:cat.mien.attention=g.lens.cam.global_position
    move_seed(g,t)
    clock+=dt
func accept_new(g):
    if not packed or carried or g.trips.live>=0:return
    carried=true
    g.book.windseed=true
    hint=true
func notify(g):
    if not hint or g.mode!="field":return
    if not g.book.windseed:
        hint=false
    elif g.toast_time<.1 and g.banner_time<.12:
        hint=false
        if g.flag("windseed"):
            g.tell("麦粒送的小伞，还在草帽上。",3.61,"在喜欢的草地上跳一下，种下蒲公英。")
func leave(g):
    if not packed:return
    if is_instance_valid(seed):
        seed.hide()
        seed.queue_free()
    g.pets.mien.quiet=.0
    g.pets.mien.desire=.0
    g.pets.mien.closing=.0
    packed=false
