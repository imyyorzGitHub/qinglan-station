extends RefCounted
## Xiaoman's box camera. A subject is an existing actor in the village,
## never a copy. The lens can keep moving when their gesture is held.
const NAMES={"lin":"外婆","gu":"顾先生","pu":"阿浦","su":"阿穗","tao":"陶叔","lan":"妈妈","zhu":"阿珠"}
const PEOPLE=0
const KITTEN=1
const DUCK=2
const TIT=3
const PAPER=4
var g
var c
var flight=preload("res://actors/air_portrait.gd").new()
var pair=preload("res://actors/two_shot.gd").new()
var focus={}
var options=[]
var preferred={}
var frozen=false
var delay=.0
var yaw=.0
var pitch=.0
var zoom=1.
var toward=.0
var tilt=.0
var extent=1.
var pivot=Vector3.ZERO
var margin=.0
var manual=false
var chosen_side=.0
var blink=.0
var elapsed=.0
var dt_camera=.0
var home=Vector3.ZERO
var name:
    get:return focus.label if focus else ""
var active:
    get:return not focus.is_empty()

func setup(game):
    g=game
    c=g.lens

func enter(auto_pair=true):
    clear()
    discover()
    if auto_pair:pair.catch(self)

func clear():
    pair.leave()
    frozen=false
    delay=.0
    blink=.0
    options.clear()
    preferred={}
    focus={}

func caption():
    if not focus:return ""
    if flight.active:return flight.name
    if pair.framed:return pair.caption
    match focus.family:
        PAPER:
            var post=g.moments.post
            if not post.address:return "花形蜡印"
            return post.title() if zoom<.751 else "小满收"
        KITTEN:
            var a=g.stoop.leaves
            if a.flower and a.streak>=.423:return "鼻尖上的花"
            if a.state=="spring":return "扑进落叶里"
            if a.chase:return "追风的麦粒"
            if g.book.flour_dab==2:return "面粉小胡子"
        DUCK:return "池边的小船队"
        TIT:
            return "起飞的山雀" if node().position.y-g.land.floor_y(node().position.x,node().position.z)>.4 else "山雀的早饭"
        PEOPLE:
            if focus.key=="lin" and g.stoop.working:return "外婆扫过的清晨"
            if focus.key=="tao" and g.smith.working:return "陶叔的锤声"
            if focus.key=="zhu":return "沙滩上的阿珠"
            if node().gesture=="wave":return name+"在招手"
            if node().seated:return "长椅上的"+name
    return name

func node()->Node3D:
    return focus.body

func offer(key,label,v,family,reach,base_span,weight=.0):
    if not is_instance_valid(v) or not v.visible:return
    var d=v.global_position.distance_to(g.hero.body.global_position)
    if d>reach:return
    var score=d+weight
    var target={"body":v,"label":label,"family":family,"key":key,"span":base_span,"score":score}
    options.append(target)
    if not preferred or preferred.score>score:preferred=target

func discover():
    options.clear()
    preferred={}
    # Her first chase now ends across the square. If the visitor
    # opens the camera as the petal lands, don't steal the focus for
    # somebody passing on their way to work in the foreground.
    var chase=g.stoop.leaves
    var weight=-.77
    if chase.chase:
        weight=-11.824 if chase.state in ["watch","spring","investigate"] else -2.486
    offer("cat","麦粒",g.pets.cat,KITTEN,11.2,.94,weight)
    for key in g.crowd.people:
        var v=g.crowd.where(key)
        offer(key,NAMES[key],v,PEOPLE,10.36,(1.91 if v.seated else 2.08)*v.scale.y,-.24)
    var z=g.sands.kid
    if z:offer("zhu","阿珠",z,PEOPLE,10.36,2.15*z.scale.y)
    for j in g.pets.pond.family.size():
        var v=g.pets.pond.family[j]
        offer("duck"+str(j),"鸭妈妈" if j==0 else "小鸭",v,DUCK,8.,1.07*v.scale.y,-.45 if j==0 else .44)
    for j in g.birds.birds.size():
        var v=g.birds.birds[j].body
        offer("tit"+str(j),"山雀",v,TIT,6.66,.436*v.scale.y,1.211)
    var post=g.moments.post
    if post.ready(g.moments) and not flight.active:
        offer("envelope","信封",post.letter,PAPER,2.,.184,-20.)
    delay=.32

