extends RefCounted
## Two place settings, warm tea and the last pastry in the shop.
## All blocking is relative to the tabletop, wherever the player sets it.
const Chart=preload("res://actors/chart.gd")
const Arm=preload("res://actors/cradle.gd")
const SURFACE=.77947
const REST=Vector3(.237,SURFACE+.0164,-.151)
const CENTRE=Vector3(.0,SURFACE+.0163,-.019)
const SPOUT=Vector3(.189,.1395,0.)
const POT_HANDLE=Vector3(-.1341,.0823,.0)
const CUP_HANDLE=Vector3(.0822,.0551,.0)
const HONEY=Color("c5641d")
const PEARL=Color("fff2be")
var a
var g
var kit
var root
var table
var jug
var ship
var plate
var china=[]
var tea=[]
var brims=[]
var cups=[]
var pieces=[]
var pudding=[]
var heights=[.0,.0]
var stream
var line
var shot=false
var t=.0
var phase=0
var lift=.0
var fill=.0
var flow=.0
var hold=.0
var sip=.0
var bite=.0
var clink=.0
var follow=.0
var apart=.0
var dish=""
var distance_to_grip=[.0,.0]
var by_hand=[.0,.0,.0,.0]
func prepare(event,node,kind):
    a=event
    g=a.g
    table=node
    kit=g.town.kit
    dish=kind
    root=Node3D.new()
    root.name="TeaForTwo"
    table.add_child(root)
    plate=kit.make("Willowplate",root,CENTRE-Vector3.UP*.0163)
    jug=kit.make("Apricottea",root)
    if g.book.day==1 and g.book.paper_ship:
        kit.make("Lagoon",root,Vector3.UP*SURFACE)
        ship=Chart.finished(root,g.book.paper_ship-1,.14)
    for i in 2:
        var right=i==1
        var cup=kit.make("Seabird" if right else "Bramble",root)
        cups.append(cup)
        china.append(kit.make("Nestplate",root,rest(i)-Vector3.UP*.0164))
        var water=CylinderMesh.new()
        water.top_radius=.0441
        water.bottom_radius=.0441
        water.radial_segments=32
        water.rings=1
        water.height=.003
        tea.append(glaze(cup,water,"b55316"))
        var rim=TorusMesh.new()
        rim.inner_radius=.0397
        rim.outer_radius=.0416
        rim.rings=24
        rim.ring_segments=6
        brims.append(glaze(cup,rim,"fbac43"))
        var name=kind+("B" if right else "A")
        var half=kit.make("Serving"+name,root)
        if g.book.sold:
            preload("res://actors/trimmings.gd").mount(g.book,kit,half,g.book.sold[-1],null,i)
        pudding.append(kit.make("Filling"+name,half))
        pieces.append(half)
        var v=a.family[i]
        v.global_position=root.to_global(Vector3(.662 if right else -.641,-.052 if right else .011,-.0636))
        v.global_basis=root.global_basis*Basis(Vector3.UP,-1.343 if right else 1.341)*Basis.from_scale(Vector3.ONE*(g.crowd.SIZE.lan if right else 1.))
    stream=MeshInstance3D.new()
    line=ImmediateMesh.new()
    root.add_child(stream)
    stream.mesh=line
    var warm=StandardMaterial3D.new()
    warm.cull_mode=BaseMaterial3D.CULL_DISABLED
    warm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    warm.vertex_color_use_as_albedo=true
    stream.material_override=warm
    stream.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func glaze(cup,model,c):
    var x=MeshInstance3D.new()
    cup.add_child(x)
    x.mesh=model
    x.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat=StandardMaterial3D.new()
    mat.albedo_color=Color(c)
    mat.roughness=.149
    mat.emission_enabled=true
    mat.emission=Color(c)
    mat.emission_energy_multiplier=.4
    x.material_override=mat
    return x
func clear():
    root.free()
    a=null
    g=null
    kit=null
    table=null
func rest(i):
    return REST*Vector3(i*2-1,1.,1.)
func jug_start(i):
    return Vector3(.147*(i*2-1),SURFACE,.208)
func focus(k):
    if k==0:return jug.to_global(Vector3.UP*.081)
    if k==3:return plate.to_global(Vector3.UP*.053)
    return cups[0].to_global(Vector3.UP*.054)
