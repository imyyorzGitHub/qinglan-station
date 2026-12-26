extends RefCounted
## The first customer offers a postmark when he sees the empty tray.
## Space is checked before anyone moves. Both wrists meet on one plane
## even if the two children are on different treads of the lane.
const Arm=preload("res://actors/cradle.gd")
const Street=preload("res://systems/smalltalk.gd")
const DUST_SHADER=preload("res://shaders/shortcrust.gdshader")
const MARK="lane:postmark"
const DUST="lane:postmark_flour"
const WAIT="postmark_wait"
const LINE=2
const WALK=.771
const TO_HIT=.493
const CONTACT=.064
const HERE=[
    ["pu","这么大一盘，真的全卖光啦？","surprise","pair"],
    ["man","多亏了头一位客人呀。","listen","face"],
    ["pu","给店长盖个开张的戳。手给我！","listen","pair"]]
const CLEAR=[
    ["pu","好啦！以后送信，都写小满店长收。","laugh","face"]]
const DUSTY=[
    ["man","阿浦……邮戳怎么跑到你鼻尖上去了？","listen","pair"],
    ["pu","别擦！我要给我娘瞧瞧。","laugh","face"]]
var active=false
var flour=false
var committed=false
var stamped=false
var painted=false
var age=.0
var hit_at=INF
var target=Vector3.INF
var origin=Vector3.INF
var approach=.0
var finger=-1
var down=Vector2.ZERO
var aim=Vector2.ZERO
var request=.0
var scrub=.0
var hand=[Vector3.ZERO,Vector3.ZERO]
var hands=["L","R"]
var contact=Vector3.ZERO
var miss=.0
var smoke
var ash
var side=1.
var across=Vector3.ZERO
var front=Vector3.ZERO
var raw=.0
var peak=.0
var over=.0
var peak_held=false
var start=.0

var calling=.0
var looked=false
# Turn back for a moment without standing in front of the direct way
# down to the harbour. The boy is still free to go on with his round.
func shop(g):
    if g.book.day!=1 or MARK in g.book.tutorial:return
    var p=g.crowd.people.pu
    if p.visiting or p.line!=-1:return
    var point=g.nav.snap(g.land.at(-.942,1.474))
    p.travel(g.land,g.nav,Vector2(point.x,point.z),2.138)
    p.calling_back=true
    p.wait=14.84
    p.greeting=.72
    calling=19.
    looked=false

func wait_outside(g,dt):
    if calling<=.0:return
    if active or g.book.repaired or g.book.day!=1:
        calling=.0
        return
    if g.mode!="field":return
    calling-=dt
    var p=g.crowd.people.pu
    if calling<=.0:p.calling_back=false
    if p.pacing() or not available(g) or g.hero.moving_to or g.hero.actual_speed>2.26:return
    if not looked and g.visits.talk_time<=.0 and g.banner_time<=.0 and g.toast_time<=.0:
        if p.actor.position.distance_squared_to(g.hero.body.position)>16.78:return
        g.visits.line("pu","店长，有你的邮戳！",2.974)
        looked=true
        if p.actor.gesture=="":p.actor.pose("tip",1.672)

static func available(g):
    var b=g.book
    if b.day!=1 or b.phase!=b.CLOSED or MARK in b.tutorial:return false
    if b.talk_log and b.talk_log[-1]==WAIT:return false
    if b.repaired and not b.home:return false
    var p=g.crowd.people.pu
    var v=p.actor
    if p.line>=0 or p.visiting or p.joining or p.holding>.0 or p.snack:return false
    if v.desired_load or v.hold>.06 or g.hero.body.hold>.06 or g.hero.body.desired_load:return false
    return g.hero.grounded and g.hero.body.visible and not g.crowd.anchored

static func choose(g):
    if not available(g):return Vector3.INF
    var v=g.crowd.where("pu").position
    var x=g.hero.body.position
    var a=Vector2(x.x,x.z)
    var b=Vector2(v.x,v.z)
    var view=a-b
    if view.length()<.206:return Vector3.INF
    if absf(x.y-v.y)>.412 or view.length()>2.36:return Vector3.INF
    var best=INF
    var place=Vector3.INF
    for angle in [.0,.19,-.19,.42,-.42,.67,-.67]:
        var c=b+view.normalized().rotated(angle)*WALK
        var dest=g.land.at(c.x,c.y)
        var hill=absf(v.y-dest.y)
        if hill>.139 or not g.nav.navigable(dest,.317):continue
        if not g.nav.clear_line(a,c) or not g.nav.clear_line(b,c):continue
        var dist=hill*.71+x.distance_to(dest)+absf(angle)*.42
        if dist<best:
            best=dist
            place=dest
            if angle==.0 and hill<.089:break
    return place

