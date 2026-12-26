extends RefCounted
## Work directly at the pin. Only choosing a recipe commits an ingredient.
## The shot can be left on any frame, including during the final hand-off.
const FORMS=preload("res://assets/props/shortcrust.glb")
const SKIN=preload("res://shaders/shortcrust.gdshader")
const Pin=preload("res://systems/rolling.gd")
const Arm=preload("res://actors/cradle.gd")
const Baker=preload("res://actors/confectioner.gd")
const WORK=Pin.MAT
const RADIUS=.0349
const STROKE=.105
const BAKE_TIME=1.847
const LIFT=.526
const RELEASE=.281
const LEAD=.495
const FINISH=LEAD+BAKE_TIME+LIFT
const BEAT=.524
const EDGE=Vector3(.0,.9261,-.562)
var flowers=preload("res://systems/pressflowers.gd").new()
var lace=preload("res://actors/lace.gd").new()
var prior=.0
var active=false
var state=""
var id=-1
var touched=.0
var swept=false
var previous=.0
var elapsed=.0
var local_time=.0
var auto=false
var waiting=-1
var want=-1.
var along=-1.
var motion=.0
var effort=.0
var muted=.0
var direction=.0
var lanes=[]
var progress=.0
var pin_origin:Vector3
var start:Vector3
var objects=[]
var dough:Node3D
var pastry:Node3D
var stock:Node3D
var target:Node3D
var plate_center:Vector3
var plate_yaw=.0
var ideal=[Vector3.ZERO,Vector3.ZERO]
var coats=[]
var motes=[]
var pulses=[]
var fruits=[]
var kind=0
var skin_ratio=.0
var delivered=false
var skip=false
var first=false
var powder_age=3.
var gust:Node3D
var storm=ShaderMaterial.new()
var flour_at=Vector3.ZERO
var retreat=.0
var maple=ShaderMaterial.new()
func setup(kit,bench):
    kit.read(FORMS)
    storm.shader=SKIN
    storm.set_shader_parameter("method",3)
    storm.set_shader_parameter("slide",-1.)
    var block=kit.make("Rollboard",bench,Vector3(.0,.894,-.371))
    maple.shader=preload("res://shaders/maple.gdshader")
    for part in block.get_children():
        if part is MeshInstance3D:part.material_override=maple
    for i in 6:
        var s=ShaderMaterial.new()
        s.shader=SKIN
        s.set_shader_parameter("method",mini(3,i))
        coats.append(s)
func move_pan(k,dt):
    # Draw the tray out of the path of the pastry, then push it
    # back as the finished pastry lands.
    var amount=1. if active else .0
    if state=="assemble":
        amount*=1.-smoothstep(LEAD+BAKE_TIME-.331,FINISH-.163,local_time)
    retreat=move_toward(retreat,amount,dt*2.74)
    if k.shop.phase==0 and k.pan:
        k.pan.global_position=k.table_target+Vector3.BACK*(.192*smoothstep(.0,1.,retreat))
    if not active:
        maple.set_shader_parameter("under_roll",k.rolling.pin.global_position)
        maple.set_shader_parameter("beneath",k.rolling.dough.global_position if is_instance_valid(k.rolling.dough) else Vector3.ZERO)
func spawn(k,key,index,where=WORK):
    var item=k.kit.make(key,k.table_spot,where)
    if index>=0:
        for part in item.get_children():
            if part is MeshInstance3D:
                part.material_override=coats[index]
                part.extra_cull_margin=.742
    objects.append(item)
    return item
