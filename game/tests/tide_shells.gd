extends "res://tests/day_on_film.gd"
## Take two ceramic shells to the harbour, then ring the bell.
func run():
    opt=OS.get_cmdline_user_args()
    capture="movie" in opt
    for arg in opt:
        if arg.begins_with("from="):start=int(arg.substr(5))
        if arg.begins_with("to="):finish=int(arg.substr(3))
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
    marker("title")
    await wait_seconds(1.04)
    tap(KEY_T)
    await wait_seconds(.59)
    tap(KEY_V)
    await wait_seconds(.57)
    tap(KEY_2)
    marker("ticket")
    await wait_seconds(2.55)
    tap(KEY_E)
    if not check(g.trips.live==10 and book.tender==8 and book.earned==0,"four sweet rolls for eight coins"):return
    marker("eight")
    await wait_seconds(2.686)
    for j in [1,2]:
        marker("path"+str(j))
        tap(KEY_T)
        for i in 1050:
            await frame()
            if done or failed:return
            if book.earned==j:break
        if not check(book.earned==j and book.tender==8,"collect on the sand"):return
        marker("shell"+str(j))
        await wait_seconds(1.87)
        if not check(g.mode=="field","free to move"):return
    marker("dock")
    tap(KEY_T)
    for i in 960:
        await frame()
        if done or failed:return
        if g.mode=="chat":break
    if not check(g.mode=="chat","Tao at work"):return
    for j in 3:
        if not check(g.mode=="chat","his granddaughter"):return
        marker(["ask","reply","copper"][j])
        print(g.film.line," • ",g.film.phrase.length)
        await wait_seconds(maxf(g.film.phrase.length+.48,3.82 if not j else 3.13))
        if done or failed:return
        tap(KEY_ENTER)
    marker("work")
    if g.mode=="film":await wait_seconds(g.film.duration+.23)
    await wait_seconds(.85)
    if not check(book.trades==2 and book.tender==0 and book.earned==0 and book.repaired,"paid"):return
    marker("paid")
    if "return" in opt:
        await go()
        if not check(book.rang,"third peal"):return
        marker("arrival")
        await wait_seconds(1.07)
    if failed or done:return
    print("PASS • ",book.tray," ",book.trades," ",book.repaired)
    stop()