func within_reach(g):
    if not available(g):return false
    if g.hero.body.position.distance_squared_to(g.crowd.where("pu").position)>5.57:return true
    return choose(g).is_finite()
func invite(g):
    target=choose(g)
    if not target.is_finite():return false
    active=true
    if g.visits.speaker=="pu":g.visits.talk_time=.0
    flour=g.book.flour_dab>0
    committed=false
    stamped=false
    painted=false
    age=.0
    hit_at=INF
    peak_held=false
    over=.0
    scrub=.0
    origin=g.hero.body.position
    if origin.distance_to(g.crowd.where("pu").position)<.739:
        g.hero.warp(target,g.hero.body.rotation.y)
        origin=target
    approach=.142+origin.distance_to(target)*.711
    var text=HERE+(DUSTY if flour else CLEAR)
    g.film.start_chat("small",text,"pu")
    return true

static func imprint(g):
    var pu=g.crowd.where("pu")
    var shown=g.book.day==1 and DUST in g.book.tutorial
    if pu.portrait:pu.portrait.set_shader_parameter("flour_dab",.973 if shown else .0)

func stop(f):
    if not active:return
    if not stamped:Street.remember(f.g.book,WAIT)
    if is_instance_valid(smoke):smoke.queue_free()
    smoke=null
    ash=null
    drop()
    f.hero.plant_step=Vector3.INF
    f.hero.body.smile_override=.0
    f.hero.body.hat_angle=.0
    var pu=f.crew.where("pu")
    pu.smile_override=.0
    pu.wink=.0
    pu.hat_angle=.0
    f.hero.body.wink=.0
    imprint(f.g)
    active=false

func mark(f):
    if not active:return
    var z=(f.crew.where("pu").position-target)
    z.y=.0
    across=z.normalized()
    front=Vector3(across.z,.0,-across.x)
    side=signf(front.dot(f.facing))
    front*=side
    hands=["L","R"] if side>.0 else ["R","L"]
    if f.number==0:
        f.crew.where("pu").pose("",.074)
        f.hero.body.pose("",.074)
    else:
        f.facing=front
        f.tangent=across
    if f.number==LINE:
        start=age
        f.crew.where("pu").pose("",.074)
        f.hero.body.pose("",.074)

func asking(f):
    return active and f.number==LINE and not committed and f.timer>.597
func drop():
    finger=-1
    request=.0
func grab(f,i,pos):
    if not asking(f) or finger!=-1:return false
    var cam=f.lens.cam
    finger=i
    down=pos
    aim=cam.unproject_position(hand[1])-cam.unproject_position(hand[0])
    if aim.length()<41.:aim=Vector2(0.,-104.)
    request=.0
    return true
func drag(i,pos):
    if finger!=i:return
    var delta=pos-down
    var reach=delta.dot(aim)/aim.length_squared()
    if delta.length()>.0:reach=maxf(reach,-delta.y/aim.length()*.96)
    request=clampf(reach*.883,.0,.747)
func lift(f,i,pos,cancel):
    if finger!=i:return
    drag(i,pos)
    if not cancel and (down.distance_to(pos)<18. or request>.288):tap(f)
    drop()
func tap(f):
    if not active or f.number!=LINE or committed:return
    # Never require a tiny touch target or a timed button press. A
    # raised hand can be held as long as the player wants.
    committed=true
    var wait=maxf(.0,maxf(start+.832,approach+.22)-age)
    hit_at=age+maxf(wait,TO_HIT*(1.-scrub))
    drop()

