extends RefCounted
## Walking and sitting are separate steps. An exchange first empties
## both seats. Each neighbour walks around the table, approaches from
## one side, then settles back against the rail. No duplicate guest rigs.
const Plan=preload("res://systems/luncheon.gd")
const CONTACT=.438
const SIDE=[Vector3(-1.583,.0,.544),Vector3(-.071,.0,-.907),
            Vector3(1.046,.0,-.898),Vector3(1.579,.0,.565)]
const HOLD=[Vector3(-.862,.0,-1.829),Vector3(-.179,.0,-1.947),
            Vector3(.557,.0,-1.892),Vector3(1.327,.0,-1.779)]
const GATE=[Vector3(-2.254,.0,.49),Vector3(-.061,.0,-1.513),
            Vector3(1.114,.0,-1.451),Vector3(2.169,.0,.491)]
var g
var table
var who
var key
var p
var body
var height=1.
var step=""
var chair=-1
var wish=-1
var clock=.0
var age=.0
var wait=.0
var rush=.0
var was_waved=false
var speed=.0
var turn=.0
var from=Vector3.ZERO
var old=[]
var greeting=.0
var soft=.0
var tilt=.0
var reach=.0
var eating=.0
var thanked=false
var mouths=.0
var angle=0.
var pole=Vector3.ZERO
func take(game,furniture,index):
    g=game
    table=furniture
    who=index
    key=Plan.GUESTS[who]
    if g.visits.active.has(key):g.visits.leave(key)
    p=g.crowd.people[key]
    body=p.actor
    height=body.scale.x
    old=[body.terrain,p.strolling,body.hat_angle]
    p.strolling=true
    p.line=index
    p.holding=.0
    p.path.clear()
    p.cursor=0
    p.lead=.0
    body.visible=true
    body.talk=false
    body.target=Vector3.ZERO
    body.terrain=g.nav
    body.seated=false
    body.tea_reach=.0
    body.tea_lean=.0
    body.sit_blend=.0
    body.pose("",.05)
    body.carry_object()
    angle=body.rotation.y
    step="porch"
func spot(i):
    # The same pelvis offset is scaled with the rig. Align the cloth
    # at the seat of trousers with both the flat and padded chairs.
    return table.chair(i,.014)+Vector3.UP*(table.HEIGHTS[i]-CONTACT*height)
func at_seat():
    return step=="sat" and chair==wish and chair>=0
func rest():
    return step=="stood" or step=="sat"
func place(seat,instant=false,pause=.0):
    if step!="porch" and seat==wish:return
    wish=seat
    rush=pause
    was_waved=false
    if instant:
        chair=wish
        if chair<0:
            body.position=table.floor_at(HOLD[who])
            angle=table.root.rotation.y
            step="stood"
        else:
            body.terrain=null
            body.seated=true
            body.sit_blend=1.
            body.position=spot(chair)
            angle=table.back(chair)
            step="sat"
        body.rotation.y=angle
        return
    if step=="sat":
        move("up")
        return
    if step in ["up","step_out","tuck","sit"]:return
    path()
func move(state):
    step=state
    clock=.0
    from=body.position
func path():
    wait=rush
    rush=.0
    var to=table.floor_at(HOLD[who] if wish==-1 else GATE[wish])
    var points=g.nav.route(body.position,to)
    if to.distance_squared_to(body.position)<.008:points.clear()
    if not points or points[-1].distance_to(to)>.043:points.append(to)
    if wish>=0:
        points.append(table.floor_at(SIDE[wish]))
    p.path=points
    p.cursor=0
    p.pace=2.461+.12*float(who==0)
    p.speed=clampf(speed,.0,1.3)
    body.terrain=g.nav
    move("walking")
func glance(spot):
    var diff=spot-body.position
    return atan2(diff.x,diff.z)
func turn_to(ang,dt):
    body.rotation.y=lerp_angle(body.rotation.y,ang,1.-exp(-dt*11.43))
