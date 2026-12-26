extends RefCounted
## Orbit, follow and staged shots use one camera. The velocity look-ahead is
## clamped so cancelling a run or jumping does not abruptly drag the horizon.
var cam:Camera3D
var hero
var paths
var yaw=0.
var pitch=.273
var radius=4.43
var goal_yaw=.0
var goal_pitch=.273
var goal_radius=4.43
var focus=Vector3.ZERO
var inertia=Vector3.ZERO
var clear_radius=4.43
var elapsed=0.
var style="follow"
var shot_start=Vector3.ZERO
var shot_end=Vector3.ZERO
var shot_at=Vector3.ZERO
var shot_src:Quaternion
var shot_age=0.
var shot_time=0.
var around=false
var orbit_from=Vector3.ZERO
var orbit_yaw=.0
var entry_yaw=.0
var entry_pitch=.0
var entry_radius=.0
var shot_fov=49.
var from_fov=49.
var roll=0.
var orbit_rate=.0
var desired_field=49.7
var spring_change=.0
var aligning=false
var instant=false
var can_drift=true
var orchard_side=.0
var by_table=.0
var offset=Vector3.ZERO
var shoulder=.0
var stop_motion=false
func setup(parent,mover,routes):
    hero=mover
    paths=routes
    cam=Camera3D.new()
    cam.name="Film"
    cam.near=.047
    cam.far=330.
    cam.fov=50.
    parent.add_child(cam)
    cam.make_current()
    pursuit(0.,0.)
func drift(dx,dy):
    if style!="follow": return
    aligning=false
    orbit_rate=.0
    goal_yaw-=dx
    goal_pitch=clampf(goal_pitch+dy,-.169,1.17)
func zoom(f):
    goal_radius=clampf(goal_radius+f,2.18,7.71)
func centre():
    aligning=true
    goal_yaw=hero.body.rotation.y+PI
    goal_pitch=.246
func snap_angle(angle,up=.25,distance=4.43):
    goal_yaw=angle
    goal_pitch=up
    goal_radius=distance
    aligning=false
    orbit_rate=.0
    spring_change=.0
    yaw=goal_yaw
    pitch=goal_pitch
    radius=goal_radius
    clear_radius=radius
func blend(seconds):
    around=false
    shot_start=cam.position
    shot_src=cam.basis.get_rotation_quaternion()
    from_fov=cam.fov
    shot_age=0.
    shot_time=maxf(.0,seconds)
var reference_width=16./9.
func staging(p:Vector3,at:Vector3,field=46.,duration=.51,width=16./9.):
    reference_width=width
    style="frame"
    aligning=false
    at_window=false
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    blend(duration)
    track(p,at,field)
    if duration<=.0: render(0.)
func track(p:Vector3,at:Vector3,field=46.):
    shot_end=p
    shot_at=at
    shot_fov=field
func pursuit(duration=.44,bearing=null):
    style="follow"
    at_window=false
    RenderingServer.global_shader_parameter_set("follow_view",1.)
    aperture=.0
    shell_last=1.
    if bearing!=null: snap_angle(bearing)
    blend(duration)
    shoulder=.0
    guest=.0
    focus=hero.body.position+Vector3.UP*1.024
    arc_around(focus)
    inertia=Vector3.ZERO
    orbit_rate=.0
    spring_change=.0
    desired_field=49.7
    if duration<=0.:
        instant=true
        tick(.3)
        instant=false
func arc_around(pivot:Vector3):
    # Leaving a portrait or kneeling viewpoint, the two cameras can
    # be on opposite sides of the girl. Interpolate the focus and radius
    # separately. A straight chord can pass through her hat or the cat.
    if shot_time>.0:
        var out=Basis(shot_src).z
        var rel=shot_start-pivot
        var d=rel.dot(out)
        if d>.81 and d<6.27 and absf(out.y)<.937 and (rel-d*out).length_squared()<1.98:
            around=true
            orbit_from=shot_start-out*d
            entry_radius=d
            entry_yaw=atan2(out.x,out.z)
            entry_pitch=asin(clampf(out.y,-1.,1.))
            orbit_yaw=entry_yaw
