extends "res://tests/porch.gd"
## Witness both hands on the cane through the stroke and check that
## the resting broom, the kitten and the shop all yield on interruption.
var s
var a
var granny
var snaps={}
var air=.0
var place=Vector3.ZERO
var clearance=4.
var contact=4.
var where=.0
var stage_name=""
func measure():
    if not s.working:return
    var brow=granny.bone("Head")
    var distance=5.
    for row in [[.0,.13,.0,.169],[.0,.065,.021,.123],[.0,.026,.057,.084],[.068,.10,.147,.052],[-.068,.10,.147,.052]]:
        var center=granny.to_global(brow*Vector3(row[0],row[1],row[2]))
        var q=s.cane.to_local(center)
        var closest=s.cane.to_global(Vector3.UP*clampf(q.y,.0,1.259))
        var gap=closest.distance_to(center)-row[3]-(.034 if q.y>1.167 else .017)
        distance=minf(distance,gap)
        for side in ["L","R"]:
            var h=granny.to_global(granny.bone("Hand"+side)*Vector3(.0,-.039,.0))
            contact=minf(contact,h.distance_to(center)-row[3]-.043)
    if distance<clearance:
        clearance=distance
        where=g.elapsed
        stage_name="park" if s.tucked<.999 else ("raise" if s.interest>.0 else "sweep")
    if "probe" in flags:
        var heads=[]
        for row in [[.0,.13,.0,.169],[.0,.065,.021,.123],[.0,.026,.057,.084],[.068,.10,.147,.052],[-.068,.10,.147,.052]]:
            var q=s.root.to_local(granny.to_global(brow*Vector3(row[0],row[1],row[2])))
            heads.append([q.x,q.y,q.z,row[3]])
        var shoulders=[]
        for side in ["R","L"]:
            var q=s.root.to_local(granny.to_global(granny.bone("Arm"+side).origin))
            var r=granny.sk.get_bone_rest(granny.index["Fore"+side]).origin.length()+granny.sk.get_bone_rest(granny.index["Hand"+side]).origin.length()
            shoulders.append([q.x,q.y,q.z,r*granny.scale.x])
        print("probe ",JSON.stringify([heads,shoulders,s.age/s.BEATS[s.which],s.tucked,s.interest,s.linger,s.which]))
    if "measure" in flags:
        print("fits ",g.elapsed," ",s.age," ",s.tucked," ",s.interest," ",s.error," ",distance," ",contact," ",granny.to_local(s.cane.to_global(Vector3.UP*1.179)))

func snap(which,eye,target,fov,once=true):
    if once and which in snaps:return
    snaps[which]=true
    await shot(which,s.root.to_global(eye)-s.root.to_global(target),s.root.to_global(target)-p.stage,fov)
func detail(label):
    var hand=granny.bone("HandL")
    var cane=s.cane
    var reach=cane.to_global(Vector3.UP*.589)
    var shoulder=granny.bone("ArmL")
    print(label+" gap %.4f, L shoulder "%s.error,shoulder.origin.snapped(Vector3.ONE*.001)," L palm ",hand.origin.snapped(Vector3.ONE*.001)," cane ",granny.to_local(reach).snapped(Vector3.ONE*.001)," tip ",s.end_of_bristles.snapped(Vector3.ONE*.001)," ground ",granny.position.y)
func aim(label):
    await snap(label,Vector3(1.951,1.356,3.146),Vector3(.027,.773,.192),37.6)
    await snap("back"+label,Vector3(.117,1.188,3.32),Vector3(.027,.671,.207),31.4)
    await snap("hand"+label,Vector3(-.421,1.283,1.425),Vector3(.014,1.044,.103),41.8)
    await snap("side"+label,Vector3(2.72,1.301,1.73),Vector3(.0,.797,.367),37.1)