func face(g,dt):
    var h=g.hero.body
    var dab=.0 if g.book.flour_dab==0 else .606 if g.book.flour_dab==2 else 1.
    powder_age+=dt
    if active and is_instance_valid(gust) and gust.visible:
        var u=clampf(powder_age/.448,.0,1.)
        var at=h.to_global(h.bone("Head")*Vector3(.007,.09,.143))
        gust.global_position=flour_at.lerp(at,1.-pow(1.-u,1.47))
        gust.scale=Vector3.ONE*(.662+.295*sin(PI*u))
        storm.set_shader_parameter("stage",u*.838)
        dab*=smoothstep(.523,.831,u)
        if cue(powder_age-dt,powder_age,.317):
            h.eye_delay=.016
        if u>=1.:gust.hide()
    if active and first:
        h.smile_override=smoothstep(.421,.737,powder_age)*(1.-smoothstep(1.458,1.817,powder_age))*.923
    if h.portrait:h.portrait.set_shader_parameter("flour_dab",dab)
func clear_touch():
    flowers.clear()
    lace.clear()
    id=-1
    touched=.0
    swept=false
func enter(g):
    var k=g.galley
    if g.mode!="prep" or active or g.craft.pointer>=0 or k.shaping>.0 or not g.book.room(1): return false
    k.finish_shaping()
    stock=k.ingredients[g.book.dough()-1]
    var point=g.craft.blank.global_position if g.craft.placed else stock.global_position
    g.craft.discard()
    stock.hide()
    start=k.table_spot.to_local(point)
    active=true
    state="press"
    lace.clean()
    first=g.book.flour_dab==0
    skip=false
    auto=false
    delivered=false
    waiting=-1
    elapsed=.0
    local_time=.0
    progress=.0
    motion=.0
    effort=.0
    muted=.0
    direction=.0
    skin_ratio=.0
    want=-.81
    along=want
    lanes.clear()
    lanes.resize(7)
    lanes.fill(.0)
    dough=spawn(k,"Dough",0,start)
    for i in 3:
        var cloud=spawn(k,"PinDust",3+i)
        cloud.hide()
        motes.append(cloud)
        pulses.append(2.)
    coats[0].set_shader_parameter("stage",.0)
    coats[0].set_shader_parameter("force",.0)
    coats[0].set_shader_parameter("slide",.0)
    pin_origin=k.rolling.pin.position
    k.rolling.factor=1.
    g.hero.focus=k.table_spot.to_global(WORK+Vector3(.0,.105,.069))
    g.craft.last_time=.0
    g.toast_time=.0
    var p=WORK+Vector3(.528,.513,.742)
    var at=WORK+Vector3(-.016,.128,-.044)
    g.lens.staging(k.table_spot.to_global(p),k.table_spot.to_global(at),38.4,.0 if g.prefs.reduced else .583)
    g.sound.play("pat",-5.,.963)
    return true
func leave(g,restore=true):
    if not active: return
    var k=g.galley
    var decorated=state==flowers.CODE
    if decorated:flowers.close(g)
    if is_instance_valid(stock): stock.show()
    if is_instance_valid(target):
        target.position=plate_center
        target.rotation=Vector3(.0,plate_yaw,.0)
        target.show()
        target.scale=Vector3(.89,.69,.89)
    lace.wipe(self)
    lace.clean()
    for s in coats:
        s.set_shader_parameter("drawing",Vector2(-1.,-1.))
        s.set_shader_parameter("fruit_a",Vector3.ZERO)
        s.set_shader_parameter("fruit_b",Vector3.ZERO)
        s.set_shader_parameter("thumb_a",Vector3.ZERO)
        s.set_shader_parameter("thumb_b",Vector3.ZERO)
    for item in objects:
        if is_instance_valid(item): item.free()
    clear_touch()
    state=""
    active=false
    maple.set_shader_parameter("fingers_a",Vector3.ZERO)
    maple.set_shader_parameter("fingers_b",Vector3.ZERO)
    objects.clear()
    motes.clear()
    pulses.clear()
    fruits.clear()
    pastry=null
    dough=null
    stock=null
    target=null
    gust=null
    g.hero.body.smile_override=.0
    var j=k.rolling
    j.force=.0
    if not restore:
        j.pin.position=Pin.REST
        j.pin.rotation=Vector3.ZERO
    j.look_time=.513
    j.spirit=g.hero.body.at_pin
    if restore:
        k.prep_camera(g.lens,.0 if g.prefs.reduced else .411)
        if decorated:
            if g.book.flower_at(flowers.slot):g.craft.label("面花捏好啦")
        elif delivered: g.craft.label("刚擀好的"+g.book.GOODS[kind]+"   ·   进烤盘啦")
        else: g.sound.play("pat",-6.,.831)
