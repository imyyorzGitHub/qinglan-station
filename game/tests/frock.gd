extends "res://tests/honey.gd"
## Select, preview, cancel, put away and lay out a mixed shop costume.
## Includes the transition back to a closed shop on the following day.
func outfit(i):
    if "touch" in flags:keys.invoke("blind@"+str(i))
    elif "pad" in flags:
        var j=0
        while g.dress.current()!=i and j<6:
            keys.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
            j+=1
    else:keys.press(KEY_1+i)
func part(i):
    if "touch" in flags:keys.invoke("fitting@"+str(i))
    elif "pad" in flags:
        var j=0
        while g.dress.category!=i and j<6:
            keys.gamepad(JOY_BUTTON_DPAD_DOWN,true)
            j+=1
    else:
        for j in posmod(i-g.dress.category,4):keys.press(KEY_DOWN)
func check_style(d):
    check(d.original.visible==(d.work[0]==0),"red original")
    check(d.hooks.is_empty()==(d.work[2]==0),"bells")
    for k in d.versions:
        var j=-1
        for i in 3:
            if k.begins_with(["Blind","Fascia","Chime"][i]):j=i
        var on=j>=0 and d.work[j]==int(k[-1])
        for obj in d.versions[k]:check(on==obj.visible,"just one "+k)
func outing():
    if "sales" in flags:
        await super.outing()
        return
    if prefix=="tea":prefix="frock"
    while b.day<4:
        if b.phase==b.CLOSED:b.dawn()
        if b.day<4 or "morning" not in flags:sell([0,0,1,1])
    b.rosettes=8 if not "bare" in flags else 0
    g.sync()
    h.warp(g.land.at(-1.76,-.417),.17)
    g.lens.snap_angle(.37,.283,5.12)
    g.lens.pursuit(.0)
    step(.68)
    g.quest.interact("counter")
    if not check(g.mode=="facade","price board"):return
    step(1.05)
    if "hide" in flags:keys.press(KEY_H)
    await fittings()
func fittings():
    var d=g.dress
    var out=b.canvas
    for j in 5:
        outfit(j)
        step(.887)
        check_style(d)
        check(d.current()==j and b.canvas==out,"fitting "+str(j))
        await photo("front"+str(j))
        if "sweep" in flags and j==3:
            for v in 3:
                for a in [-1.,1.]:
                    d.slide(Vector2(a*420.,a*338.))
                    step(.887)
                    await photo("rot"+str(v)+("a" if a<0. else "b"))
                d.cycle()
                step(.768)
        if "views" in flags:
            keys.press(KEY_R)
            step(.71)
            await photo("detail"+str(j))
            keys.press(KEY_R)
            step(.72)
            await photo("high"+str(j))
            keys.press(KEY_R)
            step(.725)
    keys.press(KEY_ESCAPE)
    check(g.mode=="field" and b.canvas==out and d.sample_style==d.committed(),"don't keep")
    step(.737)
    await dressing()
func dressing():
    var d=g.dress
    var credits=b.rosettes
    var out=d.committed()
    var money=b.tender
    var highest=d.N.unlocked(credits)
    keys.press(KEY_G)
    step(.682)
    await photo("yard")
    if "pad" in flags:keys.gamepad(JOY_BUTTON_RIGHT_SHOULDER,true)
    elif "touch" in flags:keys.invoke("dressing")
    else:keys.press(KEY_V)
    if not check(g.mode=="facade" and d.from_yard and not g.yard.layout,"garden link"):return
    step(.7)
    if highest<4:
        outfit(4)
        keys.press(KEY_E)
        step(.88)
        check(g.mode=="facade" and d.committed()==out,"cannot promise unearned gifts")
        await photo("locked")
    if highest==0:
        keys.press(KEY_ESCAPE)
        check(g.mode=="garden" and g.yard.layout,"back to planting")
        keys.press(KEY_G)
        return
    outfit(highest)
    part(1)
    outfit(maxi(1,highest-1))
    part(3)
    outfit(1)
    var expected=[maxi(1,highest-1),highest,1]
    step(.697)
    check(d.work==expected,"three parts")
    check_style(d)
    await photo("mix")
    var p=Vector2(587.,337.)
    keys.down(1,p,false,true)
    keys.drag(1,p+Vector2(168.,125.),Vector2(168.,125.))
    keys.up(1,p+Vector2(168.,125.))
    step(.79)
    check(d.angle>.289 and d.height>.83 and d.spin_id==-1,"turn shop")
    await photo("west")
    keys.press(KEY_E)
    step(.427)
    check(g.mode=="garden" and g.yard.layout and d.committed()==expected,"back to planting")
    keys.press(KEY_G)
    check(g.mode=="field" and not g.yard.layout,"back to the street")
    check(b.rosettes==credits and b.tender==money,"no coins or silk spent")
    resume("installed")
    check(b.restore(JSON.parse_string(JSON.stringify(g.saved))),"reopen game")
    g.sync()
    step(.82)
    check(d.committed()==expected and d.sample_style==expected,"keep the three parts")
    check_style(d)
    await photo("dressed")
    if b.phase==b.CLOSED:check(b.dawn(),"next morning")
    g.sync()
    step(.996)
    resume("new shop")
    var f1=d.hooks[0]
    check(absf(f1.position.z-3.864)<.031,"drawn up")
    if "open" in flags:
        cook([0,1,0,1])
        g.sync()
        h.warp(g.town.landmarks.counter)
        step(.694)
        g.quest.shop()
        check(g.galley.sash.active,"new day")
        step(3.42)
        await photo("rollout")
        step(2.48)
        check(f1.position.z>5.1 and g.mode=="counter","unroll with windows")
        await photo("store")
        resume("store")
    print("Mixed shop ",expected," at ",credits," rosettes")
