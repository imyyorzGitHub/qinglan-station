extends "res://tests/porch.gd"
## Enter from the street and from the oven. Check each hand while the
## pan clears the rolling pin and is set down again to change an order.
var k
var q
var b
var rim
var previous={}
var roller=1.
var fastest=.0
var wrist=.0
var worst={}
var touches=0
var arm_error=.0
var inner=1.
var palm_clear=1.
var tips=1.
var elbow_clear=1.
var side_depth=1.
var sheet_depth=1.
const TIPS={"Index":.0144,"Middle":.018,"Ring":.0159,"Little":.0115}
func sheet_gap(p:Vector3,size:Vector3):
    var v=p.abs()-size
    return (v.max(Vector3.ZERO)).length()+minf(.0,maxf(v.x,maxf(v.y,v.z)))
func pin_gap(world:Vector3,radius):
    var v=world-k.rolling.pin.global_position
    var x_abs=absf(v.x)
    var core=Vector3(maxf(x_abs-.181,.0),v.y,v.z).length()-.03491
    var handle=Vector3(maxf(x_abs-.272,.0),v.y,v.z).length()-.01765
    return minf(core,handle)-radius
var last=Vector3.ZERO
func observe(label,moving=false):
    var basics=[label,snappedf(rim.t,.001),x.position]
    var jump=x.position.distance_to(last)/step
    last=x.position
    if jump>speed:
        speed=jump
        worst.travel=[jump]+basics
    if not moving:
        previous.clear()
        return
    if not is_instance_valid(x.carry):return
    if k.draught.mitts and k.draught.mitts[0].visible:check(false,"bare hands moving cold dough")
    var pan=x.carry.global_transform
    var to_local=pan.affine_inverse()
    var low=1.
    for i in range(-9,10):
        var point=k.rolling.pin.to_global(Vector3(.0236*i,.0,.0))
        var v=to_local*point
        var spacing=Vector3(maxf(.0,absf(v.x)-.489),maxf(.0,absf(v.y-.0095)-.0135),maxf(.0,absf(v.z)-.281)).length()
        low=minf(low,spacing*pan.basis.x.length()-.0351)
    if low<roller:
        roller=low
        worst.roller=[roller]+basics+[pan.origin]
    var err=.0
    var tilt=.0
    for id in ["L","R"]:
        var hand=x.bone("Hand"+id)
        var elbow=x.bone("Fore"+id)
        var shaft=hand.basis*x.sk.get_bone_rest(x.index["Hand"+id]).origin
        var turn=rad_to_deg((hand.origin-elbow.origin).angle_to(shaft))
        if turn>wrist:
            wrist=turn
            worst.turn=[wrist,id]+basics
        var side=1. if id=="L" else -1.
        var pad=x.to_global(hand*Vector3(-.02755*side,-.046,.009))
        if previous.has(id):
            var rate=pad.distance_to(previous[id])/step
            if rate>fastest:
                fastest=rate
                worst.speed=[rate,id]+basics+[previous[id],pad]
        previous[id]=pad
        var j=0 if side>0. else 1
        var finger=x.to_global(rim.finger(x,side))
        var thumb=x.to_global(rim.thumb(x,side))
        var fore=1.
        var clear=1.
        for m in 7:
            var w=m/6.
            var mid=x.to_global(elbow.origin.lerp(hand.origin,w))
            var size=lerpf(.0348,.023,w)
            var dist=pin_gap(mid,size)
            fore=minf(fore,dist)
            if dist<inner:
                inner=dist
                worst.fore=[dist,id]+basics+[mid]
            var top=(mid-k.table_pos).y-size-.894
            if mid.z>k.table_pos.z-.57 and top<elbow_clear:
                elbow_clear=top
                worst.elbow=[top,id]+basics+[mid]
        if rim.weight>.9:
            var points={"finger":finger,"thumb":thumb,"wrist":x.to_global(hand.origin),"palm":pad}
            for tip in TIPS:points[tip]=x.to_global(x.bone(tip+"Tip"+id)*Vector3(-.00895*side,-TIPS[tip],.00233))
            for name in points:
                var spot=points[name]
                var r=.023 if name in ["wrist","palm"] else .009
                var dist=pin_gap(spot,r)
                clear=minf(clear,dist)
                if dist<palm_clear:
                    palm_clear=dist
                    worst.palm=[dist,id]+basics+[spot]
                var rise=spot.y-r-k.table_pos.y-.894
                if rise<tips:
                    tips=rise
                    worst.tip=[rise,id,name]+basics+[spot]
                var local=to_local*spot
                var thru=sheet_gap(local-Vector3(.0,.032,-.27),Vector3(.4885,.027,.014))*pan.basis.x.length()
                var steel=sheet_gap(local-Vector3(.0,.01,.0),Vector3(.485,.0135,.275))*pan.basis.x.length()
                if "edge" in flags and (name in ["thumb","Index","Middle","Little","palm"]):
                    print("E ",id," ",snappedf(rim.t,.001)," ",name," ",local.snapped(Vector3.ONE*.001)," ",snappedf(thru,.001)," ",snappedf(steel,.001))
                if thru<side_depth:
                    side_depth=thru
                    worst.thru=[thru,id,name]+basics+[local]
                if steel<sheet_depth:
                    sheet_depth=steel
                    worst.steel=[steel,id,name]+basics+[local]
        if "hands" in flags and id=="L":print("%s %.3f  wrist %d   fore %d   palm %d   tip  "%[label,rim.t,roundi(turn),roundi(fore*1000.),roundi(clear*1000.)],(finger-k.table_pos).snapped(Vector3(.001,.001,.001)),"  ",(thumb-k.table_pos).snapped(Vector3(.001,.001,.001)),"  ",(x.to_global(hand.origin)-k.table_pos).snapped(Vector3(.001,.001,.001)))
        if rim.grades[j]>=.9999:
            var where=(finger+thumb)*.5 if rim.pinching[j] else pad
            var gap=where.distance_to(x.to_global(rim.aims[j]))
            err=maxf(err,gap)
            touches+=1
            if gap>arm_error:
                arm_error=gap
                worst.gap=[gap,id]+basics+[pad,pan.origin]
        tilt=maxf(tilt,turn)
    if "trace" in flags:print(label," %.3f  roll %+.1f   grip %.1fmm   wrist %.1f  tilt %.1f  hold %.2f "%[rim.t,low*1000.,err*1000.,tilt,x.hat_angle,x.hold],x.position," ",pan.origin)

