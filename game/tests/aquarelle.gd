extends "res://tests/porch.gd"
## Run the entire sitting, check a live wash, change the window,
## then go right back to the loaf that was on its way to the pier.
var a
var s
var v
var k
var b
var visual=false
var samples=.0
var sum=0
var on_pad=false
var day=1
var empty=false
var portrait=""
var reach=.0
var called=false

func paint_time(t):
    var count=ceili(t/step)
    for i in count:
        g.advance(t/count)
        if s.phase in ["pencil","paint","finish","offer"]:
            reach=maxf(reach,a.point.distance_to(a.guide))
        if s.arrived:called=true

func draw_now():
    if visual:
        g.ui.queue_redraw()
        await process_frame
        await RenderingServer.frame_post_draw

func await_ink():
    for i in 10:
        if not s.loading:return
        await process_frame
        if visual:await RenderingServer.frame_post_draw
    check(not s.loading,"paper dries")

func tap(tag,code,pad_button=-1):
    var name="aqua@"+tag
    if tag in ["interact","back"]:name=tag
    if g.touch and visual:
        await draw_now()
        for z in g.ui.hits:
            if z[1]==name:
                var u=z[0].get_center()
                check(g.ui.hit_at(u)==name,"clear target "+name)
                h.down(39,u,false,true)
                h.up(39,u)
                return
        check(false,"no target "+name+" at "+s.phase)
        print("buttons ",g.ui.available())
    if on_pad and pad_button>=0:
        h.gamepad(pad_button,true)
        h.gamepad(pad_button,false)
    elif g.touch and not visual:h.invoke(name)
    else:h.press(code)

func seek():
    if "guide" in flags:
        for i in 85:
            if a.p.pacing():break
            paint_time(.173)
        paint_time(.561)
        check(a.p.pacing() and a.available(),"moving artist")
        var artist=v.position
        await shot("street")
        if g.touch or "map" in flags:
            h.press(KEY_M)
            g.ui.appear=.79
            g.ui.queue_redraw()
            await shot("map")
            if visual:
                await draw_now()
                var found=false
                for rect in g.ui.hits:
                    if rect[1]!="place@say_gu":continue
                    found=true
                    var pt=rect[0].get_center()
                    check(g.ui.hit_at(pt)==rect[1],"readable street marker")
                    h.down(83,pt,false,true)
                    h.up(83,pt)
                    break
                check(found,"map pin")
            else:h.invoke("place@say_gu")
        else:h.press(KEY_8)
        var t=.0
        while g.mode=="field" and t<18.:
            paint_time(step)
            t+=step
        print("Walking ",artist," to ",v.position," from the bakery t=",t," distance ",v.position.distance_to(x.position))
        check(g.mode=="study" and v.position.distance_to(artist)<.62,"came over from the bakery")
    else:
        var delta=v.basis.z.normalized()
        var pos=v.position+delta*1.672
        g.hero.warp(g.land.at(pos.x,pos.z),v.rotation.y-PI)
        g.lens.snap_angle(v.rotation.y-.61,.214,3.63)
        g.lens.pursuit(.0)
        g.banner_time=.0
        paint_time(1.726)
        print("Found ",g.quest.current,", ",g.quest.verb("say_gu")," Gu ",v.position," hero ",x.position," free ",a.ready())
        check(g.quest.current=="say_gu" and a.ready(),"artist found")
        await shot("artist")
        await tap("interact",KEY_E,JOY_BUTTON_A)
    paint_time(.256)
    check(g.mode=="study" and s.phase=="pose","portrait agreed")
    if g.mode!="study":return
    await shot("request")
    paint_time(.851)
    check(a.hold and a.p.strolling and not v.get_child(0).visible,"sitter visible")
    await shot("usual")
    var sz=s.sight()
    var lens=g.lens.cam
    var aim=lens.project_ray_normal(Vector2(sz.get_center().x,sz.position.y))
    var span=rad_to_deg(aim.angle_to(-lens.global_basis.z))*2.
    print("Fitted aperture ",s.frame_fov," actual ",span)
    check(absf(s.frame_fov-span)<.18,"take what was in the frame")
    await tap("tint",KEY_F,JOY_BUTTON_Y)
    paint_time(.514)
    await shot("smile")
    if "move" in flags:
        var old=x.position
        if g.touch:
            var centre=Vector2(471.,428.)
            h.down(17,centre,false,true)
            h.drag(17,centre+Vector2(16.,-111.),Vector2(16.,-111.))
            paint_time(.873)
            h.up(17,centre-Vector2(34.,113.))
        else:
            h.keys[KEY_W]=true
            paint_time(.873)
            h.keys.clear()
        paint_time(.836)
        print("Moved ",old," → ",x.position,"  radial ",x.position.distance_to(v.position))
        check(x.position.distance_to(old)>.21,"walk in painting")
        await shot("step")
    if "jump" in flags:
        await tap("leap",KEY_SPACE,JOY_BUTTON_X)
        paint_time(.274)
        check(not g.hero.grounded,"leap")
        await shot("high")
    elif "cat" in flags:
        await tap("rag",KEY_C,JOY_BUTTON_LEFT_SHOULDER)
        paint_time(5.724)
        print("Visitor ",g.pets.cat.position," ",called,"  ",s.arrived)
        check(called and s.requesting,"kitten came of her own accord")
        await shot("friend")
    else:
        await tap("size",KEY_R,JOY_BUTTON_RIGHT_SHOULDER)
        paint_time(.86)
        await shot("across")

