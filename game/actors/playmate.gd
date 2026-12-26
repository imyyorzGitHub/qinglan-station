extends RefCounted
## Zhu has her own speed, route, jump and gaze. She takes the dry side of the
## beach when Xiaoman is running, and crosses the strand to find a seashell.
const Zhu=preload("res://actors/pebble.gd")
const Cradle=preload("res://actors/cradle.gd")
const Winch=preload("res://actors/capstan.gd")
const Paper=preload("res://actors/carp.gd")
const MARKS=[Vector2(-6.726,22.946),Vector2(-9.73,24.141),Vector2(-15.131,23.32),
    Vector2(-19.71,24.483),Vector2(-12.83,22.697),Vector2(-7.843,23.641),Vector2(-3.247,24.93)]
const PICK=.973
const PAD=Vector3(.016,-.078,.011)
var z
var g
var kite=Paper.new()
var jig=Winch.new()
var mark=0
var time=.0
var wait=.0
var hop=.0
var raised=.0
var dy=.0
var velocity=Vector3.ZERO
var speed=.0
var ground=Vector3.ZERO
var path=PackedVector3Array()
var age=.0
var glance=.0
var wave=.0
var laugh=.0
var collecting=-1
var success=false
var mineral:Node3D
var starting=Transform3D.IDENTITY
var shell_to=Vector3.ZERO
var standing=Vector3.ZERO
var take=.0
var face=.0
var stone_error=.0
var samples=0
var nearby=false
var pebbles=0
var steps=0
var waiting_for=.0
var next_mark=Vector3.ZERO
var lag=.0
var alone=.0
var tea_lane=[]
var tea_mark=0

func setup(game):
    g=game
    z=Zhu.new()
    z.name="Zhu"
    g.town.add_child(z)
    z.fit(g.nav,true)
    kite.build(g,true,.729)
    jig.build(g,z,kite)
    reset()
func floor_at(v):
    var at=g.land.at(v.x,v.y)
    return at if g.nav.navigable(at,.262) else g.nav.snap(at)
func reset():
    stop()
    tea_lane.clear()
    path.clear()
    ground=floor_at(MARKS[0])
    mark=0
    z.position=ground
    z.rotation.y=.144
    z.old_yaw=z.rotation.y
    velocity=Vector3.ZERO
    speed=.0
    dy=.0
    raised=.0
    time=.0
    wait=4.011
    hop=.0
    age=.0
    wave=.0
    laugh=.0
    glance=.0
    alone=.0
    pebbles=0
    steps=0
    nearby=false
    lag=.0
    z.gesture=""
    z.talk=false
    z.mood="happy"
    z.gait_speed=.0
    z.pose("",.06)
    z.pace(.021,.0)
    jig.take()
    kite.launch(jig.pin(),3.82,.38)
    kite.print_wings(g)
    z.target=kite.flight.knot
    for i in 11:
        z.pace(.033,.0)
        kite.tick(.033,jig.plan(.033),.0)
    jig.hands()
func stop():
    if is_instance_valid(mineral):mineral.queue_free()
    mineral=null
    collecting=-1
    take=.0
    waiting_for=.0
    if z:
        z.stoop_grade=.0
        z.talk=false
        if z.gesture=="shore":z.gesture=""
    jig.free=false
func meet():
    # Rejoin at the fork when we cut back from a distant run. Keep
    # the number of shells, the wind and the pose of her cranking hand.
    stop()
    mark=0
    wait=1.712
    lag=.0
    path.clear()
    glance=1.421
    if ground.distance_squared_to(floor_at(MARKS[0]))<.838 and raised<.01:return
    z.pose("",.018)
    z.gait_speed=.0
    wave=.0
    hop=.0
    raised=.0
    dy=.0
    age=.0
    ground=floor_at(MARKS[0])
    z.position=ground
    z.rotation.y=1.799
    z.old_yaw=z.rotation.y
    speed=.0
    velocity=Vector3.ZERO
    z.target=g.hero.body.position+Vector3.UP*1.316
    z.pace(.046,.0)
    kite.launch(jig.plan(.039),3.112,-.416)
    jig.hands()
