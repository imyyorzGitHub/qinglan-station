extends RefCounted
## Take the actual pastry from its baking slot, pass it over the table,
## and split it on the guest's saucer. The hand-off and the first bite
## both solve against the moving bodies after breathing and lean.
const Arm=preload("res://actors/cradle.gd")
const Plan=preload("res://systems/luncheon.gd")
const DURATION=3.41
const HANDOFF=1.43
const REST=Vector3(.041,.0,1.371)
const AISLE=[-.983,-.483,.536,1.014]
var g
var b
var table
var child
var pan
var slots=[]
var guest
var index=-1
var slot=-1
var seat=-1
var arrive=.0
var walk=.0
var tempo=.0
var course=.0
var yaw=.0
var hot
var portions=[]
var jam=[]
var sweet=""
var handed=false
var chink=false
var eaten=false
var manual=.0
var side=1.
var reach_error=.0
var support_error=.0
var bite_error=.0
var track_contacts=false
var step_back=false
func prepare(game,furniture):
    g=game
    b=g.book
    table=furniture
    child=g.hero.body
    child.gesture=""
    child.target=Vector3.ZERO
    child.talk=false
    child.pose("",.01)
    child.hat_angle=.0
    child.tea_lean=.0
    child.tea_reach=.0
    g.hero.warp(table.floor_at(REST),table.root.rotation.y+PI)
    g.hero.stepped=0
    g.hero.focus=Vector3.ZERO
    course=REST.x
    yaw=PI
    equip()
func equip():
    if child.vessel!="Pan" or not is_instance_valid(child.carry):
        g.galley.give_tray()
    pan=child.carry
    slots.clear()
    for obj in pan.get_children():
        if obj.get_meta("model","") not in ["Pie","Roll"]:continue
        obj.visible=slots.size() not in b.sold
        slots.append(obj)
    child.hold=1.
func corner(t,a,z,c,d):
    return smoothstep(a,z,t)*(1.-smoothstep(c,d,t))
func present(person):
    if guest!=null or not person.at_seat():return false
    var j=Plan.slip(b,person.who)
    if j<0 or j in b.sold:return false
    guest=person
    index=person.who
    seat=person.chair
    slot=j
    sweet=b.MODELS[b.tray[j]]
    side=1. if g.galley.SLOTS[j].x>.0 else -1.
    arrive=.0
    tempo=.0
    handed=false
    eaten=false
    chink=false
    guest.thanked=false
    hot=g.town.kit.make(sweet,table.root,Vector3.ZERO,.0,.86)
    preload("res://actors/trimmings.gd").mount(b,g.town.kit,hot,j)
    hot.hide()
    portions=split(seat,sweet,false,j)
    return true
func split(i,kind,left_half,slip):
    var portions_here=[]
    var who=b.outdoor[1].find(i)
    if who>=0 and b.Promise.invited(b,Plan.GUESTS[who]):
        var label=g.posthouse.stamps.issue(table.plates[i],b.Promise.pending(b)-1,.054)
        label.position=Vector3(-.089,.00651,-.132)
        label.rotation=Vector3(-PI*.5,-.156,.0)
        table.loads.append(label)
    for j in 2:
        var letter="A" if j==0 else "B"
        var obj=g.town.kit.make("Serving"+kind+letter,table.plates[i],Vector3(-.009 if j==0 else .009,.019,.0),-.28,.841)
        preload("res://actors/trimmings.gd").mount(b,g.town.kit,obj,slip,null,j)
        var filling=g.town.kit.make("Filling"+kind+letter,obj)
        table.loads.append(obj)
        obj.visible=left_half and j==0
        if not left_half:
            jam.append(filling)
            filling.hide()
        portions_here.append(obj)
    return portions_here
func restore(people):
    for p in people:
        var slip=Plan.slip(b,p.who)
        if slip in b.sold:
            split(p.chair,b.MODELS[b.tray[slip]],true,slip)
            p.thanked=true
func stop():
    if guest!=null:
        guest.body.talk=false
        guest.mouths=.0
        guest.pole=Vector3.ZERO
        guest.tilt=.0
        guest.reach=.0
        guest.eating=.0
    if is_instance_valid(hot):hot.queue_free()
    portions.clear()
    jam.clear()
    child.pose("",.03)
    child.talk=false
    child.tea_lean=.0
    child.tea_reach=.0
    child.smile_override=.0
    child.target=Vector3.ZERO
    g.hero.focus=Vector3.ZERO
    slots.clear()
    guest=null
    index=-1
    hot=null
