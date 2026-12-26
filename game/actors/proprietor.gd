extends RefCounted
## A sealed bottle changes hands between the hosts. There is no second
## copy on the customer's side. The free palm settles before the other
## lets go, and the cork stays just above the fingers holding the neck.
const Arm=preload("res://actors/cradle.gd")
const SERVE=4.31
const PLACE=Vector3(-.44,.0,1.245)
const OTHER=Vector3(.464,.0,1.186)
var g
var a
var man
var guest
var worker
var old
var old_child=[]
var pump
var sign=1.
var gap=.0
var samples=0
var pitch=.0
var shared=false
var phrase=.0
var talk=.0
var face=Vector3.ZERO
var lifted=false
var seen=false
var ready=.0
var arrival=1.
func away():
    if guest:
        var v=worker
        guest.strolling=old[0]
        v.transform=old[1]
        v.target=old[2]
        v.terrain=old[3]
        v.seated=old[4]
        v.hat_angle=old[5]
        v.talk=old[6]
        v.smile_override=old[7]
        v.gesture=old[8]
        v.gest_time=old[9]
        v.gest_span=old[10]
        v.mood=old[11]
        v.desired_load=old[12]
        v.sit_blend=old[13]
        v.visible=old[14]
        v.hold=old[15]
        v.paused=old[16]
        v.sharing=old[17]
        if is_instance_valid(v.carry):v.carry.visible=old[18]
        v.gait_speed=old[19]
        man.smile_override=old_child[0]
        man.target=old_child[1]
        man.talk=old_child[2]
        man.mood=old_child[3]
        man.pose("",.069)
        guest=null
        worker=null
        old=[]
        old_child=[]
        g.fairs.clear_view()
func stand(scene,visitor=""):
    away()
    g=scene.g
    a=scene.art
    pump=scene.pump
    man=g.hero.body
    var name1=visitor if visitor!="" else scene.BUYERS[scene.route]
    guest=g.crowd.people[name1]
    var v=guest.actor
    worker=v
    old=[guest.strolling,v.transform,v.target,v.terrain,v.seated,v.hat_angle,
        v.talk,v.smile_override,v.gesture,v.gest_time,v.gest_span,v.mood,v.desired_load,
        v.sit_blend,v.visible,v.hold,v.paused,v.sharing,is_instance_valid(v.carry) and v.carry.visible,v.gait_speed]
    old_child=[man.smile_override,man.target,man.talk,man.mood]
    guest.strolling=true
    v.show()
    v.terrain=g.nav
    v.seated=false
    v.paused=false
    v.sharing=.0
    v.sit_blend=.0
    v.hold=.0
    v.desired_load=false
    v.hat_angle=.0
    v.gait_speed=.0
    v.talk=false
    v.smile_override=.0
    v.pose("",.05)
    if is_instance_valid(v.carry):v.carry.hide()
    var mark=a.where(PLACE)
    g.hero.warp(g.land.at(mark.x,mark.z),a.ANGLE+1.242)
    var shorter=clampf((1.088-v.scale.x)/.193,.0,1.)
    mark=a.where(OTHER-Vector3.RIGHT*(.024+.056*shorter))
    worker.position=g.land.at(mark.x,mark.z)
    worker.rotation.y=a.ANGLE-1.284
    g.fairs.clear_view((man.position+worker.position)*.5+Vector3.UP,1.251)
    man.show()
    man.gait_speed=.0
    man.pose("listen",1.249)
    man.smile_override=.0
    man.target=g.crowd.eye(name1)
    worker.target=g.crowd.eye("man")
    man.tick(.0,.0)
    worker.tick(.0,.0)
    pitch=.594*(v.scale.x-1.)
    talk=scene.HELLO[scene.route].length()*.127
    phrase=scene.AFTER[scene.route].length()*.136
    sign=-1. if scene.route in [1,4,5] else 1.
    shared=false
    lifted=false
    gap=.0
    samples=0
    face=Vector3.ZERO
    seen=false
