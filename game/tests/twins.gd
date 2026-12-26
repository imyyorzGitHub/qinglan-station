extends "res://tests/summer_reel.gd"
## A real trip. Nothing on this tray was created by the camera. Save
## the intermediate frames to inspect the path from the hand to the tin.
var k
var w
var delivery:Transform3D
func held_at_release(piece):
    if g.prefs.reduced:return check(not k.exchange.stand,"no animated display")
    if not check(is_instance_valid(piece),"the dragged piece stays in the shot"):return false
    return check(piece.visible and piece.global_transform.is_equal_approx(delivery),"exact release transform")

func clean(expected):
    if not check(not k.exchange.stand and k.slices.size()==expected and k.slices.all(func(x):return x.visible),"nothing doubled"):return false
    for plate in k.empty_slots:
        if not check(plate.visible and plate.scale.is_equal_approx(Vector3(.56,.37,.56)),"empty plate restored"):return false
    var left=k.ingredients.filter(func(x):return x.visible)
    if not check(left.size()==book.dough()+book.fruit(),"real stock on the board"):return false
    for i in k.slices.size():
        if not check(k.slices[i].position.is_equal_approx(k.SLOTS[i]),"real tray slot"):return false
    return true

func begin_day():
    g.trips.begin(1)
    w=g.craft
    k=g.galley
    if "reduced" in opt:g.prefs.reduced=true

func pickup(obj,to,hold=.62):
    var p=w.projected(obj)
    glide_mouse(p)
    await wait_seconds(.137)
    hold_mouse(p,true)
    var steps=maxi(1,roundi(hold/dt))
    for i in steps:
        var x=smoothstep(.0,float(steps),i+1.)
        glide_mouse(p.lerp(to,x)+Vector2.UP*(53.*sin(PI*x)))
        await frame()
        if done:return
    await wait_seconds(.29)
    if done or not check(w.moving and w.source==obj,"hold at the target"):return
    delivery=obj.global_transform
    hold_mouse(to,false)

func perform():
    marker("最后一份面团")
    for i in ceili(12./dt):
        if g.mode=="prep":break
        await frame()
        if done:return
    if not check(g.mode=="prep","arrival"):return
    await wait_seconds(2.856)
    if done or not check(book.tray==[0,0,0] and book.projected()==9 and book.dough()==1 and book.fruit()==0 and book.tender==0,"all six apricots"):return
    var slice=1
    if "left" in opt:slice=0
    if "right" in opt:slice=2
    marker("九枚")
    if "loose" in opt:
        await pickup(k.ingredients[0],pastry(3))
        if done or failed:return
        if not check(w.last_dough() and w.blank.global_transform.is_equal_approx(delivery),"hold on to the last dough"):return
        await wait_seconds(.744)
        if done or not check(w.placed and not k.ingredients[0].visible,"ready dough"):return
        if "undo" in opt:
            tap(KEY_2)
            await wait_seconds(.179)
            if not check(w.placed and not k.ingredients[0].visible and book.projected()==9,"keep dough on declined recipe"):return
            tap(KEY_BACKSPACE)
            await wait_seconds(.229)
            if not check(not w.placed and k.ingredients[0].visible and book.projected()==9,"dough returned"):return
            await pickup(k.ingredients[0],pastry(3))
            if done or failed:return
            await wait_seconds(.094)
        if "nine" in opt:
            tap(KEY_E)
            await wait_seconds(1.211)
            if not done:check(not w.placed and not k.exchange.stand and book.phase==book.PACKED and book.tray==[0,0,0] and book.projected()==9 and book.tender==0,"pack three pies without the spare")
            return
    if "tap" in opt:
        hold_mouse(pastry(slice),true)
        hold_mouse(pastry(slice),false)
    elif "button" in opt:
        tap(KEY_F)
        await wait_seconds(.473)
        tap(KEY_1+slice)
    else:
        await pickup(w.blank if w.placed else k.ingredients[0],pastry(slice))
    if done or failed:return
    marker("一只派里的两颗杏")
    if "button" not in opt and "tap" not in opt and not held_at_release(k.exchange.dough):return
    if not check(not w.placed and book.tray[slice]==1 and book.tray.size()==4 and book.tray[-1]==1 and book.projected()==10 and book.tender==0,"two new rolls"):return
    await wait_seconds(2.208 if "early" not in opt else .363)
    if done or failed:return
    marker("十枚")
    if "early" not in opt and not clean(4):return
    if "split" in opt:return
    var index=slice if "first" in opt else 3
    var dest=3 if "first" in opt else slice
    if "button" in opt:tap(KEY_R)
    else:await pickup(k.slices[index],pastry(dest))
    if done or failed:return
    marker("还给面板")
    if "button" not in opt and not g.prefs.reduced and not held_at_release(k.exchange.roll_nodes[1]):return
    if not check(book.tray==[0,0,0] and book.dough()==1 and book.fruit()==0 and book.tender==0,"two rolls make one pie"):return
    await wait_seconds(1.691)
    if done or not check(k.ingredients[0].visible and w.tally.count==9 and k.slices.size()==3,"a single dough returned"):return
    if not clean(3):return
    marker("换一颗杏")
    await pickup(k.slices[0],w.bin(1))
    if done or not check(book.fruit()==1 and book.tray==[1,0,0] and book.projected()==8,"one fruit returned"):return
    if not held_at_release(k.exchange.pie_node):return
    await wait_seconds(1.617)
    if done:return
    if not clean(3):return
    marker("换回去")
    await pickup(k.ingredients[4],pastry(0))
    if done or not check(book.fruit()==0 and book.tray==[0,0,0],"second fruit goes into a roll"):return
    if not g.prefs.reduced and not held_at_release(k.exchange.apricots[1]):return
    await wait_seconds(1.539)
    if done:return
    if not clean(3):return
    marker("最后一格")
    await pickup(k.ingredients[0],pastry(1))
    if done:return
    await wait_seconds(.446 if "early" in opt else 1.916)
    if done or not check(book.projected()==10 and book.dough()==0 and book.fruit()==0,"ten again"):return
    tap(KEY_E)
    await wait_seconds(1.57)
    if not done:check(book.phase==book.PACKED and g.mode=="field" and book.tender==0,"a real tray, no coins yet")
