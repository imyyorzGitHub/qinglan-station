extends SceneTree
## Dry shoes, each of the wet soles, steep sand, a four-footed friend,
## landfall on the second chart, and evaporation as the camera moves.
const Game=preload("res://main.gd")
var g
var t
var cam
var h
var args
var n=0
var fail=0
var step=.04
var prefix=""
func _initialize():call_deferred("run")
func check(ok,why):
    n+=1
    if ok:return
    fail+=1
    if fail<12:push_warning("FAIL "+why)
func frame(at,angle,fov=43.):
    cam.fov=fov
    cam.near=.031
    cam.global_position=at+angle
    cam.look_at(at)
    g.town.kit.distance_models(cam.global_position,g.prefs.quality)
    g.town.read_signs(cam.global_position,at,.0)
    g.contacts.tick(g)
    t.paint(cam.global_position)
func capture(label):
    if prefix.is_empty():return
    RenderingServer.global_shader_parameter_set("girl_position",h.body.global_position)
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    var path="res://../build/%s-%s.png"%[prefix,label]
    check(root.get_texture().get_image().save_png(path)==OK,path)
func verify():
    check(t.trail.size()<=t.LIMIT and t.batch.visible_instance_count<=t.trail.size(),"pool")
    for m in t.trail:
        var p=m.at.origin
        check(p.is_finite() and absf(g.land.floor_y(p.x,p.z)-p.y)<.0001,"floating")
        check(m.at.basis.determinant()>.0002,"singular")
        check(m.id>=0 and m.id<10 and m.hue.r<=.7 and m.hue.r>0.,"mark")
        check(t.now<m.start+m.span,"expired")
