extends "res://tests/sight.gd"
## Actual gameplay views of the fork, the four kite cameras, running down
## the beach, calling a school and asking for Zhu's help with a real token.
var a
var keys
func page(tag):
    if not ("all" in options or tag in options):return
    var prior=g.ui.visible
    g.ui.visible=not "clean" in options
    await git(tag)
    g.ui.visible=prior
func close_up():
    g.play()
    g.film.skip()
    a=g.sands
    keys=g.hands
    b.delivered=true
    if "dusk" in options:
        b.phase=b.CLOSED
        b.home=true
        b.rang=true
        b.repaired=true
        b.twins=true
    if "stamp" in options:
        b.home=true
        b.rang=true
        b.repaired=true
        b.emblem=[[0,3,5,0,256,256],[11,1,1,0,100,138]]
    g.sync()
    h.warp(g.land.at(-4.612,24.231),-2.246)
    c.snap_angle(.71,.244)
    c.pursuit(.0)
    step(1.44)
    await page("stake")
    keys.press(KEY_M)
    step(.31)
    await page("map")
    keys.press(KEY_0)
    for j in 221:
        g.advance(.037)
        if g.mode=="kite":break
    if g.mode!="kite":
        push_error("Could not reach the fork "+str(g.mode))
        return
    step(.584)
    await page("hook")
    step(.344)
    await page("lift")
    step(1.49)
    await page("shore")
    if "long" in options:
        keys.keys[KEY_W]=true
        step(2.898)
        keys.keys.clear()
        for leg in [0,1]:
            keys.keys[KEY_D if leg==0 else KEY_A]=true
            for i in 14:
                step(.331)
                if i in [3,10]:keys.press(KEY_SPACE)
                await page(("port" if leg==0 else "east")+str(i))
            keys.keys.clear()
            step(.621)
        step(.623)
        await page("end")
        keys.keys[KEY_S]=true
        step(4.178)
        keys.keys.clear()
        await page("foot")
        keys.keys[KEY_D]=true
        for j in 6:
            step(.287)
            await page("back"+str(j))
        return
    keys.keys[KEY_D]=true
    step(.731)
    await page("dash")
    keys.press(KEY_SPACE)
    step(.321)
    await page("jump")
    step(.657)
    await page("school")
    step(.471)
    await page("west")
    keys.keys[KEY_W]=true
    step(.487)
    await page("trees")
    step(.817)
    await page("edge")
    keys.keys.clear()
    keys.keys[KEY_A]=true
    step(.911)
    keys.press(KEY_2)
    step(.473)
    await page("boots")
    step(.571)
    await page("both")
    keys.press(KEY_3)
    step(.441)
    await page("bird")
    keys.press(KEY_4)
    step(.737)
    await page("red")
    keys.press(KEY_1)
    step(.847)
    await page("east")
    keys.keys.clear()
    step(.879)
    await page("bar")
    keys.keys[KEY_S]=true
    step(2.661)
    keys.keys.clear()
    await page("low")
    keys.press(KEY_F)
    for i in 152:
        g.advance(.036)
        if a.friend.take>.316:break
    await page("pick")
    step(.26)
    await page("keep")
    step(1.061)
    await page("shell")
    keys.press(KEY_E)
    step(.6)
    await page("peg")
    step(1.27)
    await page("bye")
