extends "res://tests/biker.gd"
## The two footprints on a morning route are stamp and bicycle. Air,
## hand poses and ringing again cannot deliver or pay for a second bag.
const UP=Vector3.UP
const NEVER=Vector3.INF
var route=[]
var on_road=false
var loops=0
var answer=false
var station=-1
var clearance=99.
var lid=99.
var palm=99.
var wrist=NEVER
var sack=NEVER
var hand_speed=.0
var speed=.0
var last_down=.0
var landing=0.
var passed=0
var framing=1.
var extremity=""
var bottom=1.
var parasol_y=1.
var max_turn=.0
var eye_old=Vector3.ZERO

func run():
    headless=DisplayServer.get_name()=="headless"
    flags=OS.get_cmdline_user_args()
    prefix="morning"
    delta=1./30.
    for s in flags:
        if s.begins_with("day="):today=int(s.substr(4))
        if s.begins_with("fps="):delta=1./int(s.substr(4))
        if s.begins_with("prefix="):prefix=s.substr(7)
        if s.begins_with("first="):station=int(s.substr(6))
    use_pad="pad" in flags
    use_touch="touch" in flags
    real_taps=use_touch and not headless and "real" in flags
    answer="answer" in flags
    on_road="moving" in flags
    if headless:root.size=Vector2i(1440,810)
    if real_taps and not "all" in flags:flags.append_array(["map","buttons"])
    await journey()
    print("DAWN ",flags," ",count," checks ",errors," failures ",route,"  bag %.3f umbrella %.3f wrist %.3f  speed %.2f hand %.2f last drop %.2f m/s"%[clearance,lid,palm,speed,hand_speed,landing])
    print("FRAME %.3f for %s  roof %.3f lower %.3f turn %.2f"%[framing,extremity,parasol_y,bottom,max_turn])
    if is_instance_valid(g):g.sound.stop_all()
    quit(0 if errors==0 else 1)

func capsule(sample,top,sphere,radius):
    var along=clampf((sphere-sample).dot(top)/maxf(top.length_squared(),.0000001),.0,1.)
    return sphere.distance_to(sample+along*top)-radius

func edge(point,token,part):
    var lens=g.lens.cam
    var frame=lens.global_transform.affine_inverse()*point
    var width=1./maxf(.001,-2.*frame.z*tan(deg_to_rad(lens.fov)*.5))
    var aspect=Vector2(root.size).aspect()
    var p=Vector2(frame.x/aspect,-frame.y)*width+Vector2.ONE*.5
    var border=.5-maxf(absf(p.x-.5),absf(p.y-.5))
    if border<framing:
        extremity="%s %d %.3f at %s"%[token,route[-1],part,p]
        framing=border
    if token=="rim":parasol_y=minf(parasol_y,p.y)
    bottom=minf(bottom,1.-p.y)
func record_item(u,bag,canopy):
    var body=bike.driver.body
    var head=body.to_global(body.bone("Head").origin+UP*.104)
    var hat=body.global_transform*body.bone("Hat")
    var base=bag.global_position
    var way=base+bag.global_basis.y*.148
    var top=bag.global_basis.y*.241
    var above=base+bag.global_basis.y*.042
    var rim=canopy.to_global(UP*.755)
    var radius=canopy.global_basis.x.length()*.919
    if u>.0:
        edge(way,"sack",u)
        edge(head,"eyes",u)
        if canopy.visible:edge(canopy.to_global(UP*1.075),"rim",u)
        var eye=g.lens.cam.global_basis.z
        if eye_old!=Vector3.ZERO:max_turn=maxf(max_turn,eye_old.angle_to(eye)/delta)
        eye_old=eye
        if u>.59:edge(bike.parcels.boxes[route[-1]].to_global(UP*.89),"mail",u)
    var left=body.to_global(body.bone("HandL").origin)
    var right=body.to_global(body.bone("HandR").origin)
    if sack!=NEVER:
        speed=maxf(speed,sack.distance_to(base)/delta)
        last_down=(sack.y-base.y)/delta
    if wrist!=NEVER:hand_speed=maxf(hand_speed,wrist.distance_to(left)/delta)
    sack=base
    wrist=left
    var next=capsule(above,top,head,.272)
    var parasol=head.distance_to(rim)-radius-.174
    for j in 13:
        var centre=hat.origin
        var a=TAU*j/12.
        if j<12:centre+=hat.basis*Vector3(cos(a),.0,sin(a))*.333
        next=minf(next,capsule(above,top,centre,.137))
        parasol=minf(parasol,centre.distance_to(rim)-radius-.043)
    clearance=minf(clearance,next)
    lid=minf(lid,parasol)
    var fingers=minf(capsule(above,top,left,.144),capsule(above,top,right,.144))
    palm=minf(palm,fingers)
    if "trace" in flags:
        print("FLY %d %.4f %s %s %s %.3f %.3f %.3f %.3f"%[loops,u,way,hat.origin,left,next,parasol,fingers,last_down])
    loops+=1

