extends RefCounted
## On the same bread table, turning the press and baking in an iron can
## overlap. No time pressure. The only pay comes from real freight.
const Cargo=preload("res://systems/freight.gd")
const Tools=preload("res://actors/ferry_tools.gd")
const Staff=preload("res://actors/commis.gd")
const ROLL=2.914
const SHUT=.917
const TIME=4.309
const PICKUP=.588
const READY=.598
const STYLE=["榨柠檬","压烤模"]
var g
var b
var cook=Staff.new()
var tools=Tools.new()
var stage=""
var kind=0
var packed=[]
var ticket=[]
var saved_position=Vector3.ZERO
var cargo_appearance=[]
var plank
var age=.0
var elapsed=.0
var sample=.0
var overlap=.0
var cash=0
var qty=Vector2i.ZERO
var cap=1
var after_press=.0
var after_heat=.0
var turn_acc=.0
var bell=.0
var popup=.0
var hands_id=-1
var first=Vector2.ZERO
var last=Vector2.ZERO
var drag=0
var portion
var above=false
var hand=Vector3.ZERO
var warmup=.0
var moving=false
var speeding=.0
var sale_day=1
var drawer=false
var sold=false
var title=""
var line=""
var serial=""
func setup(game):
    g=game
    b=g.book
func useful():
    return not b.crates.is_empty() and b.phase in [b.WAIT,b.CLOSED] and b.home and not g.hero.body.desired_load and not g.rain.together()
func restock():
    if not is_instance_valid(plank) and b.crates.is_empty():return
    if not is_instance_valid(plank):
        var kit=g.town.kit
        tools.setup(g)
        plank=kit.make("Ferrycrate",g.town.table,Vector3(.0,.227,.214))
        g.town.sign_text(plank,"早 班 船",Vector3(.0,.126,.216),.109)
    var key=str(b.crates)
    if key!=serial:
        for item in cargo_appearance:item.queue_free()
        cargo_appearance.clear()
        serial=key
        var j=0
        for item in b.crates:
            var kind_id=Cargo.type_of(item)
            var p=Vector3(.209*(j-(b.crates.size()-1)*.5),.238,.0)
            cargo_appearance.append(g.town.kit.make(Cargo.MODELS[kind_id],plank,p,.473-.417*j,.53+.192*kind_id))
            j+=1
    plank.visible=not b.crates.is_empty() and stage==""
func begin():
    if not useful() or g.mode!="field" or stage!="":return
    restock()
    g.save_game(false)
    g.state("cater")
    g.hero.hold_still()
    g.toast_time=.0
    g.banner_time=.0
    g.gain_time=.0
    saved_position=g.town.landmarks.table
    g.lens.cam.near=.042
    tools.setup(g)
    tools.assemble()
    cook.begin(g,tools)
    g.sound.music("kitchen")
    g.sound.play("letter",-1.3,1.061)
    ticket=Cargo.ticket(b)
    packed=ticket[0]
    qty=Cargo.quantity(b.crates)
    cap=b.crates.size()
    sale_day=b.cargo_day
    for k in packed:tools.pack(k,cap)
    cash=0
    overlap=ticket[5]
    sample=ticket[4]
    sold=false
    drawer=false
    elapsed=.0
    popup=.0
    bell=.0
    stage="idle"
    after_press=READY if filled(0) else .0
    after_heat=READY if filled(1) else .0
    age=.0
    update_art(.0)
    tools.view(3 if completed() else 0,.0)
    restock()
    g.fade=.631
    g.save_game(false)
func left(k):return qty[k]-packed.count(k)
func completed():return packed.size()==cap
func filled(k):
    if left(k)<=0:return false
    return ticket[1]>=1. if not k else ticket[3]>=Cargo.OVEN
func usable(k):
    if left(k)<=0:return false
    if filled(k):return after_press>=READY if k==0 else after_heat>=READY
    return k==0 or ticket[2]<1.
func cooking():return ticket[2]>=1. and ticket[3]<Cargo.OVEN
func label(k):
    if left(k)<=0:return "已装盘"
    if filled(k):return "装汽水" if k==0 else "装盐花酥"
    if k==1 and cooking():return "烘烤中"
    return STYLE[k]
func suggested():
    if completed():return 2
    if filled(0) and usable(0):return 0
    if usable(1):return 1
    if usable(0):return 0
    return -1
func stamp():
    if stage=="" or sold:return
    ticket[4]=sample
    ticket[5]=overlap
    b.catering=ticket
func record():
    stamp()
    g.save_game(false)
