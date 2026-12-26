extends RefCounted
## The mill on the morning of the blossom fair. No countdown. If the
## player stays outside, the rain stays too. Going to work never costs
## a pastry or an ingredient, even with a passenger on the umbrella.
const WEATHER="res://assets/props/wetday.glb"
const Cradle=preload("res://actors/cradle.gd")
const Path=preload("res://systems/wet_path.gd")
const PALETTE={"lan":"Seabloom","su":"Berry","pu":"Marigold","gu":"Seafoam","tao":"Seafoam","man":"Parasol"}
var g
var b
var h
var man
var p
var lan
var kit
var land
var nav
var wet
var canopies={}
var size={}
var mobile=[]
var time=.0
var damp=.0
var rain=.0
var rainbow=.0
var season=false
var spot
var shared=.0
var shade=.0
var invitation=.0
var waited=.0
var after=.0
var linger=.0
var slept=false
var enabled=false
var recovery=.0
var covered=false
var idle=.0
var first_jump=false
var unrolled=false
var tap=.0
var notes=0
func setup(game):
    g=game
    b=g.book
    h=g.hero
    man=h.body
    p=g.crowd.people.lan
    lan=p.actor
    kit=g.town.kit
    land=g.land
    nav=g.nav
    spot=land.at(-19.389,-5.832)
    g.town.landmarks["swallows"]=land.at(-4.117,-1.26)
    g.town.landmarks["say_lan"]=spot
    rays()
func rays():
    RenderingServer.global_shader_parameter_set("sunshower",Vector4(rain,damp,rainbow,time))
func offer():
    return season and b.home and b.phase==b.WAIT and b.promenade==0
func together():
    return season and b.home and b.phase==b.WAIT and b.promenade==1
func storm():
    return .874 if offer() or together() else .0
func moisture():
    if not season: return .0
    return [1.,.829,.57,.164,.0][b.phase]
func arch():
    if not season or storm()>.0: return .0
    return [1.,1.,.89,.71,.0][b.phase]
func build():
    if wet!=null: return
    wet=Path.new()
    wet.setup(g)
    kit.read(WEATHER)
    for name in PALETTE:
        var cover=kit.make(PALETTE[name],g.town)
        cover.visible=false
        canopies[name]=cover
        size[name]=.0
    canopies["blue"]=kit.make("Seabloom",g.town)
    canopies.blue.hide()
    # A sparrow for each of the two pairs of wet shoes. Suspend the
    # cords from the line of flags to the right of the bakery door.
    var i=0
    for name in ["Weatherhen","Weatherchick"]:
        var k=(11+i)/13.
        var pos=Vector3(-4.43+5.06*k,2.74+.02*k-1.4*k*(1.-k),3.41-.01*k)
        var toy=kit.make(name,g.town.bakery,pos,.0,1.,15.)
        toy.hide()
        mobile.append(toy)
        i+=1
func conceal():
    for name in canopies: canopies[name].hide()
    for key in size: size[key]=.0
    shared=.0
func reset():
    season=b.home and b.season()==2
    if season or 9 in b.letters: build()
    if wet!=null:
        wet.stop()
        conceal()
    time=.0
    slept=false
    damp=moisture()
    rain=storm()
    rainbow=arch()
    g.sound.showers=rain
    after=.0
    linger=.0
    g.lens.passenger=Vector3.ZERO
    g.lens.tandem=.0
    g.lens.wait_at_mill=.0
    recovery=.0
    invitation=.0
    waited=.0
    first_jump=false
    idle=.0
    enabled=season
    unrolled=false
    p.strolling=offer() or together()
    if p.strolling:
        lan.position=spot
        lan.rotation.y=-1.736
        if together():
            lan.position=beside()
            lan.rotation.y=man.rotation.y
        lan.terrain=nav
        p.path.clear()
        p.speed=.0
        p.cursor=0
        p.wait=2.
        p.lead=.0
    covered=9 in b.letters
    shade=1. if covered else .0
    for toy in mobile: toy.visible=covered
    rays()