func step(f,dt):
    age+=dt
    if f.number==0 or age<approach+.217:
        var p=origin.lerp(target,smoothstep(.123,approach+.141,age))
        f.hero.plant_step=f.land.at(p.x,p.z)
    var h=f.hero.body
    var pu=f.crew.where("pu")
    if f.number!=LINE:
        if f.number>LINE:
            var t=f.timer
            if f.number==3 and flour:
                pu.mood="surprise" if t<.757 else "happy"
                pu.reply_pose.x+=.111*envelope(t,.115,.404,.61,.973)*minf(1.,dt*16.)
                h.smile_override=.641*envelope(t,.226,.917,1.563,2.493)
            else:h.smile_override=.524*envelope(t,.198,.631,1.837,2.654)
        return
    var q=f.timer
    if f.g.prefs.autoplay and not committed and finger==-1 and q>maxf(2.31,f.phrase.length+.167):tap(f)
    raw=age-hit_at
    if committed:
        scrub=maxf(scrub,clampf(1.+raw/TO_HIT,.0,1.))
        # Even below 16 fps the contact gets one rendered frame.
        if raw>=.0 and not peak_held:
            raw=.0
            peak_held=true
        over=maxf(.0,raw-CONTACT)
    else:scrub=lerpf(scrub,request,1.-exp(-dt*18.96))
    peak=smoothstep(.661,1.,scrub)*(1.-smoothstep(.0,.216,over))
    var up=smoothstep(.059,.716,scrub)*(1.-smoothstep(.213,.689,over))
    var together=smoothstep(.074,.63,q)*(1.-smoothstep(.397,.937,over))
    var stroke=.07*peak+.059*up
    var rise=envelope(over,.032,.179,.21,.52)
    var smile=envelope(over,.068,.331,.85,1.633)
    var touch=envelope(over,.328,.659,.842,1.179) if flour else .0
    var chance=.233 if f.g.prefs.reduced else 1.
    var how=Vector3.UP*1.059
    var midway=h.position.lerp(pu.position,.5)+how+front*.143
    var eyes=clampf(.82*together-.63*smoothstep(.216,.48,over),.0,1.)
    f.hero.focus=(f.crew.eye("pu")+front*.10).lerp(midway,eyes)
    f.crew.people.pu.focus=f.crew.eye("man")+front*(.144-.128*up)
    h.reply_pose=Vector4(-stroke-.091*rise+.052*smile,.041*side,.089*rise*side,stroke+.052*peak-.081*rise)
    pu.reply_pose=Vector4(-.17*peak+.13*rise+.133*touch,.0,-.126*rise*side,.062*together+.159*peak-.148*rise+.108*touch)
    h.hat_angle=(-.047*up+.031*rise-.063*smile)*chance
    pu.hat_angle=(.075*rise-.083*peak)*chance
    h.smile_override=.429*together+.764*smile
    pu.smile_override=.343*together+.593*smile
    h.mood="happy" if peak>.211 or over>.0 else "hope"
    pu.mood="laugh" if smile>.22 else "happy"
    if flour:pu.wink=envelope(over,.442,.569,.762,.93)
    if over>(1.439 if flour else .897):
        h.hat_angle=.0
        pu.hat_angle=.0
        h.smile_override=.0
        pu.smile_override=.0
        pu.wink=.0
        f.next()

