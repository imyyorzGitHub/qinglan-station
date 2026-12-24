extends RefCounted
## Bifold shutters. The bottom rail slides in two vertical tracks, the
## centre hinge traces an arc and the two brass drums wind up the cords.
const ASSETS=preload("res://assets/props/awning.glb")
const GLASS=preload("res://shaders/paneglass.gdshader")
const Cradle=preload("res://actors/cradle.gd")
const HINGE=Vector3(.0,2.446,-.312)
const BAR=.701
const RUNG=Vector3(1.601,2.432,.336)
const EDGE=Vector3(.689,.997,.043)
const CHILD=Vector3(-1.251,.0,.427)
const ADULT=Vector3(1.197,.0,.429)
const SET=.897
const LET_GO=1.127
const FULL=4.838
const TRAVEL=1.194
var shutters=[]
var wheels=[]
var ropes=[]
var grips=[]
var root
var central
var actor
var parent
var pan
var active=false
var joined=false
var t=.0
var p=0.
var heave=.0
var reach=.0
var speed=1.
var tug=.0
var old={}
var start_angle=.0
var start
var pointer=-1
var origin
var hand_error=.0
var support_error=.0
var effects=[]
func setup(k):
    k.kit.read(ASSETS)
    root=Node3D.new()
    root.name="BellflowerSash"
    k.window_spot.add_child(root)
    root.global_position=k.window_pos
    var glass=ShaderMaterial.new()
    glass.shader=GLASS
    for key in ["Sashhead","Sashfoot"]:
        var leaf=k.kit.make(key,root)
        shutters.append(leaf)
        for piece in leaf.get_children():
            if piece.name=="Glass":
                piece.material_override=glass
                piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    central=k.kit.make("Sashtrack",root,HINGE)
    for i in 2:
        var d=i*2-1
        var spot=RUNG*Vector3(d,1.,1.)
        wheels.append(k.kit.make("Sashturn",root,spot))
        ropes.append(k.kit.make("Sashcord",root,spot+Vector3.BACK*.07))
        grips.append(k.kit.make("Sashpull",root,spot))
    position_bar(.0,.0,.0)
func position_bar(amount,dip,sway):
    p=amount
    var top=shutters[0]
    var low=shutters[1]
    top.position=HINGE
    var c=lerpf(.99967,.1234,p)
    var angle=acos(c)
    top.rotation.x=-angle
    low.position=top.transform*(Vector3.DOWN*BAR)
    low.rotation.x=angle
    for i in 2:
        var sign_x=i*2-1
        var paired=i==0 or joined
        var draw=dip if paired else .0
        var w=wheels[i]
        w.rotation.x=(-p*TAU*1.45+draw*1.813)*sign_x
        var y=1.291 if i==0 else 1.466
        y-=draw*(.455 if i==0 else .55)
        y+=.611*p*(1.-reach)
        y+=.039*sway
        var rope=ropes[i]
        var roll=-sign_x*sway*.043
        var length=w.position.y-y-.192
        rope.scale.y=maxf(.023,length)
        rope.rotation.z=roll
        grips[i].position=rope.position+Vector3.DOWN.rotated(Vector3.BACK,roll)*(length+.199)
        grips[i].rotation.z=roll
func rest(open):
    if active:return
    position_bar(open,.0,.0)
func start_window(g,tray):
    var k=g.galley
    var h=g.hero
    var v=h.body
    var i=g.crowd.people.lan
    active=true
    joined=g.book.home and g.book.day>=2
    parent=i.actor
    actor=v
    start=v.position
    start_angle=v.rotation.y
    g.lens.cam.near=.037
    g.town.cupboard.show()
    h.hold_still(.131)
    v.terrain=null
    h.focus=Vector3.ZERO
    pan=tray
    pan.reparent(k.layer,true)
    v.carry=null
    v.desired_load=true
    v.vessel="Pan"
    v.vessel_size=k.PAN_SIZE
    for plate in k.saucers:plate.hide()
    if joined:
        old={"transform":parent.transform,"terrain":parent.terrain,"target":parent.target,
            "visible":parent.visible,"strolling":i.strolling,"talk":parent.talk,"smile":parent.smile_override}
        parent.position=grounded(g,ADULT+Vector3(.0,.0,.18))
        parent.rotation.y=-1.082
        parent.terrain=null
        parent.visible=true
        parent.pose("wave",1.27)
        i.strolling=true
    # The family portrait and clock behind the sill are revealed by the lift.
    pointer=-1
    t=.0
    speed=1.
    reach=.0
    tug=.0
    heave=.0
    p=.0
    effects.clear()
    hand_error=.0
    support_error=.0
    g.gain_time=.0
    g.toast_time=.0
    g.fade=.487
    g.fairs.clear_view(root.global_position+Vector3.UP*1.26,1.725)
    step(g,.0)