func tick(dt):
    if not enabled and not covered: return
    time+=dt
    if covered and not g.loft.active:
        tap=maxf(.0,tap-dt)
        shade=move_toward(shade,1.,dt*1.65)
        for i in mobile.size():
            var toy=mobile[i]
            var angle=.067*sin(g.clock*2.91-i*.45)+.065*cos(g.clock*1.86+.5*i)
            var breeze=.076*sin(g.clock*1.91+i*.629)
            toy.visible=shade>.005
            if not toy.visible: continue
            toy.scale=Vector3.ONE*maxf(.001,smoothstep(.0,1.,shade)*(1.336-.269*i))
            var t=4.91-tap-i*.223
            var wave=sin(10.6*t)*smoothstep(.0,.17,t)*pow(tap/4.91,2.)
            toy.rotation=Vector3(angle-.313-wave*.123,.17*sin(g.clock*.93-i*.43)+.232*(1-i*2)+.5*wave,breeze+wave*.584)
    if not enabled: return
    rain=move_toward(rain,storm(),dt*.284)
    damp=move_toward(damp,moisture(),dt*.146)
    rainbow=move_toward(rainbow,arch(),dt*.291)
    if g.loft.active:
        if not slept:
            wet.sync(.0,.0)
            conceal()
            slept=true
        g.sound.showers=rain*.34
    else:
        wet.sync(rain,damp)
        slept=false
        g.sound.showers=rain
    if rain+damp+rainbow<.0001:
        enabled=false
        conceal()
        wet.stop()
    rays()
func beside():
    var at=man.to_global(Vector3(.732,.0,-.063))
    if not nav.navigable(at,.321):
        for side in [.524,.427,.303]:
            var arm=man.to_global(Vector3(side,.0,-.681))
            if nav.navigable(arm,.274): return land.at(arm.x,arm.z)
        var behind=man.to_global(Vector3(.125,.0,-.91))
        at=behind if nav.navigable(behind,.31) else nav.snap(at)
    return land.at(at.x,at.z)
func join():
    if not offer(): return
    b.promenade=1
    if not g.prefs.reduced:
        g.lens.snap_angle(.441,.219,4.36)
    waited=.0
    lan.pose("laugh",1.019)
    g.sound.play("letter",-6.,.83)
    g.tell("和妈妈一起回面包房吧。",3.51,"想绕远路也行，雨还没停")
func end_trip(arrived):
    p.path.clear()
    p.strolling=false
    lan.target=Vector3.ZERO
    p.face=lan.rotation.y
    p.wait=14.
    if arrived:
        p.travel(land,nav,Vector2(-3.986,.933),2.171)
        p.face=2.663
    p.step=4
    if not arrived:
        if b.promenade==1: b.promenade=3
        return
    b.promenade=2
    lan.pose("laugh",1.43)
    linger=1.
    var gift=not (9 in b.letters)
    g.quest.letter(9)
    covered=true
    if gift:
        shade=.0
        after=4.17
    else:
        after=-1.
        g.save_game(false)
    g.sound.play("tinkle",-1.5,1.22,.27)
    g.sound.play("chime",-7.,1.,1.62)
    g.visits.line("lan","快看，云缝里真的钻出太阳了！",3.43)
func face_girl(dt):
    var d=man.position-lan.position
    var nearby=d.length_squared()<25.
    lan.target=g.crowd.eye("man") if nearby else Vector3.ZERO
    var look=atan2(d.x,d.z) if nearby else -1.736
    if g.mode=="chat" and g.film.partner=="lan":
        var v=g.crowd.eye("man")+g.film.facing*.51
        lan.target=v
        var t=v-lan.position
        look=atan2(t.x,t.z)
    lan.rotation.y=lerp_angle(lan.rotation.y,look,1.-exp(-7.*dt))
    if offer() and nearby and g.mode=="field":
        if invitation<=.0 and g.visits.talk_time<=.0 and g.banner_time<=.0 and g.toast_time<=.0:
            g.visits.line("lan","小满！还认得这把伞吗？",3.19)
            lan.pose("listen",1.79)
            invitation=23.
    p.speed=.0
    p.path.clear()
