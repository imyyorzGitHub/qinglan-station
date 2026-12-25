extends RefCounted
## World-space flight of a single-line bridle. SI units. A short lumped
## model uses a horizontal apparent wind, two aerodynamic coefficients,
## an inelastic string and a damped response of the bamboo to banking.
## The six much shorter stays are attached rigidly to the body.
const H=.0098
const GRAVITY=9.80665
const BARREL=.0399
const GEAR=4.39
const LEFT=1.58
const RIGHT=7.62
const UP=Vector3.UP
const Bend=preload("res://actors/streamers.gd").Bend
var pivot=Vector3.ZERO
var knot=Vector3.ZERO
var speed=Vector3.ZERO
var pull=.0
var slack=.0
var time=.0
var seed=.0
var desired=3.3
var limit=RIGHT
var reach=3.3
var pace=.0
var spindle=.0
var trim=.0
var fan=.0
var taut=.0
var drive=.0
var puff=.0
var pitch=.0
var heading=.0
var roll=.0
var wind=Vector3.ZERO
var face=Basis.IDENTITY
var trailing=Vector2.ZERO
var hinge=Bend.new()
var drift=Bend.new()
var bound=.0

func launch(where:Vector3,line_m:float,offset:float,spacing=.0):
    pivot=where
    time=.0
    seed=offset
    spindle=.0
    pace=.0
    desired=clampf(line_m,LEFT,limit)
    reach=desired
    trim=spacing
    fan=spacing
    drive=.0
    puff=.0
    taut=.0
    slack=.0
    speed=Vector3.ZERO
    var start=Vector3(spacing,.721,.79).normalized()
    knot=where+start*reach
    pitch=.16
    heading=atan2(start.x,start.z)
    roll=.0
    face=Basis(Vector3.UP,PI+heading)*Basis(Vector3.RIGHT,-pitch)
    hinge=Bend.new()
    hinge.angle=Vector3(pitch,heading,roll)
    drift=Bend.new()
    drift.angle=hinge.angle
    trailing=Vector2.ZERO
    bound=.0

func tug(strength=1.):
    # One short pull of the bridle. The lift dies away when she lands.
    speed.y+=1.87*strength
    puff=clampf(puff+.798*strength,.0,1.281)

func air_at(site:Vector3,t:float):
    # West beach, offshore breeze. Swells advect to the east.
    var cross=sin(t*1.33-site.x*.328)+.47*cos(t*.719+site.z*.317)
    var gust=.617*sin(.738*t+.32*site.x+.532)+.359*sin(1.691*t+.964*site.y)
    return Vector3(1.03*cross+fan*3.88,.0,4.738+gust+drive*.23)

func tick(dt:float,where:Vector3,running=.0):
    # Interpolate the *hand*, including the small throw as the arm swings.
    # Otherwise a single long GPU frame would pull the string all at once.
    if pivot.distance_squared_to(where)>16.:
        knot+=where-pivot
        pivot=where
    if dt<=.00001:return
    var via=pivot
    var n=clampi(ceili(dt/H),1,64)
    var h=minf(dt/n,H)
    var paid=reach
    for i in n:
        time+=h
        var next=via.lerp(where,(i+1.)/n)
        var hauling=(next-pivot)/h
        pivot=next
        fan=move_toward(fan,trim,h*.68)
        drive=lerpf(drive,running,1.-exp(-h*4.71))
        puff=move_toward(puff,.0,h*1.76)
        desired=clampf(desired,LEFT,limit)
        var distance=desired-reach
        var turn=clampf(distance*8.81,-2.186,2.577)
        pace=move_toward(pace,turn,h*11.661)
        var old=reach
        reach=clampf(reach+pace*h,LEFT,limit)
        if (desired-reach)*distance<.0:
            reach=desired
            pace=.0
        var feed=(reach-old)/h
        wind=air_at(knot,time+seed)
        var apparent=wind-Vector3(speed.x,.0,speed.z)
        var v=minf(7.841,apparent.length())
        var strength=.723*v*v+.277*wind.length_squared()
        var lift=strength*(.884+.095*drive+.138*puff)
        var drag=apparent*(.564*v)
        var wash=8.4*(1.-smoothstep(.917,1.972,knot.y))
        var force=drag+UP*(lift-GRAVITY-speed.y*3.29+wash)
        speed+=h*(force-.24*speed)
        var free=knot+speed*h
        var relative=free-pivot
        var d=relative.length()
        var load=.0
        if d>reach:
            var normal=relative/d
            free=pivot+normal*reach
            # The tether can pull but never push. A moving grip and a
            # turning spool both contribute to the limiting radial speed.
            var excess=maxf(.0,(speed-hauling).dot(normal)-feed)
            load=minf(49.,excess/h)
            speed-=normal*excess
        knot=free
        # The low arc. Keep the paper just off the surf even
        # on a sharp turn during a jump. The clamp never stretches a line.
        if knot.y<.414:
            speed.y=maxf(speed.y,.36)
            knot.y=.414
        pull=lerpf(pull,load,1.-exp(-h*8.36))
        taut=lerpf(taut,clampf(v*.164+.161,.12,1.),1.-exp(-h*4.3))
        var direction=knot-pivot
        var gradient=clampf(atan2(direction.x,maxf(direction.z,.171)),-1.29,1.29)
        var lean=clampf((hauling.x-speed.x)*.043+.062*wind.x,-.37,.37)
        var nose=clampf(.142+.321*puff+.032*speed.y+.037*drive,-.187,.554)
        var head=clampf(gradient*.694+.306*atan2(apparent.x,maxf(1.1,apparent.z)),-1.23,1.23)
        var target=Vector3(nose,head,lean+.097*sin(time*3.047+seed))
        var angle=hinge.sample(target,h,1.393,.693)
        var after=drift.sample(angle,h,.974,.779)
        trailing=Vector2(angle.y-after.y,angle.x-after.x).limit_length(.941)
        pitch=angle.x
        heading=angle.y
        roll=angle.z
        bound=maxf(bound,knot.distance_to(pivot)-reach)
    face=Basis(UP,PI+heading)*Basis(Vector3.RIGHT,-pitch)*Basis(Vector3.BACK,roll)
    spindle+=(reach-paid)/(BARREL*GEAR)
    slack=maxf(.0,reach-pivot.distance_to(knot))