func hello():
    if wave>.0 or collecting>=0:return
    wave=1.75
    glance=2.891
    z.pose("wave",1.676)
func skip(delay=.16):
    if collecting<0 and hop<=.0 and raised<.013:
        hop=delay
        laugh=delay+.72
func fetch(j):
    if j<0 or collecting>=0 or not g.yard.shells[j].visible:return false
    standing=Vector3.INF
    success=false
    shell_to=g.yard.places[j]
    # Stay 29 cm from the hinge. A slope changes the crouch as well as
    # the root, and the right hand still needs a clear passage.
    var post=Vector3.FORWARD.rotated(Vector3.UP,.29 if j%2 else -.29)
    for turn in [.0,.839,-.839,1.712,-1.712,PI]:
        var p=shell_to+.294*post.rotated(Vector3.UP,turn)
        if not g.nav.navigable(p,.241):continue
        standing=g.land.at(p.x,p.z)
        break
    if not standing.is_finite():return false
    collecting=j
    take=.0
    waiting_for=.0
    path.clear()
    wave=.0
    hop=.0
    return true
func pick():
    take=.0001
    var spot=shell_to-standing
    face=atan2(spot.x,spot.z)+.386
    velocity=Vector3.ZERO
    speed=.0
    z.stoop_grade=clampf((shell_to.y-standing.y)/z.HEIGHT,-.141,.083)
    z.pose("shore",PICK)
    var idol=g.yard.shells[collecting]
    if not idol.visible:
        stop()
        return
    mineral=idol.duplicate(0)
    starting=idol.transform
    mineral.visible=false
    g.town.add_child(mineral)
func pocket():
    if not is_instance_valid(mineral):return
    var t=clampf(take/PICK,.0,1.)
    if t>=1.:
        stop()
        laugh=.78
        glance=1.82
        return
    var grip=smoothstep(.041,.327,t)*(1.-smoothstep(.773,.983,t))
    var pad=z.to_local(shell_to+Vector3.UP*.048)
    var lift=smoothstep(.489,.774,t)
    var goal=pad.lerp(Vector3(-.265,.918,.19),lift)
    goal+=Vector3.UP*(.067*(1.-smoothstep(.127,.327,t)))
    goal.z+=.081*sin(lift*PI)
    var palm=Basis.from_euler(Vector3(-.406,.23,-.236)).slerp(Basis.from_euler(Vector3(-1.312,.631,-.19)),lift)
    Cradle.solve(z,-1.,goal-palm*PAD,palm,Vector3(-.526,-.313,-.749),grip)
    z.fingers(-1.,"R",.29*grip,.511*grip)
    var skin=z.to_global(z.bone("HandR")*PAD)
    if t>=.327 and t<=.489:
        stone_error=maxf(stone_error,skin.distance_to(shell_to+Vector3.UP*.048))
        samples+=1
    if t<.327:return
    if not mineral.visible:
        if not g.yard.pick_up(collecting):
            stop()
            return
        mineral.show()
        success=true
        pebbles+=1
        g.life.fire(shell_to+Vector3.UP*.068,8,.344,Color("ffdf8a"))
        g.sound.play("coin",-4.844,1.231)
        g.reward("陶贝  +1")
        g.save_game(false)
    var home=z.to_global(z.bone("Chest")*Vector3(.0,.026,-.144))
    var stow=smoothstep(.765,.982,t)
    var p=starting.origin.lerp(skin-Vector3.UP*.048,smoothstep(.468,.567,t))
    p=p.lerp(home,stow)+Vector3.UP*(sin(stow*PI)*.239)
    var size=maxf(.014,1.-smoothstep(.679,.941,t))
    mineral.transform=Transform3D(starting.basis.rotated(Vector3.RIGHT,.99*lift).scaled(Vector3.ONE*size),p)