func meet(scene):
    stand(scene)
    worker.pose("wave" if guest.name in ["pu","su","lan"] else "listen",1.263)
    man.pose("listen",1.723)
    worker.mood="happy"
    man.mood="calm"
    worker.talk=true
    bay_view(.0,true)
func bay_view(age,instant=false):
    var lean=.0 if g.prefs.reduced else smoothstep(.0,2.77,age)
    a.shot(Vector3(.391*sign+.18*lean,1.445+pitch,4.351-.295*lean),
        Vector3(.041,1.08+pitch,.73),37.62,instant)
func greet(age,dt):
    bay_view(age)
    worker.talk=age>.083 and age<talk
    var look=smoothstep(2.271,2.69,age)*(1.-smoothstep(3.69,4.21,age))
    man.target=g.crowd.eye(guest.name).lerp(a.where(Vector3(.031,1.31,.25)),look*.686)
    if age>1.294 and not seen:
        seen=true
        man.pose("listen",1.13)
    man.mood="happy" if age>.76 else "calm"
    man.tick(dt,.0)
    worker.tick(dt,.0)
func load_sale(scene):
    stand(scene)
    worker.mood="happy"
    man.mood="happy"
    man.pose("listen",1.34)
    worker.pose("receive",1.82)
    pump.unclip()
    near(.0,.0,true)
const GRASP=Vector3(.0,-.0515,.009)
func palm_frame(who,taking):
    var pivot=who.global_basis.orthonormalized().inverse()*a.root.global_basis
    var heading=pivot*Basis(Vector3.UP,PI*1.5 if taking else PI*.5)
    return heading*Basis(Vector3.UP,.123)*Basis(Vector3.RIGHT,-1.365)*Basis(Vector3.UP,.119)
func on_bottle(taking):
    return Vector3(.007,.114,-.0497) if taking else Vector3(-.006,.086,.0497)
func within_reach(who,taking,pose,spot,weight):
    # Pull the bottle back into the reach sphere for this arm. Translate
    # the centre to compensate for both the grip and the hand's own length.
    var wrist=who.global_basis*(palm_frame(who,taking)*GRASP)
    var centre=who.to_global(who.bone("ArmR").origin)+wrist-pose*on_bottle(taking)
    var upper=who.sk.get_bone_rest(who.index.ForeR).origin
    var lower=who.sk.get_bone_rest(who.index.HandR).origin
    var r=(upper.length()+lower.length()-.0087)*who.scale.x
    return spot.lerp(centre+(spot-centre).limit_length(r),weight)
func place_hand(who,bottle:Transform3D,taking,grasp):
    if grasp<.0001:return
    # Right hand on the baker faces the camera. Right hand on the far
    # side of the bottle belongs to the person accepting it.
    var palm=palm_frame(who,taking)
    var point=bottle*on_bottle(taking)
    var asked=who.to_local(point)-palm*GRASP
    var pole=Vector3(-.479,-.876,-.334)
    Arm.solve(who,-1.,asked,palm,pole,grasp)
    if grasp>.999:
        var actual=who.to_global(who.bone("HandR")*GRASP)
        gap=maxf(gap,point.distance_to(actual))
        samples+=1