func press(g,i,p):
    if id!=-1 or not active: return
    id=i
    if state==flowers.CODE:
        flowers.down(g,p)
        return
    if state!="press":
        lace.down(g,self,p)
        return
    previous=p.y
    touched=.0
    swept=false
func drag(g,i,p):
    if not active or i!=id:return
    if state==flowers.CODE:
        flowers.move(g,p)
        return
    if state!="press":
        lace.move(g,self,p)
        return
    var dy=p.y-previous
    if not swept and absf(dy)<6.: return
    swept=true
    previous=p.y
    var unit=maxf(243.,g.get_viewport().get_visible_rect().size.y)
    want=clampf(want+dy/(.111*unit),-1.,1.)
func release(g,p,cancelled=false):
    if active and state==flowers.CODE:flowers.drop(g,p,cancelled)
    if active and state=="pick":
        lace.drop(g,self,p,cancelled)
    clear_touch()

func hand_mode(g):
    if state=="pick":
        lace.toggle(g)
    elif state=="assemble" and not lace.rolled and local_time<lace.onset(self) and not lace.taking:
        lace.taking=true
        lace.manual=true
        g.sound.play("letter",-3.,1.167)

func advance(g=null):
    if state==flowers.CODE and g!=null:flowers.finish(g)
    elif state=="press":
        auto=true
    elif state=="pick" and g!=null and lace.chosen!=-1:
        choose(g,1)
    elif state=="assemble":
        if lace.taking and not lace.rolled and not lace.assist:
            lace.assist=true
        else:
            skip=true
func choose(g,k):
    if not active or state in ["assemble",flowers.CODE] or k not in [0,1]:return
    if not g.book.room(k):
        g.sound.play("thud",-6.,.943)
        g.tell("杏派得有两颗杏。这颗留给甜卷吧。")
        return
    if state=="press":
        waiting=k
        auto=true
    elif local_time<.408:
        waiting=k
    else:
        add(g,k)
func add(g,recipe):
    var k=g.galley
    var b=g.book
    if not b.add(recipe): return
    state="assemble"
    clear_touch()
    local_time=.0
    kind=recipe
    var points=lace.take(g,self)
    prior=.0
    k.refresh()
    move_pan(k,.0)
    stock=null
    target=k.slices[-1]
    plate_center=target.position
    plate_yaw=target.rotation.y
    target.hide()
    target.scale=Vector3(.89,.69,.89)
    delivered=true
    pastry=spawn(k,"Braiding" if kind==0 else "Spiral",kind+1)
    pastry.hide()
    coats[kind+1].set_shader_parameter("stage",.0)
    for j in range(2-kind):
        var point=points[j] if j<points.size() else k.ingredients[4+b.fruit()+j].position
        var apricot=spawn(k,"Apricotgold",-1,point)
        var rot=Vector3(.213,1.28-j*2.631,-.167)
        if j<lace.side_of.size():
            rot.y=1.28-lace.side_of[j]*2.631
        apricot.rotation=rot
        apricot.scale=Vector3.ONE*.717
        fruits.append([apricot,point,rot])
    g.sound.play("letter",-8.,1.16)
    g.save_game(false)
func dust(k,point,sign_,amplitude=1.):
    for j in pulses.size():
        if pulses[j]<BEAT:continue
        motes[j].position=point
        motes[j].scale=Vector3.ONE*amplitude
        coats[j+3].set_shader_parameter("slide",sign_)
        pulses[j]=.0
        motes[j].show()
        return
