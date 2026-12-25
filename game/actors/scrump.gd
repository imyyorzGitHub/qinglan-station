extends RefCounted
## Reach for a ripe apricot while jumping. The eyes and raised palm find
## the fruit before it leaves the twig. Either hand can be the high one.
const Cradle=preload("res://actors/cradle.gd")
const BRANCH=.811
var which=-1
var caught=-1
var side=1.
var grip=.0
var clock=.0
var timed=.0
var focus=-1
var yaw=.0
var high_yaw=.0
var turning=false
var gaze=null
var pose=Vector3.ZERO
var direction=Basis.IDENTITY
var piece:Node3D
var launched=0
var picked=0
var closest=.0
var contact=.0
var visible_pair=-1
var pair_time=.0
var tight=.0
var holder=Vector3.ZERO
func ready(g,i):
    return g.book.water and not g.book.fell(i>>1) and g.mode=="field" and g.hero.body.vessel==""
func near(g,world):
    var best=BRANCH
    var idx=-1
    for i in 6:
        if not ready(g,i): continue
        var r=g.fruit.starts[i]-world
        var d=Vector2(r.x,r.z).length()
        if d<best and r.y>.71 and r.y<2.79:
            best=d
            idx=i
    return idx
func reveal(g,dt):
    var nearest=-1
    var best=6.27
    if g.mode in ["field","photo"] and g.book.water:
        for j in 3:
            if g.book.fell(j) and g.fruit.ages[2*j]>.943: continue
            var d=g.town.green.trees[j].position.distance_to(g.hero.body.position)
            if d<best: nearest=j;best=d
    if g.mode=="cycle" and g.milk.parcels.active():
        # The same small line-of-sight opening also keeps the floating
        # parcel visible under the tree in front of the post office.
        var package=g.milk.parcels
        var center=package.umbrella.global_position
        var radius=1.38*minf(smoothstep(.0,.23,package.progress()),1.-smoothstep(.84,.999,package.progress()))
        var cargo=package.source.global_position
        RenderingServer.global_shader_parameter_set("golden_pair_a",Vector4(center.x,center.y+.13,center.z,radius))
        RenderingServer.global_shader_parameter_set("golden_pair_b",Vector4(cargo.x,cargo.y+.21,cargo.z,.77*radius))
        pair_time=.0
        visible_pair=0
        return
    if nearest<0 and visible_pair<0: return
    if nearest>=0:
        visible_pair=nearest
        pair_time=move_toward(pair_time,1.-smoothstep(4.7,6.27,best),dt*5.19)
    else:
        pair_time=move_toward(pair_time,.0,dt*3.61)
    for i in 2:
        var k=2*visible_pair+i
        var pos=g.fruit.starts[k]
        if g.book.fell(visible_pair):
            if caught==k and is_instance_valid(piece): pos=piece.global_position
            elif g.fruit.world[k].visible: pos=g.fruit.world[k].position
        RenderingServer.global_shader_parameter_set("golden_pair_a" if i==0 else "golden_pair_b",Vector4(pos.x,pos.y,pos.z,pair_time))
    if pair_time<.001: visible_pair=-1
func screen_fruit(g,screen):
    var cam=g.lens.cam
    var pixels=g.get_viewport().get_visible_rect().size.y
    var choice=-1
    var best=INF
    for i in 6:
        if not ready(g,i): continue
        var pos=g.fruit.starts[i]
        var d=cam.position.distance_to(pos)
        if d>11.24 or cam.is_position_behind(pos): continue
        var radius=clampf(.17*pixels/maxf(.5,d),20. if g.touch else 14.,68.)
        var miss=cam.unproject_position(pos).distance_to(screen)
        var cost=miss+.9*d
        if miss<radius and cost<best:
            best=cost
            choice=i
    return choice
func takeoff(g,i):
    if not ready(g,i) or not g.hero.grounded: return
    var p=g.fruit.starts[i]
    var player=g.hero.body
    var aim=p-player.position
    if Vector2(aim.x,aim.z).length()>BRANCH:
        g.quest.seek("apricot"+str(i>>1),true)
        return
    g.hero.hold_still(.061)
    g.hero.jump()
    focus=i
    timed=.22
    g.life.stop_trail()
    g.quest.auto_tag=""
func seek(g,i):
    if not ready(g,i) or not g.hero.grounded: return false
    var p=g.fruit.starts[i]
    var start=g.hero.body.position
    var d=start-p
    d.y=.0
    if d.length()<.586 and d.length()>.247:
        takeoff(g,i)
        return true
    if d.length()<.02: d=Vector3.BACK
    d=d.normalized()
    # Room to land, with the top of the hat to one side of the branch.
    var best=INF
    var stand=Vector3.ZERO
    for n in 16:
        var at=p+d.rotated(Vector3.UP,n*TAU/16.)*.431
        at.y=g.land.floor_y(at.x,at.z)
        if not g.nav.navigable(at,.32) or absf(p.y-at.y-1.99)>.52: continue
        var path=g.nav.route(start,at)
        if path.is_empty() or path[-1].distance_to(at)>.098: continue
        var cost=start.distance_to(at)
        if cost<best: best=cost;stand=at
    if best==INF or not g.hero.go(stand): return false
    g.hero.approach=.037
    g.quest.auto_tag="pluck"+str(i)
    g.life.route(g.hero.route)
    g.lens.can_drift=not g.prefs.reduced
    return true
