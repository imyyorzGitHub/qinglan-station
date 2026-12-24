extends RefCounted
## Life in the flower beds and two small working scenes. An unattended
## garden is safe to leave. Collection commits only when the key closes.
const Syrup=preload("res://actors/syrup.gd")
const Nectar=preload("res://systems/nectar.gd")
const Cradle=preload("res://actors/cradle.gd")
const PLATES=["白雏菊","红虞美人","紫穗花"]
const FILL=Vector3(.09,.1667,.357)
const KEY=Vector3(.09,.4881,.3171)
const SPOUT=Vector3(.09,.3729,.357)
const FRAME=Vector3(.059,.336,.345)
const EYE=Vector3(.0,.695,.0)
const SPAN=4.21
var scouts=preload("res://actors/scouts.gd").new()
var g
var b
var hero
var man
var yard
var kit
var site
var station=-1
var flower=false
var stage=""
var age=.0
var till=.0
var line
var jar
var shelf
var snapped=false
var cap_error=.0
var cork
var juice
var tap
var target
var residual=.0
var rotation=.0
var side=1.
var hand=-1.
var mask=0
var armed=false
var gift=0
var at_work=false
var last_flow=.0
var waiting=.0
var watering=false
var view_from=Vector3.ZERO
var view_at=Vector3.ZERO
var shot_angle=45.
var retry=.0
func setup(game):
    g=game
    b=g.book
    yard=g.yard
    hero=g.hero
    man=hero.body
    kit=g.town.kit
    scouts.setup(g)
    line=Syrup.make(g.town)
    shelf=kit.make("Honeyclip",g.town)
    jar=kit.make("Honeyjar",g.town)
    cork=kit.make("Cork",jar)
    juice=kit.make("RawHoney",jar)
    shelf.hide()
    jar.hide()
func restore():
    scouts.reset()
    line.hide()
    shelf.hide()
    jar.hide()
    stage=""
    mask=0
    watering=false
    man.sprinkle=.0
    site=null
    station=-1

# The placement preview counts the three flower types once each, before
# a bed has been watered. The jar counts only completed return flights.
func relative():
    if yard.selected==b.HIVE: return yard.pin
    var j=b.hive_at()
    if j>=0 and yard.selected in [1,2,3]:return yard.pieces[j].position
    return Vector3.INF
func preview(origin):
    var count=0
    for i in b.purchases.size():
        var kind=int(b.purchases[i][0])
        if not kind in [1,2,3]:continue
        if origin.distance_to(yard.pieces[i].position)<=Nectar.REACH:
            count|=1<<(kind-1)
    if yard.selected in [1,2,3] and origin.distance_to(yard.pin)<=Nectar.REACH:
        count|=1<<(yard.selected-1)
    return count
func caption():
    var p=relative()
    if p==Vector3.INF:return ""
    if yard.selected!=b.HIVE and p.distance_to(yard.pin)>Nectar.REACH: return "蜜蜂飞不到这儿。往金圈里面挪一点吧。"
    var kinds=Nectar.jars(preview(p))
    if kinds==0:return "金圈里种上花，走近浇水，等蜜蜂飞回来。"
    return "金圈里的花有 %d 种，浇水后能接 %d 勺蜜。"%[kinds,kinds]
func can_water(j):
    if g.mode!="field" or not b.home or b.phase not in [b.WAIT,b.CLOSED] or man.desired_load: return false
    return j not in b.watered and not g.rain.covered and b.delivery.is_empty()
func verb(j):
    if j==b.hive_at():
        if scouts.ready(): return "去蜂箱接蜜"
        return "看看蜜蜂"
    return "给"+PLATES[int(b.purchases[j][0])-1]+"浇水"
func enter(j):
    if j<0 or j>=b.purchases.size():return
    if not b.home or man.desired_load or b.phase not in [b.WAIT,b.CLOSED] or not b.delivery.is_empty() or g.rain.covered:
        g.tell("把手里的事忙完，再来找小蜜蜂吧。")
        return
    var kind=b.purchases[j][0]
    if kind not in [1,2,3,b.HIVE]:return
    if kind!=b.HIVE and not can_water(j): return
    station=j
    site=yard.pieces[j]
    flower=kind!=b.HIVE
    mask=0
    gift=0
    age=.0
    waiting=.0
    armed=false
    at_work=false
    rotation=.0
    last_flow=.0
    line.hide()
    shelf.hide()
    jar.hide()
    scouts.detect()
    g.state("hive")
    g.toast_time=.0
    g.gain_time=.0
    g.banner_time=.0
    hero.hold_still(.05)
    hero.focus=site.position+EYE
    choose_side()
    stage="approach"
    if target==Vector3.INF or target.distance_to(man.position)<.041 or not hero.go(target,2.63):
        set_scene()
    elif not flower:
        # The path grid keeps boot clearance for normal running. Walk the
        # last few centimetres up to the shelf at a slower, precise pace.
        var end=hero.route[-1]
        var fine=end.distance_to(target)<.76
        for i in 7:
            if not g.nav.navigable(end.lerp(target,(i+1)/7.),.253):fine=false
        if fine and end.distance_to(target)>.016:hero.route.append(target)
        hero.approach=.019