func shift(g,dt):
    var keys=g.hands
    var k=g.galley
    var travel=0
    if keys.key(KEY_W) or keys.key(KEY_UP): travel-=1
    if keys.key(KEY_S) or keys.key(KEY_DOWN): travel+=1
    if id!=-1: touched+=dt
    var hands=id!=-1 and not swept and touched>.267
    var held=keys.key(KEY_SPACE) or keys.pad_confirm or hands
    if auto or held:
        if motion==0.:motion=1. if along<=.0 else -1.
        if absf(along)>.956 and along*motion>.0: motion*=-1.
        want=motion
    elif travel: want=float(travel)
    else: motion=.0
    var past=along
    along=move_toward(along,want,dt*(4.36 if held or auto else 5.343))
    var speed=(along-past)/dt
    var distance=absf(along-past)
    if distance>.0001:
        # Integrate actual pin travel across seven narrow strips. Tiny
        # back-and-forth motions polish one strip, not the whole dough.
        var low=minf(past,along)
        var high=maxf(past,along)
        for j in 7:
            var edge=-1.+2.*j/7.
            var section=maxf(.0,minf(edge+2./7.,high)-maxf(edge,low))
            lanes[j]=minf(1.,lanes[j]+section*1.31)
        progress=clampf(lanes.reduce(func(a,b):return a+b,.0)/6.33,.0,1.)
        var change=signf(speed)
        if direction!=change and muted<=.0:
            muted=.226
            direction=change
            dust(k,WORK+Vector3(.0,.022,.092*past),change,.863)
            g.sound.play("brush1" if change>.0 else "brush2",3.7,.967+.239*progress)
    if progress>.327 and g.book.flour_dab==0:
        powder_age=.0
        g.book.flour_dab=1
        gust=spawn(k,"PinDust",-1)
        for item in gust.get_children():
            if item is MeshInstance3D:
                item.material_override=storm
                item.extra_cull_margin=.42
        flour_at=k.rolling.pin.global_position
        g.sound.play("powder",2.6,1.082)
    var sl=1.-exp(-dt*19.)
    effort=lerpf(effort,minf(1.,absf(speed)/4.),sl)
    skin_ratio=lerpf(skin_ratio,clampf(speed*.222,-1.,1.),sl)
    if progress>=1.:
        state="pick"
        local_time=.0
        pin_origin=k.rolling.pin.position
        clear_touch()
        g.sound.play("pat",-2.,1.243)
