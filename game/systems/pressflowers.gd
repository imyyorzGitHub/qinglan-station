extends RefCounted
## On the same bench as the rolling pin. The selected pastry belongs to
## the tray throughout. A touch moves a scrap, never an ingredient.
const Stamp=preload("res://actors/trimmings.gd")
const Arm=preload("res://actors/cradle.gd")
const Pin=preload("res://systems/rolling.gd")
const HERE=Vector3(.0,.914,-.369)
const STAND=Vector3(.0,.898,-.54)
const PIN=Vector3(.0,.918,-.157)
const EYE=Vector3(.0,.636,.492)
const AIM=Vector3(.0,.041,-.019)
const CODE="floret"
const LABEL="小满的面花"
const LAST=.571
var slot=0
var spot=2
var choice=0
var elapsed=.0
var phase=.0
var exiting=false
var taking=.0
var leading=-1
var stand:Node3D
var tableware:Node3D
var moulds=[]
var copies=[]
var positions=[]
var rotations=[]
var gestures=[]
var from_pin:Vector3
var first=false
var pointer=-1
var start=Vector2.ZERO
var origin=Vector3.ZERO
var last=Vector3.ZERO
var swept=false
var close_to=false
var hover=2
var step_sound=.0
var over=.0
var age=2.
var lifting=-1
var falling=false
var from=Vector3.ZERO
var resting=Vector3.ZERO
var active_side=1.
var contact=Vector3.ZERO
var holding=false
var gaze=HERE
var hand_heat=[.0,.0]
var pads=[Vector3.ZERO,Vector3.ZERO]
var touchable=false
var paint=[]

func coat(obj,layer):
    for mesh in obj.get_children():
        if mesh is MeshInstance3D:mesh.material_override=layer
func colour(k):
    if paint.is_empty():
        for i in 4:
            var ink=ShaderMaterial.new()
            ink.shader=preload("res://shaders/trims.gdshader")
            ink.set_shader_parameter("piece",i)
            paint.append(ink)
    coat(stand,paint[3])
    for die in moulds:coat(die,paint[3])
    for sugar in copies:coat(sugar,paint[1])
    coat(tableware,paint[2])
    for cake in k.slices:
        coat(cake,paint[0])
        Stamp.tint(cake,paint[1])
func project_shadows(k):
    var cake=k.slices[slot]
    var at=cake.global_position
    var r=.082 if k.shop.tray[slot] else .091
    var sugar=cake.get_node_or_null("Trimming")
    var location=sugar.global_position if sugar and sugar.visible else Vector3.ZERO
    if lifting!=-1:location=copies[lifting].global_position
    elif pointer>=0 and pointer<5:location=copies[choice].global_position
    paint[2].set_shader_parameter("bun_at",Vector4(at.x,at.y,at.z,r))
    paint[0].set_shader_parameter("sugar_at",location)
    for ink in paint:
        ink.set_shader_parameter("pad_a",k.table_spot.to_global(pads[0]))
        ink.set_shader_parameter("pad_b",k.table_spot.to_global(pads[1]))

func available(g):
    var k=g.galley
    var b=g.book
    return g.mode=="prep" and not k.handmade.active and b.tray.size()>0 and b.phase==b.WAIT and g.craft.pointer<0 and not g.craft.placed and not g.craft.moving and k.shaping<=.0

func open(g):
    if not available(g):return false
    var k=g.galley
    var m=k.handmade
    var b=g.book
    k.finish_shaping()
    g.craft.discard()
    m.clear_touch()
    m.active=true
    m.first=false
    m.state=CODE
    m.local_time=.0
    m.elapsed=.0
    m.auto=false
    m.skip=false
    m.delivered=false
    g.craft.last_time=.0
    g.toast_time=.0
    elapsed=.0
    first=not b.trimmings.any(func(v):return v>0)
    exiting=false
    phase=.0
    step_sound=.0
    gestures.clear()
    from_pin=k.rolling.pin.position
    k.rolling.factor=1.
    k.rolling.force=.0
    stand=k.kit.make("Sweetcase",k.table_spot,STAND)
    tableware=k.kit.make("Plate",k.table_spot,HERE-Vector3.UP*.019,.0,.877)
    for i in 4:
        var p=home(i)
        moulds.append(k.kit.make("Die"+str(i+1),stand,p-STAND))
        var copy=k.kit.make("Floret"+str(i+1),k.table_spot,p)
        copies.append(copy)
    hand_heat.fill(.0)
    settle(k)
    colour(k)
    slot=b.tray.size()-1
    leading=-1
    taking=.0
    slot_focus(b)
    gaze=HERE
    g.hero.focus=k.table_spot.to_global(HERE+Vector3.UP*.112)
    g.lens.staging(k.table_spot.to_global(HERE+EYE),k.table_spot.to_global(HERE+AIM),31.81,.0 if g.prefs.reduced else .572)
    g.sound.play("letter",-4.63,.934)
    update_table(k,.0)
    return true