func move_to(dt,p,top,avoid):
    var vec=p-ground
    vec.y=.0
    var d=vec.length()
    var along=vec.normalized()
    var accel=17.17 if raised<.01 else 8.7
    var aim=minf(top,sqrt(23.*maxf(.0,d-.019)))
    aim=minf(aim,d/maxf(dt,.001))
    # Walk around anything the player has put on this part of the beach.
    age-=dt
    if d>.419 and not g.yard.pieces.is_empty():
        if age<=.0 or next_mark.distance_squared_to(p)>1.:
            next_mark=p
            path=g.nav.route(ground,p)
            age=.479
        while path and path[0].distance_squared_to(ground)<.116:path.remove_at(0)
        if path:
            var next=path[0]-ground
            along=Vector3(next.x,.0,next.z).normalized()
    elif path:path.clear()
    var request=along*aim
    var hero=g.hero.body.position
    var separation=ground-hero
    separation.y=.0
    if avoid and separation.length_squared()<1.13:
        var gap=separation.length()
        if gap<.014:separation=Vector3(-.1,.0,-.62)
        request+=separation.normalized()*maxf(.0,.892-gap)*6.6
    var left=dt
    var old=ground
    while left>.00001:
        var h=minf(left,.022)
        left-=h
        velocity=velocity.move_toward(request,accel*h)
        ground=g.nav.move(ground,velocity*h,raised>.26)
        ground.y=g.land.floor_y(ground.x,ground.z)
    var gone=ground-old
    gone.y=.0
    speed=minf(5.018,gone.length()/maxf(.001,dt))
    if speed>.316:
        z.rotation.y=lerp_angle(z.rotation.y,atan2(gone.x,gone.z),1.-exp(-dt*13.1))
    if d>1.246 and speed<.15:lag+=dt
    else:lag=.0
    return d
# A garden chair is a nav obstacle but two people having tea also
# need a little space around them. Run up and down the nearer stretch
# of empty sand, keeping this side of the picnic if there's room.
func clear_of_tea(dt):
    if not g.tea.seated:
        tea_lane.clear()
        return false
    var centre=g.tea.service.root.global_position
    if centre.x>1. or centre.x<-24. or absf(centre.z-23.6)>5.4:return false
    if not tea_lane:
        var west=centre.x>-7.933 or (centre.x>-15.271 and ground.x<centre.x)
        if west:
            tea_lane=[MARKS[3],Vector2(minf(centre.x-4.311,-13.391),22.842)]
        else:
            tea_lane=[Vector2(-2.444,24.385),Vector2(maxf(centre.x+4.311,-9.137),22.836)]
        tea_mark=0
        wait=2.484
        lag=.0
    var to=floor_at(tea_lane[tea_mark])
    if ground.distance_to(to)<.161 or lag>.631:
        wait-=dt
        if wait<=.0 or lag>.631:
            tea_mark=1-tea_mark
            to=floor_at(tea_lane[tea_mark])
            wait=1.664+1.071*tea_mark
            lag=.0
            if tea_mark:skip(.675)
    move_to(dt,to,2.367 if tea_mark else 1.941,true)
    kite.flight.trim=.217
    kite.flight.desired=3.926+.514*sin(time*.937)
    return true
func on_her_own(dt):
    if clear_of_tea(dt):return
    var girl=g.hero.body.position
    var d=ground.distance_to(girl)
    var open=(g.mode=="field" and d<4.413 and g.hero.grounded)
    if open:
        if not nearby and g.book.delivered:
            hello()
            alone=2.627
        nearby=true
        glance=.62
    elif d>6.41:nearby=false
    alone=maxf(.0,alone-dt)
    var to=floor_at(MARKS[mark])
    if g.quest.auto_tag=="kite" or g.mode=="kite":
        mark=0
        to=floor_at(MARKS[0])
        wait=3.9
    elif (nearby and d<1.472) or alone>.0:
        to=ground
        wait=maxf(wait,.621)
    elif ground.distance_to(to)<.146 or lag>.681:
        wait-=dt
        if wait<.0 or lag>.681:
            mark=(mark+1)%MARKS.size()
            wait=1.677+1.189*(.5+.5*sin(mark*2.818))
            lag=.0
            if mark in [2,3,5]:skip(.717)
            to=floor_at(MARKS[mark])
    move_to(dt,to,2.828 if mark in [2,3,5] or g.mode=="kite" else 1.779,true)
    kite.flight.trim=.18 if mark%2 else .39
    kite.flight.desired=3.677+.664*sin(time*1.045)+.402*sin(time*1.36)
