extends Node
const U=preload("res://ui/paper.gd")
const J=preload("res://core/journal.gd")
const Book=preload("res://lessons/book.gd")
const SOUND=preload("res://core/sound.gd")
const WORLD=preload("res://world/coast.gd")
const Home=preload("res://ui/home.gd")
const Travel=preload("res://ui/travel.gd")
const Route=preload("res://ui/route.gd")
const Workbook=preload("res://ui/workbook.gd")
const Popups=preload("res://ui/popups.gd")
var book:Array=Book.make()
var journal=J.new()
var coast:WORLD
var sound:SOUND
var layer:CanvasLayer
var stage:Control
var screen
var mode:="title"
var from_title:=true
var modal
var veil:ColorRect
var toasty:Control
var save_timer:=0.0
var portrait:Control
var test_mode:=false
var ready_to_play:=false
var last_stop:=0
var origin:="title"
var cpu_view:SubViewport
var cpu_surface:TextureRect

func setup_world():
    var cpu:=false
    if OS.has_feature("web"):
        cpu=bool(JavaScriptBridge.eval("!!window.qinglanSoftware",true))
    elif DisplayServer.get_name()!="headless":
        var gpu:=RenderingServer.get_video_adapter_name().to_lower()
        cpu=("llvmpipe" in gpu or "swiftshader" in gpu or "softpipe" in gpu) and not test_mode and not OS.get_cmdline_user_args().has("--full")
    if OS.get_cmdline_user_args().has("--cached"):cpu=true
    coast=WORLD.new()
    if cpu:
        cpu_view=SubViewport.new()
        cpu_view.own_world_3d=true
        cpu_view.render_target_update_mode=SubViewport.UPDATE_ONCE
        cpu_view.handle_input_locally=false
        add_child(cpu_view)
        cpu_surface=TextureRect.new()
        cpu_surface.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
        cpu_surface.texture=cpu_view.get_texture()
        cpu_surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
        add_child(cpu_surface)
        cpu_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        coast.cached=cpu_view
        fit_cpu_view()
        cpu_view.add_child(coast)
    else:add_child(coast)
    coast.reached.connect(walked_in)

func fit_cpu_view():
    if not cpu_view:return
    var dims=get_viewport().get_visible_rect().size
    var desired=960. if mode=="walk" or journal.prefs.lite else 1360.
    var scale_factor=minf(desired/dims.x,get_viewport().get_screen_transform().get_scale().x)
    cpu_view.size=Vector2i((dims*scale_factor).round().max(Vector2(128,72)))
    coast.render_scale=Vector2(cpu_view.size)/dims
    cpu_view.render_target_update_mode=SubViewport.UPDATE_ONCE

func _ready():
    U.fonts()
    var recording:=OS.has_feature("editor") and OS.get_cmdline_user_args().has("--film")
    test_mode=OS.has_feature("editor") and (OS.get_cmdline_user_args().has("--test") or recording)
    journal.disabled=test_mode
    journal.open(book)
    setup_world()
    sound=SOUND.new()
    add_child(sound)
    sound.setup(journal.prefs)
    if not OS.has_feature("web") and DisplayServer.get_name()!="headless":sound.unlock()
    layer=CanvasLayer.new()
    layer.layer=3
    add_child(layer)
    veil=ColorRect.new()
    layer.add_child(veil)
    veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
    stage=U.node(layer)
    get_viewport().size_changed.connect(reframe)
    reframe()
    apply_settings()
    reflect()
    home()
    ready_to_play=true
    if OS.has_feature("web"):start_web()
    if journal.backup_loaded:toast("已从备用存档恢复旅程。")
    if test_mode:
        var QA=load("res://tests/film.gd" if recording else "res://tests/playthrough.gd")
        if QA:
            var runner=QA.new()
            add_child(runner)
            runner.call_deferred("run",self)

func start_web():
    await RenderingServer.frame_post_draw
    JavaScriptBridge.eval("window.qinglanReady && window.qinglanReady()",true)

