extends "res://tests/handmade.gd"
## Counterfactual swaps at the worktop. Play the two unsatisfactory
## batches both ways. Check actual screen hits rather than virtual keys.
var t
var cam
var hands
func mark(i):
    return t.center(cam,i)
func plate(i):
    return cam.unproject_position(k.tray_point(i))
func explore(row=[]):
    var wheat=4-row.size()
    var fruit=6-row.size()-row.count(0)
    confirm(wheat>=0 and fruit>=0,"stock")
    var state=t.account(row)
    var receipts=3*row.count(0)+2*row.count(1)
    var total=0
    for i in 10:
        if state&(1<<i):
            total+=1
            confirm(t.owner[i]>=0 and t.owner[i]<row.size(),"assigned")
        else:confirm(t.owner[i]<0,"unused")
    confirm(total==receipts and total+fruit+wheat==10,"upper bound")
    for i in row.size():confirm(t.owner.count(i)==3-row[i],"trace")
    if wheat==0 or fruit==0:return
    for j in 2:
        if j==0 and fruit==1:continue
        explore(row+[j])
func set_count(n):
    confirm(t.mask==t.flipped(4-b.dough(),6-b.fruit()),"used ingredients")
    confirm(t.count==n and n==b.projected() and b.tender==0,"no premature sale")
    for i in 10:
        var goal=1. if t.mask&(1<<i) else .0
        confirm(t.tokens[i].want==goal,"latch")
func hit(p):
    press(p,true)
    spend(.062)
    press(p,false)
    spend(.116)
func slide(i,j,cancel):
    press(mark(i),true)
    spend(.11)
    var to=plate(j)+Vector2.DOWN*(49. if touch else .0)
    for s in 7:
        move(mark(i).lerp(to,(s+1.)/7.))
        spend(.041)
    confirm(w.moving and w.target==j and w.plan.get("amount")==10,"preview")
    await shot("drag")
    press(to,false,cancel)
    spend(.719)
func pad_press(button):
    hands.gamepad(button,true)
    hands.gamepad(button,false)