func snap(label):
    await shot(label)
    var target=k.table_pos+Vector3(.0,.97,-.287)-p.stage
    await shot(label+"b",Vector3(.98,.237,-.214),target,33.)
    await shot(label+"c",Vector3(-.691,.412,.626),target+Vector3.UP*.113,39.)

func next_step(label,part):
    g.advance(step)
    if g.mode!="field" and g.mode!="prep":return false
    observe(label,part)
    return true
func approach(which,via):
    if via==0:h.press(KEY_T)
    if via==1:q.touch_world(g.lens.cam.unproject_position(q.station("table")))
    if via==2:q.interact("table")
    var age=.0
    var n=.0
    while g.mode=="field" and age<12.:
        if not next_step(which,false):break
        if age+.001>=n:
            await shot(which+str(roundi(n*4.)))
            n+=.25
        age+=step
        if g.mode=="field" and not g.hero.moving_to:break
    print(which," arrived ",g.mode," ",age," ",x.position," ",x.rotation.y," yaw ",g.lens.yaw)
    check(g.mode=="prep",which+" reached")
    n=.0
    while rim.entering:
        var full=rim.packed
        if not next_step(which,full and rim.t+step>rim.TURN and rim.t+step<rim.TURN+rim.TAKE):break
        if rim.t>=n:
            await snap(which+"in"+str(roundi(n*8.)))
            n+=.125
    check(x.position.distance_to(rim.spot(k))<.004 and b.phase==b.WAIT and not x.desired_load,which+" ready")
    spend(.351)
    await shot(which+"work")

