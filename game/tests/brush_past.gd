extends "res://tests/shoreprint.gd"
## Cross a flower patch by the river, then jump over it. Inspect both
## the moving soles and the heads long after the boot has gone.
var grass
var meadow
var stage
var direction
var side
func view(tag,focus,eye,degrees=39.):
    if prefix=="" or ("all" not in args and tag not in args):return
    frame(focus,eye,degrees)
    await capture(tag)
    if "report" in args:
        print("At ",tag," primitives ",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))," in ",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
func xyz(p):
    return Vector3(p.x,p.y,p.z)
func timetable():
    for track in grass.tracks:
        var out=grass.path.duplicate()
        var origin=Vector3(-.105,1.6,.91)
        var velocity=Vector3(5.,.4,.333)
        var clock=.0
        var at=origin
        for i in ceili(1.12/step):
            track.record(out,at,clock,step,false)
            for j in track.ages.size():
                var old_point=origin+velocity*maxf(.0,clock-track.ages[j])
                var marker=out[track.first+j]
                check(xyz(marker).distance_to(old_point)<.000012,"same track at a different display rate")
                if j>0:check(marker.w<out[track.first+j-1].w,"less weight after passing")
            clock+=step
            at=origin+velocity*clock
        for j in ceili(.852/step):
            track.record(out,at,clock,step,false)
            clock+=step
        check(track.soles.size()==2,"two ends of the long wait")
        check(xyz(out[track.first+track.ages.size()-1]).is_equal_approx(at),"no old print")
        at+=Vector3(4.,0.,.3)
        track.record(out,at,clock,step,false)
        check(track.soles.size()==1 and track.previous.is_equal_approx(at),"cut after warp")
        track.record(out,Vector3.INF,clock+step,step,false)
        check(out[track.first].w==0. and track.soles.is_empty(),"hidden")
    grass.reset()

var high=.0
var projected=0
func verify_flight():
    var petals=grass.petals
    check(petals.falling.size()<=petals.COUNT and petals.batch.visible_instance_count==petals.falling.size(),"bounded petals")
    for part in petals.falling:
        check(part.pos.is_finite() and part.velocity.is_finite(),"position")
        check(absf(part.pose.determinant()-1.)<.0001,"spin remains rigid")
        var gap=part.pos.y-g.land.height(part.pos.x,part.pos.z)
        if part.rest>=.0:
            check(gap>.0 and gap<.03,"rest")
            projected+=1
        high=maxf(high,gap)
    for k in grass.path.size():check(grass.path[k].is_finite(),"finite footprint")

func empty_field():
    var petals=grass.petals
    var before=petals.issued
    for i in ceili(3.74/step):
        grass.tick(g,step)
        verify_flight()
    check(before==petals.issued and not petals.petals.visible and petals.falling.is_empty(),"restored after a wait")
    check(petals.recent.is_empty(),"bloom ready again")
    for j in 5:check(xyz(grass.path[j]).is_equal_approx(h.body.position),"resting")

func leap():
    grass.reset()
    h.warp(stage,atan2(direction.x,direction.z))
    h.halt=.0
    h.tick(step,Vector2.ZERO,.0)
    grass.tick(g,step)
    h.jump()
    var meets=0
    var clear=.0
    var total=0
    for i in ceili(1.31/step):
        h.tick(step,Vector2.ZERO,.0)
        grass.tick(g,step)
        if not h.grounded:
            check(grass.petals.issued==0,"a leap passes above the flowers")
            clear=maxf(clear,grass.path[0].y-stage.y)
            total+=1
        if h.dipped:
            meets+=1
            await view("floor",stage+Vector3.UP*.612,side*2.56+direction*1.72+Vector3.UP*.447)
        if meets and total and (i-total)*step<.27 and (i+1-total)*step>=.27:
            await view("lift",stage+Vector3.UP*.853,side*2.637+direction*1.442+Vector3.UP*.117)
        verify_flight()
    print("Leaping ",clear," m, ",total," frames in the air, landing ",grass.petals.issued)
    check(clear>.768 and meets==1,"clears the patch")
    if "reduced" not in args and "plain" not in args and "--software" not in args:
        check(grass.petals.issued==4,"one soft landing")
    empty_field()