func steer(dt,chosen,serving=false,group=false):
    var pos=table.root.to_local(child.position)
    var z=1.996 if step_back else 1.368
    var x=REST.x
    var target_yaw=PI
    var aim=table.world(Vector3(.0,.973,.0))
    if group:
        x=.0
        z=.958
        target_yaw=.0
        child.smile_override=.793
        aim=g.lens.cam.position
    elif guest!=null:
        x=AISLE[seat]+(side*.12 if seat in [0,3] else .023*side)
        z=.673 if seat in [1,2] else .804
        target_yaw=PI
        aim=guest.body.position+Vector3.UP*1.16*guest.height
    elif serving:
        if absf(manual)>.087:
            course=clampf(course+manual*dt*2.574,-1.286,1.296)
        x=course
        z=1.081
        if chosen!=null:
            aim=chosen.body.position+Vector3.UP*1.156*chosen.height
            target_yaw=PI+clampf((course-table.CHAIRS[chosen.chair].x)*.469,-.486,.486)
    elif chosen!=null:
        aim=chosen.body.position+Vector3.UP*1.237*chosen.height
        target_yaw=PI+clampf((.0-table.root.to_local(aim).x)*.258,-.481,.481)
    var diff=Vector3(x,.0,z)-Vector3(pos.x,.0,pos.z)
    var dist=diff.length()
    var wanted=minf(2.834,sqrt(15.*dist))
    walk=move_toward(walk,wanted,dt*9.376)
    var step=minf(dist,walk*dt)
    var new=pos+diff.normalized()*step
    if dist>.061 and not group:
        var face=atan2(diff.x,diff.z)
        var op=clampf(wrapf(face-target_yaw,-PI,PI),-.878,.878)
        target_yaw+=smoothstep(.061,.423,dist)*op
    var before=yaw
    yaw=lerp_angle(yaw,target_yaw,1.-exp(-dt*14.71))
    if guest!=null:
        course=new.x
        if dist<.04:
            if arrive==.0:child.pose("pass",1.56)
            arrive+=dt
    if arrive>.0 and guest!=null:
        tempo=arrive
        gesture()
        if tempo<1.031:aim=table.world(table.PLATE[seat])+Vector3.UP*.149
    child.rotation.y=yaw+table.root.rotation.y
    child.position=table.floor_at(new)
    child.target=aim
    child.tick(dt,minf(step/maxf(.0001,dt),walk),.0,false,clampf(wrapf(yaw-before,-PI,PI)/dt,-3.2,3.2))
    g.hero.stepped=child.step_side
    if child.step_side!=0 and step>.011:
        g.sound.step()
        g.book.steps+=1
func gesture():
    var t=tempo
    child.smile_override=corner(t,.0,.31,2.694,3.235)*.631
    var across=seat in [1,2]
    var stretch_over=corner(t,.316,.788,1.047,1.403)
    var shorter=clampf((1.162-guest.height)/.269,.0,1.)
    child.tea_lean=stretch_over*(.387 if across else .178)
    child.tea_reach=stretch_over*(.127 if across else .053)
    child.hat_angle=-.104*stretch_over
    var bend=corner(t,.417,.819,1.152,1.498)
    var tea=corner(t,.93,1.354,2.004,2.527)
    guest.tilt=maxf((.417+.201*shorter if across else .343)*bend,(.289+.194*shorter)*tea)
    guest.reach=maxf((.105+.061*shorter if across else .079)*bend,(.067+.058*shorter)*tea)
    guest.eating=corner(t,2.014,2.619,2.986,3.391)
    guest.pole=table.world(table.PLATE[seat])+Vector3.UP*.184 if t<2.329 else Vector3.ZERO
    if t>2.321 and not eaten:
        eaten=true
        guest.soft=.978
        guest.body.pose("",.03)
        guest.mouths=.567
        g.sound.play("plump",-6.6,1.187)
        g.life.fire(guest.body.to_global(guest.body.bone("Lip").origin),6,.242,Color("ffd981"))
func touch(body,side_sign,spot,power):
    if power<.001:return .0
    var offset=Vector3(-.021*side_sign,-.046,.014)
    var palm=Arm.LEFT if side_sign>0. else Arm.RIGHT
    var wrist=body.to_local(spot)-palm*offset
    Arm.solve(body,side_sign,wrist,palm,Vector3(side_sign*.914,-.811,-.437),power)
    var suffix="L" if side_sign>0. else "R"
    body.fingers(side_sign,suffix,.193+power*.271,.051)
    var tip=body.to_global(body.bone("Hand"+suffix)*offset)
    if track_contacts:
        var err=tip-spot
        var shoulder=body.to_global(body.bone("Arm"+suffix).origin)
        var cap=body.to_global(body.bone("Fore"+suffix).origin)
        var wrist_global=body.to_global(body.bone("Hand"+suffix).origin)
        var lens=cap.distance_to(shoulder)+cap.distance_to(wrist_global)
        var mark=table.root.to_local(spot)
        if power>.94:
            print("CONTACT ",seat,",",slot,",",("tray" if body==child else ("bite" if tempo>1.51 else "give")),",",snappedf(tempo,.01),",",snappedf(err.length(),.001),",",table.root.to_local(shoulder).snapped(Vector3.ONE*.01),",",mark.snapped(Vector3.ONE*.01),",",snappedf(lens,.001))
    return tip.distance_to(spot) if power>.943 else .0
