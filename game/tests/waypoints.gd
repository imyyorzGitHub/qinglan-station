extends "res://tests/outgoing.gd"
## Ground-truth waypoints and optional inspections of the fold-out.
var ui
var folio
var visual=false
var checked=0
func render(tag):
    check(g.modal=="map","map "+tag)
    ui.appear=.867
    ui.queue_redraw()
    if visual:
        await process_frame
        await RenderingServer.frame_post_draw
        if tag in flags or "all" in flags:
            root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+tag+".png")
        if "buttons" in flags:
            print(tag," ",ui.hits)
        for a in ui.hits:
            check(ui.hit_at(a[0].get_center())==a[1],"target "+a[1])
            check(Rect2(.0,.0,ui.width(),ui.height()).encloses(a[0]),"inside "+a[1])
        if not folio.folded:
            for id in folio.catalogue:check(id in ui.available(),"item "+id)
    else:folio.details(h.tab)

func check_places():
    for key in folio.catalogue:
        folio.details(key)
        var goal=folio.target_for(folio.target)
        check(folio.route.size()>0 and folio.route[-1].distance_to(goal)<2.76,["route",key,goal,folio.route])
        var length1=.0
        var base=g.hero.body.position
        for d in folio.route:
            length1+=d.distance_to(base)
            base=d
        check(absf(length1-folio.length)<.01,"distance")
        check(folio.dot_at(folio.length).distance_to(folio.at(base))<.232,"course")
    folio.details("")

func sweep():
    ui.large=4 if g.prefs.large else 0
    for d in g.town.landmarks.values():
        if absf(d.z)>42.:continue
        var at=folio.at(d)
        var radius=32 if "allpins" in flags else 3
        for j in radius:
            var v=Vector2.from_angle(j*2.42)
            var loc=at+v*j*2.37
            var p1=loc+v.rotated(.65)*24.
            ui.lettering(loc,at,p1)
            var occ=[]
            if b.delivered:
                for i in 3:occ.append(Rect2(folio.at(g.air.source(i))-Vector2.ONE*23.,Vector2.ONE*46.))
            for row in ui.map_labels:
                var r=row[5]
                check(folio.paper().encloses(r),"clipped "+row[0])
                for left in occ:check(not left.intersects(r),["overlap",d,row[0],r,left])
                check(not r.has_point(loc) and not r.has_point(p1) and not r.has_point(at),["hidden",loc,row])
                if bad>6:return
                occ.append(r)
                checked+=1
    for id in ui.map_houses:
        check(ui.map_key(ui.map_houses[id][0])==id,["house",id])

func tap(point,alt=false):
    h.down(49,point,alt,true)
    h.up(49,point)
    spend(.163)

func walk():
    # The stick's D-pad uses the actual button arrangement.
    h.gamepad(JOY_BUTTON_DPAD_DOWN,true)
    check(h.tab=="itinerary","default focus")
    h.gamepad(JOY_BUTTON_DPAD_DOWN,true)
    check(h.tab in folio.catalogue,"an invitation")
    h.gamepad(JOY_BUTTON_DPAD_RIGHT,true)
    check(h.tab=="canal","next column")
    h.tab=""
    var where1=g.land.at(8.162,7.374)
    var point1=folio.at(where1)
    var before=folio.flag
    tap(point1)
    check(folio.flag!=before and g.modal=="map","drop a pin")
    await render("tin")
    if bad:return
    var goal=folio.flag
    tap(point1,true)
    check(folio.flag==Vector3.INF,"withdraw")
    tap(folio.centre+Vector2(-297.,284.))
    check(folio.flag==Vector3.INF and folio.move_bad,"no wading offshore")
    await render("sea")
    tap(point1)
    check(folio.flag==goal,"pin again")
    await render("again")
    if "return" in flags:h.press(KEY_ENTER)
    else:tap(point1)
    check(g.modal=="" and g.hero.moving_to,"go")
    spend(9.)
    check(g.hero.body.position.distance_to(goal)<.532,["arrived",goal,g.hero.body.position])
    h.press(KEY_M)
    spend(.396)
    await render("there")
    if bad:return
    var d=ui.map_houses["place@home"][0]
    tap(d)
    spend(9.)
    check(g.modal=="" and g.hero.body.position.distance_to(g.quest.goal_spot("home"))<.74,"touch painted bakery")

func run():
    flags=OS.get_cmdline_user_args()
    prefix="map"
    step=.08
    for option in flags:
        if option.begins_with("prefix="):prefix=option.substr(7)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.saving_disabled=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    g.play()
    f=g.film
    p=f.porch
    x=g.hero.body
    h=g.hands
    b=g.book
    f.skip()
    g.touch="touch" in flags
    h.pad="pad" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    g.fade=.0
    g.banner_time=.0
    ui=g.ui
    ui.b=b
    ui.q=g.quest
    visual=DisplayServer.get_name()!="headless"
    folio=ui.folio
    folio.centre=Vector2(438.,405.)
    spend(.81)
    h.press(KEY_M)
    spend(.481)
    await render("first")
    check_places()
    sweep()
    h.press(KEY_H)
    check(folio.folded,"read alone")
    await render("only")
    h.press(KEY_H)
    h.tab="place@mill"
    h.press(KEY_M)
    check(h.tab=="","leave map without keeping focus")
    b.delivered=true
    x.carry_object()
    g.sync()
    g.hero.warp(g.town.landmarks.dock,.0)
    spend(.64)
    h.press(KEY_M)
    spend(.48)
    await render("water")
    h.tab="place@tide"
    await render("low")
    h.tab=""
    h.press(KEY_M)
    b.water=true
    b.gates=[0,2,0]
    shift([0,0,1,1])
    b.mend()
    b.rang=true
    b.home=true
    b.cat_friend=true
    b.dawn()
    for i in 3:
        g.sync()
        g.hero.warp(g.land.at(-5.752,2.17),.0)
        g.field(.32,.0)
        spend(.86)
        h.press(KEY_M)
        spend(.514)
        await render("day"+str(b.day))
        if bad:break
        check_places()
        if i==0:sweep()
        if i<2:
            h.press(KEY_M)
            shift([0,0,1,1])
            b.dawn()
    if bad==0:
        h.tab="place@pigeon"
        await render("letter")
        h.tab="place@postoffice"
        await render("office")
        h.tab="station_walk@1"
        await render("track")
        h.tab=""
        if visual:await walk()
    print("Island ",calls," checks, ",checked," pin/label positions. ",bad," issues")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    quit(int(bad>0))