func choose_side():
    var penalty=INF
    target=Vector3.INF
    if flower:
        var current=man.position-site.position
        for turn in [.0,.42,-.42,.97,-.97,1.76,-1.76,PI]:
            var point=site.position+Vector3(.0,.0,1.079).rotated(Vector3.UP,atan2(current.x,current.z)+turn)
            var spot=g.land.at(point.x,point.z)
            if not g.nav.navigable(spot,.249) or absf(spot.y-site.position.y)>.203:continue
            var cost=spot.distance_to(man.position)
            if cost<penalty: target=spot;penalty=cost
    else:
        # Reach the tap from beside the porch, never through the roof.
        for loc in [Vector3(.389,0,.699),Vector3(-.209,0,.699),Vector3(.296,0,.697),Vector3(-.116,0,.697),Vector3(.09,0,.704)]:
            var p=site.to_global(loc)
            var spot=g.land.at(p.x,p.z)
            if not g.nav.navigable(spot,.259) or absf(spot.y-site.position.y)>.205:continue
            var cost=.42*spot.distance_to(man.position)+.52*absf(spot.y-site.position.y)-.39*absf(loc.x-.09)
            if cost<penalty: target=spot;penalty=cost
func set_scene():
    age=.0
    stage="water" if flower else "watch"
    hero.hold_still(.17)
    if flower:
        var could=g.visits.active.get("su")
        if could!=null and could.site==site:
            g.visits.leave("su")
            g.visits.retry.su=7.3
        var can=kit.make("Sprinkler",null,Vector3.ZERO,.0,.88)
        man.carry_object(can)
        can.scale=Vector3.ONE*.0041
        var toward=(site.position-man.position)
        toward.y=.0
        toward=toward.normalized()
        view_at=man.position.lerp(site.position,.494)+Vector3.UP*.741
        var step=toward.cross(Vector3.UP)
        view_from=choose_eye(view_at,[step*1.88+toward*.63,-step*1.88+toward*.63,
                        step*1.85-toward*.67,-step*1.85-toward*.67],.476)
        hero.focus=site.position+EYE
        shot_angle=43.6
    else:
        tap=scouts.tap
        side=1. if site.to_local(man.position).x>=.09 else -1.
        var at=site.to_global(KEY)
        # Keep the returned goods in the hand nearest the brass key.
        var to=at-man.position
        hand=side
        to.y=.0
        at_work=to.length()<.533 and absf(at.y-man.position.y-.4881)<.213 and site.to_local(man.position).z>.42
        hero.focus=at
        view_at=site.to_global(Vector3(.057+side*.214,.723+.53*(man.position.y-site.position.y),.275))
        view_from=choose_eye(view_at,[site.basis*Vector3(-.971*side,.0,1.773),site.basis*Vector3(-.612*side,.0,1.968),
                site.basis*Vector3(-1.201*side,0.,1.49)],.367)
        if not at_work:
            view_at=site.to_global(Vector3(0.,.586,.19))
            view_from=site.to_global(Vector3(-.41*side,.864,1.38))
        shot_angle=52.41 if at_work else 57.
        jar.global_transform=site.global_transform*Transform3D(Basis.IDENTITY,FILL)
        shelf.global_transform=site.global_transform*Transform3D(Basis.IDENTITY,Vector3(.09+side*.129,.292,.372))
        shelf.show()
        cork.global_transform=shelf.global_transform
        cork.show()
        juice.hide()
        jar.show()
    if not g.prefs.reduced:
        g.lens.staging(view_from,view_at,shot_angle,.625)
    else: g.lens.staging(view_from,view_at,shot_angle,.19)
func choose_eye(at,options,lift):
    var top=Vector3.ZERO
    var highest=-INF
    for j in options.size():
        var d=options[j]+Vector3.UP*lift
        var p=at+d
        var s=0.
        for k in range(5,13):
            var v=at.lerp(p,float(k)/12.)
            if not g.nav.inside(v.x,v.z,.124): s+=.27
        s-=float(j)*.211
        if s>highest:
            highest=s
            top=p
    return top