func run():
    args=OS.get_cmdline_user_args()
    for f in args:
        if f.begins_with("prefix="):prefix=f.substr(7)
        if f.begins_with("fps="):step=1./float(f.substr(4))
    Engine.time_scale=.000001
    g=Game.new()
    g.test_mode=true
    g.no_input=true
    g.benchmark=true
    g.preview_quality=1 if "normal" in args else 2
    root.add_child(g)
    await g.booted
    await process_frame
    if not g.tread.batch:g.tread.setup(g.town)
    t=g.tread
    h=g.hero
    cam=g.lens.cam
    g.ui.hide()
    g.play()
    g.film.skip()
    for j in 8:g.advance(.042)
    var land=g.land
    var cat=g.pets.cat
    var soles=g.pets.soles
    var unit=1.
    h.warp(land.at(-14.,24.),PI*.5)
    h.halt=.0
    cat.show()
    cat.rotation.y=PI*.5
    g.sands.kid.hide()
    t.reset()
    for j in roundi(2.49/step):
        h.tick(step,Vector2.RIGHT,.0,false)
        cat.position=land.at(h.body.position.x-.229,h.body.position.z+.736)
        var lift=soles.follow(h.actual_speed,step)
        soles.pose(lift.x)
        t.tick(g,step)
    var shoes=0
    var paws=0
    var ids=[]
    for mark in t.trail:
        if mark.id<2:shoes+=1
        if mark.id>=6:paws+=1
        if mark.id not in ids:ids.append(mark.id)
    print("ALONG ",h.body.position," shoes ",shoes," paws ",paws," ids ",ids)
    check(shoes>=5 and 0 in ids and 1 in ids,"boots")
    check(paws>=10 and ids.size()==6,"kitten")
    var p=h.body.position
    frame(p+Vector3(-1.79,.351,.36),Vector3(-2.79,2.106,3.13))
    verify()
    check(t.batch.visible_instance_count>0 and t.pool.visible,"near")
    await capture("follow")
    frame(p+Vector3(-.981,.031,.364),Vector3(-.06,1.713,.839),39.)
    await capture("pairs")
    var mark=t.trail[0]
    frame(mark.at.origin,Vector3(.03,.614,.284))
    await capture("impression")
    for ink in t.trail:
        if ink.id<2:
            frame(ink.at.origin,Vector3(.089,.479,.189))
            await capture("heel")
            break
    frame(Vector3(35.,1.,-25.),Vector3(.03,.876,.525))
    check(not t.pool.visible and t.trail.size()>10,"camera")
    t.now+=25.
    t.paint(p)
    check(t.trail.is_empty() and not t.pool.visible,"tidied")
    t.reset()
    cat.hide()
    h.warp(land.at(-10.,24.8),PI*.5)
    var midair=0
    var leaps=0
    for j in roundi(1.43/step):
        if j==2:h.jump()
        var before=t.fallen
        h.tick(step,Vector2.RIGHT,.0,true)
        t.tick(g,step)
        if not h.grounded:
            midair+=1
            check(t.fallen==before,"midair")
        if h.dipped:
            leaps+=1
            check(t.fallen>before,"heel meeting the beach")
    check(midair>=3 and leaps==1 and t.fallen>=2,"landing")
    print("JUMP airborne ",midair," marks ",t.fallen)
    verify()
    t.reset()
    var shop=land.at(-1.59,2.01)
    p=land.at(3.1,33.)
    for pt in [shop,p]:
        t.stamp(g,0,pt,Vector3.BACK,unit)
    check(t.fallen==0,"dry")
    p=land.at(27.,114.)
    for j in t.LIMIT+25:
        t.now+=.018
        var loc=land.at(p.x+(j%25)*.089,p.z+floor(j/25.)*.193)
        t.stamp(g,j%10,loc,Vector3.BACK,unit)
    print("ISLAND ",t.fallen," of ",t.LIMIT+25)
    check(t.fallen>=t.LIMIT+10 and t.trail.size()==t.LIMIT,"second chart")
    verify()
    t.reset()
    g.rain.build()
    g.rain.damp=.86
    g.rain.wet.sync(.0,.86)
    g.rain.rays()
    var lane=land.at(-4.51,1.41)
    check(t.wet(g,lane),"little pool")
    t.stamp(g,0,lane,Vector3.RIGHT,unit)
    check(t.fallen==0 and t.sole[0]>.99 and t.sole[1]<.01,"different soles")
    var dock=land.at(3.078,31.909)
    t.now+=.4
    for j in 2:t.stamp(g,j,dock+Vector3.RIGHT*.29*j,Vector3.BACK,unit)
    check(t.fallen==1,"damp left on the wharf")
    t.reset()
    for j in 2:t.stamp(g,j,lane+Vector3.BACK*(.1 if j==0 else -.1),Vector3.BACK,unit)
    t.now+=.15
    var before=1.
    for j in 12:
        var pt=land.at(-3.15+j*.312,1.39+(.104 if j%2==0 else -.104))
        t.now+=.194
        var prior=t.fallen
        t.stamp(g,j%2,pt,Vector3.RIGHT,unit)
        if prior==t.fallen:continue
        var ink=t.trail.back().hue.r
        check(ink<=before+.001,"transfer")
        before=ink
    frame(land.at(-1.87,1.37),Vector3(.13,3.65,2.36),47.)
    check(t.fallen>=6,"wet road")
    await capture("damp")
    print("DAMP ",t.fallen," last ",before)
    verify()
    # Leave the town puddle under ordinary walking physics. The damp
    # charge must be depleted piecemeal, including around a corner.
    t.reset()
    h.warp(land.at(-4.894,1.421),PI*.5)
    h.halt=.0
    for j in roundi(.83/step):
        h.tick(step,Vector2.ZERO,.0)
        t.tick(g,step)
    check(t.sole[0]>.94 and t.sole[1]>.94 and t.trail.is_empty(),"soaked before walking")
    for j in roundi(1.65/step):
        h.tick(step,Vector2.RIGHT,.0)
        t.tick(g,step)
    print("WALK ",t.fallen," to ",h.body.position," wet ",t.sole[0]," ",t.sole[1])
    check(t.fallen>=2,"wet soles leave by road")
    frame(land.at(-1.79,1.37),Vector3(-1.439,1.98,2.36),48.)
    await capture("boots")
    verify()
    g.sync()
    check(t.sole[0]==.0 and t.trail.is_empty() and t.fallen==0 and not t.pool.visible,"clean next morning")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    print("SOLEPRINTS ",n," checks ",fail," problems")
    quit(1 if fail else 0)
