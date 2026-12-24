extends Control
const U=preload("res://ui/paper.gd")
const Book=preload("res://lessons/book.gd")
var app
var coast
var portals:=[]
var cats:=[]
var cat_pos:=[Vector2(-12.619,-.016),Vector2(6.142,-.036),Vector2(25.36,.886)]
var near:=-1
var action:Control
var action_label:Label
var help:Label
var nav:Control
var main_hud:Control
var side_buttons:=[]
var timer:=0.
var auto:=false
var photomode:=false
var photo_button:Button
var drag:=false
var drag_origin:=Vector2.ZERO
var active:=false
var joystick:Control
var grip:Control
var moving:=false
var current_place:Label
var details:Label
var target_i:int
var target_panel:Panel

func build(game):
    app=game
    coast=app.coast
    target_i=app.journal.next_open(app.book)
    main_hud=U.node(self)
    U.fade(main_hud,-1400,650,4240,250,U.CLEAR,Color("#1a33349e"))
    U.fade(main_hud,-1400,-24,4240,207,Color("#14364d67"),U.CLEAR)
    var badge=U.panel(main_hud,37,30,334,87,Color("#113d3ee8"),20,Color("#f3e1acba"),1,4)
    U.icon(badge,"pin",18,16,30,U.SUN)
    current_place=U.text(badge,"海风小径",56,8,189,38,23,U.PAPER,U.SERIF)
    U.text(badge,"%02d / %d"%[app.journal.total(),app.book.size()],208,12,105,31,19,U.SUN,U.BOLD,U.RIGHT)
    details=U.text(badge,"",23,45,296,33,16,Color("#d9ebdf"))
    target_panel=badge
    var buttons=[["book","手记",func():app.log_screen()],["map","地图",func():app.map_screen()]]
    for i in buttons.size():
        U.button(main_hud,buttons[i][1],1044+129*i,35,117,56,buttons[i][2],"milk",18,buttons[i][0],28)
    U.circle(main_hud,"gear",1306,35,56,func():app.settings(),"glass","设置  Esc")
    for i in 4:
        var b=U.button(main_hud,"",0,0,185,56,arrive.bind(i),"glass",18,"",28)
        b.name="Stop%d"%i
        var done=app.journal.count(Book.RANGES[i])==Book.RANGES[i].size()
        U.icon(b,"ring" if done else "mail",17,15,26,U.SUN)
        U.text(b,Book.STOPS[i],51,0,117,54,20,U.CREAM,U.BOLD,U.MID)
        var diamond=U.panel(b,85,46,15,15,Color("#153e3d"),2)
        diamond.rotation=PI/4
        diamond.mouse_filter=Control.MOUSE_FILTER_IGNORE
        portals.append(b)
    for i in 3:
        var b=U.circle(main_hud,"leaf",0,0,38,func():app.neighbour(i),"milk","听听小猫的提示")
        b.name="Neighbour%d"%i
        cats.append(b)
    nav=U.node(main_hud)
    for i in 2:
        var cb=func():next_to(-1 if i==0 else 1)
        var p=U.button(nav,"",39 if i==0 else 1218,391,183,54,cb,"glass",18,"",27)
        U.icon(p,"back" if i==0 else "arrow",16 if i==0 else 139,14,25,U.SUN)
        U.text(p,"",42 if i==0 else 8,0,132,53,18,U.CREAM,U.BOLD,U.MID)
        side_buttons.append(p)
    action=U.button(main_hud,"",563,661,314,64,interact,"milk",22,"",32)
    U.panel(action,17,11,42,42,U.DEEP,13)
    U.text(action,"E",17,11,42,42,21,U.CREAM,U.BOLD,U.MID)
    action_label=U.text(action,"打开委托",63,0,202,64,21,U.MOSS,U.BOLD,U.MID)
    U.icon(action,"go",262,20,24,U.MOSS)
    help=U.text(main_hud,"",204,737,1030,45,18,U.CREAM,U.BOLD,U.MID)
    U.shadow(help,.93,1,2,4)
    photo_button=U.circle(main_hud,"photo",1340,715,53,toggle_photo,"glass","隐藏界面  P")
    active=OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
    if active:
        joystick=U.panel(main_hud,62,592,154,154,Color("#fff5d542"),77,Color("#fffbe8ad"),2)
        grip=U.panel(joystick,47,47,60,60,Color("#fffae5d9"),30,Color("#e4cd89"),2)
    _process(0.0)

func arrive(i:int):
    if app.modal!=null or photomode:return
    if coast.current.distance_to(coast.DOORS[i])<3.85:
        app.at_stop(i)
        return
    coast.go_to(i)
    app.sfx("letter")
    auto=true