func change(state):
    if state==stage:return
    stage=state
    g.hands.tab=""
    age=.0
    warmup=.0
    turn_acc=.0
    speeding=.0
    clear_touch()
func serve(k=-1):
    if stage!="idle" or age<.174:return
    if k<0:k=suggested()
    if k<0:
        if cooking():speeding=1.
        return
    if k==2:
        if completed():give()
        return
    if not usable(k):return
    kind=k
    if filled(k):
        pickup_item(k)
        finish_drop(true)
        return
    change("work")
    cook.walk_to(k)
    tools.view(1 if k==0 else 5,.538)
    g.sound.play("pat",-8.,1.07)
func idle():
    clear_touch()
    change("idle")
    tools.view(0,.465)
    cook.walk_to(2)
    record()
func active():return stage!=""
func step(dt):
    if stage=="":return
    var controls=g.hands
    var inter=controls.fanning() or controls.key(KEY_RIGHT) or controls.key(KEY_DOWN) or controls.key(KEY_D) or controls.key(KEY_S) or controls.stick.length()>.43 or drag==1
    age+=dt
    elapsed+=dt
    bell=maxf(.0,bell-dt)
    popup=maxf(.0,popup-dt)
    if stage=="receipt":return
    if stage=="deliver":
        cook.handoff(age,dt)
        if age>=TIME:accept()
        return
    var mid=cooking()
    var advance=dt
    var baking_time=minf(dt,Cargo.OVEN-ticket[3])
    if mid:
        if stage=="idle" and suggested()<0 and (speeding>.0 or inter):
            advance=dt*3.61
        ticket[3]=minf(Cargo.OVEN,ticket[3]+advance)
        if ticket[3]>=Cargo.OVEN:
            bell=1.47
            after_heat=.0
            g.sound.play("tinkle",-.693,1.129)
            g.sound.play("latch",-3.134,1.28,.113)
            record()
    if filled(1):after_heat=minf(READY,after_heat+dt)
    if filled(0):after_press=minf(READY,after_press+dt)
    if not completed():sample+=advance
    var move=.0
    if stage=="work":
        var ease=clampf(cook.approach(),.0,1.)
        move=1.
        if inter and hands_id==-1 and ease>.84:warmup=minf(warmup,.072)
        if ease>.84:
            var curr=ticket[kind+1]
            var amount=.0
            if hands_id<0 or drag!=0:
                amount=dt/(ROLL if not kind else SHUT) if (inter or warmup>.0) else .0
                warmup=maxf(.0,warmup-dt)
            if turn_acc>.0:
                var take=minf(turn_acc,dt*(.813 if not kind else 1.94))
                turn_acc-=take
                amount=maxf(amount,take)
            var before=curr
            curr=minf(1.,curr+amount)
            if kind==0 and mid:overlap+=minf(baking_time,(curr-before)*ROLL)
            if kind==0 and curr>before:
                var tick_id=floori(curr*8.)
                if tick_id!=floori(before*8.):g.sound.play("cog"+str(1+tick_id%3),-.614,.896+tick_id*.0184)
                if before<.197 and curr>=.197:g.sound.play("glug",-9.,1.316)
            if kind==1 and before<=.001 and curr>.001:g.sound.play("roller",-6.,.946)
            ticket[kind+1]=curr
            if curr>=1.:
                if not kind:
                    g.sound.play("fizz",-1.,1.307)
                    g.sound.play("drop",-.817,1.14,.274)
                    after_press=.0
                else:
                    g.sound.play("latch",1.136,1.11)
                    after_heat=.0
                change("seal")
                record()
    elif stage=="seal":
        move=1.-smoothstep(.04,.409,age)
        if age>=READY:idle()
    elif stage=="drag" or stage=="place" or stage=="restore":
        serving(dt)
    if stage in ["work","idle","seal","drag","place","restore"]:
        if stage!="work" and stage!="seal":move=.0
        update_art(dt)
        cook.preparing(dt,move,clampf(popup,0.,1.))
        stamp()
func update_art(dt):
    var pressed=ticket[1]
    var finish=smoothstep(.0,READY,after_press)
    var open=1.-smoothstep(.0,READY,after_heat)
    var spin=pressed*TAU*Cargo.TURNS
    var stretch=smoothstep(.067,.99,pressed)
    tools.refresh_juice(pressed,spin,stretch,finish,dt)
    tools.refresh_mould(ticket[2]*open,ticket[3]/Cargo.OVEN,filled(1))
    var stuck=stage in ["place","restore","drag"]
    var cup_off=stuck and kind==0
    var shell_off=stuck and kind==1
    tools.sip.cup.visible=left(0)>0 and not cup_off
    tools.fruit.visible=left(0)>0
    tools.basket.visible=left(0)>0
    tools.batter.visible=left(1)>0 and not filled(1)
    tools.cookies.visible=filled(1) and not shell_off
    tools.plate.visible=left(1)>0 and not shell_off
    for j in tools.jars.size():
        tools.jars[j].visible=left(1)>j
    if left(1)==0:tools.lid.rotation.z=.0