func observe():
    if "debug" in flags:
        print("LANE ",s.home," start ",x.position," cat ",g.pets.cat.position," cam ",g.lens.cam.transform)
        var points=[[.464,2.11],[.089,3.53],[-1.287,3.981],[-2.64,3.47],[-3.273,2.452],[-3.662,.823]]
        var start=g.pets.cat.position
        for point in points:
            var c=g.land.at(point[0],point[1])
            print("DOT ",c," ",g.nav.navigable(c,.282)," path ",g.nav.route(start,c))
            start=c
    var seen=0
    var call=0
    var space=1.
    var flap=.0
    var gull=g.whistler
    var separated=10.
    for j in ceili(16.4/step):
        var previous=s.error
        g.advance(step)
        if "photo" in flags and j in [roundi(4./step),roundi(11.9/step)]:
            h.press(KEY_P)
            check((g.mode=="photo")== (j<5./step),"change camera mode")
        if j in [ceili(3.83/step),ceili(6.19/step),ceili(10.391/step),ceili(11.107/step)]:await shot("outside"+str(roundi(j*step)))
        measure()
        if s.working and s.tucked>.999 and s.error>previous+.001 and "debug" in flags:detail("miss")
        if s.working and not s.count and s.tucked<.47:
            await aim("pickup")
        if s.working and s.tucked>.993:
            if s.count==0:await aim("start")
            if s.count==1:
                if s.age>.222 and s.age<.342:await aim("push")
                if s.age>.337 and s.age<.447:
                    await aim("stroke")
                    await snap("toe",Vector3(1.253,.376,1.31),s.end_of_bristles+Vector3.UP*.232,36.)
                    await snap("folds",Vector3(1.238,1.127,1.31),Vector3(.041,.941,.312),33.61)
                if s.age>.504:await aim("recoil")
                if s.age>.719:await aim("return")
            if s.count==2:await snap("street",Vector3(-1.478,2.101,4.81),Vector3(.426,.609,.616),43.7)
            if s.count==3:await snap("day",Vector3(.123,1.359,3.722),Vector3(.18,.985,.576),42.6)
            if s.count==4:await snap("stem",Vector3(1.169,1.316,1.934),Vector3(.1,.837,.283),32.)
        if a.state!="":
            var state=a.state
            if state=="run":
                var gap=x.position.distance_to(g.pets.cat.position)
                separated=minf(separated,gap)
                var in_front=g.lens.cam.is_position_in_frustum(g.pets.cat.position+Vector3.UP*.24)
                if g.pets.cat.position.z>x.position.z+.26 and in_front:seen+=1
                if g.mode=="field" and gull.stage=="wait":
                    flap=maxf(flap,gull.bird.position.y-gull.start.y)
                if a.breeze.turning>.724 and in_front and g.quest.current=="cat":
                    call+=1
                    var camera=g.lens.cam
                    var kg=camera.unproject_position(g.pets.cat.position+Vector3.UP*.232)
                    var tip=camera.unproject_position(gull.bird.position+Vector3.UP*.186)
                    space=minf(space,absf(kg.x-tip.x)/root.get_visible_rect().size.y)
                var idx=roundi(a.streak*2.)
                if not snaps.has("stray"+str(idx)):
                    snaps["stray"+str(idx)]=true
                    await shot("stray"+str(idx))
            if state=="watch" and a.crouch>.77:state="low"
            if state=="spring":
                air=maxf(air,g.pets.back.position.y)
                check(g.pets.cat.position.distance_to(place)<.511,"continuous bound")
                if a.streak>=.366:state="fall"
                elif a.streak>=.187:state="bound"
            if state=="investigate" and a.streak>.417:state="nose"
            if state=="nose":
                var n=roundi(a.streak*6.)
                var center=s.root.to_local(g.pets.face.global_position)
                await snap("rose"+str(n),center+Vector3(.647,.194,-.992),center+Vector3(.0,-.008,-.011),28.41)
                await snap("bloom"+str(n),center+Vector3(1.514,.191,-.752),center+Vector3(.0,.001,-.013),24.14)
            if state=="bound":await shot("watching")
            await snap(state,Vector3(.716,1.243,4.141),Vector3(.206,.527,.973),39.51)
            await snap(state+"close",Vector3(1.49,.561,2.288),s.root.to_local(g.pets.cat.position)+Vector3.UP*.302,36.86)
            await snap("rush"+state,Vector3(2.981,.676,1.036),Vector3(.033,.773,1.041),38.7)
            await snap("wake"+state,Vector3(1.677,.424,.496),Vector3(.0,.352,1.673),38.21)
            await snap("field"+state,Vector3(3.661,1.263,2.736),Vector3(.128,.726,1.013),29.912)
            if state=="investigate":
                if a.streak>.093:await snap("spiral",Vector3(2.769,.752,2.563),Vector3(.0,.843,.663),35.5)
                if a.streak>.18:
                    await snap("swirl",Vector3(1.566,.636,.362),Vector3(-.076,.431,1.181),33.22)
                    await snap("petals",Vector3(2.013,.33,1.099),Vector3(-.14,.493,.834),29.995)
        if "debug" in flags and j%roundi(1./step)==0:
            print("%.2f "%(j*step),s.working," ",s.count," ",a.state," ",s.root.to_local(g.pets.cat.position).snapped(Vector3.ONE*.01)," ",a.count," ",s.high," ",["hero",x.position,g.quest.auto_tag,"cat",g.pets.cat.position,"clock",a.clock]," lin ",granny.position)
        place=g.pets.cat.position
    print("Hands: ",s.grips,", worst miss ",s.high*1000.," mm, ",s.count," strokes, ",a.grass_hits," blades, ",a.leaps," pounces, ",a.paw_hits," paw contacts, ",a.top," m")
    print("Visible ",seen*step," closest ",separated," petal ",a.stuck)
    check(a.found and seen*step>1. and separated>.631,"visible from path")
    check(call*step>.296,"reachable on turning "+str(call*step))
    if "old" not in flags and "photo" not in flags:
        print("Whistler rises ",flap," separation ",space)
        check(space>.075 and flap>.231,"hop clear of the kitten")
        check(gull.index==0 and gull.stage=="wait" and gull.perch[0].is_equal_approx(gull.beside),"still leads down the lane")
        check(absf(gull.onlooker)<.001 and gull.jump<=.0,"watching the player")
    check(not a.breeze.active and a.stuck>.495 and not a.flower,"tickles her nose")
    check(s.grips>16 and s.count>=5,"sweep cadence")
    check(s.high<.001,"grip error")
    check(a.grass_hits>=12,"tosses leaves")
    check(a.leaps==1 and a.paw_hits>=3 and air>.413,"kitten plays")
    check(g.pets.cat.position.distance_to(x.position)>.449,"keeps space")