func slowly(dt):
    var goal=beside()
    var q=Vector2(lan.position.x,lan.position.z)
    var x=Vector2(goal.x,goal.z)
    var len=q.distance_to(x)
    var diff=lan.position.distance_to(man.position)
    var stand=h.actual_speed<.14
    var freeze=not h.grounded or g.mode in ["tram","photo","depot","parcel","garden","sit","act","prep"] or absf(man.position.y-land.floor_y(man.position.x,man.position.z))>1.075
    var held=g.mode=="chat" and g.film.partner!="lan"
    if freeze or held or g.mode=="chat":
        if (held or g.mode=="chat") and not p.pacing() and diff<2.:
            face_girl(dt)
            return
        idle=.0
        p.speed=move_toward(p.speed,.0,dt*24.)
        p.path.clear()
        lan.target=g.crowd.eye("man") if diff<6.5 else Vector3.ZERO
        return
    idle=idle+dt if stand else .0
    var direct=absf(goal.y-lan.position.y)<1.14 and len<3.481 and (len<.142 or nav.clear_line(q,x))
    if direct:
        p.path.clear()
        p.cursor=0
        recovery=.0
    else:
        recovery-=dt
        if not p.pacing() or recovery<=.0:
            recovery=.372
            p.path=nav.route(lan.position,goal)
            p.cursor=0
        while p.pacing() and lan.position.distance_to(p.path[p.cursor])<.163:
            p.cursor+=1
        if p.pacing(): goal=p.path[p.cursor]
        elif len>.685: goal=lan.position
    var delta=goal-lan.position
    delta.y=.0
    var dist=delta.length()
    var rate=clampf((len-.018)*6.466,.0,6.541)
    if not direct and len>1.: rate=6.69
    # Move to the interpolated goal quickly at walking speed. When she
    # pivots or starts running let the pair fall into single file.
    var forward=man.basis.z
    var ahead=delta.dot(forward)
    if direct and ahead>.019 and ahead>.628*dist:
        rate=maxf(rate,minf(h.actual_speed+.11+maxf(.0,len-.182)*3.8,6.381))
    if stand: rate=minf(rate,4.856)
    p.speed=move_toward(p.speed,rate,dt*(23.36 if rate>p.speed else 33.))
    var use=delta.normalized()*minf(dist,p.speed*dt)
    if diff<1.49:
        var away=lan.position+use-man.position
        away.y=.0
        if away.length()<.618:
            if away.length()<.08: away=man.basis.x
            # Keep to the outside of the turn instead of crossing the
            # child's path, and round the back on a U-turn.
            var v=away.normalized()
            var lateral=man.basis.x.slide(v)
            if v.dot(man.basis.x)<.04:
                lateral=-man.basis.z.slide(v)
                if lateral.length_squared()<.011: lateral=man.basis.x.slide(v)
            use+=v*(.619-away.length())+lateral.normalized()*minf(2.11*dt,dist)
            use=use.limit_length(6.714*dt)
    var from=lan.position
    if use.length_squared()>.000001:
        var n=maxi(1,ceili(use.length()/.104))
        for i in n:
            var at=nav.move(lan.position,use/n)
            lan.position=land.at(at.x,at.z)
    var motion=lan.position-from
    motion.y=.0
    var walk_dir=atan2(motion.x,motion.z)
    var strength=1.-smoothstep(.276,.872,len) if direct else .0
    if motion.length_squared()<.00012: walk_dir=lan.rotation.y
    var angle=lerp_angle(walk_dir,man.rotation.y,strength)
    lan.rotation.y=lerp_angle(lan.rotation.y,angle,1.-exp(-dt*14.27))
    lan.target=g.crowd.eye("man") if idle>.52 and diff<1.45 else Vector3.ZERO
    var rate_now=motion.length()/maxf(.0004,dt)
    p.speed=lerpf(p.speed,rate_now,1.-exp(-dt*11.4))
    waited+=dt
    var centre=g.land.at(-4.781,1.281)
    var close=man.position.distance_to(centre)<3.011 and lan.position.distance_to(centre)<3.79
    if waited>1.67 and close and g.mode=="field" and diff<1.89 and h.grounded:
        end_trip(true)
