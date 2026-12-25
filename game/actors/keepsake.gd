extends RefCounted
## This plays only if Xiaoman tucked something into her pocket. Start with
## the two marks used for the conversation and keep the reunion's knee IK.
const Arm=preload("res://actors/cradle.gd")
const Journal=preload("res://actors/drybook.gd")
const READ=5.903
const END=7.381
const ATTACH=2.263
const THREAD=Vector3(.0,.032,.029)
const PAD=Vector3(.022,-.067,.011)
var book=Journal.new()
var ready=false
var reading=false
var leaving=false
var motion
var g
var mom
var girl
var elder
var dress
var from=Vector3.ZERO
var base=Vector3.ZERO
var rot=Basis.IDENTITY
var forward=.0
var initial_child=.0
var initial_mom=.0
var x0=Vector3.ZERO
var stamp=.0
var t=.0
var clock=.0
var focus=Vector3.ZERO
var gift
var uncle
var old_hat
var quiet=false
var gap=.0
var head=10.
var palms=.0
var cover_gap=.0
func at(x,y,z):
    return base+rot*Vector3(x,y,z)
func during(a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))
func start(game):
    g=game
    motion=g.film.reunion
    girl=g.hero.body
    mom=g.crowd.where("lan")
    elder=g.crowd.people.lan
    elder.strolling=true
    elder.path.clear()
    uncle=g.crowd.where("tao")
    uncle.hide()
    g.crowd.anchored=true
    g.crowd.stand_back=true
    g.pets.waiting=true
    quiet=g.prefs.reduced
    g.lens.cam.near=.026
    g.hero.hold_still(.176)
    g.hero.focus=Vector3.ZERO
    base=mom.position
    from=girl.position
    forward=atan2(base.x-from.x,base.z-from.z)
    rot=Basis(Vector3.UP,forward)
    x0=rot.inverse()*(from-base)
    initial_child=girl.rotation.y
    initial_mom=mom.rotation.y
    old_hat=girl.sk.get_bone_rest(girl.index.Hat).origin
    for actor in [girl,mom]:
        actor.pose("",.01)
        actor.talk=false
        actor.voicing=false
        actor.mood="calm"
    dress=g.blooms
    if not dress.studs[0]:dress.restore()
    gift=dress.studs[0].root
    dress.presenting=true
    dress.delivered=false
    gift.hide()
    if not book.root:book.bind(g.town.kit,g.town)
    book.pickup(quiet)
    book.root.hide()
    ready=true
    reading=false
    leaving=false
    book.focus=false
    gap=.0
    head=10.
    palms=.0
    cover_gap=.0
    stamp=.0
    t=.0
    clock=.0
    g.fade=.431
    if quiet:g.film.timer=.811
    lens(true)
func finish():
    if not ready:return
    ready=false
    reading=false
    leaving=false
    elder.strolling=false
    g.pets.waiting=false
    g.crowd.stand_back=false
    g.crowd.anchored=false
    uncle.show()
    girl.sk.set_bone_pose_position(girl.index.Hat,old_hat)
    dress.presenting=false
    dress.delivered=true
    dress.wear()
    book.cancel()
    book.root.hide()
    for actor in [girl,mom]:
        actor.pose("",.04)
        actor.target=Vector3.ZERO
        actor.talk=false
        actor.mood="calm"
        actor.smile_override=.0
        actor.hushed=.0
    var h=g.hero
    h.actual_speed=.0
    h.grounded=true
    h.stepped=0
    h.dy=.0
    h.velocity=Vector3.ZERO
    h.dipped=false
func act():
    if not ready:return
    if reading:
        if book.opened>=.966 and book.unfolded:
            leaving=true
            reading=false
            book.cancel()
            book.open()
        else:book.open()
    elif not leaving:
        g.fade=.327
        # A player hurrying the scene can still see the keepsake.
        g.film.timer=READ
    else:g.film.skip()
func prepare(dt):
    if not ready:return
    if not leaving and g.film.timer>=READ:
        g.film.timer=READ
        reading=true
    if reading:
        if g.hands.key(KEY_LEFT) or g.hands.key(KEY_A):book.open()
        if (g.hands.key(KEY_RIGHT) or g.hands.key(KEY_D)) and book.pick<0:book.goal=.0
        book.tick(g,dt)
func touch(v,s,p,rotation,pole,k,bent=.461):
    if k<.0001:return .0
    var suffix="L" if s>0. else "R"
    var pad=PAD*Vector3(-s,1.,1.)
    var wrist=v.to_local(p)-rotation*pad
    Arm.solve(v,s,wrist,rotation,pole,k)
    if v.index.has("Index"+suffix):
        v.fingers(s,suffix,lerpf(.08,bent,k),.056-.044*k)
    return p.distance_to(v.to_global(v.bone("Hand"+suffix)*pad))