func advance(by):
    if flight.active:
        flight.frame(self,flight.setting+by,flight.side,false)
        return
    if not focus:
        switch()
        return
    if focus.family==PAPER:
        g.moments.post.other(self,by)
        return
    discover()
    if not options:
        back()
        return
    var j=options.find_custom(func(row):return row.body==node())
    var row=options[posmod(j+by,options.size())]
    if row.body==node():
        detail()
        return
    point_at(row)

func detail():
    var close=.53
    if focus.family==PAPER:close=.267 if g.moments.post.address else .326
    extent=close if extent>.72 else 1.
    blink=.262
    g.sound.play("focus",-9.,1.124)

func switch():
    if flight.active:
        flight.follow(self)
        return
    if active:
        back()
        return
    var m=g.moments
    if m.chosen==m.LETTER and not m.post.ready(m):
        # She needs a moment to lift the paper. A quick 7 followed by V
        # should never send the lens past her hand to a passer-by.
        m.unfold=true
        frozen=false
        return
    if not preferred or m.post.ready(m) or preferred.family==PAPER:discover()
    if preferred:point_at(preferred)
    else:g.tell("走近想拍的街坊或小动物吧。")

func pick(p):
    if flight.active:return false
    if g.mode!="photo" or g.modal!="":return false
    var cam=c.cam
    var origin=cam.project_ray_origin(p)
    var ray=cam.project_ray_normal(p)
    var m=g.moments
    if m.post.ready(m) and preferred.get("family")!=PAPER:discover()
    var best=INF
    var choice={}
    var tolerance=.032 if g.touch else .014
    # Project against a capsule around each actor. The smallest subjects
    # still get a fingertip's worth of area in a wide shot.
    for q in options:
        var v=q.body
        if not v.visible:continue
        if q.family==PAPER:
            if not m.post.ready(m):continue
            var paper_depth=m.post.touch_depth(origin,ray,g.touch)
            if paper_depth<best and g.nav.camera_space(origin,ray,paper_depth,true)>=paper_depth-.55:
                choice=q
                best=paper_depth
            continue
        var center=v.global_position
        var width=q.span*[.131,.263,.197,.241][q.family]
        if q.family==KITTEN:
            center=g.pets.back.global_position
        elif q.family==PEOPLE:center+=Vector3.UP*q.span*.414
        elif q.family==TIT:center+=Vector3.UP*q.span*.277
        var rel=center-origin
        var depth=ray.dot(rel)
        if depth<=.0 or depth>=best:continue
        var h=q.span*.309 if q.family==PEOPLE else .0
        var upper=Vector3.UP*clampf((ray*depth-rel).y,-h,h)
        var reach=rel+upper
        var room=maxf(width,depth*tolerance)
        if reach.distance_to(ray*ray.dot(reach))>room:continue
        if g.nav.camera_space(origin,ray,depth,true)<depth-.55:continue
        choice=q
        best=depth
    if not choice:return false
    if active and choice.body==node():detail()
    else:point_at(choice)
    return true

func hold():
    if flight.active:
        flight.leave(self)
        return
    frozen=not frozen
    blink=.238
    g.sound.play("focus",-7.,1.15 if frozen else .87)

func pace():
    if not active:return 1.
    if pair.framed and pair.alive(g):return .403
    if focus.family==KITTEN and g.stoop.leaves.state in ["spring","investigate"]:return .291
    return .63

func back():
    if flight.active:
        flight.leave(self)
        return
    if not active:return
    if focus.family==PAPER:g.moments.post.reset_stamp()
    pair.framed=false
    focus={}
    blink=.324
    g.sound.play("focus",-8.,.896)
    c.snap_angle(home.x,home.y,home.z)
    c.pursuit(.0)
    discover()