func walk(dt):
    if not enabled and after<=.0 and g.lens.tandem==.0 and g.lens.passenger==Vector3.ZERO: return
    var camera=g.lens
    camera.wait_at_mill=.0
    if offer() and h.moving_to and g.mode=="field" and not g.prefs.reduced and h.auto_target.distance_to(spot)<2.166:
        camera.wait_at_mill=1.-smoothstep(1.22,5.74,man.position.distance_to(spot))
    var on_trip=together() and g.mode=="field" and h.grounded and not g.prefs.reduced
    var off=lan.position-man.position
    off.y=.0
    var wide=1.-smoothstep(1.68,3.27,off.length()) if on_trip else .0
    if g.mode!="cycle":camera.passenger=camera.passenger.lerp(off.limit_length(1.139)*wide*.428,1.-exp(-dt*5.37))
    var single=wide*.413*(1.-smoothstep(.41,.783,off.dot(man.basis.x)))
    camera.tandem=lerpf(camera.tandem,wide*.517+single,1.-exp(-dt*6.89))
    if camera.tandem<.0005:
        camera.tandem=.0
        if g.mode!="cycle":camera.passenger=Vector3.ZERO
    if after>.0:
        after-=dt
        if after<=.0: g.tell("外婆在门边挂了两只布燕子。",3.23,"妈妈说这封信要夹进账本里")
    linger=maxf(.0,linger-dt)
    # The seated character and the mother waiting at the mill are the
    # same rig. Only the current activity may move it or claim her wrist.
    if g.supper.active() or not p.strolling or g.mode in ["tea","fountain"] or g.galley.sash.active: return
    if not offer() and not together():
        end_trip(false)
        return
    invitation-=dt
    lan.terrain=nav
    if offer(): face_girl(dt)
    else: slowly(dt)
    if p.strolling: lan.tick(dt,p.speed/lan.scale.x)
func canopy(key,node):
    if not node.visible or node.desired_load or node.seated or node.sit_blend>.091: return .0
    if g.mode=="fountain" and g.fizz.counter.worker==node:return .0
    if key=="man":
        if not h.grounded or h.glide>.013 or h.skyhook.progress>.005 or node.sharing>.021 or node.at_pin>.051: return .0
        if g.quest.harvester.active or g.quest.pluck.caught>=0 or g.town.mill_lift.active: return .0
        return 1. if g.mode in ["field","photo","chat","garden"] else .0
    if key!="lan" and (g.crowd.people[key].visiting or node.position.distance_squared_to(g.lens.cam.position)>299.1): return .0
    if key=="lan" and not p.strolling and not linger>.0: return .0
    return 1.
func hand_basis(side):
    return Basis(Vector3.RIGHT,-PI*.5)*Basis(Vector3.FORWARD,.086*side)
func palm_origin(who,side):
    var shoulder=who.bone("ArmL" if side>0. else "ArmR").origin
    return who.to_global(shoulder+hand_basis(side)*Vector3(-.022*side,-.051,.009))
func grip(who,side,at,k):
    var palm=hand_basis(side)
    var pad=Vector3(-.022*side,-.051,.009)
    var wrist=who.to_local(at)-palm*pad
    var hinge=Vector3(side*.89,-.82,-.53)
    Cradle.solve(who,side,wrist,palm,hinge,k)
    if who.index.has("IndexL"):
        who.fingers(side,"L" if side>0. else "R",.276+.641*k,.025)
func contact(who,side):
    var clock=who.clock
    var motion=sin(who.phase*TAU*2.-1.239)*.018*smoothstep(.031,2.,who.gait_speed)
    var height=1.136+.012*cos(clock*1.761)+motion
    var forward=.211+sin(clock*2.7)*.008
    return who.to_global(Vector3(.325*side,height,forward))
func present(shade_node,v,at,side,unit,k,lean):
    if k<.005:
        shade_node.hide()
        return
    var clock=v.clock
    var width=maxf(.001,smoothstep(.121,.82,k))
    var length=maxf(.013,smoothstep(.0,.647,k))
    var tilt=.039*cos(1.779*clock)+.012*sin(clock*3.09)
    var slope=.018*sin(clock*1.62)-.097*(1.-k)
    var dir=Basis(Vector3.UP,v.rotation.y)*Basis(Vector3.RIGHT,slope+lean)*Basis(Vector3.BACK,tilt-.041*side)
    var basis=dir*Basis(Vector3.UP,.18*cos(clock*1.17)+1.171*(1.-k))
    var scale=Vector3(width,length,width)*unit
    shade_node.transform=Transform3D(basis.scaled_local(scale),at-dir.y*(.083*scale.y))
    shade_node.show()