func home(i):
    return STAND+Vector3((i-1.5)*.0883,.0207,.0)
func settle(k):
    for i in k.slices.size():
        var bun=k.slices[i]
        bun.position=k.SLOTS[i]
        bun.rotation=Vector3(.0,.037*(i%2),.0)
        bun.scale=Vector3(.89,.69,.89)
        bun.show()
        var mark=bun.get_node_or_null("Trimming")
        if mark:mark.show()
    lifting=-1
    age=2.
    over=.0
    holding=false
func close(g):
    var k=g.galley
    if is_instance_valid(k.pan):
        settle(k)
        for cake in k.slices:
            k.warm_piece(cake)
            Stamp.tint(cake,k.pastry_mat)
    for node in copies+[stand,tableware]:
        if is_instance_valid(node):node.free()
    moulds.clear()
    copies.clear()
    gestures.clear()
    positions.clear()
    rotations.clear()
    stand=null
    tableware=null
    k.rolling.pin.position=Pin.REST
    k.rolling.pin.rotation=Vector3.ZERO
    for shade in ["dish_a","dish_b","fingers_a","fingers_b","beneath","rack"]:
        k.handmade.maple.set_shader_parameter(shade,Vector3.ZERO)
    clear()
    exiting=false
    touchable=false
func finish(g):
    if exiting:return
    g.galley.handmade.clear_touch()
    if g.prefs.reduced:
        g.galley.handmade.leave(g)
        return
    exiting=true
    phase=.0
    stop_lift(g.galley)
    remember(g.galley)
    g.galley.prep_camera(g.lens,.446)
    g.sound.play("letter",-5.8,1.174)

func slot_focus(b):
    var n=b.trimmings[slot]
    spot=floori((n-1)*.25) if n else 2
    if n:choice=(n-1)%4
    hover=spot
func remember(k):
    positions.clear()
    rotations.clear()
    for obj in k.slices:
        positions.append(k.table_spot.to_local(obj.global_position))
        rotations.append(obj.rotation.y)
func stop_lift(k):
    if lifting!=-1:
        var obj=k.slices[slot].get_node_or_null("Trimming")
        if obj:obj.show()
    lifting=-1
    holding=false
    age=2.
func turn(g,j,absolute=false):
    if exiting:return
    var next=j if absolute else posmod(slot+j,g.book.tray.size())
    if next==slot or next<0 or next>=g.book.tray.size():return
    var k=g.galley
    k.handmade.clear_touch()
    stop_lift(k)
    remember(k)
    leading=slot
    slot=next
    taking=.0
    slot_focus(g.book)
    g.sound.play("letter",-4.,.92+slot*.077)

func clear():
    pointer=-1
    swept=false
    close_to=false
func mark(g):
    return g.book.flower_at(slot)
func put(g,i,j,p=Vector3.INF,record=true):
    if exiting or not g.galley.handmade.active:return
    var b=g.book
    var k=g.galley
    var prev=b.trimmings[slot]
    var code=i+1+j*4 if i>=0 else 0
    var bun=k.slices[slot]
    var old=bun.get_node_or_null("Trimming")
    if p==Vector3.INF and is_instance_valid(old) and prev and (prev-1)%4==i:
        p=k.table_spot.to_local(old.global_position)
    if not b.decorate(slot,code):return
    stop_lift(k)
    if record and prev!=code:
        gestures.append(Vector2i(slot,prev))
        if gestures.size()>64:gestures.pop_front()
    var current=Stamp.mount(b,k.kit,bun,slot,paint[1])
    if i>=0:
        choice=i
        lifting=i
        spot=j
        from=home(i) if p==Vector3.INF else p
        resting=from
        age=.0
        falling=p!=Vector3.INF
        current.hide()
        active_side=-1. if i<2 else 1.
        if falling and absf(p.x)>.051:active_side=signf(p.x)
        first=false
        g.sound.play("letter",-6.5,.903+.055*i)
    else:
        g.sound.play("pat",-3.,.839)
    g.save_game(false)