func aroma():
    if stage=="" or sold or not tools.root:return
    if bell>.0:
        g.life.steam(tools.iron.to_global(Vector3(.0,.156,.0)),elapsed*.931,9,.429,Color("fff1ce"))
    if cooking():
        for j in 2:
            var x=tools.iron.to_global(Vector3(.14 if j else -.11,.166,.076))
            g.life.steam(x,elapsed*1.26+.5*j,4,.241,Color("ffd4a8"))
    for j in tools.stowed.size():
        if packed[j]==1:g.life.steam(tools.stowed[j].global_position+Vector3.UP*.03,elapsed*1.2,5,.203,Color("fff3cf"))
func screen(p):
    return g.lens.cam.unproject_position(p)
func origin(k):
    return tools.sip.cup.global_position if not k else tools.cookies.global_position
func marker(k):
    if filled(k):return origin(k)+Vector3.UP*(.141 if not k else .036)
    return tools.press.to_global(Vector3(.126,.31,-.097)) if not k else tools.iron.to_global(Vector3(.02,.163,.0))
func point_at(p):
    if stage!="idle":return -1
    var distance=INF
    var hit=-1
    for k in 2:
        if not usable(k):continue
        var ds=screen(marker(k)).distance_to(p)
        if ds<distance and ds<(137. if filled(k) else 218.):
            distance=ds
            hit=k
    return hit
func tray_spot():
    return tools.tray.to_global(tools.place(packed.size(),cap))
func pickup_item(k):
    kind=k
    change("drag")
    portion=tools.portion(tools.root,kind,packed.size(),cap)
    portion.global_position=origin(kind)
    hand=portion.position
    above=false
    update_art(.001)
    g.sound.play("pat",-8.,.891)
func serving(dt):
    if stage=="drag":
        portion.position=portion.position.lerp(hand,1.-exp(-dt*18.91))
        var q=tools.tray.to_local(portion.global_position)
        above=absf(q.x)<.536 and absf(q.z)<.371
        return
    var enter=stage=="place"
    var u=smoothstep(.0,PICKUP if enter else .373,age)
    var dest=tools.root.to_local(tray_spot() if enter else origin(kind))
    var drop=sin(u*PI)
    var pop=.144 if not kind else .206
    portion.position=hand.lerp(dest,u)+Vector3.UP*pop*drop
    if kind:
        portion.rotation.y=drop*.317
    if u<.999:return
    portion.queue_free()
    portion=null
    if enter:
        packed.append(kind)
        tools.pack(kind,cap)
        if not kind:
            ticket[1]=.0
            after_press=.0
        else:
            ticket[2]=.0
            ticket[3]=.0
            after_heat=.0
        g.sound.play("ceramic",-8.,1.03+.057*packed.size())
        g.life.fire(tray_spot()-Vector3.RIGHT*.179+Vector3.UP*.083,6,.31)
        popup=.757
    change("idle")
    if completed():tools.view(3,.534)
    record()
func finish_drop(accept_item):
    if stage!="drag":return
    hand=portion.position
    change("place" if accept_item else "restore")
func give():
    if stage!="idle" or not completed():return
    change("deliver")
    cook.present()
    cook.handoff(.0,.001)
    g.sound.play("letter",-2.8,.943)
    g.sound.play("slide",-7.,1.1,.411)
    g.sound.play("ceramic",-8.,1.254,2.486)
    if qty.y==0:line="冰还没化呢！快，带回船上分给大家。"
    elif qty.x==0:line="贝壳形的。陶叔准舍不得咬第一口。"
    else:line="小满店长，给我留一枚小贝壳，好吗？"
    title="妈妈"
    g.toast_time=.0
    g.gain_time=.0
func accept():
    if sold or stage!="deliver":return
    sold=true
    cook.handoff(TIME,.02)
    cash=Cargo.finish(b)
    g.ui.sample_pair=Vector2i(-1,-1)
    change("receipt")
    g.sound.play("paid",-.419,1.131)
    g.save_game(false)