func pose(id):
    if not headless and "side" in flags:
        if not "all" in flags and not id in flags:return
        var cam=g.lens.cam
        var original=cam.global_transform
        var field=cam.fov
        var show=h.hidden
        var frame=bike.vehicle.frame
        var aim=frame.to_global(Vector3(.0,1.096,.189))
        var dot=1. if "port" in flags else -1.
        var eye=frame.to_global(Vector3(dot*2.94,1.367,1.26))
        cam.global_transform=Transform3D(Basis.looking_at((aim-eye).normalized(),Vector3.UP),eye)
        cam.fov=44.8
        h.hidden=true
        await snap(id)
        cam.global_transform=original
        cam.fov=field
        h.hidden=show
    else:await snap(id)
func journey():
    await scene()
    if "apron" in flags or "sailor" in flags:
        b.clothes=1 if "apron" in flags else 2
        g.sync()
    if "allbut" in flags:
        b.doorbells=31
        b.vanes=31
        bike.restore()
    if not await seat(true):return
    if station>=0:bike.select(station)
    while Sheet.open(b):
        var who=bike.focus
        var old_mask=b.vanes
        var ask=answer and (old_mask&(1<<who))==0
        var waiting=ask and "after" in flags
        route.append(who)
        var before=Sheet.remaining(b)
        var total=Sheet.total(b)
        bike.guide()
        for i in ceili(34./delta):
            if not bike.road.waiting:break
            g.advance(delta)
            if on_road and bike.reachable()==who:break
        if bike.reachable()!=who:print("missed ",who," reachable ",bike.reachable()," trouble ",bike.road.trouble," far ",bike.road.far()," speed ",bike.rolling.speed," pos ",bike.where()," hint ",bike.label)
        if not check(bike.reachable()==who,"at house"):return
        if not on_road:advance(.758)
        await snap("here"+str(who))
        print("STOP ",who," gap ",bike.road.distance(who)," speed ",bike.rolling.speed)
        await ring()
        var line=bike.parcels
        if not check(line.active(),"bag"):return
        if ask and passed==0 and "reload" in flags:
            advance(.71)
            await ring()
            if not check(line.active() and bike.fan.pending==who and not Sheet.answered(b,who),"wait for parcel"):return
            if not await reload_saddle():return
            line=bike.parcels
            if not check(bike.fan.pending==-1 and not line.active() and b.vanes==old_mask,"no paint before delivery"):return
            await ring()
        var bag=line.source
        var next=0
        sack=bag.global_position
        wrist=NEVER
        eye_old=Vector3.ZERO
        var marks=[.039,.119,.189,.276,.378,.479,.544,.608,.684,.774,.841,.934]
        for j in ceili(6./delta):
            g.advance(delta)
            var fraction=line.progress()
            if ask and not waiting and bike.fan.pending<0 and line.active() and fraction>=.253:
                if not check(bike.call_at()==who,"ask the right neighbour"):return
                await snap("again"+str(who))
                await ring()
                if not check(bike.fan.pending==who and b.vanes==old_mask and bike.call_at()==-1,"one call only"):return
                bike.ring()
            if fraction>.0:check(absf(bike.rolling.speed)<.02,"stationary release")
            elif not line.umbrella.visible:
                check(bag.get_parent()==bike.vehicle.frame and bag.global_position.distance_to(bike.vehicle.surface(line.id).origin)<.024,"kept on rack")
            record_item(fraction,bag,line.umbrella)
            if not line.active():
                landing=maxf(landing,absf(last_down))
                break
            if next<marks.size() and fraction>=marks[next]:
                await pose("up"+str(who)+"-"+str(next))
                next+=1
            if not check(Sheet.remaining(b)==before and b.tender==purse,"in flight"):return
        if not check(not line.active() and line.lots[who]==bag,"arrived"):return
        await snap("arrive"+str(who))
        if waiting:
            advance(4.02)
            if not check(bike.call_at()==who and b.vanes==old_mask,"no timer"):return
            await snap("later"+str(who))
            await ring()
        if ask:
            if not await paper(who,old_mask):return
        elif not check(b.vanes==old_mask,"ordinary bell leaves paper unchanged"):return
        advance(.875)
        await snap("after"+str(who))
        if not check(Sheet.remaining(b)==before-1 and Sheet.total(b)==total and loaded() and b.tender==purse,"one delivery"):return
        passed+=1
        if "short" in flags:break
    check(passed==route.size(),"correct number")
    check(clearance>.015 and lid>.015 and palm>.017,"clear hat and hands")
    check(landing<.652,"soft landing")
    check(bike.driver.wave==.0 and bike.driver.hand_error<.013,"holding handlebars")
    if "framing" in flags:
        check(framing>.008 and max_turn<3.85,"keep bag, rider and basket visible")

