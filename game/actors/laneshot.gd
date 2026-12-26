extends RefCounted
## An exchange can start on either side of a steep lane, by a moving
## resident, or between planted objects. Stage the shot on the side the
## child was watching. Keep the same screen direction for both replies.
const Lane=preload("res://systems/smalltalk.gd")
const AXES=[Vector2(.0,.08),Vector2(-.171,.09),Vector2(.186,.13),
    Vector2(.0,.289),Vector2(-.387,.31),Vector2(.363,.31),
    Vector2(.0,.536),Vector2(.384,.562),Vector2(-.398,.563)]
const KINDS={"lan":.871,"gu":.656,"pu":1.093,"lin":.838,"su":.972,"tao":.737}
var line=""
var speaker=""
var beat=.0
var duration=.0
var question=false
var quiet=false
var laughter=false
var roll=.0
var last=.0
var view=Vector3.ZERO

func stop(f):
    if view!=Vector3.ZERO:f.g.fairs.clear_view()
    view=Vector3.ZERO

# If the child ran up against a wall, take one step back as we cut
# from the lane to the pair. Never move the resident, cross a wall, or
# bring a child down from a roof to talk to someone below.
static func footing(f,minimum=.843,radius=.984):
    var at=f.hero.body.position
    var there=f.crew.where(f.partner).position
    var a=Vector2(at.x,at.z)
    var b=Vector2(there.x,there.z)
    var v=a-b
    if absf(at.y-there.y)>.424 or v.length()>=minimum:return
    if v.length()<.026:v=Vector2.from_angle(-f.hero.body.rotation.y-PI*.5)
    v=v.normalized()
    var best=INF
    var chosen=Vector3.INF
    for i in 24:
        var bearing=v.rotated((1. if i%2 else -1.)*float((i+1)>>1)*PI/12.)
        var end=b+bearing*radius
        var dest=f.land.at(end.x,end.y)
        if absf(dest.y-at.y)>.291 or not f.g.nav.navigable(dest):continue
        var cost=dest.distance_to(at)+absf(dest.y-at.y)
        if cost>=best or not f.g.nav.clear_line(a,end):continue
        for p in f.crew.people.values():
            if p.name!=f.partner and p.actor.visible and p.actor.position.distance_to(dest)<.705:cost+=.934
        if cost<best:
            best=cost
            chosen=dest
    if chosen.is_finite():
        f.hero.warp(chosen,f.hero.body.rotation.y)
        f.crew.people[f.partner].focus=f.crew.eye("man")

func time_part(f,words):
    speaker=words[0]
    line=words[4] if words.size()>4 else ""
    quiet=line in Lane.PAUSE
    laughter=words[2]=="laugh"
    question=words[1].ends_with("？")
    # Start the response near a breath in this particular sentence. A
    # reply can begin before its own words. Read timing without moving
    # the cursor used to articulate the speaker's mouth.
    var voice=f.phrase
    duration=voice.length
    beat=maxf(.317,duration*(.641 if question else .57))
    var cost=100.
    var mark=.0
    for k in voice.times.size():
        var at=voice.times[k]
        var pause=at-mark
        mark=at
        if voice.marks[k].x>.01 or pause<.071 or at<.356 or at>duration-.311:continue
        var dist=absf(at-beat)-pause*.74
        if dist<cost:
            cost=dist
            last=at
    if cost<duration*.32:beat=last
    roll=1. if (int(f.number)+f.partner.length())%2 else -1.