func undo(g):
    if exiting:return
    g.galley.handmade.clear_touch()
    if gestures.is_empty():
        if mark(g):put(g,-1,spot,Vector3.INF,false)
        return
    var old=gestures.pop_back()
    if old.x!=slot:turn(g,old.x,true)
    if old.y:put(g,(old.y-1)%4,floori((old.y-1)*.25),Vector3.INF,false)
    else:put(g,-1,spot,Vector3.INF,false)
func slide(g,v):
    if exiting:return
    var m=mark(g)
    spot=posmod(spot+v,5)
    if m:put(g,m-1,spot)
    else:g.sound.play("pat",-6.,1.+spot*.086)
func key(g,code,number,confirm):
    if exiting:return
    g.galley.handmade.clear_touch()
    if number>=0 and number<4:put(g,number,spot)
    elif confirm or code==KEY_V:finish(g)
    elif code==KEY_SPACE:put(g,choice,spot)
    elif code in [KEY_RIGHT,KEY_D]:turn(g,1)
    elif code in [KEY_LEFT,KEY_A]:turn(g,-1)
    elif code in [KEY_W,KEY_UP,KEY_R]:slide(g,1)
    elif code in [KEY_S,KEY_DOWN]:slide(g,-1)
    elif code in [KEY_BACKSPACE,KEY_DELETE,KEY_X]:put(g,-1,spot)
    elif code==KEY_Z:undo(g)
    elif code in [KEY_P,KEY_Q]:g.picture(code==KEY_Q)
func pad(g,button):
    if exiting:return
    g.galley.handmade.clear_touch()
    match button:
        JOY_BUTTON_B,JOY_BUTTON_Y:finish(g)
        JOY_BUTTON_X:undo(g)
        JOY_BUTTON_A:put(g,choice,spot)
        JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT:
            choice=posmod(choice+(-1 if button==JOY_BUTTON_DPAD_LEFT else 1),4)
            g.sound.play("pat",-6.,.97+choice*.06)
        JOY_BUTTON_DPAD_UP:slide(g,1)
        JOY_BUTTON_DPAD_DOWN:slide(g,-1)
        JOY_BUTTON_LEFT_SHOULDER:turn(g,-1)
        JOY_BUTTON_RIGHT_SHOULDER:turn(g,1)
        JOY_BUTTON_BACK:g.picture(true)
func command(g,which):
    if exiting:return
    g.galley.handmade.clear_touch()
    match which:
        "done":finish(g)
        "right":turn(g,1)
        "left":turn(g,-1)
        "undo":undo(g)
        "bare":put(g,-1,spot)
        "pin":g.picture(true)
        "take":g.picture()

func project(g,v):
    return g.lens.cam.unproject_position(g.galley.table_spot.to_global(v))
func unproject(g,p,y):
    var cam=g.lens.cam
    var bench=g.galley.table_spot
    var src=bench.to_local(cam.project_ray_origin(p))
    var axis=bench.global_basis.inverse()*cam.project_ray_normal(p)
    return src+axis*((y-src.y)/minf(axis.y,-.001))
func landing(g,j):
    var loc=Stamp.place(g.book.tray[slot],j).origin
    return HERE+Vector3(loc.x*.89,loc.y*.69,loc.z*.89)
func down(g,p):
    clear()
    if exiting or not touchable:return
    start=p
    hover=spot
    for j in 4:
        var v=home(j)
        var r=unproject(g,p,v.y+.011)-v
        if absf(r.x)<.0436 and absf(r.z)<.051:
            pointer=j
            origin=home(j)
            active_side=signf(origin.x)
            break
    if pointer==-1 and mark(g):
        var loc=landing(g,spot)
        if unproject(g,p,loc.y+.011).distance_to(loc)<.042:
            pointer=4
            origin=loc
            active_side=-1. if loc.x<.0 else 1.
    if pointer!=-1:
        stop_lift(g.galley)
        choice=pointer if pointer<4 else mark(g)-1
        last=origin
        over=.0
        g.sound.play("pat",-9.,1.22)
    else:pointer=5
func move(g,p):
    if pointer<0 or exiting:return
    if not swept and p.distance_to(start)<8.:return
    swept=true
    if pointer>4:return
    var v=unproject(g,p,HERE.y+.082)
    var x=clampf(v.x,-.18,.18)
    var z=clampf(v.z,-.549,-.245)
    last=Vector3(x,HERE.y+.124,z)
    close_to=Vector2(v.x,v.z-HERE.z).length()<.134
    var pick=clampi(roundi(v.x/.025)+2,0,4)
    if close_to and hover!=pick:
        hover=pick
        if step_sound<=.0:
            g.sound.play("letter",-13.,.978+hover*.124)
            step_sound=.126