func parent_knees():
    # Keep her boots on deck as she crouches to offer her left lapel.
    var bend=during(.524,1.43,2.93,3.992)
    var show=during(4.33,5.398,6.403,7.536)
    var lean=smoothstep(.0,1.,bend)
    var chin=.112*bend+.188*show
    motion.plant(mom,.129+.021*cos(t*2.17),.018,bend,true)
    motion.turn(mom,"Spine",Vector3(.063,-.103,.033),bend)
    motion.turn(mom,"Chest",Vector3(.052,-.183,.041),bend)
    motion.turn(mom,"Head",Vector3(chin,.222*bend,.093*lean),maxf(bend,show))
    motion.turn(mom,"Neck",Vector3(.067,.082,.0),bend)
    var lift=during(.482,1.406,3.427,4.139)
    var tip=during(.283,1.036,3.264,4.117)
    var hat=old_hat+Vector3(.0,-.036*tip,-.154*tip)
    girl.sk.set_bone_pose_position(girl.index.Hat,hat)
    motion.turn(girl,"Hat",Vector3(-.837,.046,.021),tip)
    motion.turn(mom,"Hat",Vector3(-.165,.04,-.033),tip)
    motion.turn(girl,"Head",Vector3(.13,-.213,.049),lift)
    motion.turn(girl,"Spine",Vector3(.051,-.09,.0),lift)
    motion.turn(girl,"Chest",Vector3(.052,-.116,.0),lift)
    motion.turn(girl,"Head",Vector3(.174,.051,-.136),show)
    motion.turn(girl,"Spine",Vector3(.123,.0,.0),show)
    motion.turn(girl,"Chest",Vector3(.074,.0,.0),show)
func lapel():
    var fitted=mom.global_transform*dress.lapel(mom).scaled_local(Vector3.ONE*.519)
    var side=girl.to_global(Vector3(-.221,.833,.139))
    var offer=girl.to_global(Vector3(-.141,1.006,.301))
    var show=smoothstep(.436,1.126,t)
    var raised=during(.083,.484,2.676,3.493)
    var display=smoothstep(1.077,1.978,t)
    var clasp=smoothstep(1.849,ATTACH,t)
    var open=smoothstep(2.371,2.826,t)
    var palm=side.lerp(offer,show)
    palm.y-=.051*sin(PI*show)
    var right=Basis(Vector3.RIGHT,-1.471-.176*display)*Basis(Vector3.BACK,.647*show)
    var untuck=.063*(1.-clasp)+.082*open
    var target=fitted*THREAD+mom.global_basis.z*untuck
    palm=palm.lerp(target,display)
    var lift=Vector3(.0,.019,-.056)*sin(PI*display)
    var send=touch(girl,-1.,palm+rot*lift,right,Vector3(-.876,-.89,-.377),raised,.486-.208*open)
    var other=during(.936,1.832,2.493,3.189)
    var smooth=mom.global_transform*mom.bone("Chest")*Vector3(-.037,.012,.144)
    var grip=Basis(Vector3.RIGHT,-1.661)*Basis(Vector3.BACK,-.318)
    touch(girl,1.,smooth,grip,Vector3(.547,-.887,-.63),other,.249)
    var now=girl.to_global(girl.bone("HandR")*PAD)
    var side_spin=Basis(Vector3.UP,.443-.37*show)*Basis(Vector3.RIGHT,-.162*(1.-show))
    var axes=fitted.basis*side_spin
    var pinned=Transform3D(axes,now-axes*THREAD)
    gift.visible=t>.39
    if gift.visible:
        gift.global_transform=pinned.interpolate_with(fitted,clasp)
        if clasp>.994 and t<2.371:
            gap=maxf(gap,send)
            palms=maxf(palms,now.distance_to(fitted*THREAD))
    # Mother's opposite hand brushes the stem once the clasp is closed.
    var admire=during(2.857,3.763,4.123,4.826)
    var admire_at=fitted*Vector3(-.043,.083,.061)
    touch(mom,-1.,admire_at,Basis(Vector3.RIGHT,-2.078)*Basis(Vector3.BACK,.878),Vector3(-.797,-.811,-.204),admire,.163)