func grounded(g,local):
    var at=root.to_global(local)
    return g.land.at(at.x,at.z)
func finish(g,skip=false):
    if not active:return
    active=false
    pointer=-1
    reach=.0
    position_bar(1.,.0,.0)
    var k=g.galley
    if is_instance_valid(pan):pan.free()
    pan=null
    for piece in k.saucers:piece.show()
    k.swing=1.
    k.move_awning()
    var h=g.hero
    var v=h.body
    v.terrain=g.nav
    v.at_pin=.0
    v.crouch=.0
    v.hat_angle=.0
    v.target=Vector3.ZERO
    v.smile_override=.0
    v.desired_load=false
    v.hold=.0
    v.carry_object()
    if joined:
        parent.terrain=old.terrain
        parent.transform=old.transform
        parent.visible=old.visible
        parent.target=old.target
        parent.talk=old.talk
        parent.smile_override=old.smile
        parent.at_pin=.0
        parent.crouch=.0
        parent.hat_angle=.0
        g.crowd.people.lan.strolling=old.strolling
        old.clear()
    joined=false
    g.fairs.clear_view()
    g.town.cupboard.hide()
    g.crowd.next_in_line()
    g.quest.checkout_camera()
    if skip:g.sound.play("bell",-3.,1.1)
    g.fade=.648
func grip(i,q):
    if pointer>=0:return
    pointer=i
    origin=q
    tug=.34
func pull(i,q,height):
    if i!=pointer:return
    var vertical=(q.y-origin.y)/height
    tug=maxf(tug,clampf(vertical*4.,.0,1.))
    origin.y=minf(origin.y,q.y)
func release():
    pointer=-1
func phase(lo,hi):
    return smoothstep(lo,hi,t)
func during(lo,hi,up,end):
    return phase(lo,hi)*(1.-phase(up,end))
func sound(g,name,at,gain,pitch):
    if t<at or name in effects:return
    effects.append(name)
    g.sound.play(name,gain,pitch)
func step(g,dt):
    var k=g.galley
    if pointer<0:tug=maxf(.0,tug-1.978*dt)
    var effort=minf(1.,maxf(tug,1. if g.hands.fanning() else .0))
    speed=lerpf(speed,1.+effort*.716,1.-exp(-dt*5.19))
    t+=dt*speed
    if t>=FULL:
        finish(g)
        return
    var one=during(1.883,2.536,2.583,3.144)
    var two=during(3.186,3.775,3.947,4.456)
    heave=one+two
    reach=during(1.286,1.868,3.924,4.547)
    var rise=phase(1.904,2.674)*.472+phase(3.217,3.934)*.528
    var shrug=sin((t-3.914)*16.)*during(3.915,4.037,4.151,4.73)
    position_bar(rise,heave,shrug)
    k.swing=lerpf(.108,1.,phase(2.38,4.183))
    k.move_awning()
    arrange(g,dt)
    if joined:lookout(g,dt)
    camera(g)
    sound(g,"slide",.396,-5.12,1.187)
    sound(g,"pulley",1.59,-4.572,1.279*speed)
    sound(g,"roller",2.72,-3.557,1.16*speed)
    sound(g,"catch",3.953,-6.71,1.068)
    sound(g,"bell",4.108,-3.33,1.111)
    if t>4.596:g.fade=phase(4.596,FULL)*.741
    RenderingServer.global_shader_parameter_set("girl_position",actor.global_position)
func handle_for(i,v,dip):
    var d=i*2-1
    var pole=Vector3(.831,-.793,-.469)
    for side in [-1.,1.]:
        var goal=grips[i].to_global(Vector3(.0,.0,-side*d*.086))
        var local=v.to_local(goal)
        var palm=Basis(Vector3.RIGHT,-1.201+.137*dip)*Basis(Vector3.BACK,side*.876)
        var pad=Vector3(-.018*side,-.062,.016)
        var elbow=pole*Vector3(side,1.,1.)
        var wrist=local-palm*pad
        var suffix="L" if side>0. else "R"
        Cradle.solve(v,side,wrist,palm,elbow,reach)
        v.fingers(side,suffix,.204+.74*reach,.046)
        if reach>.999 and t>1.87:
            var err=v.to_global(v.bone("Hand"+suffix)*pad).distance_to(goal)
            hand_error=maxf(hand_error,err)