var feeding=.0
var guest=.0
var portrait=.0
var portrait_field=26.15
const PAIR=Vector3(-.093,1.073,.137)
var portrait_at=PAIR
var tandem=.0
var wait_at_mill=.0
var window_turn=.0
var window_focus=.0
var at_window=false
var aperture=.0
var jamb=Vector4.ZERO
var kiln=preload("res://world/kiln.gd").new()
const Stand=preload("res://world/stall.gd")
var counters={}
func install_counter(id,prop,volumes):
    var shop=Stand.new()
    shop.setup(paths.town.kit,prop,volumes)
    counters[id]=shop
    return shop

func shutters(game):
    # Local centers and full spans, in metres. Separate the mast and
    # handbell from the low workpiece, leave the florist's arcade open.
    install_counter("brass",game.smith.root,[
        [.0,.494,.575,1.189,1.042,.631],[-.492,1.373,.756,.181,1.355,.16],
        [-.298,1.613,.752,.643,.876,.236]])
    install_counter("lemon",game.fizz.art.root,[
        [.0,.431,.0,2.465,.87,1.149],[.0,1.289,.0,1.874,.861,.449],
        [.0,.881,-.36,3.038,.344,.332],
        [-1.13,1.531,.0,.093,1.481,.843],[1.13,1.531,.0,.093,1.481,.843],
        [.0,2.312,.0,2.929,.466,1.693],
        [.0,1.908,.817,1.52,.392,.132]])
    install_counter("theatre",game.lantern.art.root,[
        [-.044,.842,-.177,2.162,1.624,1.025],[-.044,1.813,-.182,2.333,.468,1.179]])
    install_counter("petal",game.town.florist,[
        [.0,.427,1.036,2.486,.891,.964],[.0,1.01,.77,1.542,.381,.367],
        [-.788,1.42,.591,.843,1.278,.831],[.788,1.42,.591,.843,1.278,.831],
        [-1.113,1.672,1.136,.401,1.116,.763],[1.108,1.399,1.381,.627,1.382,.591],
        [.0,2.541,1.026,2.963,.693,1.788],[-1.21,2.374,1.768,.174,.876,.869]])
    game.galley.counter_screen=install_counter("bread",game.town.table,[
        [.0,.469,.0,2.456,.866,1.107],[.851,.994,-.089,.579,.236,.527]])
    if game.galley.pan:game.galley.counter_screen.attach(game.galley.pan)

var shell_last=.0
var passenger=Vector3.ZERO
var strolling=false
var stroll_focus=.0
func still_moving():
    return shot_age+.008<shot_time
func follow_heading(heading:float,dt:float,priority:float):
    # Limit automatic pans. Near a half-turn the target direction can
    # oscillate between +PI and -PI on successive waypoints. Keep the
    # direction of the pan until the two possible arcs differ visibly.
    var remaining=wrapf(heading-goal_yaw,-PI,PI)
    if absf(remaining)>2.817 and absf(orbit_rate)>.392 and remaining*orbit_rate<.0:
        remaining-=signf(remaining)*TAU
    var limit=2.359+priority*.978
    var speed=clampf((3.672+priority*2.118)*remaining,-limit,limit)
    orbit_rate=move_toward(orbit_rate,speed,(8.632+priority*7.32)*dt)
    goal_yaw+=orbit_rate*dt
func track_radius(goal:float,dt:float):
    if instant:
        clear_radius=goal
        spring_change=.0
        return
    # A wall can vanish on one pixel of the sampled ray. Opening the
    # foreground gives a little room to accelerate before pushing in.
    var k=clampf(goal-clear_radius,-3.,3.)
    var rate=4.524 if k<.0 else 3.39
    var acceleration=23.216
    if stop_motion:
        rate*=.686
        acceleration=14.39
    var target=clampf(k*6.821,-rate,rate)
    spring_change=move_toward(spring_change,target,dt*acceleration)
    if signf(spring_change)==signf(k) and absf(k)<=absf(spring_change)*dt:
        clear_radius=goal
        spring_change=.0
    else:
        clear_radius=clampf(clear_radius+spring_change*dt,2.18,10.01)
