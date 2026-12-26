extends "res://tests/speed.gd"
## Compare the actual photograph with the preview. The full plate has to
## match the view and its orientation, including when the window is small.
class Visit extends Game:
    var saved_photo:Image
    var copies=0
    func save_image(image,_base="Windbell"):
        saved_photo=image
        copies+=1
        return true
var failed=0
var checks=0
var prefix="glass"
func check(ok,label):
    checks+=1
    if ok:return
    printerr("FAIL ",label)
    failed+=1
func start():
    args=OS.get_cmdline_user_args()
    for flag in args:
        if flag.begins_with("prefix="):prefix=flag.substr(7)
    for size in [Vector2i(1440,810),Vector2i(960,540),Vector2i(896,414),Vector2i(1536,2048),Vector2i(1244,873),Vector2i(853,569),Vector2i(5120,2160)]:
        for wall in [false,true]:
            var dims=Game.Exposure.dimensions(size,wall)
            check(dims[dims.max_axis_index()]==(1600 if wall else 1920),"long edge "+str(size))
            check(absf(dims.aspect()/size.aspect()-1.)<.001,"aspect "+str(size))
    if DisplayServer.get_name()!="headless":
        await negative()
    print("Exposure ",checks," checks ",failed," failed")
    quit(1 if failed else 0)
func negative():
    g=Visit.new()
    g.no_input=true
    g.benchmark=true
    g.test_mode=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    g.fade=.0
    g.hero.warp(g.land.at(-3.84,4.67),-.19)
    g.hands.press(KEY_P)
    g.hands.press(KEY_4)
    for i in 81:g.advance(.038)
    var original=g.lens.cam
    var stamp=original.global_transform
    var town_light=original.get_world_3d().environment
    var before=town_light.adjustment_enabled
    var tier=g.prefs.quality
    var scale_at_press=root.scaling_3d_scale
    var last:Image
    for pin in [true,false]:
        g.ui.hide()
        await process_frame
        await RenderingServer.frame_post_draw
        var view=root.get_texture().get_image()
        view.save_png("res://../build/"+prefix+"-preview.png")
        var begin=Time.get_ticks_msec()
        var sheet=Game.Exposure.plate(g,pin)
        if sheet:
            var over=sheet.get_camera_3d().environment
            if scale_at_press<.9999:
                check(over and over!=town_light and over.sky==town_light.sky and over.adjustment_enabled,"reuse the street lighting pass")
            else:
                check(over==original.environment,"keep native lighting")
        await RenderingServer.frame_post_draw
        var plate=Game.Exposure.develop(g,sheet)
        var ms=Time.get_ticks_msec()-begin
        var dims=plate.get_size()
        print("photograph ",dims," from ",view.get_size()," at ",scale_at_press," • ",ms,"ms")
        var want=Game.Exposure.dimensions(root.size,pin)
        check(dims==want or (not sheet and dims.x>=want.x),"full-resolution plate "+str(dims))
        check(town_light==original.get_world_3d().environment and town_light.adjustment_enabled==before,"never retone the town")
        check(root.get_camera_3d()==original and stamp==original.global_transform,"singleton camera")
        check(tier==g.prefs.quality and root.scaling_3d_scale==scale_at_press,"unchanged quality")
        var filename=prefix+("-wall" if pin else "-print")+".png"
        plate.save_png("res://../build/"+filename)
        compare(view,plate)
        await process_frame
        await process_frame
        check(not g.find_child("Shutter",false,false),"release camera")
        last=plate
    g.ui.show()
    g.hands.press(KEY_Q)
    check(g.taking_picture,"unexposed")
    g.hands.press(KEY_Q)
    await process_frame
    await RenderingServer.frame_post_draw
    await process_frame
    check(not g.taking_picture and g.modal=="printing" and g.ui.visible,"expose one photo")
    if g.prints.pending:
        compare(g.prints.pending.image,last)
        check(g.prints.pending.image.get_size()==Game.Exposure.dimensions(root.size,true),"preview in frame")
        g.prints.mount()
        check(g.prints.records[0] and g.prints.records[1]==null,"never expose twice")
    check(g.mode=="photo" and g.modal=="","remain behind the lens")
    g.hands.press(KEY_SPACE)
    g.hands.press(KEY_ESCAPE)
    g.hands.press(KEY_P)
    check(g.taking_picture and g.mode=="photo" and not g.ui.visible,"hold pose until the plate is exposed")
    await process_frame
    await RenderingServer.frame_post_draw
    await process_frame
    check(not g.taking_picture and g.mode=="field" and g.modal=="" and g.ui.visible,"leave once after exposure")
    check(g.copies==1 and g.saved_photo and g.saved_photo.get_size()==last.get_size(),"save once even on immediate exit")
    if g.saved_photo:compare(g.saved_photo,last)
    g.hands.press(KEY_P)
    g.hands.press(KEY_Q)
    g.hands.press(KEY_P)
    await process_frame
    await RenderingServer.frame_post_draw
    await process_frame
    check(g.mode=="field" and g.ui.visible and g.modal=="" and not g.prints.pending and g.copies==1,"cancel pin without replacing a print")
    check(not g.taking_picture and not g.exposing and not g.leave_after_shot,"next photo is independent")
    g.sound.stop_all()
    await create_timer(.19).timeout
func compare(a:Image,b:Image):
    var error=.0
    var tolerance=.0
    var count=0
    for y in range(16,300,7):
        for x in range(19,510,8):
            var uv=Vector2(float(x)/520.,float(y)/316.)
            var u=Vector2i(Vector2(a.get_size())*uv)
            var v=Vector2i(Vector2(b.get_size())*uv)
            var s=a.get_pixelv(u)
            var t=b.get_pixelv(v)
            var bottom=b.get_pixel(v.x,b.get_height()-v.y-1)
            error+=absf(s.r-t.r)+absf(s.g-t.g)+absf(s.b-t.b)
            tolerance+=absf(s.r-bottom.r)+absf(s.g-bottom.g)+absf(s.b-bottom.b)
            count+=3
    print("mean RGB distance ",error/count," upside down ",tolerance/count)
    check(error/count<.087 and tolerance>error*1.86,"same scene")