func neighbour_index(dir:int)->int:
    var x:float=coast.current.x
    var idx:=-1
    var distance:=100.0
    for i in 4:
        var diff:float=coast.DOORS[i].x-x
        if diff*dir>3.0 and absf(diff)<distance:
            idx=i
            distance=absf(diff)
    return idx
func next_to(dir:int):
    var idx:=neighbour_index(dir)
    if idx>=0:arrive(idx)

func interact():
    if coast.has_dest and coast.target_index>=0:app.at_stop(coast.target_index)
    elif near>=0:app.at_stop(near)
    else:arrive(app.book[target_i].site)

func toggle_photo():
    photomode=not photomode
    main_hud.visible=not photomode
    if photomode:
        coast.stop()
        app.toast("取景中　按 P、Esc 或轻点画面返回",1.8)

func _process(dt):
    if app==null or app.screen!=self or photomode:return
    timer+=dt
    near=coast.nearest()
    var walking=coast.has_dest and coast.target_index>=0
    current_place.text=Book.STOPS[near] if near>=0 else "海风小径"
    if walking:details.text="正在走向 "+Book.STOPS[coast.target_index]
    elif app.journal.total()==app.book.size():details.text="邮戳已集齐，打开手记查看回执"
    else:details.text="下一封   %02d   %s"%[target_i+1,app.book[target_i].name]
    for i in 4:
        var pos:Vector2=coast.DOORS[i]
        var point:Vector2=local_point(coast.xyz(pos,3.22 if i==3 else 3.11))
        var b:Control=portals[i]
        b.visible=point.x>120 and point.x<1320 and absf(pos.x-coast.current.x)<9.35
        if b.visible:
            b.position=Vector2(point.x-92,clampf(point.y-60.,132.,414.)+ (sin(timer*2.4+i)*3. if not app.journal.prefs.reduced else 0.))
    for i in 2:
        var button:Button=side_buttons[i]
        var id:=neighbour_index(-1 if i==0 else 1)
        button.visible=id>=0 and not portals[id].visible
        if button.visible:button.get_child(1).text=Book.STOPS[id]
    for i in 3:
        var p:Vector2=cat_pos[i]
        var pos:=local_point(coast.xyz(p,.996))
        cats[i].visible=absf(coast.current.x-p.x)<6.97 and not app.journal.cats.has(str(i)) and pos.x>125 and pos.x<1315
        cats[i].position=pos-Vector2(19,19)
    action.visible=near>=0 or walking
    if walking:
        action_label.text="直接抵达"
    elif near>=0:
        action_label.text="进入"+Book.STOPS[near]
    if not active:
        help.text="WASD 或点地面行走       E 互动       M 地图       右键转向       滚轮缩放"
    else:help.text="拖动摇杆行走    ·    点信封接委托    ·    点两侧箭头前往下一站"
    if walking:help.text="正在前往"+Book.STOPS[coast.target_index]+"，可用移动键或点地面取消。"

func local_point(world:Vector3)->Vector2:
    return coast.camera.unproject_position(world)/coast.render_scale-global_position

func key_event(e:InputEventKey)->bool:
    if e.keycode==KEY_P or (e.keycode==KEY_ESCAPE and photomode):
        toggle_photo()
        return true
    if photomode:return false
    match e.keycode:
        KEY_E:interact()
        KEY_Q:next_to(-1)
        KEY_R:next_to(1)
        KEY_ESCAPE:app.settings()
        KEY_F:coast.heading=0;coast.camera_dist=9.45
        _:return false
    return true

func pointer(event):
    if event is InputEventMouseButton:
        if photomode and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
            toggle_photo()
            return
        if event.button_index==MOUSE_BUTTON_RIGHT:drag=event.pressed
        elif event.button_index==MOUSE_BUTTON_LEFT:
            if not event.pressed:
                moving=false
                coast.pad=Vector2.ZERO
                if grip:grip.position=Vector2(47,47)
            elif active and joystick.get_global_rect().has_point(event.position):
                moving=true
                pad_move(event.position)
            else:coast.pick_ground(event.position)
        if event.button_index==MOUSE_BUTTON_WHEEL_UP:coast.camera_dist=maxf(5.23,coast.camera_dist-.63)
        if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:coast.camera_dist=minf(12.7,coast.camera_dist+.63)
    elif event is InputEventMouseMotion:
        if not event.button_mask & MOUSE_BUTTON_MASK_RIGHT:drag=false
        if drag:coast.heading=clampf(coast.heading-event.relative.x*.0035,-.75,.75)
        if moving:pad_move(event.position)

func pad_move(point:Vector2):
    coast.pad=((point-joystick.global_position-Vector2(77,77))/51.).limit_length(1.)
    grip.position=Vector2(47,47)+coast.pad*46.
