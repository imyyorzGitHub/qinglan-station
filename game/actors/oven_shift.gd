extends RefCounted
## The tray belongs to the same four buns from the baker's hands to the
## rack and back. The return trip can be interrupted or started partway
## through the placement, even before the oven door has finished opening.
const Cradle=preload("res://actors/cradle.gd")
const HINGE=PI+.09
const SIDE=-1.728
const FULL=1.562
const SET=.717
const HANDS=.913
const TURN=.805
var active=false
var returning=false
var abort=false
var t=.0
var angle=.0
var start=Vector3.ZERO
var end=Vector3.ZERO
var side=Vector3.ZERO
var rack=Transform3D.IDENTITY
var approach=Transform3D.IDENTITY
var grasp=.0
var on_rack=false
var grip=.0
func guide(g):
    var hero=g.hero
    var goal=g.town.landmarks.oven
    if hero.body.position.distance_to(goal)<.106: return false
    g.quest.auto_tag="oven"
    g.quest.cool=.0
    hero.halt=.0
    if hero.go(goal,3.36):
        hero.approach=.024
        return true
    g.quest.auto_tag=""
    g.tell("绕到炉子前面，端稳喽。")
    return true
func enter(g):
    var man=g.hero.body
    var k=g.galley
    var h=g.hero
    active=true
    returning=false
    abort=false
    on_rack=false
    t=.0
    start=man.position
    side=g.land.at(-7.316,.971)
    angle=man.rotation.y
    var z=Basis(Vector3.UP,HINGE)
    rack=Transform3D(z,k.oven_target-z.z*.063)
    end=rack.origin-z.z*.459
    end.y=g.land.floor_y(end.x,end.z)
    h.hold_still(.072)
    h.focus=rack.origin+Vector3.UP*.071
    grip=.0
    grasp=1.
    shoulder(g)
func shoulder(g,duration=.336):
    var p=g.galley.oven_pos
    g.lens.staging(p+Vector3(-1.85,1.524,1.072),p+Vector3(.011,.986,.288),36.,duration)
func pull_back(g,p):
    # Frame the rack until the tray lifts, then travel backwards with
    # her. Carry the same camera into the controllable lane. The reduced
    # motion option keeps a fixed angle for the reach and the turn.
    var u=1.-smoothstep(.013,.891,t)
    var eye=Vector3(-1.85,1.524,1.072)
    var where=Vector3(.011,.986,.288)
    var zoom=36.
    if g.prefs.reduced:
        eye=Vector3(-1.936,1.809,3.807)
        where=Vector3(.133,.967,.843)
        zoom=38.61
    else:
        eye=eye.lerp(Vector3(-1.153,1.736,4.248),u)
        where=where.lerp(Vector3(.208,.954,1.169),u)
        zoom=lerpf(zoom,40.28,u)
    g.lens.track(p+eye,p+where,zoom)

func retrieve(g,undo=false):
    if returning: return
    returning=true
    abort=undo
    if not active:
        active=true
        t=FULL
        if not undo: g.sound.play("tinkle",-1.9,1.04)
        shoulder(g,.689 if not undo else .419)
        # Step back past the *outside* corner of the workbench. The
        # rightward path after collection now runs in the clear lane.
        start=g.town.landmarks.oven
        angle=1.384
    else:
        shoulder(g,.318)
func leave(man):
    active=false
    man.backwards=false
    man.at_pin=.0
    man.hat_angle=.0
func position_at(g,clock):
    var down=smoothstep(.103,.589,clock)
    var p=start.lerp(end,down)
    # Keep shoulders clear of the workbench corner. Back out once, then two
    # sideways steps. The path is walked forwards when collecting the tray.
    var dx=smoothstep(1.043,FULL,clock)
    var dz=smoothstep(.862,1.353,clock)
    p.x=lerpf(p.x,side.x,dx)
    p.z=lerpf(p.z,side.z,dz)+.114*sin(PI*dx)
    p.y=g.land.floor_y(p.x,p.z)
    return p