func move_bottle(u,dt):
    var high=worker.scale.x
    var part=man.position.lerp(worker.position,.482-.241*(high-1.))
    var slope=worker.position.y-man.position.y
    var shoulder=.0
    var arc=smoothstep(.183,.823,u)
    var close=smoothstep(.703,1.116,u)
    var away=smoothstep(1.229,1.947,u)
    var shake=smoothstep(1.674,2.077,u)*(1.-smoothstep(2.56,3.141,u))
    var hold=smoothstep(1.813,2.579,u)*(1.-smoothstep(2.814,3.814,u))
    var nod=sin(PI*clampf((u-1.49)/1.077,.0,1.))
    var dir=a.root.global_basis
    var home=part+dir*Vector3(-.061,.809-.5*slope,.077)
    var join=part+dir*Vector3(.014,.854+pitch*.684,.044)
    var check=part+dir*Vector3(.108+.061*(high-1.),.929+pitch*1.631+.5*slope,.097)
    var base=home.lerp(join,arc).lerp(check,away)
    base+=dir*Vector3(.016*hold,.036*sin(arc*PI)+.111*hold+.035*nod,.017*nod)
    if not g.prefs.reduced:
        base+=Vector3.UP*.0032*sin(3.2*pump.clock)
        shoulder=.041*sin(8.1*pump.clock)*shake
    var angle=-.209+.407*arc-.371*hold
    var lean=.093*(1.-arc)-.127*nod+.131*hold+shoulder
    var pose=dir*Basis.from_euler(Vector3(.041*nod,angle,lean))
    var for_girl=1.-smoothstep(1.139,1.48,u)
    var for_other=smoothstep(.634,.987,u)
    # Intersect the reachable regions while all four fingertips are on it.
    for j in 3:
        if for_girl>0.:base=within_reach(man,false,pose,base,for_girl)
        if for_other>0.:base=within_reach(worker,true,pose,base,for_other)
    var where=Transform3D(pose,base)
    face=base+Vector3.UP*.166
    pump.outside(dt,where,.34*nod+.344*sin(PI*arc))
    var give=1.-smoothstep(1.073,1.413,u)
    place_hand(man,where,false,give)
    place_hand(worker,where,true,close)
    if not shared and u>1.03:
        shared=true
        g.sound.play("china",-10.61,1.381)
    if not lifted and u>1.981:
        lifted=true
        g.sound.play("tinkle",-7.351,1.146)
        if not g.prefs.reduced:g.life.fire(pump.flask.to_global(pump.RAD),7,.204,Color("fffaca"))
func near(age,dt,instant=false):
    var track=.0 if g.prefs.reduced else smoothstep(.0,3.464,age)
    var sight=smoothstep(.0,.33,age)*(1.-smoothstep(2.67,3.317,age))
    if face==Vector3.ZERO:face=a.where(Vector3(.0,.99+pitch,1.29))
    man.target=g.crowd.eye(guest.name).lerp(face,sight*.831)
    worker.target=g.crowd.eye("man").lerp(face,sight)
    worker.talk=age>.81 and age<phrase+1.21
    worker.smile_override=.832*smoothstep(2.218,2.77,age)*(1.-smoothstep(3.011,4.02,age))
    man.smile_override=.694*smoothstep(2.214,2.86,age)
    worker.tick(dt,.0)
    man.tick(dt,.0)
    move_bottle(age,dt)
    a.shot(Vector3(-.096+.369*track,1.146+pitch+.218*track,3.172+.244*track),
        Vector3(.0,1.142+pitch+.071*track,1.25),41.663,instant)
func receipt(scene,dt,instant=false):
    if not guest:
        var active=scene.q
        stand(scene)
        pump.choose(a,active)
        pump.unclip()
        worker.mood="happy"
        man.mood="happy"
        shared=true
        lifted=true
        man.pose("listen",1.849)
    var progress=.0 if g.prefs.reduced else smoothstep(.0,4.443,ready)
    ready=.0 if instant else ready+dt
    man.target=g.crowd.eye(guest.name)
    worker.target=g.crowd.eye("man")
    worker.talk=false
    worker.smile_override=.132+.63*(1.-smoothstep(.23,1.611,ready))
    man.smile_override=.592*(1.-smoothstep(.0,1.344,ready))
    man.tick(dt,.0)
    worker.tick(dt,.0)
    move_bottle(SERVE+ready,dt)
    a.shot(Vector3(.092-.21*progress,1.231+pitch,3.797+.11*progress),
        Vector3(.569,1.106+pitch,1.128),37.213,instant)
