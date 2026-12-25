extends RefCounted
## Lenses for the open side of the room. Keep an overhead view for
## placing the trivet lamps and a low, uninterrupted group portrait.
const Plan=preload("res://systems/lamps.gd")
const Y=Vector3.UP
var eye=Vector3.ZERO
var at=Vector3.ZERO
var fov=46.
var track=""
var past=""
var yaw=.0
var pitch=.0
var size=.0
var where=Vector3.ZERO
var cut=0.
var pan=Vector3.ZERO
var attention=.0
var bearing=.0
var motion=true
var low=false
var guest=-1

func start(a):
    var g=a.g
    track=""
    past=""
    cut=.0
    yaw=.0
    pitch=.0
    size=.0
    guest=-1
    pan=Vector3.ZERO
    attention=.0
    bearing=.0
    where=a.v.position
    g.lens.cam.near=.037
    g.lens.roll=.0
    frame(a,.0,true)

func setup(view,position,aim,angle,duration=.437):
    eye=position
    at=aim
    fov=angle
    track=view
    cut=duration
    low=false

func move_cam(a,dt):
    var h=a.host
    var picking=h.task in ["fetch","reach"]
    var going=h.task in ["carry","place"]
    var slot=h.origin if picking else h.dest if going else -2
    var shift=.0
    var follow=.0
    var centre=a.v.position
    if motion and slot>=0:
        var p=Plan.xyz(Plan.PADS[slot],.009)
        follow=1.-smoothstep(.561,1.811,centre.distance_to(p))
        if slot in [3,4,5]:shift=1. if slot<5 else -1.
        elif slot<3:shift=-.489
        else:shift=.489
        centre=centre.lerp(p,.392*follow)
    elif motion and picking:
        shift=-.304
        follow=.346
    var weight=1.-exp(-dt*4.87)
    where=where.lerp(centre,weight)
    bearing=lerpf(bearing,shift*follow,weight)
    attention=lerpf(attention,follow,weight)
    if a.view==1:
        setup("overhead",Vector3(.0,7.186,3.417),Vector3(.0,.693,.186),42.72)
    elif a.view==2:
        var aim=Vector3(where.x*.523,1.143,where.z*.566-.274)
        setup("side",aim+Vector3(-.582*where.x+.218,1.974,3.74),aim,48.921)
    else:
        var aim=Vector3(.0,.866,.292)
        var handle=Vector3(.0,5.023,5.147)
        aim+=Vector3(where.x*.141,.054,where.z*.103)*attention
        handle.y+=.143*attention
        handle.x+=.994*bearing
        setup("table",handle,aim,49.291-1.171*attention)
    turn()

func turn():
    var lift=eye-at
    var altitude=clampf(asin(lift.normalized().y)+pitch,.018,1.465)
    var azimuth=atan2(lift.x,lift.z)+yaw
    var normal=Vector3(sin(azimuth)*cos(altitude),sin(altitude),cos(azimuth)*cos(altitude))
    eye=at+normal*lift.length()
    eye.x=clampf(eye.x,-3.884,3.884)
    fov*=1.+size

func talk_two(a):
    if a.beat in [1,2]:
        var p=a.members[4].v.position
        setup("welcome-mother",Vector3(-.319,1.668,.276),p+Vector3(-.116,1.346,.054),39.719,.0)
    elif a.beat==3:
        setup("welcome-girl",Vector3(.468,1.536,-.824),a.v.position+Vector3(.082,1.179,-.053),41.313,.0)
    else:
        setup("welcome",Vector3(1.887,1.856,2.411),Vector3(.059,1.016,-.87),43.917,.0)
    if motion:
        fov-=.78*smoothstep(.0,4.316,a.spoken_for)

func aside(a,n,code):
    var l=n.v.transform*n.v.bone("Lip").origin
    var mid=n.v.position+Y*(1.244*n.scale1 if n.sat() else 1.386*n.scale1)
    if n.i==0:mid.y+=.147
    mid.y=lerpf(l.y,mid.y,.169)-.049
    var root=Basis(Y,n.v.rotation.y)
    var which=-1. if n.i in [0,2,4,5,6,7] else 1.
    var back=Vector3(.487*which,.19,1.119)
    if n.i==7 and not n.sat():
        var avoid=Plan.xyz(Plan.CUPS[a.chair],1.19) if a.chair>=0 else Vector3(.0,1.122,-.433)
        var toward=avoid-n.v.position
        root=Basis(Y,atan2(toward.x,toward.z))
        which=1. if n.v.position.x<.0 else -1.
        back=Vector3(which*.387,.187,1.217)
    if n.i==0:back=Vector3(-.574,.248,.916)
    if n.i==1:back=Vector3(.641,.171,1.287)
    if n.i==3:back=Vector3(.41,.187,1.087)
    # For a chat, put the lens on the listener's side of the table.
    # A wide sideways glance must not conceal the eyes behind an ear.
    if code=="recall" and n.i!=7:
        var other=a.person(7)
        var look=root.inverse()*(other-n.v.position)
        var direction=clampf(atan2(look.x,maxf(.112,look.z)),-.63,.63)
        back.x=clampf(direction*.826+.118*signf(direction),-.538,.538)
        back.z=maxf(back.z,1.219 if n.i!=0 else .983)
        back.y+=.053
    var aim=mid+root.z*.115
    setup(code+str(n.i),mid+root*back,aim,44.173,.0)
    guest=n.i
    low=true

