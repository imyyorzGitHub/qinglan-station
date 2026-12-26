extends RefCounted
## The bell stays within reach after the ship returns. A running leap or
## the short, deliberate hop both brush the same strip of paper.
const Grip=preload("res://actors/cradle.gd")
const TIP=Vector3(-.0118,-.0182,.0024)
const LOW=Vector3(.022,-.661,.0)
const STAND=Vector3(.237,.0,.412)
const UNLOAD=.198
const HOP=4.156
var age=-1.
var jump=false
var tap=false
var reach=.0
var waiting=.0
var streak=0
var last=-10.
var answers=0
var notes=0
var shell=.0
var rate=.0
var shaft=.0
var velocity=.0
var left=.0
var hit=false
var result=.0

func reset():
    age=-1.
    jump=false
    tap=false
    reach=.0
    left=.0
    hit=false
    streak=0
    last=-10.
    waiting=.0
    notes=0
    answers=0

func coast(r):
    # Carry the actual last strike through the cut back to Granny.
    shell=r.swash
    rate=r.wobble
    shaft=r.theta
    velocity=r.speed
    hit=true
    left=2.04

func stand(r):
    var at=r.bell.global_position+STAND
    return r.g.land.at(at.x,at.z)

func ask(r):
    var g=r.g
    var h=g.hero
    if h.body.desired_load:
        g.tell("手里还端着东西，放好再来摇铃吧。")
        return
    var place=stand(r)
    var offset=place-h.body.position
    offset.y=.0
    if offset.length()>.075:
        if h.go(place,3.01):
            h.approach=.027
            g.quest.auto_tag="bell"
            g.quest.cool=.0
        return
    age=.0
    result=.0
    reach=.0
    tap=false
    jump=false
    h.hold_still(.316)
    g.quest.cool=.88

func point(r):
    return r.tongue.to_global(LOW)

func fingertip(actor):
    return actor.to_global(actor.bone("IndexTipL")*TIP)

func turn(actor,key,rot,k):
    Grip.rotate_joint(actor.sk,actor.index[key],Basis.from_euler(rot),k)

func reach_for(r,k,arc=.0):
    var girl=r.g.hero.body
    var pole=Vector3(.779,-.076,.5)
    turn(girl,"Chest",Vector3(.072,-.09,.204),k)
    turn(girl,"Head",Vector3(-.337,.13,-.206),k)
    turn(girl,"ArmR",Vector3(-.471,.04,-.839),k)
    turn(girl,"ForeR",Vector3(.012,.124,-.276),k)
    girl.fingers(1.,"L",.317,.057,.929)
    var pad=girl.bone("HandL").affine_inverse()*girl.bone("IndexTipL")*TIP
    var palm=Basis(Vector3.RIGHT,-2.263)*Basis(Vector3.UP,-.33)*Basis(Vector3.BACK,-.22)
    var goal=girl.to_local(point(r))
    var release=smoothstep(.0,.277,arc)
    if arc>.0:
        var sweep=Vector3(-.016,1.397,.46).lerp(Vector3(.214,.995,.4),release)
        goal=goal.lerp(sweep,smoothstep(.0,.11,arc))
    Grip.grasp(girl,1.,goal,pad,palm,pole,k,.92)
    result=fingertip(girl).distance_to(point(r))

func brush(r,direction):
    var g=r.g
    shell=r.bell.rotation.z
    shaft=r.tongue.rotation.z
    velocity=direction*5.63
    rate=-direction*.466
    hit=false
    left=2.633
    g.sound.play("notepaper",-8.,1.13)
    g.hands.controller.feel("silk",.76)
    tap=true

func strike(r):
    var g=r.g
    hit=true
    notes+=1
    streak=1 if g.clock-last>3.6 or streak==3 else streak+1
    last=g.clock
    var d=signf(shaft)
    shaft=d*r.LIMIT
    rate+=d*2.491
    velocity=-d*2.641
    var loc=r.bell.to_global(r.HOME+Vector3(.163*d,-.144,.0))
    g.life.fire(loc,9+streak*2,.349)
    g.hands.controller.feel("glass",.99)
    g.sound.play("strike",-5.+streak,.957+.023*streak)
    for b in g.birds.birds:
        if b.motion=="forage" and b.body.position.distance_to(loc)<6.65:
            b.motion="startled"
            b.age=.0
    if streak==3 and g.book.home:waiting=.761
    if g.pets.cat.visible and g.pets.cat.position.distance_to(loc)<5.83:
        g.pets.listen=1.12
        g.pets.source=loc

