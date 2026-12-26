extends RefCounted
## Hold the folded page by one corner. The seat is defined in the space
## of two fingertips so the paper stays attached while the wrist rolls.
const Grip=preload("res://actors/cradle.gd")
const Letters=preload("res://systems/tale.gd")
const WITHIN=Vector3(-.0657,.0364,-.00205)
var leaves=[]
var memory=1
var pictures=[]
var second=[]
var interval=.0
var watching=false
# Wrist socket in paper space. The index is on the flap, 6 mm
# beyond the rim. The thumb supports the name on the other side.
const HAND=Basis(Vector3(.876343,-.2468097,-.4136519),Vector3(-.426753,-.7960836,-.4291069),Vector3(-.2233938,.5525721,-.8029691))
const HEEL=Vector3(-.065542,-.097728,.026333)
const POLE=Vector3(-.489,-1.,.086)
const TIPS=["IndexR","IndexTipR","MiddleR","MiddleTipR","RingR","RingTipR","LittleR","LittleTipR","ThumbR","ThumbTipR"]
var socket=Transform3D(HAND.orthonormalized(),HEEL)
var folded=socket.affine_inverse()
var return_step=preload("res://actors/sidewalk.gd").new()
var wind=.0
var delay=.0
var girl
var letter:Node3D
var waiting=.0
var rustled=false
var framing=.0
var error=.0
var lit=false

func setup(g):
    girl=g.hero.body
    var kit=g.town.kit
    letter=kit.make("Windpost",girl)
    for model in ["MemoryRidge","MemoryBeacon","MemoryRain"]:
        var scene=kit.make(model,letter,WITHIN)
        scene.hide()
        pictures.append(scene)
    for model in ["RedTide","LookTwice","CloudDaisies"]:
        var scene=kit.make(model,letter,WITHIN)
        scene.hide()
        second.append(scene)
    letter.hide()
    reflected(.0)

func reflected(size):
    lit=size>.001
    var v=Vector4.ZERO
    if lit:
        var lamp=letter.to_global(Vector3(-.023,-.022,.0))
        v=Vector4(lamp.x,lamp.y,lamp.z,size*size)
    RenderingServer.global_shader_parameter_set("stationery_light",v)

func release_feet():
    if girl.aside==return_step:girl.aside=null

func clear():
    letter.hide()
    if lit:reflected(.0)
    if girl.streamers:girl.streamers.cross_wind=.0
    release_feet()
    return_step.cancel()
    delay=.0
    rustled=false
    reset_stamp()

func collect(book):
    leaves.clear()
    for i in book.letters:
        if i>=5 and i<=7:leaves.append(int(i)-5)
    if memory not in leaves and leaves:memory=leaves[0]
    reveal()

func reveal():
    for i in pictures.size():pictures[i].visible=i==memory
    reset_stamp()

func reset_stamp():
    interval=.0
    watching=false
    for decal in second:decal.hide()

func other(f,step):
    if leaves.size()<2:
        f.detail()
        return
    memory=leaves[posmod(leaves.find(memory)+step,leaves.size())]
    reveal()
    if not address:
        turn_page(f,true)
        return
    f.g.sound.play("notepaper",-9.,1.184-.098*memory)
    frame(f,.0,true)

func title():
    return Letters.MAIL[5+memory][1]

# There is no second timeline advancing underneath a frozen picture.
# One pass of the paper boat, two distant glints, or six more daisies.
func stamp(f,dt):
    if not address or f.zoom>.76:
        if watching:reset_stamp()
        return
    if not watching:
        if f.zoom>=.641:return
        watching=true
    var overlay=second[memory]
    if not f.frozen:
        interval+=dt
    var t=interval
    var calm=f.g.prefs.reduced
    var k=1. if calm else smoothstep(.0,.437,t)
    var show=k
    var across=.0
    var up=.0
    match memory:
        0:
            across=.0021 if calm else .0091-.0126*smoothstep(.0,4.94,t)
            if not calm:up=.000427*sin(4.38*t)
        1:
            if not calm:
                var first=smoothstep(.054,.261,t)*(1.-smoothstep(.321,.576,t))
                var again=smoothstep(.674,.899,t)*(1.-smoothstep(.998,1.311,t))
                show=maxf(first,again)
                across=(1.-show)*-.00413
                up=(1.-show)*.00609
        2:
            if not calm:show=smoothstep(.0,.565,t)
    overlay.visible=show>.015
    if overlay.visible:
        overlay.position=WITHIN+Vector3(across,up,.0)
        overlay.scale=Vector3(show,show,1.)

func arrive():
    waiting=4.28

func face_wind(step):
    clear()
    if step:
        var from=girl.position+Vector3.BACK.rotated(Vector3.UP,wind+1.202)*2.
        if return_step.present(girl,from):
            return_step.duration*=1.19
            delay=return_step.duration*.692
    return delay

func turn(t):
    var v=return_step
    if not v.active():return
    v.elapsed=clampf(t+delay,.0,v.duration)
    girl.rotation.y=v.yaw+v.turn*smoothstep(.0,.714,v.elapsed/v.duration)
    # A cancelled step has an infinite start. Never offer it to the
    # shoe solver on the last frame.
    if v.elapsed>=v.duration:v.cancel()
    else:girl.aside=v

func breeze(t,k):
    if not girl.streamers:return
    var windward=smoothstep(1.214,2.587,t)*(.812+.087*sin(3.156*t-.921)+.098*cos(2.114*t))
    girl.streamers.cross_wind=k*windward