func step(g,dt):
    if state==flowers.CODE:
        flowers.tick(g,self,dt)
        return
    var k=g.galley
    var j=k.rolling
    var body=g.hero.body
    elapsed+=dt
    prior=local_time
    if state=="assemble":local_time=lace.run(g,self,dt,local_time+dt)
    else:local_time+=dt
    muted=maxf(.0,muted-dt)
    if skip:
        leave(g)
        return
    var roller=j.pin
    if elapsed-dt<.336 and elapsed>=.336:
        g.sound.play("thump",.26,.943)
        g.hands.controller.feel("flour")
    var focus=WORK
    var high=.003*cos(elapsed*1.83)
    if state=="press":
        var fly=smoothstep(.0,.388,elapsed)
        dough.position=start.lerp(WORK,fly)+Vector3.UP*(.087*sin(fly*PI))
        var arrive=smoothstep(.319,.533,elapsed)
        if elapsed>=.465: shift(g,dt)
        var y=lerpf(.062,.024,progress)+RADIUS
        var z=STROKE*along
        var weight=.688+.312*effort
        var m=WORK+Vector3(.006*sin(elapsed*3.71),y+.016*(1.-weight),z)
        var unroll=smoothstep(.0,.369,elapsed)
        m.y+=.083*sin(PI*unroll)
        roller.position=pin_origin.lerp(m,unroll)
        roller.rotation.x=(roller.position.z-Pin.REST.z)/RADIUS
        # Keep the compression visibly under the moving barrel.
        j.force=weight*arrive
        coats[0].set_shader_parameter("stage",progress)
        coats[0].set_shader_parameter("bands_a",Vector4(lanes[0],lanes[1],lanes[2],lanes[3]))
        coats[0].set_shader_parameter("bands_b",Vector4(lanes[3],lanes[4],lanes[5],lanes[6]))
        coats[0].set_shader_parameter("roller",Vector2(z,roller.position.y-WORK.y))
        coats[0].set_shader_parameter("force",j.force)
        coats[0].set_shader_parameter("slide",skin_ratio)
        body.at_pin=lerpf(body.at_pin,.16+.434*unroll+.273*along+.051*effort,1.-exp(-dt*14.))
        if state=="pick":pin_origin=roller.position
        focus.z+=z*.93
    elif state=="pick":
        var t=smoothstep(.0,.408,local_time)
        roller.position=pin_origin.lerp(EDGE,t)+Vector3.UP*(.115*sin(PI*t))
        roller.rotation.x=(pin_origin.z-Pin.REST.z)/RADIUS+.14*t
        j.force=1.-t
        coats[0].set_shader_parameter("force",1.-t)
        coats[0].set_shader_parameter("slide",skin_ratio*(1.-t))
        body.at_pin=lerpf(body.at_pin,.224,1.-exp(-dt*8.))
        lace.present(g,self,dt)
        var view=smoothstep(.038,.677,local_time)
        if not g.prefs.reduced:
            var pos=WORK+(Vector3(.513,.529,.688) if first else Vector3(.528,.513,.742)).lerp(lace.FACE,view)
            var aim=WORK+(Vector3(-.024,.206,-.062) if first else Vector3(-.016,.128,-.044)).lerp(lace.GAZE,view)
            g.lens.track(k.table_spot.to_global(pos),k.table_spot.to_global(aim),38.4-3.*view+(2.7*(1.-view) if first else .0))
        if waiting!=-1 and local_time>.408: add(g,waiting)
    if first and state=="press" and not g.prefs.reduced:
        var amount=smoothstep(.22,.872,powder_age)
        if g.book.flour_dab==0:amount=.0
        if amount>.0:
            var p=WORK+Vector3(.528,.513,.742).lerp(Vector3(.513,.529,.688),amount)
            var see=WORK+Vector3(-.016,.128,-.044).lerp(Vector3(-.024,.206,-.062),amount)
            g.lens.track(k.table_spot.to_global(p),k.table_spot.to_global(see),38.4+2.7*amount)
    if state=="assemble":
        roller.position=EDGE
        focus=compose(g,dt)
        if not active: return
    g.hero.focus=k.table_spot.to_global(focus+Vector3(.0,.119+high,.152))
    # Release the handles before going over the barrel. Blend the
    # motion at both shoulders, including the return from the tray.
    var clear=.0
    if state=="assemble":
        var offered=clampf((local_time-LEAD-BAKE_TIME)/LIFT,.0,1.)
        var change=smoothstep(.068,.579,local_time)*(1.-smoothstep(.442,1.,offered))
        clear=.071*sin(PI*change)
    j.forearm(body,1.,clear+.041*sin(PI*lace.lift[1]))
    j.forearm(body,-1.,clear+.041*sin(PI*lace.lift[0]))
    lace.carry(k,body,self,dt)
    if state=="assemble":
        for side in [-1.,1.]: fingerwork(k,body,side)
    var a=body.to_global(body.bone("HandL").origin)
    var b=body.to_global(body.bone("HandR").origin)
    var group=coats[kind+1] if state=="assemble" else coats[0]
    group.set_shader_parameter("thumb_a",a)
    group.set_shader_parameter("thumb_b",b)
    maple.set_shader_parameter("under_roll",roller.global_position)
    maple.set_shader_parameter("beneath",k.table_spot.to_global(focus))
    maple.set_shader_parameter("fingers_a",body.to_global(body.bone("HandL").origin))
    maple.set_shader_parameter("fingers_b",body.to_global(body.bone("HandR").origin))
    for i in motes.size():
        if not motes[i].visible: continue
        pulses[i]+=dt
        coats[3+i].set_shader_parameter("stage",pulses[i]/BEAT)
        if pulses[i]>=BEAT:motes[i].hide()