func companions():
    var mom=g.crowd.where("lan")
    var cat=g.pets.cat
    var legs=g.pets.soles
    var land=g.land
    var back=g.mode
    g.mode="stroll"
    grass.reset()
    h.warp(stage+side*4.)
    mom.show()
    mom.sk.show()
    cat.show()
    cat.rotation.y=atan2(direction.x,direction.z)
    mom.rotation.y=cat.rotation.y
    cam.global_position=stage+Vector3.UP*1.08+side*3.
    var seen=false
    var at=.0
    for j in ceili(1.39/step):
        var p=stage+direction*(2.234*at-1.528)
        var a=p-side*.46-direction*.154
        var b=p+side*.343+direction*.284
        mom.position=land.at(a.x,a.z)
        mom.tick(step,2.234)
        cat.position=land.at(b.x,b.z)
        var lift=legs.follow(2.234,step)
        g.pets.back.position.y=.207+lift.x
        g.pets.back.rotation=Vector3(lift.y,.0,lift.z)
        legs.pose(lift.x)
        grass.tick(g,step)
        check(xyz(grass.path[5]).distance_to(mom.position)<.0001,"companion in own space")
        check(xyz(grass.path[9]).distance_to(cat.position)<.0001,"kitten in own space")
        verify_flight()
        if at>=.662 and not seen:
            seen=true
            await view("shared",stage+Vector3.UP*.309,side*2.304+direction*.477+Vector3.UP*.214)
            await view("company",stage+Vector3.UP*.761,side*2.616+direction*1.641+Vector3.UP*.267)
        at+=step
    check(grass.path[9].w<grass.path[5].w,"light paws")
    var kettle=grass.petals
    print("Shared ",kettle.issued," petals")
    if not g.prefs.reduced and "--software" not in args:check(kettle.issued>=2,"another path")
    legs.rest()
    mom.hide()
    grass.tick(g,step)
    check(grass.path[9].w==.0 and grass.path[5].w==.0,"up in arms")
    cat.hide()
    g.mode=back