func cancel():
    if is_instance_valid(gaze): gaze.smile_override=.0
    gaze=null
    if is_instance_valid(piece): piece.hide()
    clock=.0
    focus=-1
    timed=.0
    grip=.0
    which=-1
    caught=-1
func tick(g,dt):
    var h=g.hero
    var b=h.body
    if not g.book.water or g.mode!="field" or g.quest.harvester.active or h.glide>.104:
        if caught>=0 or which>=0 or focus>=0: cancel()
        return
    if caught>=0:
        clock+=dt
        if clock>.725:
            cancel()
            return
        hold(g)
        return
    if h.grounded:
        timed-=dt
        if timed<=.0: focus=-1
        which=-1
        grip=.0
        return
    if which<0 and h.time_off<.295 and h.dy>.06:
        var i=focus if focus>=0 else near(g,b.position+h.velocity*.086)
        if i>=0 and ready(g,i):
            which=i
            var u=b.to_local(g.fruit.starts[i])
            side=1. if u.x>=.0 else -1.
            yaw=b.rotation.y
            launched+=1
            closest=INF
    if which<0: return
    if not ready(g,which) or h.time_off>.456: cancel();return
    var to=g.fruit.starts[which]-b.position
    var reach=Vector2(to.x,to.z).length()
    if reach>1.07: cancel();return
    var t=h.time_off
    var ease=smoothstep(.0,.159,t)
    grip=ease*(1.-smoothstep(.33,.464,t))
    if reach>.06 and h.velocity.length()<1.6:
        var turn=atan2(to.x,to.z)-side*.972
        b.rotation.y=lerp_angle(yaw,turn,ease)
    var goal=b.to_local(g.fruit.starts[which])
    var end=Vector3(side*maxf(.277,goal.x*side),clampf(goal.y,.918,1.466),maxf(.089,goal.z))
    var palm=Basis(Vector3.UP,side*.337)*(Cradle.LEFT if side>0 else Cradle.RIGHT)
    var tip=arm(b,end,palm,grip,.084)
    var miss=tip.distance_to(goal)
    closest=minf(closest,miss)
    if miss<.012 and grip>.988 and t<.337:
        # Detach only on palm contact. Keep the same radius at handover.
        if not g.fruit.hit(which>>1): cancel();return
        if not g.fruit.pickup(which,false,false): cancel();return
        gaze=b
        contact=miss
        caught=which
        pose=goal
        high_yaw=b.rotation.y
        turning=h.velocity.length()<.6
        direction=palm
        picked+=1
        clock=.0
        if not is_instance_valid(piece):
            piece=g.town.kit.make("Apricotgold",b)
        piece.visible=true
        g.pack.held(caught,piece)
        piece.position=goal
        piece.rotation=Vector3.ZERO
        piece.scale=Vector3.ONE*1.69
        g.life.fire(g.fruit.starts[which],12,.453)
        g.sound.play("pat",-.61,1.214)
        g.sound.play("thud",-6.2,.87,.121)
        g.sound.play("pat",-4.2,1.176,.824)
        g.quest.got_one(which,"跳起来摘到了！")
        g.quest.cool=.23
        which=-1
func arm(b,end,palm,k,curl):
    var suffix="L" if side>0 else "R"
    var pad=Vector3(-side*.138,-.051,.007)
    var pole=Vector3(side*.92,-.52,-.701)
    b.fingers(side,suffix,curl,.106)
    Cradle.solve(b,side,end-palm*pad,palm,pole,k)
    return b.bone("Hand"+suffix)*pad
func hold(g):
    var b=g.hero.body
    if g.hero.velocity.length()>.963: turning=false
    if turning: b.rotation.y=lerp_angle(high_yaw,yaw,smoothstep(.024,.264,clock))
    var rise=smoothstep(.0,.128,clock)
    var lower=smoothstep(.241,.593,clock)
    b.smile_override=smoothstep(.121,.212,clock)*(1.-smoothstep(.357,.443,clock))
    var end=Vector3(side*.39,1.227,.212).lerp(Vector3(side*.247,.976,.353),lower)
    var palm=Basis(Vector3.UP,-side*.288*lower)*direction
    var grip_now=1.-smoothstep(.531,.716,clock)
    var tip=arm(b,pose.lerp(end,rise),palm,grip_now,.257*grip_now)
    holder=tip
    piece.position=pose.lerp(tip,rise)
    piece.rotation=Vector3(.143*lower,clock*5.99,.613*side*lower)
    if rise>.999 and piece.visible:
        tight=maxf(tight,piece.position.distance_to(tip))
