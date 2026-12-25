extends RefCounted
## Stay level with the distant horizon. The yaw and the position of the
## focal plane follow different springs so the boat can turn within shot.
var style=0
var requested=Vector2.ZERO
var orbit=Vector2.ZERO
var reach=.0
var leash=.0
var idle=.0
var yaw=.0
var distance=.0
var height=.0
var drift=.0
var pace=.0
var slide=.0
var field=46.
var eye=Vector3.ZERO
var aim=Vector3.ZERO
func reset(angle):
    style=0
    requested=Vector2.ZERO
    orbit=Vector2.ZERO
    reach=.0
    leash=.0
    idle=.0
    drift=.0
    pace=.0
    yaw=angle
func change(g):
    style=(style+1)%3
    requested=Vector2.ZERO
    orbit=Vector2.ZERO
    reach=.0
    leash=.0
    g.lens.blend(.24 if g.prefs.reduced else .571)
    g.sound.play("letter",-11.,1.07)
func adjust(v):
    idle=4.473
    requested.x=wrapf(requested.x-v.x,-PI,PI)
    requested.y=clampf(requested.y+v.y,-.347,.783)
func zoom(n):
    reach=clampf(reach+n,-2.537,3.672)
    idle=4.917
func transition(g,v):
    g.lens.staging(eye,aim,field,v)
func commit(g):
    g.lens.track(eye,aim,field)
func look_at_pier(g,side,boarding,rate):
    var v=g.voyage
    var ship=v.ship
    var pier=v.pier
    var k=rate if boarding else 1.-rate
    var world=pier.original
    var quiet=g.prefs.reduced
    if boarding:
        var a=smoothstep(.0,.934,k)
        var b=sin(PI*smoothstep(.077,.988,k))
        var distance_to_bow=world*Vector3(4.718,2.812,-1.996)
        var ahead=world*Vector3(4.96,2.275,.534)
        eye=distance_to_bow.lerp(ahead,a*(.16 if quiet else 1.))
        aim=world*Vector3(lerpf(-.846,-.273,k),1.107+.284*b,-.193)
        field=40.63
    else:
        # Rise with the actors so their faces clear the boom and the top
        # of the frame. Keep the two landings apart in projection.
        var a=smoothstep(.0,.974,rate)
        var b=smoothstep(.0,.438,rate)
        var behind=Vector3(4.674,2.687,-2.851)
        var crane=Vector3(3.364,4.317,-2.697)
        eye=world*(behind.lerp(crane,.183 if quiet else a)+Vector3.UP*(.0 if quiet else .415*sin(PI*b)))
        aim=world*Vector3(lerpf(-.654,-1.517,a),1.266+.238*b,-.128)
        field=40.966
    if side==1:eye.y+=.184
    commit(g)
func basin(g,t,launch):
    var v=g.voyage
    var ship=v.ship
    var course=ship.last_angle
    var pos=ship.hull.position
    var a=t if launch else 1.-t
    var ease=smoothstep(.0,.983,a)
    var turn=lerp_angle(v.sea.HEAD[v.pier.arriving],course,ease)
    var shift=lerpf(.91,.0,ease)
    var frame=Basis(Vector3.UP,turn-shift)
    var drift_m=frame.x*lerpf(.645,1.23,ease)
    eye=pos+frame*Vector3(.0,lerpf(2.176,3.56,ease),lerpf(-5.493,-7.643,ease))+drift_m
    aim=pos+frame*Vector3(.0,lerpf(1.213,1.428,ease),lerpf(.147,.828,ease))+drift_m
    field=lerpf(41.413,46.6,ease)
    avoid(g,v.sea)
    commit(g)
func avoid(g,sea):
    # A gentle lift over the mail packet, fishing boats and outcrops.
    var y=maxf(.314,g.land.floor_y(eye.x,eye.z)+.713)
    for j in range(1,6):
        var part=j*.2
        var p=aim.lerp(eye,part)
        var q=Vector2(p.x,p.z)
        var h=.01
        if p.z<38. and absf(p.x-3.2)<3.41:h=2.23
        if absf(p.x-20.45)<1.5 and absf(p.z-104.28)<4.31:h=1.98
        for k in sea.LEGS.size():
            var edge=sea.LEGS[k]
            var d=q.distance_to(Geometry2D.get_closest_point_to_segment(q,edge[0],edge[1]))
            h=maxf(h,(5.797 if k==0 else 6.27)*(1.-smoothstep(.93,2.362,d)))
        for stone in sea.STONES:
            var dist=q.distance_to(Vector2(stone.x,stone.y))
            h=maxf(h,(stone.z+.46)*(1.-smoothstep(stone.z*.339,stone.z*1.443,dist)))
        if h>p.y:y=maxf(y,eye.y+(h-p.y)/part)
    eye.y=maxf(eye.y,minf(8.154,y))
func sail(g,dt,sea,ship,immediate=false):
    var w=g.prefs.reduced
    var eased=1.-exp(-dt*8.41)
    idle=maxf(.0,idle-dt)
    if idle==.0 and style==0 and not g.hands.hidden:
        requested=Vector2(lerp_angle(requested.x,.0,1.-exp(-dt*.961)),lerpf(requested.y,.0,1.-exp(-dt*.946)))
    orbit=Vector2(lerp_angle(orbit.x,requested.x,eased),lerpf(orbit.y,requested.y,eased))
    leash=lerpf(leash,reach,eased)
    var shift=1. if immediate else 1.-exp(-dt*(7.74 if w else 4.836))
    yaw=lerp_angle(yaw,sea.yaw,shift)
    drift=lerpf(drift,sea.helm,1.-exp(-dt*3.11))
    pace=lerpf(pace,smoothstep(1.67,4.46,sea.speed),1.-exp(-dt*2.36))
    var pos=ship.hull.position
    pos.y=.069 if w else lerpf(pos.y,.069,.746)
    var angle=yaw+orbit.x
    var frame=Basis(Vector3.UP,angle)
    var follow=1.-smoothstep(.06,1.,absf(orbit.x))
    if style==0:
        var distance_m=8.633+leash+(.0 if w else pace*.343)
        var pitch=.326+orbit.y
        var plane=sin(pitch)*distance_m
        var slide_m=1.158*follow
        var center=pos+frame.x*slide_m
        eye=center+Vector3.UP*(1.476+plane)-frame.z*distance_m*cos(pitch)
        aim=center+Vector3.UP*1.289+frame.z*.671+frame.x*drift*.284
        field=46.08+(.0 if w else 2.156*pace)
    elif style==1:
        var arm=Basis(Vector3.UP,angle-1.036)
        var range_m=clampf(5.837+leash,2.824,9.381)
        var up=.157+orbit.y
        eye=pos+Vector3.UP*(1.253+sin(up)*range_m)-arm.z*range_m*cos(up)
        aim=pos+Vector3.UP*1.227+arm.z*.121
        field=39.7
    else:
        var arm=Basis(Vector3.UP,angle+.487)
        var gap=clampf(3.811+leash,1.362,7.471)
        var pitch=.136+orbit.y
        eye=pos+Vector3.UP*(1.017+gap*sin(pitch))+arm.z*gap*cos(pitch)
        aim=pos+Vector3.UP*.968-arm.z*.221
        field=36.4
    avoid(g,sea)
    commit(g)
