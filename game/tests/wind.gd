extends SceneTree
## Leave the bakery with the parcel. Reach all three updrafts from the
## ground and glide to the neighbouring rooftops with the normal controls.
const Game=preload("res://main.gd")
var g
var h
var b
var a
var opts
var calls=0
var failed=0
var dt=1./30.
func _initialize():
    call_deferred("run")
func assert_that(ok,what):
    if not ok:
        printerr("FAIL ",what," p=",h.body.position," yaw=",g.lens.yaw," moving=",h.moving_to," goal=",g.quest.auto_tag," toast=",g.toast)
        failed+=1
    return ok
func spend(seconds):
    for i in ceili(seconds/dt): g.advance(dt)
func wait_walk():
    for i in ceili(30./dt):
        g.advance(dt)
        if not h.moving_to: break
    spend(1.2)
func photo(key):
    if key not in opts and "all" not in opts: return
    g.ui.queue_redraw()
    for i in 2: await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/wind-"+key+".png")
func run():
    opts=OS.get_cmdline_user_args()
    for k in opts:
        if k.begins_with("fps="): dt=1./float(k.get_slice("=",1))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    h=g.hero
    b=g.book
    a=g.air
    spend(.6)
    g.hands.press(KEY_T)
    wait_walk()
    g.film.skip()
    assert_that(g.book.delivered,"delivery")
    spend(.79)
    for i in 3:
        g.hands.press(KEY_M)
        spend(.61)
        await photo("map"+str(i))
        g.hands.invoke("wind@"+str(i))
        wait_walk()
        var p=a.source(i)
        var q=a.SITES[i]
        var aim=a.path_yaw(i)
        var roof=g.nav.rooftop(q)
        print("raft ",i," ",p," target ",q," tile y ",roof," bearing ",aim)
        assert_that(h.body.position.distance_to(p)<.27 and h.grounded,"in the wind")
        await photo("draft"+str(i))
        g.hands.keys[KEY_SPACE]=true
        g.hands.press(KEY_SPACE)
        spend(2.21)
        print("up at ",h.body.position," dy ",h.dy," yaw ",g.lens.yaw)
        assert_that(h.glide>.9 and not h.grounded and h.body.position.y>p.y+5.61,"lift")
        await photo("up"+str(i))
        g.hands.keys[KEY_W]=true
        var dx=h.body.position-q
        dx.y=.0
        var start=dx.length()
        var mid=false
        for j in ceili(5./dt):
            g.advance(dt)
            dx=h.body.position-q
            dx.y=.0
            if dx.length()<start*.57 and not mid:
                mid=true
                await photo("mid"+str(i))
            if dx.length()<1.26 or h.grounded: break
        print("last glide ",h.body.position," gap ",dx.length()," flight=",h.glide)
        g.hands.keys.clear()
        spend(2.)
        print("landed at ",h.body.position," letters ",b.letters," over ",g.land.height(q.x,q.z))
        await photo("tile"+str(i))
        assert_that(h.grounded and a.on_tiles,"on roof")
        assert_that((i+5) in b.letters,"letter caught")
        g.save_game(false)
        assert_that(Game.Book.new().restore(JSON.parse_string(JSON.stringify(g.saved))),"restore flight")
        if failed: break
        spend(1.4)
    await photo("end")
    assert_that(h.ocean and b.wind_mail()==3,"new parasol")
    if failed==0:
        # Keep the three actual letters in their earned order. Visit the
        # two other stamps directly from the last one before adding any
        # extra pages for the layout and sail-changing test below.
        var m=g.moments
        var finder=m.finder
        var x=g.hands
        assert_that(b.letters==[7,6,5],"three letters in collection order")
        x.press(KEY_B)
        spend(.41)
        x.invoke("read@1")
        x.press(KEY_P)
        spend(.68)
        assert_that(g.mode=="photo" and m.journal and finder.active and finder.caption()=="小满收","second envelope")
        assert_that(m.post.leaves==[2,1,0] and m.post.memory==1,"three different stamps")
        finder.magnify(-3.)
        spend(.66)
        for i in [1,0,2]:
            assert_that(m.post.memory==i and finder.caption()==m.post.title() and m.post.pictures[i].visible,"stamp "+str(i))
            await photo("stamp"+str(i))
            if i==2:break
            x.press(KEY_F)
            spend(.61)
        x.press(KEY_ESCAPE)
        spend(.5)
        assert_that(g.mode=="field" and g.modal=="mail" and g.memo==0,"back to most recent letter")
        x.press(KEY_ESCAPE)
        x.press(KEY_ESCAPE)
        spend(.3)
        assert_that(not g.modal and not m.post.letter.visible and h.can_fly and a.on_tiles,"rewrap on the last roof")
        b.letters.append_array([0,1,2,3,4])
        g.hands.press(KEY_B)
        spend(.41)
        await photo("ledger")
        g.hands.invoke("stack")
        await photo("more")
        g.hands.invoke("read@1")
        spend(.51)
        await photo("letter")
        g.hands.press(KEY_ESCAPE)
        g.hands.press(KEY_3)
        await photo("album")
        g.hands.invoke("sail")
        assert_that(not h.ocean,"red canopy")
        g.hands.invoke("sail")
        assert_that(h.ocean,"blue canopy")
        g.hands.press(KEY_ESCAPE)
        spend(3.74)
        g.hands.keys[KEY_SPACE]=true
        g.hands.press(KEY_SPACE)
        spend(.69)
        g.hands.keys[KEY_W]=true
        spend(.71)
        await photo("blue")
        g.ui.visible=false
        g.lens.goal_yaw+=.97
        spend(.18)
        await photo("umbrella")
        g.ui.visible=true
        g.hands.keys.clear()
        spend(2.4)
        await photo("return")
    g.sound.stop_all()
    await create_timer(.2).timeout
    print("Sky post. Errors: ",failed)
    quit(1 if failed else 0)