func reframe():
    fit_cpu_view()
    var size:=get_viewport().get_visible_rect().size
    stage.position=((size-Vector2(1440,810))*.5).round()
    if is_instance_valid(portrait):
        portrait.queue_free()
        portrait=null
    if size.y>size.x:
        portrait=U.panel(layer,0,0,size.x,size.y,Color("#123d42f4"))
        portrait.z_index=50
        portrait.mouse_filter=Control.MOUSE_FILTER_STOP
        U.stamp(portrait,1,(size.x-450)/2,size.y*.42-380,450,450)
        U.text(portrait,"晴岚小站",0,size.y*.42+84,size.x,150,111,U.PAPER,U.BRUSH,U.MID)
        U.text(portrait,"请将屏幕转到横向，展开小镇地图",0,size.y*.42+273,size.x,108,46,U.SUN,U.BOLD,U.MID)

func switch_to(next_mode:String,ui:Control):
    if is_instance_valid(modal):close_popup()
    if is_instance_valid(toasty):
        toasty.queue_free()
        toasty=null
    if is_instance_valid(screen):
        stage.remove_child(screen)
        screen.queue_free()
    mode=next_mode
    screen=ui
    U.place(stage,screen,0,0,1440,810)
    screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
    coast.can_walk=mode=="walk"
    coast.title=mode=="title"
    coast.focus=-1
    coast.stop()
    coast.target_index=-1
    # Pause the outdoor set while reading or solving.
    var pause_world=mode in ["study","log","map"]
    coast.visible=not pause_world
    coast.set_process(not pause_world)
    if cpu_view:
        if pause_world:
            cpu_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
        else:
            fit_cpu_view()
            coast.redraw_scene()
            coast.detail(not journal.prefs.lite,mode=="walk")
        cpu_surface.visible=not pause_world
    sound.duck(mode in ["study","log"])
    veil.color=Color("#102f36bb") if pause_world else (Color("#0d232c26") if mode=="stop" else U.CLEAR)
    if mode=="study":veil.color=Color("#0d363ce5")

func home():
    from_title=true
    switch_to("title",Home.new())
    coast.current=Vector2(-4.37,4.08)
    coast.courier.rotation.y=2.64
    coast.heading=0.
    coast._update_camera(0,true)
    screen.build(self)

func begin():
    sound.unlock()
    sfx("bell")
    if not journal.begun:
        journal.begun=true
        journal.write()
        travel()
        welcome()
    else:
        travel()
        if journal.current(journal.last)>0 or journal.draft.has(journal.key(journal.last,journal.current(journal.last))):
            study(journal.last)
        elif journal.total()==book.size():finish_postcard()
        else:toast("旅程已恢复。点信封接委托，按 M 打开地图。")

func travel(index:int=-1,walk_to:=false):
    var was_title:=from_title
    var warm=mode=="stop" or mode=="study"
    from_title=false
    journal.begun=true
    switch_to("walk",Travel.new())
    if was_title or not warm:coast.current=coast.restrict_pos(journal.position)
    if index>=0:coast.go_to(index,not walk_to)
    if not warm or was_title:coast._update_camera(0,true)
    screen.build(self)
    journal.position=coast.current
    journal.write()

func walked_in(i:int):
    if mode=="walk" and not is_instance_valid(modal):at_stop(i)

func at_stop(i:int):
    from_title=false
    journal.begun=true
    last_stop=i
    var oldmode=mode
    switch_to("stop",Route.new())
    if oldmode!="walk" or coast.current.distance_to(coast.DOORS[i])>3.9:coast.go_to(i,true)
    journal.position=coast.current
    journal.write()
    coast.focus=i
    coast.heading=0.
    coast.courier.rotation.y=PI
    coast._update_camera(0,oldmode!="walk")
    screen.stop_view(self,i)
    sfx("letter")

func map_screen():
    if mode=="walk":journal.position=coast.current
    if mode not in ["log","map"]:origin=mode
    switch_to("map",Route.new())
    screen.map_view(self)
    sfx("letter")

func log_screen():
    if mode=="walk":journal.position=coast.current
    if mode not in ["log","map"]:origin=mode
    switch_to("log",Route.new())
    screen.log_view(self,book[journal.last].site)
    sfx("letter")

func return_main():
    if from_title:home()
    elif mode in ["log","map"] and origin=="stop":at_stop(last_stop)
    else:travel()