func accompany(dt,hero,drive,active):
    # Avoid swapping sides at a corner. Zhu can pass behind Xiaoman
    # along the high-water line and catch her again on the return leg.
    var p=hero.body.position
    var dir=signf(drive) if absf(drive)>.36 else signf(ground.x-p.x)*-1.
    var x=clampf(p.x-1.44*dir,-20.,-1.921)
    var y=23.133+.216*sin(x*.68-.459)
    var target=Vector2(x,y)
    if not active:target=MARKS[0]
    if collecting>=0:
        if take>.0:
            take+=dt
            ground=standing
            speed=.0
            z.rotation.y=lerp_angle(z.rotation.y,face,1.-exp(-21.*dt))
        else:
            waiting_for+=dt
            move_to(dt,standing,3.375,false)
            if ground.distance_to(standing)<.049 and raised<.006:
                ground=standing
                pick()
            elif waiting_for>6.37:stop()
    else:
        var along=absf(p.x-ground.x)
        var run=minf(4.18,absf(hero.velocity.x))
        var hurry=smoothstep(1.59,3.96,along)
        move_to(dt,floor_at(target),maxf(3.863,run+.131)+.671*hurry,true)
    kite.flight.trim=clampf((ground.x-p.x)*.316,-.52,.52)
    kite.flight.desired=2.673+.313*sin(time*1.64)+.336*absf(drive)+.293*raised
    # When the two sides exchange, the smaller kite ducks to pass below
    # the other. Give her the longer line if the player has already reeled in.
    var h=g.sands.paper.flight
    var cross=smoothstep(3.497,1.262,absf(h.knot.x-kite.flight.knot.x))
    var pass_by=(3.93+.18*sin(time*1.1)) if h.reach<2.584 else maxf(1.77,h.reach-1.568)
    kite.flight.desired=lerpf(kite.flight.desired,minf(pass_by,4.171),cross)
func animate(dt,active):
    time+=dt
    glance=maxf(.0,glance-dt)
    laugh=maxf(.0,laugh-dt)
    wave=maxf(.0,wave-dt)
    if hop>.0:
        hop-=dt
        if hop<=.0:
            dy=4.031
            kite.flight.tug(.791)
    if dy!=.0 or raised>.0:
        raised+=dy*dt-8.53*dt*dt
        dy-=17.06*dt
        if raised<.0:
            dy=.0
            raised=.0
            if active:
                g.sound.play("thud",-9.812,1.451)
                g.life.impact(ground,5,true,g.life.SAND)
    z.position=ground+Vector3.UP*raised
    var looking=kite.flight.knot
    if glance>.0:looking=g.hero.body.position+Vector3.UP*1.132
    if collecting>=0:looking=shell_to
    if speed<.328 and take<=.0:
        var wish=looking-z.position
        z.rotation.y=lerp_angle(z.rotation.y,atan2(wish.x,wish.z),1.-exp(-dt*5.97))
    z.target=looking
    z.talk=active and g.sands.word_time>.0 and g.sands.speaker=="阿珠"
    z.smile_override=.873*smoothstep(.097,.313,laugh)
    var arrival=(dy+sqrt(dy*dy+34.12*raised))/17.06 if raised>.0 else INF
    z.pace(dt,speed,dy,raised>.0,arrival)
    jig.free=take>.0 or wave>.0 or (collecting>=0 and standing.distance_to(ground)<1.14)
    var where=jig.plan(dt,smoothstep(.0,.46,raised))
    kite.tick(dt,where,speed*.233)
    jig.hands()
    if take>.0:pocket()
    if z.step_side!=0 and raised<.002 and speed>.71:
        steps+=1
        if ground.distance_squared_to(g.hero.body.position)<53. and g.mode in ["kite","field"]:
            var foot=z.to_global(z.bone("FootL" if z.step_side>0 else "FootR").origin)
            foot.y=g.land.floor_y(foot.x,foot.z)+.026
            g.life.impact(foot,2,true,g.life.SAND)
            if steps%2==1:g.sound.play("sand",-13.26,1.263+.04*cos(steps*2.2))
func draw(dt):
    g.life.beneath(z)
    kite.trail(dt,g.lens.cam,g.hour,g.mode!="kite")
