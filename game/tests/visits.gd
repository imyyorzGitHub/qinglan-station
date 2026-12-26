extends SceneTree
## No fake placements or frozen residents. Schedule a visit, share the seat,
## interrupt it with a normal shop day, then reclaim every piece of furniture.
const Game=preload("res://main.gd")
var g
var yard
var b
var v
var camera
var opts=[]
var errors=0
var taken=[]
var dt=1./24
var seen=[]
func _initialize():
    call_deferred("run")
func expect(ok,explanation):
    if not ok:
        printerr("FAIL ",explanation)
        errors+=1
    return ok
func capture(name):
    if name in taken: return
    taken.append(name)
    if not (name in opts or "all" in opts): return
    g.ui.queue_redraw()
    for i in 2: await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/visit-"+name+".png")
func run():
    opts=OS.get_cmdline_user_args()
    if "slow" in opts: dt=.089
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    g.play()
    g.film.skip()
    b=g.book
    v=g.visits
    yard=g.yard
    camera=g.lens
    b.delivered=true
    b.cat_friend=true
    for i in 9: b.shell(i)
    g.sync()
    g.hero.warp(g.land.at(-8.31,21.08),.24)
    g.hands.garden()
    # The kite is moored at this end of the beach now. A flower or a box
    # too close to the stake would block the children's way to the reel.
    for old in [[2,-6.875,22.125],[4,-5.25,23.25]]:
        yard.select(old[0])
        yard.aim=g.land.at(old[1],old[2])
        yard.point_to()
        expect(not yard.valid and yard.message=="这里常有人经过","keep the kite within reach")
    for row in [[0,-8.42,22.86,.0],[2,-7.03,21.87,0.],[1,-9.72,22.8,0.],[4,-3.36,22.38,.26],[3,-10.91,22.65,.0]]:
        yard.select(row[0])
        yard.aim=g.land.at(row[1],row[2])
        yard.angle=row[3]
        var count=yard.pieces.size()
        g.hands.plant()
        expect(yard.pieces.size()==count+1,[row,yard.message])
    if errors>0:
        quit(1)
        return
    g.back()
    g.quest.gift(0)
    for i in ceili(46./dt):
        g.advance(dt)
        var t=i*dt
        if i%roundi(2./dt)==0:
            var ps=[]
            for k in v.active:
                var p=v.active[k]
                ps.append([k,snappedf(p.guest.actor.position.distance_to(p.centre),.1),snappedf(p.age,.1)])
            print(snappedf(t,.1)," ",ps," letters=",b.letters)
        if t>1.41: await capture("sit")
        if t>6.49: await capture("wait")
        for key in v.active:
            var rec=v.active[key]
            if key not in seen: seen.append(key)
            if rec.age>1.02 and key=="gu": await capture("company")
            if rec.age>3.12 and key=="gu": await capture("look")
            if rec.age>4.69 and key=="gu": await capture("book")
            if not "all" in opts: continue
            if key=="su" and rec.poured>.982 and "water" not in taken:
                var to=rec.centre+Vector3.UP*.81
                var pos=to+Vector3(2.59,.91,.36).rotated(Vector3.UP,rec.guest.face)
                camera.staging(pos,to,43.,.0)
                await capture("water")
                camera.staging(to.lerp(rec.guest.actor.position+Vector3.UP*.92,.47)+Vector3(-2.71,.76,.0).rotated(Vector3.UP,rec.guest.face),to,45.,.0)
                await capture("can")
                camera.pursuit(.0)
            if key=="pu" and .56<rec.age and rec.age<.92 and "post" not in taken:
                var to=rec.centre+Vector3.UP*.794
                camera.staging(to+Vector3(2.71,.77,1.02),to,42.,.0)
                await capture("post")
                camera.pursuit(.0)
        if v.together>3.87 and "together" not in taken:
            camera.snap_angle(.0,.21,3.17)
            camera.pursuit(.0)
            for j in 12: g.advance(dt)
            await capture("together")
            camera.snap_angle(-.81,.407,2.59)
            camera.pursuit(.0)
            await capture("pencil")
            camera.snap_angle(.0,.247,5.21)
            camera.pursuit(.0)
        if v.together>7. and "pu" in seen and 0 in b.letters and 3 in b.letters: break
    await capture("flowers")
    expect(v.together>=7.,"the artist never sat next to us")
    expect(0 in b.letters and 2 in b.letters and 3 in b.letters,"mail from three neighbours")
    expect(Game.Book.new().restore(g.saved),"save with garden and letters")
    expect(yard.pieces[1].has_meta("watered") or yard.pieces[2].has_meta("watered") or yard.pieces[4].has_meta("watered"),"flowers were not watered")
    g.back()
    if "remove" in opts:
        for j in 5: yard.remove_piece(0)
        for j in 11: g.advance(dt)
        expect(v.active.is_empty(),"no guests on removed furniture")
    else:
        b.water=true
        b.milled=true
        b.gates=[0,2,0]
        b.picked=[true,true,true]
        b.shaken=7
        b.fruit_bits=63
        g.hero.warp(g.galley.rim.approach(g.galley))
        g.quest.prepare()
        for j in 12: g.advance(dt)
        expect(v.active.is_empty(),"all guests interrupted")
        for n in [0,1,0,1]:
            g.quest.mixing(n)
            for j in 13: g.advance(dt)
        g.quest.quit_prep()
        for j in ceili(22./dt): g.advance(dt)
        for k in ["gu","pu","su"]:
            var p=g.crowd.people[k]
            expect(p.line>=0 and not p.visiting and not p.actor.seated and not p.pacing() and not p.actor.desired_load,"queue failed for "+k)
        for j in 5: yard.remove_piece(0)
    expect(b.earned==9 and b.purchases.size()==0,"refunds")
    print("Garden visits complete ",seen," gifts=",b.gifts," letters=",b.letters," errors=",errors)
    g.sound.stop_all()
    await create_timer(.17).timeout
    quit(0 if not errors else 1)