func landscape(t):
    # She reads her name, recognises the hand and looks for the boat.
    return smoothstep(1.278,2.051,t)

func focus(body,t):
    var q=smoothstep(1.396,1.875,t)
    var r=Vector3(-.103+.058*smoothstep(.43,1.216,t),1.057,.347)
    return body.to_global(r.lerp(Vector3(.966+.057*sin(t*1.132),1.497+.091*cos(t*1.814),4.775),q))

func pose(t):
    var look=landscape(t-.137)
    var lift=smoothstep(.481,1.084,t)
    var breath=sin(2.16*t-.81)
    var centre=Vector3(-.183,.948,.305).lerp(Vector3(-.075,1.088,.314),lift)
    centre.x-=.047*sin(lift*PI)
    # Leave a gap between the paper and her scarf, also wide enough
    # to inspect the address from behind the seal.
    centre=centre.lerp(Vector3(-.1127,1.021,.226),look)
    centre+=Vector3(.0027*cos(1.5*t),.0047*breath,.0019*cos(3.1*t))
    var angles=Vector3(.67954,-.151604,-.019842).lerp(Vector3(.47,-.127,.114),lift)
    angles=angles.lerp(Vector3(.26072,-.10991,.177),look)
    angles+=Vector3(.021*sin(t*2.),.031*cos(t*1.637),.017*breath)
    return Transform3D(Basis.from_euler(angles),centre)

func hold(body,t,k,release):
    var frame=pose(t)
    var target=frame*socket
    var arm=smoothstep(.0,.956,k)
    Grip.solve(body,-1.,target.origin,target.basis,POLE,arm)
    var previous=[]
    if arm<.999:
        for tag in TIPS:
            previous.append(body.sk.get_bone_pose_rotation(body.index[tag]))
    body.fingers(-1.,"R",1.16423,.042674,.0,.093473)
    body.rot("IndexR",-.18856,-.176262,.307761)
    body.rot("IndexTipR",.034571,-.027945,.831013)
    body.rot("ThumbR",-.391917,-.455126,.379346)
    body.rot("ThumbTipR",.577368,-.016583,-.15)
    if arm<.999:
        for i in TIPS.size():
            var j=body.index[TIPS[i]]
            var cur=body.sk.get_bone_pose_rotation(j)
            body.sk.set_bone_pose_rotation(j,previous[i].slerp(cur,arm))
    var hand=body.bone("HandR")
    var seated=hand*folded
    var size=1.
    if release:
        size=smoothstep(.174,.945,k)
    else:
        var q=smoothstep(.114,.705,t)
        var breeze=Vector3(-.292,.634,.126)*(1.-q)+Vector3(-.104,-.079,.069)*sin(q*PI)
        var fan=Vector3(-1.783,1.487,-1.287)*(1.-q)
        var loose=Transform3D(frame.basis*Basis.from_euler(fan),frame.origin+breeze)
        seated=loose.interpolate_with(seated,smoothstep(.49,.966,k))
        size=smoothstep(.054,.289,t)
    letter.visible=size>.004
    if letter.visible:letter.transform=seated.scaled_local(Vector3.ONE*size)
    reflected(size)
    error=seated.origin.distance_to(frame.origin)

# A camera sits on either side of the actual sheet. Close up on the
# stamped corner with the wheel; the address is still readable at 1x.
var address=true
func ready(m):
    return m.chosen==m.LETTER and m.pose==m.LETTER and m.amount>.999 and m.at>=.69 and letter.visible

# Work in the local plane, including the four perforated corners of
# the stamp. The distance is in metres along the original world ray.
func touch_depth(origin,ray,finger):
    var inv=letter.global_transform.affine_inverse()
    var eye=inv*origin
    var dir=inv.basis*ray
    if absf(dir.z)<.0001:return INF
    var depth=-eye.z/dir.z
    if depth<=.0:return INF
    var p=eye+dir*depth
    var slack=clampf(depth*(.032 if finger else .014),.003,.029)
    if absf(p.x)>.09+slack or absf(p.y)>.05868+slack:return INF
    return depth

func turn_page(f,reverse):
    address=reverse
    reset_stamp()
    f.manual=false
    f.tilt=.073 if address else -.051
    f.pitch=f.tilt
    f.toward=-.041 if address else -.083
    f.yaw=f.toward
    f.extent=1.
    f.zoom=1.
    f.blink=.327
    f.g.sound.play("notepaper",-8.3,.928 if reverse else 1.187)
    frame(f,.0,true)

func subject(zoom):
    var small=1.-smoothstep(.417,1.0,zoom)
    var point=Vector3(-.0643,.0359,-.0021) if address else Vector3(.0,-.0042,.005)
    return letter.to_global(point*small)

func frame(f,dt,instant):
    var speed=1.-exp(-dt*15.7)
    f.yaw=lerpf(f.yaw,f.toward,speed)
    f.pitch=lerpf(f.pitch,f.tilt,speed)
    f.zoom=lerpf(f.zoom,f.extent,speed)
    f.pivot=subject(f.zoom)
    var v=f.outward(f.yaw,f.pitch)
    if address:v.z=-v.z
    stamp(f,dt)
    var lens=.1096 if address else .371
    var eye=f.pivot+letter.global_basis*v*lens
    var field=rad_to_deg(2.*atan(.092*f.zoom/lens))
    if instant:f.c.staging(eye,f.pivot,field,.0,1.584)
    else:f.c.track(eye,f.pivot,field)