func cue(before,after,t):
    return before<t and t<=after
func transfer(aim,lift):
    # Both hands take the weight. Past the release point there is
    # only gravity. Derive the launch position from measured tray
    # coordinates, so there is no lateral discontinuity on landing.
    var base=WORK+Vector3.BACK*(.11638 if kind==1 else .0)
    var u=clampf(lift/RELEASE,.0,1.)
    var v=maxf(.0,(lift-RELEASE)/(1.-RELEASE))
    var air=LIFT*(1.-RELEASE)
    var delta=aim-base
    var offset=Vector3(delta.x*.144,.078,delta.z*(.094 if kind==1 else .153))
    if lift<RELEASE:return base+offset*pow(u,2.31)
    return (base+offset).lerp(aim,v)+Vector3.UP*(4.903*air*air*v*(1.-v))
func compose(g,dt):
    var k=g.galley
    var prev=prior
    var t=local_time
    var work=clampf((t-LEAD)/BAKE_TIME,.0,1.)
    var move=smoothstep(.0,.659,t)
    var lift=clampf((t-LEAD-BAKE_TIME)/LIFT,.0,1.)
    var aim=k.table_spot.to_local(k.table_target)+plate_center
    if t>=FINISH+.163:
        leave(g)
        return WORK
    # The fresh fruit lands as the outer edge is pinched up.
    for i in fruits.size():
        var piece=fruits[i][0]
        var u=clampf((t-.124-i*.12)/.693,.0,1.)
        var end=WORK+Vector3((i-.5)*.113 if kind==0 else .0,.029,.0)
        var distance=fruits[i][1].distance_to(end)
        var height=lerpf(.026,.131,smoothstep(.044,.294,distance))
        piece.position=fruits[i][1].lerp(end,smoothstep(.0,1.,u))+Vector3.UP*(sin(PI*u)*height)
        piece.rotation=fruits[i][2]+Vector3(-1.87,2.71-.319*i,.13+i*.58)*smoothstep(.0,1.,u)
        piece.scale=Vector3.ONE*maxf(.002,.717*(1.-smoothstep(.56,1.,u)))
        piece.visible=u<1.
        var occluder=piece.global_position if u<.818 else Vector3.ZERO
        var tag="fruit_a" if i==0 else "fruit_b"
        coats[0].set_shader_parameter(tag,occluder)
        coats[kind+1].set_shader_parameter(tag,occluder)
        if cue(prev,t,.637+i*.12):
            g.sound.play("pat",-6.,1.035+i*.187)
            dust(k,end,1.,.581)
    var n=coats[kind+1]
    pastry.visible=t>=LEAD
    n.set_shader_parameter("stage",work)
    n.set_shader_parameter("drawing",lace.cuts)
    var merge=smoothstep(.0,.183,work)
    dough.scale=Vector3.ONE*maxf(.01,1.-merge)
    dough.visible=merge<1.
    var loc=transfer(aim,lift)
    var edge=minf(1.,(t-FINISH+.007)/.161)
    var bounce=sin(PI*maxf(.0,edge))
    var thrown=smoothstep(RELEASE,1.,lift)
    var catch=lift>=.91 if kind==0 else lift>.786
    # There is only one pastry in the air. The hand-built spiral turns
    # onto its end under the same two palms that rolled it.
    if kind==1:
        var angle=smoothstep(.384,.936,work)
        var radius=.013+.030*angle
        var distance=8.31*angle*(.013+.015*angle)-.1163
        var center=Vector3(.0,.0106+radius,distance)
        var boot=smoothstep(.113,.756,lift)
        var size=Vector3(1.-.553*boot,1.+.631*boot,1.+.631*boot)
        var axis=Basis(Vector3.UP,boot*.527)*Basis(Vector3.BACK,boot*PI*.5)
        var axle=loc+Vector3.UP*lerpf(center.y,.041,boot)
        if lift<=.0: axle=WORK+center
        pastry.transform=Transform3D(axis.scaled_local(size),axle-axis*(center*size))
    else:
        var pop=sin(PI*lift)
        pastry.position=loc
        pastry.rotation=Vector3(-.129*pop,lerpf(-.19,plate_yaw,thrown),.088*pop)
        pastry.scale=Vector3(.894,.686,.894)
    if catch:
        pastry.hide()
        target.show()
        target.global_position=k.table_spot.to_global(loc)
        target.rotation.y=plate_yaw+.217*(1.-thrown)
        target.scale=Vector3(.89+.034*bounce,.69-.102*bounce,.89+.034*bounce)
    if not lace.taking and cue(prev,t,LEAD+BAKE_TIME*.687):
        g.sound.play("knead",-4.21,.862 if kind==1 else 1.181)
    if cue(prev,t,FINISH-.013):
        dust(k,aim+Vector3.UP*.017,1.,1.198)
        g.sound.play("plump",-2.26,1.037)
    var away=smoothstep(.0,.592,lift)
    var forward=smoothstep(.15,.38,work)
    var energy=.246+.11*move+.214*forward+.162*away
    if kind==1: energy+=.146*smoothstep(.692,.949,work)*(1.-away)
    g.hero.body.at_pin=lerpf(g.hero.body.at_pin,energy,1.-exp(-dt*11.))
    if not g.prefs.reduced:
        var cam=WORK+lace.FACE.lerp(lace.NEAR,move)
        var watch=WORK+lace.GAZE.lerp(lace.AIM,move)
        var show=smoothstep(.614,1.,work)
        if kind==1:
            watch.z+=.076*show
            cam.x+=.146*show
            cam.y-=.102*show
            cam.z-=.035*show
        var land=smoothstep(.892,1.212,work+.267*lift)
        cam=cam.lerp(aim+Vector3(.21,.473,.551),land)
        watch=watch.lerp(aim+Vector3(.0,.129,-.061),land)
        g.lens.track(k.table_spot.to_global(cam),k.table_spot.to_global(watch),35.4-4.9*move+land*5.)
    return loc