func study(m:int,part:int=-1):
    from_title=false
    last_stop=book[m].site
    switch_to("study",Workbook.new())
    coast.go_to(last_stop,true)
    journal.position=coast.current
    screen.build(self,m,journal.current(m) if part<0 else part)
    sfx("letter")

func reflect():
    if is_instance_valid(coast):coast.set_stamps(journal,Book.RANGES)

func sfx(key:String):
    sound.effect(key)

func popup():
    if is_instance_valid(modal):close_popup()
    modal=Popups.new()
    U.place(stage,modal,0,0,1440,810)
    modal.create(self)
    coast.can_walk=false
    coast.stop()
    if mode=="walk":
        screen.moving=false
        screen.drag=false
        if screen.grip:screen.grip.position=Vector2(47,47)
    sfx("letter")
    return modal

func close_popup():
    if is_instance_valid(modal):
        stage.remove_child(modal)
        modal.queue_free()
        modal=null
    coast.can_walk=mode=="walk"

func settings():popup().settings()
func reference(m:int):popup().reference(m)
func welcome():popup().welcome()
func next_letter():popup().letter()
func finish_postcard():popup().ending()
func neighbour(i:int):popup().cat(i)
func apply_settings():
    sound.apply(false)
    coast.lessen(journal.prefs.reduced)
    var lite:bool=journal.prefs.lite
    coast.sun.shadow_enabled=not lite and not cpu_view
    get_viewport().msaa_3d=Viewport.MSAA_DISABLED if lite or cpu_view else Viewport.MSAA_2X
    get_viewport().scaling_3d_scale=.73 if lite and not cpu_view else 1.
    fit_cpu_view()
    coast.detail(not lite,mode=="walk")
    coast.redraw_scene()

func mute():
    journal.prefs.sound=not journal.prefs.sound
    journal.write()
    sound.apply()
    if mode=="title":home()
    toast("声音已开启" if journal.prefs.sound else "静音")

func toast(msg:String,sec:float=2.5):
    if is_instance_valid(toasty):toasty.queue_free()
    toasty=U.panel(stage,377,99,686,62,Color("#103f3aef"),23,Color("#d8ba75"),1,5)
    U.text(toasty,msg,14,0,658,60,18,U.PAPER,U.BOLD,U.MID)
    var tw=toasty.create_tween()
    tw.tween_interval(sec)
    tw.tween_property(toasty,"modulate:a",0.,.25)
    tw.tween_callback(toasty.queue_free)

func _process(dt:float):
    if not ready_to_play or mode!="walk":return
    save_timer+=dt
    if save_timer>2.:
        save_timer=0.
        if coast.current.distance_to(journal.position)>.2:
            journal.position=coast.current
            journal.write()

func _input(event):
    if not ready_to_play:return
    if event is InputEventMouseButton and event.pressed or event is InputEventKey and event.pressed or event is InputEventScreenTouch and event.pressed:sound.unlock()
    if event is InputEventMouseButton and not event.pressed and mode=="walk":
        if event.button_index==MOUSE_BUTTON_LEFT:
            screen.moving=false
            coast.pad=Vector2.ZERO
            if screen.grip:screen.grip.position=Vector2(47,47)
        elif event.button_index==MOUSE_BUTTON_RIGHT:screen.drag=false
    if not event is InputEventKey or not event.pressed or event.echo:return
    var handled:=false
    if is_instance_valid(modal):
        if event.keycode==KEY_ESCAPE:
            close_popup()
            handled=true
    elif mode=="study":handled=screen.handle(event)
    elif screen.has_method("key_event") and screen.key_event(event):handled=true
    elif event.keycode==KEY_M:
        if mode=="map":return_main()
        else:map_screen()
        handled=true
    elif event.keycode==KEY_J:
        if mode=="log":return_main()
        else:log_screen()
        handled=true
    elif event.keycode==KEY_ESCAPE and mode=="title":
        settings()
        handled=true
    if handled:get_viewport().set_input_as_handled()

func _unhandled_input(event):
    if mode=="walk" and is_instance_valid(screen) and not is_instance_valid(modal):
        screen.pointer(event)

func _notification(what):
    if not ready_to_play or test_mode:return
    if what==NOTIFICATION_WM_CLOSE_REQUEST or what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
        if mode=="walk":
            journal.position=coast.current
            coast.stop()
        journal.write()
