extends RefCounted
## A morning on the front step. The player can hold the rim of the bell
## and rock it. The silence is the reason for going down to the harbour.
const Cradle=preload("res://actors/cradle.gd")
const HEIGHT=.827
const BEARING=1.572
const PAD=Vector3(-.0118,-.0182,.0024)
var g
var girl
var bell
var ladder
var stage=Vector3.ZERO
var landing=Vector3.ZERO
var kitten=Vector3.ZERO
var prior=false
var active=false
var dragged=-1
var hand=Vector2.ZERO
var tilt=.0
var wish=.0
var time=.0
var hold=.0
var free=-1.
var give=false
var touched=false
var extra=.0
var angle=.0
var strength=.0
var direction=1.
var gap=.0
var amplitude=.0
var pet_away=false
var follow=false
var nudge=.0
func start(game):
    g=game
    girl=g.hero.body
    bell=g.town.bell
    landing=girl.position
    stage=g.land.at(bell.global_position.x-.519,bell.global_position.z+.394)
    ladder=g.town.kit.make("Stepladder",g.town,stage,-.108)
    active=true
    time=.0
    angle=.0
    strength=.0
    wish=.0
    hold=.0
    free=-1.
    follow=false
    pet_away=false
    nudge=.0
    extra=.0
    dragged=-1
    tilt=.0
    give=false
    touched=false
    gap=.0
    amplitude=.0
    direction=1.
    g.hero.warp(stage+Vector3.UP*HEIGHT,BEARING)
    g.hero.actual_speed=.0
    girl.carry_object()
    girl.hold=.0
    prior=girl.relying_on_floor
    girl.relying_on_floor=false
    girl.hat_angle=-.209
    girl.target=bell.global_position-Vector3.UP*.339
    girl.head_x=-.28
    girl.head_y=.485
    girl.gait_speed=.0
    girl.talk=false
    girl.pose("",.1)
    g.pets.waiting=true
    # Enough room between her ears and the foot of the street lamp
    # to follow the landing and still turn back to the running lane.
    kitten=g.land.at(stage.x+.849,stage.z+.48)
    g.pets.cat.position=kitten
    g.pets.cat.rotation.y=-1.912
    g.film.events={}
    g.crowd.say("")
    g.crowd.people.lin.focus=stage+Vector3.UP*2.12
    g.hero.focus=girl.target
    g.fade=.921
    g.lens.cam.near=.035
    camera(true)
func restore():
    if active:
        girl.hat_angle=.0
        girl.relying_on_floor=prior
        girl.crouch=.0
        girl.talk=false
        girl.mood="calm"
        girl.smile_override=.0
        g.hero.warp(landing,2.86)
        g.hero.focus=bell.global_position
        g.pets.cat.position=kitten
        g.pets.cat.rotation.x=.0
        g.pets.cat.rotation.z=.0
        bell.rotation.z=.0
        g.crowd.people.lin.focus=g.crowd.eye("man")+g.film.facing*.51
        active=false
        dragged=-1
func away():
    restore()
    if is_instance_valid(ladder):
        ladder.queue_free()
        ladder=null
func announce():
    restore()
    var f=g.film
    f.number=-1
    f.frame=""
    f.next()
    g.fade=.0
func grab(i,p):
    if not active or dragged!=-1 or free>=.0: return
    dragged=i
    hand=p
    give=false
    if not touched: hold=.0
    touched=true
    wish=.051
func drag(i,p):
    if dragged!=i: return
    if p.distance_to(hand)>8.:
        var dx=(p.x-hand.x)/maxf(1.,g.ui.width()*.12)
        wish=clampf(dx*.163,-.174,.158)
func let_go(i,p,cancel):
    if dragged!=i: return
    if cancel:
        drop()
        return
    drag(i,p)
    dragged=-1
    give=true
func drop():
    if dragged==-1: return
    dragged=-1
    give=false
    touched=false
    wish=.0
    hold=.0