func turn():
    if g.mode!="hive":return
    if stage=="done":leave();return
    if stage=="water":
        if watering and age>2.39:age=3.23
        return
    if stage=="draw":
        armed=not armed
        g.sound.play("catch",-5.72,1.29 if armed else .981)
        return
    if stage!="watch":return
    if not scouts.ready():
        if scouts.returning():waiting=2.5
        else:leave()
        return
    stage="draw"
    age=.0
    armed=true
    till=.0
    mask=scouts.ready()
    if at_work:
        man.raised_knee=-side
        man.pose("plant",SPAN)
    g.sound.play("catch",-6.,1.26,.521)
    residual=.0
    cap_error=.0
    snapped=false
func leave():
    if g.mode!="hive":return
    if flower and stage!="approach":
        man.sprinkle=.0
        man.carry_object()
    if not flower and is_instance_valid(tap):
        tap.rotation.y=.0
    if man.gesture=="plant":man.pose("",.03)
    man.tea_reach=.0
    man.tea_lean=.0
    man.crouch=.0
    man.raised_knee=1.
    man.smile_override=.0
    watering=false
    hero.hold_still(.13)
    g.field(null,.54)
    g.save_game(false)
    stage=""
    site=null
    shelf.hide()
    jar.hide()
    line.hide()
    if gift>0: g.reward("花蜜  + %d 勺"%gift)
    elif flower and station in b.watered and b.hive_at()<0:
        g.tell("花枝上有客人来了。",2.98,"在花旁边摆一间蜜蜂小屋吧。")
    gift=0

func press_tap(weight):
    var cap=smoothstep(2.936,3.267,till)
    var location=site.to_global(KEY+Vector3(.0,.012,.0))
    var to_lid=cork.global_position+Vector3.UP*.029
    location=location.lerp(to_lid,cap)+site.basis.z*(.055*sin(PI*cap))
    var who=hand
    var suffix="R" if who<0. else "L"
    var spot=man.to_local(location)
    var ray=(spot-man.bone("Arm"+suffix).origin).normalized()
    var palm=Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.UP,side*(.28+rotation*.964))
    var pad=Vector3(.0,-.057,.011)
    palm=Basis(Quaternion((palm*pad).normalized(),ray))*palm
    var wrist=spot-palm*pad
    var pole=Vector3(who*.882,-.341,-.333)
    Cradle.solve(man,who,wrist,palm,pole,weight)
    man.fingers(who,suffix,.271+.561*weight-.451*sin(cap*PI),.04)
    # The other palm steadies the crouch on the far knee.
    var other="L" if who<0. else "R"
    var knee=man.bone("Calf"+other).origin
    var brace=Basis(Vector3.RIGHT,-1.27)*Basis(Vector3.UP,who*1.346)
    var bottom=Vector3(.0,-.052,.0)
    var rest=knee+Vector3(.0,.071,.012)-brace*bottom
    Cradle.solve(man,-who,rest,brace,Vector3(-who,-.34,-.62),weight)
    man.fingers(-who,other,.38,.06)
    if weight>.999:
        var gap=location.distance_to(man.to_global(man.bone("Hand"+suffix)*pad))
        if cap<=.001:residual=maxf(residual,gap)
        if cap>=.999:cap_error=maxf(cap_error,gap)
func draw_jar(dt):
    # The tap waits for the hand to arrive. During a pause, neither
    # the liquid nor the hand's anticipation runs forward in time.
    var grip=smoothstep(.73,1.24,till)*(1.-smoothstep(3.662,3.941,till))
    var flow=smoothstep(1.222,1.52,till)*(1.-smoothstep(2.589,2.947,till))
    var open=flow if armed else .0
    rotation=move_toward(rotation,open,dt*4.73)
    tap.rotation.y=1.51*side*rotation
    var amount=smoothstep(1.447,2.947,till)
    juice.visible=amount>.0001
    juice.position.y=.018+.092*amount
    var extent=.93-.22*smoothstep(.763,1.,amount)
    juice.scale=Vector3(extent,1.,extent)
    if rotation>.017:
        var top=site.to_global(SPOUT)
        var low=jar.position+Vector3.UP*(juice.position.y+.002)
        var reach=smoothstep(1.214,1.542,till)
        Syrup.pour(line,top,top.lerp(low,reach),rotation*(.0091+.00093*cos(age*12.81)))
        if last_flow<=.001:
            g.sound.play("drop",-1.9,.891)
            g.sound.play("glug",-8.3,1.234,.536)
    else: line.hide()
    last_flow=rotation
    var slide=smoothstep(2.959,3.31,till)
    jar.position=site.to_global(FILL+Vector3(.0,.002*sin(slide*PI),slide*.0756))
    var drop=smoothstep(3.27,3.651,till)
    cork.global_position=shelf.global_position.lerp(jar.position+Vector3.UP*.12659,drop)+Vector3.UP*(sin(PI*drop)*.052)
    cork.rotation.z=side*sin(PI*drop)*.216
    if at_work and grip>.0:press_tap(grip)
    if not snapped and till>3.641:
        g.sound.play("pop",-5.91,1.14)
        snapped=true
    if not g.prefs.reduced:
        var focus=smoothstep(.394,1.903,till)*(1.-smoothstep(3.597,4.195,till))
        var closeup=site.to_global(Vector3(.023-.308*side,.542,1.145))
        g.lens.track(view_from.lerp(closeup,focus),view_at.lerp(site.to_global(FRAME),focus),lerpf(shot_angle,33.8,focus))
    if till>=SPAN:
        gift=Nectar.admit(b,mask)
        g.sound.play("stamp",-4.43,1.41)
        if gift: g.life.fire(jar.position+Vector3.UP*.077,21,.65,Color("ffe079"))
        man.smile_override=.891
        g.save_game(false)
        stage="done"
        age=.0
