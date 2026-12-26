extends "res://tests/springboard.gd"
## The same stick stream drives a control with no actor and a dressed
## character. Only the latter has a pivot, boots, bank and parasol.
var plain
var fail=0
var high=.0
var shift=.0
var orbit=.0
var delta_air=.0
var grip_error=.0
var total=0
func require(ok,invariant):
    if ok:return
    fail+=1
    if fail<=9:printerr("FAIL ",invariant," ",tagged)

func trial(fps,azimuth,at,dash,hold):
    step=1./fps
    var original=Vector2.LEFT
    var wanted=original.rotated(azimuth)
    var aim=atan2(wanted.x,wanted.y)
    var flight=false
    var reverse=roundi(at/step)
    var origin=Vector3(11.,2.,17.)
    for body in [plain,h]:
        body.warp(origin,-PI*.5)
        body.can_fly=true
        body.time_off=.0
        for i in ceili(.412/step):body.tick(step,original,.0,dash,false)
        body.jump()
    var before=x.rotation.y
    for frame in ceili(2.23/step):
        var t=step*frame
        var stick=original if frame<reverse else wanted
        var air=not h.grounded
        for body in [plain,h]:body.tick(step,stick,.0,dash,t<hold)
        var turn=absf(angle_difference(before,x.rotation.y))/step
        var left=absf(angle_difference(x.rotation.y,aim))
        before=x.rotation.y
        tagged=[fps,azimuth,at,dash,hold,t,turn,left,h.grounded]
        total+=1
        high=maxf(high,turn)
        require(turn<h.pivot.YAW_LIMIT+.001,"turn rate")
        require(x.position==plain.body.position and h.velocity==plain.velocity and h.dy==plain.dy,"path")
        require(h.grounded==plain.grounded and h.do_glide==plain.do_glide,"contact")
        if t>at+.729:
            orbit=maxf(orbit,left)
            require(left<.087,"face new course")
        if not h.grounded:
            flight=true
            require(not h.pivot.stance and not h.pivot.pads[0].held and not h.pivot.pads[1].held,"no footprint in air")
            if air and t>.066:delta_air=maxf(delta_air,turn)
        elif air:
            bounces+=1
            shift=maxf(shift,turn)
        if h.umbrella.visible:
            var point=x.bone("HandL")*h.skyhook.PALM
            var gap=point.distance_to(h.umbrella.transform*h.skyhook.LEATHER)
            require(gap<.0005,"handle stays in hand")
            grip_error=maxf(grip_error,gap)
        if t>at+.766 and h.grounded and flight:break
    require(flight and h.grounded,"reach the pier")

func go():
    set_stage()
    plain=Traveler.new()
    plain.body=Node3D.new()
    root.add_child(plain.body)
    plain.paths=h.paths
    plain.land=h.land
    for fps in [10.,17.,24.,30.,60.,120.]:
        for angle in [PI,-PI+.034,1.526]:
            for dash in [false,true]:
                for at in [.0,.067,.306,.558,.617]:
                    trial(fps,angle,at,dash,.0)
                for at in [.371,.724,1.05]:
                    trial(fps,angle,at,dash,.827)
    print("FLIGHT ",fail," failures over ",total," frames and ",bounces," landings, highest ",high," airborne ",delta_air," touchdown ",shift," bearing ",orbit," grip ",grip_error)
    require(bounces==288,"landings")
    x.free()
    plain.body.free()
    quit(0 if not fail else 1)