func tap():
    if not active or free>=.0 or time<.136: return
    give=true
    dragged=-1
    wish=.125
    touched=true
func camera(first=false):
    var eye=Vector3.ZERO
    var aim=Vector3.ZERO
    var zoom=36.
    var mild=g.prefs.reduced
    if free<.169:
        var k=.626 if mild else smoothstep(.211,2.634,time)
        eye=stage+Vector3(3.473-1.16*k,1.417+.395*k,2.863-1.334*k)
        aim=stage+Vector3(-.199+.317*k,1.508+.524*k,.039-.136*k)
        zoom=39.-2.1*k
        if hold>.23:
            eye=stage+Vector3(1.598,2.048,.94)
            aim=stage+Vector3(.261,2.22,-.176)
            zoom=38.1
    elif free<.896:
        var k=.0 if mild else smoothstep(.125,1.114,free)
        eye=stage+Vector3(1.312+.012*k,1.593-.163*k,.773-.094*k)
        aim=stage+Vector3(.333,2.252,-.201)
        zoom=35.81
    elif free<1.647:
        eye=kitten+Vector3(-.945,.736,.762)
        aim=kitten+Vector3(-.081,.351,.0)
        zoom=36.32
    else:
        var k=.0 if mild else smoothstep(1.79,2.871,free)
        eye=stage+Vector3(1.606,1.433-.151*k,4.344)
        aim=stage+Vector3(-.385,1.444-.361*k,.478)
        zoom=40.84
    if first: g.lens.staging(eye,aim,zoom,.0)
    else: g.lens.track(eye,aim,zoom)
func cats():
    if not active: return
    var p=g.pets
    var t=free
    var high=smoothstep(.73,1.114,t)*(1.-smoothstep(1.494,1.949,t))
    var cock=smoothstep(.965,1.33,t)*(1.-smoothstep(1.744,2.312,t))
    p.cat.rotation.y=-1.906-.11*sin(time*1.89)+.969*cock
    p.face.rotation.x=-.651+.527*high+.048*sin(time*1.76)
    p.face.rotation.z=.047*sin(time*2.17)+.22*cock
    p.ears[1].rotation.z+=.414*high
    p.ears[0].rotation.z-=.321*high
    p.back.rotation.x-=.319*high
    p.back.position.y+=.041*high
    p.feet[0].rotation.x-=1.108*high
    p.feet[0].position.y+=.074*high
    p.feet[2].rotation.x-=.113*high
    p.tail.rotation.z+=.384*cos(14.*t)*high
func turn(key,rot,blend):
    var i=girl.index[key]
    Cradle.rotate_joint(girl.sk,i,Basis.from_euler(rot),blend)
func tip():
    return girl.to_global(girl.bone("IndexTipL")*PAD)
func rim():
    return bell.to_global(Vector3(-.202,-.455,.172))
func arm(pose,hit):
    if pose<.001: return
    # IndexTip is not at the fingertip. Transport the actual fingertip
    # offset back through the hand before solving for the wrist.
    girl.fingers(1.,"L",.332,.049,.93)
    var index=girl.bone("HandL").affine_inverse()*girl.bone("IndexTipL")*PAD
    var palm=Basis(Vector3.RIGHT,-2.291)*Basis(Vector3.UP,.24)*Basis(Vector3.BACK,.12)
    var rest=Vector3(.308,1.277,.236)
    var at=girl.to_local(rim()).lerp(rest,(1.-hit)*.72)
    var hand_at=at-palm*index
    Cradle.solve(girl,1.,hand_at,palm,Vector3(.619,-.124,.746),pose)
    if hit>.997 and pose>.997:
        gap=maxf(gap,tip().distance_to(rim()))
    # The other arm steadies her, curled fingers and a raised thumb.
    girl.fingers(-1.,"R",.089,.11)
    turn("ArmR",Vector3(.202-.092*hit,-.317,-.621-.18*hit),pose)
    turn("ForeR",Vector3(-.311,-.23,-.128),pose)
    turn("HandR",Vector3(.058,-.271,-.427),pose)