func align_pan(k):
    var level=actor.item_spot.transform
    var plain=actor.global_transform*level
    var target=Transform3D(Basis(Vector3.UP,PI),root.to_global(EDGE*Vector3(-1.,1.,1.)))
    var i=phase(.407,SET)
    var board=plain.interpolate_with(target,i)
    board.origin.y+=.071*sin(PI*i)
    var magnify=k.PAN_SIZE
    pan.global_transform=Transform3D(board.basis.scaled_local(Vector3.ONE*magnify),board.origin)
    if t>LET_GO:return
    var upright=actor.global_transform.affine_inverse()*board
    var out_edge=-.203*phase(.561,SET)
    var grip=1.-phase(SET,LET_GO)
    if t>SET:upright.origin+=Vector3(.0,-.052,-.089)*(1.-grip)
    Cradle.put(actor,upright,"Pan",magnify,grip,out_edge)
    if grip>.999:
        for side in [-1.,1.]:
            var centre=actor.bone("HandL" if side>0 else "HandR")*Vector3(-.022*side,-.046,.009)
            var aimed=upright*(Vector3(.267*side,-.0035,-.018+out_edge)*magnify)
            support_error=maxf(support_error,centre.distance_to(aimed))
func arrange(g,dt):
    var h=g.hero
    var v=actor
    var last=v.position
    var yaw=v.rotation.y
    var travel=phase(.014,.741)
    var pivot=phase(1.019,1.718)
    var placed=grounded(g,Vector3(-EDGE.x,.0,.513))
    v.position=start.lerp(placed,travel)
    v.position=v.position.lerp(grounded(g,CHILD),pivot)
    v.position.z+=sin(PI*pivot)*.101
    var angle=lerp_angle(start_angle,PI,phase(.0,.465))
    angle=lerp_angle(angle,-1.605,phase(.977,1.621))
    var look=phase(4.018,4.748)
    v.rotation.y=lerp_angle(angle,.79 if joined else .405,look)
    v.desired_load=t<SET+.03
    var put=during(.342,.786,.963,1.15)
    v.at_pin=.262*put+.194*heave
    v.crouch=heave*.318
    v.hat_angle=-.437*v.at_pin
    v.smile_override=during(4.157,4.466,4.909,5.18)
    var place=root.to_global(Vector3(-.66,1.069,-.13))
    v.target=place.lerp(grips[0].global_position,phase(.97,1.277))
    if t>4.052:v.target=parent.global_position+Vector3.UP*1.506 if joined else g.crowd.eye("pu")
    var step=v.position.distance_to(last)
    h.actual_speed=step/maxf(.018,dt)
    h.gone+=step
    var turning=wrapf(v.rotation.y-yaw,-PI,PI)/maxf(.016,dt)
    v.tick(dt,h.actual_speed,.0,false,turning)
    h.stepped=v.step_side
    if h.stepped!=0 and h.actual_speed>.63:g.sound.step()
    align_pan(g.galley)
    if reach>.001:handle_for(0,v,heave)
func lookout(g,dt):
    var v=parent
    var last=v.position
    var pivot=phase(.777,1.572)
    v.position=grounded(g,ADULT+Vector3(.0,.0,.18*(1.-pivot)))
    v.at_pin=heave*.223
    v.crouch=heave*.16
    v.hat_angle=-.378*v.at_pin
    v.rotation.y=lerp_angle(-1.082,1.637,pivot)
    v.rotation.y=lerp_angle(v.rotation.y,-1.013,phase(4.008,4.755))
    v.target=actor.global_position+Vector3.UP*1.343
    v.target=v.target.lerp(grips[1].global_position,reach)
    v.talk=t<1.104 or t>4.207
    v.smile_override=maxf(during(.0,.361,.772,1.142),phase(4.014,4.461))
    v.tick(dt,last.distance_to(v.position)/maxf(.01,dt))
    if reach>.001:handle_for(1,v,heave)
func camera(g):
    var pair=1. if joined else .0
    var at=Vector3(-.824,1.166,.261)
    var eye=Vector3(-2.27,1.75,2.371)
    var approach=root.to_local(start)-Vector3(-EDGE.x,.0,.513)
    var follow=approach.limit_length(1.37)*(1.-phase(.02,.763))
    at+=follow*.848
    eye+=follow*.79
    if joined:
        at=Vector3(-.04,1.207,.154)
        eye=Vector3(-.526,1.762,4.562)
    var pull=phase(.677,1.882)
    var spread=phase(2.65,4.511)
    if g.prefs.reduced:
        pull=1.
        spread=1.
    var point=Vector3(-.487,1.343,2.79).lerp(Vector3(.0,1.554,3.819),pair)
    var start_at=Vector3(-1.214,1.181,.174).lerp(Vector3(.0,1.242,.077),pair)
    var open=Vector3(-.492,1.358,.173).lerp(Vector3(.0,1.39,.147),pair)
    var end=Vector3(1.059,1.35,4.074).lerp(Vector3(.0,1.494,4.138),pair)
    var source=eye.lerp(point,pull).lerp(end,spread)
    var target=at.lerp(start_at,pull).lerp(open,spread)
    var fov=lerpf(39.062 if joined else 35.96,39.143,pull)
    if t<=.0:g.lens.staging(root.to_global(source),root.to_global(target),fov,.0)
    else:g.lens.track(root.to_global(source),root.to_global(target),fov)