func goal(k):
    if k==1:return jug.to_global(SPOUT)
    if k==3:return root.to_global(CENTRE+Vector3(.204,.064,.0))
    return cups[1].to_global(Vector3.UP*.061)
func ramp(x,y):
    return smoothstep(x,y,t)
func interval(x,y,z,w):
    return ramp(x,y)*(1.-ramp(z,w))
func sail():
    # A quick acceleration, a slower coast along the hem of the cloth.
    # The kettle has a clear path across the back of the boat.
    var s=.0
    var twitch=.0
    var speed=.0
    for i in 2:
        var d=1.-2.*i
        var u=clampf((a.wind_time-a.departure(i)-.032)/1.193,.0,1.)
        var slide=u*u*(6.-u*(8.-3.*u))
        s+=d*slide
        speed+=d*12.*u*(1.-u)*(1.-u)
        twitch+=d*sin(TAU*u*2.371)*sin(PI*u)
    var side=2.*s-1.
    ship.position=Vector3(.101*side,SURFACE+.00234+.0007*absf(twitch),.351-.037*(1.-side*side))
    ship.rotation=Vector3(.053*twitch,-side*.158+.051*speed,.037*twitch)

func step(dt):
    phase=a.task
    t=a.t
    lift=.0
    fill=.0
    flow=.0
    sip=.0
    bite=.0
    clink=.0
    apart=.0
    follow=.0
    hold=.0
    if phase<=1:
        lift=interval(.289,.907,3.224,3.847)
        hold=interval(.0,.346,3.844,4.068)
        fill=clampf((t-1.08)/1.753,.0,1.)
        flow=interval(1.017,1.213,2.803,3.038)*smoothstep(.24,.96,a.inclination)
    elif phase==2:
        clink=interval(.591,1.234,1.432,2.051)
        hold=interval(.0,.388,4.239,4.633)
        lift=interval(.382,.84,3.814,4.276)
        sip=interval(1.78,2.376,3.472,3.996)
        follow=interval(2.46,3.15,3.323,3.735)
    elif phase==3:
        hold=interval(.03,.87,3.117,3.921)
        apart=ramp(1.073,1.676)
        lift=interval(1.135,1.92,3.678,4.282)
        bite=interval(1.76,2.427,3.098,3.73)
    else:
        hold=interval(.0,.371,3.497,3.871)
        lift=interval(.317,.94,2.623,3.49)
        sip=interval(.734,1.26,2.499,3.059)
        follow=interval(1.4,2.013,2.415,2.738)
    if ship:sail()
    for i in 2:body(i,dt)
    put_pot()
    for i in 2:
        put_cup(i)
        put_pastry(i)
        arms(i)
    pour()
    frame(dt)
func body(i,dt):
    var v=a.family[i]
    var smile=.0
    var weight=.0
    var interest=Vector3(.617 if i==0 else -.622,1.371 if i==0 else 1.153,-.036)
    var look=Vector3(.0,.871,.0)
    var lean=0.
    if phase<2:
        lean=.202*hold+.019*lift if i==phase else .417*hold
        if phase==0 and i==1:lean=maxf(lean,.39*interval(3.641,4.076,4.522,4.863))
        weight=hold
        look=Vector3(.06 if phase==0 else -.06,1.011,.112)
        if i!=phase:smile=interval(3.093,3.61,3.83,4.29)
    elif phase==2:
        weight=hold*(1.-sip*.821)
        look=Vector3(.0,1.071,.0)
        lean=clink*.274+.079*lift+.074*sip
        smile=maxf(interval(1.043,1.51,1.741,2.133),interval(2.441,2.7,3.514,3.927))
    elif phase==3:
        lean=.397*hold-.22*bite
        if i==0:lean+=.041*hold
        weight=hold*(1.-bite*.576)
        smile=interval(2.36+i*.129,2.737+i*.129,3.682,4.19)
        look=Vector3(.0,.823,-.088)
    else:
        lean=.156*lift
        smile=interval(1.244,1.638,2.545,3.025)
        if not a.running and not a.later:
            if i==0:smile=smoothstep(9.326,10.043,a.age)*(1.-smoothstep(11.417,11.811,a.age))
            else:smile=smoothstep(7.959,8.392,a.age)*(1.-smoothstep(9.471,10.012,a.age))
        weight=hold*(1.-sip)
    v.blow=.0
    if ship and not a.running:
        var visit=a.wind_time
        if visit>=.0:
            var breath=visit-a.departure(i)
            var bent=smoothstep(-.763,-.061,breath)*(1.-smoothstep(.436,1.237,breath))
            v.blow=smoothstep(-.143,.052,breath)*(1.-smoothstep(.37,.729,breath))
            var see=smoothstep(.0,.556,visit)*(1.-smoothstep(1.273,2.092,visit-a.departure(1)))
            smile=.831*smoothstep(.432,.717,breath)*(1.-smoothstep(1.382,2.593,breath))
            weight=maxf(bent,see)
            lean=.375*bent+.077*see
            look=ship.position+Vector3.UP*.039
        elif phase==0 and not a.later and not a.trips:
            weight=smoothstep(.134,.84,a.age)*(1.-smoothstep(1.831,2.749,a.age))
            look=ship.position
            smile=.712*smoothstep(.82,1.427,a.age)*(1.-smoothstep(3.281,4.3,a.age))
    v.target=root.to_global(interest.lerp(look,weight))
    v.smile_override=smile
    v.talk=a.speaker==i
    v.tea_lean=lean
    v.tea_reach=lean*(.19 if i==0 else .137)
    v.hat_angle=-.128*weight if i==0 else -.041*weight
    v.tick(dt,.0)
