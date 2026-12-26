extends "res://tests/gauge.gd"
## Lift from a rooftop post current, bank right, and furl on release.
const Game=preload("res://main.gd")
var g
var h
var f
var p
var prefix="flight"
var calls=0
var bad=0
func check(ok,key):
    calls+=1
    if not ok:
        printerr("FAIL ",key)
        bad+=1
func spend(t):
    for i in ceili(t/step):g.advance(step)
func shot(label,offset=null,focus=null,view=.0):
    if DisplayServer.get_name()=="headless" or not ("all" in flags or label in flags):return
    var lens=eye.cam
    var start=lens.transform
    var fov=lens.fov
    if offset!=null:
        var target=p.stage+focus
        lens.position=target+offset
        lens.fov=view
        lens.look_at(target)
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("res://../build/"+prefix+"-"+label+".png")
    lens.transform=start
    lens.fov=fov
func shoot(i):
    var label="f"+str(i)
    await shot(label)
    var facing=x.global_transform.basis
    var gaze=x.global_transform*Vector3(.04,1.213,.019)-p.stage
    var grip=x.global_transform*point-p.stage
    await shot(label+"a",facing*Vector3(1.139,.412,2.931),gaze,46.)
    await shot(label+"b",facing*Vector3(.337,.036,.481),grip,38.)
    await shot(label+"c",facing*Vector3(-.139,.33,3.17),gaze,46.)
    await shot(label+"d",facing*Vector3(3.52,.48,.111),gaze,42.)
    await shot(label+"e",facing*Vector3(-.2,2.738,-1.986),gaze+Vector3.UP*.527,46.)
func run():
    flags=OS.get_cmdline_user_args()
    for opt in flags:
        if opt.begins_with("prefix="):prefix=opt.substr(7)
        if opt.begins_with("fps="):step=1./float(opt.substr(4))
    g=Game.new()
    g.test_mode=true
    g.benchmark=true
    g.no_input=true
    g.saving_disabled=true
    root.add_child(g)
    await g.booted
    await process_frame
    g.play()
    g.film.skip()
    h=g.hands
    f=g.film
    p=f.porch
    b=g.book
    hero=g.hero
    x=hero.body
    eye=g.lens
    b.delivered=true
    g.prefs.reduced="reduced" in flags
    b.clothes=2 if "sailor" in flags else 1 if "apron" in flags else 0
    if b.clothes:g.loft.chest.restore(g)
    g.restore_cargo()
    g.moments.clear()
    var seed=1
    if "hill" in flags:seed=0
    if "grove" in flags:seed=2
    var origin=g.air.source(seed)
    var yaw=g.air.path_yaw(seed)
    hero.warp(origin,yaw+PI)
    g.field(yaw,.0)
    if "blue" in flags or "lemon" in flags:b.letters.append_array([5,6,7])
    hero.change_umbrella("blue" in flags,"lemon" in flags)
    cover=hero.umbrella
    h.hidden=true
    eye.can_drift=false
    spend(.592)
    print("Testing ",cover.name," at ",x.position," yaw ",x.rotation.y)
    h.keys[KEY_SPACE]=true
    h.press(KEY_SPACE)
    var next=0
    var n=ceili(3.125/step)
    for j in n:
        var t=j*step
        if t>1.268:h.stick=Vector2.UP
        if t>1.522:h.stick=Vector2.RIGHT
        if t>1.694:h.stick=Vector2.UP
        if t>1.893:
            h.stick=Vector2.ZERO
            h.keys.erase(KEY_SPACE)
        if "again" in flags and t>2.06 and t<2.4:h.keys[KEY_SPACE]=true
        g.advance(step)
        local_time+=step
        record(j)
        if t+.00001>=next/30.:
            await shoot(next)
            next=floori((t+step)*30.+.0001)
    h.keys.clear()
    print("WIND samples ",sample_count,"  wrist %.1f°  off-axis %.2fmm  twist %.1f°  hat %.1fmm  peak speed %.2fm/s  swing %.2frad/s"%[elbow,grip_error*1000.,rad_to_deg(farthest),hat_gap*1000.,high_speed,hard_stop])
    print("CLEAR cloth %.1fmm • shaft %.1fmm • stretch %.4fmm"%[canvas_gap*1000.,flutter_gap*1000.,stern*1000.])
    print("Peaks ",stats)
    check(sample_count>6,"left the ground")
    check(sound_frame(),"fabric and shaft clear the straw hat")
    check(secure_grip(),"fingers follow the leather grip")
    check(high_speed<8.3 and hard_stop<7.3,"wrist and mast speed")
    check(not hero.do_glide and not cover.visible,"put away")
    g.sound.stop_all()
    print("BELLOWS ",calls," checks ",bad," failures")
    quit(1 if bad else 0)
