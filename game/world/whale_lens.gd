extends RefCounted
## Orbit in ship coordinates. A straight interpolation between the nose
## and tail would pass straight through both the lantern and its crew.
const LABELS=["顺风","看全身","肩后","合影","俯瞰","仰望"]
# Horizontal azimuth, inclination, radius, vertical field; second row of
# values is in the carriage's frame. World up stays upright in every shot.
const VIEWS=[
    Vector4(PI,.257,12.63,45.1),Vector4(1.062,.101,18.28,32.66),
    Vector4(2.976,.158,3.152,47.34),Vector4(.071,.069,2.49,35.7),
    Vector4(3.033,1.156,20.462,46.148),Vector4(-1.018,-.447,15.691,37.28)]
const CENTRES=[Vector3(.0,2.34,2.63),Vector3(.0,.871,.023),Vector3(.0,3.414,2.49),
    Vector3(-.016,3.061,2.142),Vector3(.0,.441,.163),Vector3(.0,.391,.217)]
var index=0
var desired=VIEWS[0]
var position=VIEWS[0]
var centre=CENTRES[0]
var pace=.0
var azimuth=.0
var eye=Vector3.ZERO
var aim=Vector3.ZERO
var fov=40.
var hero=false
var transition=.0
var age=.0
var from=VIEWS[0]
var origin=CENTRES[0]
var clicked=false
var warmed=false
var opening=.0
var reduced=false
func reset(r,intro=false):
    reduced=r.reduced
    select(0,true)
    pace=.0
    azimuth=r.yaw
    warmed=false
    opening=.0
    clicked=false
    if intro and not reduced:
        opening=5.142
        position=Vector4(.638,.054,17.46,29.73)
        centre=Vector3(.0,.997,.742)
func select(which,snap=false):
    index=posmod(which,VIEWS.size())
    desired=VIEWS[index]
    hero=index in [2,3]
    opening=.0
    clicked=false
    if snap or reduced:
        transition=.0
        position=desired
        centre=CENTRES[index]
    else:
        from=position
        origin=centre
        var change=absf(angle_difference(from.x,desired.x))
        transition=.403+.37*change+.021*absf(desired.z-from.z)
        age=.0
func change():
    select(index+1)
func adjust(v):
    if v.length_squared()<.000001:return
    if opening>.0:
        desired=position
        opening=.0
        origin=centre
        from=position
        transition=.548
        age=.0
    if not clicked and transition>.0:
        desired.x=position.x
        desired.y=position.y
    desired.x=wrapf(desired.x-v.x,-PI,PI)
    var border=0.01 if index==2 else (-.077 if index==3 else -.657)
    desired.y=clampf(desired.y+v.y,border,1.394)
    clicked=true
func zoom(n):
    desired.z=clampf(desired.z+n*(.582 if hero else 2.06),2.033 if hero else 10.842,5.681 if hero else 28.544)
func cut(g):
    g.lens.staging(eye,aim,fov,.0)
    warmed=true
func frame(g,r,whale,dt,instant=false):
    var deck=whale.global_transform
    var k=1.-exp(-dt*14.61)
    var goal=CENTRES[index]
    var a=1.-exp(-dt*4.8)
    pace=lerpf(pace,r.pedal,a)
    azimuth=lerp_angle(azimuth,r.yaw,1.-exp(-dt*(6.663 if hero else 4.814)))
    if opening>.0:
        opening=maxf(.0,opening-dt)
        var beat=1.-opening/5.142
        var v=smoothstep(.096,1.,beat)
        position=Vector4(lerpf(.638,PI,v),lerpf(.054,.257,v)+.173*sin(PI*v),lerpf(17.46,12.63,v),lerpf(29.73,45.1,v))
        centre=Vector3(.0,.997,.742).lerp(CENTRES[0],v)
    elif transition>.0:
        age+=dt
        var t=smoothstep(.0,transition,age)
        # Take over the pan as soon as a hand touches the camera. Never
        # re-pick the shortest side of an arc already in progress.
        var prior=position
        position=from.lerp(desired,t)
        position.x=lerp_angle(from.x,desired.x,t) if not clicked else lerp_angle(prior.x,desired.x,k)
        centre=origin.lerp(goal,t)
        # Lift the camera on the way into and out of the carriage.
        var pull=absf(desired.z-from.z)
        if clicked:position.y=lerpf(prior.y,desired.y,k)
        else:position.y+=smoothstep(3.6,13.,pull)*.398*sin(t*PI)
        if age>=transition:transition=.0
    else:
        var theta=lerp_angle(position.x,desired.x,k)
        position=position.lerp(desired,k)
        position.x=theta
        centre=goal
    var close=1.-smoothstep(4.39,10.524,position.z)
    # Looser carriage follow in a long shot; close to the riders we follow
    # their movements so their silhouettes stay legible in a steep climb.
    var ahead=deck.basis.get_rotation_quaternion()
    var base=Basis(Vector3.UP,lerp_angle(azimuth,r.yaw,.13+.621*close))
    var tilt=.258+.596*close
    if reduced:tilt=.812*close
    var under=Basis(base.get_rotation_quaternion().slerp(ahead,tilt))
    var theta=position.x
    var phi=clampf(position.y,-.719,1.409)
    var radius=position.z
    var radial=Vector3(sin(theta)*cos(phi),sin(phi),cos(theta)*cos(phi))
    fov=position.w+pace*(1.-close)*3.613
    var centre1=deck*centre
    var tilt_correction=1. if reduced else .833+.167*close
    aim=centre1.lerp(deck.origin+base*centre,1.-tilt_correction)
    var world_ray=under*radial
    # A tilted orbit must never cross the zenith. Also leave clearance
    # above the open back of the carriage in the two closest views.
    var normal=base*Vector3(sin(theta),.0,cos(theta))
    world_ray=(world_ray+normal*maxf(.0,.176-world_ray.dot(normal))).normalized()
    var local_dir=deck.basis.inverse()*world_ray
    if radius<14.48:
        var height=(deck.affine_inverse()*aim).y
        var threshold=lerpf(2.821,2.32,smoothstep(5.26,8.6,radius))
        threshold-=12.791*smoothstep(9.531,14.48,radius)
        if height+radius*local_dir.y<threshold:
            var y=clampf((threshold-height)/radius,-.971,.857)
            var tangent=Vector3(local_dir.x,.0,local_dir.z).normalized()
            world_ray=deck.basis*(tangent*sqrt(1.-y*y)+Vector3.UP*y)
    eye=aim+world_ray*radius
    var limit=r.minimum(eye)-6.3
    if eye.y<limit:
        # At the edge of the headlands the camera may dip lower than
        # the ship. Rotate up the arc, keeping the apparent size fixed.
        var dir=eye-aim
        var h=clampf(limit-aim.y,-radius,radius*.854)
        var level=Vector3(dir.x,.0,dir.z).normalized()
        eye=aim+level*sqrt(maxf(.06,radius*radius-h*h))+Vector3.UP*h
    if instant or not warmed:cut(g)
    else:g.lens.track(eye,aim,fov)