func process_photo():
    await tap("accept",KEY_E,JOY_BUTTON_A)
    await await_ink()
    check(s.phase=="pencil" and v.get_child(0).visible,"paper")
    paint_time(.474)
    await shot("thinking")
    paint_time(.817)
    await shot("gaze")
    if "skip" in flags:
        await tap("accept",KEY_E,JOY_BUTTON_A)
        paint_time(.071)
    else:
        paint_time(.957)
        await shot("sweep")
        paint_time(.739)
    paint_time(.471)
    await shot("ask")
    paint_time(3.56)
    check(s.phase=="paint" and k.stage==1. and g.hero.grounded,"hands free")
    await shot("paper")
    if visual:await draw_now()
    if visual:k.photograph().save_png("res://../build/"+prefix+"-drawing.png")

func line_to(x0,y0,x1,y1,keep=false):
    var first=s.screen(Vector2(x0,y0))
    var end=s.screen(Vector2(x1,y1))
    var sign_=32 if g.touch else 100
    h.down(sign_,first,false,g.touch)
    check(k.touched,"ink on brush")
    paint_time(.085)
    for i in 9:
        var u=first.lerp(end,(i+1)/9.)
        h.drag(sign_,u,(end-first)/9.)
        paint_time(.033)
    if not keep:h.up(sign_,end)
    return [sign_,end]

func wash():
    for point in [Vector2(.0,.0),Vector2(1.,.0),Vector2(1.,1.),Vector2(.0,1.),Vector2(.5,.5)]:
        var hit=s.screen(point)
        var d=s.position_on_board(hit).distance_to(point)
        samples=maxf(samples,d)
    check(samples<.002,"point mapping")
    print("Mapping ",samples," top ",s.screen(Vector2(.0,.0))," bottom ",s.screen(Vector2.ONE))
    await tap("size",KEY_R,JOY_BUTTON_DPAD_UP)
    await tap("size",KEY_R,JOY_BUTTON_DPAD_UP)
    check(k.stain_size==2,"broad brush")
    var id=line_to(.395,.33,.612,.61,true)
    await shot("brush")
    h.up(id[0],id[1])
    line_to(.312,.043,.382,.941)
    line_to(.5,.071,.48,.926)
    line_to(.683,.041,.61,.976)
    paint_time(.93)
    check(k.mark.get_pixel(161,110).a>.46 and not k.touched,"wash")
    await shot("touched")
    var n=k.count
    var data=k.mark.get_data()
    for j in 12:
        var pos=s.screen(a.palette(j),.0053)
        h.down(59,pos,false,true)
        h.up(59,pos)
        check(k.paint==j+1,"half pan "+str(j))
        paint_time(.03)
    check(k.count==n,"no scribbles")
    s.dip(3)
    paint_time(.142)
    await shot("pan")
    line_to(.182,.381,.891,.716)
    paint_time(.39)
    check(k.mark.get_data()!=data,"madder")
    await shot("glaze")
    await tap("undo",KEY_Z,JOY_BUTTON_DPAD_LEFT)
    check(k.mark.get_data()==data,"undo madder")
    await tap("rag",KEY_C,JOY_BUTTON_LEFT_STICK)
    check(k.paint==k.RAG,"rag")
    line_to(.18,.389,.814,.652)
    check(k.mark.get_data()!=data,"lift paint")
    await tap("undo",KEY_Z,JOY_BUTTON_DPAD_LEFT)
    check(k.mark.get_data()==data,"undo lift")
    await tap("fill",KEY_T,JOY_BUTTON_Y)
    paint_time(.966)
    await shot("filling")
    paint_time(1.297)
    check(s.phase=="paint" and k.filled==1.,"colours")
    await shot("ready")
    if "leave" in flags:
        s.message("无关的提示")
        s.back()
        check(s.phase=="paint" and s.exiting>2.,"confirm before leaving")
        s.press(KEY_C)
        check(s.exiting==.0,"keep")
        s.back()
        check(s.phase=="paint","still here")
        s.back()
        check(s.phase=="" and g.mode=="field","confirm")
        return
    if visual:
        await draw_now()
        var snapshot=k.photograph()
        snapshot.save_png("res://../build/"+prefix+"-card.png")
        var actual=root.get_texture().get_image()
        var screen_scale=Vector2(actual.get_size())/root.get_visible_rect().size
        var error=.0
        var r=0
        for ix in range(10,92,3):
            for iy in range(10,92,3):
                var uv=Vector2(ix,iy)/100.
                var at=Vector2i(s.screen(uv)*screen_scale)
                var ref=snapshot.get_pixelv(Vector2i(uv*Vector2(snapshot.get_size())))
                var true_color=actual.get_pixelv(at)
                var d=ref-true_color
                error+=absf(d.r)+absf(d.g)+absf(d.b)
                r+=3
        print("Screen and painted page average difference ",error/r)
        check(error/r<.126,"live sheet visible")