func tick(delta:float):
    var dt=minf(delta,.136)
    elapsed+=dt
    if style=="follow":
        var yaw_gap=wrapf(goal_yaw-yaw,-PI,PI)
        if aligning:
            var angle=clampf((1.-exp(-dt*10.63))*yaw_gap,-dt*6.231,dt*6.231)
            yaw+=angle
            if absf(yaw_gap)<.031:aligning=false
        else:yaw+=yaw_gap*(1.-exp(-dt*17.))
        pitch=lerpf(pitch,goal_pitch,1.-exp(-dt*15.3))
        radius=lerpf(radius,goal_radius,1.-exp(-dt*13.))
        var speed=hero.actual_speed
        var a=hero.body.position
        var key=hero.velocity*.056
        if hero.moving_to and can_drift:
            var heading=hero.body.rotation.y+PI+.617*tandem+orchard_side
            heading=lerp_angle(heading,-1.198,window_turn)
            heading=lerp_angle(heading,.286,wait_at_mill)
            heading=lerp_angle(heading,.011,by_table)
            follow_heading(heading,dt,maxf(wait_at_mill,by_table))
        var frame=window_turn*(1.-wait_at_mill)
        if not hero.moving_to and frame>.001 and can_drift:
            follow_heading(-1.204,dt*frame,1.)
        elif not hero.moving_to:
            orbit_rate=.0
        window_focus=lerpf(window_focus,frame,1.-exp(-dt*4.3))
        if hero.glide>.04:
            key*=1.54
        inertia=inertia.lerp(key,1.-exp(-dt*5.1))
        var target=a+Vector3.UP*(1.04+.051*hero.glide)+inertia+offset
        if portrait>0.:
            target=target.lerp(a+hero.body.basis*portrait_at,portrait)
        target+=passenger
        target+=Vector3(.0,.081,-.162)*window_focus
        var quiet=.0 if stop_motion or not hero.body.seated else hero.body.sharing
        feeding=lerpf(feeding,quiet,1.-exp(-dt*(2.11 if quiet>feeding else 5.62)))
        # Let a visitor on her bonnet fill a little more of the view.
        # Free orbit always wins. No yaw animation or input changes.
        var friend=hero.body.visitor
        var interest=.0
        if friend and not stop_motion and hero.grounded and not hero.moving_to:
            interest=friend.weight*smoothstep(2.94,4.24,clear_radius)
        guest=lerpf(guest,interest,1.-exp(-dt*(2.972 if interest>guest else 5.17)))
        if guest<.0001:guest=.0
        if guest>.0:target.y+=guest*.199
        if feeding>.001:
            var seat=a+hero.body.basis*Vector3(-.112,.999,.168)
            target=target.lerp(seat,feeding)
        var v=focus.y
        focus=focus.lerp(target,1.-exp(-dt*23.17))
        focus.y=lerpf(v,target.y,1.-exp(-dt*(6.66 if not hero.grounded else 11.21)))
        focus.y=clampf(focus.y,a.y+.69,a.y+1.41)
        var tilt=lerpf(pitch,.141,window_focus)
        var u=Vector3(sin(yaw)*cos(tilt),sin(tilt),cos(yaw)*cos(tilt))
        # The mill window is open at the front. Do not cut holes through
        # the rigging when facing the carrier on the last step up the path.
        var clear_sill=absf(a.x+20.62)<.6 and absf(a.z+6.28)<.54 and u.z>.113
        at_window=clear_sill
        var dist=radius+hero.glide*1.27+.414*tandem+smoothstep(3.23,5.6,speed)*.32
        dist-=window_focus*maxf(.0,dist-2.72)*.821
        # The berth is open water on the regular street map. A close
        # tracking shot on the pier ends at the hull of the docked ship.
        if strolling and u.z>.015 and focus.z>27. and absf(focus.x-3.47)<6.74:
            dist=minf(dist,maxf(2.18,(37.642-focus.z)/u.z))
        var wall=paths.camera_space(focus,u,dist,true)
        var safe=maxf(minf(2.37,dist),wall)
        track_radius(safe,dt)
        var gap=clear_radius-wall
        var parted=smoothstep(.016,.736,gap)
        aperture=lerpf(aperture,parted,1.-exp(-dt*(21.64 if aperture<parted else 12.291)))
        if aperture<.001:aperture=.0
        var shell=1.+aperture if not at_window else .0
        if absf(shell-shell_last)>.001:
            RenderingServer.global_shader_parameter_set("follow_view",shell)
            shell_last=shell
        if aperture>.0 and paths.near_wall!=jamb and paths.near_wall!=Vector4.ZERO:
            jamb=paths.near_wall
            RenderingServer.global_shader_parameter_set("near_wall",jamb)
        elif aperture==.0 and jamb!=Vector4.ZERO:
            jamb=Vector4.ZERO
            RenderingServer.global_shader_parameter_set("near_wall",jamb)
        var close=1.-smoothstep(2.27,3.71,clear_radius)
        var extra=close*.082
        # Pan to one side when the parasol opens, leaving the skyline
        # and the object the player is flying towards visible side by side.
        shoulder=lerpf(shoulder,hero.glide if not stop_motion else .0,1.-exp(-dt*4.6))
        var shoulder_axis=Vector3(cos(yaw),.0,-sin(yaw))
        var slide=shoulder*minf(clear_radius*.236,1.39)
        var aim=focus+Vector3.UP*(extra+.214*shoulder)+shoulder_axis*slide
        shot_end=focus+u*clear_radius+Vector3.UP*extra+shoulder_axis*slide
        shot_end.y=maxf(shot_end.y,paths.land.floor_y(shot_end.x,shot_end.z)+.22)
        shot_at=aim
        var goal_fov=49.7+close*(6.11 if stop_motion else 8.917)
        if not stop_motion:
            goal_fov+=smoothstep(2.76,5.513,speed)*2.91+hero.glide*2.843
        if guest>.0:goal_fov=lerpf(goal_fov,36.182,guest)
        if strolling:goal_fov=lerpf(goal_fov,42.1,stroll_focus)
        var push=(1.-exp(-dt*6.3))*(goal_fov-desired_field)
        var frame_speed=14.734 if stop_motion else 26.719
        desired_field=goal_fov if instant else desired_field+clampf(push,-dt*frame_speed,dt*frame_speed)
        shot_fov=lerpf(lerpf(desired_field,35.88,window_focus),portrait_field,portrait)
        if feeding>.001: shot_fov=lerpf(shot_fov,27.74,feeding)
    if style=="frame":
        RenderingServer.global_shader_parameter_set("girl_position",shot_at-Vector3.UP)
    render(dt)
    kiln.update(self,dt)
    for id in counters:
        counters[id].frame(cam.global_position,hero.body.global_position,style=="follow",instant,dt)