func cast(dt):
    if not enabled or wet==null: return
    if rain<.007:
        if unrolled:
            conceal()
            unrolled=false
        return
    if g.supper.active():
        # The station roof and the carriage awning are above the riders.
        # Keep the rain past the eaves. A passenger needs both hands for
        # a ticket, even during a swap or while approaching the open gate.
        if unrolled:
            conceal()
            unrolled=false
        var car=g.supper.car
        wet.roof("first",car.windmill(Vector3(-.58,3.29,1.511)),3.692)
        wet.roof("second",car.world(Vector3(.0,2.914,.0)),2.986)
        return
    unrolled=true
    var hand=contact(man,1.)
    var other=contact(lan,-1.)
    var d=man.to_local(lan.position)
    var both=(together() or linger>.0) and canopy("man",man)>.0 and g.mode!="chat"
    # Test overlap in the moving shoulder frame rather than on the map.
    # A yaw turn can separate hands without changing the distance at all.
    var level=absf(hand.y+.192-other.y)
    var close=Vector2(hand.x-other.x,hand.z-other.z).length()
    var aligned=lan.basis.z.normalized().dot(man.basis.z)
    var eligible=both and level<.263 and close<.387 and aligned>.547 and d.x>.412 and d.x<1.031
    var common=hand.lerp(other-Vector3.UP*.193,.5)
    if eligible:
        # The two palms can occupy only the intersection of two
        # reachable balls. Reserve a little slack for sway and tilt.
        var girl=palm_origin(man,1.)
        var adult=palm_origin(lan,-1.)-Vector3.UP*.193
        for k in 3:
            common=girl+(common-girl).limit_length(.381)
            common=adult+(common-adult).limit_length(.447)
        eligible=girl.distance_to(common)<.389 and common.distance_to(hand)<.29
    shared=move_toward(shared,1. if eligible else .0,dt*(5.111 if eligible else 11.81))
    var reach=smoothstep(.018,.83,shared)
    if close>.49 and shared>.0: reach=minf(reach,1.-smoothstep(.49,.83,close))
    var pair=other.lerp(common+Vector3.UP*.193,reach)
    var extra=1.-smoothstep(.78,1.69,man.position.distance_to(lan.position))
    var overlap=extra if offer() or together() or linger>.0 else .0
    if offer() and man.position.distance_to(lan.position)<1.81: overlap=1.
    if h.citrus and not "yellow" in canopies:
        canopies.yellow=kit.make("Zest",g.town)
    var active=canopies.yellow if h.citrus else canopies.blue if h.ocean else canopies.man
    for hue in ["man","blue","yellow"]:
        if hue in canopies and canopies[hue]!=active:canopies[hue].hide()
    for key in PALETTE:
        var v=g.crowd.where(key)
        var node=active if key=="man" else canopies[key]
        var side=-1. if key in ["lan","su"] else 1.
        var unit=v.scale.x
        var want=canopy(key,v)
        var pos=pair if key=="lan" else contact(v,side)
        var lean=-.023
        if key=="lan":
            unit*=1.+.116*reach
            if overlap>.0:
                unit*=1.+.034*overlap
                lean+=.023*overlap
        elif key=="man":
            want*=1.-smoothstep(.0,.89,maxf(shared,overlap))
            if h.glide>.01 or h.skyhook.arm>.001 or man.desired_load: size[key]=.0
        elif man.position.distance_squared_to(v.position)<2.24:
            # Let a neighbour tilt out of the path of the player's canopy.
            lean=-.227
            unit*=.923
        want*=smoothstep(.082,.399,rain)
        size[key]=move_toward(size[key],want,dt*(4.39 if want>.41 else 6.157))
        var k=size[key]
        present(node,v,pos,side,unit,k,lean)
        if key=="man" and reach>.001 and h.skyhook.arm<.001:
            var shaft=canopies.lan.to_global(Vector3(.0,.083-.193/maxf(.532,canopies.lan.scale.y),.0))
            grip(man,1.,hand.lerp(shaft,reach),maxf(k,reach))
        elif k>.0 and (key in ["man","lan"] or g.crowd.people[key].simulate==.0):
            grip(v,side,pos,smoothstep(.0,.81,k))
    var in_flight=h.umbrella.visible and h.skyhook.spread>.706
    wet.cover("first",h.umbrella if in_flight else active)
    wet.cover("second",canopies.lan)
