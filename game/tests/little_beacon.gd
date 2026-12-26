extends "res://tests/day_on_film.gd"
## One continuous player session. Real input events, no camera placement,
## wardrobe override, warp, save edit, borrowed letter or custom lighting.
func run():
    opt=OS.get_cmdline_user_args()
    capture="movie" in opt
    for arg in opt:
        if arg.begins_with("from="):start=int(arg.substr(5))
        if arg.begins_with("to="):finish=int(arg.substr(3))
        if arg.begins_with("step="):stride=int(arg.substr(5))
        if arg.begins_with("folder="):directory=arg.substr(7)
        if arg.begins_with("data="):data=arg.substr(5)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    if DisplayServer.get_name()=="headless":root.size=Vector2i(1440,810)
    book=g.book
    h=g.hero
    hands=g.hands
    var m=g.moments
    var finder=m.finder
    var post=m.post
    marker("title")
    await wait_seconds(1.113)
    tap(KEY_T)
    marker("ticket")
    await wait_seconds(.481)
    tap(KEY_1)
    await wait_seconds(1.007)
    tap(KEY_E)
    marker("point")
    await wait_seconds(1.487)
    if done or not check(g.mode=="field" and g.trips.live==0 and book.wind_mail()==0,"start in the flowers"):return
    key(KEY_SPACE,true)
    marker("lift")
    await wait_seconds(2.21)
    if done or not check(h.glide>.93 and not h.grounded,"lift"):return
    key(KEY_W,true)
    marker("sail")
    for j in ceili(5./dt):
        await frame()
        var delta=h.body.position-g.air.SITES[1]
        delta.y=.0
        if delta.length()<1.26 or h.grounded or done:break
    key(KEY_W,false)
    key(KEY_SPACE,false)
    marker("land")
    for j in ceili(7./dt):
        await frame()
        if done:return
        if h.grounded and not "tile" in marks:marker("tile")
        if m.pose==m.LETTER and m.at>=.09:break
    if not check(h.grounded and book.letters==[6] and g.air.on_tiles and m.pose==m.LETTER,"receive the letter"):return
    marker("pocket")
    tap(KEY_P)
    await wait_seconds(.219)
    tap(KEY_H)
    await wait_seconds(.781)
    if done or not check(g.mode=="photo" and hands.hidden and post.letter.visible and m.chosen==m.LETTER,"portrait"):return
    marker("read")
    await wait_seconds(2.853)
    if done:return
    marker("address")
    tap(KEY_V)
    await wait_seconds(1.59)
    if done or not check(finder.caption()=="小满收","front side"):return
    tap(KEY_R)
    marker("seal")
    await wait_seconds(1.8)
    if done or not check(finder.caption()=="花形蜡印","reverse"):return
    tap(KEY_V)
    tap(KEY_H)
    await wait_seconds(1.033)
    if done or not check(not hands.hidden,"show menu"):return
    tap(KEY_P)
    marker("out")
    await wait_seconds(.925)
    tap(KEY_B)
    marker("book")
    await wait_seconds(1.167)
    tap(KEY_P)
    marker("text")
    await wait_seconds(7.257)
    if done or not check(g.modal=="mail" and book.letters[g.memo]==6,"night watch"):return
    marker("stamp")
    tap(KEY_P)
    await wait_seconds(1.341)
    if done or not check(m.journal and finder.caption()=="小满收","same envelope"):return
    await wait_seconds(.356)
    var place=g.lens.cam.unproject_position(post.letter.to_global(post.WITHIN))
    marker("beam")
    glide_mouse(place)
    hold_mouse(place,true)
    await wait_seconds(.067)
    hold_mouse(place,false)
    if not check(finder.extent<.4 and not hands.hidden,"touch the stamp"):return
    tap(KEY_H)
    await wait_seconds(.312)
    if done or not check(finder.caption()=="灯塔替我眨了眼" and post.second[1].visible,"first light"):return
    await wait_seconds(.339)
    if done or not check(not post.second[1].visible or post.second[1].scale.x<.33,"between"):return
    await wait_seconds(.331)
    if done or not check(post.second[1].visible and post.second[1].scale.x>.61,"again"):return
    await wait_seconds(1.534)
    tap(KEY_V)
    marker("home")
    await wait_seconds(2.94)
    if done or not check(g.mode=="photo" and not finder.active and post.letter.visible and hands.hidden,"look out to sea"):return
    stop()