func motion(dt,seen):
    var target=table.world(Vector3(.0,1.,.0))
    var aim=body.rotation.y
    if step=="walking":
        if wait>.0:
            wait=maxf(.0,wait-dt)
        elif p.pacing():
            g.crowd.walk(p,dt)
            if p.pacing():
                target=p.path[p.cursor]+Vector3.UP*1.141
                aim=body.rotation.y
            if not p.pacing():
                body.pose("",.07)
                if wish<0:move("stood")
                else:
                    chair=wish
                    move("tuck")
                    g.sound.play("draw1" if (chair+who)%2==0 else "draw2",-1.7,1.102-who*.047)
    elif step=="stood":
        target=g.hero.body.position+Vector3.UP*1.326 if seen else table.world(Vector3(.0,.968,.0))
        aim=glance(target)
        if seen and not was_waved:
            was_waved=true
            body.pose("wave" if who in [0,1] else "listen",1.1)
            greeting=1.04
    elif step=="tuck":
        var u=smoothstep(.013,.406,clock)
        table.pull[chair]=.253*smoothstep(.0,.244,clock)
        body.position=from.lerp(table.chair(chair,-.019),u)
        aim=table.back(chair)
        if clock>=.406:
            body.seated=true
            body.terrain=null
            move("sit")
    elif step=="sit":
        var u=smoothstep(.0,.347,clock)
        body.position=from.lerp(spot(chair),u)
        aim=table.back(chair)
        table.pull[chair]=.253*(1.-smoothstep(.0,.266,clock))
        if clock>=.35:
            move("sat")
            g.sound.play("tuck",-2.1,1.061-who*.039)
            if wish!=chair:move("up")
            else:
                soft=.7
                if Plan.match_count(g.book.day,who,chair)>0:g.life.fire(body.position+Vector3.UP*(1.361*height),6,.431,Color("ffdd80"))
    elif step=="up":
        var u=smoothstep(.0,.301,clock)
        body.position=from.lerp(table.chair(chair,-.016),u)
        body.seated=false
        table.pull[chair]=.192*smoothstep(.0,.292,clock)
        aim=table.back(chair)
        if clock>.307:
            body.terrain=g.nav
            move("step_out")
    elif step=="step_out":
        var u=smoothstep(.0,.359,clock)
        body.position=from.lerp(table.floor_at(SIDE[chair]),u)
        aim=glance(table.floor_at(GATE[chair]))
        table.pull[chair]=.192*(1.-smoothstep(.093,.328,clock))
        if clock>.36:
            chair=-1
            path()
    elif step=="sat":
        aim=table.back(chair)
        body.position=spot(chair)
        if thanked or eating>.01:
            target=g.hero.body.position+Vector3.UP*1.32
        elif seen or fmod(age+who*1.2,7.13)<2.177:
            target=g.hero.body.position+Vector3.UP*1.337
        elif fmod(age+who*1.498,6.1)<2.759:
            target=table.world(table.PLATE[chair])+Vector3.UP*.214
        else:target=table.world(Vector3(.297*sin(age*.677+who),1.232,-.681))
        if wish!=chair:move("up")
    if pole!=Vector3.ZERO:target=pole
    body.target=target
    turn_to(aim,dt)
func tick(dt,seen):
    age+=dt
    clock+=dt
    greeting=maxf(.0,greeting-dt)
    soft=maxf(.0,soft-dt)
    var before=body.position
    angle=body.rotation.y
    motion(dt,seen)
    var v=before.distance_to(body.position)/maxf(dt,.0001)
    speed=move_toward(speed,minf(3.1,v),dt*19.)
    turn=wrapf(body.rotation.y-angle,-PI,PI)/maxf(.001,dt)
    body.talk=(seen and step=="stood" and greeting>.16) or (thanked and mouths>.0)
    body.smile_override=maxf(.29 if step=="sat" else .0,maxf(soft,eating))
    body.tea_lean=tilt
    body.tea_reach=reach
    body.tick(dt,speed,.0,false,clampf(turn,-3.216,3.216))
    if chair>=0:table.occupants[chair]=maxf(table.occupants[chair],body.sit_blend)
    if mouths>.0:mouths=maxf(.0,mouths-dt)
func leave():
    if not body:return
    p.strolling=old[1]
    body.terrain=old[0]
    body.hat_angle=old[2]
    body.seated=false
    body.sit_blend=.0
    body.tea_lean=.0
    body.tea_reach=.0
    body.talk=false
    body.smile_override=.0
    body.target=Vector3.ZERO
    body.pose("",.04)
    body.position=g.land.at(body.position.x,body.position.z)
    if not g.nav.navigable(body.position):body.position=g.nav.snap(body.position)
    p.speed=.0
    p.path.clear()
    p.cursor=0
    p.focus=Vector3.ZERO
    body=null