func sway(r,dt):
    var remaining=dt
    while remaining>.00001:
        var t=minf(remaining,.009)
        remaining-=t
        velocity+=(-31.*sin(shaft)-3.15*velocity)*t
        shaft+=velocity*t
        if absf(shaft)>=r.LIMIT:
            if not hit:strike(r)
            else:
                velocity*=-.158
                shaft=clampf(shaft,-r.LIMIT,r.LIMIT)
        rate+=(-38.*sin(shell)-4.66*rate)*t
        shell+=t*rate
    left=maxf(.0,left-dt)
    var weight=smoothstep(.0,.87,left)
    r.bell.rotation.z=lerpf(r.bell.rotation.z,shell,weight)
    r.tongue.rotation.z=lerpf(r.tongue.rotation.z,shaft,weight)

func takeoff(h):
    h.dy=HOP
    h.grounded=false
    h.after_edge=-.4
    h.jump_queue=.0
    h.time_off=.0
    h.jump_at=h.body.position
    h.burst=.12
    h.halt=maxf(h.halt,.225)
    h.body.crouch=.0
    jump=true

func hop(r,dt):
    var g=r.g
    var h=g.hero
    var girl=h.body
    age+=dt
    var air=age-UNLOAD
    if not jump and air>=.0:
        takeoff(h)
        age=UNLOAD
        air=.0
    var up=smoothstep(.015,.127,age)*(1.-smoothstep(.147,.208,age))
    girl.crouch=up*.86
    if not tap:
        girl.rotation.y=lerp_angle(girl.rotation.y,PI,1.-exp(-dt*16.))
        girl.target=point(r)
    reach=smoothstep(-UNLOAD,.156,air)*(1.-smoothstep(.306,.631,air))
    if not tap:
        var still=1.-smoothstep(.0,.237,age)
        r.bell.rotation.z*=still
        r.tongue.rotation.z*=still
        if r.palms.slip:r.palms.slip.set_shader_parameter("brush",1.-still)
    if reach>.001:reach_for(r,reach,air-.217)
    if not tap and air>.153 and result<.009:
        brush(r,1.)
        if r.palms.slip:r.palms.slip.set_shader_parameter("brush",.0)
    if air>.631:
        age=-1.
        if r.palms.slip:r.palms.slip.set_shader_parameter("brush",.0)
        reach=.0
        girl.crouch=.0

func free_leap(r,dt):
    var h=r.g.hero
    var girl=h.body
    var may=not h.grounded and h.glide<.05 and not h.do_glide and h.skyhook.arm<.1 and not girl.desired_load and h.clearance>.08 and h.time_off<.46
    var target=point(r)
    var wrist=girl.to_global(girl.bone("ArmL").origin)
    var dist=target.distance_to(wrist)
    var goal=.0
    if may and dist<.827 and girl.to_local(target).z>-.03:
        goal=(1.-smoothstep(.462,.827,dist))*(1.-smoothstep(.334,.492,h.time_off))
    reach=move_toward(reach,goal,dt*(4.98 if goal>reach else 4.41))
    if reach>.0001 and h.skyhook.arm<.099:
        reach_for(r,reach)
        if left<1.14 and reach>.991 and result<.006:
            var push=-1. if h.velocity.x<-.22 else 1.
            brush(r,push)

func tick(r,dt):
    var g=r.g
    if g.mode=="chime" or not g.book.rang:return
    if left>.0:sway(r,dt)
    if waiting>.0:
        waiting-=dt
        if waiting<=.0 and g.mode in ["field","photo","garden","cycle"]:
            answers+=1
            g.sound.play("horn",-11.,.973)
            if g.pets.cat.position.distance_to(r.bell.global_position)<5.83:
                g.pets.listen=1.36
                g.pets.source=g.town.ferry.global_position+Vector3.UP*2.71
    if g.mode!="field":
        if age>=.0:
            age=-1.
            g.hero.body.crouch=.0
            if r.palms.slip:r.palms.slip.set_shader_parameter("brush",.0)
        reach=.0
        return
    if age>=.0:hop(r,dt)
    elif reach>.0 or (not g.hero.grounded and g.hero.body.position.distance_squared_to(r.bell.global_position)<12.):
        free_leap(r,dt)