func pose(k,girl):
    var scale_factor=k.PAN_SIZE
    var eased=smoothstep(.314,SET,t)
    var level=girl.item_spot.transform
    var anchor=girl.global_transform*level
    var board=anchor.interpolate_with(rack,eased)
    board.origin.y+=.024*sin(PI*eased)
    var world=Transform3D(board.basis.scaled_local(Vector3.ONE*scale_factor),board.origin)
    k.pan.global_transform=world
    grasp=1.-smoothstep(SET,HANDS,t)
    on_rack=t>=SET
    if grasp<=.0: return
    var hand=girl.global_transform.affine_inverse()*board
    var retreat=smoothstep(.484,SET,t)
    var edge=-.222*retreat
    if t>SET:
        hand.origin+=Vector3(.0,-.055,-.082)*(1.-grasp)
    Cradle.put(girl,hand,"Pan",scale_factor,grasp,edge)
    if grasp>.999:
        for s in [-1.,1.]:
            var palm=girl.bone("HandL" if s>0. else "HandR")*Cradle.tray_pad(s)
            var contact=hand*(Cradle.tray_seat(s,edge)*scale_factor)
            grip=maxf(grip,palm.distance_to(contact))
func step(g,dt):
    var h=g.hero
    var girl=h.body
    var k=g.galley
    var f=k.draught
    var prev=t
    t=clampf(t+dt*(-1.097 if abort else -1. if returning else 1.),.0,FULL)
    var last=girl.position
    var heading=girl.rotation.y
    girl.position=position_at(g,t)
    var face=lerp_angle(angle,HINGE,smoothstep(.0,.34,t))
    var turn=smoothstep(TURN,1.276,t)
    girl.rotation.y=lerp_angle(face,SIDE,turn)
    girl.desired_load=t<.78
    girl.backwards=(not returning and t>TURN) or (returning and t<SET)
    girl.at_pin=.381*smoothstep(.28,.59,t)*(1.-smoothstep(.79,1.071,t))
    girl.hat_angle=-.47*girl.at_pin
    h.focus=rack.origin+Vector3.UP*.083
    if returning:
        var lift=1.-smoothstep(.281,.583,t)
        var check_pan=girl.to_global(Vector3(.0,1.131,.559))
        var window=(k.table_pos+Vector3.UP*.31) if abort else k.window_pos+Vector3.UP*1.56
        h.focus=h.focus.lerp(check_pan,lift)
        h.focus=h.focus.lerp(window,1.-smoothstep(.026,.339,t))
        pull_back(g,k.oven_pos)
    girl.target=h.focus
    var motion=girl.position.distance_to(last)
    h.actual_speed=motion/maxf(.001,dt)
    h.gone+=motion
    var speed=wrapf(girl.rotation.y-heading,-PI,PI)/maxf(.001,dt)
    if girl.desired_load:girl.steady=h.steady
    girl.tick(dt,h.actual_speed,.0,false,speed)
    girl.steady=null
    h.stepped=girl.step_side
    if h.stepped!=0 and h.actual_speed>.63: g.sound.step()
    pose(k,girl)
    RenderingServer.global_shader_parameter_set("girl_position",girl.global_position)
    if returning:
        f.move(dt,false,g.prefs.reduced)
        var drawing=smoothstep(1.321,FULL,t)
        if drawing>.007:
            f.act(h,drawing)
            f.fan.scale*=drawing
        else: f.fan.hide()
    else:
        f.clock+=dt
        if prev<SET and t>=SET:
            g.sound.play("thud",-4.8,1.06)
            k.bake_camera(g.lens,.786)
    f.light(k)
    if t>=FULL:
        active=false
        girl.backwards=false
        f.clock=.0
        f.previous=.0
        f.turn_rate=.0
    elif t<=.0 and returning:
        active=false
        h.actual_speed=.0
        if abort: g.quest.take_back()
        else: g.quest.baked()
