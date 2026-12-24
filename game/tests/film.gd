extends Node
## A deterministic, editor-only in-engine tour for Godot Movie Maker.
## Run with --fixed-fps 24 --write-movie ./tour.avi -- --film
const U=preload("res://ui/paper.gd")
var game
var frame:=-1
var start:int
var finished:=false
var marker:Control
var darkness:ColorRect
var final_panel:Control

func run(host):
    game=host
    start=Time.get_ticks_msec()
    darkness=U.fill(game.stage,0,0,1440,810,Color("#123738"))
    darkness.z_index=86
    darkness.modulate.a=1.
    marker=U.panel(game.stage,0,0,23,23,Color("#fff6c6cb"),13,Color("#ba5b2c"),3,3)
    marker.z_index=85
    marker.hide()

func touch(x:float,y:float):
    var ring=U.panel(game.stage,x-22,y-22,44,44,Color("#ffd26b39"),23,Color("#ffe4a1"),4,3)
    ring.z_index=81
    ring.pivot_offset=Vector2(22,22)
    ring.scale=Vector2(.19,.19)
    var t=ring.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    t.tween_property(ring,"scale",Vector2(2.19,2.19),.46)
    t.tween_property(ring,"modulate:a",0.,.28).set_delay(.17)
    t.chain().tween_callback(ring.queue_free)

func scene_cut():
    darkness.modulate.a=0
    var t=darkness.create_tween()
    t.tween_property(darkness,"modulate:a",1.,.275)
    t.tween_property(darkness,"modulate:a",0.,.34)

func postcard():
    final_panel=U.panel(game.stage,76,518,631,207,Color("#113a39ea"),23,Color("#f3d899"),2,6)
    U.text(final_panel,"晴岚小站",26,7,390,111,78,U.CREAM,U.BRUSH)
    U.text(final_panel,"运筹学手记",389,33,214,55,28,U.SUN,U.SERIF)
    U.line(final_panel,40,120,553,Color("#e3c3849a"))
    U.text(final_panel,"第一卷    海风集市    /    4 站   14 封委托   31 步",34,128,568,64,22,U.PAPER,U.BOLD,U.MID)
    U.animate(final_panel,.55,21.)

func cue(m:int,s:int=0):
    game.study(m,s)
    if game.screen.step.kind in ["ledger","tickets"]:game.screen.open_pier()

func _process(dt):
    if not game or finished:return
    frame+=1
    if frame%48==0:print("TOUR ",frame,"  ",game.mode,"   wall ",(Time.get_ticks_msec()-start)*.001)
    if frame<10:darkness.modulate.a=1.-float(frame)/9.
    match frame:
        73:touch(301,680)
        78:game.begin()
        151:touch(1011,605)
        156:
            game.close_popup()
            game.screen.arrive(0)
        225:touch(955,555)
        231:cue(2)
        264:
            touch(317,566)
            game.screen.pier.choose(0,2)
        286:
            touch(651,566)
            game.screen.pier.choose(1,2)
        311:
            touch(440,567)
            game.screen.pier.choose(1,0)
        334:
            touch(870,566)
            game.screen.pier.choose(2,1)
        359:
            touch(1317,566)
            game.screen.pier.choose(3,2)
        396:touch(1223,721)
        400:game.screen.validate()
        465:touch(923,567)
        468:game.screen.advance()
        568:touch(865,355)
        573:cue(3)
        731:touch(1208,723)
        735:game.screen.validate()
        792:touch(437,566)
        797:game.screen.leave()
        818:touch(719,698)
        822:game.map_screen()
        874:touch(885,407)
        878:game.at_stop(2)
        908:touch(922,509)
        912:cue(8)
        945:
            touch(1227,330)
            game.screen.pier.activate(3)
        979:
            touch(429,579)
            game.screen.pier.add_amount("x",1,-1.)
        1005:
            touch(98,579)
            game.screen.pier.add_amount("x",0,-1.)
        1049:touch(139,70)
        1053:game.screen.close_pier()
        1110:scene_cut()
        1117:cue(11,2)
        1226:scene_cut()
        1233:
            game.at_stop(3)
            game.next_letter()
        1316:scene_cut()
        1323:
            game.travel(3)
            game.screen.main_hud.hide()
            game.coast.current=Vector2(18.04,2.567)
            game.coast.camera_dist=11.4
            game.coast.heading=-.185
            game.coast._update_camera(0.,true)
            game.coast.clock=54.45
            game.coast.go_to(3)
            game.coast.target_index=-1
        1353:postcard()
        1440:
            var tw=darkness.create_tween()
            tw.tween_property(darkness,"modulate:a",1.,.78)
        1463:
            finished=true
            for v in game.sound.players.values():v.stop()
            for i in 4:await get_tree().process_frame
            get_tree().quit()
    if frame>=609 and frame<=699:
        var t=clampf((frame-609.)/90.,0.,1.)
        var p=Vector2(1.,1.).lerp(Vector2(3.2,2.6),smoothstep(0.,.37,t))
        p=p.lerp(Vector2(1.,3.),smoothstep(.49,.99,t))
        game.screen.desk.move_point(snappedf(p.x,.1),snappedf(p.y,.1))
        marker.position=Vector2(573,544)+p*Vector2(72,-72)-Vector2(11,11)
        marker.show()
        if frame==699:marker.hide()
    if frame>=1141 and frame<=1204:
        var t=clampf((frame-1141.)/63.,0.,1.)
        var d=lerpf(3.2,3.86,smoothstep(.0,.33,t))
        d=lerpf(d,3.5,smoothstep(.59,.99,t))
        game.screen.desk.refs.slider.value=snappedf(d,.05)