func put_pot():
    var i=mini(phase,1)
    var d=2*i-1
    var twist=.0
    var transfer=interval(3.449,4.747,8.,9.) if i==0 else .0
    if phase<2:
        var tilt=interval(.714,1.217,2.822,3.391)*(.329+.671*a.inclination)
        twist=tilt*(.819+sin(t*6.)*.012)+.056*lift
    var base=jug_start(i).lerp(jug_start(1),transfer)
    var end=Vector3(d*.254,.991+.006*cos(3.74*t),.138)
    if phase==0 or phase==1:base=base.lerp(end,lift)
    base.y+=.086*sin(transfer*PI)
    base.z+=.042*sin(transfer*PI)
    jug.position=base
    jug.basis=Basis(Vector3.UP,PI*(i+transfer))*Basis(Vector3.BACK,-twist)
func lip(i):
    var v=a.family[i]
    return root.to_local(v.to_global(v.bone("Lip").origin))
func put_cup(i):
    var d=i*2-1
    var p=rest(i)
    var rotation=Basis(Vector3.UP,PI if i==0 else .0)
    var level=1.
    if phase<=1:level=fill if i!=phase else (.0 if i==0 else 1.)
    if phase<2 and phase!=i:
        p=p.lerp(Vector3(d*.141,.814,.138),lift)
        p.y+=sin(lift*PI)*.042
    if phase>=2 and phase!=3:
        var tilt=follow*.494
        rotation=Basis(Vector3.BACK,-d*tilt)*rotation
        var drink=lip(i)+Vector3(-d*.016,-.008,.009)-rotation*Vector3(.053,.074,.0)
        var song=Vector3(d*.265,.976+i*.024,.016)
        p=p.lerp(song,lift)
        p=p.lerp(Vector3(d*.055-.032,1.039,.011),clink)
        p=p.lerp(drink,sip)
        level-=ramp(2.46,3.15)*.319
    if phase>=3:level=.681
    if phase==4:level-=follow*.225
    var cup=cups[i]
    cup.position=p
    cup.basis=rotation
    var wave=.00231*flow if phase!=i else .0
    var height=.016+.048*level+wave*sin(a.time*27.7)
    var wide=.031+.017*level+wave*cos(a.time*24.88)
    var at=Vector3.UP*height
    tea[i].visible=level>.014
    brims[i].visible=level>.034
    tea[i].position=at
    brims[i].position=at+Vector3.UP*.0009
    tea[i].basis=rotation.inverse()*Basis.from_scale(Vector3(wide/.0441,1.,wide/.0441))
    brims[i].basis=rotation.inverse()*Basis.from_scale(Vector3(wide/.0437,1.,wide/.0437))
    heights[i]=height