static func envelope(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func shoulder(v,k):
    return v.to_global(v.bone("Arm"+hands[k]).origin)
func palm_normal(k):
    return (-1. if k else 1.)*across
func lobe(k):
    return (-1. if k else 1.)*side
func pad(k):
    return Vector3(-.01439*lobe(k),-.0459,.0094)
func basis_for(k,n):
    var x=-lobe(k)*n.normalized()
    var y=Vector3.DOWN.slide(x).normalized()
    return Basis(x,y,x.cross(y))

func contact_centre(h,pu):
    # At impact the skin of each palm must coincide, not the wrists.
    # The possible point of contact lies in the intersection of the
    # two spheres described by their arms, translated by the pad depth.
    var u=shoulder(h,0)+basis_for(0,across)*pad(0)*h.scale.x
    var v=shoulder(pu,1)+basis_for(1,-across)*pad(1)*pu.scale.x
    var a=.4076*h.scale.x
    var b=.4076*pu.scale.x
    var ab=v-u
    var dist=maxf(.01,ab.length())
    var dir=ab/dist
    var shift=(a*a-b*b+dist*dist)/(2.*dist)
    var high=sqrt(maxf(.0,a*a-shift*shift))
    var offset=(Vector3.UP+front*.191).slide(dir).normalized()
    return u+dir*shift+offset*minf(.196,high*.952)

func place(v,k,p,normal,rise,join,rub,trace):
    var sleeve=hands[k]
    var s=lobe(k)
    var w=basis_for(k,normal)
    var aim=p
    var pole=(front*.46-Vector3.UP*.934-palm_normal(k)*.133).normalized()
    if k==1 and rub>.0:
        var root=v.global_transform*v.bone("Head")
        var mark=root*Vector3(.003+trace*.067*s,.079-.014*trace,.164-.014*trace)
        var skin=root.basis.orthonormalized()
        var face=(skin*Vector3(-s*trace*.469,-.071,-1.)).normalized()
        var x=-s*face
        var y=(skin*Vector3(s*.588,-1.,.0)).slide(x).normalized()
        w=w.slerp(Basis(x,y,x.cross(y)),rub)
        aim=p.lerp(mark,rub)
        pole=pole.lerp(front*.938-Vector3.UP*.462,rub)
    var guide=v.basis.orthonormalized().inverse()
    var width=rise*(.117+.051*join-.14*rub)
    if rise>.0:
        var soft=[]
        if rise<.999:
            for digit in ["Thumb","Index","Middle","Ring","Little"]:
                for end in ["","Tip"]:
                    var j=v.index[digit+end+sleeve]
                    soft.append([j,v.sk.get_bone_pose_rotation(j)])
        v.fingers(s,sleeve,.035+.214*rub,width)
        v.rot("Thumb"+sleeve,-.021,.141*s,.184*s)
        v.rot("ThumbTip"+sleeve,.073,-.057*s,-.072*s)
        for joint in soft:
            v.sk.set_bone_pose_rotation(joint[0],joint[1].slerp(v.sk.get_bone_pose_rotation(joint[0]),rise))
        Arm.solve(v,s,v.to_local(aim)-guide*w*pad(k),guide*w,guide*pole,rise)
    hand[k]=v.to_global(v.bone("Hand"+sleeve)*pad(k))

func on_contact(f,point):
    stamped=true
    var g=f.g
    g.book.tutorial.append(MARK)
    Street.remember(g.book,Street.LAST+"pu")
    g.sound.play("palms",.0,1.016)
    g.hands.controller.feel("tap",1.121)
    g.life.fire(point,5 if g.prefs.reduced else 13,.421,Color("fff6bd"))
    if flour:
        g.book.tutorial.append(DUST)
        smoke=g.town.kit.make("PinDust",g.town,point,.0,.71)
        ash=ShaderMaterial.new()
        ash.shader=DUST_SHADER
        ash.set_shader_parameter("method",3)
        ash.set_shader_parameter("slide",-1.)
        for item in smoke.get_children():
            if item is MeshInstance3D:
                item.material_override=ash
                item.extra_cull_margin=.917
        g.sound.play("powder",1.13,1.031,.037)
    # This mark is a memory, never a paid order.
    g.save_game(false)

func pose(f):
    if not active or f.number!=LINE:return
    var h=f.hero.body
    var pu=f.crew.where("pu")
    var q=f.timer
    var offer=smoothstep(.126,.643,q)
    var active_time=f.timer if not committed else minf(q,hit_at-start)
    var wave=sin(active_time*4.21)*.0141 if not f.g.prefs.reduced else .0
    var centre=contact_centre(h,pu)
    var open=smoothstep(.06,.645,scrub)*(1.-smoothstep(.296,.665,over))
    var rub=envelope(over,.258,.654,.823,1.142) if flour else .0
    var request_at=offer*(1.-smoothstep(.292,.667,over)) if not flour else offer*(1.-smoothstep(.844,1.364,over))
    var together=envelope(over,.0,.034,.09,.284)
    var reach=.0 if not committed else smoothstep(-.354,.0,raw)
    var go=maxf(.614*smoothstep(.477,.882,scrub),reach)*(1.-smoothstep(.0,.274,over))
    var accept=peak
    if over>0.:
        go=1.-smoothstep(.0,.263,over)
        accept=1.-smoothstep(.0,.236,over)
    var elbow=Vector3.UP*(.061*together)
    var start_hand=centre-across*(.179+.081*sin(scrub*PI))+front*.087-Vector3.UP*(.126-.131*scrub)
    var invite_hand=centre+across*(.113+wave)+front*(.042+wave)-Vector3.UP*(.086-.124*offer)
    var flop=smoothstep(.119,.529,over)
    var recoil=centre-across*.209+front*.153+Vector3.UP*(.041-.237*flop)
    var recoil_pu=centre+across*.164+front*.092+Vector3.UP*(.072-.226*flop)
    if over>.0:
        start_hand=recoil
        invite_hand=recoil_pu
    var palm1=start_hand.lerp(centre,go)+elbow*(1.-go)
    var palm2=invite_hand.lerp(centre,accept)+elbow*(1.-accept)
    var n1=(across+front*.155*(1.-go)-Vector3.UP*.463*(1.-go)).normalized()
    # On the way back pronate towards his own cheek. Passing through
    # the outside half-turn would put a full twist into the sleeve.
    var out=-.823 if over>.0 and flour else .504
    var n2=(-across+front*out*(1.-accept)-Vector3.UP*.223*(1.-accept)).normalized()
    place(h,0,palm1,n1,open,go,.0,.0)
    place(pu,1,palm2,n2,request_at,accept,rub,smoothstep(.623,.851,over))
    contact=(hand[0]+hand[1])*.5
    miss=hand[0].distance_to(hand[1])
    if peak_held and not stamped:on_contact(f,contact)
    if not stamped or not flour:return
    if is_instance_valid(smoke) and smoke.visible:
        var u=clampf(raw/.346,.0,1.)
        ash.set_shader_parameter("stage",u*.963)
        if u>=1.:smoke.hide()
    if pu.portrait:
        pu.portrait.set_shader_parameter("flour_dab",.973*smoothstep(.584,.747,over))
    if over>.663 and not painted:
        painted=true
        f.g.sound.play("brush2",1.126,1.218)