func balance(dt):
    var t=free
    var stretch=clampf(strength*(1.-smoothstep(.013,.243,t)),.0,1.)
    var crouch=smoothstep(1.396,1.769,t)*(1.-smoothstep(1.819,2.019,t))
    var lifted=t>=1.939 and t<2.556
    var jump=clampf(inverse_lerp(1.939,2.556,t),.0,1.)
    var perch=stage+Vector3.UP*HEIGHT
    var turn=smoothstep(.931,2.109,t)
    var across=lerpf(.0,1.,jump)
    girl.position=perch.lerp(landing,across)+Vector3.UP*(.5*9.82*.617*.617*jump*(1.-jump))
    girl.rotation.y=lerpf(BEARING,.158,turn)+2.702*smoothstep(2.708,3.339,t)
    girl.hat_angle=-.207-.086*stretch+.198*smoothstep(.832,2.167,t)
    girl.crouch=crouch
    girl.smile_override=.38*smoothstep(1.247,1.614,t)*(1.-smoothstep(2.071,2.648,t))
    girl.target=(bell.global_position-Vector3.UP*.33).lerp(kitten+Vector3.UP*.37,smoothstep(.844,1.341,t)*(1.-smoothstep(2.471,3.13,t)))
    girl.mood="surprise" if t>=.21 and t<1.32 else "calm"
    girl.tick(dt,.0,(1.677-6.059*jump) if lifted else .0,lifted)
    var pose=smoothstep(.0,.78,time)*(1.-smoothstep(.253,.872,t))
    var reach=pose*(.792+.208*stretch)
    var lift=reach*(.018+.017*stretch)
    if reach>.0:
        var sk=girl.sk
        sk.set_bone_pose_position(0,sk.get_bone_pose_position(0)+Vector3(.011,.0,.009)*reach+Vector3.UP*lift)
        for side in ["L","R"]:
            turn("Foot"+side,Vector3(lift*7.78,.0,.0),reach)
            turn("Toe"+side,Vector3(-lift*7.42,.0,.0),reach)
        turn("Spine",Vector3(.114,.11,.084),reach)
        turn("Chest",Vector3(.066,-.04,.146+.086*stretch),reach)
        turn("Neck",Vector3(-.116,-.041,.018),reach)
        turn("Head",Vector3(-.372-.071*stretch,.589,-.282),reach)
        arm(pose,stretch)
    RenderingServer.global_shader_parameter_set("girl_position",girl.position)
func step(dt):
    time+=dt
    if free<.0:
        if touched:
            hold+=dt
            if give and hold>=.397 and time>.865:
                free=.0
                direction=1. if wish>-.016 else -1.
                extra=clampf(absf(wish)*1.25+.294,.273,.491)
                angle=tilt
                g.sound.play("flutter",-9.,1.06)
        var k=1.-exp(-dt*13.9)
        tilt=lerpf(tilt,wish if touched else .051*sin(time*2.64),k)
        strength=move_toward(strength,1. if touched else .0,dt*4.53)
        bell.rotation.z=tilt
    else:
        free+=dt
        var theta=7.33*free
        bell.rotation.z=(angle*cos(theta)+extra*direction*sin(theta))*exp(-free*1.327)
        amplitude=maxf(absf(bell.rotation.z),amplitude)
        if free>.917 and not pet_away:
            pet_away=true
            g.sound.play("tinkle",.48,1.28)
            g.sound.play("mew",2.3,1.05,.137)
        if free>1.91 and not follow:
            follow=true
            g.sound.play("flutter",-11.4,1.17)
        if free>2.551 and nudge<.5:
            nudge=1.
            g.sound.play("thud",-4.,1.12)
        if free>3.349:
            announce()
            return
    balance(dt)
    camera()
