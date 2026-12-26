extends RefCounted
## Catch the scent, follow the bun, then look up at the baker. The
## postman points only after the player has independently come to rest.
## His choice uses the same slot as tomorrow's picnic or today's window.
const Steam=preload("res://world/bakery_steam.gd")
const Arm=preload("res://actors/cradle.gd")
const UP=Vector3.UP
const TIP=Vector3(.0051,-.0253,.0016)
const DURATION=2.87
var uid=0
var age=-1.
var waiting=.0
var turn=.0
var attention=.0
var close=.0
var rest=.0
var looked=false
var breathe=.0
var voice=.0
var asked=false
var pointing=.0
var handed=1.
var choice=-1
var slot=-1
var measure=Vector3.ZERO
var aim=Vector3.ZERO
var angle=.0
var word=""
var asked_day=-1
var pointing_at=Vector3.ZERO
var nearby=.0
var stepped=false

static func beat(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func leave():
    age=-1.
    waiting=.0
    turn=.0
    close=.0
    attention=.0
    rest=.0
    looked=false
    breathe=.0
    voice=.0
    pointing=.0
    nearby=.0
    stepped=false
    choice=-1
    slot=-1

func ready(c,p):
    var a=p.actor
    if not c.walking or c.anchored or c.serving or not a.visible:return false
    if p.strolling or p.joining or p.visiting or p.calling_back or p.lead>.0 or p.holding>.0:return false
    return not a.talk and not a.desired_load and not a.seated and not a.gesture and not a.meeting

func choose(c,p):
    var b=c.book
    var a=c.hero.body
    var tray=a.vessel=="Pan"
    var queued=p.line>=0 and p.line<b.tray.size()
    if not tray or not queued:
        slot=-1
        choice=-1
        return a.carry.to_global(Vector3(.0,.137,.0))
    # Look at a particular tart, even if others look just like it.
    if slot<0 or slot>=b.tray.size():
        slot=b.Promise.slot(b,p.line)
        choice=b.tray[slot]
    var buns=a.carry
    var pos=c.trays[slot]+UP*.085
    return buns.to_global(pos)

# Sometimes the player takes one more step along the counter. In that
# case the postman's cap is between the player and the tray. Find enough
# space to lean out beside it before asking. Only one move per stop.
func make_room(c,p,at):
    if stepped or not c.lens_ref or c.lens_ref.style!="follow":return false
    var v=p.actor
    var lens=c.lens_ref.cam
    var right=lens.global_basis.x.slide(UP).normalized()
    var offset=v.position-at
    var shift=offset.dot(right)
    if not p.screened and absf(shift)>.621:return false
    var across=c.hero.body.basis.z.dot(right)
    var first=signf(across) if absf(across)>.34 else 1. if shift>=.0 else -1.
    for width in [.981,.816]:
        for direction in [first,-first]:
            var delta=right*(width*direction-shift)
            if delta.length()>1.365:continue
            var to=v.position+delta
            if to.distance_to(at)>2.427:continue
            # Walk beside the tray, never through the baker.
            var pass_by=Geometry3D.get_closest_point_to_segment(at,v.position,to)
            if pass_by.distance_to(at)<minf(.684,offset.length()-.007):continue
            if not c.nav.navigable(to,.363):continue
            var free=true
            for other in c.people.values():
                if other==p or not other.actor.visible:continue
                var where=other.target if other.pacing() else other.actor.position
                if where.distance_squared_to(to)<.693:
                    free=false
                    break
            if not free or not c.nav.clear_line(Vector2(at.x,at.z),Vector2(to.x,to.z)):continue
            if not c.nav.clear_line(Vector2(v.position.x,v.position.z),Vector2(to.x,to.z)):continue
            if not p.aside.beside(c,p,delta):continue
            stepped=true
            rest=.0
            return true
    return false

func glimpse(c,p,dt,free):
    var v=p.actor
    var h=c.hero
    var x=h.body
    if not free or not ready(c,p) or not Steam.hot(x,c.book) or x.hold<.76:
        if waiting>.0 or looked or age>=.0:leave()
        return
    var near=x.position-v.position
    var distance=near.length()
    var queue=p.line>=0
    var id=x.carry.get_instance_id()
    if uid!=id:
        uid=id
        asked=asked_day==c.book.day
        word=""
        leave()
    if distance>4.1 or absf(near.y)>1.04:
        if waiting>.0 or looked or age>=.0:leave()
        return
    var steady=not h.moving_to and h.grounded and h.actual_speed<.169 and h.velocity.length_squared()<.04
    var front=near.slide(UP).normalized().dot(v.basis.z)
    var sight=front>(-.541 if queue else .134) and distance>.367
    if not h.grounded or h.actual_speed>4.78:sight=false
    if sight and age<.0 and not looked:
        if distance>3.27 or not c.nav.clear_line(Vector2(x.position.x,x.position.z),Vector2(v.position.x,v.position.z)):
            waiting=.0
            return
        waiting+=dt
        if waiting<.082+.078*maxi(0,p.line)+.063*absf(sin(v.diversity)):return
        age=.0
        looked=true
    if age<.0:return
    if p.aside.active():
        age=minf(1.7,age+dt)
        return
    var drift=0.
    if sight:drift=1.-smoothstep(2.247,3.924,distance)
    close=lerpf(close,drift,1.-exp(-dt*8.9))
    var food=choose(c,p)
    if sight:
        if age<=.0:measure=food
        measure=measure.lerp(food,1.-exp(-dt*19.8))
        var delta=food-v.position
        angle=atan2(delta.x,delta.z)
    var want=choice>=0 and p.line==0 and not asked and not p.pacing() and distance<2.54
    if not steady:stepped=false
    if want and sight and steady:
        if make_room(c,p,x.position):return
        if h.show_tray.active():return
        if not p.screened and x.oven_glance.z<.076 and x.pace_in<.28 and not x.gesture and h.show_tray.present(x,v.position):
            rest=.0
            return
        if not p.screened:rest+=dt
    elif not asked:
        rest=.0
    voice=maxf(.0,voice-dt)
    # The gaze may return if she walked past and then came back to
    # offer a closer look. The customer only asks once.
    if want and rest>dt*.5 and rest<dt*1.5 and age>2.19:age=.136
    age+=dt
    var weight=beat(age,.0,.266,2.227,DURATION)*close
    var up=smoothstep(1.316,1.998,age)
    var relish=beat(age,.427,.771,.823,1.239)
    var second=.49*beat(age,.961,1.091,1.127,1.421)
    var inhale=close*(relish+second)
    var joy=close*beat(age,.767,1.086,1.273,1.933)
    var request=beat(voice,.0,.493,1.779,2.191)
    attention=maxf(weight,request*close)
    breathe=inhale
    turn=maxf(weight,request*close)
    aim=measure.lerp(c.eye("man"),maxf(up,.67*request))
    if voice>.0:aim=measure.lerp(c.eye("man"),beat(voice,.0,.282,.587,1.269))
    var reach=close*smoothstep(.652,.989,distance)*(1.-smoothstep(2.361,2.861,distance))
    if not steady or p.pacing() or front<.072:reach=.0
    var offering=beat(voice,.241,.736,1.493,2.087)*reach
    # Keep the point with its pastry. When Xiaoman starts walking,
    # let the elbow fall first rather than flinging the arm after her.
    if steady and sight:pointing_at=measure
    pointing=lerpf(pointing,offering,1.-exp(-dt*(15.6 if steady else 7.12)))
    if attention>.001:
        v.notice_food(aim,attention,.678*joy,inhale)
    if age>DURATION and voice<=.0 and pointing<.001 and not want:age=-1.

func mention(c,p,visits):
    if not word.is_empty() and (not c.walking or c.book.phase!=c.book.BAKED):
        if visits.speaker==p.name and visits.small_line==word:visits.talk_time=.0
        word=""
        voice=.0
        return
    if not c.walking or p.screened or asked or age<.661 or rest<.438 or close<.561 or choice<0 or p.line!=0 or p.actor.gesture:return
    var b=c.book
    if b.phase!=b.BAKED or visits.talk_time>.0:return
    if b.Promise.invited(b,p.name):
        word="我信上那只%s，是它吧？"%b.GOODS[choice]
    elif choice==b.PIE:
        word="小满，我要那只格子杏派！" if b.day==1 else "我闻见杏派啦，留一只！"
    else:
        word="那只甜卷，能留给我吗？" if b.day==1 else "甜卷！我想趁热吃。"
    visits.line(p.name,word,2.429)
    if visits.small_line!=word or visits.talk_time<=.0:
        word=""
        return
    asked=true
    asked_day=b.day
    voice=2.191
    pointing_at=measure
    handed=1. if p.actor.to_local(measure).x>=.0 else -1.

func acknowledge(c):
    # Don't look back over her shoulder or interrupt a deliberate pose.
    var h=c.hero
    var a=h.body
    if voice<=.0 or not c.walking or h.moving_to or not h.grounded or h.actual_speed>.21:return
    if a.oven_glance.z>.01 or a.gesture or a.talk or a.vessel!="Pan":return
    var eye=c.eye("pu")
    if a.basis.z.dot((eye-a.position).normalized())<-.021:return
    var t=2.191-voice
    var warmth=beat(t,.086,.482,1.736,2.174)
    var check_it=beat(t,.52,.931,1.141,1.712)
    var grin=beat(t,.97,1.361,1.529,2.144)
    a.notice_food(eye.lerp(measure,.87*check_it),warmth,.559*grin)

func overhear(c,p):
    if p.line<1 or p.line>3 or not ready(c,p) or p.pacing() or p.actor.oven_glance.z>.01:
        nearby=.0
        return
    var boy=c.people.pu
    var voice_time=boy.scent.voice
    if voice_time<=.0:
        nearby=.0
        return
    var t=2.191-voice_time-.167*(p.line-1)
    nearby=beat(t,.201,.674,1.103,1.739)
    if nearby<=.0:return
    var chin=c.eye("pu")-UP*.079
    var centre=chin.lerp(boy.scent.measure,.38*smoothstep(.74,1.28,t))
    var face=p.actor.basis.z.dot((centre-p.actor.position).slide(UP).normalized())
    if face>.163:
        p.actor.notice_food(centre,.89*nearby,.401*beat(t,.773,1.155,1.285,1.773))

func point(v):
    var k=pointing
    if k<.002:return
    var side=handed
    var id="L" if side>.0 else "R"
    var tool=v.to_local(pointing_at)
    var base=v.bone("Arm"+id).origin
    var dir=tool-base
    if dir.length_squared()<.001:return
    var reach=clampf(dir.length()-.47,.197,.374)
    var wrist=base+dir.normalized()*reach
    wrist.y+=.034
    wrist.x+=side*.026
    var steer=tool-wrist
    if steer.length_squared()<.007:return
    # Solve for this rig's fingertip, not a fixed wrist angle. The
    # hand keeps its thumb on the inside and its palm slightly down.
    var saved={}
    for i in v.knuckles[id]:
        if i>=0:saved[i]=v.sk.get_bone_pose_rotation(i)
    v.fingers(side,id,.87,.026,.86,.03)
    var hand=v.bone("Hand"+id).affine_inverse()
    var knuckle=v.bone("Index"+id).origin
    var fingertip=v.bone("IndexTip"+id)*(TIP*Vector3(-side,1.,1.))
    var index=hand.basis*(fingertip-knuckle)
    var bank=hand.basis*(v.bone("Little"+id).origin-knuckle)
    var base_frame=Arm.grip_axes(index,bank)
    var other=Vector3(.478*side,-1.,-.163)
    var palm=Arm.grip_axes(steer,other)*base_frame.transposed()
    Arm.solve(v,side,wrist,palm,Vector3(.831*side,-1.,.071),k)
    for i in saved:
        v.sk.set_bone_pose_rotation(i,saved[i].slerp(v.sk.get_bone_pose_rotation(i),k))
