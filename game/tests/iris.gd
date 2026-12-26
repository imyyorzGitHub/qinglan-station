extends "res://tests/porch.gd"
## A shopfront stands well behind the brim. Verify that changing the
## aperture really softens the background, while the eye and brim keep their ink.
var m
var lens
var headless=false

func grain(pic,area):
    var size=Vector2(pic.get_size())
    var low=Vector2i(size*area.position)
    var high=Vector2i(size*area.end)
    var amount=.0
    var n=0
    for j in range(low.y,high.y,3):
        for i in range(low.x,high.x,3):
            var a=pic.get_pixel(i,j)
            var b=pic.get_pixel(i+1,j)
            var d=pic.get_pixel(i,j+1)
            var grey=a.get_luminance()
            amount+=absf(grey-b.get_luminance())+absf(grey-d.get_luminance())
            n+=1
    return amount/maxi(1,n)

func expose(name,stamp=false):
    if headless:return Vector2.ZERO
    g.ui.queue_redraw()
    await process_frame
    await RenderingServer.frame_post_draw
    var plate=Game.Exposure.plate(g,false) if stamp else null
    if plate:await RenderingServer.frame_post_draw
    var pic=Game.Exposure.develop(g,plate)
    var rim=grain(pic,Rect2(.033,.179,.216,.532))
    var eyes=grain(pic,Rect2(.426,.367,.156,.217))
    print(name," ",pic.get_size()," background: ",rim,"    eye: ",eyes,"   focus ",m.iris.focus,"   aperture ",m.iris.width)
    if "all" in flags or name in flags:pic.save_png("res://../build/"+prefix+"-"+name+".png")
    return Vector2(rim,eyes)

func test_stop(tag):
    var results=[]
    var p=lens.global_transform
    h.hidden=true
    for j in 3:
        if j>0:
            if "touch" in flags:h.invoke("iris")
            elif h.pad:
                h.gamepad(JOY_BUTTON_LEFT_STICK,true)
                h.gamepad(JOY_BUTTON_LEFT_STICK,false)
            else:h.press(KEY_B)
            spend(.124)
        print("mode ",tag," ",m.iris.stop)
        check(m.iris.stop==(j+1)%3 and m.iris.lens.visible==(j!=2),"rotate the iris")
        check(lens.global_position.distance_to(p.origin)<.012,"fixed tripod")
        check(m.iris.focus>.479 and m.iris.focus<3.11,"close focus")
        results.append(await expose(tag+str(m.iris.stop)))
    if not headless and tag=="girl":
        check(results[1].x<.89*results[2].x and results[0].x<.98*results[2].x,"shop diffused "+str(results))
        check(results[1].y>.774*results[2].y,"ink at the eye "+str(results))
    h.press(KEY_B)
    spend(.35)
    if "stamp" in flags:
        await expose(tag+"print",true)
    h.hidden=false
    await expose(tag+"ui")

func run():
    flags=OS.get_cmdline_user_args()
    prefix="iris"
    headless=DisplayServer.get_name()=="headless"
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    root.add_child(g)
    await g.booted
    await process_frame
    h=g.hands
    f=g.film
    x=g.hero.body
    p=f.porch
    m=g.moments
    lens=g.lens.cam
    g.touch="touch" in flags
    h.pad="pad" in flags
    g.prefs.large="large" in flags
    spend(.371)
    g.play()
    f.skip()
    spend(.81)
    check(not m.iris.lens.visible,"ordinary camera")
    var a=g.stoop.leaves
    for i in ceili(14./step):
        g.advance(step)
        if a.flower and a.streak>.617:break
    check(a.flower and a.streak>.617,"nose and flower")
    h.press(KEY_P)
    check(m.finder.preferred and m.finder.preferred.key=="cat","the flower gets priority over passers-by")
    spend(.044)
    check(not m.iris.lens.visible,"uncropped scenery")
    h.press(KEY_C)
    h.press(KEY_V)
    if m.finder.active and m.finder.focus.key=="cat":
        h.resize_view(-1.375)
        spend(.841)
        await test_stop("kit")
    else:check(false,"find the kitten")
    h.press(KEY_P)
    spend(.67)
    check(not m.iris.lens.visible,"release iris")
    g.hero.warp(g.land.at(-3.84,4.67),-.19)
    h.press(KEY_P)
    h.press(KEY_4)
    spend(3.471)
    h.press(KEY_C)
    spend(.558)
    await test_stop("girl")
    h.press(KEY_R)
    spend(.56)
    check(not m.iris.lens.visible,"no glass over scenery")
    h.press(KEY_P)
    check(not m.iris.lens.visible,"no glass over world")
    print("Iris ",calls," checks, ",bad," failed")
    g.sound.stop_all()
    await create_timer(.17).timeout
    quit(1 if bad else 0)