func fingerwork(k,body,side):
    var t=local_time
    var step=smoothstep(.068,.579,t)
    if step<.002:return
    var work=clampf((t-LEAD)/BAKE_TIME,.0,1.)
    var lift=clampf((t-LEAD-BAKE_TIME)/LIFT,.0,1.)
    var finger=WORK+Vector3(side*.142,.055,-.016)
    var tipped=.13
    var turn=.17
    if kind==1:
        var advance=smoothstep(.384,.936,work)
        var radius=.013+.03*advance
        var travel=8.31*advance*(.013+.015*advance)-.1163
        var lean=smoothstep(.144,.406,work)
        var nudge=Vector3(side*.046,.0209+radius*2.,travel-.016)
        finger=finger.lerp(WORK+nudge,lean)
        var tuck=1.-clampf((finger.z-WORK.z+.124)/.12,.0,1.)
        finger+=Vector3(.0,.016,.023)*tuck
        turn=.057
        tipped=.061
    else:
        var weave=maxf(.0,sin(clampf((work-.286)/.651,.0,1.)*PI))
        var cross=(work*2.96+side*.183)*TAU
        var touch=Vector3(side*(.082+.024*sin(cross)),.072+.013*cos(cross),-.012+.036*cos(cross+.433))
        finger=finger.lerp(WORK+touch,weave)
        tipped=.69*weave
        if lace.taking and work>.299:
            var to=lace.guide(side,work)
            var grip=smoothstep(.304,.425,work)*(1.-smoothstep(.861,1.,work))
            finger=finger.lerp(WORK+to,grip)
            tipped=lerpf(tipped,.25+.146*lace.sway,grip)
            turn+=grip*.09
    var offer=smoothstep(.84,1.,work)
    var aim=k.table_spot.to_local(k.table_target)+plate_center
    var rise=transfer(aim,minf(lift,RELEASE))
    var post=smoothstep(RELEASE,.756,lift)
    var width=.111 if kind==0 else .096
    var edge=rise+Vector3(side*(width+.086*post),(.033 if kind==0 else .054)+.087*post,.042*post)
    finger=finger.lerp(edge,offer)
    tipped=lerpf(tipped,1.236,offer)
    turn=lerpf(turn,-.057,offer)
    var palm=Basis(Vector3.RIGHT,turn)*Basis(Vector3.UP,-side*.038)*Basis(Vector3.BACK,-side*tipped)*(Arm.RIGHT if side>0. else Arm.LEFT)
    var pad=Vector3(-.018*side,-.063,.009)
    ideal[0 if side>0. else 1]=k.table_spot.to_global(finger)
    var spot=body.to_local(k.table_spot.to_global(finger))
    var weight=step*(1.-smoothstep(.442,1.,lift))
    Baker.fold(body,side,palm,pad,spot,weight)
    body.fingers(side,"L" if side>0. else "R",lerpf(.84,.203+.122*offer,weight),.027)

