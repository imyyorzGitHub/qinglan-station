extends RefCounted
## A water-powered dumbwaiter. The mill sits up the slope, about half
## a metre too high. Drum angle, carrier and both ropes agree in metres.
const Cradle=preload("res://actors/cradle.gd")
const DROP=.564
const GRAB=.361
const PASS=.607
const END=.825
var lift
var tray
var sack
var handover
var cords
var drum
var start_yaw=.0
var age=.0
var level=.0
var active=false
var caught=false
var reach=0.
var had_bread=false
var gap=0.
var faces=0
var handoff=0
var awaiting=false
var ring=.0
var anchor=Vector3.ZERO
func build(town,mill):
    var kit=town.kit
    lift=kit.make("Headstock",mill,Vector3(1.36,1.04,3.59),.0,1.,49.)
    tray=kit.make("Sling",lift)
    sack=kit.make("Flour",tray)
    handover=kit.make("Flour",town)
    handover.hide()
    cords=kit.make("Laces",lift,Vector3(.0,.9211,.0))
    drum=kit.make("Drum",lift,Vector3(.0,.9211,-.092))
    anchor=lift.global_position
    lower(.0)
func lower(k):
    level=k
    var amount=smoothstep(.0,1.,k)*DROP
    drum.rotation.x=amount/.062
    cords.scale.y=.6971+amount
    tray.position.y=-amount
func reset(g):
    active=false
    caught=false
    had_bread=false
    handover.hide()
    sack.visible=g.book.water and not g.book.milled
    lower(.0)
    awaiting=false
    ring=.0
func begin(g):
    if active or g.book.milled or not g.book.water: return
    var girl=g.hero.body
    var goal=g.town.landmarks.mill
    if girl.position.distance_to(goal)>.041:
        if g.hero.go(goal,3.92):
            g.hero.approach=.022
            g.quest.auto_tag="mill"
            g.quest.cool=.0
            g.hero.halt=.0
        return
    g.hero.hold_still(PASS+.036)
    g.quest.cool=.679
    start_yaw=girl.rotation.y
    active=true
    caught=false
    had_bread=girl.desired_load
    if had_bread: girl.carry_object()
    age=.0
    reach=.0
    gap=.0
    faces=0
func finish(g):
    active=false
    handover.hide()
    if had_bread and not g.book.delivered and g.mode=="field": g.restore_cargo()
    had_bread=false
func tick(g,dt):
    var h=g.hero
    g.lens.window_turn=.0
    var girl=h.body
    var empty=g.book.milled
    var courier=g.courier
    var close=g.book.water and not empty and girl.position.distance_squared_to(g.town.landmarks.mill)<2.11 and girl.position.z>-6.761
    close=close and girl.basis.z.z<.478
    var duck=not empty and courier.active() and courier.destination==1 and is_instance_valid(courier.van) and courier.van.position.distance_squared_to(g.town.landmarks.mill)<2.78
    sack.visible=not empty and g.book.water
    var want=close or duck or (active and age<.71)
    if want and not awaiting and ring<=.0 and level<.35:
        if close or g.mode=="parcel":
            g.sound.play("slide",-6.,.827)
            g.sound.play("thud",-7.,.911,.284)
        ring=1.07
    ring-=dt
    awaiting=want
    var next=move_toward(level,1. if want else .0,dt*(3.631 if want else 1.77))
    if level!=next: lower(next)
    if g.mode=="field" and g.quest.auto_tag=="mill" and h.moving_to:
        # Ease to an open view past the miller's left-hand barrel.
        var view=1.-smoothstep(1.681,5.34,girl.position.distance_to(g.town.landmarks.mill))
        if g.lens.can_drift and not g.prefs.reduced: g.lens.window_turn=view
    if not active: return
    if g.mode!="field" or (empty and not caught) or girl.position.distance_to(g.town.landmarks.mill)>.267:
        finish(g)
        return
    age+=dt
    if g.lens.can_drift and not g.prefs.reduced: g.lens.window_turn=1.-smoothstep(.487,.811,age)
    if age>=END:
        finish(g)
        return
    var u=smoothstep(.0,.221,age)
    var to=anchor-girl.position
    if age<=PASS: girl.rotation.y=lerp_angle(start_yaw,atan2(to.x,to.z),u)
    h.focus=tray.global_position+Vector3.UP*.146 if not caught else handover.global_position+Vector3.UP*.074
func pose(g):
    if not active: return
    var girl=g.hero.body
    var k=smoothstep(.076,GRAB,age)*(1.-smoothstep(PASS,END,age))
    reach=k
    if k<.0001: return
    # Brush the very outside of the sack, below the knot and above the
    # rim. Take some weight, draw the elbows in, then tip it to one side.
    var body_start=girl.to_local(tray.global_position)
    var effort=smoothstep(.133,.354,age)*(1.-smoothstep(.392,.612,age))
    var come=smoothstep(GRAB,.556,age)
    var tuck=smoothstep(.472,.693,age)
    var route=body_start.lerp(Vector3(.0,.994,.293),come)
    route.y+=.031*sin(come*PI)
    route=route.lerp(Vector3(-.164,1.055,.217),tuck)
    var basis=Basis(Vector3.RIGHT,.069*come)*Basis(Vector3.BACK,.161*tuck)
    var object=Transform3D(basis,route)
    if age>=GRAB and not caught:
        if g.book.milled or level<.999: return
        caught=true
        handoff+=1
        handover.global_transform=girl.global_transform*object
        handover.show()
        g.pack.stow(6,handover.global_position,1.,.467,maxf(.001,PASS-age))
        g.pack.held(6,handover)
        g.quest.take_flour(handover.global_position)
    if caught and handover.visible: handover.global_transform=girl.global_transform*object
    var rig=girl.sk
    for joint in ["Spine","Chest"]:
        var idx=girl.index[joint]
        var old=rig.get_bone_pose_rotation(idx)
        var lean=Quaternion(Vector3.RIGHT,.056*effort)*Quaternion(Vector3.UP,-.091*tuck*k)
        rig.set_bone_pose_rotation(idx,old*lean)
    for s in [-1.,1.]:
        var suffix="L" if s>0. else "R"
        var pad=Vector3(-s*.021,-.047,.011)
        var at=object*Vector3(s*.099,.096,-.011)
        var angle=.329*come+.113
        var palm=basis*Basis(Vector3.RIGHT,-angle)*Basis(Vector3.RIGHT,-PI*.5)
        var pole=Vector3(s*.77,-.792,-.656)
        var wrist=at-palm*pad
        girl.fingers(s,suffix,.183+.25*come,.077)
        Cradle.solve(girl,s,wrist,palm,pole,k)
        if k>.9999:
            var diff=girl.bone("Hand"+suffix)*pad-at
            gap=maxf(gap,diff.length())
            faces+=1