func bounds():
    var l=g.land
    var v=s.root.to_global(Vector3(.282,.0,1.029))
    g.hero.warp(l.at(v.x,v.z),1.01)
    g.field(1.824,.0)
    spend(.296)
    g.hero.jump()
    for i in ceili(2.51/step):
        g.advance(step)
        measure()
        if not g.hero.grounded and g.hero.time_off>.166:await snap("jump",Vector3(1.371,1.496,3.786),Vector3(.137,1.176,.569),42.)
        if a.boot_hits>0 and i*step>.621:
            await snap("blow",Vector3(1.381,1.241,3.911),Vector3(.143,.84,.58),40.76)
        if a.boot_hits>0 and i*step>.981:
            await snap("whirl",Vector3(1.376,.561,3.212),Vector3(.126,.713,.722),47.)
            await snap("lin",Vector3(.81,1.484,1.671),Vector3(.0,1.174,.125),33.9)
    print("Free space ",clearance," at ",where," ",stage_name," hands ",contact)
    check(clearance>.004 and contact>.003,"glasses and jaw stay clear")
    check(a.boot_hits>3 and s.high<.001,"boots and reach "+str(a.boot_hits)+" "+str(s.high))
    f.start_chat("hello",Game.Tale.hello("lin",g.book),"lin")
    spend(.43)
    await shot("help")
    check(not s.working and s.at_rest and not a.chase and granny.tea_lean==.0,"greeting")
    f.skip()
    g.hero.warp(l.at(-.368,2.116),.0)
    spend(2.832)
    check(s.working,"back to work")
    g.crowd.people.lin.strolling=true
    spend(.114)
    check(not s.working and s.at_rest,"no floating broom")
    g.crowd.people.lin.strolling=false
    spend(1.36)
    check(s.working,"resumes at the doorstep")
    g.crowd.invite()
    spend(.75)
    check(not s.working and s.at_rest,"queuing")
    print("Jump: ",a.boot_hits," pieces and ",s.high*1000.," mm")
func run():
    flags=OS.get_cmdline_user_args()
    prefix="stoop"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.saving_disabled=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    f=g.film
    x=g.hero.body
    p=f.porch
    s=g.stoop
    a=s.leaves
    granny=g.crowd.where("lin")
    g.prefs.reduced="reduced" in flags
    spend(.371)
    g.play()
    if "listen" in flags:
        g.prefs.autoplay=true
        spend(1.341)
        h.press(KEY_E)
        for i in ceili(45./step):
            g.advance(step)
            if g.mode=="field":break
        check(g.mode=="field" and g.book.introduced,"morning played to the end")
    else:f.skip()
    if "old" in flags:
        g.hero.warp(g.land.at(-1.22,2.14),.183)
        g.field(-3.08,.0)
    if "intercept" in flags:await intercept()
    elif "away" in flags:await turn_away()
    else:
        await observe()
        await bounds()
    print("Sweeping ",calls," checks, ",bad," failed")
    g.sound.stop_all()
    await create_timer(.17).timeout
    quit(1 if bad else 0)

func intercept():
    for j in ceili(9./step):
        g.advance(step)
        if a.breeze.turning>.86:break
    check(a.breeze.active and g.quest.current=="cat","mew in reach")
    await shot("stop")
    h.press(KEY_E)
    spend(.61)
    check(not a.chase and g.mode=="act","can stroke moving kitten")
    check(not a.breeze.active and not a.pieces.any(func(q):return q.carried),"petals released")
    await shot("hello")
    spend(1.57)
    check(g.book.cat_friend and g.mode=="field" and x.vessel=="Saltbread" and x.desired_load,"keeps delivery")

func turn_away():
    spend(3.849)
    check(a.chase,"starts")
    g.hero.warp(g.town.landmarks.dock,1.312)
    g.field(.0,.0)
    spend(1.21)
    check(not s.working and s.at_rest and not a.enabled and not a.chase,"out of range")
    check(not a.pieces.any(func(q):return q.carried),"no sticky pieces")
    g.hero.warp(g.land.at(-1.22,2.14),.183)
    g.field(-3.08,.0)
    spend(3.31)
    check(s.working and a.enabled and not a.chase,"one crossing")