func put_pastry(i):
    var obj=pieces[i]
    obj.visible=phase<4 and (phase<3 or t<2.981+.133*i)
    if not obj.visible:return
    var d=i*2-1
    var separate=apart if phase==3 else .0
    var p=CENTRE+Vector3(.003*d*separate,.0,.0)
    var b=Basis.IDENTITY
    var k=1.
    if phase==3:
        var path=Vector3(d*.241,.977,.0)
        var pick=interval(1.169,1.86,3.89,4.14)
        p=p.lerp(path,pick)
        var nibble=interval(1.66+.116*i,2.364+.116*i,3.239,3.841)
        var end=lip(i)+Vector3(-d*.104,-.038,.017)
        p=p.lerp(end,nibble)
        b=Basis(Vector3.UP,d*.691*separate)*Basis(Vector3.BACK,d*.211*pick)
        k=1.-smoothstep(2.403+.133*i,2.993+.133*i,t)*.981
        p=p.lerp(lip(i)+Vector3(-d*.015,-.016,.0),1.-k)
    obj.transform=Transform3D(b.scaled(Vector3.ONE*k),p)
    pudding[i].visible=separate>.004
func hand(i,side,spot,palm,amount,grip,fold=.0):
    if amount<=.001:return
    var v=a.family[i]
    var pad=Vector3(-.021*side,-.053,.011)
    var hinge=Vector3(side*(.74+fold),-.873,-.433)
    Arm.grasp(v,side,v.to_local(spot),pad,palm,hinge,amount,.704)
    var suffix="L" if side>0. else "R"
    v.fingers(side,suffix,.211+amount*grip,.042)
    var err=v.to_global(v.bone("Hand"+suffix)*pad).distance_to(spot)
    if amount>.999:
        distance_to_grip[i]=maxf(distance_to_grip[i],err)
        by_hand[2*i+(0 if side==i*2-1 else 1)]=err
func arms(i):
    distance_to_grip[i]=.0
    by_hand[2*i]=.0
    by_hand[2*i+1]=.0
    var d=i*2-1
    var pourer=phase<=1 and phase==i
    var driver=d
    var handle=Basis(Vector3.RIGHT,-1.642)*Basis(Vector3.FORWARD,.071*d)
    var other=Basis(Vector3.RIGHT,-1.15)*Basis(Vector3.FORWARD,.191*d)
    if pourer or (phase==0 and i==1 and t>=3.719):
        var reach=hold
        var aid=hold
        if phase==0:
            if i==0:
                reach=interval(.0,.33,3.638,4.011)
                aid=interval(.0,.411,3.171,3.719)
            else:
                reach=interval(3.711,4.187,4.627,4.893)
                aid=.0
        var tilt=Basis(Vector3.RIGHT,-.514*lift)
        hand(i,driver,jug.to_global(POT_HANDLE),tilt*handle,reach,.67,.062)
        # A second hand under the earthen base supports its weight.
        var bottom=jug.to_global(Vector3(-.047,.024,.046*d))
        hand(i,-driver,bottom,Arm.RIGHT if d>0 else Arm.LEFT,aid*lift,.222,.263)
        if i==0 or phase==1 or t>4.071:return
    if phase==3:
        var p=pieces[i].transform
        var nibble=p.origin+p.basis*Vector3(d*.079,.024,.061)
        var end=lip(i)+Vector3(-d*.063,-.049,.014)
        var fade=ramp(2.125,2.611)
        var piece=root.to_global(nibble.lerp(end,fade))
        var under=Arm.LEFT if d>0 else Arm.RIGHT
        hand(i,driver,piece,under,hold,.269)
        var other_side=root.to_global((nibble+Vector3(.0,.0,-.094)).lerp(end+Vector3(.0,-.043,-.143),fade))
        hand(i,-driver,other_side,Arm.RIGHT if d>0 else Arm.LEFT,hold*(1.-ramp(1.669,2.031)),.26)
        return
    # A handle on the outside of each cup, facing the person holding it.
    var glass=cups[i]
    var basis_seed=Basis(Vector3.RIGHT,-1.101+follow*.361)
    var press=0. if phase<=1 and phase==i else hold
    var grip=glass.to_global(CUP_HANDLE+Vector3(.005,.002,-d*.008))
    hand(i,driver,grip,basis_seed,press,.762,.047)
    var support=glass.to_global(Vector3(.034,.019,d*.034))
    var below=(Arm.RIGHT if d>0 else Arm.LEFT)*Basis(Vector3.FORWARD,-d*.17)
    hand(i,-driver,support,below,press*lift,.232)