func leave():
    if not active():return
    stamp()
    clear_touch()
    cook.stop()
    tools.clear()
    if is_instance_valid(portion):portion.queue_free()
    portion=null
    stage=""
    restock()
    g.fade=.463
    g.hero.warp(saved_position,PI)
    g.hero.focus=Vector3.ZERO
    g.lens.snap_angle(-.287,.247,4.133)
    g.field(null,.0)
    g.quest.cool=.479
    g.sound.music(g.track_for_shift())
    if sold:g.reward("早班船付了  %d 枚贝币"%cash)
    else:g.tell("托盘留在这儿，回来接着做。",2.04)
    g.save_game(false)
func back():
    match stage:
        "idle":leave()
        "work","seal":idle()
        "drag":finish_drop(false)
        "deliver":accept()
        "receipt":
            if drawer:drawer=false
            else:leave()
func key(code):
    if code==KEY_H:
        g.hands.hidden=not g.hands.hidden
        return
    if code==KEY_P:g.picture();return
    var confirm=code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_T]
    if stage=="deliver":
        if confirm and age>.547:accept()
        return
    if stage=="receipt":
        if code in [KEY_R,KEY_B,KEY_M,KEY_V]:drawer=not drawer
        elif confirm and age>.3:leave()
        return
    if code in [KEY_R,KEY_BACKSPACE]:back();return
    var k=0 if code in [KEY_1,KEY_KP_1] else 1 if code in [KEY_2,KEY_KP_2] else -1
    if stage=="work":
        if confirm or k==kind:warmup=.271
        elif k>=0 and k!=kind and usable(k):
            idle()
            age=.2
            serve(k)
        return
    if stage=="idle" and (k>=0 or confirm):serve(k)
func clear_touch():
    # A held crank can reach the stop before the screen has redrawn.
    # Consume the captured pointer so release cannot plate the drink.
    if hands_id!=-1:
        g.hands.contact.erase(hands_id)
        g.hands.active=""
    if stage=="drag" and is_instance_valid(portion):
        hand=portion.position
        stage="restore"
        age=.0
    hands_id=-1
    drag=0
    moving=false
    above=false
func grab(i,p,id):
    if hands_id!=-1:return false
    if id=="press_tool" and stage=="work":
        hands_id=i
        drag=1
        first=p
        last=p
        warmup=.114
        return true
    if id!="":return false
    if stage=="work":
        hands_id=i
        drag=0
        first=p
        last=p
        return true
    if stage!="idle" or age<.179:return false
    var k=point_at(p)
    if k<0:
        if completed() and screen(tools.tray.global_position).distance_to(p)<226.:
            give()
            return true
        return false
    if not filled(k):
        serve(k)
        return true
    pickup_item(k)
    hands_id=i
    first=p
    last=p
    hand=portion.position
    return true
func sweep(i,p):
    if i!=hands_id:return
    var offset=p-last
    if p.distance_to(first)>9.:moving=true
    if stage=="work" and drag==0:
        var amount=.0
        if kind==0:
            var hub=screen(tools.spinner.global_position)
            var prev=last-hub
            var next=p-hub
            if minf(prev.length(),next.length())>18.:
                amount=minf(1.0,absf(prev.angle_to(next)))/(TAU*Cargo.TURNS)
        else:amount=maxf(.0,offset.y-offset.x*.339)/197.
        turn_acc=clampf(turn_acc+amount,.0,1.)
    if stage=="drag":
        var cam=g.lens.cam
        var at=cam.project_ray_origin(p)
        var ray=cam.project_ray_normal(p)
        var floor=tools.tray.global_position.y+.056
        var world=Plane(Vector3.UP,floor).intersects_ray(at,ray)
        if world!=null:
            hand=tools.root.to_local(world)
            hand.x=clampf(hand.x,-1.2,1.2)
            hand.z=clampf(hand.z,-.436,.572)
            hand.y=maxf(hand.y,.176)
    last=p
func release(i,p,cancelled):
    if i!=hands_id:return
    sweep(i,p)
    if stage=="drag":
        var target=tools.tray.to_local(tools.root.to_global(hand))
        var fit=absf(target.x)<.546 and absf(target.z)<.364
        finish_drop(not cancelled and (fit or not moving))
    elif stage=="work" and not cancelled and not moving:warmup=.254
    hands_id=-1
    drag=0
    moving=false
func instruction():
    if completed():return "托盘齐了，喊妈妈来拿吧。"
    if cooking() and usable(0):return "烤模不用看着。这时候可以做汽水。"
    if filled(0) or filled(1):return "把做好的点心拖进托盘，或点它装盘。"
    if cooking():return "烤好会响铃，等一等吧。"
    if qty.y>0 and qty.x>0:return "先开哪一台？烤模合上后，可以去忙别的。"
    return "按早班船的预订，做好每一份。"