func get_copy():
    await tap("frame",KEY_Q,JOY_BUTTON_DPAD_RIGHT)
    await await_ink()
    check(g.mode=="study" and g.modal=="printing" and g.prints.pending and g.prints.pending.place==s.FONT_LABEL,"loft")
    await shot("pin")
    g.prints.mount()
    check(g.prints.records[0] and g.modal=="","pin to wall")
    paint_time(.123)

func window():
    await tap("accept",KEY_E,JOY_BUTTON_A)
    paint_time(.73)
    check(s.phase=="offer","window confirmation")
    await shot("offer")
    await tap("back",KEY_ESCAPE,JOY_BUTTON_B)
    check(s.phase=="paint" and k.filled==1. and not s.frame.visible,"keep painting")
    await tap("accept",KEY_E,JOY_BUTTON_A)
    paint_time(.76)
    await tap("accept",KEY_E,JOY_BUTTON_A)
    await await_ink()
    check(s.phase=="shop" and s.frame.visible,"our shop")
    paint_time(.927)
    await shot("window")
    paint_time(3.793)
    await shot("house")
    paint_time(1.324)
    check(s.phase=="" and g.mode=="field","leave")
    check(not a.hold and not a.p.strolling and not g.pets.leading and v.get_child(0).visible,"painter and kitten free")
    check(empty or (x.desired_load and x.vessel=="Saltbread"),"keep the loaf")
    check(b.tender==0 and "art_window" in b.tutorial,"no charge")
    check(k.mark.is_invisible() and k.sheet==null,"release working pigment")
    var parsed=Game.Book.new()
    check(parsed.restore(JSON.parse_string(JSON.stringify(g.saved))),"saves")
    check("art_window" in parsed.tutorial,"window retained")
    g.sync()
    paint_time(.4)
    check(s.frame.visible,"rebuilt")
    await shot("bye")

func run():
    flags=OS.get_cmdline_user_args()
    prefix="study"
    visual=DisplayServer.get_name()!="headless"
    on_pad="pad" in flags
    for arg in flags:
        if arg.begins_with("prefix="):prefix=arg.substr(7)
        if arg.begins_with("fps="):step=1./float(arg.substr(4))
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    f=g.film
    p=g.film.porch
    x=g.hero.body
    b=g.book
    a=g.painter
    s=g.study
    k=s.ink
    v=a.v
    h=g.hands
    h.pad=on_pad
    g.touch="touch" in flags
    g.prefs.large="large" in flags
    g.prefs.reduced="reduced" in flags
    empty="empty" in flags
    if empty:
        b.delivered=true
        x.carry_object()
    check(a.page.material_override==a.print_mat and v.portrait!=null,"world pigments survive the outfit quality pass")
    await seek()
    if g.mode=="study":
        if "cancel" in flags:
            await tap("back",KEY_ESCAPE,JOY_BUTTON_B)
            paint_time(.734)
            check(g.mode=="field" and not a.hold and not s.frame.visible,"cancel")
        else:
            await process_photo()
            await wash()
            if "leave" not in flags:
                if "album" in flags:await get_copy()
                await window()
    print("Watercolour ",calls," checks ",bad," errors, brush ",reach)
    g.sound.stop_all()
    await create_timer(.101).timeout
    quit(1 if bad else 0)
