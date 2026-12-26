extends RefCounted
## A free orbit around the instant the player jumped. The live follow
## camera still owns its springs and heading, which affect steering.
## The viewfinder borrows only its output transform and field of view.
const UP=Vector3.UP
const LABELS=["全身","近景","远景"]
var active=false
var setting=0
var side=-1.
var saved=Transform3D.IDENTITY
var field=50.
var drift=false
var hidden=false
var notice=""
var remaining=.0
var lever=false
var name=""
var outline=[]
var full=Vector3.ZERO
var extent=1.
var rail=4.
var opening=false
var visitor=false
var inherited=false
var original=Vector2.ZERO
var saved_stop=0
var stops=[]
var lens_index=-1

static func available(g):
    var h=g.hero
    if g.mode!="field" or g.lens.style!="follow" or g.chime.breeze.age>=.0 or not h.body.visible or h.splash:return false
    return not h.grounded or (g.whistler.cap.on_camera() and g.whistler.bird.visible)

func enter(f):
    var g=f.g
    var h=g.hero
    var c=f.c
    var v=h.body
    f.clear()
    active=true
    var glass=g.moments.iris
    saved_stop=glass.stop
    stops=[saved_stop,saved_stop,0,0]
    lens_index=-1
    saved=c.cam.transform
    field=c.cam.fov
    drift=c.can_drift
    hidden=g.hands.hidden
    notice=g.toast
    remaining=g.toast_time
    g.toast_time=.0
    lever=false
    g.state("photo")
    c.can_drift=false
    c.style="frame"
    RenderingServer.global_shader_parameter_set("follow_view",.0)
    g.hands.hidden=false
    f.focus={"body":v,"label":"小满","family":f.PEOPLE,"span":2.7,"key":"man"}
    f.frozen=true
    f.manual=true
    f.elapsed=.0
    opening=h.umbrella.visible and h.skyhook.tip!=null and h.skyhook.extension>.02
    name="风从伞下过" if opening else "离地的一瞬"
    if opening and h.updraft>.0:name="被风托起来了"
    if v.desired_load and v.vessel in ["Pan","Saltbread"]:name="面包也飞起来了"
    visitor=g.whistler.cap.on_camera() and g.whistler.bird.visible
    if visitor:name="一起飞啦" if g.whistler.cap.phase=="leave" else "借我停一会儿"
    landmarks(h,g)
    frame(f,0,g.whistler.cap.side if visitor else -1.,false)

func leave(f):
    var g=f.g
    var c=f.c
    c.cam.transform=saved
    c.cam.fov=field
    c.style="follow"
    c.can_drift=drift
    RenderingServer.global_shader_parameter_set("follow_view",1.)
    RenderingServer.global_shader_parameter_set("girl_position",g.hero.body.global_position)
    g.state("field")
    g.hands.hidden=hidden
    if g.toast==notice:g.toast_time=remaining
    g.moments.iris.release()
    g.moments.iris.stop=saved_stop
    active=false
    outline.clear()
    f.clear()
    g.town.read_signs(c.cam.position,g.hero.body.position+UP,.0)
    g.town.kit.distance_models(c.cam.position,g.prefs.quality)
    g.crowd.draw_crowd(c)
    g.contacts.tick(g)

func landmarks(h,g):
    # The canopy is unfolded by a vertex shader. Its original mesh
    # bounds would miss the open edge and exaggerate the folded one.
    var v=h.body
    outline.clear()
    var hat=v.to_global(v.bone("Hat").origin)
    outline.append(hat+UP*.156)
    for k in [-1.,1.]:
        var suffix="L" if k>.0 else "R"
        outline.append(hat+v.global_basis.x*.416*k)
        var shoe=v.bone("Foot"+suffix)
        for z in [-.104,.216]:outline.append(v.to_global(shoe*Vector3(.0,-.096,z)))
        outline.append(v.to_global(v.bone("Hand"+suffix)*Vector3(.0,-.068,.0)))
        if v.desired_load:outline.append(v.to_global(Vector3(k*.493,.884,.753)))
    if visitor:
        var bird=g.whistler.bird
        outline.append(bird.to_global(bird.joint("Brow")*Vector3(.0,.067,.0)))
        outline.append(bird.to_global(bird.joint("Brow")*Vector3(.0,.032,.139)))
        if bird.spread>.21:
            var hinge=bird.joint("Keel")
            for tip in [bird.left_tip,bird.right_tip]:
                outline.append(bird.to_global(hinge*tip))
    if opening:
        var hook=h.skyhook
        var scale=.279+.721*hook.extension
        var hub=h.umbrella.to_global(Vector3(.0,hook.HUB*scale+.136,.0))
        outline.append(hub)
        for j in 16:
            var p=Vector3(hook.tip.x+.071,hook.tip.y*scale,.0).rotated(UP,TAU*j/16.)
            outline.append(h.umbrella.to_global(p))
    var lo=INF
    var hi=-INF
    for mark in outline:
        lo=minf(lo,mark.y)
        hi=maxf(hi,mark.y)
    full=v.global_position
    full.y=(lo+hi)*.5
    extent=hi-lo

func face(v):
    return v.to_global(v.bone("Head")*Vector3(.0,.112,.082))

