extends "res://tests/day_on_film.gd"
## One take from the doorstep. No warp, injected pose or clock control.
## The only pause is the viewfinder's own freeze button.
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
    book=g.book
    g.play()
    g.film.skip()
    var a=g.stoop.leaves
    var near=g.moments.finder
    marker("门口起风了")
    for i in 196:
        await frame()
        if a.state=="run" and g.quest.current=="cat" and a.breeze.turning>.52:break
    if not check(a.breeze.turning>.52,"hear the kitten"):return
    marker("小满的相机")
    tap(KEY_P)
    await wait_seconds(.137)
    tap(KEY_V)
    await wait_seconds(.201)
    if not check(near.active and near.focus.key=="cat","follow"):return
    tap(KEY_H)
    for i in 216:
        if a.state=="watch":break
        await frame()
    if not check(a.state=="watch","a spring"):return
    marker("躲好了吗")
    key(KEY_EQUAL,true)
    await wait_seconds(.319)
    key(KEY_EQUAL,false)
    for i in 193:
        if a.state=="investigate" and a.streak>.584:break
        await frame()
    if not check(a.flower!=null,"a flower"):return
    marker("鼻尖上的花")
    tap(KEY_C)
    key(KEY_EQUAL,true)
    await wait_seconds(.402)
    key(KEY_EQUAL,false)
    await wait_seconds(.783)
    if not check(near.frozen and g.prints.where()=="鼻尖上的花","a still"):return
    tap(KEY_C)
    await wait_seconds(3.584)
    tap(KEY_P)
    if hands.hidden:tap(KEY_H)
    await wait_seconds(.847)
    marker("过来吧")
    tap(KEY_C)
    for i in 400:
        if g.mode=="act":break
        await frame()
    if not check(g.mode=="act","stroke"):return
    await wait_seconds(1.233)
    tap(KEY_E)
    await wait_seconds(1.676)
    if not check(g.mode=="companion","lift"):return
    tap(KEY_R)
    await wait_seconds(1.563)
    marker("眨眼的秘密")
    tap(KEY_F)
    if not hands.hidden:tap(KEY_H)
    await wait_seconds(4.478)
    if not check(g.pal.answers==1,"a reply"):return
    tap(KEY_SPACE)
    await wait_seconds(2.942)
    if hands.hidden:tap(KEY_H)
    marker("别忘了面包")
    tap(KEY_E)
    await wait_seconds(1.986)
    if not check(g.mode=="field" and h.body.desired_load and h.body.vessel=="Saltbread","bread"):return
    stop()