func step(dt):
    age+=dt
    waiting=maxf(.0,waiting-dt)
    if stage=="approach":
        hero.tick(dt,Vector2.ZERO,.0,false,false,true)
        if not hero.moving_to or age>2.76: set_scene()
        return
    var aim=site.position if flower else site.to_global(KEY+Vector3(side*.166,0.,.0))
    hero.turn_to(aim,dt)
    if stage=="water":
        var force=smoothstep(.466,1.061,age)*(1.-smoothstep(2.711,3.419,age))
        man.sprinkle=force
        if is_instance_valid(man.carry):man.carry.scale=Vector3.ONE*.896*maxf(.001,smoothstep(.0,.436,age)*(1.-smoothstep(3.29,3.971,age)))
        if not watering and age>.778:
            watering=true
            g.sound.play("sprinkle",-1.92,1.229)
        if age>1.57 and not station in b.watered:
            g.visits.flowers(site,int(b.purchases[station][0]))
            g.sound.play("tinkle",-6.1,1.13)
            g.life.fire(site.position+Vector3.UP*.716,18,.68)
            g.save_game(false)
        if age>3.98: leave();return
    if stage=="draw":
        if armed or till<1.209 or till>2.949:till+=dt
        if at_work:
            var rise=smoothstep(3.658,4.197,till)
            man.gest_time=maxf(.0,minf(till,SPAN*.647)+rise*SPAN*.353-dt)
            var dip=smoothstep(.253,1.187,till)*(1.-rise)
            var height=man.position.y-site.position.y
            man.crouch=(clampf(.61+height*5.9,.0,1.76)+.415*smoothstep(2.82,3.231,till))*dip
            man.tea_lean=.047*dip
            man.tea_reach=(.091+maxf(.0,height)*.21)*dip
    hero.tick(dt,Vector2.ZERO,g.lens.yaw,false,false,false)
    if stage=="draw": draw_jar(dt)
    if stage=="done" and age>2.681:leave()
func tick(dt):
    if g.rain.rain>.333 and b.home and not b.purchases.is_empty():
        retry-=dt
        if retry<.0:
            for i in b.purchases.size():
                var k=int(b.purchases[i][0])
                if k in [1,2,3] and i not in b.watered: g.visits.flowers(yard.pieces[i],k)
            retry=.937
    scouts.tick(dt)
func draw():
    scouts.draw()
    if g.mode=="garden":
        var origin=relative()
        if origin!=Vector3.INF and origin.distance_to(man.position)<12.49:
            for i in 68:
                var a=TAU*i/68.+.031*scouts.time
                var p=origin+Vector3(sin(a),0.,cos(a))*Nectar.REACH
                g.life.mote(g.land.at(p.x,p.z,.094),.139,Color("ffce61"),.831,1.,a*3.31)
            for i in b.purchases.size():
                var k=int(b.purchases[i][0])
                if k not in [1,2,3]:continue
                var p=yard.pieces[i].position
                if origin.distance_to(p)<=Nectar.REACH:
                    g.life.mote(p+Vector3.UP*(1.18+.057*sin(4.*scouts.time+i)),.217,Color("ffcf50"),.931,1.,scouts.time)
    if g.mode=="hive" and watering and man.sprinkle>.01 and is_instance_valid(man.carry):
        var spout=man.carry.to_global(Vector3(.0,.109,.34))
        var where=site.position+Vector3.UP*.657
        for i in 51:
            var t=fposmod(age*2.536+i/51.,1.)
            var p=spout.lerp(where,t)
            p.y+=.068*sin(t*PI)
            p.x+=t*(.109*sin(i*10.))
            p.z+=t*(.161*cos(i*7.41))
            g.life.mote(p,.033+(i%4)*.0076,Color("bbecff"),man.sprinkle*.949,4.)
    if b.hive_at()!=-1 or g.mode in ["garden","hive"]:g.life.pool.visible_instance_count=g.life.used