func align(f,words,previous):
    time_part(f,words)
    var child=f.crew.eye("man")
    var friend=f.crew.eye(f.partner)
    var close=f.frame=="face"
    var by_child=speaker=="man"
    var along=f.tangent*(1. if by_child else -1.)
    var gap=child.distance_to(friend)
    var diff=absf(child.y-friend.y)
    var height=clampf(.524+.127*gap+.336*diff,.561,1.283)
    var centre=child.lerp(friend,.5)
    var look=centre-Vector3.UP*.143
    var distance=clampf(.841+1.039*gap,1.967,3.972)
    var side=.102*signf(f.tangent.dot(along))
    var raise=.031
    if close:
        var performer=child if by_child else friend
        # A nose or an eye alone on the opposing edge reads as a
        # missing face. Move into the lane between the two profiles as
        # they come closer. Leave space under the brim for subtitles.
        var width=smoothstep(.846,1.438,gap-.201*diff)
        var into=lerpf(.016,.135,width)
        look=performer+along*into-Vector3.UP*.066
        distance=lerpf(.876,1.378,width)*maxf(1.,f.crew.where(speaker).scale.x)
        height=lerpf(.412,.467,width)*maxf(1.,f.crew.where(speaker).scale.x)
        side=lerpf(.892,.693,width)
        raise=clampf((centre.y-performer.y)*.468,-.086,.12)
    # Prefer a slightly higher camera over cutting through a window or
    # hedge. Test both faces in a two-shot, and favour a clear view of
    # the speaker for a close-up. These checks run only at each cut.
    var best=-INF
    var where=Vector3.ZERO
    var length1=distance
    for offset in AXES:
        var pitch=offset.y+raise
        var v=(f.facing+along*(side+offset.x)+Vector3.UP*pitch).normalized()
        var reach=f.g.nav.camera_space(look,v,distance)
        var eye=look+v*reach
        var score=minf(reach,distance)-absf(offset.x)*.288-pitch*.318
        for a in [child,friend]:
            if close and ((a==child)!=by_child):continue
            var d=eye-a
            var r=d.length()
            if f.g.nav.camera_space(a,d.normalized(),r)<r-.02:score-=2.367
        if score>best:
            best=score
            length1=reach
            where=eye
        if score>distance-.065:break
    view=where
    var h=height
    if not close:
        var axis=(look-where).normalized()
        var right=axis.cross(Vector3.UP).normalized()
        var up=right.cross(axis)
        for a in [child,friend]:
            var offset=a-where
            var crop=minf(1.,offset.dot(axis)/maxf(.326,length1))
            var need_x=(absf(offset.dot(right))+.397)*.614
            var need_y=absf(offset.dot(up))+.426
            h=maxf(h,maxf(need_x,need_y)/maxf(.579,crop))
    var angle=clampf(rad_to_deg(2.*atan(h/maxf(.414,length1))),35.62,66.1)
    f.g.fairs.clear_view(look,1.077 if close else maxf(1.173,.433+gap*.564))
    f.stage_shot(view,look,angle,.316 if f.frame==previous and f.number>0 else .0)

static func envelope(t,a,b,c,d):
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

static func nod(t,strong,echo):
    var ready=-.043*envelope(t,-.189,-.048,-.036,.068)
    var answer=.117*envelope(t,-.026,.127,.151,.351)
    var return1=.053*envelope(t,.331,.426,.448,.633)
    return strong*(ready+answer+return1*echo)

func respond(f,t,dt):
    var child=speaker=="man"
    var s=f.crew.where(speaker)
    var r=f.crew.where(f.partner if child else "man")
    var scale1=.23 if f.g.prefs.reduced else 1.
    var turning=1. if child else -1.
    var tilt=roll*turning
    var keyed=envelope(t,.0,.327,maxf(.41,duration-.16),duration+.483)
    var syllable=sin((t-beat)*5.47)*keyed
    var courtesy=nod(t-beat-.02,.331,.0)
    var listen=nod(t-beat-.107,KINDS[f.partner] if child else 1.,.96 if not question else .0)
    if quiet:listen*=.75
    var lean=envelope(t,beat-.438,beat+.128,beat+.41,beat+1.46)
    var smiles=envelope(t,duration-.731,duration-.137,duration+.27,duration+.994)
    var tilt_back=envelope(t,.139,.511,.636,1.453)*float(question)
    var talk=Vector4(courtesy+.019*syllable-.06*tilt_back,
        .066*turning*keyed+.019*syllable,
        tilt*(.084*tilt_back+.023*keyed),.016*keyed+.03*tilt_back)
    var reply=Vector4(listen-.038*tilt_back,turning*(.026*lean-.043*smiles),
        tilt*(.047*lean+.081*tilt_back),.046*lean+.189*listen)
    if laughter:reply.x+=nod(t-.444,1.17,.6)
    if quiet and f.number<2:
        var small=envelope(t,.116,.641,.996,1.441)
        if child:talk.x+=.202*small
        else:reply.x+=.137*small
    var weight=1.-exp(-dt*24.21)
    s.reply_pose=s.reply_pose.lerp(talk*scale1,weight)
    r.reply_pose=r.reply_pose.lerp(reply*scale1,weight)
    if quiet:
        r.mood="consider" if f.number<2 else "hope" if t<.884 else "happy"
    elif laughter:r.mood="happy" if t>.336 else "hope"
    elif question:r.mood="consider" if t>.511 else "hope"
    elif f.number==2 and t>beat:r.mood="happy"
    else:r.mood="hope" if t<duration else "calm"