func paper(i,old_mask):
    var target=old_mask|(1<<i)
    var fan=bike.fan
    if not check(b.vanes==target and Sheet.answered(b,i) and bike.call_at()==-1 and loaded(),"one colour"):return false
    if not check(g.saved.vanes==target,"saved at contact"):return false
    var rows=b.run_sheet.duplicate(true)
    if not check(not Sheet.greeted(b,i),"cannot earn twice"):return false
    bike.ring()
    if not check(b.vanes==target and b.run_sheet==rows and b.tender==purse,"ring doesn't sell"):return false
    var seen=0
    var show=[.139,.275,.399,.512,.673,.811,.928]
    if not g.prefs.reduced:
        if not check(fan.who==i and fan.reed.visible,"folded note"):return false
        if "ignore" in flags:
            h.keys[KEY_W]=true
            advance(.085)
            if not check(not bike.shot.active and bike.rolling.power>.1,"manual immediately"):return false
            advance(.186)
            h.keys.clear()
        if "interrupt" in flags:
            advance(.57)
            if not check(fan.who==i and b.vanes==target,"in the air"):return false
            if not await reload_saddle():return false
            fan=bike.fan
            if not check(fan.who==-1 and not fan.plain[i].visible and b.vanes==target,"one reply after reload"):return false
        for j in ceili(4./delta):
            g.advance(delta)
            if fan.who<0:break
            var tip=fan.wings[i].to_global(UP*.127)
            edge(tip,"reply",fan.sweep)
            if "notes" in flags:
                var actor=bike.driver.body
                var hat=actor.to_global(actor.bone("Hat").origin)
                print("VANE ",i," %.3f"%fan.sweep," ",tip," ",hat," gap %.3f"%tip.distance_to(hat))
            if seen<show.size() and fan.sweep>show[seen]:
                await snap("wind"+str(i)+"-"+str(seen))
                seen+=1
    advance(.38)
    if not check(fan.who<0 and fan.colour==target and fan.wings[i].visible and not fan.plain[i].visible and fan.posy.visible==(target==63),"landed"):return false
    if not g.prefs.reduced:
        var normal=(fan.hub.global_position-g.lens.cam.global_position).normalized()
        var wearer=bike.driver.body
        var gap=(wearer.to_global(wearer.bone("Hat").origin)-fan.hub.global_position).slide(normal).length()
        if "framecheck" in flags:check(gap>.54 and absf(normal.dot(fan.hub.global_basis.z))>.44,"separate face and pinwheel")
        print("TURN ",i," staged ",bike.shot.framing," delta %.3f eye %.3f angle %.3f"%[angle_difference(bike.rolling.yaw,bike.shot.yaw),gap,absf(normal.dot(fan.hub.global_basis.z))])
    await snap("painting"+str(i))
    if "reload" in flags:
        if not await reload_saddle():return false
        fan=bike.fan
        if not check(b.vanes==target and fan.colour==target and not fan.plain[i].visible and bike.call_at()==-1,"keep colour"):return false
        await snap("saved"+str(i))
    return true