func drop(g,p,cancelled):
    if pointer<0 or cancelled or exiting:return
    move(g,p)
    if pointer<=4:
        if swept and close_to:put(g,choice,hover,copies[choice].position)
        elif not swept and pointer<4:put(g,choice,spot,copies[choice].position if over>.123 else Vector3.INF)
        elif not swept and pointer==4:slide(g,1)
        else:g.sound.play("pat",-8.,.877)
    elif swept and absf(p.x-start.x)>71.:
        turn(g,1 if p.x<start.x else -1)
    elif not swept:
        var v=unproject(g,p,HERE.y+.068)
        if Vector2(v.x,v.z-HERE.z).length()<.127:
            put(g,choice,clampi(roundi(v.x/.025)+2,0,4))

func update_table(k,dt):
    phase+=dt
    taking+=dt
    var arrive=smoothstep(.0,.512,elapsed)
    var leave=smoothstep(.0,.374,phase) if exiting else .0
    var space=arrive*(1.-leave)
    var nudge=clampf(elapsed/.453,.0,1.)
    var pin=k.rolling.pin
    pin.position=from_pin.lerp(PIN,smoothstep(.0,.392,elapsed)*(1.-leave))
    pin.position.y+=.206*sin(PI*(nudge if not exiting else leave))
    pin.rotation.x=(pin.position.z-Pin.REST.z)/.0349
    var glide=smoothstep(.107,.528,elapsed)*(1.-leave)
    stand.position=STAND+Vector3.LEFT*(1.-glide)*.623
    stand.position.y+=sin(glide*PI)*.052
    tableware.position=HERE-Vector3.UP*.019+Vector3.RIGHT*(1.-space)*.641
    tableware.position.y+=.147*sin(space*PI)
    for i in k.slices.size():
        var cake=k.slices[i]
        var put_back=k.table_spot.to_local(k.pan.to_global(k.SLOTS[i]))
        var base=.037*float(i%2)
        var u=.0
        var aim=put_back
        var loft=.0
        var angle=base
        if exiting or leading!=-1:
            var give=i==slot and not exiting
            var active=leading==i or give or (exiting and i==slot)
            var loc=positions[i]
            var a=clampf(phase/.371,.0,1.) if exiting else clampf((taking-(.201 if give else .0))/.372,.0,1.)
            u=smoothstep(.0,1.,a)
            var turn=HERE if give else put_back
            aim=loc.lerp(turn,u)
            angle=lerpf(rotations[i],.0 if give else base,u)
            if active:loft=sin(a*PI)*(.149 if give else .201)
        elif slot==i:
            var a=clampf((elapsed-.112)/.49,.0,1.)
            u=smoothstep(.0,1.,a)
            loft=.243*sin(PI*a)
            aim=put_back.lerp(HERE,u)
            angle=lerpf(base,.0,u)
        cake.global_position=k.table_spot.to_global(aim+Vector3.UP*loft)
        cake.rotation=Vector3(-.364*loft,angle+.312*loft*(i-1.5),.0)
    touchable=not exiting and elapsed>=.521 and taking>=.417
    if elapsed-dt<.507 and elapsed>=.507:k.hero.body.eye_delay=.043
    var maple=k.handmade.maple
    maple.set_shader_parameter("under_roll",pin.global_position)
    maple.set_shader_parameter("beneath",tableware.global_position)
    maple.set_shader_parameter("rack",stand.global_position)

