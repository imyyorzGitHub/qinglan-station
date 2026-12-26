extends SceneTree
## A morning out from the third dawn. The shower is optional. Also run
## 'skip' to work without joining and 'map' to approach through the map.
const Game=preload("res://main.gd")
var dt=.044
var prefix="wet"
var flags
var g
var b
var h
var x
var lan
var r
var q
var count=0
var problems=0
var snug=.0
var apart=.0
var gap=.0
var last=Vector3.ZERO
var slide=.0
var together=.0
var overall=.0
var timer=.0
func _initialize(): call_deferred("run")
func check(ok,why):
    count+=1
    if not ok:
        problems+=1
        printerr("FAIL ",why," ",b.promenade," ",g.mode," ",x.position," ",lan.position," ",q.current)
    return ok
func step(t):
    var n=maxi(1,ceili(t/dt))
    for i in n:
        var s=t/n
        g.advance(s)
        if r.together() and g.mode=="field" and h.grounded:
            together+=s
            if r.shared>=.9:
                snug+=s
                var pair=r.canopies.lan
                for v in [x,lan]:
                    var side=1. if v==x else -1.
                    var at=v.to_global(v.bone("HandL" if side>0. else "HandR")*Vector3(-.022*side,-.051,.009))
                    var axis=pair.basis.y.normalized()
                    var d=(at-pair.position).slide(axis).length()
                    if r.shared==1.:
                        gap=maxf(gap,d)
                        if "debug" in flags and d>.03:
                            print("  gap ",timer," ",d,"  ",side,"  ",x.position," ",lan.position)
            if x.position.distance_to(lan.position)>1.78: apart+=s
            if last!=Vector3.ZERO: slide=maxf(slide,last.distance_to(lan.position)/s)
            last=lan.position
            if "debug" in flags and timer>overall:
                print("  side ",snappedf(timer,.01)," ",x.position," ",lan.position," ",x.to_local(lan.position)," ",r.shared," ",h.actual_speed)
                overall=timer+.25
        else: last=Vector3.ZERO
        timer+=s
func frame(key,offset=null,focus=null,fov=39.):
    if DisplayServer.get_name()=="headless" or not ("all" in flags or key in flags): return
    var cam=g.lens.cam
    var home=cam.transform
    var zoom=cam.fov
    var near=cam.near
    if offset!=null:
        g.ui.hide()
        if focus==null: focus=x.position+Vector3.UP*1.19
        cam.global_position=focus+offset
        cam.near=.023
        cam.fov=fov
        cam.look_at(focus)
        g.crowd.draw_crowd(g.lens)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+key+".png")
    g.ui.show()
    cam.transform=home
    cam.fov=zoom
    cam.near=near
func walk_to(target,v=3.041):
    if target is Vector3: h.go(target,v)
    else: q.seek(target,true)
    var until=timer+29.
    step(dt)
    while h.moving_to and until>timer and g.mode=="field":
        step(dt)
    check(timer<until and not h.invalid,"path "+str(target))
    step(.46)
func sell(recipe):
    b.milled=true
    for j in 3:
        b.shake(j)
        b.gather(2*j)
        b.gather(2*j+1)
    for k in recipe: check(b.add(k),"add")
    check(b.pack(),"pack")
    check(b.bake(3),"bake")
    b.set_out()
    while b.remaining_slots().size()>0:
        for j in b.remaining_slots():
            if b.tray[j]==b.order():
                check(b.sell(j),"sale")
                break
func restore():
    g.save_game(false)
    var draft=Game.Book.new()
    check(draft.restore(JSON.parse_string(JSON.stringify(g.saved))),"round trip")
    check(b.promenade==draft.promenade and b.letters==draft.letters,"memory")
    return draft
