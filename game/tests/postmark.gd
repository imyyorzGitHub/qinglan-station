extends "res://tests/summer_reel.gd"
## No. 14 begins at a real nine-coin close. Use the same return pass,
## greeting and pointer as the title visitor. The high five recognises a
## stroke, so try a slow reach and release without any timing window.
func begin_day():
    g.trips.begin(13)

func perform():
    var m=g.film.palms
    var cam=g.lens.cam
    marker("街角")
    await wait_seconds(3.641)
    if done or not check(g.mode=="field" and g.quest.current=="say_pu" and book.tender==9,"the first guest"):return
    tap(KEY_E)
    marker("第一位客人")
    await wait_seconds(2.344)
    if done or not check(m.active,"talk to Pu"):return
    tap(KEY_E)
    await wait_seconds(2.042)
    if done:return
    tap(KEY_E)
    marker("等小满伸手")
    await wait_seconds(2.169)
    if done or not check(m.asking(g.film),"hand is up"):return
    var a=cam.unproject_position(m.hand[0])
    var b=cam.unproject_position(m.hand[1])
    if "tap" in opt:
        tap(KEY_E)
    else:
        hold_mouse(a,true)
        var steps=maxi(1,roundi(.558/dt))
        for j in steps:
            var u=smoothstep(.0,float(steps),j+1.)
            glide_mouse(a.lerp(b,u)+Vector2(-27.,9.)*sin(PI*u))
            await frame()
            if done:return
        await wait_seconds(.109)
        if done or not check(m.scrub>.59 and not m.committed,"palm held"):return
        hold_mouse(b,false)
    marker("盖邮戳")
    for i in ceili(.84/dt):
        await frame()
        if done:return
        if m.stamped:break
    if not check(m.stamped and m.miss<.002,"the stamp"):return
    marker("_postmark")
    await wait_seconds(1.584)
    if done or not check(m.painted and g.film.number==3,"the flour"):return
    marker("两只花猫")
    await wait_seconds(3.023)
    if done:return
    tap(KEY_E)
    await wait_seconds(2.529)
    if done:return
    tap(KEY_E)
    marker("下海去")
    await wait_seconds(1.623)
    if done:return
    if not check(book.tender==9 and book.short_by()==1 and book.contract()=="shell" and g.mode=="field","still one short"):return
    tap(KEY_T)
    await wait_seconds(2.072)
    if not done:check(h.moving_to,"on the way")