func leave(which,method=0,interrupt=-1.):
    if method<0:g.back()
    else:h.press(KEY_E)
    var sent=false
    check(g.mode=="field" and rim.leaving==(not g.prefs.reduced),which+" leave")
    var age=.0
    var n=.0
    var outing=[]
    print(which," route ",g.hero.route," tray ",b.tray)
    while (rim.leaving or g.hero.moving_to) and age<9.:
        if not sent and interrupt>=.0 and age>=interrupt:
            if method==1:h.press(KEY_T)
            elif method==2:q.touch_world(g.lens.cam.unproject_position(q.station("oven")))
            elif method==3:h.stick=Vector2.RIGHT
            elif method==4:h.press(KEY_E)
            sent=true
            print("request ",age," ",q.auto_tag," ",g.hero.route)
        if g.mode!="field":break
        if not next_step(which,rim.leaving and rim.packed and rim.t+step<rim.TAKE):
            break
        if g.mode=="field" and age+.0001>=n:
            if n<1.381:await snap(which+str(roundi(n*10.)))
            else:await shot(which+str(roundi(n*10.)))
            outing.append(x.position.snapped(Vector3.ONE*.01))
            n+=.1 if n<1.381 else .3
        age+=step
    h.stick=Vector2.ZERO
    print(which," end ",age," ",g.mode," ",x.position," ",outing)
    if method in [1,2]:
        check(g.mode=="bake",which+" oven")
        return
    if method==3:
        check(q.auto_tag=="" and not g.hero.moving_to and g.mode=="field" and x.vessel=="Pan","took control")
        return
    if method==4:
        check(g.mode=="prep","last-second change")
        if g.mode=="prep":
            var v=0
            while rim.entering:
                if not next_step("holding",rim.t+step<rim.TURN+rim.TAKE):break
                if v%3==0:await snap("down"+str(v/3))
                v+=1
            check(x.position.distance_to(rim.spot(k))<.005 and not x.desired_load,"let go")
            check(b.phase==b.WAIT and b.tray==[0,1,0,1] and b.trimmings==[10,9,12,11] and k.pan.visible,"unchanged")
        return
    check(g.mode=="field" and x.position.distance_to(g.town.landmarks.table)<.201,which+" outside")
    check(x.desired_load==(method==0),which+" carrying")
    spend(.41)
    last=x.position
    await shot(which+"out")

func fill():
    for action in [1,2,1,2]:
        h.press(KEY_1+action-1)
        spend(.451)
    check(b.tray==[0,1,0,1],"filled")
    if b.tray.size()==4:
        for i in 4:b.decorate(i,[10,9,12,11][i])
        k.refresh()
    spend(.546)
    last=x.position
func check_hands():
    check(arm_error<.0005,"contact")
    check(roller>.01,"sheet over pin")
    check(inner>.005,"sleeves over pin")
    check(palm_clear>.009,"fingers over pin")
    check(tips>.007 and elbow_clear>.007,"table top")
    check(side_depth>.0005 and sheet_depth>-.0009,"knuckles outside sheet")
    check(wrist<43. and fastest<3.9,"turn")
func run():
    flags=OS.get_cmdline_user_args()
    var method=1
    var early=.263
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
        if opt.begins_with("target="):method=int(opt.substr(7))
        if opt.begins_with("request="):early=float(opt.substr(8))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    x=g.hero.body
    b=g.book
    k=g.galley
    q=g.quest
    rim=k.rim
    h=g.hands
    f=g.film
    p=f.porch
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    b.milled=true
    b.shaken=7
    b.fruit_bits=63
    b.picked=[true,true,true]
    g.sync()
    g.hero.warp(g.land.at(-10.823,4.128),2.21)
    g.field(-1.04,.0)
    g.prefs.reduced="reduced" in flags
    spend(.836)
    last=x.position
    if "short" not in flags:
        await approach("road",0)
        if not bad:await leave("empty",-1)
        if not bad:await approach("back",2)
    else:
        g.hero.warp(rim.approach(k))
        q.prepare()
        spend(.835)
        last=x.position
    if not bad:fill()
    if not bad and "short" not in flags:
        await leave("tray",0)
        if not bad:await approach("redo",1)
        check(b.trimmings==[10,9,12,11],"trimmings survive")
    if not bad:await leave("go",method,early)
    print("motion ",worst)
    print("samples ",touches," roller ",roller," palms ",arm_error," wrist ",wrist," hand speed ",fastest," body speed ",speed," fore ",inner," palm ",palm_clear," tip ",tips," elbow ",elbow_clear)
    if not g.prefs.reduced:
        check(speed<5.4,"on foot")
        check(touches>0,"made contact")
        check_hands()
    g.sound.stop_all()
    print("LIFTER ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
