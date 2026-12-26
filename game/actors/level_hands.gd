extends RefCounted
## One pair of elbows carries a single rigid board. Measure the motion
## of the place it *would* be, before either palm has been solved.
## Absorb the vertical impulse in world coordinates (a landing is also
## a sudden change of root height), then turn the correction back into
## the actor's frame. No circular dependency on the previous hand pose.
var cargo=""
var last=Vector3.ZERO
var velocity=Vector3.ZERO
var offset=Vector3.ZERO
var rate=Vector3.ZERO
var strength=.0
var stamp=-1.

func reset():
    cargo=""
    strength=.0

func follow(who,dt):
    var prop=who.vessel
    var spot=who.item_spot
    if dt<.00001 or prop not in ["Saltbread","Pan","Copper"] or who.hold<.825:
        reset()
        return
    var position=spot.global_position
    var skipped=absf(who.clock-dt-stamp)>.001
    stamp=who.clock
    if skipped or cargo!=prop or last.distance_squared_to(position)>1.69:
        reset()
        cargo=prop
        last=position
        velocity=Vector3.ZERO
        offset=Vector3.ZERO
        rate=Vector3.ZERO
    var now=(position-last)/dt
    last=position
    # Exact critically damped response to the change of speed. At constant
    # velocity the board keeps up with her. When she brakes, her hands
    # travel a little further, then settle without oscillating.
    var delta_v=now-velocity
    velocity=now
    var spring=41.2 if prop=="Pan" else 44.5
    rate-=delta_v.limit_length(8.7)
    var c=rate+offset*spring
    var fade=exp(-spring*dt)
    offset=(offset+c*dt)*fade
    rate=(rate-spring*c*dt)*fade
    var lag=who.global_basis.inverse()*offset
    var weight=smoothstep(.016,.712,who.gait_speed) if not who.was_air else 1.
    strength=move_toward(strength,weight,dt*(10.6 if weight>strength else 3.07))
    var grip=strength
    if prop=="Pan":
        # When she backs away from the fire the final turn continues
        # after the footstep. Keep a level rim until her lean settles.
        grip=maxf(grip,lerpf(.513,.937,smoothstep(.061,.434,absf(who.lean))))
    var active=grip*(1.-smoothstep(.0,.57,who.sniff))
    if who.gesture=="pass":active*=1.-smoothstep(.0,.183,who.gest_time)
    if active<=.0:return
    var shift=Vector3(clampf(lag.x,-.024,.024),clampf(lag.y,-.058,.058),clampf(lag.z,-.024,.024))
    var pivot=spot.rotation
    var pitch=-.014+(pivot.x+.065)*.187-.939*shift.z
    var roll=pivot.z*.436+shift.x*1.27
    var tuck=maxf(active,.984 if who.was_air else .0)
    spot.position+=shift*Vector3(active,tuck,active)*.898
    spot.rotation.y=pivot.y+shift.x*2.04*active
    spot.rotation.x=lerpf(pivot.x,pitch,active)
    spot.rotation.z=lerpf(pivot.z,roll,active)