func subject(f,z):
    var v=f.g.hero.body
    var portrait=face(v)-UP*.098
    if visitor:
        var bird=f.g.whistler.bird
        portrait=face(v).lerp(bird.to_global(bird.joint("Brow").origin),.41)-UP*.075
    if setting==1:return portrait.lerp(full,.47*smoothstep(1.,2.,z))
    if inherited:return f.pivot
    var centre=full
    if setting==2:
        centre+=v.global_basis.z*minf(1.381,z*1.274)+UP*.207
    return centre.lerp(portrait,.941*(1.-smoothstep(.31,.947,z)))

func view(f,centre,dir,distance):
    var right=UP.cross(dir).normalized()
    var top=dir.cross(right)
    var span=maxf(1.893,extent*1.183)
    for mark in outline:
        var rel=mark-centre
        var k=distance/maxf(.217,distance-dir.dot(rel))
        var width=absf(rel.dot(right))*k
        var height=absf(rel.dot(top))*k
        span=maxf(span,maxf(width/.726,height/.351))
    return span

func frame(f,index,which,turn):
    inherited=false
    setting=posmod(index,3)
    rail=[4.68,2.89,6.34][setting] if opening else [3.76,2.68,5.864][setting]
    var v=f.g.hero.body
    var aim=subject(f,1.)
    var best=INF
    var gaze=v.global_rotation.y
    # Prefer her free hand. When the stick changes direction, account
    # for the real shaft passing between the lens and the cheek.
    for s in [which,-which]:
        var penalty=.0 if s==which else (4.63 if turn else (1.29 if visitor else .293))
        for slant in ([.817,.419,1.235,.172,1.932,2.562] if setting<2 else [2.691,2.007,1.39,.627]):
            var bearing=gaze+s*slant
            var tilts=[.134,-.047,.283,.456,.818] if setting<2 else [.392,.189,.611,.864]
            if setting==1:tilts=[-.031,.112,-.198,.24,.481]
            for t in tilts:
                var out=f.outward(bearing,t)
                var room=f.g.nav.camera_space(aim,out,rail)
                var cost=penalty+(rail-room)*.62
                cost+=absf(t-tilts[0])*1.38+absf(slant-(2.691 if setting==2 else .817))*.47
                if room<1.61:cost+=10.
                if cost>=best:continue
                var span=view(f,aim,out,room) if setting!=1 else 1.239
                if setting==2:span=maxf(span,6.983)
                if visitor and setting<2:
                    var beak=f.g.whistler.bird
                    var brow=beak.to_global(beak.joint("Brow").origin)
                    cost+=f.pair.backdrop(f,face(v),brow,aim,out,room)
                    var cheek=beak.global_basis*beak.joint("Brow").basis.z
                    cost+=.519*(1.-smoothstep(-.478,.015,out.dot(cheek)))
                if setting==1 and visitor:
                    span=1.843 if f.g.whistler.bird.spread>.412 else 1.684
                    if f.g.whistler.cap.phase=="leave":span+=1.57*maxf(.0,extent-2.024)
                    cost+=absf(t-.177)*1.79+absf(slant-.499)*.743
                if opening and setting<2:
                    var eye=aim+out*room
                    var watch=face(v)
                    var root=f.g.hero.umbrella
                    var at=root.to_local(watch)
                    var to=root.to_local(eye)
                    var mid=Geometry3D.get_closest_points_between_segments(at,to,Vector3.ZERO,UP*1.14)
                    cost+=2.83*(1.-smoothstep(.141,.301,mid[0].distance_to(mid[1])))
                    if t>.231:cost+=1.2
                if setting==0:cost+=maxf(.0,span-extent*1.51)*.737
                if cost>=best:continue
                best=cost
                side=s
                f.focus.span=span
                f.toward=bearing
                f.tilt=t
    expose(f,aim)

func follow(f):
    # Use the exact field view too, including the off-centre umbrella.
    if inherited:
        frame(f,0,side,false)
        return
    inherited=true
    setting=0
    var dir=saved.basis.z.normalized()
    f.toward=atan2(dir.x,dir.z)
    f.tilt=asin(clampf(dir.y,-1.,1.))
    original=Vector2(f.toward,f.tilt)
    rail=maxf(1.,(saved.origin-full).dot(dir))
    var aim=saved.origin-dir*rail
    f.focus.span=2.*rail*tan(deg_to_rad(field*.5))/width_factor(f.c.cam)
    expose(f,aim)
    f.c.cam.transform=saved
    f.c.cam.fov=field

func expose(f,aim):
    # Keep the aperture chosen for each lens. A distant harbour
    # starts in focus, independently of the portrait setting.
    var glass=f.g.moments.iris
    if lens_index>=0:stops[lens_index]=glass.stop
    lens_index=3 if inherited else setting
    glass.stop=stops[lens_index]
    f.zoom=1.
    f.extent=1.
    f.yaw=f.toward
    f.pitch=f.tilt
    f.pivot=aim
    f.blink=.278
    f.g.sound.play("focus",-7.,.94+setting*.11)
    f.frame(.0,true)
    glass.measure(f.g)

func width_factor(cam):
    var size=cam.get_viewport().get_visible_rect().size
    return maxf(1.,1.628*size.y/maxf(.1,size.x))

func render(f,eye,aim,field_of_view):
    var c=f.c.cam
    if inherited and is_equal_approx(f.yaw,original.x) and is_equal_approx(f.pitch,original.y) and is_equal_approx(f.zoom,1.):
        c.transform=saved
        c.fov=field
        return
    c.look_at_from_position(eye,aim,UP)
    c.fov=minf(119.,rad_to_deg(2.*atan(tan(deg_to_rad(.5*field_of_view))*width_factor(c))))