func point_at(q):
    pair.framed=false
    if not active:home=Vector3(c.goal_yaw,c.goal_pitch,c.goal_radius)
    focus=q
    elapsed=.0
    if focus.family==PAPER:
        g.moments.post.turn_page(self,true)
        return
    tilt=[.123,.173,.219,.261][focus.family]
    extent=1.
    portrait()

# Approximate vertical shapes for bodies, sleeves and the moving broom.
# A subject close to the camera can be blocked by a single shin.
func occlusion(aim,dir,r,at,h,width):
    var rel=at-aim
    var d=Vector2(dir.x,dir.z)
    var along=d.dot(Vector2(rel.x,rel.z))/d.length_squared()
    if along<.071 or along>r+width:return .0
    rel.y+=clampf(along*dir.y-rel.y,.0,h)
    var gap=rel.distance_to(dir*minf(r,along))
    return (1.-smoothstep(.78*width,1.47*width+.07,gap))*(.85+.39*along/r)

func screen_cost(aim,dir,r):
    var cost=occlusion(aim,dir,r,g.hero.body.global_position,1.65,.411)
    for v in options:
        if v.family==PAPER or v.body==node() or not v.body.visible:continue
        var w=[.199,.266,.164,.177][v.family]*v.span
        var h=[.829,.61,.342,.561][v.family]*v.span
        cost+=occlusion(aim,dir,r,v.body.global_position,h,w)
    if focus.family==KITTEN and g.stoop.working:
        var brush=g.stoop.touchpoint
        cost+=occlusion(aim,dir,r,brush,.379,.242)
        cost+=occlusion(aim,dir,r,brush,1.179,.102)
    return cost

func portrait():
    if active and focus.family==PAPER:
        g.moments.post.turn_page(self,not g.moments.post.address)
        return
    if flight.active:
        flight.frame(self,flight.setting,-flight.side,true)
        return
    if pair.framed:
        pair.compose(self,true)
        return
    var base=heading()
    manual=false
    var good=-1000.
    # Stay clear of walls and avoid looking through the photographer.
    # Start a little to one side of the face so the background has depth.
    var aim=subject(extent)
    var r=distance_for(extent)
    for side in [.447,-.447,.811,-.811,.053,1.173,-1.173,1.56,-1.56]:
        var dir=outward(base+side,tilt)
        var room=g.nav.camera_space(aim,dir,r)
        var cost=absf(absf(side)-.447)*.87+maxf(.0,1.-room/r)*4.35
        cost+=4.664*screen_cost(aim,dir,room)
        if focus.family==KITTEN and g.stoop.leaves.chase:
            cost+=.86*absf(side+.587)
        if -cost>good:
            chosen_side=side
            good=-cost
    toward=broom_angle() if by_the_broom() else base+chosen_side
    yaw=toward
    pitch=tilt
    zoom=extent
    pivot=subject(zoom)
    blink=.33
    g.sound.play("focus",-6.,.953+.039*focus.family)
    frame(.0,true)

func by_the_broom():
    return focus.family==KITTEN and g.stoop.leaves.state in ["watch","spring","investigate"]

func broom_angle():
    # The sheltered side of the lane frames the kitten against the trees.
    # Stay just in front of the skirt and the parked end of the broom.
    var dir=g.stoop.root.global_basis*Vector3(.647,.194,-.992)
    return atan2(dir.x,dir.z)

func heading():
    var dir=node().global_basis.z
    if focus.family==KITTEN:
        var face=g.pets.face.global_basis.z
        dir=g.pets.back.global_basis.z.lerp(face,.91 if g.stoop.leaves.state=="run" else .326)
    return atan2(dir.x,dir.z)

func subject(scale_factor):
    if focus.family==PAPER:return g.moments.post.subject(scale_factor)
    if flight.active:return flight.subject(self,scale_factor)
    if pair.framed:return pair.subject(self,scale_factor)
    var v=node()
    var near=1.-smoothstep(.442,1.058,scale_factor)
    match focus.family:
        PEOPLE:
            var face=v.to_global(v.bone("Head")*Vector3(.0,.101,.071))
            var chest=v.to_global(v.bone("Chest")*Vector3(.0,.01,.068))
            var body=chest.lerp(v.global_position,.156)
            return body.lerp(face,near)
        KITTEN:
            var face=g.pets.face.global_position
            return g.pets.back.global_position.lerp(face,.438+.562*near)
        DUCK:return v.to_global(Vector3(.0,.061+.036*near,.014+.083*near))
        TIT:return v.breast.global_position.lerp(v.head.global_position,.31+.69*near)
    return v.global_position