func stride(walk):
    if "street" in args:
        g.hands.stick=walk.rotated(g.lens.yaw)
        g.hands.sprint_touch=true
        g.advance(step)
    else:
        h.tick(step,walk,.0,true)
        grass.tick(g,step)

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
    g.preview_quality=0 if "plain" in args or "--software" in args else 2
    root.add_child(g)
    await g.booted
    await process_frame
    g.prefs.reduced="reduced" in args
    if not g.tread.batch:g.tread.setup(g.town)
    t=g.tread
    h=g.hero
    cam=g.lens.cam
    g.ui.hide()
    g.play()
    g.film.skip()
    for j in 9:g.advance(.044)
    meadow=g.town.meadow
    grass=g.grass
    if not grass.meadow:grass.setup(meadow)
    if "report" in args:
        for id in [0,3,4,5]:
            var data=meadow.library[id].surface_get_arrays(0)
            print("Mesh ",id," vertices ",data[Mesh.ARRAY_VERTEX].size()," triangles ",data[Mesh.ARRAY_INDEX].size()/3)
    timetable()
    var land=g.land
    var cat=g.pets.cat
    cat.hide()
    h.halt=.0
    h.focus=Vector3.ZERO
    if "delivery" not in args:
        h.body.carry_object()
        g.book.delivered=true
    else:check(h.body.desired_load,"out with Granny's bread")
    g.sands.kid.hide()
    var xz=Vector2(-.382683,.92388)
    stage=land.at(6.71,12.6)
    if "isle" in args:stage=land.at(23.984,117.579)
    if "lane" in args:
        stage=land.at(1.31142,-1.75858)
        xz=Vector2(-.70710678,.70710678)
    if "poppy" in args:
        stage=land.at(-14.11,4.7)
        xz=Vector2.RIGHT
    if "orchard" in args:
        stage=land.at(8.31346,5.41522)
        xz=Vector2(-.92388,.382683)
    if "reverse" in args:xz=-xz
    direction=Vector3(xz.x,.0,xz.y).normalized()
    side=direction.cross(Vector3.UP)
    var origin=stage-2.57*direction
    h.warp(land.at(origin.x,origin.z),atan2(direction.x,direction.z))
    g.lens.snap_angle(atan2(-direction.x,-direction.z),.221,4.33)
    g.lens.pursuit(.0)
    cam.global_position=h.body.global_position+Vector3.UP*1.63+side*3.
    var walk=Vector2(direction.x,direction.z)
    for j in ceili(.67/step):
        h.tick(step,Vector2.ZERO,.0)
        grass.tick(g,step)
    var next=0
    var glance=.0
    var smile=.0
    var joy=.0
    var tags=[[-1.83,"near"],[-.94,"front"],[-.428,"approach"],[-.112,"heel"],[.16,"step"],[.37,"toe"],[.656,"behind"],[1.13,"past"],[1.483,"wake"],[2.102,"out"]]
    for j in ceili(1.84/step):
        stride(walk)
        var q=h.body.global_position
        var depth=(q-stage).dot(direction)
        glance=maxf(glance,h.body.flower_glance.x)
        smile=maxf(smile,h.body.flower_glance.z)
        joy=maxf(joy,h.body.joy)
        verify_flight()
        while next<tags.size() and depth>=tags[next][0]:
            var key=tags[next][1]
            if "trace" in args:print(key," ",h.body.target," ",h.body.joy," ",h.body.flower_glance," ",h.body.gesture)
            if "street" in args and key+"play" in args:await capture(key+"play")
            next+=1
            await view(key,stage+Vector3.UP*.318,side*1.891+direction*.229+Vector3.UP*.481)
            await view(key+"l",stage+Vector3.UP*.66,side*3.12+direction*1.754+Vector3.UP*.31)
            await view(key+"h",q+Vector3.UP*.815,side*2.092+direction*2.98+Vector3.UP*.24,33.)
            await view(key+"s",q+Vector3.UP*1.119,side*1.173+direction*1.591+Vector3.UP*.167,32.)
            await view(key+"a",stage+Vector3.UP*.32,side*1.18+direction*.22+Vector3.UP*2.309,48.)
        if depth>2.59:break
    g.hands.stick=Vector2.ZERO
    g.hands.sprint_touch=false
    check(next==tags.size(),"reached the far end of the flowers")
    print("Petals ",grass.petals.issued," on ",grass.petals.recent.size()," flowers")
    print("Boots ",h.body.position," line ",stage," completed ",next)
    print("Glance ",glance," cue ",smile," smile ",joy)
    if "reduced" in args or "delivery" in args:check(glance+smile==.0,"quiet crossing")
    elif "--software" not in args:check(glance>.044 and smile>.114,"eyes before the smile")
    if not g.prefs.reduced and "delivery" not in args and "--software" not in args and "street" not in args:check(joy>.064,"follow through on face")
    var emitted=grass.petals.issued
    if "reduced" in args:check(emitted==0,"quiet path")
    else:check(emitted>=2,"foot through the flowers")
    empty_field()
    if emitted>0:check(projected>0 and high>.317 and high<1.772,"height and touchdown")
    print("Above the meadow ",high," m, ",projected," grounded")
    check(h.body.flower_glance==Vector3.ZERO,"turn back")
    await leap()
    if "company" in args or "shared" in args:await companions()
    grass.reset()
    check(not grass.petals.petals.visible and grass.path[0].w==.0,"fresh start")
    g.sound.stop_all()
    g.queue_free()
    await process_frame
    print("Brushed past ",n," checks, ",fail," problems")
    quit(1 if fail else 0)
