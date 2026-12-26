extends "res://tests/twins.gd"
## No. 15. Replay the same guest invitation as on the front page.
## Follow the held enamel right through the mouse-up event.
func begin_day():
    g.trips.begin(14)
    w=g.craft
    k=g.galley
    if "reduced" in opt:g.prefs.reduced=true

func perform():
    marker("长夏节")
    for i in ceili(12./dt):
        if g.mode=="prep":break
        await frame()
        if done:return
    if not check(g.mode=="prep","arrival"):return
    await wait_seconds(3.12)
    if done:return
    var t=w.tally
    var joint=t.halves
    var wallet=book.tender
    if not check(book.day==5 and t.shown and book.tray==[0,1,0,1] and t.count==14 and t.rate.gap()==2 and t.rate.idle==0,"two halves"):return
    var begin=9 if "reverse" in opt else 6
    var first=t.center(g.lens.cam,begin)
    var last=t.center(g.lens.cam,15-begin)
    marker("两只甜卷")
    glide_mouse(first)
    await wait_seconds(.237)
    if done:return
    hold_mouse(first,true)
    var ticks=maxi(1,roundi(.837/dt))
    for n in ticks:
        var u=smoothstep(.0,float(ticks),n+1.)
        glide_mouse(first.lerp(last,u)+Vector2.UP*43.*sin(PI*u))
        await frame()
        if done:return
    if not check(w.moving and w.plan.get("amount")==15 and book.projected()==14,"one more coin in view"):return
    marker("十四或十五")
    await wait_seconds(.74)
    if done:return
    if not g.prefs.reduced:delivery=joint.sun[0].global_transform
    hold_mouse(last,false)
    if not g.prefs.reduced and not held_at_release(joint.sun[0]):return
    if not check(book.tray==[0,0,0] and book.projected()==15 and book.tender==wallet,"three pies"):return
    marker("合在一起")
    await wait_seconds(.407)
    if done:return
    if not g.prefs.reduced and not check(joint.joined>=.334 and joint.sun[0].global_transform.is_equal_approx(joint.sun[1].global_transform),"the halves make one"):return
    await wait_seconds(2.72)
    if done:return
    if not clean(3):return
    if not check(book.dough()==1 and t.count==15 and not t.rate.gap() and joint.joined<.0,"spare flour"):return
    marker("留下一份面团")
    if "undo" in opt:
        tap(KEY_R)
        await wait_seconds(1.272)
        if done:return
        if not check(t.count==14 and book.tray.count(1)==2 and book.tender==wallet,"two rolls again"):return
        if not clean(4):return
        tap(KEY_F)
        await wait_seconds(.572)
        if not check(t.arm>=4 and t.first_roll()>=0,"focus the next pair"):return
        tap(KEY_E)
        await wait_seconds(1.111)
        if done:return
        if not check(t.count==15 and book.tray==[0,0,0] and book.tender==wallet,"keyboard instant replay"):return
        if not clean(3):return
