extends SceneTree
## Approach the three apricot trees from both sides of each slope. The
## knock may only spend the tree's fruit when the hands have touched.
const Game=preload("res://main.gd")
var g
var h
var b
var a
var q
var opt
var dt=1./30.
var tag="orchard"
var bad=0
var count=0
var sides=8
var worst=.0
var longest=.0
var sharpest=.0
var routes=0
var frames=0
func _initialize(): call_deferred("run")
func check(ok,label):
    if not ok:
        bad+=1
        printerr("FAIL ",label," at ",h.body.position," time ",a.time," d=",g.mode," / ",q.current," ",q.auto_tag)
    count+=1
    return ok
func step(t):
    for i in ceili(t/dt):
        g.advance(dt)
        frames+=1
func photo(name,angle,wide=false):
    if DisplayServer.get_name()=="headless": return
    if not ("all" in opt or name in opt): return
    var cam=g.lens.cam
    var tree=g.town.green.trees[a.branch]
    var spot=(tree.position+h.body.position)*.5+Vector3.UP*(1.386 if wide else .993)
    if name.begins_with("grip"):spot+=(tree.position-h.body.position)*.184
    for option in opt:
        if option.begins_with("view="): angle=float(option.substr(5))
    var d=Vector3(.0,.145,1.21 if name.begins_with("grip") else (4.183 if wide else 2.41))
    if wide: d.y=.77
    cam.position=spot+d.rotated(Vector3.UP,h.body.rotation.y+angle)
    cam.look_at(spot)
    cam.fov=42.
    g.ui.hide()
    g.town.kit.distance_models(cam.position,g.prefs.quality)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+tag+"-"+name+".png")
func place(j,theta,d):
    var tree=g.town.green.trees[j]
    var p=tree.position+Vector3(sin(theta),0.,cos(theta))*d
    p=g.land.at(p.x,p.z)
    if not g.nav.navigable(p,.31): p=g.nav.snap(p)
    a.active=false
    a.time=.0
    a.gap=.0
    a.contacts=0
    a.turns=0
    q.cool=.0
    q.auto_tag=""
    b.shaken=0
    b.fruit_bits=0
    b.picked=[false,false,false]
    h.warp(p,theta-.41)
    h.halt=.0
    g.lens.snap_angle(theta+.619,.203)
    g.lens.pursuit(.0)
    g.fruit.refresh()
    step(.14)
func trial(j,t):
    var angle=(t+.169)*TAU/sides
    place(j,angle,1.57 if t%2 else .831)
    var tree=g.town.green.trees[j]
    var key="apricot"+str(j)
    if t%3==0:q.seek(key,true)
    else:q.interact(key)
    var n=0.
    while not a.active and n<2.63:
        step(dt)
        n+=dt
    longest=maxf(n,longest)
    if not check(a.active and a.branch==j,"reach "+key+" side "+str(t)):return
    if "details" in opt and j==0 and t==0: print("slice ",a.bark.size()," triangles at ",a.middle,"; hands ",a.hands," normals ",a.normals)
    var captions=["wait","set","press","grip","push","hold","letgo","fall","gold","bump"]
    var times=[.033,.116,.221,.248,.32,.42,.563,.867,1.112,1.236]
    var timeline=0
    var walked=n
    var start=h.body.position
    var before=h.body.rotation.y
    var normal=tree.basis
    while n<5.1 and timeline<times.size():
        step(dt)
        var now=h.body.rotation.y
        if a.active: sharpest=maxf(sharpest,absf(wrapf(now-before,-PI,PI)))
        before=now
        n+=dt
        if a.active:
            check(start.distance_to(h.body.position)<.08,"planted")
            if a.time<a.STRIKE:
                check(not b.fell(j),"premature drop")
                check(normal.is_equal_approx(tree.basis),"premature shake")
            else: check(b.fell(j),"contact registers")
        while timeline<times.size() and (a.time if a.active else n-walked)+.0001>=times[timeline]:
            var id=captions[timeline]+str(j)+str(t)
            if "sample" in opt and t!=0: break
            await photo(id,1.96 if timeline==3 else (2.207 if timeline<6 else 1.74),timeline>=6 or timeline==0)
            timeline+=1
        if not a.active and (("sample" in opt and t!=0) or n>3.): break
    if "details" in opt or a.gap>.011:
        print(key," side ",t," n=",n," gap=",a.gap," reach=",a.contacts," d=",start.distance_to(a.center(tree)))
    check(b.fell(j) and a.turns==1,"one hit")
    check(a.contacts>0,"contacts measured")
    check(a.gap<.013,"palm gap "+str(a.gap)+" at "+key+" / "+str(t))
    worst=maxf(a.gap,worst)
    step(1.21)
    check(normal.is_equal_approx(tree.basis),"still after wind")
    routes+=1
func run():
    opt=OS.get_cmdline_user_args()
    for s in opt:
        if s.begins_with("fps="):dt=1./float(s.substr(4))
        if s.begins_with("prefix="):tag=s.substr(7)
        if s.begins_with("sides="):sides=int(s.substr(6))
    g=Game.new()
    g.benchmark=true
    g.test_mode=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    b=g.book
    h=g.hero
    q=g.quest
    a=q.harvester
    g.play()
    g.film.skip()
    step(4.433)
    b.delivered=true
    b.water=true
    b.gates=[0,2,0]
    g.sync()
    step(1.213)
    for j in 3:
        for t in sides:
            await trial(j,t)
            if frames%57<14: await process_frame
    g.sound.stop_all()
    print(count," checks, ",routes," approaches. Longest ",longest,"s. Max gap ",worst*1000," mm. Largest turn ",rad_to_deg(sharpest),"deg. Failures ",bad)
    await create_timer(.31).timeout
    quit(int(bad>0))