func hold_pan(t):
    # Before the other hand lifts the chosen pastry, shift the weight
    # onto the palm nearest the centre. Keep the tray below the faces.
    var k=corner(t,.0,.314,1.131,1.758)
    if k<=.0:return
    var under=-side
    var pan_rest=child.item_spot
    var s=absf(g.galley.SLOTS[slot].x)
    var lean=.097 if s<.2 else .164
    var elbow=corner(t,.351,.698,1.027,1.449)
    # Leave the other forearm room to bend below the tray rim. The
    # transfer changes the load point, never the length of a limb.
    var goal=Vector3(under*(lean+.091*elbow),.914,.407+child.tea_reach*1.07)
    pan_rest.position=pan_rest.position.lerp(goal,k)
    pan_rest.rotation=pan_rest.rotation.lerp(Vector3(-.013,.028,.006*side),k)
    var pad=Vector3(.0,-.003,-.066)
    touch(child,under,pan_rest.to_global(pad),k)
func reach(body,sign_of_hand):
    var suffix="L" if sign_of_hand>0. else "R"
    var elbow=body.bone("Fore"+suffix).origin
    var shoulder=body.bone("Arm"+suffix).origin
    var wrist=body.bone("Hand"+suffix).origin
    var extent=(elbow.distance_to(shoulder)+elbow.distance_to(wrist))*.997*body.scale.x
    var palm=Arm.LEFT if sign_of_hand>0. else Arm.RIGHT
    return [body.to_global(shoulder+palm*Vector3(-.021*sign_of_hand,-.046,.014)),extent]
func action():
    if guest==null or tempo<=.0:return
    var t=tempo
    var v=guest.body
    var plate=table.plates[seat]
    hold_pan(t)
    var start=slots[slot].global_position
    var on_table=plate.to_global(Vector3(.0,.019,.0))
    # Split the distance between two live shoulder joints in proportion
    # to the actual lengths of the arms. The shortest guests lean closer.
    var from_side=-1. if seat==0 else 1. if seat==3 else -side
    var r0=reach(child,side)
    var r1=reach(v,from_side)
    var across=r0[0].direction_to(r1[0])
    var grip_offset=.051 if sweet=="Roll" else .066
    var gust=r0[0].lerp(r1[0],r0[1]/(r0[1]+r1[1]))
    gust.y=maxf(table.root.position.y+.913,gust.y)
    var one=smoothstep(.334,.886,t)
    var two=smoothstep(.973,HANDOFF,t)
    var pos=start.lerp(gust,one).lerp(on_table,two)
    pos.y+=.041*sin(one*PI)+.031*sin(two*PI)
    var size=lerpf(slots[slot].global_basis.get_scale().x,.841,smoothstep(.369,1.16,t))
    if t>=.334:
        slots[slot].hide()
        hot.visible=t<HANDOFF
        hot.position=table.root.to_local(pos)
        hot.rotation.y=lerp_angle(slot*.13+PI,table.YAW[seat]+PI-.28,smoothstep(.36,1.427,t))
        hot.scale=Vector3.ONE*size
    var held=corner(t,.118,.297,.986,1.154)
    var child_pad=pos-across*grip_offset+Vector3.UP*.007
    reach_error=maxf(reach_error,touch(child,side,child_pad,held))
    var receive=corner(t,.607,.845,1.471,1.643)
    var support=across.lerp(-v.global_basis.z.normalized(),two)
    var offer=pos+support*grip_offset+Vector3.UP*.008
    support_error=maxf(support_error,touch(v,from_side,offer,receive))
    if t>=HANDOFF:
        var open=smoothstep(HANDOFF,1.973,t)
        var dine=corner(t,1.824,2.456,3.02,3.371)
        var nibble=smoothstep(2.416,2.841,t)
        var eat=portions[1]
        for j in 2:
            portions[j].visible=j==0 or t<2.829
            jam[j].visible=open>.097
        portions[0].position.x=-.009*open
        var p=plate.to_global(Vector3(.009*open,.019,.0))
        var lip=v.to_global(v.bone("Lip").origin)
        var q=lip+v.global_basis*Vector3(-.017,-.052,.076)*(1.-nibble)
        var u=p.lerp(q,dine)
        u.y+=.061*sin(dine*PI)
        eat.global_position=u
        eat.scale=Vector3.ONE*(.841-.827*nibble)
        eat.rotation.x=.233*dine
        var pinch=u+v.global_basis*Vector3(-.051,-.003,-.023).lerp(Vector3(-.038,-.042,.047),dine)
        var grip=corner(t,1.57,1.813,2.724,3.113)
        bite_error=maxf(bite_error,touch(v,-1.,pinch,grip))
        if not chink:
            chink=true
            g.sound.play("china",-2.,1.097-.046*index,.0)
func served():
    if is_instance_valid(hot):hot.queue_free()
    hot=null
    guest.soft=.556
    guest.tilt=.0
    guest.reach=.0
    guest.eating=.0
    guest.pole=Vector3.ZERO
    guest.mouths=1.
    guest.thanked=true
    guest=null
    index=-1
    tempo=.0
    arrive=.0
    jam.clear()
    portions.clear()
    child.tea_lean=.0
    child.tea_reach=.0
    child.hat_angle=.0
    child.smile_override=.0