func day():
    b.delivered=true
    b.cat_friend=true
    b.water=true
    b.gates=[0,2,0]
    sell([0,1,0,1])
    check(b.mend(),"payday")
    b.rang=true
    b.home=true
    b.letters=[4]
    if "apron" in flags: b.clothes=1
    if "sailor" in flags: b.clothes=2
    if "sea" in flags:
        b.letters.append_array([5,6,7])
        b.ocean=true
    if "lemon" in flags:
        for n in 7:b.cellar.append([60,20,0,0])
        b.wing=1
        var commission=preload("res://systems/bottler.gd").paid(b.cellar)
        b.tender+=commission
    b.dawn()
    sell([0,0,1,1])
    g.start_day()
    g.film.skip()
    g.banner_time=.0
    step(1.189)
    if "lemon" in flags:check(h.citrus and "yellow" in r.canopies and not r.canopies.man.visible and not r.canopies.blue.visible,"citrus through the shower")
func run():
    flags=OS.get_cmdline_user_args()
    for p in flags:
        if p.begins_with("prefix="): prefix=p.substr(7)
        if p.begins_with("fps="): dt=1./float(p.substr(4))
    if "slow" in flags: dt=.109
    g=Game.new()
    g.benchmark=true
    g.test_mode=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    r=g.rain
    b=g.book
    h=g.hero
    x=h.body
    q=g.quest
    lan=g.crowd.people.lan.actor
    g.play()
    g.film.skip()
    if "touch" in flags: g.touch=true
    if "reduced" in flags: g.prefs.reduced=true
    if "large" in flags: g.prefs.large=true
    day()
    if not check(r.offer() and r.wet!=null and g.mode=="field" and r.rain>.78,"morning"):
        quit(1)
        return
    await frame("dawn")
    await frame("face",Vector3(2.27,-.133,2.911))
    await frame("cloth",Vector3(1.133,.112,.914),x.position+Vector3.UP*1.246)
    await frame("blue",Vector3(-1.4,2.17,3.8))
    var start=r.wet.touched
    h.jump()
    var t=.0
    while t<1.1:
        t+=.039
        step(.039)
        if h.dipped: break
    step(.17)
    await frame("splash",Vector3(1.63,-.514,2.197),x.position+Vector3.UP*.614)
    check(r.wet.touched>start,"shoe ripple")
    step(.69)
    restore()
    if "skip" in flags:
        if "undo" in flags:
            b.milled=true
            for j in 3:
                b.shake(j)
                b.gather(2*j)
                b.gather(2*j+1)
            for k in 3: b.add(0)
            check(b.pack(),"pack on a rainy morning")
            step(.43)
            check(b.unpack(),"undo")
            step(4.)
            check(not r.offer() and not r.together() and r.rain<.001,"the rain has passed")
            restore()
            while b.remove(): pass
        sell([0,0,0])
        step(7.19)
        check(not r.p.strolling and r.rain<.002 and r.damp<.01 and 9 not in b.letters,"optional")
        restore()
    else:
        if "map" in flags:
            g.hands.press(KEY_M)
            step(.1)
            await frame("map")
            g.hands.invoke("place@say_lan")
            for j in 272:
                if g.mode=="chat": break
                step(.1)
        else:
            walk_to("mill")
            step(1.171)
            await frame("mill")
            check(b.milled,"flour")
            check(q.current=="say_lan","offer on foot")
            q.interact("say_lan")
        step(.67)
        check(g.mode=="chat" and g.film.id=="shower","talk to mom")
        await frame("chat")
        g.film.advance(true)
        step(.789)
        await frame("daisy")
        g.film.advance(true)
        step(1.62)
        await frame("lost")
        g.film.advance(true)
        step(1.13)
        await frame("pair")
        g.film.skip()
        step(1.63)
        check(r.together(),"two")
        restore()
        if "reload" in flags:
            g.sync()
            step(.51)
            last=Vector3.ZERO
            check(r.together() and lan.position.distance_to(x.position)<1.48,"resume")
        await frame("talk")
        var walk=g.land.at(-20.57,-1.77)
        h.go(walk,2.651)
        step(.937)
        await frame("path")
        var look=x.position.lerp(lan.position,.5)+Vector3.UP*1.226
        await frame("people",Vector3(.892,-.089,4.212),look)
        for k in 124:
            if not h.moving_to: break
            step(.09)
        step(1.04)
        var focus=x.position.lerp(lan.position,.5)+Vector3.UP*1.214
        await frame("stop")
        await frame("umbrella",Vector3(.056,-.154,3.819),focus)
        await frame("smile",Vector3(.247,.126,1.983),focus+Vector3.UP*.096)
        await frame("shaft",Vector3(.071,.187,1.016),focus+Vector3(.014,.0,.123))
        await frame("behind",Vector3(1.437,-.213,-4.62),focus)
        await frame("boots",Vector3(-.41,-1.031,3.274),focus-Vector3.UP*.031,46.)
        await frame("paint",Vector3(-1.16,2.213,3.419),focus+Vector3.UP*.178)
        if "jump" in flags:
            h.jump()
            step(.407)
            check(h.can_fly and not h.grounded and r.size.man<.06,"jump")
            step(.426)
            await frame("leap")
            step(.741)
            check(h.grounded and r.first_jump,"socks")
        walk_to(g.land.at(-19.2,2.77))
        check(lan.position.distance_to(x.position)<1.49,"arrives")
        if "far" in flags:
            walk_to(g.land.at(-23.52,6.32),5.681)
            walk_to("apricot2")
            step(1.9)
            walk_to("apricot1")
            step(1.9)
        var at=g.land.at(-13.784,2.247)
        h.go(at,3.058)
        step(.887)
        await frame("bridge")
        await frame("side",Vector3(-.91,-.061,4.527),x.position+Vector3.UP*1.1)
        await frame("from",Vector3(4.436,.061,.531),x.position+Vector3.UP*1.267)
        step(2.24)
        if "far" in flags:
            walk_to("apricot0")
            step(1.91)
        walk_to(g.land.at(-4.46,1.343))
        step(.681)
        check(b.promenade==2 and 9 in b.letters and not r.p.strolling,"homecoming")
        check(gap<.007,"grip on the stem")
        check(snug>3.3 and apart<5.,"stay close all the way")
        restore()
        await frame("arrive")
        step(4.264)
        await frame("arc",Vector3(-1.26,-.916,2.79),x.position+Vector3.UP*1.44,65.)
        var cape=g.land.at(6.811,6.338,1.081)
        await frame("look",Vector3(-2.729,-1.214,2.22),cape+Vector3(2.729,1.214,-2.22),67.)
        await frame("sky",Vector3(-1.989,-1.316,3.656),x.position+Vector3.UP*2.941,68.)
        await frame("swallows",Vector3(.14,-.084,1.181),r.mobile[0].global_position+Vector3(.21,-.311,.0))
        await frame("home",Vector3(1.41,-.013,4.199),x.position+Vector3.UP*1.099)
        check(r.rain<.01 and r.rainbow>=.91 and r.mobile[1].visible and r.damp>.77,"stopped")
        walk_to("swallows")
        check(g.mode=="film" and g.film.animation=="swallows","visit the new friends")
        await frame("chimes")
        step(2.372)
        await frame("wishes")
        step(1.32)
        check(g.mode=="field","on with the day")
        g.loft.inside()
        step(.41)
        check(g.loft.active and not r.wet.drops.visible and not r.wet.puddles.visible,"indoors")
        g.loft.leave()
        step(.4)
        sell([0,0,0])
        step(7.)
        check(not r.enabled and r.damp<.01,"breeze")
        restore()
    check(b.dawn() and b.promenade==0,"tomorrow")
    g.sync()
    step(.51)
    check(r.rain+r.rainbow+r.damp==.0 and not r.p.strolling,"no weather in market")
    check(r.mobile[0].visible==(9 in b.letters),"kept")
    print("Walk ",snappedf(together,.01)," shared ",snappedf(snug,.01)," apart ",snappedf(apart,.01)," peak ",snappedf(slide,.01)," m/s max palm distance ",snappedf(gap*1000.,.1)," mm")
    print("Shower ",count," checks ",problems," failures")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    await process_frame
    quit(int(problems>0))