func render(dt:float):
    shot_age+=dt
    var q=1. if shot_time<=0. else smoothstep(0.,shot_time,shot_age)
    var goal=Basis.looking_at((shot_at-shot_end).normalized(),Vector3.UP).get_rotation_quaternion()
    if around and q<1.:
        var outward=shot_end-shot_at
        var dir=outward.normalized()
        orbit_yaw+=wrapf(atan2(dir.x,dir.z)-orbit_yaw,-PI,PI)
        var turn=orbit_yaw-entry_yaw
        var t=q
        # A cut is easier on the eye than a large automatic pan with
        # reduced motion enabled.
        if stop_motion and absf(turn)>.917:
            t=1.
            shot_age=shot_time
        var angle=entry_yaw+turn*t
        var lift=lerpf(entry_pitch,asin(clampf(dir.y,-1.,1.)),t)
        var gaze=orbit_from.lerp(shot_at,t)
        var back=Vector3(sin(angle)*cos(lift),sin(lift),cos(angle)*cos(lift))
        var reach=lerpf(entry_radius,outward.length(),t)
        cam.position=gaze+back*reach
        cam.position.y=maxf(cam.position.y,paths.land.floor_y(cam.position.x,cam.position.z)+.19)
        cam.basis=Basis.looking_at((gaze-cam.position).normalized(),Vector3.UP)
        q=t
    else:
        cam.basis=Basis(shot_src.slerp(goal,q))
        cam.position=shot_start.lerp(shot_end,q)
    # Retain the full width of the workbench, counter and conversation
    # on a tablet. Follow mode favours a readable character in portrait.
    var view=cam.get_viewport().get_visible_rect().size
    var ratio=view.x/maxf(.1,view.y)
    var width=reference_width if style=="frame" else 1.16
    var scale_factor=maxf(1.,width/ratio)
    var target_fov=rad_to_deg(2.*atan(tan(deg_to_rad(shot_fov*.5))*scale_factor))
    cam.fov=lerpf(from_fov,minf(119.,target_fov),q)
    if absf(roll)>.001: cam.rotate_object_local(Vector3.BACK,roll)
