extends "res://tests/handmade.gd"
## Both ways to make the day's ten coins. Commit while still on the
## worktop, interrupt a gesture, bake after a conversion and leave no
## borrowed fruit, stuck pointer, or duplicate recipe in the ledger.
var m
var l
var keys
var hand_gap=1.
var when=[]
var both=0
var handle_gap=1.
var hit=[]
var bent=.0
var bend_case=[]
var pose_frames=0
func set_key(code,down):
    var e=InputEventKey.new()
    e.keycode=code
    e.pressed=down
    keys.read(e)
func sample(t):
    var n=ceili(t/dt)
    for i in n:
        spend(t/n)
        if m.state=="assemble" and m.local_time>.58 and m.local_time<m.LEAD+m.BAKE_TIME+.193:
            watch_hands()
        if m.state=="assemble" and l.ready:
            both+=1
            var palm_a=h.to_global(h.bone("HandL")*Vector3(-.013,-.063,.009))
            var palm_b=h.to_global(h.bone("HandR")*Vector3(.013,-.063,.009))
            var distance=palm_a.distance_to(palm_b)
            if distance<hand_gap:
                hand_gap=distance
                when=[m.kind,l.row,l.reach,l.pause,m.local_time,palm_a,palm_b]
func watch_hands():
    pose_frames+=1
    var k2=k.table_spot
    for s in ["L","R"]:
        var dir=1. if s=="L" else -1.
        var hand=h.bone("Hand"+s)
        var pad=hand*Vector3(-.018*dir,-.063,.009)
        var start=h.bone("Fore"+s).origin
        var ray=hand.origin-start
        var angle=rad_to_deg(ray.angle_to(pad-hand.origin))
        if bent<angle:
            bent=angle
            bend_case=[m.kind,m.local_time,l.row,l.reach,s,ray,pad-hand.origin]
        var a=k2.to_local(h.to_global(start))
        var b1=k2.to_local(h.to_global(hand.origin))
        for i in 15:
            var t=i/14.
            var relative=a.lerp(b1,t)-k.rolling.pin.position
            var dx=maxf(.0,absf(relative.x)-.181)
            var gap=Vector3(dx,relative.y,relative.z).length()-.0349-lerpf(.042,.028,t)
            var dh=maxf(.0,absf(relative.x)-.267)
            gap=minf(gap,Vector3(dh,relative.y,relative.z).length()-.016-lerpf(.042,.028,t))
            if gap<handle_gap:
                handle_gap=gap
                hit=[m.kind,s,l.row,l.reach,m.local_time,i,a,b1,relative]

func at_board():
    spend(.667)
    keys.press(KEY_SPACE)
    keys.press(KEY_E)
    spend(3.12)
    await next_frame()
    confirm(m.state=="pick","can choose")
    confirm(l.fruits.size()==mini(b.fruit(),2),"two real apricots")
    confirm(panel_point("handmode")!=Vector2.ZERO,"physical option")
func borrow(i,cancel=false):
    var p=l.handle(g,i)
    var at=l.center(g)
    print("fruit ",i," ",p," ui ",g.ui.hit_at(p)," centre ",at)
    confirm(g.ui.hit_at(p)=="","on the plate")
    press(p,true)
    var n=ceili(.499/dt)
    for j in n:
        var a=(j+1.)/n
        move(p.lerp(at,smoothstep(.0,1.,a))-Vector2(.0,sin(PI*a)*56.))
        sample(.499/n)
        if j==int(n*.38) and not cancel:await shot("lift"+str(i))
        if j==int(n*.72) and not cancel:await shot("scoop"+str(i))
    await shot("fruit"+str(i))
    press(at,false,cancel)
    sample(.217)
    confirm(m.id==-1 and keys.contact.is_empty(),"release")