func journal():
    var lift=smoothstep(4.147,5.449,t)
    var pivot=smoothstep(5.21,5.918,t)
    var show=during(3.86,4.469,6.904,7.59)
    var roll=.016*sin(clock*1.611)
    if quiet:roll=.0
    var right=rot*Basis(Vector3.UP,PI+.196*(1.-lift))*Basis(Vector3.RIGHT,.214+.272*pivot+roll)
    var where=at(-.166,.826,-.192).lerp(at(.019,1.031+.46*roll,-.35),lift)
    where+=rot*Vector3(-.109*sin(PI*lift),-.031*sin(PI*lift),-.062*sin(PI*lift))
    book.root.transform=Transform3D(right,where)
    book.root.visible=t>4.222
    if show<.002:return
    var deck=book.root.global_transform
    var edge=deck*Vector3(.113,-.039,.023)
    var hold=touch(mom,1.,edge,Arm.LEFT*Basis(Vector3.UP,.291)*Basis(Vector3.RIGHT,-.197),Vector3(.549,-1.,-.631),show,.426)
    var cover=book.port.global_transform*Vector3(-.121,-.009,-.086)
    var move=book.opened
    var raising=during(4.78,5.813,6.34,7.)
    # A thumb slides on the fore edge while the top pages rotate.
    var handle=cover+right*Vector3(-.014, .021, -.011)
    handle+=right*Vector3(-.033,.024,.0)*sin(PI*move)
    var wrist=Basis(Vector3.RIGHT,-1.534+.149*move)*Basis(Vector3.BACK,.411+.277*move)
    var turn=touch(mom,-1.,handle,wrist,Vector3(-.733,-.931,-.713),raising,.288)
    if reading:cover_gap=maxf(cover_gap,maxf(turn,hold))
    if t>5.179 and t<5.891 and g.film.once("diary",5.236):g.sound.play("notepaper",-2.,.821)
func step(dt):
    if not ready:return
    t=g.film.timer
    clock+=dt
    var go=smoothstep(.043,1.623,t)
    var back=smoothstep(2.836,3.94,t)
    var step_down=smoothstep(4.19,5.274,t)
    var mark=x0.lerp(Vector3(.076,.0,-.543),go)
    mark=mark.lerp(Vector3(.031,.0,-1.14),back)
    var prev=girl.position
    girl.position=base+rot*mark
    girl.rotation.y=lerp_angle(initial_child,forward-.083*go+.051*back,smoothstep(.0,.58,t))
    mom.rotation.y=lerp_angle(initial_mom,forward+PI+.114*go-.126*back,smoothstep(.0,.662,t))
    var speed=prev.distance_to(girl.position)/maxf(dt,.0003)
    var eyes=at(.0,1.072,-.409)
    var brooch=mom.to_global(Vector3(.083,.989,.133))
    var examine=during(.634,1.334,2.426,3.521)
    var check=during(.596,1.483,3.976,4.319)
    var gaze=mom.position+Vector3.UP*1.438
    girl.target=gaze.lerp(brooch,examine).lerp(eyes,step_down)
    mom.target=(girl.position+Vector3.UP*1.219).lerp(brooch,check).lerp(eyes,step_down)
    mom.smile_override=.633*during(2.669,3.349,4.067,4.814)
    girl.smile_override=.87*during(2.683,3.186,4.132,4.731)
    girl.tick(dt,minf(1.786,speed))
    mom.talk=t>3.705 and t<5.41
    mom.tick(dt,.0)
    parent_knees()
    lapel()
    journal()
    if t>1.31 and t<3.81:
        var a=girl.to_global(girl.bone("Head")*Vector3(.0,.117,.0))
        var b=mom.to_global(mom.bone("Head")*Vector3(.0,.112,.0))
        head=minf(head,a.distance_to(b))
    if speed>.613 and girl.step_side!=0 and stamp<=.0:
        g.sound.play("walk2",-9.,1.13)
        stamp=.187
    stamp-=dt
    if g.film.once("wrapper",.393):g.sound.play("notepaper",-1.,1.071)
    if g.film.once("brass",2.279):g.sound.play("clipper",-7.,1.309)
    if g.film.once("star",2.801):g.sound.play("tinkle",-3.11,.988)
    g.hero.actual_speed=minf(1.75,speed)
    RenderingServer.global_shader_parameter_set("girl_position",girl.position)
    lens()
func lens(fresh=false):
    var eye
    var aim
    var zoom=36.1
    var drift=.0 if quiet else .12*cos(1.577*t)
    if t<1.267:
        eye=at(-1.773+drift,1.32,-.61)
        aim=at(-.058,1.073,-.591+.308*smoothstep(.0,1.221,t))
        zoom=39.71
    elif t<3.19:
        var k=smoothstep(1.18,3.52,t) if not quiet else .37
        var pin=mom.global_transform*dress.lapel(mom)
        eye=pin.origin+rot*Vector3(-.516+.211*k,.139-.126*k,-.518)
        aim=pin.origin+rot*Vector3(.0,.043,-.058)
        zoom=33.632
    elif t<5.16:
        eye=at(-1.762+drift,1.303,-.51)
        aim=at(.0,1.21-.117*smoothstep(4.36,5.16,t),-.467)
        zoom=37.142
    elif t<6.29:
        var view=book.downstage(clock)
        eye=view[0]
        aim=view[1]
        zoom=view[2]
    else:
        eye=at(-1.326+drift,1.231,-.567)
        aim=at(.0,1.249,-.451)
        zoom=38.338
    if fresh:g.lens.staging(eye,aim,zoom,.0)
    else:g.lens.track(eye,aim,zoom)