# The one-tap recipes use the same mesh in a shorter performance.
# A new touch or key settles it immediately, even mid-curl.
var form:Node3D
var filling:Node3D
var rapid=.0
var flavor=0
func quick(k,index,bun,started):
    rapid=-.044 if started else -.449
    flavor=index
    filling=bun
    form=k.kit.make("Braiding" if index==0 else "Spiral",bun.get_parent(),bun.position)
    for prop in form.get_children():
        if prop is MeshInstance3D:
            prop.material_override=coats[flavor+1]
            prop.extra_cull_margin=.332
    filling.hide()
    form.hide()
func set_down():
    if is_instance_valid(form):form.free()
    form=null
    if is_instance_valid(filling):
        filling.scale=Vector3(.89,.69,.89)
        filling.show()
    filling=null
func quick_step(dt):
    if not is_instance_valid(form):return
    rapid+=dt
    if rapid<.0:return
    if not is_instance_valid(filling) or rapid>=.422:
        set_down()
        return
    form.show()
    var t=rapid/.422
    var work=minf(1.,t*1.133)
    var lift=smoothstep(.68,.948,t)
    var grow=.186+.814*smoothstep(.0,.313,t)
    coats[flavor+1].set_shader_parameter("stage",work)
    if flavor==0:
        form.scale=Vector3(.89,.69,.89)*grow
        form.rotation.y=(1.-t)*-.389+filling.rotation.y
    else:
        form.transform=spiral_at(filling.position,work,lift,grow)

static func spiral_at(place,work,lift,grow):
    var turn=smoothstep(.384,.936,work)
    var factor=Vector3(.944-.488*lift,.9+.727*lift,.776+.852*lift)*grow
    var center=Vector3(.0,.0236+.03*turn,8.31*turn*(.013+.015*turn)-.1163)
    var pivot=Vector3(.0,.0,center.z*smoothstep(.19,.83,turn))
    pivot.y=center.y
    var mx=Basis(Vector3.UP,.515*lift)*Basis(Vector3.BACK,lift*PI*.5)
    var start=place+Vector3.UP*(.044*grow+.047*sin(lift*PI))
    return Transform3D(mx.scaled_local(factor),start-mx*(pivot*factor))