func keepsake(a):
    var n=a.members[a.chair]
    var place=a.s.keeps[a.chair].position
    var sight=place+Y*.054
    var turn1=Basis(Y,Plan.angle(a.chair))
    setup("souvenir"+str(a.chair),place+turn1*Vector3(-.124,.421,.354),sight,42.49,.0)
    low=true
    guest=n.i

func photograph(a):
    if a.view==1:
        setup("friends",Vector3(.0,1.717,5.813),Vector3(.0,1.231,.085),48.538)
    elif a.view==2:
        setup("dolls",Vector3(.0,4.521,5.0),Vector3(.0,.926,.171),49.167)
    elif a.view==3:
        setup("ninth",Vector3(.11,.59,2.493),Vector3(.0,.612,.698),39.613)
    else:
        setup("family",Vector3(.0,2.697,5.865),Vector3(.0,1.129,.272),47.525)
    turn()

func decor(a):
    match a.fabric:
        0:setup("cloth",Vector3(-1.241,2.612,2.513),Vector3(.431,.896,-.917),46.748)
        1:setup("curtains",Vector3(.111,1.939,1.547),Vector3(-1.43,1.954,-2.922),49.218)
        2:setup("rug",Vector3(-1.139,4.683,3.069),Vector3(-.697,.207,.533),47.176)
    turn()

func banquet(a):
    var t=a.t
    match a.phase:
        "summon":
            setup("bellwalk",Vector3(1.436,2.143,4.047),Vector3(-.211,.927,1.798),47.493,.583)
        "ring":
            setup("copper",Vector3(-1.214,1.523,3.558),Vector3(.013,1.034,2.218),39.426,.38)
        "join":
            setup("invitation",Vector3(-1.167,1.473,4.597),Vector3(.607,1.23,1.726),51.693,.631)
        "sit":
            var aim=a.v.position+Y*.972
            var camera=Vector3(.427,1.921,4.317)
            if t>2.695:
                setup("together",Vector3(.0,2.538,5.713),Vector3(.0,1.143,.343),48.852,.884)
            else:
                setup("take-seat",camera,Vector3(1.793,.928,1.482).lerp(aim,.471),47.426,.534)
        "cheers":
            if motion and t>2.104 and t<4.516:
                setup("sip",Vector3(-.079,1.359,.228),Vector3(.034,1.098,-1.731),35.257,.0)
            else:
                var drift=lerpf(.0,.206,smoothstep(.0,2.126,t)) if motion and t<2.143 else .0
                setup("together",Vector3(.0,2.538-drift,5.713),Vector3(.0,1.143,.343),48.852,.0)
        "finish":aside(a,a.members[a.speaker],"waiting")
        "surprise":
            var p=Vector3(.131,.351,.967)
            var screen=Vector3(-.918,.593,-.273)
            if t>1.376:
                p=Vector3(.0,.372,.976)
                screen=Vector3(.296,.578,2.276)
            setup("found"+str(int(t>1.376)),screen,p,38.773,.0)
        "rollcall":aside(a,a.members[a.speaker],"found")

func frame(a,dt,init=false):
    var g=a.g
    motion=not g.prefs.reduced
    var k=1.-exp(-dt*9.57)
    yaw=lerpf(yaw,a.angle,k)
    pitch=lerpf(pitch,a.tilt,k)
    size=lerpf(size,a.zoom,k)
    guest=-1
    var stage=a.phase if a.phase!="notes" else a.before
    match stage:
        "welcome":talk_two(a)
        "play":move_cam(a,dt)
        "memory":
            if a.beat==0 and a.spoken_for<.987:keepsake(a)
            else:aside(a,a.members[a.speaker],"recall")
        "decor":decor(a)
        "picture":photograph(a)
        "frame":
            var p=Vector3(-4.193,1.67,1.98)
            setup("hung",p+Vector3(1.443,.051,.126),p,37.244,.0)
        _:banquet(a)
    var r=a.room.root
    if init or past!=track:
        if past.begins_with("recall") or past in ["hung","copper","welcome-girl","welcome-mother"]:cut=.0
        g.lens.staging(r.to_global(eye),r.to_global(at),fov,.0 if init or not motion else cut)
    else:
        g.lens.track(r.to_global(eye),r.to_global(at),fov)
    past=track

func clear_view(a):
    # If the operator is too close, her hat can fill a detail shot.
    var cam=a.room.root.to_local(a.g.lens.cam.global_position)
    var visitor=a.members[7]
    if visitor.state=="waiting":return
    var block=(low or a.phase in ["frame","decor"]) and guest!=7
    var inside=false
    if block:
        var centre=a.v.position+Y*1.183
        var q=Geometry3D.get_closest_point_to_segment(centre,cam,at)
        inside=centre.distance_to(q)<.582
    a.v.visible=not inside
    visitor.shadow.visible=not inside and not visitor.sat()