func make_pie():
    await at_board()
    await shot("pick")
    await borrow(0,true)
    confirm(l.chosen==-1 and b.tray.is_empty(),"cancel")
    await borrow(1)
    confirm(l.chosen==1 and b.tray.is_empty() and b.fruit()==6,"planning")
    sample(.43)
    await shot("plan")
    await borrow(0)
    confirm(m.state=="assemble" and b.tray==[0] and l.taking,"apricots")
    sample(2.35)
    confirm(l.ready and l.reach==.0 and m.active,"wait for hands")
    await shot("ready")
    await next_frame()
    var stock=b.fruit()
    var p=l.center(g)+Vector2.DOWN*98.
    var start=p
    press(start,true)
    confirm(m.id!=-1,"finger down")
    var height=l.unit(g)
    for i in 5:
        p-=Vector2(.0,height*.041)
        move(p)
        sample(.106)
        await shot("tug"+str(i))
    var now=l.reach
    confirm(now>.541 and now<.786,"pulled")
    p+=Vector2(.0,height*.071)
    move(p)
    sample(.326)
    confirm(l.reach<now-.176,"give it a little slack")
    await shot("back")
    press(p,false)
    var pos=l.reach
    sample(.591)
    confirm(l.reach==pos and l.row==0,"release stops the dough")
    press(p,true)
    move(p-Vector2.DOWN*height*.198)
    sample(.396)
    press(here,false)
    await shot("across")
    confirm(l.row==1 and l.reach<.01,"second set")
    var clone=Game.Book.new()
    confirm(clone.restore(JSON.parse_string(JSON.stringify(b.save_data()))) and clone.tray==[0],"can save result while folding")
    sample(.524)
    await shot("other")
    set_key(KEY_D,true)
    for i in range(8):
        sample(.095)
        await shot("lay"+str(i))
    set_key(KEY_D,false)
    sample(.081)
    confirm(l.reach>.91 and l.reach<1.,"partial row")
    set_key(KEY_D,true)
    sample(.113)
    set_key(KEY_D,false)
    await shot("braid")
    sample(.31)
    await shot("serve")
    sample(1.613)
    confirm(not m.active and b.tray==[0] and b.fruit()==stock and k.slices[0].visible,"exactly one pie")
func make_roll():
    await at_board()
    if "pad" in flags:
        keys.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
        keys.gamepad(JOY_BUTTON_RIGHT_SHOULDER,false)
        confirm(l.manual,"controller start")
        keys.gamepad(JOY_BUTTON_X,true)
        keys.gamepad(JOY_BUTTON_X,false)
    elif "touch" in flags:
        await borrow(0)
        # Tap bare dough rather than hitting the apricot a second time.
        var p=l.center(g)+Vector2.RIGHT*.151*l.unit(g)
        press(p,true)
        confirm(l.drag==-1,"clear of fruit")
        press(p,false)
    else:
        keys.press(KEY_F)
        confirm(l.manual,"own hands")
        keys.press(KEY_2)
    sample(1.61)
    confirm(l.taking and l.ready and not l.rolled and b.tray==[0,1],"roll")
    await shot("jam")
    if "touch" in flags:
        var p=l.center(g)
        press(p,true)
    elif "pad" in flags:keys.gamepad(JOY_BUTTON_A,true)
    else:set_key(KEY_S,true)
    for j in 10:
        sample(.122)
        await shot("roll"+str(j))
    sample(.328)
    if "touch" in flags:press(here,false)
    elif "pad" in flags:keys.gamepad(JOY_BUTTON_A,false)
    else:set_key(KEY_S,false)
    sample(1.67)
    confirm(not m.active and b.tray==[0,1] and k.slices[1].visible,"on the tray")
    await shot("done")
func run():
    await ready_board()
    m=k.handmade
    l=m.lace
    keys=g.hands
    await make_pie()
    if errors==0:await make_roll()
    if errors==0:
        await at_board()
        keys.press(KEY_F)
        keys.press(KEY_1)
        sample(2.8)
        confirm(m.active and l.reach==.0 and b.tray==[0,1,0],"no timeout")
        keys.press(KEY_E)
        sample(4.926)
        confirm(not m.active and b.fruit()==1 and k.slices[2].visible,"assist")
        await at_board()
        await shot("last")
        await borrow(0)
        keys.press(KEY_1)
        sample(.433)
        confirm(m.state=="pick" and b.fruit()==1,"one apricot left")
        g.back()
        sample(.681)
        confirm(not m.active and k.ingredients[4].visible and k.ingredients[0].visible,"return fruit")
        await at_board()
        await borrow(0)
        keys.press(KEY_E)
        sample(1.818)
        g.back()
        sample(.738)
        confirm(not m.active and b.tray==[0,1,0,1] and b.fruit()==0 and b.projected()==2*(b.price(0)+b.price(1)),"finish despite interruption")
        keys.press(KEY_E)
        spend(.823)
        confirm(g.mode=="field" and b.phase==b.PACKED and h.vessel=="Pan","leave with all four")
    print("forearm ",pose_frames," pin ",handle_gap," ",hit," max bend ",bent," ",bend_case)
    print("palm gap ",hand_gap," ",when," n ",both)
    print("contact errors %.3fmm / %.3fmm"%[palm_gap*1000.,peel_gap*1000.])
    confirm(pose_frames>100 and handle_gap>.003 and bent<57.,"elbow and rolling pin")
    confirm(palm_gap<.012 and peel_gap<.012 and hand_gap>.067,"reach")
    print("WEAVING ",checked," checks ",errors," failed")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(1 if errors else 0)