func run():
    await ready_board()
    t=w.tally
    hands=g.hands
    cam=g.lens.cam
    if b.day>1:
        confirm(not t.shown,"different prices")
        await finish()
        return
    explore()
    t.refit(g,true)
    await next_frame()
    print("Keys on the lens: ",mark(0)," ... ",mark(9)," tray at ",plate(0))
    confirm(t.ready_to_use(g),"reach")
    for i in 10:
        var p=mark(i)
        confirm(t.at(cam,p)==i and g.ui.hit_at(p)=="","clear pin "+str(i))
    set_count(0)
    await shot("empty")
    await shot("detail",Vector3(.001,.634,.692),Vector3(.0,.943,.407),39.)
    for j in 3:
        q.mixing(0)
        spend(.141)
        if j==0:await shot("spin")
        spend(.591)
        set_count(3*(j+1))
    await next_frame()
    await shot("short")
    spend(.549)
    await shot("thinking")
    confirm(h.mood=="consider","notice the spare dough")
    hit(mark(6))
    spend(.27)
    confirm(t.watched==1 and t.study>.2,"read back the second pie")
    await shot("read")
    spend(1.671)
    if "pad" in flags or "keys" in flags:
        var input_pad="pad" in flags
        if input_pad:pad_press(JOY_BUTTON_DPAD_DOWN)
        else:hands.press(KEY_F)
        confirm(t.cursor==0 and t.arm==3,"select spare")
        if input_pad:pad_press(JOY_BUTTON_B)
        else:hands.press(KEY_ESCAPE)
        spend(.21)
        confirm(t.arm<0 and g.mode=="prep","back stays at table")
        if input_pad:
            pad_press(JOY_BUTTON_DPAD_DOWN)
            pad_press(JOY_BUTTON_DPAD_LEFT)
        else:
            hands.press(KEY_F)
            hands.press(KEY_A)
        confirm(t.arm==3 and t.cursor==2,"wrap")
        if input_pad:pad_press(JOY_BUTTON_DPAD_LEFT)
        else:hands.press(KEY_LEFT)
        spend(.263)
        await shot("extra")
        confirm(t.cursor==1,"selected second")
        if input_pad:pad_press(JOY_BUTTON_A)
        else:hands.press(KEY_2)
        spend(.56)
    elif "drag" in flags:
        await slide(3,1,true)
        set_count(9)
        await slide(3,1,false)
    else:
        hit(mark(3))
        confirm(t.arm==3,"last piece of dough")
        await next_frame()
        await shot("extra")
        hit(plate(1))
        spend(.64)
    set_count(10)
    confirm(b.tray==[0,1,0,1],"one pie made two rolls")
    await next_frame()
    await shot("full")
    await shot("gold",Vector3(.14,.48,.714),Vector3(.0,.943,.407),42.)
    spend(.563)
    var granny=g.crowd.where("lin")
    print("Glance at ",t.reaction," s     joy ",h.joy,"  look ",h.head_y," from ",h.position," to ",granny.position)
    confirm(h.joy>.33 and h.target.distance_to(g.crowd.eye("lin"))<.1,"see Lin")
    await shot("smile")
    spend(.401)
    confirm(granny.joy>.381,"greet the smile")
    await shot("lin")
    spend(1.753)
    confirm(h.joy<.02 and granny.joy<.02 and h.mood=="calm","done smiling")
    await shot("limit")
    for j in 5:
        if "pad" in flags:pad_press(JOY_BUTTON_DPAD_DOWN)
        else:hands.press(KEY_F)
        spend(.311)
        confirm(t.watched==j%4 and t.arm<0,"trade in order")
        if j==1:await shot("roll")
    for i in 4:
        q.remove_bun()
        spend(.52)
    set_count(0)
    for i in 4:
        q.mixing(1)
        spend(.681)
    await next_frame()
    set_count(8)
    await shot("eight")
    if "pad" in flags:
        pad_press(JOY_BUTTON_DPAD_DOWN)
        confirm(t.arm==8 and t.cursor==0,"first amber")
        pad_press(JOY_BUTTON_DPAD_RIGHT)
        pad_press(JOY_BUTTON_DPAD_RIGHT)
        pad_press(JOY_BUTTON_A)
    elif "keys" in flags:
        hands.press(KEY_F)
        hands.press(KEY_3)
    else:
        hit(mark(9))
        confirm(t.arm==9,"first spare apricot")
        hit(plate(2))
    spend(.52)
    await next_frame()
    set_count(9)
    hit(mark(9))
    hit(plate(2))
    spend(.419)
    confirm(t.arm==9 and b.tray.count(0)==1,"can't add a third apricot")
    await shot("wrong")
    if "pad" in flags:
        pad_press(JOY_BUTTON_DPAD_LEFT)
        pad_press(JOY_BUTTON_DPAD_LEFT)
        confirm(t.cursor==1,"skip the pie")
        pad_press(JOY_BUTTON_DPAD_LEFT)
        pad_press(JOY_BUTTON_A)
    elif "keys" in flags:
        hands.press(KEY_ENTER)
    elif "drag" in flags:
        hit(mark(9))
        await slide(9,0,false)
    else:hit(plate(0))
    spend(.596)
    set_count(10)
    confirm(b.tray==[0,1,0,1],"two upgrades")
    q.quit_prep()
    spend(.834)
    confirm(b.phase==b.PACKED and b.tender==0,"still just a projection")
    confirm(t.arm<0 and h.mood=="calm" and h.delight==.0 and granny.delight==.0,"no lingering gaze")
    await shot("away")
    await finish()
func finish():
    g.sound.stop_all()
    print("Tally checks ",checked," errors ",errors)
    await process_frame
    quit(1 if errors else 0)