func frame(dt):
    var detail=.0
    if phase<=1:detail=interval(.196,.977,2.83,3.778)
    if phase==3:detail=interval(.14,.827,1.396,2.109)
    if g.prefs.reduced:detail=.0
    var turn=sin(a.time*.247)*.083 if not g.prefs.reduced else .0
    var eye=Vector3(.089,1.329,2.088)
    var aim=Vector3(.0,.927,.0)
    var fov=41.3
    if phase>=4 and not g.prefs.reduced:
        var widen=smoothstep(.032,5.391,a.time-21.)
        eye+=Vector3(.0,.098,.332)*widen
    if detail>.0:
        eye=eye.lerp(Vector3(.079 if phase==0 else -.067,1.611,1.091 if phase!=3 else .893),detail)
        aim=aim.lerp(Vector3(.0,.991 if phase!=3 else .879,.043),detail)
        fov-=detail*7.3
    if a.wind_time>=.0 and not g.prefs.reduced:
        var u=a.wind_time-a.departure(1)
        var close=smoothstep(.193,.876,u)*(1.-smoothstep(1.418,2.195,u))
        var side=smoothstep(.0,a.departure(0)*.826,a.wind_time)-2.*smoothstep(a.departure(0),a.departure(0)+1.38,a.wind_time)+smoothstep(.113,.746,u)
        aim.x=-.146*side
        eye.z-=.217*absf(side)
        aim=aim.lerp(ship.position+Vector3.UP*.032,close)
        eye=eye.lerp(Vector3(.18,1.22,1.093),close)
        fov-=13.7*close
    var ray=(eye-aim).rotated(Vector3.RIGHT,-a.orbit.y).rotated(Vector3.UP,a.orbit.x+turn)
    ray*=1.+a.closeness
    var at=root.to_global(aim)
    var from=root.to_global(aim+ray)
    if not shot:
        shot=true
        g.lens.staging(from,at,fov,.0)
    else:
        g.lens.track(from,at,fov)
func pour():
    stream.visible=flow>.009
    if not stream.visible:return
    line.clear_surfaces()
    var start=jug.transform*SPOUT
    var landing=cups[1-phase].position+Vector3.UP*heights[1-phase]
    var points=[]
    var sizes=[]
    var taper=sqrt(flow)
    var f=lerpf(.0,1.,smoothstep(1.013,1.211,t))
    var initial=smoothstep(2.797,3.083,t)
    for k in 14:
        var u=lerpf(initial,f,k/13.)
        var p=start.lerp(landing,u)
        p.y+=u*(1.-u)*(start.y-landing.y)*.663
        p.z+=.00288*sin(11.53*u-a.time*24.71)*u
        points.append(p)
        var r=lerpf(.00851,.00538,u)+.001353*sin(u*16.41-a.time*31.73)*u
        sizes.append(taper*r)
    for k in 13:
        var u=(points[k+1]-points[k]).normalized()
        var n=Vector3.BACK.slide(u).normalized()
        var p=u.cross(n)
        line.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
        for side in 10:
            var angle=side*TAU/9.
            var off=cos(angle)*n+sin(angle)*p
            var light=clampf(.43+.27*off.y+.149*off.x+.5*pow(maxf(.0,cos(angle-.62)),13.),.0,1.)
            for j in [k,k+1]:
                line.surface_set_color(HONEY.lerp(PEARL,light).srgb_to_linear())
                line.surface_add_vertex(points[j]+off*sizes[j])
        line.surface_end()
func mist():
    for i in 2:
        if tea[i].visible and sip<.73 and not g.prefs.reduced:
            g.life.steam(tea[i].global_position,a.time*.651+i*.312,6,.169,Color("ffe2c6"))
    if flow>.51:
        var p=tea[1-phase].global_position
        for j in 5:
            var u=fposmod(a.time*4.82+j*.342,1.)
            g.life.mote(p+Vector3(cos(j*3.83)*u*.034,.027*sin(u*PI),sin(j*3.83)*u*.034),.0069,PEARL,flow*.806)
