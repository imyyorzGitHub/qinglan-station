extends "res://tests/day_on_film.gd"
## Continuous input test for the local dough simulation and the flour mark.
## Begin with a pantry full of fruit and flour. From there use player inputs.
func run():
    opt=OS.get_cmdline_user_args()
    capture="movie" in opt
    for arg in opt:
        if arg.begins_with("data="):data=arg.substr(5)
        if arg.begins_with("boards="):directory=arg.substr(7)
        if arg.begins_with("every="):stride=int(arg.substr(6))
    if directory!="":DirAccess.make_dir_recursive_absolute(directory)
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    hands=g.hands
    h=g.hero
    g.play()
    g.film.skip()
    book=g.book
    book.delivered=true
    book.milled=true
    book.water=true
    book.gates=[0,2,0]
    book.shaken=7
    book.picked=[true,true,true]
    book.fruit_bits=63
    g.sync()
    g.hero.warp(g.galley.rim.approach(g.galley))
    g.quest.prepare()
    for i in 44:g.advance(dt)
    marker("把面皮擀开")
    await wait_seconds(1.2)
    key(KEY_SPACE,true)
    await wait_seconds(2.06)
    key(KEY_SPACE,false)
    await wait_seconds(1.21)
    if not check(g.galley.handmade.state=="pick","roll out first sheet"):return
    marker("一颗杏卷起来")
    tap(KEY_2)
    await wait_seconds(4.126)
    key(KEY_SPACE,true)
    await wait_seconds(1.96)
    key(KEY_SPACE,false)
    await wait_seconds(.979)
    marker("两颗杏编成派")
    tap(KEY_1)
    await wait_seconds(4.47)
    if not check(book.tray==[1,0] and book.flour_dab==1,"different fillings"):return
    marker("正好十枚")
    tap(KEY_2)
    await wait_seconds(1.02)
    tap(KEY_1)
    await wait_seconds(1.813)
    if not check(book.projected()==10,"full tray"):return
    tap(KEY_ESCAPE)
    await wait_seconds(1.247)
    marker("找麦粒")
    tap(KEY_C)
    for i in 475:
        if g.mode=="act":break
        await frame()
    if not check(g.mode=="act","meet cat"):return
    await wait_seconds(1.043)
    tap(KEY_E)
    await wait_seconds(1.581)
    if not check(g.mode=="companion","pick up the cat"):return
    tap(KEY_R)
    await wait_seconds(1.452)
    marker("两只小花猫")
    tap(KEY_SPACE)
    await wait_seconds(.274)
    tap(KEY_H)
    await wait_seconds(3.141)
    if not check(g.prints.where()=="两只小花猫","flour on both faces"):return
    stop()