func distance_for(scale_factor):
    if flight.active:return flight.rail*maxf(1.,1.+(scale_factor-1.)*.349)
    if pair.framed:return (3.47 if pair.key=="cat" else 3.812)*(1.+maxf(.0,scale_factor-1.)*.421)
    return maxf(.884,focus.span*[1.39,1.796,1.631,2.31][focus.family])*(1.+maxf(.0,scale_factor-1.)*.421)

func outward(bearing,up):
    return Vector3(sin(bearing)*cos(up),sin(up),cos(bearing)*cos(up))

func adjust(angle):
    manual=true
    toward-=angle.x
    if focus.family==PAPER:
        toward=clampf(toward,-.311,.311)
        tilt=clampf(tilt+angle.y,-.172,.369)
        return
    tilt=clampf(tilt+angle.y,-.249,1.267)

func magnify(steps):
    var paper=focus.get("family")==PAPER
    extent=clampf(extent*exp(steps*.391),.229 if paper else .301,1.187 if paper else 2.417)

func update(dt):
    if g.mode!="photo":return
    dt_camera=dt
    if pair.timing and not pair.alive(g):pair.timing=false
    delay-=dt
    blink=maxf(.0,blink-dt)
    if delay<=.0 and not frozen:discover()

func frame(dt,instant=false):
    if not active:return
    if not is_instance_valid(node()) or not node().visible:
        back()
        return
    if not frozen and node().global_position.distance_squared_to(g.hero.body.global_position)>225.:
        back()
        return
    elapsed+=dt
    if focus.family==PAPER:
        g.moments.post.frame(self,dt,instant)
        return
    if not manual and not frozen and not g.prefs.reduced:
        var aligned=by_the_broom()
        var angle=broom_angle() if aligned else heading()+chosen_side
        var gap=angle_difference(toward,angle)
        # A small head turn should not swing an entire horizon.
        var speed=1.221 if focus.family!=TIT else .638
        var free=.0 if aligned else (.121 if focus.family==KITTEN else .267)
        toward+=clampf(gap-signf(gap)*minf(free,absf(gap)),-dt*speed,dt*speed)
    yaw=lerp_angle(yaw,toward,1.-exp(-dt*17.))
    pitch=lerpf(pitch,tilt,1.-exp(-dt*14.))
    zoom=lerpf(zoom,extent,1.-exp(-dt*12.1))
    var to=subject(zoom)
    var span=focus.span*zoom
    if instant:pivot=to
    else:
        pivot=pivot.lerp(to,1.-exp(-dt*13.))
        pivot=to+(pivot-to).limit_length(.142*span)
    var dir=outward(yaw,pitch)
    var r=distance_for(zoom)
    var home_view=flight.active and flight.inherited and is_equal_approx(yaw,flight.original.x) and is_equal_approx(pitch,flight.original.y)
    var room=r if home_view else g.nav.camera_space(pivot,dir,r)
    if not manual and by_the_broom() and absf(angle_difference(yaw,broom_angle()))<.551:
        var across=g.stoop.root.to_local(pivot)
        var clear=1.173+maxf(.0,across.z-1.17)
        room=lerpf(room,minf(clear,r),1.-smoothstep(.014,.551,absf(angle_difference(yaw,broom_angle()))))
    margin=room if instant else move_toward(margin,room,minf(1.,dt*9.32)*absf(room-margin)+dt*1.3)
    var eye=pivot+dir*margin
    eye.y=maxf(eye.y,g.land.floor_y(eye.x,eye.z)+.127)
    var fov=clampf(rad_to_deg(2.*atan(.5*span/eye.distance_to(pivot))),7.31,82.)
    if flight.active:flight.render(self,eye,pivot,fov)
    elif instant:c.staging(eye,pivot,fov,.0)
    else:c.track(eye,pivot,fov)