func act(g,m,dt):
    var k=g.galley
    var stand_by=pointer>=0 and pointer<=4
    var current=k.slices[slot].get_node_or_null("Trimming")
    if current:current.visible=lifting==-1 and pointer!=4
    over+=dt
    holding=false
    for i in 4:
        var item=copies[i]
        var source=stand.position+home(i)-STAND
        var cap=source
        var turn=.0
        var size=Vector3.ONE
        var tilt=.0
        var fresh=g.hands.pad and i==choice
        var active=stand_by and i==choice
        if active:
            var w=smoothstep(.026,.196,over)
            var arc=origin+Vector3.UP*(.048*w)
            if swept:
                arc=last
                if close_to:
                    arc=arc.lerp(landing(g,hover)+Vector3.UP*.036,.684)
                turn=clampf(last.x*.068,-.02,.02)
            cap=origin.lerp(arc,w)
            tilt=.118*w
            holding=true
            contact=cap
            item.show()
        elif lifting==i and current:
            var duration=.302 if falling else LAST
            var delay=.0 if falling else .151
            var a=clampf((age-delay)/duration,.0,1.)
            var u=smoothstep(.0,1.,a)
            var land=delay+duration
            var spot_at=k.table_spot.to_local(current.global_position)
            cap=from.lerp(spot_at,u)
            cap.y+=(.037 if falling else .119)*sin(PI*a)
            var squash=sin(PI*clampf((age-land+.039)/.177,.0,1.))
            var rise=sin(PI*a)
            turn=.23*rise*active_side
            tilt=rise*.247
            size=Vector3.ONE.lerp(Vector3(.89,.69,.89),u)
            size*=Vector3(1.+.091*squash,1.-.324*squash,1.+.091*squash)
            if age-dt<land and age>=land:
                g.sound.play("plump",-.84,1.083+.091*i)
                g.hero.body.eye_delay=.096
            holding=age<land+.168
            contact=cap+Vector3.UP*maxf(.0,age-land-.07)*.322
            if age>=land+.145:
                current.show()
                lifting=-1
                item.hide()
                continue
            item.show()
            if u>.729:
                var local=k.table_spot.global_basis.inverse()*current.global_basis
                var w=smoothstep(.729,1.,u)
                var rot=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,tilt)
                item.transform=Transform3D(rot.slerp(local.orthonormalized(),w).scaled_local(size),cap)
                continue
        else:
            # A new cut-out lifts slightly in its mould. Delay it while
            # the hand is still pressing the previous one into the crust.
            var y=1.
            if i==choice and age<1.233:y=smoothstep(.0,.312,age-(.434 if falling else .849))
            if not item.visible and y>.0:item.show()
            cap+=Vector3.UP*(.008 if fresh else -.004*(1.-y))
            size*=maxf(.01,y)
        item.transform=Transform3D((Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,tilt)).scaled_local(size),cap)
    if holding:resting=contact
    age+=dt
    var body=g.hero.body
    var focus=resting if holding else HERE+Vector3.BACK*.027
    focus.y+=.118
    gaze=gaze.lerp(focus,1.-exp(-dt*10.))
    g.hero.focus=k.table_spot.to_global(gaze)
    var show=smoothstep(.0,.51,elapsed)
    if exiting:show*=1.-smoothstep(.0,.337,phase)
    var lean=.26+.31*maxf(hand_heat[0],hand_heat[1])
    body.at_pin=lerpf(body.at_pin,lean,1.-exp(-dt*8.))
    for s in 2:
        var side=s*2.-1.
        var working=holding and side==active_side
        hand_heat[s]=move_toward(hand_heat[s],1. if working else .0,dt*(6.28 if working else 4.63))
        var engage=smoothstep(.0,1.,hand_heat[s])
        var suffix="L" if side>0. else "R"
        var palm=Arm.RIGHT if s else Arm.LEFT
        var casual=HERE+Vector3(.191*side,.048+.007*cos(elapsed*2.11+s),-.009)
        var hold=resting+Vector3(side*.009,.009,.001)
        hold.x=clampf(hold.x,-.148,.148)
        hold.z=clampf(hold.z,-.542,-.276)
        var aim=casual.lerp(hold,engage)
        aim.y+=.106*sin(engage*PI)
        var under=Vector3(.251*side,.013,.0)+k.rolling.pin.position
        aim=under.lerp(aim,show)
        aim.y+=.096*sin(show*PI)
        var angle=lerpf(.119,.393,show)+.29*engage
        var basis=Basis(Vector3.UP,-side*angle)*Basis(Vector3.RIGHT,.133+.253*engage)*Basis(Vector3.BACK,-side*(.253*show+.619*engage))*palm
        var touch=body.to_local(k.table_spot.to_global(aim))
        body.fingers(side,suffix,.82-.48*show+.178*engage,.049)
        var pad=Vector3(-.021*side,-.051,.009)
        if engage>.0:
            var prev=body.bone("Hand"+suffix)
            var nip=Arm.pinch(body,side,suffix,1.-engage)
            pad=pad.lerp(prev.affine_inverse()*nip,engage)
        Arm.grasp(body,side,touch,pad,basis,Vector3(side,.254,-.272),1.,.713)
        pads[s]=k.table_spot.to_local(body.to_global(body.bone("Hand"+suffix)*pad))
        m.maple.set_shader_parameter("fingers_a" if s else "fingers_b",body.to_global(body.bone("Hand"+suffix).origin))

func tick(g,m,dt):
    elapsed+=dt
    step_sound=maxf(.0,step_sound-dt)
    update_table(g.galley,dt)
    act(g,m,dt)
    project_shadows(g.galley)
    if exiting and phase>.376:
        m.leave(g)