# A passer-by may be to one side of the rider and yet carry the outer
# rim of a 1.8 m umbrella right across the camera. Use the actual tilted
# canopy, including the off-centre grip. The child's own umbrella and the
# one shared with her mother always stay in the composition.
static func covers_lens(umbrella,eye,aim):
    var tr=umbrella.global_transform
    var r=tr.basis.x.length()*.917
    if r<.078:return false
    var up=tr.basis.y.normalized()
    var center=tr*(Vector3.UP*.789)
    var ray=aim-eye
    var offset=center-eye
    var reach=ray.length()
    if reach<.05 or offset.dot(ray)>(reach-.36)*reach:return false
    # Distances in the plane of the ribs differ from the vertical drop.
    # Trace from a little behind the near plane to above the girl's chin.
    var k=(r+.173)/(.247*tr.basis.y.length()+.137)
    var a=ray+up*ray.dot(up)*(k-1.)
    var c=offset+up*offset.dot(up)*(k-1.)
    var u=clampf(c.dot(a)/maxf(a.length_squared(),.0001),-.031,.953)
    return (a*u-c).length_squared()<(r+.173)*(r+.173)
func draw(dt):
    if not enabled or wet==null: return
    for name in PALETTE:
        if name=="man" or size[name]<.01: continue
        var v=g.crowd.where(name)
        if not v.get_child(0).visible:
            canopies[name].hide()
        elif g.lens.style=="follow" and (name!="lan" or not p.strolling or g.mode=="cycle"):
            var aim=man.position+Vector3.UP*(1.51 if g.mode=="cycle" else 1.246)
            if covers_lens(canopies[name],g.lens.cam.global_position,aim):
                canopies[name].hide()
                v.get_child(0).hide()
                v.item_spot.hide()
    if wet.update(dt,time,together()) and together() and not first_jump:
        first_jump=true
        lan.pose("laugh",1.71)
        g.visits.line("lan","哎呀！我的袜子也湿啦。",2.81)
func daisy():
    # The one unfinished flower sits in panel 2, 62.8% of the way
    # down a rib. Keep the camera on the canvas as the handle sways.
    var u=canopies.lan
    var angle=TAU*2.5/12.
    var spoke=Vector3(cos(angle),.0,-sin(angle))
    var centre=u.to_global(spoke*.548+Vector3.UP*.914)
    var pose=u.to_global(spoke*.837+Vector3.UP*1.551)
    return [pose,centre]
func face_of_mobiles():
    return mobile[0].global_position.lerp(mobile[1].global_position,.49)-Vector3.UP*.308
func sing():
    man.pose("wave",1.31)
    man.target=face_of_mobiles()
    h.focus=man.target
    g.film.stage_shot(man.target+Vector3(-.286,-.357,1.633),man.target,43.,.0)
    tap=4.91
    g.sound.play("flap",-5.,1.23,.17)
    g.sound.play("tinkle",-3.6,1.032,.36)
    g.sound.play("chime",-8.,1.22,1.241)
func flutter(t):
    var angle=.0 if g.prefs.reduced else smoothstep(.0,3.67,t)
    var target=face_of_mobiles()
    g.lens.track(target+Vector3(-.284+angle*.567,-.281+.213*angle,1.61-.493*angle),target,42.)
func show_wish():
    var thoughts=["一只盼太阳，一只盼着再下一场雨。","起风的时候，连两只小布燕也在跳舞。","明天也带上伞吧。"]
    g.tell(thoughts[notes%thoughts.size()],2.826)
    notes+=1
